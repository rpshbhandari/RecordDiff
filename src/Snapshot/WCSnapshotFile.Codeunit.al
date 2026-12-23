codeunit 80903 "WC Snapshot File"
{
    Access = Internal;

    var
        FormatTok: Label 'bc-what-changed', Locked = true;
        FileNameTok: Label 'Snapshot %1 %2.json', Comment = '%1 = snapshot number, %2 = company name';
        ImportTitleTxt: Label 'Choose a snapshot file';
        JsonFilterTxt: Label 'Snapshot files (*.json)|*.json', Comment = 'Keep *.json unchanged';
        InvalidFileErr: Label 'This file is not a snapshot exported from RecordDiff.';
        NewerFileErr: Label 'This snapshot was exported from a newer version of RecordDiff. Update the app and try again.';

    procedure Export(Snapshot: Record "WC Snapshot")
    var
        TempBlob: Codeunit "Temp Blob";
        FileOutStream: OutStream;
        FileInStream: InStream;
        FileName: Text;
    begin
        TempBlob.CreateOutStream(FileOutStream, TextEncoding::UTF8);
        WriteSnapshot(Snapshot, FileOutStream);
        TempBlob.CreateInStream(FileInStream, TextEncoding::UTF8);
        FileName := StrSubstNo(FileNameTok, Snapshot."No.", DelChr(Snapshot."Company Name", '=', '\/:*?"<>|'));
        DownloadFromStream(FileInStream, '', '', JsonFilterTxt, FileName);
    end;

    /// <summary>Stores the same JSON on the snapshot, so that the API can hand it over.</summary>
    procedure SaveContent(var Snapshot: Record "WC Snapshot")
    var
        ContentOutStream: OutStream;
    begin
        Clear(Snapshot.Content);
        Snapshot.Content.CreateOutStream(ContentOutStream, TextEncoding::UTF8);
        WriteSnapshot(Snapshot, ContentOutStream);
        Snapshot.Modify(true);
    end;

    local procedure WriteSnapshot(Snapshot: Record "WC Snapshot"; var TargetOutStream: OutStream)
    var
        Root: JsonObject;
    begin
        Root.Add('format', FormatTok);
        Root.Add('version', 1);
        Root.Add('description', Snapshot.Description);
        Root.Add('company', Snapshot."Company Name");
        Root.Add('environment', Snapshot."Environment Name");
        Root.Add('takenAt', Format(Snapshot."Taken At", 0, 9));
        Root.Add('takenBy', Snapshot."Taken By");
        Root.Add('tables', TablesToJson(Snapshot."No."));
        Root.Add('values', ValuesToJson(Snapshot."No."));
        Root.WriteTo(TargetOutStream);
    end;

    procedure Import(): Integer
    var
        FileInStream: InStream;
        FileName: Text;
    begin
        if not UploadIntoStream(ImportTitleTxt, '', JsonFilterTxt, FileName, FileInStream) then
            exit(0);
        exit(ImportFromStream(FileInStream));
    end;

    procedure ImportFromStream(SourceInStream: InStream): Integer
    var
        Snapshot: Record "WC Snapshot";
        Root: JsonObject;
    begin
        if not Root.ReadFrom(SourceInStream) then
            Error(InvalidFileErr);
        if GetText(Root, 'format') <> FormatTok then
            Error(InvalidFileErr);
        if GetInteger(Root, 'version') > 1 then
            Error(NewerFileErr);

        Snapshot.Init();
        Snapshot.Description := CopyStr(GetText(Root, 'description'), 1, MaxStrLen(Snapshot.Description));
        Snapshot."Company Name" := CopyStr(GetText(Root, 'company'), 1, MaxStrLen(Snapshot."Company Name"));
        Snapshot."Environment Name" := CopyStr(GetText(Root, 'environment'), 1, MaxStrLen(Snapshot."Environment Name"));
        if not Evaluate(Snapshot."Taken At", GetText(Root, 'takenAt'), 9) then
            Error(InvalidFileErr);
        Snapshot."Taken By" := CopyStr(GetText(Root, 'takenBy'), 1, MaxStrLen(Snapshot."Taken By"));
        Snapshot.Imported := true;
        Snapshot.Insert(true);

        ImportTables(Snapshot."No.", GetArray(Root, 'tables'));
        ImportValues(Snapshot."No.", GetArray(Root, 'values'));
        exit(Snapshot."No.");
    end;

    local procedure TablesToJson(SnapshotNo: Integer) Tables: JsonArray
    var
        SnapshotTable: Record "WC Snapshot Table";
        Item: JsonObject;
    begin
        SnapshotTable.SetRange("Snapshot No.", SnapshotNo);
        if SnapshotTable.FindSet() then
            repeat
                Clear(Item);
                Item.Add('id', SnapshotTable."Table ID");
                Item.Add('name', SnapshotTable."Table Name");
                Item.Add('captured', SnapshotTable.Captured);
                Item.Add('reason', SnapshotTable."Skipped Reason");
                Item.Add('records', SnapshotTable."No. of Records");
                Item.Add('highRisk', SnapshotTable."High Risk");
                Tables.Add(Item);
            until SnapshotTable.Next() = 0;
    end;

    local procedure ValuesToJson(SnapshotNo: Integer) Values: JsonArray
    var
        SnapshotValue: Record "WC Snapshot Value";
        Item: JsonObject;
    begin
        SnapshotValue.SetRange("Snapshot No.", SnapshotNo);
        if SnapshotValue.FindSet() then
            repeat
                Clear(Item);
                Item.Add('table', SnapshotValue."Table ID");
                Item.Add('key', SnapshotValue."Record Key");
                Item.Add('field', SnapshotValue."Field No.");
                Item.Add('name', SnapshotValue."Field Name");
                Item.Add('raw', SnapshotValue."Raw Value");
                Item.Add('display', SnapshotValue."Display Value");
                Item.Add('highRisk', SnapshotValue."High Risk");
                Values.Add(Item);
            until SnapshotValue.Next() = 0;
    end;

    local procedure ImportTables(SnapshotNo: Integer; Tables: JsonArray)
    var
        SnapshotTable: Record "WC Snapshot Table";
        Token: JsonToken;
        Item: JsonObject;
    begin
        foreach Token in Tables do begin
            Item := Token.AsObject();
            SnapshotTable.Init();
            SnapshotTable."Snapshot No." := SnapshotNo;
            SnapshotTable."Table ID" := GetInteger(Item, 'id');
            SnapshotTable."Table Name" := CopyStr(GetText(Item, 'name'), 1, MaxStrLen(SnapshotTable."Table Name"));
            SnapshotTable.Captured := GetBoolean(Item, 'captured');
            SnapshotTable."Skipped Reason" := CopyStr(GetText(Item, 'reason'), 1, MaxStrLen(SnapshotTable."Skipped Reason"));
            SnapshotTable."No. of Records" := GetInteger(Item, 'records');
            SnapshotTable."High Risk" := GetBoolean(Item, 'highRisk');
            SnapshotTable.Insert(true);
        end;
    end;

    local procedure ImportValues(SnapshotNo: Integer; Values: JsonArray)
    var
        SnapshotValue: Record "WC Snapshot Value";
        Token: JsonToken;
        Item: JsonObject;
        EntryNo: Integer;
    begin
        foreach Token in Values do begin
            Item := Token.AsObject();
            EntryNo += 1;
            SnapshotValue.Init();
            SnapshotValue."Snapshot No." := SnapshotNo;
            SnapshotValue."Entry No." := EntryNo;
            SnapshotValue."Table ID" := GetInteger(Item, 'table');
            SnapshotValue."Record Key" := CopyStr(GetText(Item, 'key'), 1, MaxStrLen(SnapshotValue."Record Key"));
            SnapshotValue."Field No." := GetInteger(Item, 'field');
            SnapshotValue."Field Name" := CopyStr(GetText(Item, 'name'), 1, MaxStrLen(SnapshotValue."Field Name"));
            SnapshotValue."Raw Value" := CopyStr(GetText(Item, 'raw'), 1, MaxStrLen(SnapshotValue."Raw Value"));
            SnapshotValue."Display Value" := CopyStr(GetText(Item, 'display'), 1, MaxStrLen(SnapshotValue."Display Value"));
            SnapshotValue."High Risk" := GetBoolean(Item, 'highRisk');
            SnapshotValue.Insert(false);
        end;
    end;

    local procedure GetValue(Source: JsonObject; PropertyName: Text): JsonValue
    var
        Token: JsonToken;
    begin
        if not Source.Get(PropertyName, Token) then
            Error(InvalidFileErr);
        if not Token.IsValue() then
            Error(InvalidFileErr);
        exit(Token.AsValue());
    end;

    local procedure GetText(Source: JsonObject; PropertyName: Text): Text
    begin
        exit(GetValue(Source, PropertyName).AsText());
    end;

    local procedure GetInteger(Source: JsonObject; PropertyName: Text): Integer
    begin
        exit(GetValue(Source, PropertyName).AsInteger());
    end;

    local procedure GetBoolean(Source: JsonObject; PropertyName: Text): Boolean
    begin
        exit(GetValue(Source, PropertyName).AsBoolean());
    end;

    local procedure GetArray(Source: JsonObject; PropertyName: Text): JsonArray
    var
        Token: JsonToken;
    begin
        if not Source.Get(PropertyName, Token) then
            Error(InvalidFileErr);
        if not Token.IsArray() then
            Error(InvalidFileErr);
        exit(Token.AsArray());
    end;
}

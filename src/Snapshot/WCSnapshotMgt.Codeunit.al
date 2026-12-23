codeunit 80902 "WC Snapshot Mgt."
{
    Access = Internal;

    var
        SetupMgt: Codeunit "WC Setup Mgt.";
        NextEntryNo: Integer;
        NoTablesErr: Label 'There are no enabled setup tables to capture. Add tables on the RecordDiff - Setup Tables page first.';
        NoPermissionTxt: Label 'The user who took the snapshot does not have permission to read this table.';
        NotAvailableTxt: Label 'The table is not available in this environment.';
        KeyTooLongErr: Label 'A record in table %1 has a key that is too long to capture.', Comment = '%1 = table name';
        SetupRecordTxt: Label 'Setup', Locked = true;
        ProgressMsg: Label 'Capturing #1##############################', Comment = '#1 = table name';

    procedure TakeSnapshot(SnapshotDescription: Text[100]; FromCompany: Text[30]): Integer
    var
        SetupTable: Record "WC Setup Table";
        Snapshot: Record "WC Snapshot";
        EnvironmentInformation: Codeunit "Environment Information";
        Progress: Dialog;
    begin
        SetupTable.SetRange(Enabled, true);
        if not SetupTable.FindSet() then
            Error(NoTablesErr);

        Snapshot.Init();
        Snapshot.Description := SnapshotDescription;
        Snapshot."Company Name" := FromCompany;
        Snapshot."Environment Name" := CopyStr(EnvironmentInformation.GetEnvironmentName(), 1, MaxStrLen(Snapshot."Environment Name"));
        Snapshot."Taken At" := CurrentDateTime();
        Snapshot."Taken By" := CopyStr(UserId(), 1, MaxStrLen(Snapshot."Taken By"));
        Snapshot.Insert(true);

        NextEntryNo := 1;
        if GuiAllowed() then
            Progress.Open(ProgressMsg);
        repeat
            SetupTable.CalcFields("Table Caption");
            if GuiAllowed() then
                Progress.Update(1, SetupTable."Table Caption");
            CaptureTable(Snapshot, SetupTable);
        until SetupTable.Next() = 0;
        if GuiAllowed() then
            Progress.Close();
        exit(Snapshot."No.");
    end;

    local procedure CaptureTable(Snapshot: Record "WC Snapshot"; SetupTable: Record "WC Setup Table")
    var
        SnapshotTable: Record "WC Snapshot Table";
        RecRef: RecordRef;
    begin
        SnapshotTable.Init();
        SnapshotTable."Snapshot No." := Snapshot."No.";
        SnapshotTable."Table ID" := SetupTable."Table ID";
        SnapshotTable."Table Name" := SetupTable."Table Caption";
        SnapshotTable."High Risk" := SetupTable."High Risk";

        if not SetupMgt.CanBeCompared(SetupTable."Table ID") then begin
            SnapshotTable."Skipped Reason" := NotAvailableTxt;
            SnapshotTable.Insert(true);
            exit;
        end;

        if SetupMgt.IsPerCompany(SetupTable."Table ID") then
            RecRef.Open(SetupTable."Table ID", false, Snapshot."Company Name")
        else
            RecRef.Open(SetupTable."Table ID");

        if RecRef.ReadPermission() then begin
            SnapshotTable."No. of Records" := CaptureRecords(Snapshot."No.", SetupTable, RecRef);
            SnapshotTable.Captured := true;
        end else
            SnapshotTable."Skipped Reason" := NoPermissionTxt;
        RecRef.Close();
        SnapshotTable.Insert(true);
    end;

    local procedure CaptureRecords(SnapshotNo: Integer; SetupTable: Record "WC Setup Table"; var RecRef: RecordRef) RecordCount: Integer
    var
        TempField: Record Field temporary;
        RecordKey: Text[1024];
    begin
        LoadFields(SetupTable."Table ID", TempField);
        RecRef.ReadIsolation := IsolationLevel::ReadCommitted;
        if RecRef.FindSet() then
            repeat
                RecordCount += 1;
                RecordKey := GetRecordKey(RecRef);
                if TempField.FindSet() then
                    repeat
                        CaptureValue(SnapshotNo, SetupTable, RecordKey, TempField, RecRef.Field(TempField."No."));
                    until TempField.Next() = 0;
            until RecRef.Next() = 0;
    end;

    local procedure CaptureValue(SnapshotNo: Integer; SetupTable: Record "WC Setup Table"; RecordKey: Text[1024]; TempField: Record Field temporary; FldRef: FieldRef)
    var
        SnapshotValue: Record "WC Snapshot Value";
    begin
        SnapshotValue.Init();
        SnapshotValue."Snapshot No." := SnapshotNo;
        SnapshotValue."Entry No." := NextEntryNo;
        SnapshotValue."Table ID" := SetupTable."Table ID";
        SnapshotValue."Record Key" := RecordKey;
        SnapshotValue."Field No." := TempField."No.";
        SnapshotValue."Field Name" := TempField.FieldName;
        SnapshotValue."Raw Value" := CopyStr(Format(FldRef.Value(), 0, 9), 1, MaxStrLen(SnapshotValue."Raw Value"));
        SnapshotValue."Display Value" := CopyStr(Format(FldRef.Value()), 1, MaxStrLen(SnapshotValue."Display Value"));
        SnapshotValue."High Risk" := SetupTable."High Risk" or (TempField.RelationTableNo = Database::"G/L Account");
        SnapshotValue.Insert(false);
        NextEntryNo += 1;
    end;

    local procedure LoadFields(TableId: Integer; var TempField: Record Field temporary)
    var
        FieldRec: Record Field;
        IgnoredField: Record "WC Ignored Field";
    begin
        SetupMgt.FilterComparableFields(FieldRec, TableId);
        if FieldRec.FindSet() then
            repeat
                if not IgnoredField.Get(TableId, FieldRec."No.") then begin
                    TempField := FieldRec;
                    TempField.Insert(false);
                end;
            until FieldRec.Next() = 0;
    end;

    /// <summary>Readable key that is the same in every language, for example "Gen. Bus. Posting Group: DOMESTIC | Gen. Prod. Posting Group: RETAIL".</summary>
    local procedure GetRecordKey(var RecRef: RecordRef): Text[1024]
    var
        FldRef: FieldRef;
        PrimaryKey: KeyRef;
        KeyText: TextBuilder;
        FieldValue: Text;
        i: Integer;
    begin
        PrimaryKey := RecRef.KeyIndex(1);
        for i := 1 to PrimaryKey.FieldCount() do begin
            FldRef := PrimaryKey.FieldIndex(i);
            FieldValue := Format(FldRef.Value(), 0, 9);
            if (PrimaryKey.FieldCount() = 1) and (FieldValue = '') then
                exit(SetupRecordTxt);
            if i > 1 then
                KeyText.Append(' | ');
            KeyText.Append(FldRef.Name() + ': ' + FieldValue);
        end;
        // Shortening the key could make two records look like one, so stop instead.
        if KeyText.Length() > 1024 then
            Error(KeyTooLongErr, RecRef.Caption());
        exit(CopyStr(KeyText.ToText(), 1, 1024));
    end;
}

codeunit 80904 "WC Compare Mgt."
{
    Access = Internal;

    var
        NextEntryNo: Integer;
        SelectTwoErr: Label 'Select exactly two snapshots to compare.';
        SnapshotTitleTxt: Label '%1 - %2 / %3, %4 (%5)', Comment = '%1 = number, %2 = environment, %3 = company, %4 = date and time, %5 = description';
        SourceTxt: Label '%1 / %2', Comment = '%1 = environment, %2 = company', Locked = true;
        OldValueTxt: Label 'Old Value';
        NewValueTxt: Label 'New Value';
        OldSourceName: Text;
        NewSourceName: Text;
        OldSnapshotTxt: Label 'the old snapshot';
        NewSnapshotTxt: Label 'the new snapshot';
        TableNotInTxt: Label 'The table was not captured in %1.', Comment = '%1 = where the snapshot came from';
        FieldNotInTxt: Label 'The field was not captured in %1.', Comment = '%1 = where the snapshot came from';
        ProgressMsg: Label 'Comparing #1##############################', Comment = '#1 = table name';
        NoDifferencesMsg: Label 'No differences were found in the captured tables.';

    /// <summary>The snapshot that was taken first is treated as the old one.</summary>
    procedure CompareSelected(var Snapshot: Record "WC Snapshot")
    var
        OldSnapshot: Record "WC Snapshot";
        NewSnapshot: Record "WC Snapshot";
        Difference: Record "WC Difference";
        ComparisonNo: Integer;
    begin
        if Snapshot.Count() <> 2 then
            Error(SelectTwoErr);
        Snapshot.FindSet();
        OldSnapshot := Snapshot;
        Snapshot.Next();
        NewSnapshot := Snapshot;
        if OldSnapshot."Taken At" > NewSnapshot."Taken At" then begin
            NewSnapshot := OldSnapshot;
            OldSnapshot := Snapshot;
        end;

        ComparisonNo := Compare(OldSnapshot, NewSnapshot);
        Difference.SetRange("Comparison No.", ComparisonNo);
        if Difference.IsEmpty() then
            Message(NoDifferencesMsg)
        else
            Page.Run(Page::"WC Differences", Difference);
    end;

    procedure Compare(OldSnapshot: Record "WC Snapshot"; NewSnapshot: Record "WC Snapshot"): Integer
    var
        Comparison: Record "WC Comparison";
        OldTable: Record "WC Snapshot Table";
        NewTable: Record "WC Snapshot Table";
        Progress: Dialog;
    begin
        Comparison.Init();
        Comparison."Old Snapshot" := GetTitle(OldSnapshot);
        Comparison."New Snapshot" := GetTitle(NewSnapshot);
        SetHeadings(Comparison, OldSnapshot, NewSnapshot);
        Comparison."Compared At" := CurrentDateTime();
        Comparison."Compared By" := CopyStr(UserId(), 1, MaxStrLen(Comparison."Compared By"));
        Comparison.Insert(true);
        NextEntryNo := 1;
        if GuiAllowed() then
            Progress.Open(ProgressMsg);

        NewTable.SetRange("Snapshot No.", NewSnapshot."No.");
        NewTable.SetRange(Captured, true);
        if NewTable.FindSet() then
            repeat
                if GuiAllowed() then
                    Progress.Update(1, NewTable."Table Name");
                if OldTable.Get(OldSnapshot."No.", NewTable."Table ID") and OldTable.Captured then
                    CompareTable(Comparison."No.", OldTable, NewTable)
                else
                    AddNotCompared(Comparison."No.", NewTable, '', StrSubstNo(TableNotInTxt, OldSourceName));
            until NewTable.Next() = 0;

        NewTable.Reset();
        OldTable.SetRange("Snapshot No.", OldSnapshot."No.");
        OldTable.SetRange(Captured, true);
        if OldTable.FindSet() then
            repeat
                if not (NewTable.Get(NewSnapshot."No.", OldTable."Table ID") and NewTable.Captured) then
                    AddNotCompared(Comparison."No.", OldTable, '', StrSubstNo(TableNotInTxt, NewSourceName));
            until OldTable.Next() = 0;
        if GuiAllowed() then
            Progress.Close();
        exit(Comparison."No.");
    end;

    local procedure CompareTable(ComparisonNo: Integer; OldTable: Record "WC Snapshot Table"; NewTable: Record "WC Snapshot Table")
    var
        OldValue: Record "WC Snapshot Value";
        NewValue: Record "WC Snapshot Value";
        ChangedOldValue: Record "WC Snapshot Value";
        OldEntries: Dictionary of [Text, Integer];
        OldRawValues: Dictionary of [Text, Text];
        OldRecords: Dictionary of [Text, Boolean];
        NewRecords: Dictionary of [Text, Boolean];
        OldFields: Dictionary of [Integer, Text];
        NewFields: Dictionary of [Integer, Text];
        RecordKey: Text;
        EntryKey: Text;
        OldRawValue: Text;
        FieldNo: Integer;
        IsHighRisk: Boolean;
    begin
        IsHighRisk := OldTable."High Risk" or NewTable."High Risk";

        // Read each snapshot once. A lookup per value would mean one database call for every captured field.
        FilterValues(OldValue, OldTable);
        OldValue.SetLoadFields("Record Key", "Field No.", "Field Name", "Raw Value");
        if OldValue.FindSet() then
            repeat
                EntryKey := GetEntryKey(OldValue."Field No.", OldValue."Record Key");
                OldEntries.Set(EntryKey, OldValue."Entry No.");
                OldRawValues.Set(EntryKey, OldValue."Raw Value");
                OldRecords.Set(OldValue."Record Key", true);
                OldFields.Set(OldValue."Field No.", OldValue."Field Name");
            until OldValue.Next() = 0;

        FilterValues(NewValue, NewTable);
        if NewValue.FindSet() then
            repeat
                NewFields.Set(NewValue."Field No.", NewValue."Field Name");
                if not NewRecords.ContainsKey(NewValue."Record Key") then begin
                    NewRecords.Add(NewValue."Record Key", true);
                    if not OldRecords.ContainsKey(NewValue."Record Key") then
                        AddRecordChange(ComparisonNo, NewTable, NewValue."Record Key", "WC Change Type"::Added, IsHighRisk);
                end;
                EntryKey := GetEntryKey(NewValue."Field No.", NewValue."Record Key");
                if OldRawValues.Get(EntryKey, OldRawValue) then
                    if OldRawValue <> NewValue."Raw Value" then begin
                        ChangedOldValue.Get(OldTable."Snapshot No.", OldEntries.Get(EntryKey));
                        AddValueChange(ComparisonNo, NewTable, ChangedOldValue, NewValue);
                    end;
            until NewValue.Next() = 0;

        foreach RecordKey in OldRecords.Keys() do
            if not NewRecords.ContainsKey(RecordKey) then
                AddRecordChange(ComparisonNo, NewTable, RecordKey, "WC Change Type"::Removed, IsHighRisk);

        // An empty table has no captured fields, so a field check would only give false warnings.
        if (OldRecords.Count() = 0) or (NewRecords.Count() = 0) then
            exit;
        foreach FieldNo in NewFields.Keys() do
            if not OldFields.ContainsKey(FieldNo) then
                AddNotCompared(ComparisonNo, NewTable, NewFields.Get(FieldNo), StrSubstNo(FieldNotInTxt, OldSourceName));
        foreach FieldNo in OldFields.Keys() do
            if not NewFields.ContainsKey(FieldNo) then
                AddNotCompared(ComparisonNo, NewTable, OldFields.Get(FieldNo), StrSubstNo(FieldNotInTxt, NewSourceName));
    end;

    local procedure FilterValues(var SnapshotValue: Record "WC Snapshot Value"; SnapshotTable: Record "WC Snapshot Table")
    begin
        SnapshotValue.SetCurrentKey("Snapshot No.", "Table ID", "Entry No.");
        SnapshotValue.SetRange("Snapshot No.", SnapshotTable."Snapshot No.");
        SnapshotValue.SetRange("Table ID", SnapshotTable."Table ID");
    end;

    local procedure GetEntryKey(FieldNo: Integer; RecordKey: Text): Text
    begin
        exit(Format(FieldNo, 0, 9) + '|' + RecordKey);
    end;

    local procedure AddValueChange(ComparisonNo: Integer; SnapshotTable: Record "WC Snapshot Table"; OldValue: Record "WC Snapshot Value"; NewValue: Record "WC Snapshot Value")
    var
        Difference: Record "WC Difference";
    begin
        InitDifference(Difference, ComparisonNo, SnapshotTable);
        Difference."Change Type" := Difference."Change Type"::Changed;
        Difference."Record Key" := NewValue."Record Key";
        Difference."Field Name" := NewValue."Field Name";
        Difference."Old Value" := OldValue."Display Value";
        Difference."New Value" := NewValue."Display Value";
        Difference."High Risk" := OldValue."High Risk" or NewValue."High Risk";
        Difference.Insert(true);
    end;

    local procedure AddRecordChange(ComparisonNo: Integer; SnapshotTable: Record "WC Snapshot Table"; RecordKey: Text; ChangeType: Enum "WC Change Type"; IsHighRisk: Boolean)
    var
        Difference: Record "WC Difference";
    begin
        InitDifference(Difference, ComparisonNo, SnapshotTable);
        Difference."Change Type" := ChangeType;
        Difference."Record Key" := CopyStr(RecordKey, 1, MaxStrLen(Difference."Record Key"));
        Difference."High Risk" := IsHighRisk;
        Difference.Insert(true);
    end;

    local procedure AddNotCompared(ComparisonNo: Integer; SnapshotTable: Record "WC Snapshot Table"; FieldName: Text; NoteText: Text)
    var
        Difference: Record "WC Difference";
    begin
        InitDifference(Difference, ComparisonNo, SnapshotTable);
        Difference."Change Type" := Difference."Change Type"::"Not Compared";
        Difference."Field Name" := CopyStr(FieldName, 1, MaxStrLen(Difference."Field Name"));
        Difference.Note := CopyStr(NoteText, 1, MaxStrLen(Difference.Note));
        Difference.Insert(true);
    end;

    local procedure InitDifference(var Difference: Record "WC Difference"; ComparisonNo: Integer; SnapshotTable: Record "WC Snapshot Table")
    begin
        Difference.Init();
        Difference."Comparison No." := ComparisonNo;
        Difference."Entry No." := NextEntryNo;
        Difference."Table ID" := SnapshotTable."Table ID";
        Difference."Table Name" := SnapshotTable."Table Name";
        NextEntryNo += 1;
    end;

    /// <summary>Old/New only makes sense for the same company over time. Otherwise show where each value came from.</summary>
    local procedure SetHeadings(var Comparison: Record "WC Comparison"; OldSnapshot: Record "WC Snapshot"; NewSnapshot: Record "WC Snapshot")
    begin
        if (OldSnapshot."Environment Name" = NewSnapshot."Environment Name") and (OldSnapshot."Company Name" = NewSnapshot."Company Name") then begin
            Comparison."Old Heading" := OldValueTxt;
            Comparison."New Heading" := NewValueTxt;
            OldSourceName := OldSnapshotTxt;
            NewSourceName := NewSnapshotTxt;
            exit;
        end;
        Comparison."Old Heading" := StrSubstNo(SourceTxt, OldSnapshot."Environment Name", OldSnapshot."Company Name");
        Comparison."New Heading" := StrSubstNo(SourceTxt, NewSnapshot."Environment Name", NewSnapshot."Company Name");

        // Name only the part that is different.
        case true of
            OldSnapshot."Company Name" = NewSnapshot."Company Name":
                begin
                    Comparison."Old Source" := OldSnapshot."Environment Name";
                    Comparison."New Source" := NewSnapshot."Environment Name";
                end;
            OldSnapshot."Environment Name" = NewSnapshot."Environment Name":
                begin
                    Comparison."Old Source" := OldSnapshot."Company Name";
                    Comparison."New Source" := NewSnapshot."Company Name";
                end;
            else begin
                Comparison."Old Source" := Comparison."Old Heading";
                Comparison."New Source" := Comparison."New Heading";
            end;
        end;
        OldSourceName := Comparison."Old Source";
        NewSourceName := Comparison."New Source";
    end;

    local procedure GetTitle(Snapshot: Record "WC Snapshot"): Text[250]
    begin
        exit(CopyStr(StrSubstNo(SnapshotTitleTxt, Snapshot."No.", Snapshot."Environment Name", Snapshot."Company Name", Snapshot."Taken At", Snapshot.Description), 1, 250));
    end;
}

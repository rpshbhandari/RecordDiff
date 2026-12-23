codeunit 80900 "WC Setup Mgt."
{
    Access = Internal;

    var
        TableNotSupportedErr: Label 'Table %1 cannot be compared. Choose an ordinary table that stores data in Business Central.', Comment = '%1 = table ID';
        LastEntryNoTok: Label 'LastEntryNo', Locked = true;

    procedure CheckTableCanBeCompared(TableId: Integer)
    begin
        if not CanBeCompared(TableId) then
            Error(TableNotSupportedErr, TableId);
    end;

    procedure CanBeCompared(TableId: Integer): Boolean
    var
        TableMetadata: Record "Table Metadata";
    begin
        if (TableId <= 0) or (TableId >= 2000000000) then
            exit(false);
        if not TableMetadata.Get(TableId) then
            exit(false);
        exit((TableMetadata.TableType = TableMetadata.TableType::Normal) and (TableMetadata.ObsoleteState <> TableMetadata.ObsoleteState::Removed));
    end;

    procedure IsPerCompany(TableId: Integer): Boolean
    var
        TableMetadata: Record "Table Metadata";
    begin
        TableMetadata.Get(TableId);
        exit(TableMetadata.DataPerCompany);
    end;

    /// <summary>Ordinary stored fields only: no FlowFields, pictures, BLOBs or removed fields.</summary>
    procedure FilterComparableFields(var FieldRec: Record Field; TableId: Integer)
    begin
        FieldRec.Reset();
        FieldRec.SetRange(TableNo, TableId);
        FieldRec.SetFilter("No.", '<%1', 2000000000);
        FieldRec.SetRange(Class, FieldRec.Class::Normal);
        FieldRec.SetRange(Enabled, true);
        FieldRec.SetFilter(ObsoleteState, '<>%1', FieldRec.ObsoleteState::Removed);
        FieldRec.SetFilter(Type, '<>%1&<>%2&<>%3', FieldRec.Type::BLOB, FieldRec.Type::Media, FieldRec.Type::MediaSet);
    end;

    /// <summary>Fields that change on their own (last-used numbers, timestamps, internal IDs) would only add noise.</summary>
    procedure AddDefaultIgnoredFields(TableId: Integer)
    var
        FieldRec: Record Field;
        IgnoredField: Record "WC Ignored Field";
    begin
        FilterComparableFields(FieldRec, TableId);
        FieldRec.SetRange(IsPartOfPrimaryKey, false);
        if FieldRec.FindSet() then
            repeat
                if IsNoiseField(FieldRec) then
                    if not IgnoredField.Get(TableId, FieldRec."No.") then begin
                        IgnoredField.Init();
                        IgnoredField."Table ID" := TableId;
                        IgnoredField."Field No." := FieldRec."No.";
                        IgnoredField.Insert(true);
                    end;
            until FieldRec.Next() = 0;
    end;

    /// <summary>For upgrades: adds only the counter field that 1.0 missed, so fields the user chose to compare stay compared.</summary>
    procedure IgnoreCounterFields()
    var
        SetupTable: Record "WC Setup Table";
        FieldRec: Record Field;
        IgnoredField: Record "WC Ignored Field";
    begin
        if SetupTable.FindSet() then
            repeat
                FilterComparableFields(FieldRec, SetupTable."Table ID");
                FieldRec.SetRange(FieldName, LastEntryNoTok);
                if FieldRec.FindFirst() then
                    if not IgnoredField.Get(SetupTable."Table ID", FieldRec."No.") then begin
                        IgnoredField.Init();
                        IgnoredField."Table ID" := SetupTable."Table ID";
                        IgnoredField."Field No." := FieldRec."No.";
                        IgnoredField.Insert(true);
                    end;
            until SetupTable.Next() = 0;
    end;

    local procedure IsNoiseField(FieldRec: Record Field): Boolean
    begin
        if FieldRec.Type = FieldRec.Type::GUID then
            exit(true);
        exit(FieldRec.FieldName.StartsWith('Last ') or (FieldRec.FieldName in ['Sequence Name', LastEntryNoTok]));
    end;

    procedure AddDefaultTables()
    begin
        // Posting setup decides which G/L accounts are used, so any change is high risk.
        AddTable(Database::"General Posting Setup", true);
        AddTable(Database::"VAT Posting Setup", true);
        AddTable(Database::"Inventory Posting Setup", true);
        AddTable(Database::"Customer Posting Group", true);
        AddTable(Database::"Vendor Posting Group", true);
        AddTable(Database::"Bank Account Posting Group", true);
        AddTable(Database::"FA Posting Group", true);
        AddTable(Database::"General Ledger Setup", true);
        AddTable(Database::"G/L Account", false);
        AddTable(Database::"Gen. Business Posting Group", false);
        AddTable(Database::"Gen. Product Posting Group", false);
        AddTable(Database::"VAT Business Posting Group", false);
        AddTable(Database::"VAT Product Posting Group", false);
        AddTable(Database::"Inventory Posting Group", false);
        AddTable(Database::"No. Series", false);
        AddTable(Database::"No. Series Line", false);
        AddTable(Database::"Payment Terms", false);
        AddTable(Database::"Payment Method", false);
        AddTable(Database::Currency, false);
        AddTable(Database::Dimension, false);
        AddTable(Database::"Source Code Setup", false);
        AddTable(Database::"User Setup", false);
        AddTable(Database::"Sales & Receivables Setup", false);
        AddTable(Database::"Purchases & Payables Setup", false);
        AddTable(Database::"Inventory Setup", false);
        AddTable(Database::"FA Setup", false);
    end;

    local procedure AddTable(TableId: Integer; HighRisk: Boolean)
    var
        SetupTable: Record "WC Setup Table";
    begin
        if SetupTable.Get(TableId) or not CanBeCompared(TableId) then
            exit;
        SetupTable.Init();
        SetupTable."Table ID" := TableId;
        SetupTable."High Risk" := HighRisk;
        SetupTable.Insert(true);
    end;
}

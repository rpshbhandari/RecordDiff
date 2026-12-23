table 80902 "WC Snapshot"
{
    Caption = 'Setup Snapshot';
    DataClassification = CustomerContent;
    DataPerCompany = false;
    LookupPageId = "WC Snapshots";
    DrillDownPageId = "WC Snapshots";

    fields
    {
        field(1; "No."; Integer)
        {
            Caption = 'No.';
            AutoIncrement = true;
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description';
        }
        field(3; "Company Name"; Text[30])
        {
            Caption = 'Company';
        }
        field(4; "Environment Name"; Text[100])
        {
            Caption = 'Environment';
        }
        field(5; "Taken At"; DateTime)
        {
            Caption = 'Taken At';
        }
        field(6; "Taken By"; Code[50])
        {
            Caption = 'Taken By';
            DataClassification = EndUserIdentifiableInformation;
        }
        field(7; Imported; Boolean)
        {
            Caption = 'Imported';
        }
        field(8; "No. of Tables"; Integer)
        {
            Caption = 'Tables';
            FieldClass = FlowField;
            CalcFormula = count("WC Snapshot Table" where("Snapshot No." = field("No."), Captured = const(true)));
            Editable = false;
        }
        field(9; "No. of Skipped Tables"; Integer)
        {
            Caption = 'Skipped Tables';
            FieldClass = FlowField;
            CalcFormula = count("WC Snapshot Table" where("Snapshot No." = field("No."), Captured = const(false)));
            Editable = false;
        }
        /// <summary>The snapshot as JSON. Filled only when another environment asks for it.</summary>
        field(10; Content; Blob)
        {
            Caption = 'Content';
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    fieldgroups
    {
        fieldgroup(DropDown; "No.", Description, "Company Name", "Taken At") { }
    }

    trigger OnDelete()
    var
        SnapshotTable: Record "WC Snapshot Table";
        SnapshotValue: Record "WC Snapshot Value";
    begin
        SnapshotTable.SetRange("Snapshot No.", "No.");
        SnapshotTable.DeleteAll();
        SnapshotValue.SetRange("Snapshot No.", "No.");
        SnapshotValue.DeleteAll();
    end;
}

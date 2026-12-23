table 80904 "WC Snapshot Value"
{
    Caption = 'Snapshot Value';
    DataClassification = CustomerContent;
    DataPerCompany = false;

    fields
    {
        field(1; "Snapshot No."; Integer)
        {
            Caption = 'Snapshot No.';
            TableRelation = "WC Snapshot";
        }
        field(2; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
        }
        field(3; "Table ID"; Integer)
        {
            Caption = 'Table ID';
        }
        field(4; "Record Key"; Text[1024])
        {
            Caption = 'Record';
        }
        field(5; "Field No."; Integer)
        {
            Caption = 'Field No.';
        }
        field(6; "Field Name"; Text[250])
        {
            Caption = 'Field';
        }
        /// <summary>Language-independent value. This is what gets compared.</summary>
        field(7; "Raw Value"; Text[2048])
        {
            Caption = 'Raw Value';
        }
        /// <summary>Value as the user who took the snapshot sees it. Shown, never compared.</summary>
        field(8; "Display Value"; Text[2048])
        {
            Caption = 'Value';
        }
        field(9; "High Risk"; Boolean)
        {
            Caption = 'High Risk';
        }
    }

    keys
    {
        key(PK; "Snapshot No.", "Entry No.") { Clustered = true; }
        key(TableKey; "Snapshot No.", "Table ID", "Entry No.") { }
    }
}

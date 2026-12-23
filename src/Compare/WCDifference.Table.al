table 80906 "WC Difference"
{
    Caption = 'Setup Difference';
    DataClassification = CustomerContent;
    DataPerCompany = false;
    LookupPageId = "WC Differences";
    DrillDownPageId = "WC Differences";

    fields
    {
        field(1; "Comparison No."; Integer)
        {
            Caption = 'Comparison No.';
            TableRelation = "WC Comparison";
        }
        field(2; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
        }
        field(3; "Table ID"; Integer)
        {
            Caption = 'Table ID';
        }
        field(4; "Table Name"; Text[249])
        {
            Caption = 'Table';
        }
        field(5; "Record Key"; Text[1024])
        {
            Caption = 'Record';
        }
        field(6; "Change Type"; Enum "WC Change Type")
        {
            Caption = 'Change';
        }
        field(7; "Field Name"; Text[250])
        {
            Caption = 'Field';
        }
        field(8; "Old Value"; Text[2048])
        {
            Caption = 'Old Value';
        }
        field(9; "New Value"; Text[2048])
        {
            Caption = 'New Value';
        }
        field(10; "High Risk"; Boolean)
        {
            Caption = 'High Risk';
        }
        field(11; Note; Text[250])
        {
            Caption = 'Note';
        }
    }

    keys
    {
        key(PK; "Comparison No.", "Entry No.") { Clustered = true; }
        key(Risk; "Comparison No.", "High Risk", "Table ID") { }
    }
}

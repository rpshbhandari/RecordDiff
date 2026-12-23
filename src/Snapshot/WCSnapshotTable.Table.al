table 80903 "WC Snapshot Table"
{
    Caption = 'Snapshot Table';
    DataClassification = CustomerContent;
    DataPerCompany = false;

    fields
    {
        field(1; "Snapshot No."; Integer)
        {
            Caption = 'Snapshot No.';
            TableRelation = "WC Snapshot";
        }
        field(2; "Table ID"; Integer)
        {
            Caption = 'Table ID';
        }
        field(3; "Table Name"; Text[249])
        {
            Caption = 'Table';
        }
        field(4; Captured; Boolean)
        {
            Caption = 'Captured';
        }
        field(5; "Skipped Reason"; Text[250])
        {
            Caption = 'Skipped Reason';
        }
        field(6; "No. of Records"; Integer)
        {
            Caption = 'Records';
        }
        field(7; "High Risk"; Boolean)
        {
            Caption = 'High Risk';
        }
    }

    keys
    {
        key(PK; "Snapshot No.", "Table ID") { Clustered = true; }
    }
}

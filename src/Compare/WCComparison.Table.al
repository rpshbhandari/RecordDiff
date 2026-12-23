table 80905 "WC Comparison"
{
    Caption = 'Setup Comparison';
    DataClassification = CustomerContent;
    DataPerCompany = false;

    fields
    {
        field(1; "No."; Integer)
        {
            Caption = 'No.';
            AutoIncrement = true;
        }
        field(2; "Old Snapshot"; Text[250])
        {
            Caption = 'Old Snapshot';
        }
        field(3; "New Snapshot"; Text[250])
        {
            Caption = 'New Snapshot';
        }
        field(4; "Compared At"; DateTime)
        {
            Caption = 'Compared At';
        }
        field(5; "Compared By"; Code[50])
        {
            Caption = 'Compared By';
            DataClassification = EndUserIdentifiableInformation;
        }
        /// <summary>Column heading for values from the old snapshot, for example "Production / CRONUS".</summary>
        field(9; "Old Heading"; Text[150])
        {
            Caption = 'Old Heading';
        }
        field(10; "New Heading"; Text[150])
        {
            Caption = 'New Heading';
        }
        /// <summary>Short name of where the old snapshot came from. Blank when both came from the same company.</summary>
        field(11; "Old Source"; Text[150])
        {
            Caption = 'Old Source';
        }
        field(12; "New Source"; Text[150])
        {
            Caption = 'New Source';
        }
        field(6; "No. of Differences"; Integer)
        {
            Caption = 'Differences';
            FieldClass = FlowField;
            CalcFormula = count("WC Difference" where("Comparison No." = field("No."), "Change Type" = filter(<> "Not Compared")));
            Editable = false;
        }
        field(7; "No. of High Risk"; Integer)
        {
            Caption = 'High Risk';
            FieldClass = FlowField;
            CalcFormula = count("WC Difference" where("Comparison No." = field("No."), "High Risk" = const(true)));
            Editable = false;
        }
        field(8; "No. Not Compared"; Integer)
        {
            Caption = 'Not Compared';
            FieldClass = FlowField;
            CalcFormula = count("WC Difference" where("Comparison No." = field("No."), "Change Type" = const("Not Compared")));
            Editable = false;
        }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnDelete()
    var
        Difference: Record "WC Difference";
    begin
        Difference.SetRange("Comparison No.", "No.");
        Difference.DeleteAll();
    end;
}

table 80900 "WC Setup Table"
{
    Caption = 'Compared Setup Table';
    DataClassification = SystemMetadata;
    DataPerCompany = false;
    LookupPageId = "WC Setup Tables";
    DrillDownPageId = "WC Setup Tables";

    fields
    {
        field(1; "Table ID"; Integer)
        {
            Caption = 'Table ID';
            NotBlank = true;
            TableRelation = AllObjWithCaption."Object ID" where("Object Type" = const(Table));

            trigger OnValidate()
            var
                SetupMgt: Codeunit "WC Setup Mgt.";
            begin
                SetupMgt.CheckTableCanBeCompared("Table ID");
            end;
        }
        field(2; "Table Caption"; Text[249])
        {
            Caption = 'Table';
            FieldClass = FlowField;
            CalcFormula = lookup(AllObjWithCaption."Object Caption" where("Object Type" = const(Table), "Object ID" = field("Table ID")));
            Editable = false;
        }
        field(3; Enabled; Boolean)
        {
            Caption = 'Enabled';
            InitValue = true;
        }
        field(4; "High Risk"; Boolean)
        {
            Caption = 'High Risk';
        }
    }

    keys
    {
        key(PK; "Table ID") { Clustered = true; }
    }

    trigger OnInsert()
    var
        SetupMgt: Codeunit "WC Setup Mgt.";
    begin
        SetupMgt.AddDefaultIgnoredFields("Table ID");
    end;

    trigger OnDelete()
    var
        IgnoredField: Record "WC Ignored Field";
    begin
        IgnoredField.SetRange("Table ID", "Table ID");
        IgnoredField.DeleteAll();
    end;
}

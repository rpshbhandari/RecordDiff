table 80901 "WC Ignored Field"
{
    Caption = 'Ignored Field';
    DataClassification = SystemMetadata;
    DataPerCompany = false;

    fields
    {
        field(1; "Table ID"; Integer)
        {
            Caption = 'Table ID';
            NotBlank = true;
            TableRelation = "WC Setup Table";
        }
        field(2; "Field No."; Integer)
        {
            Caption = 'Field No.';
            NotBlank = true;
            TableRelation = Field."No." where(TableNo = field("Table ID"));
        }
        field(3; "Field Caption"; Text[250])
        {
            Caption = 'Field';
            FieldClass = FlowField;
            CalcFormula = lookup(Field."Field Caption" where(TableNo = field("Table ID"), "No." = field("Field No.")));
            Editable = false;
        }
    }

    keys
    {
        key(PK; "Table ID", "Field No.") { Clustered = true; }
    }
}

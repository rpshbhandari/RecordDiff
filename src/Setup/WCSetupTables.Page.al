page 80900 "WC Setup Tables"
{
    ApplicationArea = All;
    Caption = 'RecordDiff - Setup Tables';
    PageType = List;
    SourceTable = "WC Setup Table";
    UsageCategory = Administration;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Tables)
            {
                field("Table ID"; Rec."Table ID")
                {
                    ToolTip = 'Specifies the table to include in snapshots.';
                }
                field("Table Caption"; Rec."Table Caption")
                {
                    ToolTip = 'Specifies the name of the table.';
                }
                field(Enabled; Rec.Enabled)
                {
                    ToolTip = 'Specifies whether new snapshots include this table.';
                }
                field("High Risk"; Rec."High Risk")
                {
                    ToolTip = 'Specifies whether every difference in this table is marked as high risk. Differences in G/L account fields are always high risk.';
                }
            }
        }
    }

    actions
    {
        area(Navigation)
        {
            action(IgnoredFields)
            {
                Caption = 'Ignored Fields';
                Image = FilterLines;
                RunObject = page "WC Ignored Fields";
                RunPageLink = "Table ID" = field("Table ID");
                ToolTip = 'View or change the fields that are left out of snapshots of this table.';
            }
        }
        area(Processing)
        {
            action(AddDefaults)
            {
                Caption = 'Add Default Tables';
                Image = Setup;
                ToolTip = 'Add the standard finance and posting setup tables that are missing from the list.';

                trigger OnAction()
                var
                    SetupMgt: Codeunit "WC Setup Mgt.";
                begin
                    SetupMgt.AddDefaultTables();
                    CurrPage.Update(false);
                end;
            }
        }
        area(Promoted)
        {
            actionref(IgnoredFieldsRef; IgnoredFields) { }
            actionref(AddDefaultsRef; AddDefaults) { }
        }
    }
}

page 80904 "WC Snapshot Tables"
{
    ApplicationArea = All;
    Caption = 'Snapshot Tables';
    PageType = List;
    SourceTable = "WC Snapshot Table";
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Tables)
            {
                field("Table ID"; Rec."Table ID")
                {
                    ToolTip = 'Specifies the ID of the table.';
                }
                field("Table Name"; Rec."Table Name")
                {
                    ToolTip = 'Specifies the name of the table.';
                }
                field("No. of Records"; Rec."No. of Records")
                {
                    ToolTip = 'Specifies how many records were captured.';
                }
                field(Captured; Rec.Captured)
                {
                    ToolTip = 'Specifies whether the table was captured.';
                }
                field("Skipped Reason"; Rec."Skipped Reason")
                {
                    ToolTip = 'Specifies why the table was not captured.';
                }
            }
        }
    }
}

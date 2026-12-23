page 80905 "WC Comparisons"
{
    ApplicationArea = All;
    Caption = 'RecordDiff - Comparisons';
    PageType = List;
    SourceTable = "WC Comparison";
    SourceTableView = sorting("No.") order(descending);
    UsageCategory = History;
    InsertAllowed = false;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Comparisons)
            {
                field("No."; Rec."No.")
                {
                    ToolTip = 'Specifies the number of the comparison.';
                }
                field("Old Snapshot"; Rec."Old Snapshot")
                {
                    ToolTip = 'Specifies the snapshot that was taken first.';
                }
                field("New Snapshot"; Rec."New Snapshot")
                {
                    ToolTip = 'Specifies the snapshot that was taken last.';
                }
                field("No. of Differences"; Rec."No. of Differences")
                {
                    ToolTip = 'Specifies how many differences were found. Choose the number to see them.';
                }
                field("No. of High Risk"; Rec."No. of High Risk")
                {
                    ToolTip = 'Specifies how many differences are high risk.';
                }
                field("No. Not Compared"; Rec."No. Not Compared")
                {
                    ToolTip = 'Specifies how many tables or fields were captured in only one of the snapshots.';
                }
                field("Compared At"; Rec."Compared At")
                {
                    ToolTip = 'Specifies when the comparison was made.';
                }
                field("Compared By"; Rec."Compared By")
                {
                    ToolTip = 'Specifies who made the comparison.';
                }
            }
        }
    }
}

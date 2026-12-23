page 80901 "WC Ignored Fields"
{
    ApplicationArea = All;
    Caption = 'RecordDiff - Ignored Fields';
    PageType = List;
    SourceTable = "WC Ignored Field";
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Fields)
            {
                field("Table ID"; Rec."Table ID")
                {
                    ToolTip = 'Specifies the table that the field belongs to.';
                }
                field("Field No."; Rec."Field No.")
                {
                    ToolTip = 'Specifies the field to leave out of snapshots.';
                }
                field("Field Caption"; Rec."Field Caption")
                {
                    ToolTip = 'Specifies the name of the field.';
                }
            }
        }
    }
}

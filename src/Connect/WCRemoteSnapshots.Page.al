page 80909 "WC Remote Snapshots"
{
    ApplicationArea = All;
    Caption = 'Snapshots in the Other Environment';
    PageType = List;
    SourceTable = "WC Snapshot";
    SourceTableTemporary = true;
    SourceTableView = sorting("No.") order(descending);
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Snapshots)
            {
                field("No."; Rec."No.")
                {
                    ToolTip = 'Specifies the number of the snapshot in the other environment.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies the description of the snapshot.';
                }
                field("Company Name"; Rec."Company Name")
                {
                    ToolTip = 'Specifies the company that the setup was captured from.';
                }
                field("Taken At"; Rec."Taken At")
                {
                    ToolTip = 'Specifies when the snapshot was taken.';
                }
            }
        }
    }

    internal procedure SetSnapshots(var TempSnapshot: Record "WC Snapshot" temporary)
    begin
        Rec.Copy(TempSnapshot, true);
    end;
}

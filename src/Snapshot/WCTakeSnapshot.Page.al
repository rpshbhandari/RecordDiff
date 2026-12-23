page 80902 "WC Take Snapshot"
{
    ApplicationArea = All;
    Caption = 'Take Snapshot';
    PageType = StandardDialog;

    layout
    {
        area(Content)
        {
            field(DescriptionField; SnapshotDescription)
            {
                Caption = 'Description';
                ToolTip = 'Specifies a name that helps you recognize the snapshot, for example Before upgrade.';
            }
            field(CompanyField; FromCompany)
            {
                Caption = 'Company';
                TableRelation = Company.Name;
                ToolTip = 'Specifies the company to capture setup from. You need access to that company.';
            }
        }
    }

    trigger OnOpenPage()
    begin
        FromCompany := CopyStr(CompanyName(), 1, MaxStrLen(FromCompany));
    end;

    var
        SnapshotDescription: Text[100];
        FromCompany: Text[30];

    procedure GetDescription(): Text[100]
    begin
        exit(SnapshotDescription);
    end;

    procedure GetCompany(): Text[30]
    begin
        exit(FromCompany);
    end;
}

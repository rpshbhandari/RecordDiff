page 80908 "WC Get Snapshot"
{
    ApplicationArea = All;
    Caption = 'Get from Environment';
    PageType = StandardDialog;

    layout
    {
        area(Content)
        {
            field(EnvironmentField; EnvironmentName)
            {
                Caption = 'Environment';
                TableRelation = "WC Connection";
                ToolTip = 'Specifies the environment to get the snapshot from. Add environments on the RecordDiff - Connections page.';

                trigger OnValidate()
                begin
                    ClearExisting();
                end;
            }
            field(CompanyField; FromCompany)
            {
                Caption = 'Company';
                ToolTip = 'Specifies the company in the other environment.';

                trigger OnLookup(var Text: Text): Boolean
                begin
                    exit(LookupCompany(Text));
                end;

                trigger OnValidate()
                begin
                    ClearExisting();
                end;
            }
            field(TakeNewField; TakeNew)
            {
                Caption = 'Take a new snapshot';
                ToolTip = 'Specifies whether to capture the setup as it is now. Turn it off to choose a snapshot that was taken earlier.';

                trigger OnValidate()
                begin
                    ClearExisting();
                end;
            }
            field(DescriptionField; SnapshotDescription)
            {
                Caption = 'Description';
                Enabled = TakeNew;
                ToolTip = 'Specifies a name for the new snapshot.';
            }
            field(ExistingField; ExistingTitle)
            {
                Caption = 'Earlier snapshot';
                Editable = false;
                Enabled = not TakeNew;
                ToolTip = 'Specifies the snapshot to get when you are not taking a new one.';

                trigger OnAssistEdit()
                begin
                    LookupSnapshot();
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Connection: Record "WC Connection";
    begin
        TakeNew := true;
        FromCompany := CopyStr(CompanyName(), 1, MaxStrLen(FromCompany));
        if Connection.Count() = 1 then
            if Connection.FindFirst() then
                EnvironmentName := Connection."Environment Name";
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        if CloseAction <> Action::OK then
            exit(true);
        CheckSource();
        if not TakeNew and IsNullGuid(ExistingId) then
            Error(ChooseSnapshotErr);
        exit(true);
    end;

    var
        EnvironmentName: Text[100];
        FromCompany: Text[30];
        SnapshotDescription: Text[100];
        ExistingTitle: Text;
        ExistingId: Guid;
        TakeNew: Boolean;
        ExistingTitleTxt: Label '%1 - %2 (%3)', Comment = '%1 = number, %2 = date and time, %3 = description', Locked = true;
        ChooseEnvironmentErr: Label 'Choose an environment.';
        ChooseCompanyErr: Label 'Choose a company.';
        ChooseSnapshotErr: Label 'Choose an earlier snapshot, or turn on Take a new snapshot.';

    /// <summary>Gets the chosen snapshot and returns its number in this environment.</summary>
    internal procedure GetSnapshot(): Integer
    var
        Connection: Record "WC Connection";
        EnvironmentClient: Codeunit "WC Environment Client";
    begin
        Connection.Get(EnvironmentName);
        if TakeNew then
            exit(EnvironmentClient.GetNewSnapshot(Connection, FromCompany, SnapshotDescription));
        exit(EnvironmentClient.GetExistingSnapshot(Connection, FromCompany, ExistingId));
    end;

    local procedure LookupCompany(var CompanyText: Text): Boolean
    var
        Connection: Record "WC Connection";
        TempCompany: Record "Name/Value Buffer" temporary;
        EnvironmentClient: Codeunit "WC Environment Client";
        CompanyLookup: Page "Name/Value Lookup";
        CompanyNames: List of [Text];
        RemoteCompany: Text;
    begin
        if EnvironmentName = '' then
            Error(ChooseEnvironmentErr);
        Connection.Get(EnvironmentName);
        CompanyNames := EnvironmentClient.GetCompanyNames(Connection);
        foreach RemoteCompany in CompanyNames do
            CompanyLookup.AddItem(CopyStr(RemoteCompany, 1, 250), '');
        CompanyLookup.LookupMode(true);
        if CompanyLookup.RunModal() <> Action::LookupOK then
            exit(false);
        CompanyLookup.GetRecord(TempCompany);
        CompanyText := TempCompany.Name;
        exit(true);
    end;

    local procedure LookupSnapshot()
    var
        Connection: Record "WC Connection";
        TempSnapshot: Record "WC Snapshot" temporary;
        EnvironmentClient: Codeunit "WC Environment Client";
        RemoteSnapshots: Page "WC Remote Snapshots";
    begin
        CheckSource();
        Connection.Get(EnvironmentName);
        EnvironmentClient.GetSnapshots(Connection, FromCompany, TempSnapshot);
        RemoteSnapshots.SetSnapshots(TempSnapshot);
        RemoteSnapshots.LookupMode(true);
        if RemoteSnapshots.RunModal() <> Action::LookupOK then
            exit;
        RemoteSnapshots.GetRecord(TempSnapshot);
        if TempSnapshot."No." = 0 then
            exit;
        ExistingId := TempSnapshot.SystemId;
        ExistingTitle := StrSubstNo(ExistingTitleTxt, TempSnapshot."No.", TempSnapshot."Taken At", TempSnapshot.Description);
    end;

    local procedure CheckSource()
    begin
        if EnvironmentName = '' then
            Error(ChooseEnvironmentErr);
        if FromCompany = '' then
            Error(ChooseCompanyErr);
    end;

    local procedure ClearExisting()
    begin
        Clear(ExistingId);
        ExistingTitle := '';
    end;
}

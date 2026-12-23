page 80903 "WC Snapshots"
{
    ApplicationArea = All;
    Caption = 'RecordDiff - Snapshots';
    AdditionalSearchTerms = 'compare setup, setup differences, setup snapshot';
    PageType = List;
    SourceTable = "WC Snapshot";
    SourceTableView = sorting("No.") order(descending);
    UsageCategory = Administration;
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Snapshots)
            {
                field("No."; Rec."No.")
                {
                    Editable = false;
                    ToolTip = 'Specifies the number of the snapshot.';
                }
                field(Description; Rec.Description)
                {
                    ToolTip = 'Specifies a name that helps you recognize the snapshot.';
                }
                field("Company Name"; Rec."Company Name")
                {
                    Editable = false;
                    ToolTip = 'Specifies the company that the setup was captured from.';
                }
                field("Environment Name"; Rec."Environment Name")
                {
                    Editable = false;
                    ToolTip = 'Specifies the environment that the setup was captured from.';
                }
                field("Taken At"; Rec."Taken At")
                {
                    Editable = false;
                    ToolTip = 'Specifies when the snapshot was taken.';
                }
                field("Taken By"; Rec."Taken By")
                {
                    Editable = false;
                    ToolTip = 'Specifies who took the snapshot.';
                }
                field("No. of Tables"; Rec."No. of Tables")
                {
                    DrillDownPageId = "WC Snapshot Tables";
                    ToolTip = 'Specifies how many tables were captured.';
                }
                field("No. of Skipped Tables"; Rec."No. of Skipped Tables")
                {
                    DrillDownPageId = "WC Snapshot Tables";
                    ToolTip = 'Specifies how many tables could not be captured. Choose the number to see why.';
                }
                field(Imported; Rec.Imported)
                {
                    Editable = false;
                    ToolTip = 'Specifies whether the snapshot came from a file or from another environment.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TakeSnapshot)
            {
                Caption = 'Take Snapshot';
                Image = Camera;
                ToolTip = 'Capture the current setup of a company.';

                trigger OnAction()
                var
                    SnapshotMgt: Codeunit "WC Snapshot Mgt.";
                    TakeSnapshotPage: Page "WC Take Snapshot";
                begin
                    if TakeSnapshotPage.RunModal() <> Action::OK then
                        exit;
                    if Rec.Get(SnapshotMgt.TakeSnapshot(TakeSnapshotPage.GetDescription(), TakeSnapshotPage.GetCompany())) then;
                    CurrPage.Update(false);
                end;
            }
            action(Compare)
            {
                Caption = 'Compare Selected';
                Image = CompareCOA;
                ToolTip = 'Select two snapshots, then choose this action to see what is different.';

                trigger OnAction()
                var
                    Snapshot: Record "WC Snapshot";
                    CompareMgt: Codeunit "WC Compare Mgt.";
                begin
                    CurrPage.SetSelectionFilter(Snapshot);
                    CompareMgt.CompareSelected(Snapshot);
                end;
            }
            action(ExportFile)
            {
                Caption = 'Export to File';
                Image = Export;
                ToolTip = 'Save the snapshot as a file so that you can import it in another environment.';

                trigger OnAction()
                var
                    SnapshotFile: Codeunit "WC Snapshot File";
                begin
                    SnapshotFile.Export(Rec);
                end;
            }
            action(ImportFile)
            {
                Caption = 'Import from File';
                Image = Import;
                ToolTip = 'Import a snapshot that was exported from another environment.';

                trigger OnAction()
                var
                    SnapshotFile: Codeunit "WC Snapshot File";
                begin
                    if Rec.Get(SnapshotFile.Import()) then;
                    CurrPage.Update(false);
                end;
            }
            action(GetFromEnvironment)
            {
                Caption = 'Get from Environment';
                Image = GetEntries;
                ToolTip = 'Get a snapshot directly from another environment, without a file.';

                trigger OnAction()
                var
                    GetSnapshotPage: Page "WC Get Snapshot";
                begin
                    if GetSnapshotPage.RunModal() <> Action::OK then
                        exit;
                    if Rec.Get(GetSnapshotPage.GetSnapshot()) then;
                    CurrPage.Update(false);
                end;
            }
        }
        area(Navigation)
        {
            action(Connections)
            {
                Caption = 'Connections';
                Image = LinkWeb;
                RunObject = page "WC Connections";
                ToolTip = 'Set up the environments that you can get snapshots from.';
            }
            action(Comparisons)
            {
                Caption = 'Comparisons';
                Image = History;
                RunObject = page "WC Comparisons";
                ToolTip = 'View earlier comparisons.';
            }
            action(SetupTables)
            {
                Caption = 'Setup Tables';
                Image = Setup;
                RunObject = page "WC Setup Tables";
                ToolTip = 'Choose which tables are captured.';
            }
        }
        area(Promoted)
        {
            actionref(TakeSnapshotRef; TakeSnapshot) { }
            actionref(CompareRef; Compare) { }
            actionref(GetFromEnvironmentRef; GetFromEnvironment) { }
            actionref(ExportFileRef; ExportFile) { }
            actionref(ImportFileRef; ImportFile) { }
            actionref(ComparisonsRef; Comparisons) { }
            actionref(SetupTablesRef; SetupTables) { }
            actionref(ConnectionsRef; Connections) { }
        }
    }
}

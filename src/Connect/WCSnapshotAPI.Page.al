/// <summary>The only API page. It hands over a whole snapshot, so new setup tables never need an API change.</summary>
page 80910 "WC Snapshot API"
{
    PageType = API;
    Caption = 'Setup Snapshot API', Locked = true;
    APIPublisher = 'rupeshBhandari';
    APIGroup = 'whatChanged';
    APIVersion = 'v1.0';
    EntityName = 'snapshot';
    EntitySetName = 'snapshots';
    SourceTable = "WC Snapshot";
    ODataKeyFields = SystemId;
    DelayedInsert = true;
    ModifyAllowed = false;
    DeleteAllowed = false;
    Extensible = false;

    layout
    {
        area(Content)
        {
            repeater(Snapshots)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id', Locked = true;
                    Editable = false;
                }
                field(number; Rec."No.")
                {
                    Caption = 'Number', Locked = true;
                    Editable = false;
                }
                field(description; Rec.Description)
                {
                    Caption = 'Description', Locked = true;
                }
                field(companyName; Rec."Company Name")
                {
                    Caption = 'Company Name', Locked = true;
                    Editable = false;
                }
                field(environmentName; Rec."Environment Name")
                {
                    Caption = 'Environment Name', Locked = true;
                    Editable = false;
                }
                field(takenAt; Rec."Taken At")
                {
                    Caption = 'Taken At', Locked = true;
                    Editable = false;
                }
                field(imported; Rec.Imported)
                {
                    Caption = 'Imported', Locked = true;
                    Editable = false;
                }
                field(snapshotContent; Rec.Content)
                {
                    Caption = 'Snapshot Content', Locked = true;
                    Editable = false;
                }
            }
        }
    }

    /// <summary>POST takes a new snapshot of the company in the URL.</summary>
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        SnapshotMgt: Codeunit "WC Snapshot Mgt.";
        SnapshotDescription: Text[100];
    begin
        SnapshotDescription := Rec.Description;
        Rec.Get(SnapshotMgt.TakeSnapshot(SnapshotDescription, CopyStr(CompanyName(), 1, 30)));
        exit(false);
    end;

    /// <summary>Writes the snapshot to the content field, which the caller then downloads.</summary>
    [ServiceEnabled]
    procedure prepareContent(var ActionContext: WebServiceActionContext)
    var
        SnapshotFile: Codeunit "WC Snapshot File";
    begin
        SnapshotFile.SaveContent(Rec);
        ActionContext.SetObjectType(ObjectType::Page);
        ActionContext.SetObjectId(Page::"WC Snapshot API");
        ActionContext.AddEntityKey(Rec.FieldNo(SystemId), Rec.SystemId);
        ActionContext.SetResultCode(WebServiceActionResultCode::Updated);
    end;
}

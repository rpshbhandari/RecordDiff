page 80907 "WC Connections"
{
    ApplicationArea = All;
    Caption = 'RecordDiff - Connections';
    PageType = List;
    SourceTable = "WC Connection";
    UsageCategory = Administration;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Connections)
            {
                field("Environment Name"; Rec."Environment Name")
                {
                    ToolTip = 'Specifies the name of the environment to get snapshots from, exactly as it is shown in the admin center.';
                }
                field("Client ID"; Rec."Client ID")
                {
                    ToolTip = 'Specifies the application (client) ID of the Microsoft Entra app registration.';
                }
                field(ClientSecretField; ClientSecretText)
                {
                    Caption = 'Client Secret';
                    ExtendedDatatype = Masked;
                    ToolTip = 'Specifies the client secret of the app registration. It is stored encrypted and cannot be read back.';

                    trigger OnValidate()
                    begin
                        SaveClientSecret();
                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(TestConnection)
            {
                Caption = 'Test Connection';
                Image = ValidateEmailLoggingSetup;
                ToolTip = 'Check that RecordDiff in the other environment can be reached with these details.';

                trigger OnAction()
                var
                    EnvironmentClient: Codeunit "WC Environment Client";
                begin
                    EnvironmentClient.TestConnection(Rec);
                    Message(ConnectionWorksMsg, Rec."Environment Name");
                end;
            }
        }
        area(Promoted)
        {
            actionref(TestConnectionRef; TestConnection) { }
        }
    }

    trigger OnAfterGetRecord()
    begin
        ShowClientSecret();
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        ClientSecretText := '';
    end;

    var
        [NonDebuggable]
        ClientSecretText: Text;
        HiddenSecretTok: Label '********', Locked = true;
        ConnectionWorksMsg: Label 'The connection to %1 works.', Comment = '%1 = environment name';

    [NonDebuggable]
    local procedure SaveClientSecret()
    var
        NewSecret: SecretText;
    begin
        if ClientSecretText = HiddenSecretTok then
            exit;
        Rec.TestField("Environment Name");
        NewSecret := ClientSecretText; // Saving a new line can refresh the page and clear the field.
        CurrPage.SaveRecord();
        Rec.SetClientSecret(NewSecret);
        ShowClientSecret();
    end;

    [NonDebuggable]
    local procedure ShowClientSecret()
    begin
        ClientSecretText := '';
        if Rec.HasClientSecret() then
            ClientSecretText := HiddenSecretTok;
    end;
}

table 80907 "WC Connection"
{
    Caption = 'Environment Connection';
    DataClassification = CustomerContent;
    DataPerCompany = false;
    LookupPageId = "WC Connections";
    DrillDownPageId = "WC Connections";

    fields
    {
        field(1; "Environment Name"; Text[100])
        {
            Caption = 'Environment';
            NotBlank = true;
        }
        field(2; "Client ID"; Guid)
        {
            Caption = 'Client ID';
        }
    }

    keys
    {
        key(PK; "Environment Name") { Clustered = true; }
    }

    trigger OnDelete()
    begin
        if HasClientSecret() then
            IsolatedStorage.Delete(GetSecretKey(), DataScope::Module);
    end;

    /// <summary>The secret goes to encrypted isolated storage, never to the table.</summary>
    [NonDebuggable]
    internal procedure SetClientSecret(NewSecret: SecretText)
    begin
        if NewSecret.IsEmpty() then begin
            if HasClientSecret() then
                IsolatedStorage.Delete(GetSecretKey(), DataScope::Module);
            exit;
        end;
        IsolatedStorage.SetEncrypted(GetSecretKey(), NewSecret, DataScope::Module);
    end;

    [NonDebuggable]
    internal procedure GetClientSecret() ClientSecret: SecretText
    begin
        if not IsolatedStorage.Get(GetSecretKey(), DataScope::Module, ClientSecret) then
            Error(NoSecretErr, "Environment Name");
    end;

    internal procedure HasClientSecret(): Boolean
    begin
        exit(IsolatedStorage.Contains(GetSecretKey(), DataScope::Module));
    end;

    local procedure GetSecretKey(): Text
    begin
        exit('ClientSecret-' + Format(SystemId, 0, 4));
    end;

    var
        NoSecretErr: Label 'Enter the client secret for %1 on the RecordDiff - Connections page first.', Comment = '%1 = environment name';
}

/// <summary>Calls the RecordDiff API in another environment of the same Microsoft Entra tenant.</summary>
codeunit 80905 "WC Environment Client"
{
    Access = Internal;

    var
        AccessToken: SecretText;
        EnvironmentUrl: Text;
        ConnectedEnvironment: Text;
        ApiHostTok: Label 'https://api.businesscentral.dynamics.com', Locked = true;
        EnvironmentUrlTok: Label '%1/v2.0/%2/%3/api', Comment = '%1 = host, %2 = tenant ID, %3 = environment', Locked = true;
        AuthorityTok: Label 'https://login.microsoftonline.com/%1/oauth2/v2.0/token', Comment = '%1 = tenant ID', Locked = true;
        CompaniesTok: Label '/rupeshBhandari/whatChanged/v1.0/companies', Locked = true;
        SnapshotsTok: Label '/rupeshBhandari/whatChanged/v1.0/companies(%1)/snapshots', Comment = '%1 = company ID', Locked = true;
        BearerTok: Label 'Bearer %1', Comment = '%1 = access token', Locked = true;
        ProgressMsg: Label 'Getting the snapshot from #1##############################', Comment = '#1 = environment name';
        SignInErr: Label 'Could not sign in for environment %1. Check the client ID and the client secret, and whether the secret has expired.', Comment = '%1 = environment name';
        BlockedErr: Label 'This environment blocks outgoing calls from RecordDiff. On the Extension Management page, choose RecordDiff, then Configure, and turn on Allow HttpClient Requests.';
        NoResponseErr: Label 'Environment %1 did not respond. Try again later.', Comment = '%1 = environment name';
        UnauthorizedErr: Label 'Environment %1 refused the sign-in. Check that the app is added and enabled on its Microsoft Entra Applications page, and that admin consent is granted.\\%2', Comment = '%1 = environment name, %2 = technical details';
        ForbiddenErr: Label 'The app has no permission in environment %1. Assign it the permission set WC API on the Microsoft Entra Applications page there.\\%2', Comment = '%1 = environment name, %2 = technical details';
        NotFoundErr: Label 'Environment %1, or RecordDiff in it, was not found. Check the environment name and that the same version of RecordDiff is installed there.\\%2', Comment = '%1 = environment name, %2 = technical details';
        RequestErr: Label 'Environment %1 returned error %2.\\%3', Comment = '%1 = environment name, %2 = status code, %3 = technical details';
        UnexpectedErr: Label 'Environment %1 returned an unexpected answer.', Comment = '%1 = environment name';
        CompanyNotFoundErr: Label 'Company %1 was not found in environment %2.', Comment = '%1 = company name, %2 = environment name';

    procedure TestConnection(Connection: Record "WC Connection")
    var
        Companies: Dictionary of [Text, Text];
        CompanyId: Text;
    begin
        Connect(Connection);
        Companies := GetCompanies();
        // Reading snapshots as well proves that the app is installed there and that the permission set is assigned.
        foreach CompanyId in Companies.Values() do begin
            GetJson(GetSnapshotsPath(CompanyId) + '?$top=1');
            exit;
        end;
        Error(UnexpectedErr, ConnectedEnvironment);
    end;

    procedure GetCompanyNames(Connection: Record "WC Connection"): List of [Text]
    begin
        Connect(Connection);
        exit(GetCompanies().Keys());
    end;

    /// <summary>Lists snapshots that were taken in that environment, not ones imported into it.</summary>
    procedure GetSnapshots(Connection: Record "WC Connection"; FromCompany: Text; var TempSnapshot: Record "WC Snapshot" temporary)
    var
        Token: JsonToken;
        Item: JsonObject;
    begin
        Connect(Connection);
        foreach Token in GetList(GetSnapshotsPath(GetCompanyId(FromCompany))) do begin
            Item := Token.AsObject();
            if (Item.GetText('companyName') = FromCompany) and not Item.GetBoolean('imported') then begin
                TempSnapshot.Init();
                TempSnapshot."No." := Item.GetInteger('number');
                TempSnapshot.Description := CopyStr(Item.GetText('description'), 1, MaxStrLen(TempSnapshot.Description));
                TempSnapshot."Company Name" := CopyStr(Item.GetText('companyName'), 1, MaxStrLen(TempSnapshot."Company Name"));
                TempSnapshot."Taken At" := Item.GetDateTime('takenAt');
                Evaluate(TempSnapshot.SystemId, Item.GetText('id'));
                TempSnapshot.Insert(false, true);
            end;
        end;
    end;

    procedure GetNewSnapshot(Connection: Record "WC Connection"; FromCompany: Text; SnapshotDescription: Text) SnapshotNo: Integer
    var
        Response: HttpResponseMessage;
        Body: JsonObject;
        SnapshotsPath: Text;
        Progress: Dialog;
    begin
        OpenProgress(Progress, Connection);
        Connect(Connection);
        SnapshotsPath := GetSnapshotsPath(GetCompanyId(FromCompany));
        Body.Add('description', SnapshotDescription);
        Send('POST', SnapshotsPath, Format(Body), Response);
        SnapshotNo := Download(SnapshotsPath, ReadObject(Response).GetText('id'));
        CloseProgress(Progress);
    end;

    procedure GetExistingSnapshot(Connection: Record "WC Connection"; FromCompany: Text; SnapshotId: Guid) SnapshotNo: Integer
    var
        Progress: Dialog;
    begin
        OpenProgress(Progress, Connection);
        Connect(Connection);
        SnapshotNo := Download(GetSnapshotsPath(GetCompanyId(FromCompany)), Format(SnapshotId, 0, 4).TrimStart('{').TrimEnd('}'));
        CloseProgress(Progress);
    end;

    local procedure Download(SnapshotsPath: Text; SnapshotId: Text): Integer
    var
        SnapshotFile: Codeunit "WC Snapshot File";
        PrepareResponse: HttpResponseMessage;
        ContentResponse: HttpResponseMessage;
        ContentInStream: InStream;
        SnapshotPath: Text;
    begin
        SnapshotPath := SnapshotsPath + '(' + SnapshotId + ')';
        Send('POST', SnapshotPath + '/Microsoft.NAV.prepareContent', '', PrepareResponse);
        Send('GET', SnapshotPath + '/snapshotContent', '', ContentResponse);
        ContentResponse.Content().ReadAs(ContentInStream);
        exit(SnapshotFile.ImportFromStream(ContentInStream));
    end;

    [NonDebuggable]
    local procedure Connect(Connection: Record "WC Connection")
    var
        AzureADTenant: Codeunit "Azure AD Tenant";
        OAuth2: Codeunit OAuth2;
        Uri: Codeunit Uri;
        Scopes: List of [Text];
        TenantId: Text;
    begin
        Connection.TestField("Client ID");
        ConnectedEnvironment := Connection."Environment Name";
        TenantId := AzureADTenant.GetAadTenantId();
        EnvironmentUrl := StrSubstNo(EnvironmentUrlTok, ApiHostTok, TenantId, Uri.EscapeDataString(Connection."Environment Name"));
        Scopes.Add(ApiHostTok + '/.default');
        Clear(AccessToken);
        if not OAuth2.AcquireTokenWithClientCredentials(
            Format(Connection."Client ID", 0, 4).TrimStart('{').TrimEnd('}'), Connection.GetClientSecret(),
            StrSubstNo(AuthorityTok, TenantId), '', Scopes, AccessToken)
        then
            Error(SignInErr, ConnectedEnvironment);
        if AccessToken.IsEmpty() then
            Error(SignInErr, ConnectedEnvironment);
    end;

    local procedure GetCompanies() Companies: Dictionary of [Text, Text]
    var
        Token: JsonToken;
    begin
        foreach Token in GetList(CompaniesTok) do
            Companies.Set(Token.AsObject().GetText('name'), Token.AsObject().GetText('id'));
    end;

    local procedure GetCompanyId(FromCompany: Text) CompanyId: Text
    begin
        if not GetCompanies().Get(FromCompany, CompanyId) then
            Error(CompanyNotFoundErr, FromCompany, ConnectedEnvironment);
    end;

    local procedure GetSnapshotsPath(CompanyId: Text): Text
    begin
        exit(StrSubstNo(SnapshotsTok, CompanyId));
    end;

    local procedure GetList(Path: Text): JsonArray
    var
        Token: JsonToken;
    begin
        if not GetJson(Path).Get('value', Token) then
            Error(UnexpectedErr, ConnectedEnvironment);
        exit(Token.AsArray());
    end;

    local procedure GetJson(Path: Text): JsonObject
    var
        Response: HttpResponseMessage;
    begin
        Send('GET', Path, '', Response);
        exit(ReadObject(Response));
    end;

    local procedure ReadObject(Response: HttpResponseMessage) Result: JsonObject
    var
        ResponseText: Text;
    begin
        Response.Content().ReadAs(ResponseText);
        if not Result.ReadFrom(ResponseText) then
            Error(UnexpectedErr, ConnectedEnvironment);
    end;

    [NonDebuggable]
    local procedure Send(Method: Text; Path: Text; Body: Text; var Response: HttpResponseMessage)
    var
        Client: HttpClient;
        Request: HttpRequestMessage;
        Content: HttpContent;
        ContentHeaders: HttpHeaders;
    begin
        Client.Timeout := 5 * 60 * 1000; // Taking a snapshot can be slow in a large company.
        Client.DefaultRequestHeaders().Add('Authorization', SecretStrSubstNo(BearerTok, AccessToken));
        Request.Method := Method;
        Request.SetRequestUri(EnvironmentUrl + Path);
        if Method = 'POST' then begin
            Content.WriteFrom(Body);
            Content.GetHeaders(ContentHeaders);
            if ContentHeaders.Contains('Content-Type') then
                ContentHeaders.Remove('Content-Type');
            ContentHeaders.Add('Content-Type', 'application/json');
            Request.Content := Content;
        end;

        if not Client.Send(Request, Response) then begin
            if Response.IsBlockedByEnvironment() then
                Error(BlockedErr);
            Error(NoResponseErr, ConnectedEnvironment);
        end;
        if not Response.IsSuccessStatusCode() then
            ShowError(Response);
    end;

    local procedure ShowError(Response: HttpResponseMessage)
    var
        Details: Text;
    begin
        Details := GetErrorDetails(Response);
        case Response.HttpStatusCode() of
            401:
                Error(UnauthorizedErr, ConnectedEnvironment, Details);
            403:
                Error(ForbiddenErr, ConnectedEnvironment, Details);
            404:
                Error(NotFoundErr, ConnectedEnvironment, Details);
            else
                Error(RequestErr, ConnectedEnvironment, Response.HttpStatusCode(), Details);
        end;
    end;

    local procedure GetErrorDetails(Response: HttpResponseMessage): Text
    var
        Root: JsonObject;
        Token: JsonToken;
        ResponseText: Text;
    begin
        if not Response.Content().ReadAs(ResponseText) then
            exit('');
        if Root.ReadFrom(ResponseText) then
            if Root.SelectToken('error.message', Token) then
                if Token.IsValue() then
                    exit(Token.AsValue().AsText());
        exit(CopyStr(ResponseText, 1, 250));
    end;

    local procedure OpenProgress(var Progress: Dialog; Connection: Record "WC Connection")
    begin
        if not GuiAllowed() then
            exit;
        Progress.Open(ProgressMsg);
        Progress.Update(1, Connection."Environment Name");
    end;

    local procedure CloseProgress(var Progress: Dialog)
    begin
        if GuiAllowed() then
            Progress.Close();
    end;
}

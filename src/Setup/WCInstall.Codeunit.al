codeunit 80901 "WC Install"
{
    Access = Internal;
    Subtype = Install;

    trigger OnInstallAppPerDatabase()
    var
        SetupMgt: Codeunit "WC Setup Mgt.";
        Upgrade: Codeunit "WC Upgrade";
    begin
        SetupMgt.AddDefaultTables();
        Upgrade.SetTags(); // A new install already has the current defaults.
    end;
}

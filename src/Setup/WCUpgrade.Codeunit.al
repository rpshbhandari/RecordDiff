codeunit 80906 "WC Upgrade"
{
    Access = Internal;
    Subtype = Upgrade;

    trigger OnUpgradePerDatabase()
    var
        SetupMgt: Codeunit "WC Setup Mgt.";
        UpgradeTag: Codeunit "Upgrade Tag";
    begin
        if UpgradeTag.HasDatabaseUpgradeTag(IgnoreLastEntryNoTok) then
            exit;
        SetupMgt.IgnoreCounterFields();
        SetTags();
    end;

    procedure SetTags()
    var
        UpgradeTag: Codeunit "Upgrade Tag";
    begin
        if not UpgradeTag.HasDatabaseUpgradeTag(IgnoreLastEntryNoTok) then
            UpgradeTag.SetDatabaseUpgradeTag(IgnoreLastEntryNoTok);
    end;

    var
        IgnoreLastEntryNoTok: Label 'WC-IgnoreLastEntryNo-20261223', Locked = true;
}

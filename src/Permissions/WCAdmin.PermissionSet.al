permissionset 80900 "WC Admin"
{
    Assignable = true;
    Caption = 'RecordDiff - Admin';
    IncludedPermissionSets = "WC View";

    Permissions =
        tabledata "WC Setup Table" = IMD,
        tabledata "WC Ignored Field" = IMD,
        tabledata "WC Snapshot" = IMD,
        tabledata "WC Snapshot Table" = IMD,
        tabledata "WC Snapshot Value" = IMD,
        tabledata "WC Comparison" = IMD,
        tabledata "WC Difference" = IMD,
        table "WC Connection" = X,
        tabledata "WC Connection" = RIMD,
        codeunit "WC Environment Client" = X,
        codeunit "WC Upgrade" = X,
        page "WC Connections" = X,
        page "WC Get Snapshot" = X,
        page "WC Remote Snapshots" = X,
        codeunit "WC Setup Mgt." = X,
        codeunit "WC Install" = X,
        codeunit "WC Snapshot Mgt." = X,
        codeunit "WC Snapshot File" = X,
        codeunit "WC Compare Mgt." = X,
        page "WC Take Snapshot" = X;
}

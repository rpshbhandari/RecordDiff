permissionset 80901 "WC View"
{
    Assignable = true;
    Caption = 'RecordDiff - View';

    Permissions =
        table "WC Setup Table" = X,
        table "WC Ignored Field" = X,
        table "WC Snapshot" = X,
        table "WC Snapshot Table" = X,
        table "WC Snapshot Value" = X,
        table "WC Comparison" = X,
        table "WC Difference" = X,
        tabledata "WC Setup Table" = R,
        tabledata "WC Ignored Field" = R,
        tabledata "WC Snapshot" = R,
        tabledata "WC Snapshot Table" = R,
        tabledata "WC Snapshot Value" = R,
        tabledata "WC Comparison" = R,
        tabledata "WC Difference" = R,
        page "WC Setup Tables" = X,
        page "WC Ignored Fields" = X,
        page "WC Snapshots" = X,
        page "WC Snapshot Tables" = X,
        page "WC Comparisons" = X,
        page "WC Differences" = X;
}

/// <summary>For the Microsoft Entra app that other environments sign in with. It can take and read snapshots, and cannot change setup.</summary>
permissionset 80902 "WC API"
{
    Assignable = true;
    Caption = 'RecordDiff - API';
    IncludedPermissionSets = LOGIN, "System App - Basic";

    Permissions =
        table "WC Setup Table" = X,
        table "WC Ignored Field" = X,
        table "WC Snapshot" = X,
        table "WC Snapshot Table" = X,
        table "WC Snapshot Value" = X,
        tabledata "WC Setup Table" = R,
        tabledata "WC Ignored Field" = R,
        tabledata "WC Snapshot" = RIM,
        tabledata "WC Snapshot Table" = RI,
        tabledata "WC Snapshot Value" = RI,
        codeunit "WC Setup Mgt." = X,
        codeunit "WC Snapshot Mgt." = X,
        codeunit "WC Snapshot File" = X,
        page "WC Snapshot API" = X,
        // The default setup tables. A table added later also needs read permission for the app.
        tabledata "General Posting Setup" = R,
        tabledata "VAT Posting Setup" = R,
        tabledata "Inventory Posting Setup" = R,
        tabledata "Customer Posting Group" = R,
        tabledata "Vendor Posting Group" = R,
        tabledata "Bank Account Posting Group" = R,
        tabledata "FA Posting Group" = R,
        tabledata "General Ledger Setup" = R,
        tabledata "G/L Account" = R,
        tabledata "Gen. Business Posting Group" = R,
        tabledata "Gen. Product Posting Group" = R,
        tabledata "VAT Business Posting Group" = R,
        tabledata "VAT Product Posting Group" = R,
        tabledata "Inventory Posting Group" = R,
        tabledata "No. Series" = R,
        tabledata "No. Series Line" = R,
        tabledata "Payment Terms" = R,
        tabledata "Payment Method" = R,
        tabledata Currency = R,
        tabledata Dimension = R,
        tabledata "Source Code Setup" = R,
        tabledata "User Setup" = R,
        tabledata "Sales & Receivables Setup" = R,
        tabledata "Purchases & Payables Setup" = R,
        tabledata "Inventory Setup" = R,
        tabledata "FA Setup" = R;
}

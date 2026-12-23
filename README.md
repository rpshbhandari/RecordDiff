# RecordDiff

**See exactly what is different in your Business Central setup, between dates, companies and environments.**

RecordDiff takes snapshots of your setup tables and compares any two of them. The result is one clear list of what was added, removed or changed, down to the field, with changes that affect posting marked as high risk.

## What you can do with it

- **Check production against sandbox** before or after a go-live.
- **Find out what changed** in a company since last week, last month or the last release.
- **Compare two companies** that should be set up the same way.
- **Review risky changes first**, such as posting groups and G/L accounts.

## Features

| Feature | Description |
|---|---|
| Snapshots | Capture the setup of any company you have access to, whenever you need it. |
| Field-level comparison | See the table, record, field and both values for every difference. |
| High-risk marking | Differences in posting setup and G/L account fields are marked, with a ready-made **High risk only** view. |
| Direct connection | Get snapshots from another environment in the same Microsoft Entra tenant. |
| File transfer | Export and import snapshots when a direct connection is not an option. |
| Your choice of tables | Start with 26 default tables, add your own, and leave out fields you don't need. |

## Requirements

- Business Central online, version 29 or later
- For a direct connection: the same version of RecordDiff in both environments, and an administrator who can register an app in Microsoft Entra

## Installation

1. In Business Central, open **Extension Management**.
2. Choose **Manage > Upload Extension** and select the RecordDiff `.app` file.
3. Give users one of the permission sets below.

| Permission set | For |
|---|---|
| **WC Admin** | People who take snapshots, compare them and manage settings and connections |
| **WC View** | People who only read snapshots and results |
| **WC API** | The Microsoft Entra app used by a direct connection |

To take a snapshot, a user also needs read access to the company and its setup tables. Tables they cannot read are skipped and listed as skipped.

## Getting started

1. Search for **RecordDiff - Snapshots**.
2. Choose **Take Snapshot**, enter a description and choose the company.
3. Take a second snapshot later, or of another company.
4. Select both lines and choose **Compare Selected**.

### Reading the results

| Change | Meaning |
|---|---|
| **Added**, **Removed**, **Changed** | What happened between two snapshots of the same company |
| **Only in …** | The record exists in only one of the two environments or companies |
| **Different** | Both have the record, but the value is not the same |
| **Not Compared** | A table or field was in only one of the snapshots, for example because of different app versions or missing permissions |

Earlier results stay available under **RecordDiff - Comparisons**.

## Comparing two environments

### With a direct connection

1. In the environment where you want to compare, choose **Get from Environment** and select the environment and company. Take a new snapshot there, or pick an earlier one.
2. Choose **Take Snapshot** for the company in this environment.
3. Select both and choose **Compare Selected**.

### With a file

1. In the other environment, take a snapshot and choose **Export to File**.
2. In this environment, choose **Import from File**.
3. Take a snapshot here, select both and choose **Compare Selected**.

## Setting up a direct connection

You do this once for each environment you want to get snapshots from (the *source*).

**1. Register an app in the Microsoft Entra admin center**

- Create a single-tenant app registration. No redirect URI is needed.
- Under **API permissions**, add **Dynamics 365 Business Central > Application permissions > API.ReadWrite.All** and grant admin consent.
- Under **Certificates & secrets**, create a client secret and copy its value.

Use a separate app for RecordDiff, so that it gets no more access than it needs.

**2. Allow the app in the source environment**

- Open **Microsoft Entra Applications**, choose **New** and enter the client ID.
- Assign the permission set **WC API** and set **State** to **Enabled**.

**3. Connect from the environment where you compare**

- On **Extension Management**, select RecordDiff, choose **Configure** and turn on **Allow HttpClient Requests**.
- Open **RecordDiff - Connections**, enter the source environment name, client ID and client secret, and choose **Test Connection**.

## Choosing what to compare

Open **RecordDiff - Setup Tables** to add tables, turn them off, or mark them as high risk. Choose **Ignored Fields** to leave out single fields. Settings apply to new snapshots in that environment.

<details>
<summary>Default tables</summary>

- **Posting setup (high risk):** General Posting Setup, VAT Posting Setup, Inventory Posting Setup, Customer Posting Group, Vendor Posting Group, Bank Account Posting Group, FA Posting Group, General Ledger Setup
- **Posting groups:** Gen. Business Posting Group, Gen. Product Posting Group, VAT Business Posting Group, VAT Product Posting Group, Inventory Posting Group
- **Finance:** G/L Account, Currency, Dimension, Payment Terms, Payment Method, FA Setup
- **General:** No. Series, No. Series Line, Source Code Setup, User Setup, Sales & Receivables Setup, Purchases & Payables Setup, Inventory Setup

</details>

If you add a table and use a direct connection, also give the Entra app read permission to that table in the source environment.

RecordDiff is made for setup data. It is not suited to ledger entries or posted documents. Pictures, BLOBs and calculated fields are not compared, and fields that change on their own, such as last-used numbers, are ignored by default.

## Security and privacy

- **Read-only for your setup:** RecordDiff never changes the tables it compares.
- **Protected secrets:** client secrets are stored encrypted and cannot be read back in Business Central. They expire, so plan to renew them.
- **Shared snapshots:** snapshots are visible in every company of the environment. Anyone with **WC View** can read the captured values, including values from tables they cannot open themselves. Leave out tables with sensitive data.
- **Connections:** anyone with **WC Admin** can use a saved connection to read setup from the source environment.
- **Exported files:** these contain setup data in plain text. Store them safely and delete them when you are done.
- **Clean-up:** snapshots taken through a direct connection are also kept in the source environment. Delete old ones there.

## Troubleshooting

| Problem | What to check |
|---|---|
| Could not sign in | The client ID and secret are correct, and the secret has not expired |
| The environment refused the sign-in | The app is enabled under **Microsoft Entra Applications**, and admin consent is granted |
| The app has no permission | **WC API** is assigned to the app in the source environment |
| Outgoing calls are blocked | **Allow HttpClient Requests** is turned on for RecordDiff |
| Environment not found | The environment name is spelled correctly, and RecordDiff is installed there |
| A table is missing from the results | It is enabled under **Setup Tables**, and the user or app can read it |

RecordDiff shows what is different, not who changed it or when. Use the Business Central change log for that.

## For developers

Open the folder in Visual Studio Code with the AL Language extension, run **AL: Download Symbols**, add your environment to a `.vscode/launch.json` file (not included in the repository) and press **F5**. The app uses object IDs 80900–80949.

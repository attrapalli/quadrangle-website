# PSM-SSMS

Universal Connector for **SQL Server Management Studio** using AutoIt UI automation.

Modern SSMS versions do not reliably accept SQL passwords on the command line, so the dispatcher fills the **Connect to Server** dialog.

## Auth modes

| `Authentication` Client Specific | Behavior |
| --- | --- |
| `SQL` (default) | Select SQL Server Authentication, set user/password, Connect |
| `WINDOWS` | Leave Windows Authentication selected |

## Customize

1. Confirm SSMS path on PSM servers.
2. Spy controls with AutoIt Window Info (`serverInstance`, `comboBoxAuthentication`, `userName`, `password`, `connect`).
3. Adjust `$CTRL_*` constants if your SSMS build differs.
4. Compile x86 and deploy.

## PVWA Id suggestion

`PSM-SSMS`

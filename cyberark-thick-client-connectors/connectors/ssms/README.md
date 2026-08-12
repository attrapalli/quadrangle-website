# SSMS thick-client connector

Launches SQL Server Management Studio and automates the **Connect to Server** dialog.

## PSM image requirements

- SSMS installed at the path in `$CLIENT_EXECUTABLE` (update per version 18/19/20)
- AppLocker allow for `Ssms.exe` and the dispatcher
- Network from PSM to SQL targets (same as any PSM-hosted client)

## Auth modes

Default script selects **SQL Server Authentication**. For Windows Authentication to a vaulted domain account, change the auth combo handling and username format (`DOMAIN\user`) using `LogonDomain`.

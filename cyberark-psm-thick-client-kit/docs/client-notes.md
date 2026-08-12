# Per-client notes

## MSTSC (`templates/mstsc`)

- Default recommendation: **use CyberArk `PSM-RDP`**, not this script.
- Custom script is for edge cases: extra certificate handling, fixed launch flags, non-domain CredUI quirks.
- Windows Security dialog control IDs change between OS builds — always re-verify on the PSM golden image.

## SSMS (`templates/ssms`)

- Align SSMS major version on all PSMs.
- Script passes `-S` / `-d` when possible; SQL auth password is still injected via the Connect dialog.
- Add platform properties `Database` and `Port` in PVWA if used.
- Switch authentication mode to **SQL Server Authentication** in UI automation before setting user/password.

## IBM CMOD (`templates/ibm-cmod`)

- No CyberArk OOB connector — this is the primary pattern for CMOD.
- Confirm executable name (`ondemand.exe` vs version-specific names).
- If the client is Java-based, AppLocker must allow the JRE that ships with / is used by the client.
- Map `CMODFolder` (or rename) to whatever folder/library field your logon dialog uses; remove that block if unused.

## Generic (`templates/generic`)

- Blueprint for any new thick client (Toad, SQL Developer UI, Putty variants, vendor fat clients, etc.).
- Workflow: Au3Info → fill control constants → driver XML test → compile → PVWA CC → AppLocker → pilot account.

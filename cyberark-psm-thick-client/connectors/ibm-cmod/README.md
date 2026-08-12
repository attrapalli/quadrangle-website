# PSM-CMOD (IBM Content Manager OnDemand)

Thick-client Universal Connector for the IBM OnDemand Windows client (`arsw32.exe`).

## Auth modes

| `AuthMode` | Method |
| --- | --- |
| `CLI` (recommended) | `arsw32.exe /S <server> /U <user> /P <password>` |
| `UI` | Automate **Logon to a Server** dialog |

CLI avoids brittle UI control IDs. Password is passed on the process command line inside the PSM session — acceptable when PSM isolation + recording policies are in place; do not use this pattern on unmanaged desktops.

## Customize

1. Set `ClientExecutable` to your OnDemand client path/version.
2. For UI mode, spy the Logon dialog and update `$CTRL_*`.
3. Compile and package with `package.json`.

## PVWA Id suggestion

`PSM-CMOD`

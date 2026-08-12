# Connectors

| Folder | Use |
|---|---|
| `generic/` | Start here for any new thick client |
| `mstsc/` | Custom RDP only if OOB PSM-RDP is insufficient |
| `ssms/` | SQL Server Management Studio |
| `ibm-cmod/` | IBM Content Manager OnDemand Windows client |

## Required CyberArk files (not in git)

Copy from `\<PSM\>\Components\` into **this** `connectors/` folder (scripts `#include "..\PSMGenericClientWrapper.au3"`):

- `PSMGenericClientWrapper.au3` — **required to compile / run**
- `PSMDispatcherUtils.dll` — required at runtime / in package

See `PSMGenericClientWrapper.au3.PLACEHOLDER`.

## Compile tip

Keep `#AutoIt3Wrapper_UseX64=n` unless your PAM Components bitness requires otherwise.

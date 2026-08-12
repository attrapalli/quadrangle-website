# CyberArk PSM Thick-Client Connection Solution

Reusable **Universal Connector (AutoIt)** toolkit for thick clients that the out-of-box web connector (PGU / Secure Web Application Connectors Framework) cannot automate.

| Use case | CyberArk approach |
| --- | --- |
| Browser / web apps | **PGU / WebApp** connection component (`PSM-WebAppSample`) |
| Built-in protocols (RDP/SSH/WinSCP/…) | Out-of-box connection components (`PSM-RDP`, `PSM-SSH`, …) |
| Thick clients (SSMS, IBM CMOD, custom EXE, …) | **This kit** — AutoIt Universal Connector |

## Included connectors

| Connector | Path | Auth pattern |
| --- | --- | --- |
| **MSTSC** (custom) | `connectors/mstsc` | Launch `mstsc.exe` with `.rdp` / cmdline; prefer OOB `PSM-RDP` when possible |
| **SSMS** | `connectors/ssms` | UI automation of Connect to Server (SQL auth) |
| **IBM CMOD** | `connectors/ibm-cmod` | Prefer CLI `/S /U /P`; UI fallback for Logon dialog |
| **Generic** | `connectors/generic` | Template for any thick client |

## Architecture (high level)

```
PVWA Connect → PSM session → ClientDispatcher.exe (compiled AutoIt)
                                    │
                                    ├─ PSMGenericClient_Init / GetSessionProperty
                                    ├─ Launch thick client (mstsc / ssms / arsw32 / …)
                                    ├─ Inject Username / Password / Address
                                    └─ SendPID → PSM monitors & records session
```

## Quick start

1. Install **AutoIt3** on a Windows development machine.
2. Copy `PSMGenericClientWrapper.au3` and `PSMDispatcherUtils.dll` from  
   `C:\Program Files (x86)\CyberArk\PSM\Components` into your connector folder.  
   Do **not** modify the wrapper.
3. Pick a connector under `connectors/`, set `CHANGE_ME` paths and window titles.
4. Compile to 32-bit EXE (`#AutoIt3Wrapper_UseX64=n`) unless you intentionally use x64 DLL.
5. Deploy with `scripts/New-PSMConnectorPackage.ps1` or follow `docs/DEPLOYMENT.md`.
6. Create/attach the connection component in PVWA (`docs/PVWA-CONFIGURATION.md`).
7. Update AppLocker via `package.json` ClientAppPaths (or manual rules).

## Web helper

Open **`/psm-connector-builder`** on this site to generate a starter AutoIt script, `package.json`, and PVWA settings checklist from a form.

## Docs

- [Architecture: Web PGU vs Thick AutoIt](docs/ARCHITECTURE.md)
- [Development & local driver testing](docs/DEVELOPMENT.md)
- [PVWA connection component config](docs/PVWA-CONFIGURATION.md)
- [Deploy, AppLocker, package import](docs/DEPLOYMENT.md)

## Prerequisites (every PSM server)

- Target thick-client binary installed at a consistent path
- Compiled dispatcher EXE under `PSM\Components` (or package-deployed path)
- AppLocker allow rules for dispatcher + client EXE
- Connection component linked to the platform
- Session isolation / recording policies as required by your PAM standard

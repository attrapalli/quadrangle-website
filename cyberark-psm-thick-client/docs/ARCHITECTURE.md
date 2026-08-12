# Architecture: Web (PGU) vs Thick Client (AutoIt)

## Out-of-box web path (PGU / WebApp)

CyberArk’s Secure Web Application Connectors Framework (often referred to as the generic web / PGU-style web connector) is designed for **browser-based** applications:

- Clone `PSM-WebAppSample` in PVWA
- Set browser + WebDriver paths
- Map login fields with `WebFormFields` / `LogonUrl`
- No AutoIt required for standard HTML forms

Use this when the login surface is a web page.

## Thick-client path (this solution)

Thick clients (desktop EXE UIs) do not expose DOM fields. PSM needs a **Universal Connector**:

1. AutoIt dispatcher compiled to EXE
2. Calls `PSMGenericClient_*` APIs to read vaulted session properties
3. Starts the client process
4. Automates login (cmdline args and/or UI controls)
5. Reports the client PID so PSM can supervise / record the session

```
┌─────────┐     ┌─────┐     ┌──────────────────────┐     ┌──────────────┐
│  PVWA   │────▶│ PSM │────▶│ AutoIt Dispatcher    │────▶│ Thick Client │
│ Connect │     │     │     │ (ClientDispatcher)   │     │ MSTSC/SSMS/… │
└─────────┘     └─────┘     └──────────┬───────────┘     └──────────────┘
                                       │
                          GetSessionProperty(Username,
                          Password, Address, Port, …)
```

## Decision guide

| Question | Choose |
| --- | --- |
| Is login in a browser? | WebApp / PGU |
| Is it plain RDP to Windows? | Prefer **PSM-RDP** (OOB), not custom MSTSC |
| Is it SSMS, CMOD, Toad, custom Win32/WPF UI? | AutoIt Universal Connector |
| Does the app support secure cmdline auth? | Prefer cmdline inject over UI Send/Control* |
| Only UI fields available? | AutoIt `ControlSetText` / `ControlClick` (more brittle) |

## Design principles for durable connectors

1. **Prefer cmdline / config file auth** over keystrokes when the vendor supports it (IBM CMOD `/S /U /P`).
2. **Identify controls by AutomationId / Class / Name**, not pixel coordinates.
3. **Timeouts and retries** around every `WinWait` — PSM sessions hang without them.
4. **Never hardcode secrets** — always `PSMGenericClient_GetSessionProperty`.
5. **Compile the script**; do not run `.au3` via `AutoIt3.exe` on PSM (security risk).
6. **Match DLL bitness** to compiled EXE (`UseX64=n` → 32-bit `PSMDispatcherUtils.dll`).
7. **AppLocker**: allow dispatcher + client + any helper DLLs.
8. **Keep window-title constants configurable** — vendors change titles across versions.

## Session properties commonly used

| Property | Typical use |
| --- | --- |
| `Username` | Target account user |
| `Password` | Target account password |
| `Address` | Host / instance / server name |
| `Port` | Optional TCP port (define as Client Specific if needed) |
| `LogonDomain` | Windows domain (RDP / Win auth) |
| Custom Client Specific params | App-specific extras (`Database`, `AuthType`, …) |

Custom Client Specific parameters configured in PVWA are available via `GetSessionProperty("<ParamName>", $var)`.

# Architecture — CyberArk thick-client Universal Connectors

## Problem

CyberArk’s **Web Application** connection components (browser + web form fill / secure web framework) cover HTML login flows. Desktop “thick” clients (SSMS, IBM CMOD OnDemand, vendor Win32 tools, etc.) do not expose a DOM; they need **UI automation on the PSM server**.

## Solution pattern

Use a **PSM Universal Connector**:

1. PVWA launches a PSM session for the account/platform.
2. PSM starts your compiled AutoIt **dispatcher**.
3. Dispatcher reads `Username` / `Password` / `Address` (and optional fields) via `PSMGenericClient_GetSessionProperty`.
4. Dispatcher starts the thick client EXE under AppLocker.
5. Dispatcher fills the login UI with AutoIt `Control*` APIs.
6. Dispatcher calls `PSMGenericClient_SendPID` **after** login so PSM can record and unblock input.
7. User works in the client; session ends when the process exits.

```mermaid
flowchart LR
  A[End user] --> B[PVWA / RDP]
  B --> C[PSM Server]
  C --> D[Dispatcher.exe AutoIt]
  D --> E[Thick client EXE]
  D --> F[PSMDispatcherUtils.dll]
  F --> G[Vault session properties]
  E --> H[Target system]
```

## When NOT to use AutoIt

| Scenario | Prefer |
|----------|--------|
| Browser app | Web Application CC |
| Standard RDP | `PSM-RDP` |
| SSH / Unix | `PSM-SSH` / PSM for SSH |
| Official CyberArk marketplace connector exists | Vendor/CyberArk package |

## Design principles for maintainable connectors

1. **One connector per client family** (SSMS 19 vs 20 may need forks if UI diverges).
2. **Au3Info-driven identifiers** — never ship coordinate clicks.
3. **Optional properties** for Port/Domain/Database/Folder.
4. **Fail closed** — MsgBox + ProcessClose on automation failure.
5. **Compile to EXE** — do not run `.au3` via `AutoIt3.exe` in production.
6. **Shared helpers** (`ThickClientCommon.au3`) for waits/setters.

## PSM image prerequisites

- Thick client installed silently under a fixed path.
- Dispatcher package deployed (shared Connectors folder or dedicated Components).
- AppLocker paths updated (`package.json` + PSM hardening scripts).
- Main window title/class registered for recording visibility.

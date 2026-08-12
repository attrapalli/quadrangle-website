# Architecture — Web (OOTB) vs Thick Client (AutoIt)

## Why web connectors are not enough

CyberArk out-of-the-box **web** connection approaches (Web Form Fill / generic web application connectors — sometimes referred to internally as PGU/web universal style components) automate **browser** logins.

They do **not** drive Win32/WinForms/WPF/Java Swing thick clients such as:

- MSTSC / custom RDP launchers
- SQL Server Management Studio (SSMS)
- IBM Content Manager OnDemand Windows client
- Vendor thick clients (ERP, desktop admin tools, etc.)

For those, CyberArk’s supported extension point is the **PSM Universal Connector** implemented as an **AutoIt dispatcher**.

## Session flow

```mermaid
sequenceDiagram
  participant User
  participant PVWA
  participant PSM
  participant Dispatcher as Dispatcher.exe (AutoIt)
  participant App as Thick Client

  User->>PVWA: Connect (account + component)
  PVWA->>PSM: Start monitored session
  PSM->>Dispatcher: Launch with session context
  Dispatcher->>Dispatcher: Init + GetSessionProperty
  Dispatcher->>App: Run(client)
  Dispatcher->>App: Fill login controls
  Dispatcher->>PSM: SendPID(clientPid)
  Note over PSM,App: User interaction + recording
  App-->>PSM: Process exit ends session
```

## Responsibilities

| Component | Owns |
| --- | --- |
| PVWA Connection Component | Which EXE to start, timeouts, platform mapping |
| Dispatcher (this repo) | Launch client, inject vaulted credentials, SendPID |
| Thick client | Real business UI after login |
| AppLocker | What is allowed to run as the PSM shadow user |
| Platform / Account | Address, Username, Password, extra fields |

## Shared framework (`ThickClientCommon.au3`)

Every connector should only implement:

1. Constants (paths, window titles, control IDs)
2. `HandleLogin()` sequence
3. Optional extra `GetSessionProperty` fields

Lifecycle, logging, errors, drive mapping, PID handoff, and secret wiping stay in the common library — so MSTSC / SSMS / CMOD / next-app behave consistently.

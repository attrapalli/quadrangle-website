# Architecture: Web vs Thick Client on PSM

```
                    ┌──────────────┐
  End user ────────►│    PVWA      │  Connect / Connect with Account
                    └──────┬───────┘
                           │ session request
                    ┌──────▼───────┐
                    │     PSM      │  Isolates session, records, injects secrets
                    └──────┬───────┘
           ┌───────────────┼───────────────┐
           │               │               │
   ┌───────▼──────┐ ┌──────▼──────┐ ┌──────▼──────────┐
   │ Web App CC   │ │ OOB RDP/SSH │ │ AutoIt Universal│
   │ (browser)    │ │ PSM-RDP etc │ │ Connector (you) │
   └──────────────┘ └─────────────┘ └──────┬──────────┘
                                           │
                                    ┌──────▼──────────┐
                                    │ Thick client    │
                                    │ mstsc / SSMS /  │
                                    │ CMOD / custom   │
                                    └─────────────────┘
```

## Connection component responsibilities

| Step | Owner | API / action |
|------|--------|--------------|
| Init dispatcher library | Your AutoIt | `PSMGenericClient_Init` |
| Read vaulted session props | Your AutoIt | `PSMGenericClient_GetSessionProperty` |
| Optional TS drive map | Your AutoIt | `PSMGenericClient_MapTSDrives` |
| Launch client process | Your AutoIt | `Run` / `ShellExecute` |
| Register process for monitoring | Your AutoIt | `PSMGenericClient_SendPID` |
| Automate login UI | Your AutoIt | WinWait / ControlSetText / Send |
| Cleanup | Your AutoIt | `PSMGenericClient_Term` |

**Order matters:** fetch properties → start client → **SendPID soon after launch** → finish login automation. If login automation runs for a long time before `SendPID`, PSM may treat the session as failed.

## Session properties

Standard properties (always available for most platforms):

- `Username`
- `Password`
- `Address`
- `SessionUUID`

Add custom properties on the platform / account (e.g. `Database`, `Port`, `CMODFolder`, `LogonDomain`) and read them the same way:

```autoit
PSMGenericClient_GetSessionProperty("Database", $TargetDatabase)
```

Declare those property names in PVWA under the connection component / platform so users (or CPM) can populate them.

## Prefer OOB when it exists

- **RDP**: use `PSM-RDP` unless you have a hard requirement for a custom mstsc wrapper.
- **Web**: use PSM Web Application / Generic Web — not this kit.
- **SSH / WinSCP / etc.**: use CyberArk’s built-in components when they fit.

Use this kit for clients with **native login dialogs** CyberArk does not ship.

## Multi-PSM consistency

Every PSM that can run the connection must have:

1. Same client install path (or resolve via env / relative path)
2. Same compiled dispatcher `.exe`
3. AppLocker rules for client + dispatcher + helpers
4. Same fonts/DPI if your UI automation is title/coordinate sensitive (prefer **Control IDs** over mouse clicks)

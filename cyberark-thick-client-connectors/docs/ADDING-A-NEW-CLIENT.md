# Adding a new thick client

## Checklist

1. **Copy** `connectors/_template/` → `connectors/<app-slug>/`.
2. **Rename** script, `#AutoIt3Wrapper_Outfile`, and `$DISPATCHER_NAME`.
3. **Install** the client on a lab PSM (or golden image clone).
4. **Capture** with `Au3Info.exe`:
   - Window title (and whether partial match is required)
   - Control CLASSNN / NAME / ID for host, user, password, OK
5. **Implement** `HandleLogin()` using `TC_SetControlText` / `TC_ClickControl`.
6. **Decide** CLI vs UI for the server/host field (CLI is more reliable when supported).
7. **Compile** x86 EXE.
8. **AppLocker** allow dispatcher + client + dependencies.
9. **PVWA** connection component + platform mapping.
10. **Test** failure paths: wrong password, slow launch, missing control (expect clear MsgBox + log).

## Choosing automation technique

| Technique | When to use |
| --- | --- |
| CLI args for host/user | Client supports non-interactive switches (best) |
| `ControlSetText` | Standard Win32 / many WinForms controls |
| `ControlSend` | Controls that ignore SetText |
| `Send` | Last resort only (focus fragile under PSM) |
| UI Automation / MSAA | WPF / modern UI when CLASSNN is empty — extend common lib carefully |

## Session properties to request

Always:

- `Username`, `Password`, `Address`

Often:

- `Port`, `LogonDomain`

App-specific (add on platform):

- `Database`, `HostName`, `Instance`, `Folder`, …

Fetch with `TC_GetProperty($DISPATCHER_NAME, "Name", $var, True/False)`.

## Do / Don't

**Do**

- Wipe `$TargetPassword` immediately after the password field is set
- Call `TC_SendPID` once
- Log only non-secret actions

**Don't**

- Store passwords in temp files or RDP `.rdp` files on disk
- Run unsigned `.au3` via `AutoIt3.exe` in production
- Share one dispatcher EXE for unrelated apps (keep 1:1 for clarity and AppLocker)

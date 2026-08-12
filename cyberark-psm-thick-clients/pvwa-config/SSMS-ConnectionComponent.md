# PVWA Connection Component — SSMS

Create under **Administration → Configuration Options → Connection Components**.

## Identity

| Setting | Value |
|---|---|
| Id | `PSM-SSMS` (example) |
| Display Name | `SQL Server Management Studio` |

## Target Settings → Client Specific

| Parameter | Example value |
|---|---|
| `ClientApp` | `C:\Program Files (x86)\CyberArk\PSM\Components\PSM-ThickClient-SSMS.exe` |
| `ClientDispatcher` | Same as ClientApp when dispatcher is the compiled AutoIt EXE |
| `ClientInstallPath` | Optional; SSMS path if you resolve it from PVWA instead of script constants |
| `LockApplicationWindow` | `Yes` (typical) |
| `DesktopHeight` / `DesktopWidth` | Match your PSM remote app experience |

> Exact parameter names can vary slightly by PAM version. Align with your existing custom CC (e.g. VNC sample) in the same vault.

## User Parameters / Target Settings

Expose or map account properties the dispatcher reads via `PSMGenericClient_GetSessionProperty`:

| Property | Required | Notes |
|---|---|---|
| `Address` | Yes | SQL host or listener |
| `Port` | No | Appended as `host,port` |
| `Username` | Yes | SQL login or Windows user |
| `Password` | Yes | From vault (never stored in CC) |
| `Database` | No | Initial catalog (`-d`) |
| `Authtype` / `ConnectionType` | No | `SQL` or `Windows` |

## Platform linkage

1. Open the platform used for SQL accounts (or clone `Microsoft SQL Server`).
2. Under **Privileged Session Management → Connection Components**, add `PSM-SSMS`.
3. Set as default if SSMS should be the primary connect action.

## Capabilities

Enable recording / audit flags consistent with other thick-client CCs in your estate (video, keystrokes per policy).

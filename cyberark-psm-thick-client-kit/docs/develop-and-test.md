# Develop and test a thick-client dispatcher

## Prerequisites (dev workstation)

- Windows 10/11 or Windows Server (same bitness strategy as PSM)
- AutoIt3 + Aut2Exe
- Target thick client installed
- Au3Info (Window Info) tool — identify titles, class names, control IDs
- Files copied from `PSM\Components` on a live PSM:
  - `PSMGenericClientWrapper.au3`
  - `PSMGenericClientDriver.dll`
  - `PSMGenericClientDriver.xml`

## Development loop

1. Copy a template from `templates/<client>/`.
2. Put `PSMGenericClientWrapper.au3` in the same folder (or shared include path).
3. Use Au3Info against a **manual** login of the app; record:
   - Window title (exact or regexp — set `WinTitleMatchMode`)
   - Control IDs for username, password, OK/Connect
   - Any intermediate dialogs (certificate warnings, license, first-run)
4. Replace all `CHANGE_ME` markers.
5. Update `PSMGenericClientDriver.xml` `SessionProperties` with test values (see sample in `config/`).
6. Run the `.au3` under AutoIt while the driver DLL is present — this simulates PSM without a full vault.

## Testing tips

- Start with **ToolTips** / `LogWrite` so you can see which step fails.
- Prefer `ControlSetText` / `ControlClick` over `Send` (Send is fragile under PSM session isolation).
- Use `WinWait(..., 30)` with timeouts; on timeout call `Error(...)`.
- Handle unexpected popups (Windows Security, TLS warnings) before typing credentials.
- After automation works, compile:

```powershell
.\scripts\compile-dispatcher.ps1 -Source .\templates\ssms\PSM-SSMS.au3 -OutDir .\dist
```

## Driver command pattern

CyberArk’s Generic Client Driver loads session properties from XML. Keep passwords only in the local test XML — never commit real secrets. The sample file uses placeholders.

## From lab to PSM

1. Compile `.exe`
2. Copy to `PSM\Components` (dedicated) or `PSM\Components\Connectors` (shared deploy model)
3. Create/clone connection component in PVWA (`PSM-VNCClientSample` is a common template)
4. Set `ClientDispatcher` to your `.exe`
5. Attach connection component to the platform
6. Update AppLocker
7. Recycle / refresh PSM configuration as required by your version
8. Connect from PVWA with a test account

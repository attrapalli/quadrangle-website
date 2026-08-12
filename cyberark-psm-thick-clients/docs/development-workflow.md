# Development workflow

## Prerequisites

- Windows machine with AutoIt3 + SciTE + Au3Info
- Access to a non-prod PSM server image (or cloned Components folder)
- Official `PSMGenericClientWrapper.au3` + `PSMDispatcherUtils.dll`

## Steps

1. **Install the target thick client** on the PSM build image at a permanent path.
2. **Spy the UI** with Au3Info while performing a manual login; record title/class/controls.
3. **Clone** `connectors/generic/` (or start from SSMS/CMOD samples).
4. **Replace** the stub wrapper with CyberArk’s official wrapper.
5. **Local dry-run (optional):** set env vars for the stub:
   - `PSM_TEST_USERNAME`, `PSM_TEST_PASSWORD`, `PSM_TEST_ADDRESS`
6. **Compile** with Aut2Exe. Prefer the bitness matching `PSMDispatcherUtils.dll`.
7. **Package ZIP** with root `package.json`, EXE, DLL.
8. **Import** in PVWA → Administration → Connection Components (shared Universal Connector).
9. **Attach** to platform → UI & Workflows → Connection Components → Enable = Yes.
10. **Test** from Accounts → Connect; watch PSM traces / dispatcher MsgBox errors.

## Control selection tips

- Prefer `[NAME:…]` automation IDs when present (WinForms/WPF).
- Else `[CLASS:Edit; INSTANCE:n]` — re-validate after vendor patches.
- For password boxes that ignore `ControlSetText`, use `ControlSend` raw mode.
- Increase timeouts for slow-start Java clients (CMOD, fat Java Swing).

## SendPID timing

CyberArk blocks keyboard/mouse until `SendPID`. Complete authentication first, then send the PID of the **client** process (not a helper).

# Development & local testing

## Tooling

1. Install [AutoIt3](https://www.autoitscript.com/site/autoit/downloads/) (+ SciTE).
2. On a machine with PSM Components available, copy:

| File | Source |
| --- | --- |
| `PSMGenericClientWrapper.au3` | `PSM\Components` — **do not edit** |
| `PSMDispatcherUtils.dll` | `PSM\Components` (32-bit) or `PSM\Components\x64` |
| `PSMGenericClientDriver.dll` + `PSMGenericClientDriver.xml` | For offline testing without a live PSM session |

3. Place wrapper + DLL next to your `.au3` while developing.

## Skeleton flow (every connector)

1. `PSMGenericClient_Init()`
2. `FetchSessionProperties()` → Username / Password / Address (+ extras)
3. `PSMGenericClient_MapTSDrives()` (optional but standard)
4. `Run()` / `ShellExecute()` the thick client
5. Automate login
6. `PSMGenericClient_SendPID($pid)`
7. `PSMGenericClient_Term()`

## Driver XML for offline tests

Edit `config/PSMGenericClientDriver.xml` SessionProperties to your test values, then run the compiled dispatcher in driver mode per CyberArk Universal Connector docs.

```xml
<SessionProperty Name="Username" Value="sql_admin" />
<SessionProperty Name="Password" Value="***test-only***" />
<SessionProperty Name="Address" Value="sql01.lab.local" />
```

## Compiling

```text
Aut2Exe:
  Source: connectors\ssms\PSM-SSMS-Dispatcher.au3
  Destination: PSM-SSMS-Dispatcher.exe
  Architecture: x86  (unless you switch wrapper/DLL to x64)
```

Recommended script header:

```autoit
#AutoIt3Wrapper_UseX64=n
#AutoIt3Wrapper_Res_Description=CyberArk PSM Thick Client Dispatcher
Opt("MustDeclareVars", 1)
```

## UI spy workflow (SSMS / CMOD UI mode)

1. Launch the client manually.
2. Use AutoIt Window Info tool against the login dialog.
3. Capture:
   - Window title
   - Control ClassNN / ID / NAME
4. Replace `CHANGE_ME` constants in the connector.
5. Re-test with driver credentials.

## Version pinning

Record tested client versions in each connector `README.md` (example: SSMS 19.x, CMOD 10.5). Re-validate after every client upgrade — UI automation breaks first.

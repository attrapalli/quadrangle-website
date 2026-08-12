# Local testing

Never invent control IDs. Capture them from the **same app version** that will run on PSM.

## 1. Tooling on the dev / PSM image

1. Install AutoIt3 + **AutoIt Window Info** (`Au3Info`).  
2. Copy from PSM `Components`:
   - `PSMGenericClientWrapper.au3`
   - `PSMGenericClientDriver` files / `PSMDispatcherUtils.dll` (per CyberArk docs for your version)
3. Place `PSMGenericClientWrapper.au3` beside your dispatcher script (or fix `#include`).

## 2. Capture UI

1. Launch the thick client manually.  
2. Open the login dialog.  
3. With Au3Info, record:
   - window title / text  
   - control ClassNN / ID for user, password, server, OK  
4. Paste into the connector `CHANGE_ME` constants.

## 3. Generic Client Driver

CyberArk provides a Generic Client Driver to exercise dispatchers without a full PVWA session:

1. Edit `PSMGenericClientDriver.xml` `SessionProperties` with test Address / Username / Password.  
2. Point the driver at your `.au3` or compiled `.exe`.  
3. Confirm:
   - app starts  
   - login succeeds  
   - PID returned  
   - no hung ToolTips / MsgBoxes on success path  

Use a **lab account** only.

## 4. Compile

In SciTE / AutoIt Wrapper:

```
#AutoIt3Wrapper_UseX64=n
#AutoIt3Wrapper_OutFile=PSM-ThickClient-SSMS.exe
```

Build **x86** unless your PSM Components stack is explicitly x64 for that CC (CyberArk samples traditionally use x86).

## 5. PSM integration test

1. Deploy EXE + DLL to `PSM\Components` on one PSM.  
2. Create / update Connection Component in PVWA.  
3. Attach to a platform.  
4. Connect from PVWA with a test account.  
5. Verify recording and clean disconnect.

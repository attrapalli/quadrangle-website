# PSM-SSMS thick-client connector

Automates **SQL Server Management Studio** login on the PSM server.

## Build

1. Replace `shared/PSMGenericClientWrapper.au3` with the official CyberArk file from PSM Components.
2. Confirm `CLIENT_EXECUTABLE` and control names with **Au3Info** against your SSMS version.
3. Compile `PSM-SSMS.au3` → `PSM-SSMS.exe` (x86 AutoIt recommended unless your wrapper/DLL requires x64).
4. ZIP contents (example):

```
package.json
PSM-SSMS.exe
PSMDispatcherUtils.dll
```

5. Import as a shared Universal Connector in PVWA; set Connection Component ID e.g. `PSM-SSMS`.
6. Attach to the SQL Server platform; enable the component.

## Session properties used

| Property | Required | Notes |
|----------|----------|-------|
| Address | Yes | SQL host / listener |
| Username | Yes | SQL login (or ignored for Windows auth) |
| Password | Yes | |
| Database | No | Available for post-login automation |
| Authentication | No | `SQL` (default) or `Windows` |

## Recording window

Provide PSM admin with the main SSMS window title/class after connect (e.g. `Microsoft SQL Server Management Studio`) so session monitoring keeps the window visible.

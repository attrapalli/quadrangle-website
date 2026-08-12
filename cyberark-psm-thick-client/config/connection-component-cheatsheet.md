# Sample PVWA Connection Component property cheat-sheet

Use these when cloning `PSM-VNCClientSample` (or another Universal Connector sample).

## PSM-SSMS

```
Id: PSM-SSMS
DisplayName: SQL Server Management Studio
ClientDispatcher: C:\Program Files (x86)\CyberArk\PSM\Components\PSM-SSMS-Dispatcher.exe

Client Specific:
  ClientExecutable = C:\Program Files (x86)\Microsoft SQL Server Management Studio 19\Common7\IDE\Ssms.exe
  Authentication   = SQL
  WindowTimeout    = 45
```

## PSM-CMOD

```
Id: PSM-CMOD
DisplayName: IBM Content Manager OnDemand
ClientDispatcher: C:\Program Files (x86)\CyberArk\PSM\Components\PSM-CMOD-Dispatcher.exe

Client Specific:
  ClientExecutable = C:\Program Files\IBM\OnDemand Client\V10.5\arsw32.exe
  AuthMode         = CLI
  WindowTimeout    = 45
```

## PSM-MSTSC-Custom

```
Id: PSM-MSTSC-Custom
DisplayName: MSTSC (Custom)
ClientDispatcher: C:\Program Files (x86)\CyberArk\PSM\Components\PSM-MSTSC-Dispatcher.exe

Client Specific:
  ClientExecutable = C:\Windows\System32\mstsc.exe
  Port             = 3389

NOTE: Prefer OOB PSM-RDP for standard remote desktop.
```

## Generic

```
Id: PSM-<AppName>
DisplayName: <App Friendly Name>
ClientDispatcher: C:\Program Files (x86)\CyberArk\PSM\Components\PSM-<AppName>-Dispatcher.exe

Client Specific:
  ClientExecutable = <full path to EXE>
  ClientArgs       = <optional>
  WindowTimeout    = 30
```

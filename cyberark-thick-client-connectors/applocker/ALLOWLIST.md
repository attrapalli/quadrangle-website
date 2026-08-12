# AppLocker allowlist snippets (PSM)

PSM hardens execution with AppLocker. Custom dispatchers and thick-client binaries must be allowlisted on **every** PSM node.

> Apply via CyberArk’s supported AppLocker update process for your PAM version (often editing the PSM AppLocker XML and re-importing / running the PSM hardening refresh). Do not disable AppLocker.

## 1. Allow compiled dispatchers

```xml
<!-- Place under the Executable rules publisher/path collection used by PSM -->
<FilePathRule Id="PSM-ThickClient-Dispatchers"
              Name="PSM Thick Client Dispatchers"
              Description="Allow custom Universal Connector dispatchers"
              UserOrGroupSid="S-1-5-32-555"
              Action="Allow">
  <Conditions>
    <FilePathCondition Path="%PROGRAMFILES%\CyberArk\PSM\Components\PSM-*-Dispatcher.exe" />
  </Conditions>
</FilePathRule>
```

If path rules are too broad for your policy, create **one rule per EXE**:

- `...\Components\PSM-MSTSC-Dispatcher.exe`
- `...\Components\PSM-SSMS-Dispatcher.exe`
- `...\Components\PSM-IBMCMOD-Dispatcher.exe`

## 2. Allow thick client applications

Examples — adjust to your real install paths:

```xml
<FilePathRule Id="PSM-Allow-MSTSC" Name="MSTSC" Action="Allow" UserOrGroupSid="S-1-5-32-555">
  <Conditions>
    <FilePathCondition Path="%SYSTEM32%\mstsc.exe" />
  </Conditions>
</FilePathRule>

<FilePathRule Id="PSM-Allow-SSMS" Name="SSMS" Action="Allow" UserOrGroupSid="S-1-5-32-555">
  <Conditions>
    <FilePathCondition Path="%PROGRAMFILES%\Microsoft SQL Server Management Studio 19\Common7\IDE\Ssms.exe" />
  </Conditions>
</FilePathRule>

<FilePathRule Id="PSM-Allow-IBMCMOD" Name="IBM CMOD Client" Action="Allow" UserOrGroupSid="S-1-5-32-555">
  <Conditions>
    <FilePathCondition Path="%PROGRAMFILES%\IBM\OnDemand Clients\V10.5\windows\arfwin.exe" />
  </Conditions>
</FilePathRule>
```

Also allow any required dependency DLLs / helper EXEs the client loads from non-standard folders (use Process Monitor if launches are blocked).

## 3. DLL rule reminder

`PSMDispatcherUtils.dll` is already covered by OOTB PSM rules. Your AutoIt-compiled EXE is a native binary; if you ship extra helper DLLs beside the dispatcher, add DLL path rules.

## 4. Validation

1. Connect once from PVWA.
2. If the session dies immediately, check:
   - PSM traces / dispatcher logs
   - Windows **AppLocker** event log (blocked EXE path)
3. Re-test after each PSM image rebuild.

# Deploy Universal Connector in PVWA / PSM

Based on CyberArk “Configure a Custom Universal Connector” / “Develop Universal Connectors”.

## Package layout

ZIP root must contain:

```
package.json
YourDispatcher.exe
PSMDispatcherUtils.dll
```

Example `package.json`:

```json
{
  "PackageName": "PSM-SSMS",
  "ClientAppPaths": [
    { "Path": "C:\\Program Files (x86)\\Microsoft SQL Server Management Studio 19\\Common7\\IDE\\Ssms.exe" },
    { "Path": "C:\\Program Files (x86)\\CyberArk\\PSM\\Components\\Connectors\\PSM-SSMS\\PSM-SSMS.exe" }
  ]
}
```

`ClientAppPaths` feeds AppLocker allow rules for every binary the connector runs.

## PVWA configuration outline

1. **Administration → Configuration Options → Connection Components**
2. Copy a sample Universal Connector (e.g. `PSM-VNCClientSample` / AutoDeployed variant).
3. Rename ID to your component (`PSM-SSMS`, `PSM-IBM-CMOD`, …).
4. Under **Target Settings**:
   - **ClientDispatcher** / executable path → your deployed dispatcher
   - **ClientApp** → thick client path when required
   - **Client Specific** parameters as needed (`BlockUserInput`, custom flags)
5. Import the ZIP for **shared** deployment so all PSM servers receive the package under `PSM\Components\Connectors\…`.
6. **Platform Management** → target platform → **UI & Workflows → Connection Components** → Add → set ID + Enabled = Yes.
7. Ensure account safe/platform mapping allows Connect with the new CC.

## Recording / window visibility

Provide administrators:

- Main window **title**
- Main window **class**

so PSM does not hide the window during monitoring.

## Hardening checklist

- [ ] Compiled EXE only (no AutoIt3.exe + script)
- [ ] Official `PSMGenericClientWrapper.au3` used at compile time
- [ ] AppLocker paths include client + dispatcher + helpers (`cmdkey`, etc.)
- [ ] No credentials in scripts or logs
- [ ] Failure paths close the client process
- [ ] Version pin documented for SSMS / CMOD client builds

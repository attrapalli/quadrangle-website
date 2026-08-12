# PSMGenericClientWrapper.au3

This file is **proprietary CyberArk content** shipped on every PSM under:

`…\Program Files (x86)\CyberArk\PSM\Components\PSMGenericClientWrapper.au3`

## What to do

1. Copy `PSMGenericClientWrapper.au3` from a PSM server into this `shared/` folder (or next to your dispatcher `.au3`).
2. Do **not** edit the wrapper.
3. Also copy for local testing:
   - `PSMGenericClientDriver.dll`
   - `PSMGenericClientDriver.xml`

Your dispatcher scripts `#include` either:

```autoit
#include "..\shared\PSMGenericClientWrapper.au3"
#include "..\shared\ThickClientHelpers.au3"
```

or adjust paths to match your compile folder layout.

## API surface you will call

| Function | Purpose |
|----------|---------|
| `PSMGenericClient_Init` | Start API |
| `PSMGenericClient_GetSessionProperty` | Read Username / Password / Address / custom |
| `PSMGenericClient_MapTSDrives` | Optional drive mapping |
| `PSMGenericClient_SendPID` | Register client PID with PSM |
| `PSMGenericClient_LogWrite` | PSM log |
| `PSMGenericClient_Term` | Cleanup |
| `PSMGenericClient_PSMGetLastErrorString` | Error detail |
| `PSMGenericClient_IsInitialized` | Guard in Error handler |

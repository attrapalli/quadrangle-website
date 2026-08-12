# PVWA configuration

Detailed per-app samples live under `../pvwa-config/`.

## Minimal CC checklist

1. **Connection Components** → Add custom ID (`PSM-SSMS`, `PSM-IBM-CMOD`, …).  
2. Set **ClientApp** / **ClientDispatcher** to the compiled EXE under `PSM\Components`.  
3. Map required account properties (`Address`, `Username`, …).  
4. Bind CC to the platform under **Privileged Session Management**.  
5. Grant users the platform / safe / account permissions.  
6. Smoke-test connect + disconnect + session audit.

## Dispatcher path pattern

```
C:\Program Files (x86)\CyberArk\PSM\Components\PSM-ThickClient-<APP>.exe
```

Keep the same relative layout on every PSM in the farm (or publish via your PSM software deployment).

## Platforms

- Prefer **cloning** a close OOB platform rather than editing built-ins.  
- Keep CPM plugins separate from PSM CC concerns.  
- If the account needs a linked logon account, ensure `LogonAccount_*` properties are available and read them in AutoIt when required.

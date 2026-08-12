# PVWA / platform configuration

## 1. Create the connection component

In PVWA **Administration → Options → Connection Components**:

1. Copy an existing sample (commonly `PSM-VNCClientSample` / AutoIt sample).
2. Set a unique **ID**, e.g. `PSM-SSMS`, `PSM-IBM-CMOD`, `PSM-GenericThickClient`.
3. Under **Target Settings**:
   - `ClientApp` — optional display label
   - `ClientDispatcher` — path to compiled exe, e.g.  
     `{PSMComponentsFolder}\PSM-SSMS.exe`  
     or `{PSMComponentsFolder}\Connectors\PSM-SSMS.exe`
4. Add **User Parameters** / **Target Settings → Client Specific** properties your script reads (`Database`, `Port`, `Instance`, etc.).

If `{PSMComponentsFolder}` does not resolve (non-default layout), set an explicit path or use `{PSMComponentsFolder32}` / `{PSMComponentsFolder64}` to match how you compiled AutoIt.

## 2. Attach to a platform

**Administration → Platform Management → \<platform\> → UI & Workflows → Connection Components**:

- Add connection component ID
- `Enabled` = Yes
- Optionally set as default for that platform

Use a dedicated platform when accounts need extra properties (SSMS `Database`, CMOD folder, etc.).

## 3. Account properties

Ensure accounts provide at least:

| Property | Used by |
|----------|---------|
| Address | Host / server name |
| Username | Login user |
| Password | Login password |
| (custom) Database / Port / Domain / … | Your AutoIt `GetSessionProperty` calls |

## 4. Deploy binaries on every PSM

| Deploy model | Path |
|--------------|------|
| Dedicated PSM | `...\PSM\Components\<dispatcher>.exe` |
| Shared / auto-deployed connectors | `...\PSM\Components\Connectors\<dispatcher>.exe` |

Also install the thick client itself on each PSM (same path as `$CLIENT_EXECUTABLE`).

## 5. Recording / HTML5 gateway

- Session recording works once `SendPID` registers the client process.
- If users connect via HTML5 gateway, ensure the client is usable over the remote desktop channel PSM presents (keyboard/mouse automation still runs on PSM).

## 6. Sample component metadata

See `config/connection-component.sample.json` for a checklist of IDs, dispatcher names, and custom properties to mirror in PVWA.

# Session properties usable in AutoIt

Retrieved with:

```autoit
PSMGenericClient_GetSessionProperty("Username", $TargetUsername)
```

Common properties (not all apply to every platform):

| Property | Typical use |
|---|---|
| `Address` | Target host |
| `Username` | Target user |
| `Password` | Target password |
| `Port` | Non-default port |
| `LogonDomain` | Windows domain |
| `Database` | SSMS / DB clients |
| `PSMClientApp` | Override client path |
| `PSMComponentsFolder` | Components directory |
| `PSMSessionUUID` | Correlation / logging |
| `ClientUserName` / `ClientUserDomainName` | End-user who connected via PVWA |
| `LogonAccount_*` | Linked logon account fields |
| `AllowMappingLocalDrives` | Drive mapping behavior |

Full lists are version-specific; see CyberArk community article on supported AutoIt session properties for your PAM version.

**Rule:** never log `Password` or put it in process command lines unless the vendor provides no other option.

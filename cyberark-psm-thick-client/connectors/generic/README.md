# Generic thick-client template

Copy this folder when onboarding a new desktop application (Toad, SQL Developer, putty variants, custom line-of-business EXE, …).

## Checklist

1. Install client on all PSM servers (identical path).
2. Spy login window → update titles + control IDs.
3. Prefer vendor CLI/SSO flags over UI Send keys when available.
4. Update `package.json` ClientAppPaths.
5. Compile → package → PVWA connection component → platform attach → test.

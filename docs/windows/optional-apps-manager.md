# Joynexa Optional Apps Manager

Each setup kit includes `Manage-JoynexaApps.ps1` and the curated `optional-apps.json` catalog. Applications are opt-in; the setup kit does not install them automatically.

## Commands

List the apps available for an edition:

```powershell
.\Manage-JoynexaApps.ps1 -Mode List -Edition productivity
```

Show edition recommendations:

```powershell
.\Manage-JoynexaApps.ps1 -Mode Recommended -Edition productivity
```

Install an exact catalog package ID:

```powershell
.\Manage-JoynexaApps.ps1 -Mode Install -Edition productivity -AppId Microsoft.VisualStudioCode
```

Uninstall an app only when the manager's local ownership ledger records that it installed the package:

```powershell
.\Manage-JoynexaApps.ps1 -Mode Uninstall -Edition productivity -AppId Microsoft.VisualStudioCode
```

The manager requires WinGet (`winget.exe`). It invokes the exact package ID from the bundled catalog and leaves installer prompts visible so the user can review publishers, agreements, and permission requests. It does not silently accept package agreements, request elevation itself, install apps automatically, remove built-in Windows apps, or modify Windows features and services. Uninstall is restricted to catalog packages recorded in `%LOCALAPPDATA%\Joynexa\managed-apps.json`.

The catalog is a curated starting set, not a guarantee that every publisher's current installer supports every Windows release. Review the WinGet package details and publisher before approving installation. The `legacy` edition has no default recommendations.

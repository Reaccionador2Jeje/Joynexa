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


## Graphical manager

Every setup kit also includes Manage-JoynexaAppsGUI.ps1. From the extracted kit, launch it directly:

```powershell
.\Manage-JoynexaAppsGUI.ps1 -Edition productivity
```

The main Start-JoynexaInstallerGUI.ps1 window also has an **Optional apps** button that opens the catalog for the kit's edition. Select one app and choose Install or Uninstall. Each action requires confirmation and opens a separate PowerShell window so WinGet's publisher, agreement, and installer prompts remain visible. The graphical manager never installs a batch of recommendations automatically. Refresh the catalog view after the WinGet process finishes.

Uninstall still uses the same ownership ledger check as the command-line manager; apps not recorded as installed by Joynexa cannot be removed through this manager. The GUI requires Windows PowerShell and Windows Forms.


## Handoff after edition setup

After current-user visual personalization completes, Install-Joynexa.ps1 asks whether to open the optional applications catalog for the setup kit's edition. Answering N skips it; answering Y opens the graphical manager. This handoff does not install any application. Every individual installation or uninstallation still requires a separate confirmation inside the app manager. The installer remains usable without the optional manager: if its GUI file is absent, personalization completes and the manager can be launched manually when available.

# Joynexa Lightweight Windows Profiles

All six Joynexa editions share the same lightweight baseline. Edition differences are limited to their intended optional app bundles and visual identity; they do not justify separate heavy background services.

## Shared baseline

- Start with a properly licensed, supported Windows installation.
- Keep Microsoft Defender, Windows Update, firewall, Secure Boot, driver signature enforcement, accessibility services, and core Windows components available.
- Do not install optional Joynexa apps by default. The user chooses what to add.
- Use the reversible Light profile for current-user visual effects: disable window/taskbar animations, shadows and transparency, reduce menu delay, and select Windows' best-performance visual-effects preference.
- Keep the default shell and normal Windows application compatibility.
- Do not claim a fixed RAM/CPU reduction without repeatable before/after measurements on the same hardware and Windows build.

## Edition intent

| Edition | Lightweight approach |
|---|---|
| Core | Minimal Joynexa additions; no bundled optional app suite |
| Play | Same base; gaming utilities and launchers remain opt-in |
| Productivity | Same base; development and office tools remain opt-in |
| Modern | Same base on officially supported Windows 11 hardware |
| Retro | Same base only on a supported, licensed Windows version; compatibility must be measured |
| Legacy | Preservation/documentation profile, not advertised as secure or currently supported |

## Apply the profile

From an extracted edition setup kit, after signing into Windows:

```powershell
powershell -NoProfile -File .\\Start-JoynexaRuntime.ps1 -Action Light
```

Other modes are available:

```powershell
powershell -NoProfile -File .\\Start-JoynexaRuntime.ps1 -Action Balanced
powershell -NoProfile -File .\\Start-JoynexaRuntime.ps1 -Action Performance
powershell -NoProfile -File .\\Start-JoynexaRuntime.ps1 -Action Restore
```

The optimizer stores the original values under %LOCALAPPDATA%\\Joynexa\\optimization-backup.json. Restore returns those current-user visual settings to their pre-Joynexa values.

## Scope and limits

This is a conservative visual-effects optimization, not yet a component-removal or debloating engine. It does not remove inbox apps, services, scheduled tasks, drivers, Windows features, Defender, Windows Update, or protected files. It does not bypass Windows hardware requirements or licensing.

A future image-customization phase must use explicit allowlists, preserve servicing and recovery, verify dependencies, and pass clean-install, update, driver, security, and application-compatibility tests before any component can be marked verified.

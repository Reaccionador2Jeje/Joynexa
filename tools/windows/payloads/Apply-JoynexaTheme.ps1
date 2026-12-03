# Joynexa Theme Applier
# Applies edition colors to the signed-in user's Windows profile only.
[CmdletBinding()]
param(
  [string]$ManifestPath = (Join-Path $PSScriptRoot 'joynexa-setup.json')
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $ManifestPath -PathType Leaf)) {
  throw "Joynexa manifest not found: $ManifestPath"
}
$manifest = Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json
if ($manifest.product -ne 'Joynexa Windows' -or $manifest.schema_version -ne 1) {
  throw 'Unsupported Joynexa setup manifest.'
}
$edition = [string]$manifest.edition
$palette = $manifest.palette
foreach ($name in @('accent','background','surface','foreground','muted')) {
  if ([string]$palette.$name -notmatch '^#[0-9A-Fa-f]{6}$') {
    throw "Invalid palette color: $name"
  }
}

function ConvertTo-WindowsColor([string]$Hex) {
  $rgb = $Hex.TrimStart('#')
  $r = [Convert]::ToInt32($rgb.Substring(0,2),16)
  $g = [Convert]::ToInt32($rgb.Substring(2,2),16)
  $b = [Convert]::ToInt32($rgb.Substring(4,2),16)
  # DWM ColorizationColor uses the Windows ABGR DWORD representation.
  return [uint32](0xC4000000L -bor ($b -shl 16) -bor ($g -shl 8) -bor $r)
}

$personalize = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
$dwm = 'HKCU:\Software\Microsoft\Windows\DWM'
New-Item -Path $personalize -Force | Out-Null
New-Item -Path $dwm -Force | Out-Null

$accentColor = ConvertTo-WindowsColor ([string]$palette.accent)
New-ItemProperty -Path $personalize -Name SystemUsesLightTheme -PropertyType DWord -Value 0 -Force | Out-Null
New-ItemProperty -Path $personalize -Name AppsUseLightTheme -PropertyType DWord -Value 0 -Force | Out-Null
New-ItemProperty -Path $personalize -Name EnableTransparency -PropertyType DWord -Value 1 -Force | Out-Null
New-ItemProperty -Path $personalize -Name ColorPrevalence -PropertyType DWord -Value 1 -Force | Out-Null
New-ItemProperty -Path $dwm -Name ColorizationColor -PropertyType DWord -Value $accentColor -Force | Out-Null
New-ItemProperty -Path $dwm -Name ColorizationAfterglow -PropertyType DWord -Value $accentColor -Force | Out-Null

Write-Output "Joynexa $edition theme applied to the current Windows user."
Write-Output "Accent: $($palette.accent); dark mode and transparency enabled."
Write-Output 'No system-wide policy, service, driver, activation, or security setting was changed.'

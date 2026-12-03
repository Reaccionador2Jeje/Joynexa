# Joynexa Windows Lightweight Engine
# Reversible, current-user visual-performance preferences only.
[CmdletBinding()]
param(
    [ValidateSet('Light','Balanced','Performance','Restore')]
    [string]$Mode = 'Light'
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$backupRoot = Join-Path $env:LOCALAPPDATA 'Joynexa'
$backupPath = Join-Path $backupRoot 'optimization-backup.json'
$targets = @(
    @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='TaskbarAnimations'; Kind='DWord' },
    @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ListviewAlphaSelect'; Kind='DWord' },
    @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ListviewShadow'; Kind='DWord' },
    @{ Path='HKCU:\Control Panel\Desktop'; Name='MenuShowDelay'; Kind='String' },
    @{ Path='HKCU:\Control Panel\Desktop\WindowMetrics'; Name='MinAnimate'; Kind='String' },
    @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Name='EnableTransparency'; Kind='DWord' },
    @{ Path='HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\VisualEffects'; Name='VisualFXSetting'; Kind='DWord' }
)

if ($Mode -eq 'Restore') {
    if (-not (Test-Path -LiteralPath $backupPath)) { throw "No Joynexa optimization backup exists at $backupPath." }
    $saved = Get-Content -LiteralPath $backupPath -Raw | ConvertFrom-Json
    foreach ($entry in $saved) {
        if (-not (Test-Path -LiteralPath $entry.Path)) { New-Item -Path $entry.Path -Force | Out-Null }
        if ($entry.Existed) {
            New-ItemProperty -Path $entry.Path -Name $entry.Name -PropertyType $entry.Kind -Value $entry.Value -Force | Out-Null
        } else {
            Remove-ItemProperty -Path $entry.Path -Name $entry.Name -ErrorAction SilentlyContinue
        }
    }
    Write-Host 'Original current-user visual settings restored.'
    exit 0
}

# Capture original values once; Restore always returns to the pre-Joynexa state.
if (-not (Test-Path -LiteralPath $backupPath)) {
    New-Item -ItemType Directory -Path $backupRoot -Force | Out-Null
    $saved = foreach ($item in $targets) {
        $key = if (Test-Path -LiteralPath $item.Path) { Get-Item -LiteralPath $item.Path } else { $null }
        $exists = $null -ne $key -and ($key.GetValueNames() -contains $item.Name)
        $value = if ($exists) { $key.GetValue($item.Name, $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames) } else { $null }
        [pscustomobject]@{ Path=$item.Path; Name=$item.Name; Kind=$item.Kind; Existed=$exists; Value=$value }
    }
    $saved | ConvertTo-Json -Depth 5 | Set-Content -LiteralPath $backupPath -Encoding UTF8
}

$values = switch ($Mode) {
    'Light' {
        @{ TaskbarAnimations=0; ListviewAlphaSelect=0; ListviewShadow=0; MenuShowDelay='100'; MinAnimate='0'; EnableTransparency=0; VisualFXSetting=2 }
    }
    'Performance' {
        @{ TaskbarAnimations=0; ListviewAlphaSelect=0; ListviewShadow=0; MenuShowDelay='50'; MinAnimate='0'; EnableTransparency=0; VisualFXSetting=2 }
    }
    default {
        @{ TaskbarAnimations=1; ListviewAlphaSelect=1; ListviewShadow=1; MenuShowDelay='150'; MinAnimate='1'; EnableTransparency=0; VisualFXSetting=1 }
    }
}
foreach ($item in $targets) {
    if (-not (Test-Path -LiteralPath $item.Path)) { New-Item -Path $item.Path -Force | Out-Null }
    New-ItemProperty -Path $item.Path -Name $item.Name -PropertyType $item.Kind -Value $values[$item.Name] -Force | Out-Null
}
Write-Host "Joynexa $Mode lightweight profile applied to the current Windows user."
Write-Host "Backup: $backupPath"
Write-Host 'This changes reversible visual-effects preferences only.'
Write-Host 'No services, startup entries, scheduled tasks, Defender, Windows Update, drivers, or security policies were changed.'
Write-Host 'Sign out and back in if some visual changes do not appear immediately.'

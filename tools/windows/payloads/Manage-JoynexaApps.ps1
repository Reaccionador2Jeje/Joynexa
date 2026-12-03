# Joynexa Optional Apps Manager
# Installs and uninstalls only exact WinGet IDs listed in the bundled catalog.
[CmdletBinding()]
param(
    [Parameter(Mandatory=$true)]
    [ValidateSet('List','Recommended','Install','Uninstall')]
    [string]$Mode,
    [Parameter(Mandatory=$true)]
    [ValidateSet('core','play','productivity','modern','retro','legacy')]
    [string]$Edition,
    [string]$AppId
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$catalogPath = Join-Path $PSScriptRoot 'optional-apps.json'
if (-not (Test-Path -LiteralPath $catalogPath -PathType Leaf)) {
    throw "Optional-app catalog is missing: $catalogPath"
}
$catalog = Get-Content -LiteralPath $catalogPath -Raw | ConvertFrom-Json
if ($catalog.schema_version -ne 1 -or $catalog.package_manager -ne 'winget') {
    throw 'Unsupported Joynexa optional-app catalog.'
}
$apps = @($catalog.applications)
if ($apps.Count -eq 0) { throw 'The optional-app catalog is empty.' }

$seen = @{}
foreach ($app in $apps) {
    if ([string]::IsNullOrWhiteSpace([string]$app.id) -or $app.id -notmatch '^[A-Za-z0-9][A-Za-z0-9._-]+$') {
        throw 'Catalog contains an invalid package ID.'
    }
    if ($seen.ContainsKey([string]$app.id)) { throw "Duplicate package ID in catalog: $($app.id)" }
    $seen[[string]$app.id] = $true
    if (@($app.editions) -notcontains $Edition) { continue }
}
$available = @($apps | Where-Object { @($_.editions) -contains $Edition })
$defaults = @($catalog.edition_defaults.$Edition)
$ledgerRoot = Join-Path $env:LOCALAPPDATA 'Joynexa'
$ledgerPath = Join-Path $ledgerRoot 'managed-apps.json'

function Read-Ledger {
    if (-not (Test-Path -LiteralPath $ledgerPath -PathType Leaf)) { return @() }
    $data = @(Get-Content -LiteralPath $ledgerPath -Raw | ConvertFrom-Json)
    foreach ($id in $data) {
        if (-not $seen.ContainsKey([string]$id)) {
            throw "The Joynexa ownership ledger contains an ID absent from the catalog: $id"
        }
    }
    return @($data | ForEach-Object { [string]$_ } | Select-Object -Unique)
}
function Save-Ledger([string[]]$Ids) {
    New-Item -ItemType Directory -Path $ledgerRoot -Force | Out-Null
    @($Ids | Sort-Object -Unique) | ConvertTo-Json | Set-Content -LiteralPath $ledgerPath -Encoding UTF8
}
function Resolve-App([string]$Id) {
    if ([string]::IsNullOrWhiteSpace($Id)) { throw '-AppId is required for Install and Uninstall.' }
    $match = @($available | Where-Object { $_.id -ceq $Id })
    if ($match.Count -ne 1) { throw "App '$Id' is not available in the $Edition catalog." }
    return $match[0]
}

switch ($Mode) {
    'List' {
        $available | Select-Object name,id,publisher,category,description | Format-Table -AutoSize
        Write-Host 'List mode is read-only.'
    }
    'Recommended' {
        $recommended = @($available | Where-Object { $defaults -contains $_.id })
        if ($recommended.Count -eq 0) { Write-Host "No default optional apps are recommended for $Edition." }
        else { $recommended | Select-Object name,id,publisher,category | Format-Table -AutoSize }
        Write-Host 'Recommendations are opt-in; nothing is installed automatically.'
    }
    'Install' {
        $app = Resolve-App $AppId
        $winget = Get-Command winget.exe -ErrorAction SilentlyContinue
        if (-not $winget) { throw 'WinGet is unavailable. Install or update Microsoft App Installer, then retry.' }
        $ledger = @(Read-Ledger)
        if ($ledger -contains $app.id) { Write-Host "$($app.name) is already tracked as managed by Joynexa."; exit 0 }
        Write-Host "Starting exact package install: $($app.name) ($($app.id))"
        Write-Host 'Review the publisher, installer prompts, and any permission request before approving.'
        & $winget.Source install --id $app.id --exact --source winget
        if ($LASTEXITCODE -ne 0) { throw "WinGet install failed with exit code $LASTEXITCODE. The Joynexa ledger was not changed." }
        Save-Ledger (@($ledger) + @($app.id))
        Write-Host "Installed and recorded as Joynexa-managed: $($app.name)"
    }
    'Uninstall' {
        $app = Resolve-App $AppId
        $ledger = @(Read-Ledger)
        if ($ledger -notcontains $app.id) {
            throw "Joynexa will not uninstall '$($app.id)': it is not recorded as installed by this manager."
        }
        $winget = Get-Command winget.exe -ErrorAction SilentlyContinue
        if (-not $winget) { throw 'WinGet is unavailable; no changes were made.' }
        Write-Host "Requesting uninstall of Joynexa-managed app: $($app.name)"
        & $winget.Source uninstall --id $app.id --exact --source winget
        if ($LASTEXITCODE -ne 0) { throw "WinGet uninstall failed with exit code $LASTEXITCODE. The Joynexa ledger was preserved." }
        Save-Ledger (@($ledger | Where-Object { $_ -cne $app.id }))
        Write-Host "Uninstalled and removed from the Joynexa ownership ledger: $($app.name)"
    }
}

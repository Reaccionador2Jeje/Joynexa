# Joynexa Optional Apps — graphical, opt-in WinGet catalog browser.
[CmdletBinding()]
param([Parameter(Mandatory=$true)][ValidateSet('core','play','productivity','modern','retro','legacy')][string]$Edition)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
if ([Environment]::OSVersion.Platform -ne [PlatformID]::Win32NT) { throw 'Run this app manager on Windows.' }
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
$catalogPath = Join-Path $PSScriptRoot 'optional-apps.json'
$managerPath = Join-Path $PSScriptRoot 'Manage-JoynexaApps.ps1'
foreach ($path in @($catalogPath,$managerPath)) { if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "Required Joynexa app-manager file is missing: $path" } }
$catalog = Get-Content -LiteralPath $catalogPath -Raw -Encoding UTF8 | ConvertFrom-Json
if ($catalog.schema_version -ne 1 -or $catalog.package_manager -ne 'winget') { throw 'Unsupported optional-app catalog.' }
$apps = @($catalog.applications | Where-Object { @($_.editions) -contains $Edition })
$defaults = @($catalog.edition_defaults.$Edition)
$form = New-Object System.Windows.Forms.Form
$form.Text = 'Joynexa Optional Apps'; $form.StartPosition = 'CenterScreen'
$form.Size = New-Object System.Drawing.Size(760,560); $form.MinimumSize = New-Object System.Drawing.Size(760,560)
$form.BackColor = [System.Drawing.Color]::FromArgb(18,26,40); $form.ForeColor = [System.Drawing.Color]::FromArgb(240,245,250)
$form.Font = New-Object System.Drawing.Font('Segoe UI',9)
$title = New-Object System.Windows.Forms.Label
$title.Text = 'OPTIONAL APPLICATIONS'; $title.Font = New-Object System.Drawing.Font('Segoe UI',18,[System.Drawing.FontStyle]::Bold)
$title.ForeColor = [System.Drawing.Color]::FromArgb(75,190,180); $title.Location = New-Object System.Drawing.Point(22,18); $title.Size = New-Object System.Drawing.Size(520,36)
$form.Controls.Add($title)
$subtitle = New-Object System.Windows.Forms.Label
$subtitle.Text = "Edition: $Edition  •  Nothing installs until you choose Install."
$subtitle.Location = New-Object System.Drawing.Point(25,58); $subtitle.Size = New-Object System.Drawing.Size(690,25)
$form.Controls.Add($subtitle)
$list = New-Object System.Windows.Forms.ListView
$list.Location = New-Object System.Drawing.Point(24,94); $list.Size = New-Object System.Drawing.Size(695,310)
$list.View = [System.Windows.Forms.View]::Details; $list.FullRowSelect = $true; $list.GridLines = $true; $list.MultiSelect = $false; $list.HideSelection = $false
$list.BackColor = [System.Drawing.Color]::FromArgb(29,41,59); $list.ForeColor = [System.Drawing.Color]::FromArgb(235,242,248)
[void]$list.Columns.Add('Application',190); [void]$list.Columns.Add('Publisher',175); [void]$list.Columns.Add('Category',105); [void]$list.Columns.Add('WinGet ID',210)
$form.Controls.Add($list)
$status = New-Object System.Windows.Forms.Label
$status.Location = New-Object System.Drawing.Point(25,414); $status.Size = New-Object System.Drawing.Size(690,38)
$status.Text = 'Select an app. Recommendations are marked; review publisher prompts in the console.'
$form.Controls.Add($status)
$refresh = {
    $list.Items.Clear()
    foreach ($app in $apps) {
        $item = New-Object System.Windows.Forms.ListViewItem([string]$app.name)
        [void]$item.SubItems.Add([string]$app.publisher); [void]$item.SubItems.Add([string]$app.category); [void]$item.SubItems.Add([string]$app.id)
        if ($defaults -contains $app.id) { $item.Font = New-Object System.Drawing.Font($list.Font,[System.Drawing.FontStyle]::Bold) }
        $item.Tag = [string]$app.id; [void]$list.Items.Add($item)
    }
    if ($apps.Count -eq 0) { $status.Text = "No catalog apps are available for the $Edition edition." }
}
$selectedId = {
    if ($list.SelectedItems.Count -ne 1) { [System.Windows.Forms.MessageBox]::Show('Select one application first.','Joynexa') | Out-Null; return $null }
    return [string]$list.SelectedItems[0].Tag
}
$launchManager = {
    param([string]$Mode,[string]$Id)
    $powershell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    if (-not (Test-Path -LiteralPath $powershell -PathType Leaf)) { throw 'Windows PowerShell was not found.' }
    $args = @('-NoExit','-NoProfile','-ExecutionPolicy','RemoteSigned','-File',('"{0}"' -f $managerPath),'-Mode',$Mode,'-Edition',$Edition)
    if ($Id) { $args += @('-AppId',$Id) }
    Start-Process -FilePath $powershell -ArgumentList $args | Out-Null
    $status.Text = "Opened a PowerShell window for $Mode. Review prompts there; return here and refresh when it finishes."
}
$recommended = New-Object System.Windows.Forms.Button
$recommended.Text = 'Show recommended'; $recommended.Location = New-Object System.Drawing.Point(24,466); $recommended.Size = New-Object System.Drawing.Size(150,36)
$form.Controls.Add($recommended)
$install = New-Object System.Windows.Forms.Button
$install.Text = 'Install selected'; $install.Location = New-Object System.Drawing.Point(184,466); $install.Size = New-Object System.Drawing.Size(145,36)
$install.BackColor = [System.Drawing.Color]::FromArgb(39,133,128); $install.ForeColor = [System.Drawing.Color]::White
$form.Controls.Add($install)
$uninstall = New-Object System.Windows.Forms.Button
$uninstall.Text = 'Uninstall selected'; $uninstall.Location = New-Object System.Drawing.Point(339,466); $uninstall.Size = New-Object System.Drawing.Size(155,36)
$form.Controls.Add($uninstall)
$refreshButton = New-Object System.Windows.Forms.Button
$refreshButton.Text = 'Refresh list'; $refreshButton.Location = New-Object System.Drawing.Point(504,466); $refreshButton.Size = New-Object System.Drawing.Size(105,36)
$form.Controls.Add($refreshButton)
$close = New-Object System.Windows.Forms.Button
$close.Text = 'Close'; $close.Location = New-Object System.Drawing.Point(619,466); $close.Size = New-Object System.Drawing.Size(100,36)
$form.Controls.Add($close)
$recommended.Add_Click({
    $ids = @($defaults)
    $first = @($list.Items | Where-Object { $ids -contains [string]$_.Tag } | Select-Object -First 1)
    if ($first.Count -gt 0) { $first[0].Selected = $true; $first[0].EnsureVisible() }
    $status.Text = if ($ids.Count) { 'Recommended apps are shown in bold. Select and install them one at a time.' } else { "No default recommendations for $Edition." }
})
$install.Add_Click({
    $id = & $selectedId
    if (-not $id) { return }
    $app = @($apps | Where-Object { $_.id -ceq $id }) | Select-Object -First 1
    $message = "Open WinGet to install $($app.name) from $($app.publisher)?" + [Environment]::NewLine + [Environment]::NewLine + 'Review and approve all publisher and installer prompts in the separate console.'
    $answer = [System.Windows.Forms.MessageBox]::Show($message,'Confirm optional app installation',[System.Windows.Forms.MessageBoxButtons]::YesNo,[System.Windows.Forms.MessageBoxIcon]::Question)
    if ($answer -ne [System.Windows.Forms.DialogResult]::Yes) { return }
    try { & $launchManager 'Install' $id } catch { [System.Windows.Forms.MessageBox]::Show($_.Exception.Message,'Joynexa error') | Out-Null }
})
$uninstall.Add_Click({
    $id = & $selectedId
    if (-not $id) { return }
    $app = @($apps | Where-Object { $_.id -ceq $id }) | Select-Object -First 1
    $message = "Request WinGet to uninstall $($app.name)?" + [Environment]::NewLine + [Environment]::NewLine + 'The manager permits this only if its ownership ledger records the app as installed by Joynexa.'
    $answer = [System.Windows.Forms.MessageBox]::Show($message,'Confirm managed-app uninstall',[System.Windows.Forms.MessageBoxButtons]::YesNo,[System.Windows.Forms.MessageBoxIcon]::Warning)
    if ($answer -ne [System.Windows.Forms.DialogResult]::Yes) { return }
    try { & $launchManager 'Uninstall' $id } catch { [System.Windows.Forms.MessageBox]::Show($_.Exception.Message,'Joynexa error') | Out-Null }
})
$refreshButton.Add_Click($refresh)
$close.Add_Click({ $form.Close() })
& $refresh
[void]$form.ShowDialog()

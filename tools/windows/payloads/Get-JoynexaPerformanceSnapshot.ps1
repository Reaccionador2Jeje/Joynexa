# Joynexa Windows Performance Snapshot
# Read-only inventory; records a comparable snapshot without changing Windows.
[CmdletBinding()]
param(
    [string]$OutputPath = (Join-Path (Get-Location) 'joynexa-performance-report.json')
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$os = Get-CimInstance -ClassName Win32_OperatingSystem
$cpu = Get-CimInstance -ClassName Win32_Processor | Select-Object -First 1
$computer = Get-CimInstance -ClassName Win32_ComputerSystem
$disks = @(Get-CimInstance -ClassName Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {
    [ordered]@{
        device_id = $_.DeviceID
        size_bytes = [int64]$_.Size
        free_bytes = [int64]$_.FreeSpace
    }
})
$processes = @(Get-Process | Sort-Object WorkingSet64 -Descending)
$totalProcessMemory = [int64](($processes | Measure-Object -Property WorkingSet64 -Sum).Sum)
$topProcesses = @($processes | Select-Object -First 10 | ForEach-Object {
    [ordered]@{
        name = $_.ProcessName
        process_id = $_.Id
        working_set_bytes = [int64]$_.WorkingSet64
    }
})
$report = [ordered]@{
    schema_version = 1
    product = 'Joynexa Windows Performance Snapshot'
    captured_at_utc = [DateTime]::UtcNow.ToString('o')
    machine = [ordered]@{
        manufacturer = $computer.Manufacturer
        model = $computer.Model
        architecture = $os.OSArchitecture
    }
    operating_system = [ordered]@{
        caption = $os.Caption
        version = $os.Version
        build_number = $os.BuildNumber
        last_boot_up_time = $os.LastBootUpTime.ToUniversalTime().ToString('o')
        uptime_seconds = [int64]((Get-Date) - $os.LastBootUpTime).TotalSeconds
    }
    cpu = [ordered]@{
        name = $cpu.Name
        logical_processors = [int]$computer.NumberOfLogicalProcessors
        load_percent = if ($null -ne $cpu.LoadPercentage) { [int]$cpu.LoadPercentage } else { $null }
    }
    memory = [ordered]@{
        total_bytes = [int64]$computer.TotalPhysicalMemory
        free_bytes = [int64]$os.FreePhysicalMemory * 1KB
        used_bytes = [int64]($computer.TotalPhysicalMemory - ([int64]$os.FreePhysicalMemory * 1KB))
    }
    processes = [ordered]@{
        count = $processes.Count
        summed_working_set_bytes = $totalProcessMemory
        top_by_working_set = $topProcesses
    }
    fixed_disks = $disks
    measurement_policy = @{
        read_only = $true
        comparable_only_on_same_machine_and_windows_build = $true
        no_performance_saving_claim_without_before_after_snapshots = $true
    }
}
$parent = Split-Path -Parent ([System.IO.Path]::GetFullPath($OutputPath))
if ($parent -and -not (Test-Path -LiteralPath $parent)) {
    New-Item -ItemType Directory -Path $parent -Force | Out-Null
}
$report | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $OutputPath -Encoding UTF8
Write-Host "Joynexa performance snapshot saved: $OutputPath"
Write-Host "Read-only report. Compare snapshots on the same machine and Windows build."

# Joynexa performance snapshots

Joynexa setup kits include `Get-JoynexaPerformanceSnapshot.ps1`, a read-only Windows inventory tool. It records the Windows build, boot time, uptime, CPU identity/load, physical-memory totals/free/used, running-process count and top process working sets, and fixed-disk capacity/free space.

## Capture a baseline

Run the script before applying a Joynexa profile:

```powershell
powershell -NoProfile -File .\Get-JoynexaPerformanceSnapshot.ps1 -OutputPath .\before.json
```

After applying the profile and signing out/in if needed, capture another snapshot:

```powershell
powershell -NoProfile -File .\Get-JoynexaPerformanceSnapshot.ps1 -OutputPath .\after.json
```

Compare snapshots only on the same computer and Windows build, under similar workload and idle conditions. Close the same apps, wait for background activity to settle, and repeat measurements if results vary. Available memory and process working sets fluctuate naturally; a single snapshot is not a benchmark and does not establish causation.

The script is read-only. It does not stop processes, change services, alter startup, modify security settings, or remove Windows components. Joynexa must not claim a RAM, CPU, boot-time, or storage improvement unless reproducible before/after measurements support it.

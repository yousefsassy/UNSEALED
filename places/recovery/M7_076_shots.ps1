# #076A: grab one shot list from the experiment Studio. Set = file of "view|level|dark or fl|base or mock"; T0 = value returned by the Client H.run call; rect is for a 2560x1392 window (use -Probe of M7_074_grab.ps1 to recheck).
param([string]$Set,[string]$Out,[long]$T0,[Parameter(Mandatory)][int]$ProcId)
New-Item -ItemType Directory -Force $Out | Out-Null
$names = Get-Content $Set | ? {$_} | % { $_.Trim().Replace('|','_') }
$tmp = "$Set.names"; $names | Set-Content $tmp
& 'C:\Projects\The Unsealed\places\recovery\M7_074_grab.ps1' -ProcId $ProcId -T0 $T0 -List $tmp -Out $Out -X 2 -Y 196 -W 2115 -H 1124 -Step 1700 -Lead 1300 | Select-Object -Last 2

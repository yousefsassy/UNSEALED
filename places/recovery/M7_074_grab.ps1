# #074 test helper: saves unedited PNG crops of one Studio window (its 3D viewport) on a schedule shared with
# M7_074_LightingHarness.luau, so a batch of captures needs no window focus change and no tool round trip per image.
# Usage: pwsh M7_074_grab.ps1 -ProcId <studio pid> -T0 <unix ms> -List names.txt -Out <dir> -X -Y -W -H [-Step 2000] [-Lead 1500]
# -Probe saves the whole window once, to find the viewport rectangle.
param([int]$ProcId, [long]$T0, [string]$List, [string]$Out, [int]$X, [int]$Y, [int]$W, [int]$H, [int]$Step = 2000, [int]$Lead = 1500, [string]$Probe)
Add-Type -AssemblyName System.Drawing
Add-Type @'
using System; using System.Runtime.InteropServices;
public static class W32 {
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr dc, uint f);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [StructLayout(LayoutKind.Sequential)] public struct R { public int L, T, Rt, B; }
}
'@
[void][W32]::SetProcessDPIAware()
$hwnd = (Get-Process -Id $ProcId).MainWindowHandle
function Grab {
    $r = New-Object W32+R; [void][W32]::GetWindowRect($hwnd, [ref]$r)
    $bmp = New-Object System.Drawing.Bitmap ($r.Rt - $r.L), ($r.B - $r.T)
    $g = [System.Drawing.Graphics]::FromImage($bmp); $dc = $g.GetHdc()
    [void][W32]::PrintWindow($hwnd, $dc, 2); $g.ReleaseHdc($dc); $g.Dispose(); return $bmp
}
if ($Probe) { $b = Grab; $b.Save($Probe); "$($b.Width)x$($b.Height) foreground=$([W32]::GetForegroundWindow() -eq $hwnd)"; return }
$names = Get-Content $List | Where-Object { $_ }
$rect = New-Object System.Drawing.Rectangle $X, $Y, $W, $H
$i = 0
foreach ($n in $names) {
    $wait = $T0 + $i * $Step + $Lead - [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()
    if ($wait -gt 0) { Start-Sleep -Milliseconds $wait }
    $b = Grab; $c = $b.Clone($rect, $b.PixelFormat); $c.Save((Join-Path $Out "$n.png")); $c.Dispose(); $b.Dispose()
    "{0} late={1}ms fg={2}" -f $n, ([DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds() - ($T0 + $i * $Step + $Lead)), ([W32]::GetForegroundWindow() -eq $hwnd)
    $i++
}

# Wait until llama-server reports ready, then release its memory-mapped model pages from RAM.
# The weights already live in VRAM; Windows keeps the released pages as reclaimable cache.
param([int]$Port = 18086, [int]$TimeoutSeconds = 1800)
Add-Type -Namespace QwenRam -Name Native -MemberDefinition '[DllImport("psapi.dll")] public static extern bool EmptyWorkingSet(System.IntPtr hProcess);'
$deadline = (Get-Date).AddSeconds($TimeoutSeconds)
while ((Get-Date) -lt $deadline) {
    try { if ((Invoke-RestMethod "http://127.0.0.1:$Port/health" -TimeoutSec 2).status -eq 'ok') { break } } catch {}
    Start-Sleep -Seconds 3
}
Start-Sleep -Seconds 5
foreach ($p in Get-Process llama-server -ErrorAction SilentlyContinue) {
    [void][QwenRam.Native]::EmptyWorkingSet($p.Handle)
}

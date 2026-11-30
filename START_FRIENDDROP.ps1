$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$server = Join-Path $root 'server'
$fixed = 'C:\cloudflared\cloudflared-windows-amd64.exe'
if (Test-Path $fixed) { $cloudflared = $fixed } else {
    $cmd = Get-Command cloudflared -ErrorAction SilentlyContinue
    if ($cmd) { $cloudflared = $cmd.Source }
}
$log = Join-Path $env:TEMP 'frienddrop-cloudflared.log'
Write-Host 'FriendDrop - Starting'
if (-not $cloudflared) { Write-Host 'cloudflared not found. Install it or add it to PATH.' -ForegroundColor Red; Read-Host 'Press Enter to close'; exit 1 }
if (-not (Test-Path (Join-Path $server 'node_modules'))) { Push-Location $server; try { npm install } finally { Pop-Location }; if ($LASTEXITCODE -ne 0) { Read-Host 'npm install failed. Press Enter'; exit 1 } }
Remove-Item $log -Force -ErrorAction SilentlyContinue
$serverCmd = "cd /d `"$server`" && npm start"
Start-Process cmd.exe -ArgumentList '/k', $serverCmd -WorkingDirectory $server
Start-Sleep -Seconds 2
$tunnelCmd = "& `"$cloudflared`" tunnel --url http://localhost:8787 2>&1 | Tee-Object -FilePath `"$log`""
Start-Process powershell.exe -ArgumentList '-NoExit','-NoProfile','-ExecutionPolicy','Bypass','-Command', $tunnelCmd
$publicUrl=$null
for($i=0;$i-lt 30 -and -not $publicUrl;$i++){ Start-Sleep 1; if(Test-Path $log){$t=Get-Content $log -Raw -ErrorAction SilentlyContinue; if($t -match 'https://[a-z0-9-]+\.trycloudflare\.com'){$publicUrl=$Matches[0]}} }
if($publicUrl){$p=Join-Path $server 'config.json'; $c=Get-Content -Raw $p | ConvertFrom-Json; $c.publicBaseUrl=$publicUrl; $c.apiBaseUrl=$publicUrl; [IO.File]::WriteAllText($p,($c|ConvertTo-Json -Depth 5),[Text.UTF8Encoding]::new($false)); Write-Host "FriendDrop ready: $publicUrl" -ForegroundColor Green } else { Write-Host 'Tunnel URL was not detected. Check the Cloudflare window.' -ForegroundColor Yellow }
Read-Host 'Press Enter to close this launcher'

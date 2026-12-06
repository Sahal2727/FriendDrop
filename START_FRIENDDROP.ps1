$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.Net.Http

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$server = Join-Path $root 'server'
$localUrl = 'http://127.0.0.1:8787'
$configPath = Join-Path $server 'config.json'
$script:cloudflared = $null
$script:nodePath = $null
$base = Join-Path $env:TEMP ('FriendDrop-' + [guid]::NewGuid().ToString('N'))
$serverOut = "$base-server-out.log"; $serverErr = "$base-server-error.log"
$tunnelOut = "$base-tunnel-out.log"; $tunnelErr = "$base-tunnel-error.log"
$installOut = "$base-install-out.log"; $installErr = "$base-install-error.log"
$extractOut = "$base-extract-out.log"; $extractErr = "$base-extract-error.log"
$script:setupProcess = $null; $script:serverProcess = $null; $script:tunnelProcess = $null
$script:phase = 'Starting'; $script:started = Get-Date; $script:url = $null
$script:healthTask = $null; $script:lastHealth = [datetime]::MinValue
$script:httpClient = New-Object System.Net.Http.HttpClient
$script:httpClient.Timeout = [TimeSpan]::FromMilliseconds(1500)

function Set-Status([string]$text, [string]$detail = '') {
    $statusLabel.Text = $text
    $detailBox.Text = $detail
    $detailBox.Visible = -not [string]::IsNullOrWhiteSpace($detail)
}
function Stop-Children {
    foreach ($p in @($script:tunnelProcess,$script:serverProcess,$script:setupProcess)) {
        if ($null -ne $p) { try { if (-not $p.HasExited) { Start-Process -FilePath taskkill.exe -ArgumentList "/PID $($p.Id) /T /F" -WindowStyle Hidden -Wait; $p.WaitForExit(1500) } } catch { try { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } catch {} } }
    }
}
function Get-Output([string[]]$paths) {
    $chunks = foreach ($p in $paths) { if (Test-Path $p) { try { Get-Content -LiteralPath $p -Raw -ErrorAction Stop } catch {} } }
    return (($chunks -join [Environment]::NewLine).Trim())
}
function Fail([string]$message, [string[]]$paths = @()) {
    $script:phase = 'Failed'
    $output = Get-Output $paths
    if ($output.Length -gt 800) { $output = $output.Substring($output.Length - 800) }
    if ($output) { $message += [Environment]::NewLine + [Environment]::NewLine + 'Latest output:' + [Environment]::NewLine + $output }
    Set-Status 'Could not start FriendDrop' $message
    $statusDot.ForeColor = [Drawing.Color]::FromArgb(220,82,82)
}

$form = New-Object Windows.Forms.Form
$form.Text = 'FriendDrop v1.1'; $form.StartPosition = 'CenterScreen'
$form.ClientSize = New-Object Drawing.Size(560,385); $form.MinimumSize = New-Object Drawing.Size(560,385); $form.MaximumSize = New-Object Drawing.Size(560,385)
$form.FormBorderStyle = 'FixedDialog'; $form.MaximizeBox = $false; $form.BackColor = [Drawing.Color]::FromArgb(246,248,251)
$form.Font = New-Object Drawing.Font('Segoe UI',10)
$icon = Join-Path $root 'assets\FriendDrop.ico'
if (Test-Path $icon) { try { $form.Icon = New-Object Drawing.Icon($icon) } catch {} }

$brand = New-Object Windows.Forms.Label
$brand.Text = 'FriendDrop'; $brand.Font = New-Object Drawing.Font('Segoe UI Semibold',20,[Drawing.FontStyle]::Bold); $brand.ForeColor = [Drawing.Color]::FromArgb(30,45,66); $brand.Location = New-Object Drawing.Point(30,22); $brand.Size = New-Object Drawing.Size(300,38); $form.Controls.Add($brand)
$version = New-Object Windows.Forms.Label
$version.Text = 'v1.1'; $version.Font = New-Object Drawing.Font('Segoe UI',9); $version.ForeColor = [Drawing.Color]::FromArgb(105,119,137); $version.Location = New-Object Drawing.Point(410,34); $version.Size = New-Object Drawing.Size(115,22); $version.TextAlign = 'MiddleRight'; $form.Controls.Add($version)

$card = New-Object Windows.Forms.Panel
$card.Location = New-Object Drawing.Point(25,78); $card.Size = New-Object Drawing.Size(510,205); $card.BackColor = [Drawing.Color]::White; $card.BorderStyle = 'FixedSingle'; $form.Controls.Add($card)
$statusDot = New-Object Windows.Forms.Label
$statusDot.Text = '●'; $statusDot.Font = New-Object Drawing.Font('Segoe UI',12,[Drawing.FontStyle]::Bold); $statusDot.ForeColor = [Drawing.Color]::FromArgb(235,177,66); $statusDot.Location = New-Object Drawing.Point(18,14); $statusDot.Size = New-Object Drawing.Size(22,25); $card.Controls.Add($statusDot)
$statusLabel = New-Object Windows.Forms.Label
$statusLabel.Text = 'Preparing FriendDrop…'; $statusLabel.Font = New-Object Drawing.Font('Segoe UI Semibold',10,[Drawing.FontStyle]::Bold); $statusLabel.ForeColor = [Drawing.Color]::FromArgb(48,62,80); $statusLabel.Location = New-Object Drawing.Point(42,16); $statusLabel.Size = New-Object Drawing.Size(440,24); $card.Controls.Add($statusLabel)
$caption = New-Object Windows.Forms.Label
$caption.Text = 'PUBLIC FRIENDDROP URL'; $caption.Font = New-Object Drawing.Font('Segoe UI',8,[Drawing.FontStyle]::Bold); $caption.ForeColor = [Drawing.Color]::FromArgb(119,132,149); $caption.Location = New-Object Drawing.Point(20,54); $caption.Size = New-Object Drawing.Size(300,19); $card.Controls.Add($caption)
$urlBox = New-Object Windows.Forms.TextBox
$urlBox.Text = 'Waiting for Cloudflare Quick Tunnel…'; $urlBox.ReadOnly = $true; $urlBox.BorderStyle = 'FixedSingle'; $urlBox.Font = New-Object Drawing.Font('Segoe UI Semibold',12,[Drawing.FontStyle]::Bold); $urlBox.ForeColor = [Drawing.Color]::FromArgb(39,84,151); $urlBox.BackColor = [Drawing.Color]::FromArgb(248,250,253); $urlBox.Location = New-Object Drawing.Point(18,79); $urlBox.Size = New-Object Drawing.Size(472,38); $card.Controls.Add($urlBox)
$detailBox = New-Object Windows.Forms.TextBox
$detailBox.Multiline = $true; $detailBox.ReadOnly = $true; $detailBox.ScrollBars = 'Vertical'; $detailBox.Font = New-Object Drawing.Font('Segoe UI',8); $detailBox.ForeColor = [Drawing.Color]::FromArgb(145,53,53); $detailBox.BackColor = [Drawing.Color]::FromArgb(255,247,246); $detailBox.Location = New-Object Drawing.Point(18,120); $detailBox.Size = New-Object Drawing.Size(472,72); $detailBox.Visible = $false; $card.Controls.Add($detailBox)

$copyButton = New-Object Windows.Forms.Button
$copyButton.Text = 'Copy Link'; $copyButton.Enabled = $false; $copyButton.FlatStyle = 'Flat'; $copyButton.FlatAppearance.BorderSize = 0; $copyButton.BackColor = [Drawing.Color]::FromArgb(48,111,205); $copyButton.ForeColor = [Drawing.Color]::White; $copyButton.Font = New-Object Drawing.Font('Segoe UI Semibold',9,[Drawing.FontStyle]::Bold); $copyButton.Location = New-Object Drawing.Point(25,305); $copyButton.Size = New-Object Drawing.Size(112,38); $form.Controls.Add($copyButton)
$stopButton = New-Object Windows.Forms.Button
$stopButton.Text = 'Stop Server'; $stopButton.FlatStyle = 'Flat'; $stopButton.FlatAppearance.BorderColor = [Drawing.Color]::FromArgb(207,215,225); $stopButton.BackColor = [Drawing.Color]::White; $stopButton.ForeColor = [Drawing.Color]::FromArgb(59,72,90); $stopButton.Font = New-Object Drawing.Font('Segoe UI',9); $stopButton.Location = New-Object Drawing.Point(147,305); $stopButton.Size = New-Object Drawing.Size(112,38); $form.Controls.Add($stopButton)
$footer = New-Object Windows.Forms.Label
$footer.Text = 'Your files stay on this PC. Keep this window open while sharing.'; $footer.Font = New-Object Drawing.Font('Segoe UI',8); $footer.ForeColor = [Drawing.Color]::FromArgb(119,132,149); $footer.Location = New-Object Drawing.Point(25,354); $footer.Size = New-Object Drawing.Size(510,20); $form.Controls.Add($footer)

$copyReset = New-Object Windows.Forms.Timer; $copyReset.Interval = 1800
$copyReset.Add_Tick({ $copyButton.Text = 'Copy Link'; $copyReset.Stop() })
$copyButton.Add_Click({ if ($script:url) { [Windows.Forms.Clipboard]::SetText($script:url); $copyButton.Text = 'Copied!'; $copyReset.Start() } })
$stopButton.Add_Click({ Stop-Children; $script:phase = 'Stopped'; $script:url = $null; $urlBox.Text = 'Server stopped'; $copyButton.Enabled = $false; $stopButton.Enabled = $false; $statusDot.ForeColor = [Drawing.Color]::FromArgb(145,155,169); Set-Status 'FriendDrop is stopped' })
$form.Add_FormClosing({ Stop-Children; $timer.Stop(); $copyReset.Stop(); $script:httpClient.Dispose() })

$timer = New-Object Windows.Forms.Timer; $timer.Interval = 500
$timer.Add_Tick({
    if ($script:phase -in @('Stopped','Failed')) { return }
    if ($script:phase -eq 'Starting') {
        $setupScript = Join-Path $root 'SETUP_FRIENDDROP.ps1'
        if (-not (Test-Path $setupScript) -or -not (Test-Path (Join-Path $root 'server.zip'))) { Fail 'FriendDrop setup files are missing. Re-extract the complete FriendDrop ZIP.'; return }
        $script:phase = 'Bootstrapping'; $script:started = Get-Date
        Set-Status 'Preparing FriendDrop for first use…' 'First launch checks for installed runtimes and prepares any missing files. Later launches reuse the setup.'
        try {
            Remove-Item $installOut,$installErr -Force -ErrorAction SilentlyContinue
            $setupArgs = '-NoLogo -NoProfile -ExecutionPolicy Bypass -File "' + $setupScript + '" -ProjectRoot "' + $root + '"'
            $script:setupProcess = Start-Process -FilePath powershell.exe -ArgumentList $setupArgs -WorkingDirectory $root -WindowStyle Hidden -RedirectStandardOutput $installOut -RedirectStandardError $installErr -PassThru
            $stopButton.Enabled = $true
        } catch { Fail "Could not start first-run setup: $($_.Exception.Message)"; return }
        return
    }
    if ($script:phase -eq 'Bootstrapping') {
        if ($script:setupProcess.HasExited) {
            $runtimeStatePath = Join-Path $root 'runtime\frienddrop-runtime.json'
            if (-not (Test-Path $runtimeStatePath)) { Fail 'First-run setup did not create its runtime settings. Check the setup output and try again.' @($installOut,$installErr); return }
            try { $runtimeState = Get-Content -LiteralPath $runtimeStatePath -Raw | ConvertFrom-Json } catch { Fail 'FriendDrop could not read the runtime settings created during setup.' @($installOut,$installErr); return }
            $script:nodePath = $runtimeState.nodePath
            $script:cloudflared = $runtimeState.cloudflaredPath
            if (-not (Test-Path $script:nodePath) -or -not (Test-Path $script:cloudflared) -or -not (Test-Path (Join-Path $server 'server.js')) -or -not (Test-Path (Join-Path $server 'node_modules\express'))) { Fail 'First-run setup finished, but a required runtime or server file is missing. Try setup again.' @($installOut,$installErr); return }
            # A setup shell may report a nonzero exit despite writing its success marker. Trust the marker and required files.
            $script:phase = 'StartingServer'
        } elseif (((Get-Date) - $script:started).TotalMinutes -gt 15) { Fail 'First-run setup timed out. Check your internet connection and try again.' @($installOut,$installErr); return } else { return }
    }
    if ($script:phase -eq 'StartingServer') {
        try { Remove-Item $serverOut,$serverErr -Force -ErrorAction SilentlyContinue; $script:serverProcess = Start-Process -FilePath $script:nodePath -ArgumentList 'server.js' -WorkingDirectory $server -WindowStyle Hidden -RedirectStandardOutput $serverOut -RedirectStandardError $serverErr -PassThru; $script:phase = 'WaitingForServer'; $script:started = Get-Date; $script:lastHealth = [datetime]::MinValue; $stopButton.Enabled = $true; Set-Status 'Starting the local server…' } catch { Fail "Could not start Node.js: $($_.Exception.Message)"; return }
    }
    if ($script:phase -eq 'WaitingForServer') {
        if ($script:serverProcess.HasExited) { Fail "The local server stopped unexpectedly (exit code $($script:serverProcess.ExitCode))." @($serverOut,$serverErr); return }
        if (((Get-Date) - $script:started).TotalSeconds -gt 60) { Fail 'The local server did not become ready within 60 seconds.' @($serverOut,$serverErr); return }
        if ($null -eq $script:healthTask -and ((Get-Date) - $script:lastHealth).TotalSeconds -ge 1) {
            $script:lastHealth = Get-Date
            try { $script:healthTask = $script:httpClient.GetAsync('http://127.0.0.1:8787/health') } catch { $script:healthTask = $null }
        }
        if ($null -ne $script:healthTask -and $script:healthTask.IsCompleted) {
            try {
                $response = $script:healthTask.GetAwaiter().GetResult()
                try {
                    $body = $response.Content.ReadAsStringAsync().GetAwaiter().GetResult()
                    $health = $body | ConvertFrom-Json
                    if ($health.ok -and $script:phase -eq 'WaitingForServer') { $script:phase = 'StartingTunnel' }
                } finally { $response.Dispose() }
            } catch {}
            $script:healthTask = $null
        }
    }
    if ($script:phase -eq 'StartingTunnel') {
        try { Remove-Item $tunnelOut,$tunnelErr -Force -ErrorAction SilentlyContinue; $script:tunnelProcess = Start-Process -FilePath $script:cloudflared -ArgumentList @('tunnel','--url',$localUrl) -WorkingDirectory $root -WindowStyle Hidden -RedirectStandardOutput $tunnelOut -RedirectStandardError $tunnelErr -PassThru; $script:phase = 'WaitingForTunnel'; $script:started = Get-Date; Set-Status 'Server is ready. Connecting Cloudflare…' } catch { Fail "Could not start cloudflared: $($_.Exception.Message)"; return }
    }
    if ($script:phase -in @('WaitingForTunnel','Ready')) {
        if ($script:tunnelProcess.HasExited -and -not $script:url) { Fail "Cloudflare Quick Tunnel stopped unexpectedly (exit code $($script:tunnelProcess.ExitCode))." @($tunnelOut,$tunnelErr); return }
        $output = Get-Output @($tunnelOut,$tunnelErr)
        if ($output -match '(?i)https://[a-z0-9-]+\.trycloudflare\.com') {
            $found = $Matches[0].TrimEnd('.',',',';',')',']','"',"'" )
            if ($found -ne $script:url) {
                try {
                    $cfg = Get-Content -LiteralPath $configPath -Raw | ConvertFrom-Json; $cfg.publicBaseUrl = $found; $cfg.apiBaseUrl = $found
                    [IO.File]::WriteAllText($configPath,($cfg | ConvertTo-Json -Depth 10),(New-Object Text.UTF8Encoding($false)))
                    $script:url = $found; $urlBox.Text = $found; $copyButton.Enabled = $true; $script:phase = 'Ready'; $statusDot.ForeColor = [Drawing.Color]::FromArgb(55,172,112); Set-Status 'FriendDrop is ready to share'
                } catch { Fail "URL found, but server/config.json could not be updated: $($_.Exception.Message)" @($tunnelOut,$tunnelErr); return }
            }
        } elseif ($script:phase -eq 'WaitingForTunnel' -and ((Get-Date) - $script:started).TotalSeconds -gt 60) {
            Fail 'Cloudflare did not provide a trycloudflare.com URL within 60 seconds. Check your connection and cloudflared installation.' @($tunnelOut,$tunnelErr); return
        }
    }
})
$timer.Start()
[void]$form.ShowDialog()

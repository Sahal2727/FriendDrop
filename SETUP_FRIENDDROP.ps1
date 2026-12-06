param([Parameter(Mandatory=$true)][string]$ProjectRoot)
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$root = [IO.Path]::GetFullPath($ProjectRoot)
$server = Join-Path $root 'server'
$runtime = Join-Path $root 'runtime'
$nodeDir = Join-Path $runtime 'node'
$nodeExe = $null
$npmCli = $null
$cloudflaredExe = $null
function Get-Download([string]$Uri, [string]$Destination) {
    Invoke-WebRequest -Uri $Uri -OutFile $Destination -UseBasicParsing
}
if (-not (Test-Path (Join-Path $server 'server.js'))) {
    $archive = Join-Path $root 'server.zip'
    if (-not (Test-Path $archive)) { throw 'The included server.zip is missing. Re-extract the complete FriendDrop download.' }
    Expand-Archive -LiteralPath $archive -DestinationPath $root -Force
}
New-Item -ItemType Directory -Path $runtime -Force | Out-Null
# Reuse a system Node.js installation when both node.exe and npm are available.
$systemNode = Get-Command node.exe -ErrorAction SilentlyContinue
if ($systemNode) {
    $systemNodeDir = Split-Path -Parent $systemNode.Source
    $systemNpmCli = Join-Path $systemNodeDir 'node_modules\npm\bin\npm-cli.js'
    if (Test-Path $systemNpmCli) { $nodeExe = $systemNode.Source; $nodeDir = $systemNodeDir; $npmCli = $systemNpmCli }
}
# Fall back to a runtime already downloaded into this FriendDrop folder.
if (-not $nodeExe) {
    $localNodeExe = Join-Path $nodeDir 'node.exe'
    $localNpmCli = Join-Path $nodeDir 'node_modules\npm\bin\npm-cli.js'
    if ((Test-Path $localNodeExe) -and (Test-Path $localNpmCli)) { $nodeExe = $localNodeExe; $npmCli = $localNpmCli }
}
if (-not $nodeExe) {
    $nodeDir = Join-Path $runtime 'node'
    $nodeExe = Join-Path $nodeDir 'node.exe'
}
if (-not (Test-Path $nodeExe)) {
    Write-Output 'Downloading the official Node.js LTS runtime…'
    $indexPath = Join-Path $env:TEMP ('frienddrop-node-index-' + [guid]::NewGuid().ToString('N') + '.json')
    try {
        Get-Download 'https://nodejs.org/dist/index.json' $indexPath
        $releases = Get-Content -LiteralPath $indexPath -Raw | ConvertFrom-Json
        $release = $releases | Where-Object { $_.lts -and $_.files -contains 'win-x64-zip' } | Select-Object -First 1
        if (-not $release) { throw 'Could not find a Windows x64 Node.js LTS release.' }
        $ver = $release.version
        $zipName = "node-$ver-win-x64.zip"
        $baseUrl = "https://nodejs.org/dist/$ver"
        $zipPath = Join-Path $env:TEMP ('frienddrop-node-' + [guid]::NewGuid().ToString('N') + '.zip')
        $sumPath = Join-Path $env:TEMP ('frienddrop-node-sums-' + [guid]::NewGuid().ToString('N') + '.txt')
        $extractPath = Join-Path $env:TEMP ('frienddrop-node-extract-' + [guid]::NewGuid().ToString('N'))
        try {
            Get-Download "$baseUrl/$zipName" $zipPath
            Get-Download "$baseUrl/SHASUMS256.txt" $sumPath
            $line = Get-Content -LiteralPath $sumPath | Where-Object { $_ -match "\s+$([regex]::Escape($zipName))$" } | Select-Object -First 1
            if (-not $line) { throw 'The Node.js archive checksum was not published.' }
            $expected = (($line -split '\s+')[0]).ToLowerInvariant()
            $actual = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
            if ($actual -ne $expected) { throw 'Node.js archive checksum verification failed.' }
            Expand-Archive -LiteralPath $zipPath -DestinationPath $extractPath -Force
            $extractedNode = Join-Path (Join-Path $extractPath ("node-$ver-win-x64")) 'node.exe'
            if (-not (Test-Path $extractedNode)) { throw 'The downloaded Node.js archive did not contain node.exe.' }
            if (Test-Path $nodeDir) { Remove-Item -LiteralPath $nodeDir -Recurse -Force }
            Move-Item -LiteralPath (Join-Path $extractPath ("node-$ver-win-x64")) -Destination $nodeDir
        } finally {
            Remove-Item -LiteralPath $zipPath,$sumPath,$extractPath -Recurse -Force -ErrorAction SilentlyContinue
        }
    } finally { Remove-Item -LiteralPath $indexPath -Force -ErrorAction SilentlyContinue }
}
$fixedCloudflared = 'C:\cloudflared\cloudflared-windows-amd64.exe'
if (Test-Path $fixedCloudflared) { $cloudflaredExe = $fixedCloudflared }
else {
    $cloudflaredCommand = Get-Command cloudflared.exe -ErrorAction SilentlyContinue
    if (-not $cloudflaredCommand) { $cloudflaredCommand = Get-Command cloudflared -ErrorAction SilentlyContinue }
    if ($cloudflaredCommand) { $cloudflaredExe = $cloudflaredCommand.Source }
    elseif (Test-Path (Join-Path $runtime 'cloudflared.exe')) { $cloudflaredExe = Join-Path $runtime 'cloudflared.exe' }
    else { $cloudflaredExe = Join-Path $runtime 'cloudflared.exe' }
}
if (-not (Test-Path $cloudflaredExe)) {
    Write-Output 'Downloading the official Cloudflare cloudflared client…'
    $partial = "$cloudflaredExe.download"
    try {
        Get-Download 'https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe' $partial
        if ((Get-Item -LiteralPath $partial).Length -lt 1MB) { throw 'The cloudflared download looks incomplete.' }
        Move-Item -LiteralPath $partial -Destination $cloudflaredExe -Force
    } finally { Remove-Item -LiteralPath $partial -Force -ErrorAction SilentlyContinue }
}
if (-not (Test-Path (Join-Path $server 'node_modules\express'))) {
    Write-Output 'Installing FriendDrop server dependencies…'
    if (-not $npmCli) { $npmCli = Join-Path $nodeDir 'node_modules\npm\bin\npm-cli.js' }
    if (-not (Test-Path $npmCli)) { throw 'The Node.js archive is missing npm. Please retry the setup.' }
    $npmArgs = '"' + $npmCli + '" ci --no-audit --no-fund'; $proc = Start-Process -FilePath $nodeExe -ArgumentList $npmArgs -WorkingDirectory $server -Wait -PassThru -NoNewWindow
    if ($proc.ExitCode -ne 0) { throw "npm ci failed with exit code $($proc.ExitCode). Check your internet connection and retry." }
}
if (-not (Test-Path (Join-Path $server 'server.js')) -or -not (Test-Path (Join-Path $server 'node_modules\express')) -or -not (Test-Path $cloudflaredExe)) {
    throw 'FriendDrop setup did not finish. Close this window and try again.'
}
$runtimeState = @{ nodePath = $nodeExe; cloudflaredPath = $cloudflaredExe }
[IO.File]::WriteAllText((Join-Path $runtime 'frienddrop-runtime.json'), ($runtimeState | ConvertTo-Json), (New-Object Text.UTF8Encoding($false)))
Write-Output 'FriendDrop setup is complete.'
exit 0

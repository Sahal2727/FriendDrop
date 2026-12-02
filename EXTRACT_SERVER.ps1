$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$archive = Join-Path $root 'server.zip'
$serverEntry = Join-Path $root 'server\server.js'

try {
    if (Test-Path -LiteralPath $serverEntry) { exit 0 }
    if (-not (Test-Path -LiteralPath $archive)) { throw 'The server folder and server.zip are both missing.' }
    Expand-Archive -LiteralPath $archive -DestinationPath $root -Force
    if (-not (Test-Path -LiteralPath $serverEntry)) { throw 'server.zip was extracted, but server/server.js was not found. The archive may be damaged or have the wrong folder structure.' }
    exit 0
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 1
}

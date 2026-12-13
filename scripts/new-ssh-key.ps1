param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9_-]*$')]
    [string]$HostName
)

$keyPath = Join-Path $env:USERPROFILE ".ssh\id_ed25519_$HostName"
if ((Test-Path -LiteralPath $keyPath) -or (Test-Path -LiteralPath "$keyPath.pub")) {
    throw "A key file already exists at $keyPath or $keyPath.pub. Nothing was overwritten."
}

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $keyPath) | Out-Null
& ssh-keygen -t ed25519 -f $keyPath -C "windows-to-$HostName"
if ($LASTEXITCODE -ne 0) { throw "ssh-keygen failed with exit code $LASTEXITCODE." }

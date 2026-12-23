# Copies the Loki and Grafana volumes, and the gateway's Caddy and Authelia
# volumes, to compressed archives, one set per run:
#   pwsh containers/observability/backup.ps1 [-Destination D:\Backups\observability] [-Keep 7]
# Loki is stopped for the copy so its files are consistent. Alloy on the
# machines keeps the lines it cannot send meanwhile and sends them afterwards.
# The Caddy archive holds the private key of the gateway's root certificate.
# Keep the archives private. Restore: see the README, section "Backup".
[CmdletBinding()]
param(
  [string]$Destination = (Join-Path $HOME 'Backups\observability'),
  [int]$Keep = 7
)
$ErrorActionPreference = 'Stop'
$volumes = @(
  @{ Project = 'observability'; Volume = 'loki-data' },
  @{ Project = 'observability'; Volume = 'grafana-data' },
  @{ Project = 'gateway'; Volume = 'caddy-data' },
  @{ Project = 'gateway'; Volume = 'authelia-data' }
)
$stamp = (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ')
New-Item -ItemType Directory -Path $Destination -Force | Out-Null
$dest = (Resolve-Path -LiteralPath $Destination).Path

$loki = "observability-loki-1"
$wasRunning = (docker inspect -f '{{.State.Running}}' $loki) -eq 'true'
try {
  if ($wasRunning) { docker stop $loki | Out-Null }
  foreach ($v in $volumes) {
    $volume = $v.Volume
    $name = "$($v.Project)_$volume"
    $file = "$volume-$stamp.tar.gz"
    docker run --rm -v "${name}:/v:ro" -v "${dest}:/b" alpine tar czf "/b/$file" -C /v .
    if ($LASTEXITCODE -ne 0) { throw "Backup of $name failed" }
    Write-Host ("{0}  {1:N1} MB" -f $file, ((Get-Item (Join-Path $dest $file)).Length / 1MB))
  }
} finally {
  if ($wasRunning) { docker start $loki | Out-Null }
}

foreach ($volume in $volumes.Volume) {
  Get-ChildItem -LiteralPath $dest -Filter "$volume-*.tar.gz" | Sort-Object Name -Descending |
    Select-Object -Skip $Keep | Remove-Item -Force
}

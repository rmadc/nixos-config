# Compares the ra.mad records here with the copy in homelab-ansible, which naked
# serves. They must be identical. Run from anywhere; expects the two
# repositories side by side under the same parent folder.
$mine = Join-Path $PSScriptRoot '..\modules\ra.mad.hosts'
$theirs = Join-Path $PSScriptRoot '..\..\homelab-ansible\roles\dns\files\ra.mad.hosts'
if (-not (Test-Path $theirs)) { Write-Error "Not found: $theirs"; exit 2 }
$a = (Get-FileHash $mine -Algorithm SHA256).Hash
$b = (Get-FileHash $theirs -Algorithm SHA256).Hash
if ($a -eq $b) { Write-Host 'Records are identical.'; exit 0 }
Write-Host 'Records DIFFER:'
Write-Host "  nixos-config    $a"
Write-Host "  homelab-ansible $b"
exit 1

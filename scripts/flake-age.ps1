# Shows each flake input of this repository with its branch, revision and age,
# read from flake.lock. Run it from the repository root:
#   pwsh scripts/flake-age.ps1
$lock = Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot '..\flake.lock') | ConvertFrom-Json
$now = [DateTimeOffset]::UtcNow
$lock.nodes.PSObject.Properties | Where-Object { $_.Name -ne 'root' } | ForEach-Object {
  $locked = $_.Value.locked
  $updated = [DateTimeOffset]::FromUnixTimeSeconds([int64]$locked.lastModified)
  [pscustomobject]@{
    Input     = $_.Name
    Branch    = $_.Value.original.ref
    Revision  = $locked.rev.Substring(0, 8)
    Updated   = $updated.ToString('yyyy-MM-dd')
    AgeDays   = [int]($now - $updated).TotalDays
  }
} | Format-Table -AutoSize

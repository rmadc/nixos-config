<#
Creates the Jenkins jobs that check the homelab repositories, one multibranch
pipeline each, from the Jenkinsfile in its root. Jobs that exist are left alone.
Previews unless -Apply is given.

  pwsh containers/jenkins/jobs.ps1
  pwsh containers/jenkins/jobs.ps1 -Apply

It reads JENKINS_USER and JENKINS_TOKEN from -EnvFile. Jenkins' `github-token`
credential must cover every repository listed here, or its job finds nothing.
#>
param(
    [switch]$Apply,
    [string]$Url = 'http://localhost:8080',
    [string]$EnvFile = (Join-Path $HOME '.config/homelab-backstage.env')
)
$ErrorActionPreference = 'Stop'
$repositories = 'homelab-compose', 'homelab-k8s', 'homelab-ansible', 'homelab-terraform', 'homelab-backstage'

$values = @{}
foreach ($line in Get-Content $EnvFile) {
    if ($line -match '^\s*([A-Z_]+)\s*=\s*(.*)$') { $values[$Matches[1]] = $Matches[2].Trim() }
}
$pair = "$($values.JENKINS_USER):$($values.JENKINS_TOKEN)"
$headers = @{ Authorization = 'Basic ' + [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($pair)) }
$existing = (Invoke-RestMethod -Headers $headers "$Url/api/json?tree=jobs[name]").jobs.name
$template = Get-Content -Raw (Join-Path $PSScriptRoot 'job-template.xml')

foreach ($repository in $repositories) {
    if ($existing -contains $repository) { Write-Output "$repository exists"; continue }
    if (-not $Apply) { Write-Output "$repository would be created"; continue }
    Invoke-RestMethod -Method Post -Headers $headers -ContentType 'application/xml' `
        -Body $template.Replace('@REPOSITORY@', $repository) "$Url/createItem?name=$repository" | Out-Null
    Write-Output "$repository created"
}

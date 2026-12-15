<#
.SYNOPSIS
  Invites many people to the GitHub organization and puts each one in a team.

.DESCRIPTION
  Reads a CSV with email,team columns (see members.example.csv).
  Requires a token with admin:org scope and the org already created.
  People already in the org are skipped.

.EXAMPLE
  $env:GITHUB_TOKEN = "ghp_..."
  $env:GITHUB_ORG   = "viocity"
  .\scripts\invite-members.ps1 -Csv .\members.csv
#>
param(
    [string]$Org = $env:GITHUB_ORG,
    [string]$Token = $env:GITHUB_TOKEN,
    [Parameter(Mandatory = $true)][string]$Csv,
    [string]$ApiBase = 'https://api.github.com'
)

if (-not $Org -or -not $Token) { throw 'Set GITHUB_ORG and GITHUB_TOKEN first.' }
if (-not (Test-Path $Csv)) { throw "CSV not found: $Csv" }

$headers = @{
    Authorization          = "Bearer $Token"
    Accept                 = 'application/vnd.github+json'
    'User-Agent'           = 'viocity-invite'
    'X-GitHub-Api-Version' = '2022-11-28'
}

$teamIds = @{}
function Get-TeamId([string]$slug) {
    if ($teamIds.ContainsKey($slug)) { return $teamIds[$slug] }
    $team = Invoke-RestMethod -Method GET -Uri "$ApiBase/orgs/$Org/teams/$slug" -Headers $headers
    $teamIds[$slug] = $team.id
    return $team.id
}

$rows = Import-Csv $Csv
foreach ($row in $rows) {
    $email = $row.email.Trim()
    if (-not $email) { continue }
    $body = @{ email = $email; role = 'direct_member' }
    if ($row.team) {
        try { $body.team_ids = @(Get-TeamId $row.team.Trim()) }
        catch { Write-Host "  team '$($row.team)' not found - inviting without team" }
    }
    try {
        Invoke-RestMethod -Method POST -Uri "$ApiBase/orgs/$Org/invitations" -Headers $headers `
            -Body ($body | ConvertTo-Json -Depth 5) -ContentType 'application/json' | Out-Null
        Write-Host "invited $email -> $($row.team)"
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 422) { Write-Host "skip $email (already invited or member)" }
        else { Write-Host "FAILED $email ($status)" }
    }
}

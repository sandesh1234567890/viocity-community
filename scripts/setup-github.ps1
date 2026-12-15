<#
.SYNOPSIS
  One-time GitHub organization setup for VIO CITY Engineering.

.DESCRIPTION
  Creates teams, grants each team the right permission on the Uber project repos
  (drive = API, viocity-app = Flutter app, .github = community), and protects main.

  Isolation rule: the organization contains ONLY the Uber project. Sandesh's other
  projects stay in his personal account and are never linked to a team here.

  Idempotent: safe to re-run. Existing teams are kept, permissions are re-applied.

.EXAMPLE
  $env:GITHUB_TOKEN = "ghp_..."
  $env:GITHUB_ORG   = "viocity"
  .\scripts\setup-github.ps1
#>
param(
    [string]$Org = $env:GITHUB_ORG,
    [string]$Token = $env:GITHUB_TOKEN,
    [string]$ApiBase = 'https://api.github.com'
)

if (-not $Org -or -not $Token) { throw 'Set GITHUB_ORG and GITHUB_TOKEN first (see README.md).' }

$headers = @{
    Authorization          = "Bearer $Token"
    Accept                 = 'application/vnd.github+json'
    'User-Agent'           = 'viocity-setup'
    'X-GitHub-Api-Version' = '2022-11-28'
}

function Invoke-Gh {
    param([string]$Method, [string]$Path, $Body)
    $uri = "$ApiBase$Path"
    try {
        if ($null -ne $Body) {
            return Invoke-RestMethod -Method $Method -Uri $uri -Headers $headers `
                -Body ($Body | ConvertTo-Json -Depth 8) -ContentType 'application/json'
        }
        return Invoke-RestMethod -Method $Method -Uri $uri -Headers $headers
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -in 404, 409, 422) {
            Write-Host "  skip ($status) $Method $Path"
            return $null
        }
        throw
    }
}

# ---------------------------------------------------------------------------
# 1. Lock down org defaults.
#    Base permission "none" means a member sees a repo ONLY through a team.
#    Since the org only contains the Uber project, that is exactly what we want:
#    Uber repos are shared through teams, anything else is invisible.
# ---------------------------------------------------------------------------
Write-Host '1. Locking down organization defaults...'
Invoke-Gh PATCH "/orgs/$Org" @{
    default_repository_permission          = 'none'
    members_can_create_repositories        = $false
    members_can_create_private_repositories = $false
    members_can_create_public_repositories = $false
    members_can_fork_private_repositories  = $false
} | Out-Null

# ---------------------------------------------------------------------------
# 2. Teams and their permissions per repo.
#    "pull"     = can view/clone (check the whole Uber project)
#    "triage"   = pull + manage issues
#    "push"     = write branches and PRs
#    "maintain" = manage repo (leads)
#    "admin"    = settings/teams/secrets (owners)
# ---------------------------------------------------------------------------
$projectRepos = @('drive', 'viocity-app', '.github')

$teams = @(
    @{ name = 'owners';       permission = 'admin';    repos = $projectRepos },
    @{ name = 'leads';        permission = 'maintain'; repos = @('drive', 'viocity-app') },
    @{ name = 'ui-team';      permission = 'push';     repos = @('viocity-app', 'drive') },
    @{ name = 'backend-team'; permission = 'push';     repos = @('drive', 'viocity-app') },
    @{ name = 'qa';           permission = 'push';     repos = @('drive', 'viocity-app') },
    @{ name = 'finance-ops';  permission = 'pull';     repos = @('drive') }
)

# Every team can at least view the whole Uber project.
$readEverywhere = @('drive', 'viocity-app')

Write-Host '2. Creating teams...'
foreach ($team in $teams) {
    Write-Host "   team $($team.name)"
    Invoke-Gh POST "/orgs/$Org/teams" @{
        name        = $team.name
        privacy     = 'closed'
        description = "VIO CITY $($team.name)"
    } | Out-Null

    foreach ($repo in $readEverywhere) {
        Invoke-Gh PUT "/orgs/$Org/teams/$($team.name)/repos/$Org/$repo" @{ permission = 'pull' } | Out-Null
    }
    foreach ($repo in $team.repos) {
        Invoke-Gh PUT "/orgs/$Org/teams/$($team.name)/repos/$Org/$repo" @{ permission = $team.permission } | Out-Null
    }
}

# ---------------------------------------------------------------------------
# 3. Protect main on both code repos.
# ---------------------------------------------------------------------------
Write-Host '3. Protecting main...'
foreach ($repo in @('drive', 'viocity-app')) {
    Write-Host "   $repo/main"
    Invoke-Gh PUT "/repos/$Org/$repo/branches/main/protection" @{
        required_status_checks          = @{ strict = $true; contexts = @('ci') }
        enforce_admins                  = $false
        required_pull_request_reviews   = @{
            required_approving_review_count = 1
            dismiss_stale_reviews          = $true
            require_code_owner_reviews     = $true
        }
        allow_force_pushes              = $false
        allow_deletions                 = $false
    } | Out-Null
}

Write-Host ''
Write-Host 'Done.'
Write-Host 'Next: invite people to the org, then add each person to exactly one team.'
Write-Host 'Do not add other projects to this org - keep them in your personal account.'

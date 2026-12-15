# VIO CITY · Engineering Community

This repository is the organization-wide `.github` community repo for the VIO CITY
engineering team. It holds shared docs, PR/issue templates and the one-time GitHub
setup script used to create teams and permissions.

## Repos in the organization

| Repo | What it holds | Who owns it |
|---|---|---|
| `drive` | Express + MongoDB API (trips, auth, payments, settlements) | backend team |
| `viocity-app` | Flutter rider + captain app | UI team |
| `.github` | This community repo (templates, docs, setup scripts) | leads |

## Start here

1. Read [TEAM.md](TEAM.md) for team structure and the permission matrix.
2. Read [CONTRIBUTING.md](CONTRIBUTING.md) for the branch/PR workflow.
3. Leads run `scripts/setup-github.ps1` once (see below) to create teams, grant
   permissions and protect `main`.

## Try the app

The installable APK and demo logins are documented in the app repo README
(`viocity-app/README.md`). Short version: install `apk/viocity-app-release.apk`
on an Android phone, then log in with the rider or captain demo account.

## One-time GitHub setup

Requires a classic GitHub token with `admin:org` and `repo` scopes (the org owner
creates it at <https://github.com/settings/tokens>).

```powershell
$env:GITHUB_TOKEN = "ghp_..."
$env:GITHUB_ORG   = "viocity"          # your organization name
.\scripts\setup-github.ps1
```

The script is idempotent: teams that exist are skipped, permissions are re-applied.

## Working agreements

- Nobody pushes directly to `main`. Every change goes through a pull request.
- One approval from a code owner is required; two for payments/settlements/safety code.
- `main` must pass CI (`flutter analyze` for the app, `node --check` for the backend).
- Small PRs (< 400 changed lines) get reviewed faster.

## Access rules

- Members can view and contribute to every Uber project repo.
- Other projects of the owner stay outside this organization and are not visible.
- Add people to teams, never as direct collaborators.

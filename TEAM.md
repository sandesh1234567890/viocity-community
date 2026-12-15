# Team structure & permissions (30 people)

Team-level access, not per-person access. People are added to a team once and inherit
its permissions on every repo the team is linked to.

## GitHub teams

Everyone in the org can **view the whole Uber project** (app + API). Write access stays
with the team that owns that area.

| Team | Members (target) | Uber repos visible | Write access | Can merge to main? |
|---|---|---|---|---|
| `owners` | 2 (org owners) | all | Admin on all Uber repos | Yes |
| `leads` | 3 (UI lead, backend lead, QA lead) | all | Maintain on both repos | Yes |
| `ui-team` | 12 Flutter devs | all | **Write** on both Uber repos | Only via approved PR |
| `backend-team` | 10 Node/Mongo devs | all | **Write** on both Uber repos | Only via approved PR |
| `qa` | 3 testers | all | **Write** on both Uber repos | Only via approved PR |
| `finance-ops` | 2 ops/finance | all | Read-only | No |

Total: 32 seats (30 contributors + 2 owners).

## What members can and cannot see

- **Can see:** every repo of the Uber project: `drive` (API), `viocity-app` (Flutter app), `.github`.
- **Cannot see:** any other project (tryon-live, portfolio, ava-agent, VIO city clone, etc.).
  Those live in Sandesh's personal account and are never added to this organization.
- Enforcement: org base permission is **none** - a member sees a repo only because a team
  was linked to it. Only the Uber repos are linked.
- Never add a person as a direct repo collaborator; team membership only.
- Never create a repo for another project inside this org.

## What each permission level means here

- **Read**: can clone, open issues, comment.
- **Triage**: read + manage issues, labels, assignees, close issues (QA).
- **Write**: push branches to the repo, open PRs (UI/backend devs). Cannot push to `main`.
- **Maintain**: manage the repo (leads), can merge protected PRs.
- **Admin**: settings, teams, secrets (owners only).

## Branch protection on `main` (both repos)

- Require a pull request before merging.
- Require 1 approval; 2 approvals for paths owned by payments/settlements/safety.
- Dismiss stale approvals when new commits are pushed.
- Require status checks: `ci` (analyze / node check).
- Require branches to be up to date before merging.
- Restrict who can push to `main`: `owners` and `leads` only.
- No force pushes, no deletions.

## CODEOWNERS split

`CODEOWNERS` in each repo decides who must approve what:

- `viocity-app`: `lib/features/` -> `@ui-team`; `lib/services/` and `lib/core/` -> `@ui-team` + `@backend-team`
- `drive`: `controllers/`, `services/`, `models/` -> `@backend-team`; `public/admin/` -> `@backend-team` + `@leads`
- Safety/payment files require a `leads` review.

## Inviting 30 people

1. Create the org (Free plan is enough for private repos with unlimited collaborators).
2. Run `scripts/setup-github.ps1` to create teams and link repos.
3. Invite people to the org, then add each person to exactly one team.
4. Never give a person direct repo access - team access only, so offboarding is one removal.

## Everyday flow

`git switch -c feat/my-change` -> commit -> push -> open PR -> CI -> review -> merge.
Details in [CONTRIBUTING.md](CONTRIBUTING.md).

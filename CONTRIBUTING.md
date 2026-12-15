# Contributing to VIO CITY

## Setup

- Install Flutter (3.38+), Node 18+, and the Android SDK.
- App: `cd viocity-app && flutter pub get && flutter run`
- Backend: `cd drive && npm install && npm run dev` (needs a `.env` with Mongo/JWT values)

## Branches

`main` is protected. Work on a branch named after the change:

```
feat/<short-name>      new feature
fix/<short-name>       bug fix
docs/<short-name>      documentation only
chore/<short-name>     tooling, deps, cleanup
```

## Pull requests

1. Keep one PR = one change. Split big features.
2. Fill the PR template (what, why, how tested, screenshots for UI).
3. CI must pass: `flutter analyze` for the app, `node --check` for the backend.
4. Ask a code owner for review (CODEOWNERS is applied automatically).
5. Squash-merge when approved. Delete the branch after merge.

## Commit messages

```
feat(driver): document verification flow
fix(fare): round the minimum fare correctly
docs(team): add permission matrix
```

## Code rules

- **App**: no new `warning`-level analyzer issues; UI text in English; use the design tokens in `app_theme.dart`.
- **Backend**: validate every request body; never trust the client for money, ride state or payment status; add `node --check`-clean code.
- **Both**: secrets only in `.env`, never in code or commits.
- Anything touching payments, settlements or safety needs two reviews.

## Issues

Use the templates. Bug reports need steps to reproduce, expected/actual, and a screenshot or log.

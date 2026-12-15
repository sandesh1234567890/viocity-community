# Security policy

## Report privately

Do **not** open a public issue for a security problem. Mail the leads
(sandeshsurwase2005@gmail.com) or use GitHub's private vulnerability reporting on the repo.

Include: what is affected, steps to reproduce, impact, and any suggested fix.

## Secrets

- All keys live in `.env` / GitHub Actions secrets, never in code.
- If a key leaks: rotate it first, then clean the history.
- Production data (rides, customer phones, driver documents, payment ids) must never
  appear in issues, PRs, screenshots or logs.

## In scope

The Flutter app, the Express API, the admin panel, auth/OTP, payments and settlements.

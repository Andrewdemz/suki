# Git Branching Strategy

Suki uses a protected-main, staging-first workflow. Production is not deployed yet; merging to `main` must not be treated as an instruction to deploy.

## Long-lived branches

- `main`: reviewed, release-ready code. This is the production source of truth.
- `develop`: integration branch. This will become the source for staging deployments when staging infrastructure is provisioned.

## Short-lived branches

Create branches from the appropriate base and use these prefixes:

- `feat/<short-description>`: new feature, from `develop`.
- `fix/<short-description>`: non-emergency bug fix, from `develop`.
- `chore/<short-description>`: maintenance, docs, tooling, from `develop`.
- `hotfix/<short-description>`: urgent production fix, from `main`.

Use lowercase kebab-case descriptions. Keep each branch focused and delete it after merge when practical.

## Pull request flow

1. Open feature, fix, and chore pull requests against `develop`.
2. Keep pull requests draft until implementation and validation are ready.
3. Run the required checks documented in `CONTRIBUTING.md`; report checks that could not run. Never claim an unrun check passed.
4. Review security, authorization, privacy, database migration compatibility, API/client compatibility, and operational impact.
5. Merge only after required checks pass and review is complete.
6. Prepare a release pull request from `develop` into `main`; verify the exact diff and release notes before merging.
7. Production deployment, once configured, must be a separate approved workflow. A merge or tag alone must not deploy to production.

For a hotfix, open a pull request from `hotfix/*` into `main`. After it is merged, backport the same fix to `develop` with a pull request.

## Safety rules

- Do not commit directly to `main` or `develop`.
- Do not force-push or rewrite shared branch history.
- Do not merge a feature branch into `main` to bypass integration testing.
- Do not retarget or merge an existing pull request without checking its base, head, and diff.
- Keep development, staging, and production credentials and data isolated.
- Never use real customer data in development or tests.
- Prefer backward-compatible, expand-and-contract database migrations.
- Do not perform destructive database, storage, or production operations through routine CI.

## Commit and review hygiene

Use clear imperative commit messages. Pull requests should explain the motivation, user-visible behavior, security/privacy impact, migration impact, validation results, and any rollout or rollback steps. Follow `CONTRIBUTING.md` and `CODE_OF_CONDUCT.md`.

# Contributing to Suki

Thank you for considering contributing to Suki. Contributions may include bug fixes, security improvements, documentation, tests, and user-facing features.

## Before You Start

- Check existing issues and pull requests to avoid duplicating work.
- For significant changes, open an issue first to discuss the proposed approach.
- Keep changes focused and explain the problem they solve.
- Never include secrets, access tokens, private keys, production credentials, or real customer data in commits, tests, logs, or issue reports.
- Follow the project's security and privacy requirements. Report suspected vulnerabilities privately to the maintainers rather than publishing exploit details in a public issue.
- Be respectful and follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Development Requirements

- Use the Rust toolchain pinned by `rust-toolchain.toml`.
- Preserve the workspace's locked dependency versions; do not update `Cargo.lock` without a clear reason.
- Prefer explicit error handling and validation. Avoid panics in application paths.
- Add or update tests for behavior changes, especially authorization, payment, order-state, and concurrency-sensitive logic.
- Keep database migrations safe and compatible with the supported MariaDB version.
- Do not weaken authentication, authorization, input validation, encryption, integrity checks, or rate limits to make tests pass.

## Required Validation

Run the applicable checks:

```bash
cargo fmt --all -- --check
cargo check --workspace --locked
cargo clippy --workspace --all-targets --locked -- -D warnings
cargo test --workspace --locked
```

All four checks are expected to pass before a pull request is considered ready. If a check cannot be run because it requires an unavailable service, platform, or test database, explain the limitation and provide the exact output. Do not claim that a check passed unless it was actually run.

For database-backed integration tests, use a disposable test database and follow the setup instructions in [docs/SETUP.md](docs/SETUP.md). Never point tests at production data.

## Pull Requests

Include the following in your pull request description:

- A concise explanation of the change and its motivation.
- Relevant issue links.
- A summary of security, privacy, database, and API impact.
- Tests added or updated.
- The exact validation commands run and whether each passed.
- Screenshots or recordings for UI changes, where useful.

Keep pull requests reviewable. Call out breaking changes, migration requirements, configuration changes, and operational steps explicitly.

## Review Expectations

Maintainers may request changes, additional tests, or clarification before merging. Passing automated checks is necessary but does not replace code review or security review.

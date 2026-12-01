## Summary

Describe the change and why it is needed.

## Related issue

Link related issues, or write "None".

## Impact review

- [ ] Security and authorization impact reviewed.
- [ ] Customer privacy and personal-data handling reviewed.
- [ ] Database migrations are safe and compatible with MariaDB 11.8.
- [ ] API and client compatibility reviewed.
- [ ] Operational configuration and deployment steps documented.
- [ ] No secrets, private keys, production credentials, or real customer data added.

## Validation

Run the required checks from `CONTRIBUTING.md` and report their actual results.

- [ ] `cargo fmt --all -- --check`
- [ ] `cargo check --workspace --locked`
- [ ] `cargo clippy --workspace --all-targets --locked -- -D warnings`
- [ ] `cargo test --workspace --locked`

Additional checks (if applicable):

- [ ] GitHub Actions workflow YAML validated.
- [ ] Database migrations tested against a disposable MariaDB database.
- [ ] Android build checked.
- [ ] iOS build checked.
- [ ] UI screenshots or recordings attached when useful.

## Code of Conduct

- [ ] I have read and agree to follow `CODE_OF_CONDUCT.md`.
- [ ] This contribution follows the project's respectful, inclusive, and professional standards.

## Notes and limitations

List any checks that could not be run, why they could not be run, and the exact error/output. Do not mark an unrun check as passed.

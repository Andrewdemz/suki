# Suki Hybrid On-Chain Audit

This directory contains the isolated Solana program and database foundation for Suki's hybrid audit system.

## Architecture

MariaDB remains the business source of truth. A business transition writes its audit event and outbox row in the same database transaction as the business change. A separate Rust worker canonicalizes events, creates salted SHA-256 commitments, batches commitments into a Merkle tree, submits the root to Solana, and records the finalized transaction metadata.

Solana stores only:
- Suki application identifier
- Batch sequence and identifier
- Merkle root and previous root
- Event count and schema version
- Authorized submitter and recorded slot/time metadata

Do not put customer names, addresses, phone numbers, GCash references, payment evidence, product descriptions, or raw event payloads on-chain.

## Layout

- `programs/suki-audit`: Anchor program for append-only batch-root registration.
- `migrations/001_audit_outbox.sql`: MariaDB audit-event, commitment, outbox, batch, membership, and submission tables.
- `SECURITY_REVIEW.md`: design-level security review and release gates.

## Solana program

Prerequisites: a compatible Solana/Agave CLI, Anchor CLI, and Rust toolchain. The Suki root workspace is intentionally not changed; this Anchor project is isolated so Anchor dependencies do not affect the mobile/backend workspace.

1. Generate a program keypair and replace the placeholder in `programs/suki-audit/src/lib.rs` and `Anchor.toml`:
   ```sh
   solana-keygen new --outfile target/deploy/suki_audit-keypair.json
   solana address -k target/deploy/suki_audit-keypair.json
   ```
2. Update both program ID declarations with that address.
3. Install the Anchor version compatible with the pinned `anchor-lang` dependency.
4. Build and test:
   ```sh
   anchor build
   anchor test
   ```
5. Deploy to Devnet only after tests pass:
   ```sh
   solana config set --url devnet
   anchor deploy
   ```

The checked-in program ID is a placeholder public key. It has no corresponding private key and must be replaced before deployment.

## Required backend behavior

The program is only one part of the feature. Before production, implement the backend event pipeline described below:

1. In each business transaction, insert the business change, immutable audit event, commitment material, and outbox row atomically.
2. Use a versioned canonical encoding. Do not hash ordinary JSON serialization unless its canonicalization rules are fixed and tested.
3. Generate a cryptographically secure 32-byte nonce per event. Store it encrypted or in a suitably protected secret store; never publish it.
4. Compute a domain-separated event commitment and build a documented Merkle tree with domain-separated leaf and internal-node hashes.
5. Claim outbox work atomically with leases/locking. Support multiple workers, retries, and process restarts.
6. Give each logical batch a stable ID and sequence. Re-submission after an ambiguous RPC result must reuse the same batch identity and root.
7. Mark a batch finalized only after querying Solana at `finalized` commitment and verifying the expected program, account, sequence, and root.
8. Expose authorized event proofs and verify the event commitment, Merkle path, and finalized on-chain batch.

Solana outages must never block checkout or normal business operations. Pending outbox rows must remain durable.

## Event scope

Initial business event groups:
- Orders: created, accepted, rejected, cancelled, completed
- Payments: submitted, verified, rejected, reconciled
- Refunds: requested, approved, rejected, processed
- Delivery: assigned, picked up, completed, failed
- Vendor settlements: created, approved, paid

Add catalog and administrative events after the first release is stable. Record outcomes separately from requests.

## Important limitation

A valid commitment proves that Suki anchored a particular event representation. It does not prove that the event was truthful, that GCash settled a payment, or that an administrator acted honestly. Those guarantees still depend on authorization, payment reconciliation, operational controls, and independent evidence.

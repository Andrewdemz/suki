-- Suki hybrid audit foundation.
-- Apply with the existing MariaDB migration runner after reviewing table naming
-- and migration ordering against the current backend schema.

CREATE TABLE IF NOT EXISTS audit_events (
    id BINARY(16) NOT NULL,
    aggregate_type VARCHAR(32) NOT NULL,
    aggregate_id BINARY(16) NOT NULL,
    aggregate_sequence BIGINT UNSIGNED NOT NULL,
    event_type VARCHAR(64) NOT NULL,
    schema_version SMALLINT UNSIGNED NOT NULL,
    occurred_at DATETIME(6) NOT NULL,
    actor_type VARCHAR(32) NOT NULL,
    actor_id BINARY(16) NULL,
    canonical_payload MEDIUMBLOB NOT NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_audit_aggregate_sequence (
        aggregate_type, aggregate_id, aggregate_sequence
    ),
    KEY idx_audit_event_type_time (event_type, occurred_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS audit_event_commitments (
    event_id BINARY(16) NOT NULL,
    commitment_version SMALLINT UNSIGNED NOT NULL,
    event_hash BINARY(32) NOT NULL,
    nonce_ciphertext VARBINARY(256) NOT NULL,
    commitment BINARY(32) NOT NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (event_id),
    UNIQUE KEY uq_audit_commitment (commitment),
    CONSTRAINT fk_audit_commitment_event
        FOREIGN KEY (event_id) REFERENCES audit_events (id)
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS blockchain_outbox (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    event_id BINARY(16) NOT NULL,
    status ENUM('pending', 'claimed', 'batched', 'anchored', 'failed') NOT NULL DEFAULT 'pending',
    attempts INT UNSIGNED NOT NULL DEFAULT 0,
    available_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    claimed_by VARCHAR(128) NULL,
    lease_expires_at DATETIME(6) NULL,
    last_error_code VARCHAR(64) NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
        ON UPDATE CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_blockchain_outbox_event (event_id),
    KEY idx_blockchain_outbox_claim (status, available_at, lease_expires_at),
    CONSTRAINT fk_blockchain_outbox_event
        FOREIGN KEY (event_id) REFERENCES audit_events (id)
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS blockchain_batches (
    id BINARY(16) NOT NULL,
    app_id BINARY(32) NOT NULL,
    sequence_no BIGINT UNSIGNED NOT NULL,
    batch_id BINARY(32) NOT NULL,
    merkle_root BINARY(32) NOT NULL,
    previous_root BINARY(32) NOT NULL,
    event_count INT UNSIGNED NOT NULL,
    schema_version SMALLINT UNSIGNED NOT NULL,
    status ENUM('pending', 'submitted', 'finalized', 'failed') NOT NULL DEFAULT 'pending',
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    finalized_at DATETIME(6) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_blockchain_batch_app_sequence (app_id, sequence_no),
    UNIQUE KEY uq_blockchain_batch_id (batch_id),
    UNIQUE KEY uq_blockchain_batch_root (merkle_root)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS blockchain_batch_events (
    batch_id BINARY(16) NOT NULL,
    event_id BINARY(16) NOT NULL,
    leaf_index INT UNSIGNED NOT NULL,
    leaf_hash BINARY(32) NOT NULL,
    PRIMARY KEY (batch_id, event_id),
    UNIQUE KEY uq_blockchain_event_batch (event_id),
    UNIQUE KEY uq_blockchain_batch_leaf (batch_id, leaf_index),
    CONSTRAINT fk_blockchain_batch_event_batch
        FOREIGN KEY (batch_id) REFERENCES blockchain_batches (id)
        ON DELETE RESTRICT,
    CONSTRAINT fk_blockchain_batch_event_event
        FOREIGN KEY (event_id) REFERENCES audit_events (id)
        ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS blockchain_submissions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    batch_id BINARY(16) NOT NULL,
    attempt_no INT UNSIGNED NOT NULL,
    signature VARCHAR(100) NOT NULL,
    slot BIGINT UNSIGNED NULL,
    confirmation_status ENUM(
        'created', 'sent', 'confirmed', 'finalized', 'expired', 'failed'
    ) NOT NULL DEFAULT 'created',
    last_error_code VARCHAR(64) NULL,
    submitted_at DATETIME(6) NULL,
    finalized_at DATETIME(6) NULL,
    created_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
    PRIMARY KEY (id),
    UNIQUE KEY uq_blockchain_submission_signature (signature),
    UNIQUE KEY uq_blockchain_submission_attempt (batch_id, attempt_no),
    KEY idx_blockchain_submission_status (confirmation_status, created_at),
    CONSTRAINT fk_blockchain_submission_batch
        FOREIGN KEY (batch_id) REFERENCES blockchain_batches (id)
        ON DELETE RESTRICT
) ENGINE=InnoDB;

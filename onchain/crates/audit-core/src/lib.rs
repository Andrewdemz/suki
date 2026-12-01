use sha2::{Digest, Sha256};

const EVENT_DOMAIN: &[u8] = b"SUKI_EVENT_V1";
const LEAF_DOMAIN: &[u8] = b"SUKI_MERKLE_LEAF_V1";
const NODE_DOMAIN: &[u8] = b"SUKI_MERKLE_NODE_V1";

pub type Hash = [u8; 32];

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum AuditError {
    EmptyBatch,
    InvalidProof,
}

pub fn sha256(bytes: &[u8]) -> Hash {
    Sha256::digest(bytes).into()
}

/// Commits to canonical event bytes using a secret 32-byte nonce.
/// Generate the nonce with an OS-backed cryptographically secure RNG.
pub fn event_commitment(canonical_event: &[u8], nonce: &[u8; 32]) -> Hash {
    let event_hash = sha256(canonical_event);
    let mut hasher = Sha256::new();
    hasher.update(EVENT_DOMAIN);
    hasher.update(event_hash);
    hasher.update(nonce);
    hasher.finalize().into()
}

pub fn merkle_leaf(commitment: &Hash) -> Hash {
    let mut hasher = Sha256::new();
    hasher.update(LEAF_DOMAIN);
    hasher.update(commitment);
    hasher.finalize().into()
}

pub fn merkle_parent(left: &Hash, right: &Hash) -> Hash {
    let mut hasher = Sha256::new();
    hasher.update(NODE_DOMAIN);
    hasher.update(left);
    hasher.update(right);
    hasher.finalize().into()
}

/// Odd-width levels duplicate the final node. This is part of the v1 format.
pub fn merkle_root(commitments: &[Hash]) -> Result<Hash, AuditError> {
    if commitments.is_empty() {
        return Err(AuditError::EmptyBatch);
    }

    let mut level: Vec<Hash> = commitments.iter().map(merkle_leaf).collect();
    while level.len() > 1 {
        let mut next = Vec::with_capacity(level.len().div_ceil(2));
        for pair in level.chunks(2) {
            let right = if pair.len() == 2 { pair[1] } else { pair[0] };
            next.push(merkle_parent(&pair[0], &right));
        }
        level = next;
    }

    Ok(level[0])
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct ProofNode {
    pub sibling: Hash,
    pub sibling_is_left: bool,
}

/// Builds an inclusion proof for the commitment at the given leaf index.
pub fn merkle_proof(
    commitments: &[Hash],
    leaf_index: usize,
) -> Result<Vec<ProofNode>, AuditError> {
    if commitments.is_empty() || leaf_index >= commitments.len() {
        return Err(AuditError::InvalidProof);
    }

    let mut level: Vec<Hash> = commitments.iter().map(merkle_leaf).collect();
    let mut index = leaf_index;
    let mut proof = Vec::new();

    while level.len() > 1 {
        let sibling_index = if index % 2 == 0 {
            (index + 1).min(level.len() - 1)
        } else {
            index - 1
        };

        proof.push(ProofNode {
            sibling: level[sibling_index],
            sibling_is_left: sibling_index < index,
        });

        let mut next = Vec::with_capacity(level.len().div_ceil(2));
        for pair in level.chunks(2) {
            let right = if pair.len() == 2 { pair[1] } else { pair[0] };
            next.push(merkle_parent(&pair[0], &right));
        }

        index /= 2;
        level = next;
    }

    Ok(proof)
}

pub fn verify_merkle_proof(
    commitment: &Hash,
    proof: &[ProofNode],
    expected_root: &Hash,
) -> bool {
    let mut current = merkle_leaf(commitment);

    for node in proof {
        current = if node.sibling_is_left {
            merkle_parent(&node.sibling, &current)
        } else {
            merkle_parent(&current, &node.sibling)
        };
    }

    current == *expected_root
}

#[cfg(test)]
mod tests {
    use super::*;

    fn commitment(value: u8) -> Hash {
        event_commitment(&[value], &[value; 32])
    }

    #[test]
    fn commitment_changes_when_nonce_or_event_changes() {
        assert_ne!(
            event_commitment(b"payment verified", &[1; 32]),
            event_commitment(b"payment verified", &[2; 32])
        );
        assert_ne!(
            event_commitment(b"payment verified", &[1; 32]),
            event_commitment(b"refund processed", &[1; 32])
        );
    }

    #[test]
    fn rejects_empty_batch() {
        assert_eq!(merkle_root(&[]), Err(AuditError::EmptyBatch));
    }

    #[test]
    fn verifies_every_leaf_for_even_and_odd_batches() {
        for count in 1..=9 {
            let commitments: Vec<Hash> = (0..count).map(commitment).collect();
            let root = match merkle_root(&commitments) {
                Ok(root) => root,
                Err(error) => panic!("unexpected error: {error:?}"),
            };

            for (index, item) in commitments.iter().enumerate() {
                let proof = match merkle_proof(&commitments, index) {
                    Ok(proof) => proof,
                    Err(error) => panic!("unexpected error: {error:?}"),
                };
                assert!(
                    verify_merkle_proof(item, &proof, &root),
                    "proof failed at index {index} in batch of {count}"
                );
            }
        }
    }

    #[test]
    fn rejects_wrong_leaf_and_wrong_root() {
        let commitments = [commitment(1), commitment(2), commitment(3)];
        let root = match merkle_root(&commitments) {
            Ok(root) => root,
            Err(error) => panic!("unexpected error: {error:?}"),
        };
        let proof = match merkle_proof(&commitments, 0) {
            Ok(proof) => proof,
            Err(error) => panic!("unexpected error: {error:?}"),
        };

        assert!(!verify_merkle_proof(&commitment(9), &proof, &root));
        assert!(!verify_merkle_proof(
            &commitments[0],
            &proof,
            &commitment(8)
        ));
    }

    #[test]
    fn rejects_out_of_range_leaf() {
        assert_eq!(
            merkle_proof(&[commitment(1)], 1),
            Err(AuditError::InvalidProof)
        );
    }
}

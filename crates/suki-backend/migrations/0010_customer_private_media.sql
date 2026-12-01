CREATE TABLE customer_product_requests (
 id CHAR(36) PRIMARY KEY,
 customer_id CHAR(36) NOT NULL,
 description VARCHAR(1000) NOT NULL,
 status VARCHAR(24) NOT NULL DEFAULT 'submitted',
 created_at BIGINT NOT NULL,
 updated_at BIGINT NOT NULL,
 INDEX idx_product_requests_customer_created (customer_id, created_at),
 INDEX idx_product_requests_status_created (status, created_at),
 CONSTRAINT fk_product_requests_customer FOREIGN KEY (customer_id) REFERENCES users(id)
);

CREATE TABLE customer_product_request_media (
 id CHAR(36) PRIMARY KEY,
 request_id CHAR(36) NOT NULL,
 uploader_id CHAR(36) NOT NULL,
 object_key VARCHAR(255) NOT NULL UNIQUE,
 created_at BIGINT NOT NULL,
 INDEX idx_product_request_media_request (request_id, created_at),
 CONSTRAINT fk_product_request_media_request FOREIGN KEY (request_id) REFERENCES customer_product_requests(id) ON DELETE CASCADE,
 CONSTRAINT fk_product_request_media_uploader FOREIGN KEY (uploader_id) REFERENCES users(id)
);

CREATE TABLE order_evidence (
 id CHAR(36) PRIMARY KEY,
 order_id CHAR(36) NOT NULL,
 uploader_id CHAR(36) NOT NULL,
 object_key VARCHAR(255) NOT NULL UNIQUE,
 caption VARCHAR(500) NOT NULL DEFAULT '',
 created_at BIGINT NOT NULL,
 INDEX idx_order_evidence_order_created (order_id, created_at),
 CONSTRAINT fk_order_evidence_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
 CONSTRAINT fk_order_evidence_uploader FOREIGN KEY (uploader_id) REFERENCES users(id)
);

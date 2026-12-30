USE lancert_db;

CREATE TABLE IF NOT EXISTS certificate_qr_codes (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  certificate_id BIGINT NOT NULL,
  qr_token CHAR(48) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_certificate_qr_token (qr_token),
  UNIQUE KEY uq_certificate_active_qr (certificate_id),
  CONSTRAINT fk_certificate_qr_certificate
    FOREIGN KEY (certificate_id) REFERENCES certificates(id)
    ON UPDATE CASCADE ON DELETE CASCADE
);

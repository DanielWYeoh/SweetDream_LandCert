CREATE DATABASE IF NOT EXISTS lancert_db;
USE lancert_db;

CREATE TABLE IF NOT EXISTS owners (
    owner_id INT AUTO_INCREMENT PRIMARY KEY,
    owner_name VARCHAR(160) NOT NULL,
    email VARCHAR(160) UNIQUE,
    phone VARCHAR(30),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS land_parcels (
    parcel_id INT AUTO_INCREMENT PRIMARY KEY,
    parcel_code VARCHAR(40) NOT NULL UNIQUE,
    land_type VARCHAR(100) NOT NULL,
    area_m2 DECIMAL(12,2) NOT NULL,
    location VARCHAR(150) NOT NULL,
    latitude DECIMAL(10,7) NOT NULL,
    longitude DECIMAL(10,7) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CHECK (area_m2 > 0),
    CHECK (latitude BETWEEN -90 AND 90),
    CHECK (longitude BETWEEN -180 AND 180)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS parcel_owners (
    owner_id INT NOT NULL,
    parcel_id INT NOT NULL,
    ownership_share DECIMAL(5,2) NOT NULL DEFAULT 100.00,
    PRIMARY KEY (owner_id, parcel_id),
    CONSTRAINT fk_po_owner FOREIGN KEY (owner_id)
      REFERENCES owners(owner_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_po_parcel FOREIGN KEY (parcel_id)
      REFERENCES land_parcels(parcel_id) ON UPDATE CASCADE ON DELETE RESTRICT,
    CHECK (ownership_share > 0 AND ownership_share <= 100)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS verification_records (
    verification_id INT AUTO_INCREMENT PRIMARY KEY,
    certificate_id INT NOT NULL,
    verification_date DATETIME NOT NULL,
    verification_status VARCHAR(50) NOT NULL,
    verified_by VARCHAR(120) NOT NULL,
    notes TEXT NULL,
    CONSTRAINT fk_verification_certificate FOREIGN KEY (certificate_id)
      REFERENCES certificates(id) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Add the M21 parcel relationship without replacing existing certificate fields.
SET @sql = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE certificates ADD COLUMN parcel_id INT NULL',
        'SELECT 1')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'certificates'
      AND COLUMN_NAME = 'parcel_id'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE certificates ADD CONSTRAINT fk_certificate_parcel FOREIGN KEY (parcel_id) REFERENCES land_parcels(parcel_id) ON UPDATE CASCADE ON DELETE SET NULL',
        'SELECT 1')
    FROM information_schema.REFERENTIAL_CONSTRAINTS
    WHERE CONSTRAINT_SCHEMA = DATABASE()
      AND TABLE_NAME = 'certificates'
      AND CONSTRAINT_NAME = 'fk_certificate_parcel'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- Keep the QR token columns required by the current server.js.
SET @sql = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE certificates ADD COLUMN qr_token_hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL',
        'SELECT 1')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'certificates'
      AND COLUMN_NAME = 'qr_token_hash'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE certificates ADD COLUMN qr_token_issued_at DATETIME NULL',
        'SELECT 1')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'certificates'
      AND COLUMN_NAME = 'qr_token_issued_at'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE certificates ADD COLUMN qr_token_expires_at DATETIME NULL',
        'SELECT 1')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'certificates'
      AND COLUMN_NAME = 'qr_token_expires_at'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

SET @sql = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE certificates ADD UNIQUE KEY uq_certificates_qr_token_hash (qr_token_hash)',
        'SELECT 1')
    FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'certificates'
      AND INDEX_NAME = 'uq_certificates_qr_token_hash'
);
PREPARE stmt FROM @sql;
EXECUTE stmt;
DEALLOCATE PREPARE stmt;

-- LANCERT M21 - 01_schema.sql
-- Expanded relational schema for the LANCERT group project.
-- Existing certificates fields used by the current server.js are retained
-- for backward compatibility. New normalized relationships support M21 JOINs.

CREATE DATABASE IF NOT EXISTS lancert_m21_test;
USE lancert_m21_test;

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

-- Bridge: one owner may be linked to multiple parcels, and one parcel
-- may have multiple owners. Ownership share is stored on this relationship.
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

CREATE TABLE IF NOT EXISTS certificates (
    id INT AUTO_INCREMENT PRIMARY KEY,
    certificate_number VARCHAR(100) NOT NULL UNIQUE,

    -- Legacy/API-compatible fields used by the current LANCERT server.js.
    owner_name VARCHAR(160) NOT NULL,
    land_type VARCHAR(100),
    area VARCHAR(50),
    location VARCHAR(150),
    latitude DECIMAL(10,7) NOT NULL,
    longitude DECIMAL(10,7) NOT NULL,

    status VARCHAR(50) NOT NULL DEFAULT 'Verified',
    verified_at DATETIME NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    -- Normalized relationship to the land parcel.
    parcel_id INT NULL,

    -- QR token fields from the existing LANCERT token migration.
    qr_token_hash CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NULL,
    qr_token_issued_at DATETIME NULL,
    qr_token_expires_at DATETIME NULL,

    UNIQUE KEY uq_certificates_qr_token_hash (qr_token_hash),
    CONSTRAINT fk_certificate_parcel FOREIGN KEY (parcel_id)
      REFERENCES land_parcels(parcel_id) ON UPDATE CASCADE ON DELETE SET NULL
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

-- LANCERT M21 - 02_data.sql
-- Run AFTER 01_schema.sql on a fresh/empty lancert_db database.
USE lancert_m21_test;

INSERT INTO owners (owner_id, owner_name, email, phone) VALUES
(1, 'Alya Pratama', 'alya@example.test', '081200000001'),
(2, 'Bima Santoso', 'bima@example.test', '081200000002'),
(3, 'Citra Maharani', 'citra@example.test', '081200000003'),
(4, 'Dimas Wijaya', 'dimas@example.test', '081200000004'),
(5, 'Nadia Putri', 'nadia@example.test', NULL),
(6, 'Raka Firmansyah', 'raka@example.test', '081200000006');

INSERT INTO land_parcels
(parcel_id, parcel_code, land_type, area_m2, location, latitude, longitude) VALUES
(1, 'LP-SLM-001', 'Freehold Title (SHM)', 1250.00, 'Sleman, Yogyakarta', -7.7167000, 110.3556000),
(2, 'LP-BTL-002', 'Freehold Title (SHM)', 850.00, 'Bantul, Yogyakarta', -7.8881000, 110.3289000),
(3, 'LP-KP-003', 'Building Use Rights (HGB)', 640.00, 'Kota Yogyakarta', -7.7971000, 110.3705000),
(4, 'LP-KL-004', 'Freehold Title (SHM)', 1500.00, 'Kulon Progo, Yogyakarta', -7.8576000, 110.1640000),
(5, 'LP-GK-005', 'Freehold Title (SHM)', 975.00, 'Gunungkidul, Yogyakarta', -8.0305000, 110.6169000),
(6, 'LP-SLM-006', 'Building Use Rights (HGB)', 500.00, 'Sleman, Yogyakarta', -7.7500000, 110.3600000),
(7, 'LP-BTL-007', 'Freehold Title (SHM)', 720.00, 'Bantul, Yogyakarta', -7.9000000, 110.3400000);

-- Eight bridge rows. Parcel 7 is deliberately linked to an owner but
-- has no certificate, so it can be found by the LEFT JOIN / IS NULL query.
INSERT INTO parcel_owners (owner_id, parcel_id, ownership_share) VALUES
(1, 1, 100.00),
(2, 2, 100.00),
(3, 3, 60.00),
(4, 3, 40.00),
(1, 4, 50.00),
(5, 4, 50.00),
(6, 5, 100.00),
(2, 6, 100.00),
(3, 7, 100.00);

INSERT INTO certificates
(id, certificate_number, owner_name, land_type, area, location,
 latitude, longitude, status, verified_at, parcel_id) VALUES
(1, 'CT-20261201-A1000001', 'Alya Pratama', 'Freehold Title (SHM)', '1,250 m2',
 'Sleman, Yogyakarta', -7.7167000, 110.3556000, 'Verified', '2026-12-01 09:00:00', 1),
(2, 'CT-20261201-B2000002', 'Bima Santoso', 'Freehold Title (SHM)', '850 m2',
 'Bantul, Yogyakarta', -7.8881000, 110.3289000, 'Verified', '2026-12-01 10:00:00', 2),
(3, 'CT-20261202-C3000003', 'Citra Maharani', 'Building Use Rights (HGB)', '640 m2',
 'Kota Yogyakarta', -7.7971000, 110.3705000, 'Pending', '2026-12-02 08:30:00', 3),
(4, 'CT-20261202-D4000004', 'Dimas Wijaya', 'Freehold Title (SHM)', '1,500 m2',
 'Kulon Progo, Yogyakarta', -7.8576000, 110.1640000, 'Verified', '2026-12-02 11:15:00', 4),
(5, 'CT-20261203-E5000005', 'Nadia Putri', 'Freehold Title (SHM)', '975 m2',
 'Gunungkidul, Yogyakarta', -8.0305000, 110.6169000, 'Rejected', '2026-12-03 13:20:00', 5),
(6, 'CT-20261204-F6000006', 'Raka Firmansyah', 'Building Use Rights (HGB)', '500 m2',
 'Sleman, Yogyakarta', -7.7500000, 110.3600000, 'Verified', '2026-12-04 14:00:00', 6);

INSERT INTO verification_records
(verification_id, certificate_id, verification_date, verification_status, verified_by, notes) VALUES
(1, 1, '2026-12-01 09:00:00', 'Verified', 'Staff A', 'Document and location matched.'),
(2, 1, '2026-12-02 09:30:00', 'Verified', 'Staff B', 'Follow-up check completed.'),
(3, 2, '2026-12-01 10:00:00', 'Verified', 'Staff A', 'All required fields were present.'),
(4, 3, '2026-12-02 08:30:00', 'Pending', 'Staff C', NULL),
(5, 3, '2026-12-03 10:15:00', 'Pending', 'Staff B', 'Awaiting supporting document.'),
(6, 4, '2026-12-02 11:15:00', 'Verified', 'Staff A', 'Parcel coordinates confirmed.'),
(7, 5, '2026-12-03 13:20:00', 'Rejected', 'Staff C', 'Document details did not match.'),
(8, 6, '2026-12-04 14:00:00', 'Verified', 'Staff B', 'Verification completed.');

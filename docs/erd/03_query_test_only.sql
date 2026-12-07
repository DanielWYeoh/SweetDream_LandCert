-- LANCERT M21 - 03_query.sql
USE lancert_m21_test;

-- Q1
-- Business question: Which certificates and land parcels are registered?
-- Page/feature: Certificate directory / map listing.
-- Expected row count on the supplied sample data: 6.
SELECT
    c.certificate_number, c.status, c.verified_at,
    p.parcel_code, p.land_type, p.area_m2, p.location,
    p.latitude, p.longitude
FROM certificates AS c
JOIN land_parcels AS p ON p.parcel_id = c.parcel_id
ORDER BY c.verified_at DESC;

-- Q2 (three-table JOIN / M19 path: Owner -> Parcel_Owners -> Land_Parcels)
-- Business question: Which land parcels are associated with each owner?
-- Page/feature: Owner and land ownership details.
-- Expected row count on the supplied sample data: 9.
SELECT
    o.owner_name, p.parcel_code, p.location, po.ownership_share
FROM owners AS o
JOIN parcel_owners AS po ON po.owner_id = o.owner_id
JOIN land_parcels AS p ON p.parcel_id = po.parcel_id
ORDER BY o.owner_name, p.parcel_code;

-- Q3 (LEFT JOIN with IS NULL)
-- Business question: Which land parcels do not have a certificate yet?
-- Page/feature: Staff dashboard / incomplete registration list.
-- Expected row count on the supplied sample data: 1.
SELECT p.parcel_code, p.location, p.area_m2
FROM land_parcels AS p
LEFT JOIN certificates AS c ON c.parcel_id = p.parcel_id
WHERE c.id IS NULL;

-- Q4 (GROUP BY with HAVING)
-- Business question: Which owners are associated with more than one parcel?
-- Page/feature: Owner profile / ownership summary.
-- Expected row count on the supplied sample data: 3.
SELECT o.owner_id, o.owner_name, COUNT(po.parcel_id) AS parcel_count
FROM owners AS o
JOIN parcel_owners AS po ON po.owner_id = o.owner_id
GROUP BY o.owner_id, o.owner_name
HAVING COUNT(po.parcel_id) > 1
ORDER BY parcel_count DESC;

-- Q5 (subquery)
-- Business question: Which parcels have an area greater than the average parcel area?
-- Page/feature: Land parcel statistics.
-- Expected row count on the supplied sample data: 3.
SELECT parcel_code, area_m2, location
FROM land_parcels
WHERE area_m2 > (SELECT AVG(area_m2) FROM land_parcels)
ORDER BY area_m2 DESC;

-- Q6
-- Business question: What is the verification history of each certificate?
-- Page/feature: Certificate detail / verification history.
-- Expected row count on the supplied sample data: 8.
SELECT
    c.certificate_number, vr.verification_date,
    vr.verification_status, vr.verified_by, vr.notes
FROM certificates AS c
JOIN verification_records AS vr
  ON vr.certificate_id = c.id
ORDER BY c.certificate_number, vr.verification_date;

-- Q7
-- Business question: Which certificates are still pending verification?
-- Page/feature: Staff verification queue.
-- Expected row count on the supplied sample data: 1.
SELECT certificate_number, owner_name, location, verified_at
FROM certificates
WHERE status = 'Pending'
ORDER BY verified_at;

-- Q8
-- Business question: How many certificates does each parcel have, including parcels with none?
-- Page/feature: Land parcel detail / certificate coverage.
-- Expected row count on the supplied sample data: 7.
SELECT
    p.parcel_code,
    COUNT(c.id) AS certificate_count
FROM land_parcels AS p
LEFT JOIN certificates AS c ON c.parcel_id = p.parcel_id
GROUP BY p.parcel_id, p.parcel_code
ORDER BY p.parcel_code;

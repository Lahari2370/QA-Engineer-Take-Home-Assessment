CREATE TABLE rooms (
    id INT PRIMARY KEY,
    room_number TEXT,
    room_type TEXT,
    beds INT,
    price_per_night INT,
    accessible BOOLEAN
);

CREATE TABLE guests (
    id INT PRIMARY KEY,
    firstname TEXT,
    lastname TEXT,
    email TEXT,
    phone TEXT,
    created_at DATE
);

CREATE TABLE bookings (
    id INT PRIMARY KEY,
    room_id INT,
    guest_id INT,
    checkin DATE,
    checkout DATE,
    totalprice INT,
    depositpaid BOOLEAN,
    status TEXT,
    created_at TIMESTAMP
);

CREATE TABLE payments (
    id INT PRIMARY KEY,
    booking_id INT,
    amount INT,
    kind TEXT,
    status TEXT,
    paid_at TIMESTAMP
);

CREATE TABLE messages (
    id INT PRIMARY KEY,
    guest_id INT,
    subject TEXT,
    created_at TIMESTAMP,
    is_read BOOLEAN
);

INSERT INTO rooms VALUES
(1,'101','Single',1,2500,FALSE),
(2,'102','Double',2,4000,TRUE),
(3,'103','Twin',2,3800,FALSE),
(4,'201','Family',4,6500,TRUE),
(5,'202','Suite',2,NULL,FALSE),
(6,'101','Double',2,4000,FALSE),
(7,'203','Single',1,0,FALSE);

INSERT INTO guests VALUES
(1,'Rahul','Verma','rahul.verma@example.com','9800000001','2026-01-04'),
(2,'Meera','Nair','meera.nair@example.com','9800000002','2026-01-09'),
(3,'Arjun','Mehta','arjun.mehta@example.com',NULL,'2026-01-15'),
(4,'Rahul','Verma','Rahul.Verma@example.com','9800000001','2026-01-20'),
(5,'Fatima','Khan','fatima.khanexample.com','9800000005','2026-02-01'),
(6,'Daniel','Joseph','daniel.joseph@example.com','9800000006','2026-02-11'),
(7,'Priya','Iyer','priya.iyer@example.com','9800000007','2026-02-14'),
(8,'Sameer','Ali','sameer.ali@example.com','9800000008','2026-02-25');

INSERT INTO bookings VALUES
(1,1,1,'2026-03-10','2026-03-14',10000,TRUE,'confirmed','2026-02-01 10:00'),
(2,1,2,'2026-03-12','2026-03-15',7500,TRUE,'confirmed','2026-02-03 11:30'),
(3,2,3,'2026-03-05','2026-03-03',8000,FALSE,'confirmed','2026-02-04 09:15'),
(4,3,4,'2026-03-20','2026-03-20',3800,FALSE,'confirmed','2026-02-06 16:00'),
(5,4,6,'2026-02-10','2026-02-13',19500,TRUE,'confirmed','2026-02-20 12:00'),
(6,9,7,'2026-03-08','2026-03-09',2500,TRUE,'confirmed','2026-02-15 08:45'),
(7,2,42,'2026-03-18','2026-03-21',12000,TRUE,'confirmed','2026-02-16 14:20'),
(8,4,2,'2026-03-25','2026-03-28',21000,TRUE,'Confirmed','2026-02-18 19:05'),
(9,3,8,'2026-03-12','2026-03-14',7600,TRUE,'cancelled','2026-02-22 07:40'),
(10,2,1,'2026-04-02','2026-04-04',8000,FALSE,'confirmed','2026-02-26 21:10'),
(11,6,6,'2026-03-12','2026-03-13',4000,TRUE,'confirmed','2026-02-27 10:00');

INSERT INTO payments VALUES
(1,1,10000,'charge','captured','2026-02-01 10:02'),
(2,2,7500,'charge','captured','2026-02-03 11:31'),
(3,2,7500,'charge','captured','2026-02-03 11:31'),
(4,5,19500,'charge','captured','2026-02-20 12:01'),
(5,8,25000,'charge','captured','2026-02-18 19:06'),
(6,9,7600,'charge','captured','2026-02-22 07:41'),
(7,15,4000,'charge','captured','2026-02-24 13:00'),
(8,11,4000,'charge','failed','2026-02-27 10:01'),
(9,6,2500,'charge','captured','2026-02-15 08:40');

INSERT INTO messages VALUES
(1,2,'Late check-in','2026-02-03 12:00',TRUE),
(2,1,'Parking','2026-02-02 09:00',FALSE),
(3,99,'Refund request','2026-02-23 18:30',FALSE),
(4,8,'Cancellation','2026-02-22 07:45',TRUE);


CREATE TABLE
CREATE TABLE
CREATE TABLE
CREATE TABLE
CREATE TABLE
INSERT 0 7
INSERT 0 8
INSERT 0 11
INSERT 0 9
INSERT 0 4

SELECT
    r.id,
    r.room_number,
    r.room_type,
    COUNT(b.id) AS confirmed_booking_count,
    COALESCE(SUM(b.totalprice), 0) AS confirmed_booking_value
FROM rooms r
LEFT JOIN bookings b
    ON r.id = b.room_id
    AND LOWER(b.status) = 'confirmed'
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;


id	room_number	room_type	confirmed_booking_count	confirmed_booking_value
1	101	Single	2	17500
2	102	Double	3	28000
3	103	Twin	1	3800
4	201	Family	2	40500
5	202	Suite	0	0
6	101	Double	1	4000
7	203	Single	0	0
SELECT 7


SELECT
    g.id AS guest_id,
    g.firstname,
    g.lastname,
    g.email,
    COUNT(b.id) AS booking_count
FROM guests g
JOIN bookings b
    ON g.id = b.guest_id
GROUP BY
    g.id,
    g.firstname,
    g.lastname,
    g.email
HAVING COUNT(b.id) > 1
ORDER BY booking_count DESC;



guest_id	firstname	lastname	email	booking_count
6	Daniel	Joseph	daniel.joseph@example.com	2
2	Meera	Nair	meera.nair@example.com	2
1	Rahul	Verma	rahul.verma@example.com	2
SELECT 3



SELECT
    r.id,
    r.room_number,
    r.room_type,
    r.price_per_night
FROM rooms r
WHERE NOT EXISTS (
    SELECT 1
    FROM bookings b
    WHERE b.room_id = r.id
      AND LOWER(b.status) = 'confirmed'
      AND b.checkin < DATE '2026-03-14'
      AND b.checkout > DATE '2026-03-12'
)
ORDER BY r.id;


id	room_number	room_type	price_per_night
2	102	Double	4000
3	103	Twin	3800
4	201	Family	6500
5	202	Suite	null
7	203	Single	0



SELECT
    r.id,
    r.room_number,
    r.room_type,
    COALESCE(
        SUM(
            GREATEST(
                0,
                LEAST(b.checkout, DATE '2026-04-01')
                - GREATEST(b.checkin, DATE '2026-03-01')
            )
        ),
        0
    ) AS nights_booked_in_march
FROM rooms r
LEFT JOIN bookings b
    ON r.id = b.room_id
    AND LOWER(b.status) = 'confirmed'
    AND b.checkin < DATE '2026-04-01'
    AND b.checkout > DATE '2026-03-01'
GROUP BY r.id, r.room_number, r.room_type
ORDER BY r.id;



id	room_number	room_type	nights_booked_in_march
1	101	Single	7
2	102	Double	3
3	103	Twin	0
4	201	Family	3
5	202	Suite	31
6	101	Double	1
7	203	Single	31
SELECT 7


SELECT
    room_number,
    COUNT(*) AS duplicate_count
FROM rooms
GROUP BY room_number
HAVING COUNT(*) > 1;

room_number	duplicate_count
101	2
SELECT 1


SELECT
    b.id AS booking_id,
    b.room_id,
    b.guest_id,
    CASE
        WHEN r.id IS NULL THEN 'Invalid room reference'
        WHEN g.id IS NULL THEN 'Invalid guest reference'
    END AS issue
FROM bookings b
LEFT JOIN rooms r
    ON b.room_id = r.id
LEFT JOIN guests g
    ON b.guest_id = g.id
WHERE r.id IS NULL
   OR g.id IS NULL
ORDER BY b.id;


booking_id	room_id	guest_id	issue
6	9	7	Invalid room reference
7	2	42	Invalid guest reference
SELECT 2

SELECT
    id AS booking_id,
    checkin,
    checkout,
    checkout - checkin AS nights,
    status
FROM bookings
WHERE checkout <= checkin
ORDER BY id;


booking_id	checkin	checkout	nights	status
3	2026-03-05	2026-03-03	-2	confirmed
4	2026-03-20	2026-03-20	0	confirmed
SELECT 2


SELECT
    id,
    room_number,
    room_type,
    price_per_night
FROM rooms
WHERE price_per_night IS NULL
   OR price_per_night <= 0
ORDER BY id;

id	room_number	room_type	price_per_night
5	202	Suite	null
7	203	Single	0
SELECT 2

SELECT
    p.id AS payment_id,
    p.booking_id,
    p.amount,
    p.kind,
    p.status
FROM payments p
LEFT JOIN bookings b
    ON p.booking_id = b.id
WHERE b.id IS NULL
ORDER BY p.id;


1
2
3
4
5
6
7
8
9
10
11
⌄
SELECT
    p.id AS payment_id,
    p.booking_id,
    p.amount,
    p.kind,
    p.status
FROM payments p
LEFT JOIN bookings b
    ON p.booking_id = b.id
WHERE b.id IS NULL
ORDER BY p.id;
payment_id	booking_id	amount	kind	status
7	15	4000	charge	captured
SELECT 1


SELECT
    booking_id,
    COUNT(*) AS captured_payment_count,
    SUM(amount) AS total_captured_amount
FROM payments
WHERE LOWER(status) = 'captured'
GROUP BY booking_id
HAVING COUNT(*) > 1
ORDER BY booking_id;

booking_id	captured_payment_count	total_captured_amount
2	2	15000
SELECT 1


SELECT
    b.id AS booking_id,
    b.totalprice AS booking_total,
    COALESCE(SUM(p.amount), 0) AS captured_payment_total,
    b.totalprice - COALESCE(SUM(p.amount), 0) AS difference
FROM bookings b
LEFT JOIN payments p
    ON b.id = p.booking_id
    AND LOWER(p.status) = 'captured'
GROUP BY b.id, b.totalprice
HAVING b.totalprice <> COALESCE(SUM(p.amount), 0)
ORDER BY b.id;


booking_id	booking_total	captured_payment_total	difference
2	7500	15000	-7500
3	8000	0	8000
4	3800	0	3800
7	12000	0	12000
8	21000	25000	-4000
10	8000	0	8000
11	4000	0	4000
SELECT 7
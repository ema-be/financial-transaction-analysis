-- ============================================================
-- UK FINTECH DATABASE — SETUP SCRIPT
-- Project: Personal Finance Transaction Analyser
-- Run this entire script in MySQL Workbench to get started
-- ============================================================

DROP DATABASE IF EXISTS fintech_db;
CREATE DATABASE fintech_db;
USE fintech_db;

-- ============================================================
-- TABLE 1: CUSTOMERS
-- ============================================================
CREATE TABLE customers (
    customer_id     VARCHAR(10)     PRIMARY KEY,
    first_name      VARCHAR(50)     NOT NULL,
    last_name       VARCHAR(50)     NOT NULL,
    email           VARCHAR(100)    NOT NULL,
    date_of_birth   DATE            NOT NULL,
    city            VARCHAR(50)     NOT NULL,
    account_type    VARCHAR(20)     NOT NULL,   -- 'personal' or 'business'
    created_date    DATE            NOT NULL,
    is_active       BOOLEAN         NOT NULL DEFAULT TRUE
);

-- ============================================================
-- TABLE 2: MERCHANTS
-- ============================================================
CREATE TABLE merchants (
    merchant_id     VARCHAR(10)     PRIMARY KEY,
    merchant_name   VARCHAR(100)    NOT NULL,
    category        VARCHAR(50)     NOT NULL,
    city            VARCHAR(50),
    is_online       BOOLEAN         NOT NULL DEFAULT FALSE
);

-- ============================================================
-- TABLE 3: TRANSACTIONS
-- ============================================================
CREATE TABLE transactions (
    transaction_id  VARCHAR(15)     PRIMARY KEY,
    customer_id     VARCHAR(10)     NOT NULL,
    merchant_id     VARCHAR(10)     NOT NULL,
    amount          DECIMAL(10,2)   NOT NULL,
    currency        VARCHAR(3)      NOT NULL DEFAULT 'GBP',
    transaction_date DATETIME       NOT NULL,
    transaction_type VARCHAR(20)    NOT NULL,  -- 'debit' or 'credit'
    status          VARCHAR(20)     NOT NULL,  -- 'completed', 'pending', 'failed', 'refunded'
    description     VARCHAR(200),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (merchant_id) REFERENCES merchants(merchant_id)
);

-- ============================================================
-- TABLE 4: ACCOUNT BALANCES (monthly snapshots)
-- ============================================================
CREATE TABLE account_balances (
    balance_id      INT             AUTO_INCREMENT PRIMARY KEY,
    customer_id     VARCHAR(10)     NOT NULL,
    snapshot_month  DATE            NOT NULL,  -- first day of month
    opening_balance DECIMAL(10,2)   NOT NULL,
    closing_balance DECIMAL(10,2)   NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);


-- ============================================================
-- INSERT: CUSTOMERS (30 realistic UK customers)
-- ============================================================
INSERT INTO customers VALUES
('C001','James','Fletcher','james.fletcher@email.co.uk','1990-03-14','London','personal','2021-01-15',TRUE),
('C002','Priya','Sharma','priya.sharma@email.co.uk','1988-07-22','Manchester','personal','2021-02-01',TRUE),
('C003','Oliver','Bennett','oliver.bennett@email.co.uk','1995-11-05','London','personal','2021-03-10',TRUE),
('C004','Sophie','Williams','sophie.williams@email.co.uk','1992-04-18','Birmingham','business','2021-01-20',TRUE),
('C005','Mohammed','Ali','mohammed.ali@email.co.uk','1985-09-30','Leeds','personal','2021-04-05',TRUE),
('C006','Emily','Johnson','emily.johnson@email.co.uk','1998-01-12','London','personal','2021-05-18',TRUE),
('C007','Liam','Taylor','liam.taylor@email.co.uk','1993-06-25','Bristol','personal','2021-06-01',TRUE),
('C008','Aisha','Khan','aisha.khan@email.co.uk','1991-12-08','London','business','2021-02-14',TRUE),
('C009','Harry','Davies','harry.davies@email.co.uk','1987-08-19','Edinburgh','personal','2021-07-22',TRUE),
('C010','Charlotte','Brown','charlotte.brown@email.co.uk','1996-02-28','London','personal','2021-08-30',TRUE),
('C011','Ethan','Wilson','ethan.wilson@email.co.uk','1994-05-11','Manchester','personal','2021-09-15',TRUE),
('C012','Fatima','Hussain','fatima.hussain@email.co.uk','1989-10-03','Birmingham','personal','2021-10-01',TRUE),
('C013','George','Moore','george.moore@email.co.uk','1997-03-17','London','personal','2021-11-12',TRUE),
('C014','Isabella','Martin','isabella.martin@email.co.uk','1990-07-09','Leeds','business','2021-12-05',TRUE),
('C015','Noah','Thompson','noah.thompson@email.co.uk','1993-01-23','London','personal','2022-01-18',TRUE),
('C016','Mia','White','mia.white@email.co.uk','1986-11-14','Cardiff','personal','2022-02-07',TRUE),
('C017','Jack','Harris','jack.harris@email.co.uk','1999-04-02','London','personal','2022-03-20',TRUE),
('C018','Amelia','Clark','amelia.clark@email.co.uk','1992-08-27','Glasgow','personal','2022-04-11',TRUE),
('C019','William','Lewis','william.lewis@email.co.uk','1988-06-15','London','business','2022-05-03',TRUE),
('C020','Grace','Robinson','grace.robinson@email.co.uk','1995-09-21','Bristol','personal','2022-06-14',TRUE),
('C021','Benjamin','Walker','benjamin.walker@email.co.uk','1991-12-30','London','personal','2022-07-08',TRUE),
('C022','Lily','Hall','lily.hall@email.co.uk','1997-02-16','Manchester','personal','2022-08-19',TRUE),
('C023','Samuel','Young','samuel.young@email.co.uk','1984-05-04','London','personal','2022-09-25',TRUE),
('C024','Ella','Allen','ella.allen@email.co.uk','1993-10-12','Edinburgh','personal','2022-10-30',TRUE),
('C025','Alexander','King','alexander.king@email.co.uk','1990-01-07','London','business','2022-11-15',TRUE),
('C026','Poppy','Wright','poppy.wright@email.co.uk','1998-07-31','Leeds','personal','2023-01-10',TRUE),
('C027','Daniel','Scott','daniel.scott@email.co.uk','1986-03-22','London','personal','2023-02-14',TRUE),
('C028','Ava','Green','ava.green@email.co.uk','1994-11-18','Birmingham','personal','2023-03-05',TRUE),
('C029','Lucas','Baker','lucas.baker@email.co.uk','1989-06-09','London','personal','2023-04-20',TRUE),
('C030','Hannah','Adams','hannah.adams@email.co.uk','1996-08-14','Manchester','personal','2023-05-01',FALSE);


-- ============================================================
-- INSERT: MERCHANTS (40 UK-realistic merchants)
-- ============================================================
INSERT INTO merchants VALUES
('M001','Tesco','groceries','London',FALSE),
('M002','Sainsbury''s','groceries','Manchester',FALSE),
('M003','Monzo','transfers','London',TRUE),
('M004','Transport for London','transport','London',FALSE),
('M005','Netflix','entertainment','',TRUE),
('M006','Spotify','entertainment','',TRUE),
('M007','Amazon','shopping','',TRUE),
('M008','ASOS','shopping','',TRUE),
('M009','Deliveroo','food & drink','London',TRUE),
('M010','Uber Eats','food & drink','',TRUE),
('M011','Costa Coffee','food & drink','London',FALSE),
('M012','Pret A Manger','food & drink','London',FALSE),
('M013','Wetherspoons','food & drink','Birmingham',FALSE),
('M014','Nando''s','food & drink','Manchester',FALSE),
('M015','BP Fuel','transport','',FALSE),
('M016','Shell Fuel','transport','',FALSE),
('M017','National Rail','transport','London',FALSE),
('M018','Sky','utilities','',TRUE),
('M019','BT Broadband','utilities','',TRUE),
('M020','EDF Energy','utilities','',TRUE),
('M021','Vodafone','utilities','',TRUE),
('M022','Boots','health & beauty','London',FALSE),
('M023','Superdrug','health & beauty','Manchester',FALSE),
('M024','Gym Group','health & fitness','London',FALSE),
('M025','PureGym','health & fitness','Leeds',FALSE),
('M026','HMRC','government','London',TRUE),
('M027','Rightmove','housing','',TRUE),
('M028','Airbnb','travel','',TRUE),
('M029','Booking.com','travel','',TRUE),
('M030','easyJet','travel','London',TRUE),
('M031','Ryanair','travel','',TRUE),
('M032','Marks & Spencer','shopping','London',FALSE),
('M033','John Lewis','shopping','London',FALSE),
('M034','Lidl','groceries','Birmingham',FALSE),
('M035','Aldi','groceries','Leeds',FALSE),
('M036','Revolut','transfers','London',TRUE),
('M037','PayPal','transfers','',TRUE),
('M038','Coinbase','investments','',TRUE),
('M039','Hargreaves Lansdown','investments','Bristol',TRUE),
('M040','Curve','shopping','London',TRUE);


-- ============================================================
-- INSERT: TRANSACTIONS (200 transactions across 2024)
-- ============================================================
INSERT INTO transactions VALUES
('TXN000001','C001','M001',45.30,'GBP','2024-01-03 09:15:00','debit','completed','Weekly grocery shop'),
('TXN000002','C001','M004',3.50,'GBP','2024-01-04 08:30:00','debit','completed','Daily commute'),
('TXN000003','C001','M005',10.99,'GBP','2024-01-05 00:00:00','debit','completed','Netflix subscription'),
('TXN000004','C001','M009',22.50,'GBP','2024-01-07 19:45:00','debit','completed','Friday night delivery'),
('TXN000005','C001','M024',25.00,'GBP','2024-01-10 07:00:00','debit','completed','Monthly gym fee'),
('TXN000006','C002','M002',67.80,'GBP','2024-01-04 11:20:00','debit','completed','Weekly shop'),
('TXN000007','C002','M017',42.00,'GBP','2024-01-08 07:55:00','debit','completed','Monthly rail pass'),
('TXN000008','C002','M006',9.99,'GBP','2024-01-10 00:00:00','debit','completed','Spotify Premium'),
('TXN000009','C002','M012',8.75,'GBP','2024-01-11 12:30:00','debit','completed','Lunch'),
('TXN000010','C002','M039',500.00,'GBP','2024-01-15 10:00:00','debit','completed','ISA contribution'),
('TXN000011','C003','M007',34.99,'GBP','2024-01-06 14:22:00','debit','completed','Book order'),
('TXN000012','C003','M009',18.90,'GBP','2024-01-09 20:10:00','debit','completed','Dinner delivery'),
('TXN000013','C003','M004',2.80,'GBP','2024-01-10 09:00:00','debit','completed','Tube fare'),
('TXN000014','C003','M005',10.99,'GBP','2024-01-10 00:00:00','debit','completed','Netflix'),
('TXN000015','C004','M001',112.40,'GBP','2024-01-05 16:30:00','debit','completed','Office supplies + groceries'),
('TXN000016','C004','M020',89.00,'GBP','2024-01-08 00:00:00','debit','completed','Monthly energy bill'),
('TXN000017','C004','M019',35.99,'GBP','2024-01-10 00:00:00','debit','completed','Broadband'),
('TXN000018','C005','M035',54.20,'GBP','2024-01-06 10:45:00','debit','completed','Grocery shop'),
('TXN000019','C005','M015',65.00,'GBP','2024-01-09 17:20:00','debit','completed','Fuel'),
('TXN000020','C005','M025',19.99,'GBP','2024-01-12 00:00:00','debit','completed','PureGym monthly'),
('TXN000021','C006','M008',79.99,'GBP','2024-01-07 21:30:00','debit','completed','Clothing order'),
('TXN000022','C006','M011',4.50,'GBP','2024-01-08 08:15:00','debit','completed','Morning coffee'),
('TXN000023','C006','M004',3.50,'GBP','2024-01-08 08:45:00','debit','completed','Tube'),
('TXN000024','C006','M010',24.99,'GBP','2024-01-13 19:00:00','debit','completed','Uber Eats order'),
('TXN000025','C007','M034',43.60,'GBP','2024-01-05 14:00:00','debit','completed','Weekly shop - Lidl'),
('TXN000026','C007','M016',55.00,'GBP','2024-01-11 16:30:00','debit','completed','Fuel - Shell'),
('TXN000027','C007','M018',45.00,'GBP','2024-01-12 00:00:00','debit','completed','Sky TV subscription'),
('TXN000028','C008','M007',249.00,'GBP','2024-01-10 13:45:00','debit','completed','Electronics purchase'),
('TXN000029','C008','M038',200.00,'GBP','2024-01-14 11:00:00','debit','completed','Crypto purchase'),
('TXN000030','C008','M036',1500.00,'GBP','2024-01-15 09:30:00','debit','completed','Business transfer'),
('TXN000031','C009','M002',88.90,'GBP','2024-01-06 12:00:00','debit','completed','Grocery shop'),
('TXN000032','C009','M017',89.50,'GBP','2024-01-08 07:00:00','debit','completed','Monthly rail pass'),
('TXN000033','C009','M024',30.00,'GBP','2024-01-15 06:30:00','debit','completed','Gym membership'),
('TXN000034','C010','M001',52.30,'GBP','2024-01-07 11:30:00','debit','completed','Tesco shop'),
('TXN000035','C010','M022',35.60,'GBP','2024-01-09 14:00:00','debit','completed','Boots - skincare'),
('TXN000036','C010','M004',3.50,'GBP','2024-01-10 08:30:00','debit','completed','Tube fare'),
('TXN000037','C010','M005',15.99,'GBP','2024-01-10 00:00:00','debit','completed','Netflix Premium'),
('TXN000038','C011','M002',61.40,'GBP','2024-02-03 10:00:00','debit','completed','Grocery shop'),
('TXN000039','C011','M006',9.99,'GBP','2024-02-05 00:00:00','debit','completed','Spotify'),
('TXN000040','C011','M014',38.50,'GBP','2024-02-10 19:30:00','debit','completed','Nando''s dinner'),
('TXN000041','C012','M001',74.20,'GBP','2024-02-04 09:30:00','debit','completed','Tesco weekly shop'),
('TXN000042','C012','M021',25.00,'GBP','2024-02-07 00:00:00','debit','completed','Vodafone bill'),
('TXN000043','C012','M009',31.40,'GBP','2024-02-14 20:00:00','debit','completed','Valentine''s delivery'),
('TXN000044','C013','M004',55.00,'GBP','2024-02-05 08:00:00','debit','completed','Monthly Travelcard'),
('TXN000045','C013','M007',19.99,'GBP','2024-02-08 16:00:00','debit','completed','Amazon order'),
('TXN000046','C013','M011',4.80,'GBP','2024-02-09 08:20:00','debit','completed','Coffee'),
('TXN000047','C014','M039',1000.00,'GBP','2024-02-01 09:00:00','debit','completed','Investment'),
('TXN000048','C014','M033',245.00,'GBP','2024-02-10 14:00:00','debit','completed','John Lewis - homeware'),
('TXN000049','C015','M001',48.90,'GBP','2024-02-06 11:00:00','debit','completed','Tesco'),
('TXN000050','C015','M004',3.50,'GBP','2024-02-07 08:30:00','debit','completed','Tube fare'),
('TXN000051','C015','M030',89.99,'GBP','2024-02-15 10:00:00','debit','completed','easyJet flight'),
('TXN000052','C016','M002',55.30,'GBP','2024-02-05 10:30:00','debit','completed','Sainsbury''s'),
('TXN000053','C016','M020',76.00,'GBP','2024-02-08 00:00:00','debit','completed','EDF energy bill'),
('TXN000054','C017','M008',54.99,'GBP','2024-02-11 18:00:00','debit','completed','ASOS order'),
('TXN000055','C017','M009',16.80,'GBP','2024-02-16 20:30:00','debit','completed','Deliveroo'),
('TXN000056','C018','M001',39.60,'GBP','2024-02-07 12:00:00','debit','completed','Tesco'),
('TXN000057','C018','M017',72.00,'GBP','2024-02-09 07:30:00','debit','completed','Rail ticket'),
('TXN000058','C019','M036',2000.00,'GBP','2024-02-01 09:00:00','debit','completed','Business transfer - Revolut'),
('TXN000059','C019','M007',399.00,'GBP','2024-02-12 15:00:00','debit','completed','Amazon - laptop accessories'),
('TXN000060','C020','M034',37.80,'GBP','2024-02-08 11:30:00','debit','completed','Lidl shop'),
('TXN000061','C001','M001',51.20,'GBP','2024-03-02 09:30:00','debit','completed','Tesco'),
('TXN000062','C001','M004',3.50,'GBP','2024-03-04 08:15:00','debit','completed','Tube'),
('TXN000063','C001','M009',28.40,'GBP','2024-03-08 19:30:00','debit','completed','Deliveroo'),
('TXN000064','C001','M005',10.99,'GBP','2024-03-10 00:00:00','debit','completed','Netflix'),
('TXN000065','C002','M002',71.30,'GBP','2024-03-05 10:00:00','debit','completed','Sainsbury''s'),
('TXN000066','C002','M030',145.00,'GBP','2024-03-10 11:00:00','debit','completed','easyJet - summer holiday'),
('TXN000067','C003','M032',88.50,'GBP','2024-03-09 14:30:00','debit','completed','M&S clothing'),
('TXN000068','C004','M020',91.00,'GBP','2024-03-08 00:00:00','debit','completed','EDF bill'),
('TXN000069','C005','M035',49.80,'GBP','2024-03-06 10:30:00','debit','completed','Aldi shop'),
('TXN000070','C005','M015',72.00,'GBP','2024-03-10 17:00:00','debit','completed','BP fuel'),
('TXN000071','C006','M004',3.50,'GBP','2024-03-05 08:30:00','debit','completed','Tube fare'),
('TXN000072','C006','M022',28.90,'GBP','2024-03-08 13:00:00','debit','completed','Boots'),
('TXN000073','C007','M034',51.20,'GBP','2024-03-07 14:00:00','debit','completed','Lidl'),
('TXN000074','C008','M038',500.00,'GBP','2024-03-12 10:00:00','debit','completed','Coinbase - crypto'),
('TXN000075','C009','M002',79.60,'GBP','2024-03-06 11:30:00','debit','completed','Sainsbury''s'),
('TXN000076','C010','M001',44.70,'GBP','2024-03-08 10:00:00','debit','completed','Tesco'),
('TXN000077','C010','M028',320.00,'GBP','2024-03-15 12:00:00','debit','completed','Airbnb - city break'),
('TXN000078','C011','M002',58.90,'GBP','2024-04-04 10:30:00','debit','completed','Sainsbury''s'),
('TXN000079','C011','M013',42.80,'GBP','2024-04-06 20:00:00','debit','completed','Wetherspoons'),
('TXN000080','C012','M001',68.40,'GBP','2024-04-05 09:45:00','debit','completed','Tesco'),
('TXN000081','C012','M025',19.99,'GBP','2024-04-10 00:00:00','debit','completed','PureGym'),
('TXN000082','C013','M004',55.00,'GBP','2024-04-05 08:00:00','debit','completed','Travelcard'),
('TXN000083','C013','M009',21.30,'GBP','2024-04-12 19:45:00','debit','completed','Deliveroo'),
('TXN000084','C014','M039',1000.00,'GBP','2024-04-01 09:00:00','debit','completed','Monthly investment'),
('TXN000085','C015','M031',64.99,'GBP','2024-04-08 10:00:00','debit','completed','Ryanair flight'),
('TXN000086','C016','M002',61.20,'GBP','2024-04-06 11:00:00','debit','completed','Sainsbury''s'),
('TXN000087','C017','M007',23.49,'GBP','2024-04-09 14:00:00','debit','completed','Amazon'),
('TXN000088','C018','M001',42.30,'GBP','2024-04-07 10:30:00','debit','completed','Tesco'),
('TXN000089','C019','M036',1800.00,'GBP','2024-04-01 09:00:00','debit','completed','Revolut transfer'),
('TXN000090','C020','M035',44.10,'GBP','2024-04-05 11:00:00','debit','completed','Aldi'),
('TXN000091','C021','M001',55.80,'GBP','2024-04-06 10:00:00','debit','completed','Tesco'),
('TXN000092','C021','M004',3.50,'GBP','2024-04-08 08:30:00','debit','completed','Tube'),
('TXN000093','C021','M006',9.99,'GBP','2024-04-10 00:00:00','debit','completed','Spotify'),
('TXN000094','C022','M002',49.60,'GBP','2024-04-07 11:30:00','debit','completed','Sainsbury''s'),
('TXN000095','C022','M008',99.99,'GBP','2024-04-11 17:00:00','debit','failed','ASOS order - payment failed'),
('TXN000096','C022','M008',99.99,'GBP','2024-04-11 17:05:00','debit','completed','ASOS order - retry'),
('TXN000097','C023','M033',189.00,'GBP','2024-05-04 13:00:00','debit','completed','John Lewis'),
('TXN000098','C023','M004',55.00,'GBP','2024-05-05 08:00:00','debit','completed','Monthly Travelcard'),
('TXN000099','C024','M002',58.20,'GBP','2024-05-06 10:30:00','debit','completed','Sainsbury''s'),
('TXN000100','C024','M017',54.00,'GBP','2024-05-08 07:30:00','debit','completed','Rail ticket'),
('TXN000101','C001','M001',49.80,'GBP','2024-05-04 09:30:00','debit','completed','Tesco'),
('TXN000102','C001','M028',480.00,'GBP','2024-05-10 11:00:00','debit','completed','Airbnb - holiday'),
('TXN000103','C002','M002',66.40,'GBP','2024-05-05 10:00:00','debit','completed','Sainsbury''s'),
('TXN000104','C003','M007',12.99,'GBP','2024-05-07 16:00:00','debit','completed','Amazon Prime'),
('TXN000105','C004','M020',88.00,'GBP','2024-05-08 00:00:00','debit','completed','EDF energy'),
('TXN000106','C005','M035',52.60,'GBP','2024-05-06 10:00:00','debit','completed','Aldi'),
('TXN000107','C006','M010',19.80,'GBP','2024-05-09 20:00:00','debit','completed','Uber Eats'),
('TXN000108','C007','M016',58.00,'GBP','2024-05-11 16:00:00','debit','completed','Shell fuel'),
('TXN000109','C008','M038',750.00,'GBP','2024-05-14 10:00:00','debit','completed','Coinbase'),
('TXN000110','C009','M002',82.40,'GBP','2024-05-05 11:00:00','debit','completed','Sainsbury''s'),
('TXN000111','C010','M030',210.00,'GBP','2024-05-12 10:00:00','debit','completed','easyJet'),
('TXN000112','C025','M036',3000.00,'GBP','2024-05-01 09:00:00','debit','completed','Business transfer'),
('TXN000113','C025','M007',1200.00,'GBP','2024-05-10 14:00:00','debit','completed','Amazon - equipment'),
('TXN000114','C026','M001',38.90,'GBP','2024-05-06 10:00:00','debit','completed','Tesco'),
('TXN000115','C026','M006',9.99,'GBP','2024-05-10 00:00:00','debit','completed','Spotify'),
('TXN000116','C027','M002',62.10,'GBP','2024-06-03 11:00:00','debit','completed','Sainsbury''s'),
('TXN000117','C027','M004',55.00,'GBP','2024-06-05 08:00:00','debit','completed','Travelcard'),
('TXN000118','C028','M001',44.50,'GBP','2024-06-04 10:30:00','debit','completed','Tesco'),
('TXN000119','C028','M008',129.99,'GBP','2024-06-08 18:00:00','debit','completed','ASOS summer sale'),
('TXN000120','C029','M039',750.00,'GBP','2024-06-01 09:00:00','debit','completed','Hargreaves Lansdown'),
('TXN000121','C001','M009',32.50,'GBP','2024-06-07 19:30:00','debit','completed','Deliveroo'),
('TXN000122','C001','M004',3.50,'GBP','2024-06-10 08:30:00','debit','completed','Tube'),
('TXN000123','C002','M029',890.00,'GBP','2024-06-12 10:00:00','debit','completed','Booking.com - summer holiday'),
('TXN000124','C003','M005',10.99,'GBP','2024-06-10 00:00:00','debit','completed','Netflix'),
('TXN000125','C004','M036',500.00,'GBP','2024-06-01 09:00:00','debit','completed','Revolut business'),
('TXN000126','C005','M015',68.00,'GBP','2024-06-09 17:30:00','debit','completed','BP fuel'),
('TXN000127','C006','M011',5.20,'GBP','2024-06-05 08:15:00','debit','completed','Costa Coffee'),
('TXN000128','C008','M007',89.99,'GBP','2024-06-10 14:00:00','debit','completed','Amazon'),
('TXN000129','C010','M022',42.80,'GBP','2024-06-08 13:00:00','debit','completed','Boots'),
('TXN000130','C011','M014',55.60,'GBP','2024-06-15 19:30:00','debit','completed','Nando''s'),
('TXN000131','C001','M001',53.40,'GBP','2024-07-06 09:30:00','debit','completed','Tesco'),
('TXN000132','C001','M028',650.00,'GBP','2024-07-14 12:00:00','debit','completed','Airbnb - summer holiday'),
('TXN000133','C002','M002',69.80,'GBP','2024-07-07 10:30:00','debit','completed','Sainsbury''s'),
('TXN000134','C003','M030',175.00,'GBP','2024-07-10 10:00:00','debit','completed','easyJet'),
('TXN000135','C005','M035',56.30,'GBP','2024-07-08 10:00:00','debit','completed','Aldi'),
('TXN000136','C006','M010',28.40,'GBP','2024-07-13 19:30:00','debit','completed','Uber Eats'),
('TXN000137','C007','M016',61.00,'GBP','2024-07-11 17:00:00','debit','completed','Shell fuel'),
('TXN000138','C009','M002',91.20,'GBP','2024-07-07 11:00:00','debit','completed','Sainsbury''s'),
('TXN000139','C010','M028',420.00,'GBP','2024-07-15 11:00:00','debit','completed','Airbnb'),
('TXN000140','C012','M001',72.60,'GBP','2024-07-06 09:45:00','debit','completed','Tesco'),
('TXN000141','C013','M009',25.80,'GBP','2024-07-12 20:00:00','debit','completed','Deliveroo'),
('TXN000142','C015','M031',89.99,'GBP','2024-07-10 10:00:00','debit','completed','Ryanair'),
('TXN000143','C016','M020',79.00,'GBP','2024-07-08 00:00:00','debit','completed','EDF bill'),
('TXN000144','C017','M008',149.99,'GBP','2024-07-14 17:30:00','debit','completed','ASOS'),
('TXN000145','C020','M034',48.70,'GBP','2024-07-07 11:30:00','debit','completed','Lidl'),
('TXN000146','C022','M002',53.40,'GBP','2024-08-04 10:30:00','debit','completed','Sainsbury''s'),
('TXN000147','C022','M028',560.00,'GBP','2024-08-10 11:00:00','debit','completed','Airbnb'),
('TXN000148','C023','M004',55.00,'GBP','2024-08-05 08:00:00','debit','completed','Travelcard'),
('TXN000149','C024','M001',47.90,'GBP','2024-08-06 10:00:00','debit','completed','Tesco'),
('TXN000150','C001','M001',55.60,'GBP','2024-08-03 09:30:00','debit','completed','Tesco'),
('TXN000151','C001','M005',10.99,'GBP','2024-08-10 00:00:00','debit','completed','Netflix'),
('TXN000152','C002','M029',1200.00,'GBP','2024-08-12 10:00:00','debit','completed','Booking.com'),
('TXN000153','C003','M007',45.99,'GBP','2024-08-08 14:00:00','debit','completed','Amazon'),
('TXN000154','C004','M020',86.00,'GBP','2024-08-08 00:00:00','debit','completed','EDF'),
('TXN000155','C006','M004',3.50,'GBP','2024-08-05 08:30:00','debit','completed','Tube fare'),
('TXN000156','C008','M038',1000.00,'GBP','2024-08-14 10:00:00','debit','pending','Coinbase - large purchase'),
('TXN000157','C009','M017',89.50,'GBP','2024-08-09 07:00:00','debit','completed','Rail pass'),
('TXN000158','C010','M022',38.60,'GBP','2024-08-09 13:30:00','debit','completed','Boots'),
('TXN000159','C011','M002',64.20,'GBP','2024-09-03 10:30:00','debit','completed','Sainsbury''s'),
('TXN000160','C011','M006',9.99,'GBP','2024-09-05 00:00:00','debit','completed','Spotify'),
('TXN000161','C012','M001',69.80,'GBP','2024-09-04 09:45:00','debit','completed','Tesco'),
('TXN000162','C013','M004',55.00,'GBP','2024-09-05 08:00:00','debit','completed','Travelcard'),
('TXN000163','C014','M039',1000.00,'GBP','2024-09-01 09:00:00','debit','completed','Investment'),
('TXN000164','C015','M001',50.40,'GBP','2024-09-06 10:00:00','debit','completed','Tesco'),
('TXN000165','C016','M002',58.80,'GBP','2024-09-05 11:00:00','debit','completed','Sainsbury''s'),
('TXN000166','C017','M007',67.49,'GBP','2024-09-09 14:00:00','debit','completed','Amazon'),
('TXN000167','C018','M001',45.60,'GBP','2024-09-07 10:30:00','debit','completed','Tesco'),
('TXN000168','C019','M036',2200.00,'GBP','2024-09-01 09:00:00','debit','completed','Revolut transfer'),
('TXN000169','C020','M035',41.90,'GBP','2024-09-06 11:00:00','debit','completed','Aldi'),
('TXN000170','C021','M001',57.30,'GBP','2024-09-07 10:00:00','debit','completed','Tesco'),
('TXN000171','C001','M001',48.70,'GBP','2024-10-05 09:30:00','debit','completed','Tesco'),
('TXN000172','C001','M004',3.50,'GBP','2024-10-07 08:30:00','debit','completed','Tube'),
('TXN000173','C002','M002',73.60,'GBP','2024-10-06 10:00:00','debit','completed','Sainsbury''s'),
('TXN000174','C003','M005',10.99,'GBP','2024-10-10 00:00:00','debit','completed','Netflix'),
('TXN000175','C004','M019',35.99,'GBP','2024-10-10 00:00:00','debit','completed','BT Broadband'),
('TXN000176','C005','M035',55.40,'GBP','2024-10-06 10:00:00','debit','completed','Aldi'),
('TXN000177','C006','M009',26.40,'GBP','2024-10-11 19:30:00','debit','completed','Deliveroo'),
('TXN000178','C007','M034',53.80,'GBP','2024-10-07 14:00:00','debit','completed','Lidl'),
('TXN000179','C008','M007',349.00,'GBP','2024-10-12 13:00:00','debit','completed','Amazon - headphones'),
('TXN000180','C009','M002',85.30,'GBP','2024-10-06 11:00:00','debit','completed','Sainsbury''s'),
('TXN000181','C010','M033',320.00,'GBP','2024-10-13 14:00:00','debit','completed','John Lewis - winter coat'),
('TXN000182','C011','M014',48.90,'GBP','2024-10-19 19:30:00','debit','completed','Nando''s'),
('TXN000183','C012','M021',25.00,'GBP','2024-10-07 00:00:00','debit','completed','Vodafone'),
('TXN000184','C013','M011',5.10,'GBP','2024-10-08 08:15:00','debit','completed','Costa Coffee'),
('TXN000185','C014','M039',1000.00,'GBP','2024-10-01 09:00:00','debit','completed','Investment'),
('TXN000186','C001','M001',52.10,'GBP','2024-11-02 09:30:00','debit','completed','Tesco'),
('TXN000187','C001','M005',10.99,'GBP','2024-11-10 00:00:00','debit','completed','Netflix'),
('TXN000188','C001','M007',89.99,'GBP','2024-11-29 10:00:00','debit','completed','Amazon Black Friday'),
('TXN000189','C002','M007',149.99,'GBP','2024-11-29 11:00:00','debit','completed','Amazon Black Friday'),
('TXN000190','C003','M007',199.00,'GBP','2024-11-29 12:00:00','debit','completed','Amazon Black Friday'),
('TXN000191','C006','M008',249.00,'GBP','2024-11-29 14:00:00','debit','completed','ASOS Black Friday'),
('TXN000192','C010','M033',450.00,'GBP','2024-11-30 11:00:00','debit','completed','John Lewis Black Friday'),
('TXN000193','C015','M007',75.00,'GBP','2024-11-29 10:30:00','debit','completed','Amazon Black Friday'),
('TXN000194','C017','M008',189.00,'GBP','2024-11-29 15:00:00','debit','completed','ASOS Black Friday'),
('TXN000195','C001','M001',61.40,'GBP','2024-12-07 10:00:00','debit','completed','Tesco Christmas shop'),
('TXN000196','C001','M033',380.00,'GBP','2024-12-10 13:00:00','debit','completed','John Lewis - Christmas gifts'),
('TXN000197','C002','M002',95.60,'GBP','2024-12-08 11:00:00','debit','completed','Sainsbury''s Christmas'),
('TXN000198','C003','M032',145.00,'GBP','2024-12-12 14:00:00','debit','completed','M&S food'),
('TXN000199','C005','M035',78.90,'GBP','2024-12-07 10:30:00','debit','completed','Aldi Christmas shop'),
('TXN000200','C008','M038',2000.00,'GBP','2024-12-20 10:00:00','debit','completed','Coinbase - year end crypto');


-- ============================================================
-- INSERT: ACCOUNT BALANCES (monthly snapshots, selected customers)
-- ============================================================
INSERT INTO account_balances (customer_id, snapshot_month, opening_balance, closing_balance) VALUES
('C001','2024-01-01',2450.00,2280.50),
('C001','2024-02-01',2280.50,2190.00),
('C001','2024-03-01',2190.00,2350.00),
('C001','2024-04-01',2350.00,2180.00),
('C001','2024-05-01',2180.00,1650.00),
('C001','2024-06-01',1650.00,1580.00),
('C001','2024-07-01',1580.00,820.00),
('C001','2024-08-01',820.00,740.00),
('C001','2024-09-01',740.00,650.00),
('C001','2024-10-01',650.00,580.00),
('C001','2024-11-01',580.00,380.00),
('C001','2024-12-01',380.00,-80.00),
('C002','2024-01-01',5200.00,4980.00),
('C002','2024-02-01',4980.00,4320.00),
('C002','2024-03-01',4320.00,4050.00),
('C002','2024-06-01',4050.00,3050.00),
('C002','2024-08-01',3050.00,1750.00),
('C008','2024-01-01',15000.00,13250.00),
('C008','2024-05-01',13250.00,12250.00),
('C008','2024-08-01',12250.00,11250.00),
('C008','2024-12-01',11250.00,9150.00),
('C014','2024-01-01',22000.00,21000.00),
('C014','2024-04-01',21000.00,19755.00),
('C014','2024-09-01',19755.00,18755.00),
('C014','2024-10-01',18755.00,17755.00);


-- ============================================================
-- QUICK SENSE CHECK — run these after setup to verify
-- ============================================================
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL
SELECT 'merchants', COUNT(*) FROM merchants
UNION ALL
SELECT 'transactions', COUNT(*) FROM transactions
UNION ALL
SELECT 'account_balances', COUNT(*) FROM account_balances;

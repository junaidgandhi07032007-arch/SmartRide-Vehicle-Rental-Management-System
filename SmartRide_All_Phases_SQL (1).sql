-- ============================================================
-- SMARTRIDE: VEHICLE RENTAL MANAGEMENT SYSTEM
-- Combined runnable SQL script based on project Phases 2, 3 and 4
-- Run in MySQL Workbench in the order shown. Phase 1 is case study
-- documentation and does not contain executable SQL.
-- ============================================================


-- PHASE 3: DATABASE, 12 NORMALIZED TABLES, AND SAMPLE DATA

CREATE DATABASE IF NOT EXISTS smartride;

USE smartride;

-- 1. Vehicle_Category (BCNF)

CREATE TABLE Vehicle_Category (

Category_ID        INT AUTO_INCREMENT PRIMARY KEY,

Category_Name      VARCHAR(50)  NOT NULL UNIQUE,

Description        VARCHAR(200),

Seating_Capacity   TINYINT      NOT NULL,

Transmission_Type  ENUM('Manual','Automatic') NOT NULL,

Fuel_Type          ENUM('Petrol','Diesel','Electric','Hybrid','CNG') NOT NULL,

Daily_Rate         DECIMAL(8,2) NOT NULL,

Deposit_Amount     DECIMAL(8,2) NOT NULL DEFAULT 0.00,

Minimum_Renter_Age TINYINT      NOT NULL DEFAULT 18,

Category_Status    ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',

CHECK (Seating_Capacity > 0),

CHECK (Daily_Rate > 0),

CHECK (Deposit_Amount >= 0),

CHECK (Minimum_Renter_Age >= 18)

);

-- 2. Vehicle (BCNF - Fuel_Type & Transmission_Type removed to eliminate 3NF redundancy)

CREATE TABLE Vehicle (

Vehicle_ID          INT AUTO_INCREMENT PRIMARY KEY,

Registration_Number VARCHAR(15) NOT NULL UNIQUE,

Brand               VARCHAR(40) NOT NULL,

Model               VARCHAR(40) NOT NULL,

Manufacturing_Year  SMALLINT    NOT NULL,

Colour              VARCHAR(20),

Odometer_Reading    INT NOT NULL DEFAULT 0,

Vehicle_Status      ENUM('Available','Reserved','Rented','Under_Maintenance','Inactive')

NOT NULL DEFAULT 'Available',

Category_ID         INT NOT NULL,

CHECK (Manufacturing_Year >= 1990),

CHECK (Odometer_Reading >= 0),

FOREIGN KEY (Category_ID) REFERENCES Vehicle_Category(Category_ID)

ON UPDATE CASCADE ON DELETE RESTRICT

);

-- 3. Rental_Branch (3NF)

CREATE TABLE Rental_Branch (

Branch_ID      INT AUTO_INCREMENT PRIMARY KEY,

Branch_Name    VARCHAR(60)  NOT NULL,

Address        VARCHAR(150) NOT NULL,

City           VARCHAR(50)  NOT NULL,

State          VARCHAR(50)  NOT NULL,

Postal_Code    VARCHAR(10)  NOT NULL,

Contact_Number VARCHAR(15)  NOT NULL,

Email          VARCHAR(100) UNIQUE,

Opening_Time   TIME NOT NULL,

Closing_Time   TIME NOT NULL,

Branch_Status  ENUM('Active','Inactive') NOT NULL DEFAULT 'Active',

CHECK (Closing_Time > Opening_Time)

);

-- 4. Employee (BCNF)

CREATE TABLE Employee (

Employee_ID     INT AUTO_INCREMENT PRIMARY KEY,

Full_Name       VARCHAR(100) NOT NULL,

Email           VARCHAR(100) NOT NULL UNIQUE,

Phone           VARCHAR(15)  NOT NULL,

Job_Role        VARCHAR(40)  NOT NULL,

Hire_Date       DATE NOT NULL,

Salary          DECIMAL(10,2) NOT NULL,

Shift           ENUM('Morning','Evening','Night') NOT NULL,

Employee_Status ENUM('Active','On_Leave','Resigned') NOT NULL DEFAULT 'Active',

Branch_ID       INT NOT NULL,

CHECK (Salary > 0),

FOREIGN KEY (Branch_ID) REFERENCES Rental_Branch(Branch_ID)

ON UPDATE CASCADE ON DELETE RESTRICT

);

-- 5. Customer (BCNF)

CREATE TABLE Customer (

Customer_ID            INT AUTO_INCREMENT PRIMARY KEY,

Full_Name              VARCHAR(100) NOT NULL,

Email                  VARCHAR(100) NOT NULL UNIQUE,

Phone                  VARCHAR(15)  NOT NULL,

Date_of_Birth          DATE NOT NULL,

Address                VARCHAR(200),

Driving_License_Number VARCHAR(20) NOT NULL UNIQUE,

License_Expiry_Date    DATE NOT NULL,

Registration_Date      DATE NOT NULL DEFAULT (CURRENT_DATE),

Customer_Status        ENUM('Active','Suspended','Inactive') NOT NULL DEFAULT 'Active',

CHECK (License_Expiry_Date > Registration_Date)

);

-- 6. Insurance_Plan (BCNF)

CREATE TABLE Insurance_Plan (

Insurance_Plan_ID INT AUTO_INCREMENT PRIMARY KEY,

Plan_Name         VARCHAR(60) NOT NULL,

Provider_Name     VARCHAR(60) NOT NULL,

Coverage_Type     VARCHAR(40) NOT NULL,

Daily_Premium     DECIMAL(8,2)  NOT NULL,

Deductible_Amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,

Maximum_Coverage  DECIMAL(12,2) NOT NULL,

Start_Date        DATE NOT NULL,

End_Date          DATE NOT NULL,

Plan_Status       ENUM('Active','Expired','Inactive') NOT NULL DEFAULT 'Active',

CHECK (Daily_Premium >= 0),

CHECK (Deductible_Amount >= 0),

CHECK (Maximum_Coverage > 0),

CHECK (End_Date > Start_Date)

);

-- 7. Booking (BCNF)

CREATE TABLE Booking (

Booking_ID           INT AUTO_INCREMENT PRIMARY KEY,

Customer_ID          INT NOT NULL,

Vehicle_ID           INT NOT NULL,

Booking_Date         DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

Pickup_Date          DATE NOT NULL,

Expected_Return_Date DATE NOT NULL,

Pickup_Branch_ID     INT NOT NULL,

Return_Branch_ID     INT NOT NULL,

Booking_Status       ENUM('Pending','Confirmed','Cancelled','Active','Completed')

NOT NULL DEFAULT 'Pending',

Estimated_Amount     DECIMAL(10,2) NOT NULL DEFAULT 0.00,

Deposit_Amount       DECIMAL(10,2) NOT NULL DEFAULT 0.00,

CHECK (Pickup_Date <= Expected_Return_Date),

CHECK (Estimated_Amount >= 0),

CHECK (Deposit_Amount >= 0),

FOREIGN KEY (Customer_ID)      REFERENCES Customer(Customer_ID)

ON UPDATE CASCADE ON DELETE RESTRICT,

FOREIGN KEY (Vehicle_ID)       REFERENCES Vehicle(Vehicle_ID)

ON UPDATE CASCADE ON DELETE RESTRICT,

FOREIGN KEY (Pickup_Branch_ID) REFERENCES Rental_Branch(Branch_ID)

ON UPDATE CASCADE ON DELETE RESTRICT,

FOREIGN KEY (Return_Branch_ID) REFERENCES Rental_Branch(Branch_ID)

ON UPDATE CASCADE ON DELETE RESTRICT

);

-- 8. Payment (BCNF - Customer_ID transitive column removed)

CREATE TABLE Payment (

Payment_ID            INT AUTO_INCREMENT PRIMARY KEY,

Booking_ID            INT NOT NULL,

Payment_Date          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

Amount                DECIMAL(10,2) NOT NULL,

Payment_Method        ENUM('Cash','Card','UPI','Net_Banking') NOT NULL,

Transaction_Reference VARCHAR(50) UNIQUE,

Payment_Status        ENUM('Pending','Successful','Failed','Refunded')

NOT NULL DEFAULT 'Pending',

Refund_Amount         DECIMAL(10,2) NOT NULL DEFAULT 0.00,

Refund_Date           DATE,

Remarks               VARCHAR(200),

CHECK (Amount >= 0),

CHECK (Refund_Amount >= 0),

CHECK (Refund_Amount <= Amount),

FOREIGN KEY (Booking_ID) REFERENCES Booking(Booking_ID)

ON UPDATE CASCADE ON DELETE RESTRICT

);

-- 9. Booking_Insurance (BCNF)

CREATE TABLE Booking_Insurance (

Booking_ID             INT NOT NULL,

Insurance_Plan_ID      INT NOT NULL,

Premium                DECIMAL(8,2)  NOT NULL,

Coverage_Start         DATE NOT NULL,

Coverage_End           DATE NOT NULL,

Policy_Reference       VARCHAR(40) NOT NULL UNIQUE,

Total_Insurance_Amount DECIMAL(10,2) NOT NULL,

PRIMARY KEY (Booking_ID, Insurance_Plan_ID),

CHECK (Premium >= 0),

CHECK (Coverage_End >= Coverage_Start),

CHECK (Total_Insurance_Amount >= 0),

FOREIGN KEY (Booking_ID)        REFERENCES Booking(Booking_ID)

ON UPDATE CASCADE ON DELETE RESTRICT,

FOREIGN KEY (Insurance_Plan_ID) REFERENCES Insurance_Plan(Insurance_Plan_ID)

ON UPDATE CASCADE ON DELETE RESTRICT

);

-- 10. Vehicle_Return (BCNF - Vehicle_ID transitive column removed)

CREATE TABLE Vehicle_Return (

Return_ID          INT AUTO_INCREMENT PRIMARY KEY,

Booking_ID         INT NOT NULL UNIQUE,

Actual_Return_Date DATETIME NOT NULL,

Return_Branch_ID   INT NOT NULL,

Fuel_Level         ENUM('Empty','Quarter','Half','Three_Quarter','Full') NOT NULL,

Odometer_Reading   INT NOT NULL,

Vehicle_Condition  ENUM('Good','Minor_Damage','Major_Damage') NOT NULL DEFAULT 'Good',

Late_Days          INT NOT NULL DEFAULT 0,

Late_Fee           DECIMAL(8,2) NOT NULL DEFAULT 0.00,

Return_Status      ENUM('Pending_Inspection','Inspected','Closed')

NOT NULL DEFAULT 'Pending_Inspection',

CHECK (Odometer_Reading >= 0),

CHECK (Late_Days >= 0),

CHECK (Late_Fee >= 0),

FOREIGN KEY (Booking_ID)       REFERENCES Booking(Booking_ID)

ON UPDATE CASCADE ON DELETE RESTRICT,

FOREIGN KEY (Return_Branch_ID) REFERENCES Rental_Branch(Branch_ID)

ON UPDATE CASCADE ON DELETE RESTRICT

);

-- 11. Damage_Report (BCNF - Vehicle_ID transitive column removed)

CREATE TABLE Damage_Report (

Damage_Report_ID   INT AUTO_INCREMENT PRIMARY KEY,

Return_ID          INT NOT NULL,

Inspection_Date    DATE NOT NULL,

Damage_Description VARCHAR(255) NOT NULL,

Damage_Severity    ENUM('Minor','Moderate','Major') NOT NULL,

Estimated_Cost     DECIMAL(10,2) NOT NULL,

Final_Charge       DECIMAL(10,2) DEFAULT 0.00,

Report_Status      ENUM('Open','Under_Review','Closed') NOT NULL DEFAULT 'Open',

Employee_ID        INT NOT NULL,

Remarks            VARCHAR(200),

CHECK (Estimated_Cost >= 0),

CHECK (Final_Charge >= 0),

FOREIGN KEY (Return_ID)   REFERENCES Vehicle_Return(Return_ID)

ON UPDATE CASCADE ON DELETE RESTRICT,

FOREIGN KEY (Employee_ID) REFERENCES Employee(Employee_ID)

ON UPDATE CASCADE ON DELETE RESTRICT

);

-- 12. Maintenance_Record (BCNF)

CREATE TABLE Maintenance_Record (

Maintenance_ID      INT AUTO_INCREMENT PRIMARY KEY,

Vehicle_ID          INT NOT NULL,

Maintenance_Type    ENUM('Service','Repair','Inspection') NOT NULL,

Maintenance_Date    DATE NOT NULL,

Problem_Description VARCHAR(255),

Service_Provider    VARCHAR(80) NOT NULL,

Cost                DECIMAL(10,2) NOT NULL DEFAULT 0.00,

Start_Date          DATE NOT NULL,

Completion_Date     DATE,

Next_Service_Date   DATE,

Maintenance_Status  ENUM('Scheduled','In_Progress','Completed') NOT NULL DEFAULT 'Scheduled',

CHECK (Cost >= 0),

CHECK (Completion_Date IS NULL OR Completion_Date >= Start_Date),

FOREIGN KEY (Vehicle_ID) REFERENCES Vehicle(Vehicle_ID)

ON UPDATE CASCADE ON DELETE RESTRICT

);

-- Sample data inserts from Phase 3

Sample rows are inserted below in parent-to-child order so that all foreign keys exist before they are referenced.

INSERT INTO Vehicle_Category (Category_ID, Category_Name, Description, Seating_Capacity, Transmission_Type, Fuel_Type, Daily_Rate, Deposit_Amount, Minimum_Renter_Age, Category_Status) VALUES

(1, 'Hatchback_Manual', 'Compact city hatchback for daily travel', 5, 'Manual', 'Petrol', 1500.00, 3000.00, 18, 'Active'),

(2, 'Compact_SUV_Diesel', 'Mid-size diesel SUV for highway trips', 5, 'Manual', 'Diesel', 2800.00, 5000.00, 21, 'Active'),

(3, 'Electric_SUV_Auto', 'Zero-emission automatic electric SUV', 5, 'Automatic', 'Electric', 3200.00, 6000.00, 21, 'Active'),

(4, 'Premium_MPV_Hybrid', '7-seater family and executive cruiser', 7, 'Automatic', 'Hybrid', 4500.00, 8000.00, 23, 'Active');

INSERT INTO Vehicle (Vehicle_ID, Registration_Number, Brand, Model, Manufacturing_Year, Colour, Odometer_Reading, Vehicle_Status, Category_ID) VALUES

(1, 'PB10DX3312', 'Maruti Suzuki', 'Swift VXi', 2024, 'Pearl White', 14200, 'Available', 1),

(2, 'RJ13CA4521', 'Hyundai', 'Creta SX', 2023, 'Titan Grey', 28650, 'Available', 2),

(3, 'DL08CB7890', 'Tata', 'Nexon EV Empowered', 2025, 'Teal Blue', 8900, 'Rented', 3),

(4, 'CH01AN9911', 'Toyota', 'Innova Hycross VX', 2024, 'Silver Metallic', 19400, 'Under_Maintenance', 4);

INSERT INTO Rental_Branch (Branch_ID, Branch_Name, Address, City, State, Postal_Code, Contact_Number, Email, Opening_Time, Closing_Time, Branch_Status) VALUES

(1, 'Ludhiana Ferozepur Road Hub', 'Plot 42, Ferozepur Road', 'Ludhiana', 'Punjab', '141001', '9876501122', 'ludhiana@smartride.in', '08:00:00', '21:00:00', 'Active'),

(2, 'Sri Ganganagar Sukhadia Circle', '14 Sukhadia Marg', 'Sri Ganganagar', 'Rajasthan', '335001', '9876502233', 'sriganganagar@smartride.in', '08:30:00', '20:30:00', 'Active'),

(3, 'Chandigarh Sector 17 Plaza', 'SCO 118, Sector 17-C', 'Chandigarh', 'Chandigarh', '160017', '9876503344', 'chandigarh@smartride.in', '07:00:00', '22:00:00', 'Active');

INSERT INTO Employee (Employee_ID, Full_Name, Email, Phone, Job_Role, Hire_Date, Salary, Shift, Employee_Status, Branch_ID) VALUES

(1, 'Gurpreet Singh Gill', 'gurpreet.gill@smartride.in', '9814011223', 'Fleet Inspector', '2024-03-15', 34000.00, 'Morning', 'Active', 1),

(2, 'Neha Sharma', 'neha.sharma@smartride.in', '9829044556', 'Branch Manager', '2023-07-01', 52000.00, 'Morning', 'Active', 2),

(3, 'Rohan Verma', 'rohan.verma@smartride.in', '9815577889', 'Service Coordinator', '2025-01-10', 31000.00, 'Evening', 'Active', 3);

INSERT INTO Customer (Customer_ID, Full_Name, Email, Phone, Date_of_Birth, Address, Driving_License_Number, License_Expiry_Date, Registration_Date, Customer_Status) VALUES

(1, 'Amanpreet Kaur', 'amanpreet.k@gmail.com', '9872211009', '2001-05-14', '221 Model Town, Ludhiana', 'PB1020210045891', '2035-05-13', '2026-01-10', 'Active'),

(2, 'Karanveer Brar', 'karan.brar@yahoo.com', '9414088776', '1998-11-22', '58 H-Block, Sri Ganganagar', 'RJ1320180091234', '2032-11-21', '2026-02-05', 'Active'),

(3, 'Riya Malhotra', 'riya.malhotra@outlook.com', '9888123450', '2002-08-03', 'House 104, Sector 35, Chandigarh', 'CH0120220033412', '2036-08-02', '2026-03-18', 'Active');

INSERT INTO Insurance_Plan (Insurance_Plan_ID, Plan_Name, Provider_Name, Coverage_Type, Daily_Premium, Deductible_Amount, Maximum_Coverage, Start_Date, End_Date, Plan_Status) VALUES

(1, 'Basic Third-Party Shield', 'ICICI Lombard', 'Third-Party Liability', 180.00, 5000.00, 200000.00, '2026-01-01', '2027-12-31', 'Active'),

(2, 'Zero-Dep Bumper Cover', 'HDFC ERGO', 'Comprehensive Zero-Dep', 350.00, 0.00, 500000.00, '2026-01-01', '2027-12-31', 'Active'),

(3, 'Roadside Assist Plus', 'Bajaj Allianz', 'Breakdown & Towing', 120.00, 500.00, 75000.00, '2026-01-01', '2027-12-31', 'Active');

INSERT INTO Booking (Booking_ID, Customer_ID, Vehicle_ID, Booking_Date, Pickup_Date, Expected_Return_Date, Pickup_Branch_ID, Return_Branch_ID, Booking_Status, Estimated_Amount, Deposit_Amount) VALUES

(1, 1, 1, '2026-10-01 10:15:00', '2026-10-05', '2026-10-08', 1, 1, 'Completed', 4500.00, 3000.00),

(2, 2, 2, '2026-10-10 14:30:00', '2026-10-12', '2026-10-15', 2, 1, 'Completed', 8400.00, 5000.00),

(3, 3, 3, '2026-11-01 09:45:00', '2026-11-03', '2026-11-06', 3, 3, 'Active', 9600.00, 6000.00);

INSERT INTO Payment (Payment_ID, Booking_ID, Payment_Date, Amount, Payment_Method, Transaction_Reference, Payment_Status, Refund_Amount, Refund_Date, Remarks) VALUES

(1, 1, '2026-10-01 10:20:00', 7500.00, 'UPI', 'UPI6274918201', 'Refunded', 3000.00, '2026-10-09', 'Deposit refunded after clean return'),

(2, 2, '2026-10-10 14:35:00', 5000.00, 'Card', 'CRD9981203412', 'Successful', 0.00, NULL, 'Security deposit payment'),

(3, 2, '2026-10-16 18:10:00', 9800.00, 'UPI', 'UPI7748291044', 'Successful', 0.00, NULL, 'Rental + 1 late day + minor scratch charge'),

(4, 3, '2026-11-01 09:50:00', 15600.00, 'Net_Banking', 'NEFT4451092831', 'Successful', 0.00, NULL, 'Advance rental and security deposit');

INSERT INTO Booking_Insurance (Booking_ID, Insurance_Plan_ID, Premium, Coverage_Start, Coverage_End, Policy_Reference, Total_Insurance_Amount) VALUES

(1, 1, 180.00, '2026-10-05', '2026-10-08', 'POL-2026-1001', 540.00),

(2, 2, 350.00, '2026-10-12', '2026-10-15', 'POL-2026-1002', 1050.00),

(2, 3, 120.00, '2026-10-12', '2026-10-15', 'POL-2026-1003', 360.00),

(3, 2, 350.00, '2026-11-03', '2026-11-06', 'POL-2026-1004', 1050.00);

INSERT INTO Vehicle_Return (Return_ID, Booking_ID, Actual_Return_Date, Return_Branch_ID, Fuel_Level, Odometer_Reading, Vehicle_Condition, Late_Days, Late_Fee, Return_Status) VALUES

(1, 1, '2026-10-08 17:30:00', 1, 'Full', 14580, 'Good', 0, 0.00, 'Closed'),

(2, 2, '2026-10-16 16:45:00', 1, 'Three_Quarter', 29210, 'Minor_Damage', 1, 600.00, 'Inspected');

INSERT INTO Damage_Report (Damage_Report_ID, Return_ID, Inspection_Date, Damage_Description, Damage_Severity, Estimated_Cost, Final_Charge, Report_Status, Employee_ID, Remarks) VALUES

(1, 2, '2026-10-16', 'Left rear bumper scuff near wheel arch', 'Minor', 1200.00, 800.00, 'Closed', 1, 'Partly covered under customer deductible');

INSERT INTO Maintenance_Record (Maintenance_ID, Vehicle_ID, Maintenance_Type, Maintenance_Date, Problem_Description, Service_Provider, Cost, Start_Date, Completion_Date, Next_Service_Date, Maintenance_Status) VALUES

(1, 1, 'Service', '2026-09-15', '10000 km periodic oil and filter change', 'Maruti Authorized Workshop Ludhiana', 3200.00, '2026-09-15', '2026-09-15', '2027-03-15', 'Completed'),

(2, 4, 'Repair', '2026-11-02', 'Front brake pad replacement and hybrid battery diagnostics', 'Toyota Kirloskar Service Chandigarh', 6800.00, '2026-11-02', NULL, '2027-05-02', 'In_Progress');


-- ============================================================
-- PHASE 2: BOOKING VALIDATION PROCEDURE AND VALIDATION TRIGGERS
-- ============================================================

DELIMITER //

CREATE PROCEDURE sp_check_booking (

IN p_booking_id INT,

IN p_customer_id INT,

IN p_vehicle_id INT,

IN p_pickup DATE,

IN p_return DATE,

IN p_status VARCHAR(20)

)

BEGIN

DECLARE v_vehicle_status VARCHAR(20);

DECLARE v_license_expiry DATE;

DECLARE v_clash INT;

-- only Pending / Confirmed / Active bookings need the checks

IF p_status IN ('Pending','Confirmed','Active') THEN

SELECT Vehicle_Status INTO v_vehicle_status

FROM Vehicle WHERE Vehicle_ID = p_vehicle_id;

IF v_vehicle_status IN ('Under_Maintenance','Inactive') THEN

SIGNAL SQLSTATE '45000'

SET MESSAGE_TEXT = 'Vehicle is under maintenance or inactive';

END IF;

SELECT License_Expiry_Date INTO v_license_expiry

FROM Customer WHERE Customer_ID = p_customer_id;

IF v_license_expiry < p_pickup THEN

SIGNAL SQLSTATE '45000'

SET MESSAGE_TEXT = 'Driving licence expires before pickup date';

END IF;

SELECT COUNT(*) INTO v_clash FROM Booking

WHERE Vehicle_ID = p_vehicle_id

AND Booking_ID <> p_booking_id

AND Booking_Status IN ('Pending','Confirmed','Active')

AND p_pickup <= Expected_Return_Date

AND p_return >= Pickup_Date;

IF v_clash > 0 THEN

SIGNAL SQLSTATE '45000'

SET MESSAGE_TEXT = 'Vehicle already booked for these dates';

END IF;

END IF;

END//

CREATE TRIGGER trg_booking_insert

BEFORE INSERT ON Booking

FOR EACH ROW

BEGIN

CALL sp_check_booking(0, NEW.Customer_ID, NEW.Vehicle_ID,

NEW.Pickup_Date, NEW.Expected_Return_Date, NEW.Booking_Status);

END//

CREATE TRIGGER trg_booking_update

BEFORE UPDATE ON Booking

FOR EACH ROW

BEGIN

CALL sp_check_booking(OLD.Booking_ID, NEW.Customer_ID, NEW.Vehicle_ID,

NEW.Pickup_Date, NEW.Expected_Return_Date, NEW.Booking_Status);

END//

-- A damage report is allowed only after the returned vehicle has been inspected

CREATE TRIGGER trg_damage_insert

BEFORE INSERT ON Damage_Report

FOR EACH ROW

BEGIN

DECLARE v_status VARCHAR(20);

DECLARE v_returned DATETIME;

SELECT Return_Status, Actual_Return_Date INTO v_status, v_returned

FROM Vehicle_Return WHERE Return_ID = NEW.Return_ID;

IF v_status = 'Pending_Inspection' THEN

SIGNAL SQLSTATE '45000'

SET MESSAGE_TEXT = 'Vehicle return is not inspected yet';

END IF;

IF NEW.Inspection_Date < DATE(v_returned) THEN

SIGNAL SQLSTATE '45000'

SET MESSAGE_TEXT = 'Inspection date is before the return date';

END IF;

END//

DELIMITER ;


-- ============================================================
-- PHASE 4: CURSORS, PROCEDURES, FUNCTIONS, AND TRIGGERS
-- ============================================================

DELIMITER //

CREATE PROCEDURE sp_flag_expired_licenses()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_cust_id INT;
    DECLARE v_full_name VARCHAR(100);
    DECLARE v_license_no VARCHAR(20);
    DECLARE v_expiry_date DATE;
    DECLARE v_count INT DEFAULT 0;

    DECLARE cur_expired CURSOR FOR
        SELECT Customer_ID, Full_Name, Driving_License_Number, License_Expiry_Date
        FROM Customer
        WHERE Customer_Status = 'Active'
          AND License_Expiry_Date < CURDATE();

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        DROP TEMPORARY TABLE IF EXISTS tmp_suspended_log;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_suspended_log;
    CREATE TEMPORARY TABLE tmp_suspended_log (
        Customer_ID INT,
        Full_Name VARCHAR(100),
        Driving_License_Number VARCHAR(20),
        License_Expiry_Date DATE,
        Action_Taken VARCHAR(50)
    );

    START TRANSACTION;
    OPEN cur_expired;

    read_loop: LOOP
        FETCH cur_expired INTO v_cust_id, v_full_name, v_license_no, v_expiry_date;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        UPDATE Customer
        SET Customer_Status = 'Suspended'
        WHERE Customer_ID = v_cust_id;

        INSERT INTO tmp_suspended_log
        VALUES (v_cust_id, v_full_name, v_license_no, v_expiry_date, 'Marked Suspended');

        SET v_count = v_count + 1;
    END LOOP;

    CLOSE cur_expired;
    COMMIT;

    SELECT v_count AS Total_Customers_Suspended;
    SELECT * FROM tmp_suspended_log;
    DROP TEMPORARY TABLE IF EXISTS tmp_suspended_log;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE sp_branch_revenue_report(
    IN p_month INT,
    IN p_year INT
)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_branch_id INT;
    DECLARE v_branch_name VARCHAR(60);
    DECLARE v_city VARCHAR(50);
    DECLARE v_bookings INT;
    DECLARE v_gross DECIMAL(12,2);
    DECLARE v_refunds DECIMAL(12,2);

    DECLARE cur_branches CURSOR FOR
        SELECT Branch_ID, Branch_Name, City
        FROM Rental_Branch
        WHERE Branch_Status = 'Active'
        ORDER BY Branch_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_branch_revenue;
        RESIGNAL;
    END;

    IF p_month < 1 OR p_month > 12 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid month: must be between 1 and 12';
    END IF;

    IF p_year < 2020 OR p_year > 2100 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid year for revenue report';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS tmp_branch_revenue;
    CREATE TEMPORARY TABLE tmp_branch_revenue (
        Branch_ID INT,
        Branch_Name VARCHAR(60),
        City VARCHAR(50),
        Total_Bookings INT,
        Gross_Collected DECIMAL(12,2),
        Total_Refunded DECIMAL(12,2),
        Net_Revenue DECIMAL(12,2)
    );

    OPEN cur_branches;

    branch_loop: LOOP
        FETCH cur_branches INTO v_branch_id, v_branch_name, v_city;
        IF v_done = 1 THEN
            LEAVE branch_loop;
        END IF;

        SELECT COUNT(DISTINCT b.Booking_ID),
               COALESCE(SUM(CASE WHEN p.Payment_Status IN ('Successful', 'Refunded')
                                 THEN p.Amount ELSE 0 END), 0.00),
               COALESCE(SUM(p.Refund_Amount), 0.00)
        INTO v_bookings, v_gross, v_refunds
        FROM Booking b
        LEFT JOIN Payment p ON p.Booking_ID = b.Booking_ID
        WHERE b.Pickup_Branch_ID = v_branch_id
          AND MONTH(b.Pickup_Date) = p_month
          AND YEAR(b.Pickup_Date) = p_year;

        INSERT INTO tmp_branch_revenue
        VALUES (
            v_branch_id, v_branch_name, v_city,
            v_bookings, v_gross, v_refunds, (v_gross - v_refunds)
        );
    END LOOP;

    CLOSE cur_branches;

    SELECT Branch_ID AS ID, Branch_Name, Total_Bookings AS Bookings,
           Gross_Collected AS Gross, Total_Refunded AS Refunds, Net_Revenue AS Net_Rev
    FROM tmp_branch_revenue
    ORDER BY Branch_ID;
    DROP TEMPORARY TABLE IF EXISTS tmp_branch_revenue;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE sp_create_booking(
    IN  p_customer_id INT,
    IN  p_vehicle_id INT,
    IN  p_pickup_date DATE,
    IN  p_expected_return_date DATE,
    IN  p_pickup_branch_id INT,
    IN  p_return_branch_id INT,
    OUT p_booking_id INT,
    OUT p_total_estimate DECIMAL(10,2)
)
BEGIN
    DECLARE v_cust_status VARCHAR(20);
    DECLARE v_daily_rate DECIMAL(8,2);
    DECLARE v_deposit DECIMAL(8,2);
    DECLARE v_days INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_booking_id = NULL;
        SET p_total_estimate = 0.00;
        RESIGNAL;
    END;

    IF p_expected_return_date < p_pickup_date THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Expected return date cannot be before pickup date';
    END IF;

    SELECT Customer_Status INTO v_cust_status
    FROM Customer
    WHERE Customer_ID = p_customer_id;

    IF v_cust_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Customer ID does not exist';
    END IF;

    IF v_cust_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Customer account is not Active';
    END IF;

    SELECT vc.Daily_Rate, vc.Deposit_Amount
    INTO v_daily_rate, v_deposit
    FROM Vehicle v
    JOIN Vehicle_Category vc ON vc.Category_ID = v.Category_ID
    WHERE v.Vehicle_ID = p_vehicle_id;

    IF v_daily_rate IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Vehicle ID does not exist';
    END IF;

    SET v_days = DATEDIFF(p_expected_return_date, p_pickup_date) + 1;
    SET p_total_estimate = ROUND(v_days * v_daily_rate, 2);

    START TRANSACTION;

    INSERT INTO Booking (
        Customer_ID, Vehicle_ID, Pickup_Date, Expected_Return_Date,
        Pickup_Branch_ID, Return_Branch_ID, Booking_Status,
        Estimated_Amount, Deposit_Amount
    ) VALUES (
        p_customer_id, p_vehicle_id, p_pickup_date, p_expected_return_date,
        p_pickup_branch_id, p_return_branch_id, 'Confirmed',
        p_total_estimate, v_deposit
    );

    SET p_booking_id = LAST_INSERT_ID();

    UPDATE Vehicle
    SET Vehicle_Status = 'Reserved'
    WHERE Vehicle_ID = p_vehicle_id
      AND Vehicle_Status = 'Available';

    COMMIT;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE sp_process_vehicle_return(
    IN  p_booking_id INT,
    IN  p_actual_return_date DATETIME,
    IN  p_return_branch_id INT,
    IN  p_fuel_level ENUM('Empty','Quarter','Half','Three_Quarter','Full'),
    IN  p_odometer_reading INT,
    IN  p_vehicle_condition ENUM('Good','Minor_Damage','Major_Damage'),
    OUT p_late_days INT,
    OUT p_late_fee DECIMAL(8,2)
)
BEGIN
    DECLARE v_vehicle_id INT;
    DECLARE v_booking_status VARCHAR(20);
    DECLARE v_expected_return DATE;
    DECLARE v_current_odometer INT;
    DECLARE v_daily_rate DECIMAL(8,2);
    DECLARE v_new_veh_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_late_days = 0;
        SET p_late_fee = 0.00;
        RESIGNAL;
    END;

    SELECT b.Vehicle_ID, b.Booking_Status, b.Expected_Return_Date,
           v.Odometer_Reading, vc.Daily_Rate
    INTO v_vehicle_id, v_booking_status, v_expected_return,
         v_current_odometer, v_daily_rate
    FROM Booking b
    JOIN Vehicle v ON v.Vehicle_ID = b.Vehicle_ID
    JOIN Vehicle_Category vc ON vc.Category_ID = v.Category_ID
    WHERE b.Booking_ID = p_booking_id;

    IF v_vehicle_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Booking ID does not exist';
    END IF;

    IF v_booking_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only Active bookings can be processed for return';
    END IF;

    IF p_odometer_reading < v_current_odometer THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Return odometer reading cannot be less than current reading';
    END IF;

    SET p_late_days = GREATEST(0, DATEDIFF(DATE(p_actual_return_date), v_expected_return));
    SET p_late_fee = ROUND(p_late_days * v_daily_rate * 1.50, 2);

    IF p_vehicle_condition = 'Major_Damage' THEN
        SET v_new_veh_status = 'Under_Maintenance';
    ELSE
        SET v_new_veh_status = 'Available';
    END IF;

    START TRANSACTION;

    INSERT INTO Vehicle_Return (
        Booking_ID, Actual_Return_Date, Return_Branch_ID, Fuel_Level,
        Odometer_Reading, Vehicle_Condition, Late_Days, Late_Fee, Return_Status
    ) VALUES (
        p_booking_id, p_actual_return_date, p_return_branch_id, p_fuel_level,
        p_odometer_reading, p_vehicle_condition, p_late_days, p_late_fee, 'Pending_Inspection'
    );

    UPDATE Booking
    SET Booking_Status = 'Completed'
    WHERE Booking_ID = p_booking_id;

    UPDATE Vehicle
    SET Odometer_Reading = p_odometer_reading,
        Vehicle_Status = v_new_veh_status
    WHERE Vehicle_ID = v_vehicle_id;

    COMMIT;
END //

DELIMITER ;

DELIMITER //

CREATE FUNCTION fn_calculate_late_fee(
    p_expected_return DATE,
    p_actual_return DATETIME,
    p_daily_rate DECIMAL(8,2)
)
RETURNS DECIMAL(8,2)
DETERMINISTIC
BEGIN
    DECLARE v_late_days INT;

    IF p_expected_return IS NULL OR p_actual_return IS NULL OR p_daily_rate IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Inputs for late fee calculation cannot be NULL';
    END IF;

    IF p_daily_rate < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Daily rate cannot be negative';
    END IF;

    SET v_late_days = DATEDIFF(DATE(p_actual_return), p_expected_return);

    IF v_late_days <= 0 THEN
        RETURN 0.00;
    END IF;

    RETURN ROUND(v_late_days * p_daily_rate * 1.50, 2);
END //

DELIMITER ;

DELIMITER //

CREATE FUNCTION fn_customer_total_spend(
    p_customer_id INT
)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    DECLARE v_net_spend DECIMAL(12,2) DEFAULT 0.00;

    SELECT COUNT(*) INTO v_exists
    FROM Customer
    WHERE Customer_ID = p_customer_id;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Customer ID does not exist';
    END IF;

    SELECT COALESCE(SUM(
        CASE
            WHEN p.Payment_Status IN ('Successful', 'Refunded')
                THEN (p.Amount - p.Refund_Amount)
            ELSE 0.00
        END
    ), 0.00)
    INTO v_net_spend
    FROM Booking b
    JOIN Payment p ON p.Booking_ID = b.Booking_ID
    WHERE b.Customer_ID = p_customer_id;

    RETURN v_net_spend;
END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER trg_payment_refund_guard
BEFORE UPDATE ON Payment
FOR EACH ROW
BEGIN
    IF OLD.Payment_Status = 'Refunded' AND NEW.Payment_Status <> 'Refunded' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot change status of an already refunded payment';
    END IF;

    IF NEW.Payment_Status = 'Refunded' THEN
        IF NEW.Refund_Amount <= 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Refund_Amount must be greater than 0 when status is Refunded';
        END IF;

        IF NEW.Refund_Amount > NEW.Amount THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'Refund_Amount cannot exceed the original payment Amount';
        END IF;

        IF NEW.Refund_Date IS NULL THEN
            SET NEW.Refund_Date = CURDATE();
        END IF;
    END IF;
END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER trg_maintenance_vehicle_status
AFTER UPDATE ON Maintenance_Record
FOR EACH ROW
BEGIN
    DECLARE v_other_active INT DEFAULT 0;

    IF OLD.Maintenance_Status = 'Completed' AND NEW.Maintenance_Status <> 'Completed' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Completed maintenance record cannot be reopened';
    END IF;

    IF NEW.Maintenance_Status = 'In_Progress' AND OLD.Maintenance_Status <> 'In_Progress' THEN
        UPDATE Vehicle
        SET Vehicle_Status = 'Under_Maintenance'
        WHERE Vehicle_ID = NEW.Vehicle_ID;
    END IF;

    IF NEW.Maintenance_Status = 'Completed' AND OLD.Maintenance_Status <> 'Completed' THEN
        SELECT COUNT(*) INTO v_other_active
        FROM Maintenance_Record
        WHERE Vehicle_ID = NEW.Vehicle_ID
          AND Maintenance_ID <> NEW.Maintenance_ID
          AND Maintenance_Status = 'In_Progress';

        IF v_other_active = 0 THEN
            UPDATE Vehicle
            SET Vehicle_Status = 'Available'
            WHERE Vehicle_ID = NEW.Vehicle_ID
              AND Vehicle_Status = 'Under_Maintenance';
        END IF;
    END IF;
END //

DELIMITER ;


-- ============================================================
-- BASIC VERIFICATION QUERIES
-- ============================================================
SHOW TABLES;
SELECT COUNT(*) AS customer_count FROM Customer;
SELECT COUNT(*) AS vehicle_count FROM Vehicle;
SELECT COUNT(*) AS booking_count FROM Booking;
SHOW PROCEDURE STATUS WHERE Db = 'smartride';
SHOW FUNCTION STATUS WHERE Db = 'smartride';
SHOW TRIGGERS FROM smartride;

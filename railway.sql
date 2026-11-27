-- RAILWAY RESERVATION AND TICKETING SYSTEM
-- MYSQL WORKBENCH 8.0

CREATE DATABASE IF NOT EXISTS Railway_Reservation_FastAPI;
USE Railway_Reservation_FastAPI;

-- 1. STATION TABLE
CREATE TABLE Station (
    Station_ID INT AUTO_INCREMENT PRIMARY KEY,
    Station_Name VARCHAR(100) NOT NULL,
    City VARCHAR(100) NOT NULL
);

-- 2. TRAIN TABLE
CREATE TABLE Train (
    Train_ID INT AUTO_INCREMENT PRIMARY KEY,
    Train_Name VARCHAR(100) NOT NULL,
    Train_Number VARCHAR(20) UNIQUE NOT NULL
);

-- 3. TRAIN SCHEDULE TABLE
CREATE TABLE Train_Schedule (
    Schedule_ID INT AUTO_INCREMENT PRIMARY KEY,
    Train_ID INT NOT NULL,
    From_Station INT NOT NULL,
    To_Station INT NOT NULL,
    Departure_Date DATE NOT NULL,
    Departure_Time TIME NOT NULL,
    Arrival_Date DATE NOT NULL,
    Arrival_Time TIME NOT NULL,
    FOREIGN KEY (Train_ID) REFERENCES Train(Train_ID),
    FOREIGN KEY (From_Station) REFERENCES Station(Station_ID),
    FOREIGN KEY (To_Station) REFERENCES Station(Station_ID)
);

-- 4. PASSENGER TABLE
CREATE TABLE Passenger (
    Passenger_ID INT AUTO_INCREMENT PRIMARY KEY,
    Passenger_Name VARCHAR(100) NOT NULL,
    Age INT NOT NULL,
    Gender VARCHAR(10),
    Phone VARCHAR(15),
    Email VARCHAR(100)
);

-- 5. SEAT INVENTORY TABLE
CREATE TABLE Seat_Inventory (
    Inventory_ID INT AUTO_INCREMENT PRIMARY KEY,
    Schedule_ID INT NOT NULL,
    Seat_Class VARCHAR(20) NOT NULL,
    Total_Seats INT NOT NULL,
    Available_Seats INT NOT NULL,
    FOREIGN KEY (Schedule_ID) REFERENCES Train_Schedule(Schedule_ID),
    UNIQUE (Schedule_ID, Seat_Class)
);

-- 6. TRAIN FARE TABLE
CREATE TABLE Train_Fare (
    Fare_ID INT AUTO_INCREMENT PRIMARY KEY,
    Schedule_ID INT NOT NULL,
    Seat_Class VARCHAR(20) NOT NULL,
    Fare DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (Schedule_ID) REFERENCES Train_Schedule(Schedule_ID),
    UNIQUE (Schedule_ID, Seat_Class)
);

-- 7. BOOKING TABLE
CREATE TABLE Booking (
    Booking_ID INT AUTO_INCREMENT PRIMARY KEY,
    PNR VARCHAR(30) UNIQUE,
    Passenger_ID INT NOT NULL,
    Schedule_ID INT NOT NULL,
    Seat_Class VARCHAR(20) NOT NULL,
    Passenger_Count INT NOT NULL,
    Total_Fare DECIMAL(10,2) NOT NULL,
    Discount_Percent DECIMAL(5,2) DEFAULT 0,
    Discount_Amount DECIMAL(10,2) DEFAULT 0,
    Final_Amount DECIMAL(10,2) NOT NULL,
    Booking_Date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    Booking_Status VARCHAR(20) DEFAULT 'CONFIRMED',
    FOREIGN KEY (Passenger_ID) REFERENCES Passenger(Passenger_ID),
    FOREIGN KEY (Schedule_ID) REFERENCES Train_Schedule(Schedule_ID)
);

-- 8. TICKET TABLE
CREATE TABLE Ticket (
    Ticket_ID INT AUTO_INCREMENT PRIMARY KEY,
    Booking_ID INT NOT NULL,
    Ticket_Status VARCHAR(20) DEFAULT 'CONFIRMED',
    FOREIGN KEY (Booking_ID) REFERENCES Booking(Booking_ID)
);

-- 9. PAYMENT TABLE
CREATE TABLE Payment (
    Payment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Booking_ID INT NOT NULL,
    Payment_Amount DECIMAL(10,2) NOT NULL,
    Payment_Method VARCHAR(30),
    Payment_Status VARCHAR(30) DEFAULT 'PAID',
    Payment_Date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (Booking_ID) REFERENCES Booking(Booking_ID)
);

-- 10. INSERT STATIONS
INSERT INTO Station (Station_Name, City) VALUES
('New Delhi', 'Delhi'),
('Mumbai Central', 'Mumbai'),
('Lucknow Junction', 'Lucknow'),
('Moradabad', 'Moradabad'),
('Chandigarh', 'Chandigarh');

-- 11. INSERT TRAINS
INSERT INTO Train (Train_Name, Train_Number) VALUES
('Rajdhani Express', '12951'),
('Shatabdi Express', '12003'),
('Lucknow Mail', '12229');

-- 12. INSERT TRAIN SCHEDULES
INSERT INTO Train_Schedule
(Train_ID, From_Station, To_Station,
 Departure_Date, Departure_Time,
 Arrival_Date, Arrival_Time)
VALUES
(1, 1, 2, '2026-12-01', '16:00:00',
 '2026-12-02', '08:00:00'),
(2, 1, 3, '2026-12-02', '06:00:00',
 '2026-12-02', '12:00:00'),
(3, 3, 4, '2026-12-03', '21:00:00',
 '2026-12-04', '05:00:00');

-- 13. INSERT PASSENGERS
INSERT INTO Passenger
(Passenger_Name, Age, Gender, Phone, Email)
VALUES
('Rahul Sharma', 22, 'Male', '9876543210', 'rahul@gmail.com'),
('Aman Verma', 25, 'Male', '9876543211', 'aman@gmail.com'),
('Priya Singh', 21, 'Female', '9876543212', 'priya@gmail.com');

-- 14. INSERT SEAT INVENTORY
INSERT INTO Seat_Inventory
(Schedule_ID, Seat_Class, Total_Seats, Available_Seats)
VALUES
(1, 'AC', 100, 100),
(1, 'SL', 200, 200),
(2, 'AC', 80, 80),
(2, 'SL', 150, 150),
(3, 'AC', 60, 60),
(3, 'SL', 120, 120);

-- 15. INSERT TRAIN FARES
INSERT INTO Train_Fare
(Schedule_ID, Seat_Class, Fare)
VALUES
(1, 'AC', 2500),
(1, 'SL', 900),
(2, 'AC', 1500),
(2, 'SL', 700),
(3, 'AC', 1800),
(3, 'SL', 650);

-- 16. SEARCH TRAIN DELHI TO MUMBAI
SELECT
    T.Train_Number,
    T.Train_Name,
    FS.Station_Name AS From_Station,
    TS.Station_Name AS To_Station,
    S.Departure_Date,
    S.Departure_Time,
    S.Arrival_Date,
    S.Arrival_Time
FROM Train_Schedule S
JOIN Train T ON S.Train_ID = T.Train_ID
JOIN Station FS ON S.From_Station = FS.Station_ID
JOIN Station TS ON S.To_Station = TS.Station_ID
WHERE S.From_Station = 1
AND S.To_Station = 2;

-- 17. SEARCH BY DATE
SELECT * FROM Train_Schedule
WHERE Departure_Date = '2026-12-01';

-- 18. SEARCH BY SEAT CLASS
SELECT T.Train_Name, I.Seat_Class, I.Available_Seats
FROM Seat_Inventory I
JOIN Train_Schedule S ON I.Schedule_ID = S.Schedule_ID
JOIN Train T ON S.Train_ID = T.Train_ID
WHERE I.Seat_Class = 'AC'
AND I.Available_Seats > 0;

-- 19. SEARCH BY PRICE
SELECT T.Train_Name, F.Seat_Class, F.Fare
FROM Train_Fare F
JOIN Train_Schedule S ON F.Schedule_ID = S.Schedule_ID
JOIN Train T ON S.Train_ID = T.Train_ID
WHERE F.Fare BETWEEN 500 AND 2000;

-- 20. CREATE BOOKING
INSERT INTO Booking
(PNR, Passenger_ID, Schedule_ID, Seat_Class,
 Passenger_Count, Total_Fare, Discount_Percent,
 Discount_Amount, Final_Amount, Booking_Status)
VALUES
('PNR0000000001', 1, 1, 'AC',
 2, 5000, 10, 500, 4500, 'CONFIRMED');

-- 21. CREATE TICKET
INSERT INTO Ticket (Booking_ID, Ticket_Status)
SELECT Booking_ID, 'CONFIRMED'
FROM Booking
WHERE PNR = 'PNR0000000001';

-- 22. CREATE PAYMENT
INSERT INTO Payment
(Booking_ID, Payment_Amount, Payment_Method, Payment_Status)
SELECT Booking_ID, Final_Amount, 'DEMO', 'PAID'
FROM Booking
WHERE PNR = 'PNR0000000001';

-- 23. UPDATE AVAILABLE SEATS
UPDATE Seat_Inventory
SET Available_Seats = Available_Seats - 2
WHERE Schedule_ID = 1
AND Seat_Class = 'AC'
AND Available_Seats >= 2;

-- 24. DISPLAY PASSENGERS
SELECT * FROM Passenger;

-- 25. DISPLAY TRAINS
SELECT * FROM Train;

-- 26. DISPLAY BOOKINGS
SELECT
    B.Booking_ID, B.PNR, P.Passenger_Name,
    T.Train_Name, B.Seat_Class,
    B.Passenger_Count, B.Total_Fare,
    B.Discount_Amount, B.Final_Amount,
    B.Booking_Status
FROM Booking B
JOIN Passenger P ON B.Passenger_ID = P.Passenger_ID
JOIN Train_Schedule S ON B.Schedule_ID = S.Schedule_ID
JOIN Train T ON S.Train_ID = T.Train_ID;

-- 27. DISPLAY PAYMENT DETAILS
SELECT
    Pay.Payment_ID, B.PNR,
    Pay.Payment_Amount, Pay.Payment_Method,
    Pay.Payment_Status
FROM Payment Pay
JOIN Booking B ON Pay.Booking_ID = B.Booking_ID;

-- 28. DISPLAY AVAILABLE SEATS
SELECT
    T.Train_Name, I.Seat_Class,
    I.Total_Seats, I.Available_Seats
FROM Seat_Inventory I
JOIN Train_Schedule S ON I.Schedule_ID = S.Schedule_ID
JOIN Train T ON S.Train_ID = T.Train_ID;

-- 29. FINAL BOOKING SUMMARY
SELECT
    B.PNR,
    P.Passenger_Name,
    T.Train_Name,
    FS.Station_Name AS From_Station,
    TS.Station_Name AS To_Station,
    S.Departure_Date,
    S.Departure_Time,
    B.Seat_Class,
    B.Passenger_Count,
    B.Total_Fare,
    B.Discount_Amount,
    B.Final_Amount,
    B.Booking_Status
FROM Booking B
JOIN Passenger P ON B.Passenger_ID = P.Passenger_ID
JOIN Train_Schedule S ON B.Schedule_ID = S.Schedule_ID
JOIN Train T ON S.Train_ID = T.Train_ID
JOIN Station FS ON S.From_Station = FS.Station_ID
JOIN Station TS ON S.To_Station = TS.Station_ID;

-- 30. TICKET CANCELLATION
-- Run separately when required.
-- UPDATE Booking SET Booking_Status = 'CANCELLED'
-- WHERE PNR = 'PNR0000000001';

-- UPDATE Ticket SET Ticket_Status = 'CANCELLED'
-- WHERE Booking_ID = 1;

-- UPDATE Seat_Inventory
-- SET Available_Seats = Available_Seats + 2
-- WHERE Schedule_ID = 1 AND Seat_Class = 'AC';

-- UPDATE Payment SET Payment_Status = 'REFUND_PENDING'
-- WHERE Booking_ID = 1;
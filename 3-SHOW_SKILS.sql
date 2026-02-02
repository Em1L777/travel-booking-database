
-- ADVANCED SQL QUERIES & ANALYTICS
-- This section demonstrates JOINS, Aggregations, CASE statements, and TCL.


-- 1. ANALYTICAL REPORT WITH CASE STATEMENT
-- Purpose: Categorize bookings based on their total price.
-- Skills: SELECT, CASE, ORDER BY.
SELECT 
    booking_id, 
    total_price,
    CASE 
        WHEN total_price > 1000 THEN 'Premium Booking'
        WHEN total_price BETWEEN 500 AND 1000 THEN 'Standard Booking'
        ELSE 'Budget Booking'
    END AS booking_category
FROM Booking
ORDER BY total_price DESC;

-- 2. Filtered Search: Find all hotels in London sorted by price.
-- Purpose: Demonstrate ability to use WHERE, ORDER BY, and ASC.
SELECT type, location, price_per_night 
FROM accommodation 
WHERE location = 'London' 
ORDER BY price_per_night ASC;

-- 3. Customer Segmentation: Find VIP customers with high loyalty points.
-- Purpose: Use conditional filtering for marketing target groups.
SELECT customer_id, loyalty_points, preferences 
FROM customer 
WHERE loyalty_points > 100;

-- 2. STATISTICAL SUMMARY OF FLIGHTS
-- Purpose: Calculate global metrics for all available flights.
-- Skills: MIN(), MAX(), AVG().
SELECT 
    MIN(price) AS cheapest_flight,
    MAX(price) AS most_expensive_flight,
    ROUND(AVG(price), 2) AS average_flight_price,
    SUM(capacity) AS total_seats_available
FROM Flight;

-- 3. COMPLEX JOIN: CUSTOMERS, BOOKINGS, AND PAYMENTS
-- Purpose: Show customer emails alongside their booking status and payment amounts.
-- Skills: Multiple JOINS (INNER and LEFT).
SELECT 
    u.email, 
    b.booking_id, 
    b.status AS booking_status, 
    p.amount AS paid_amount,
    p.payment_method
FROM "User" u
JOIN Customer c ON u.user_id = c.user_id
JOIN Booking b ON c.customer_id = b.customer_id
LEFT JOIN Payment p ON b.booking_id = p.booking_id
WHERE b.payment_status = 'Paid';


/* EXPLANATION OF ACID & TCL:
   
   1. ACID Principles: This block ensures the database remains reliable.
      - Atomicity: Both the UPDATE and INSERT must succeed together. 
        If one fails, the whole process is canceled. No "half-done" work.
      - Consistency: The database moves from one valid state to another.
      - Isolation: Other users won't see these changes until we are finished.
      - Durability: Once saved, the data won't be lost even if the system crashes.

   2. TCL (Transaction Control Language):
      - BEGIN: Opens a "temporary space" for our changes.
      - COMMIT: Permanently saves all changes made during the transaction.
      - ROLLBACK: An emergency brake. If something goes wrong, it undoes 
        everything back to the moment of BEGIN.
   
   EXAMPLE USE CASE: 
   When a customer earns points, we must update their balance AND record 
   the history. This transaction ensures these two steps are inseparable.
*/

-- 4. ACID PRINCIPLES & TCL (Transaction Control Language)
-- Purpose: Demonstrate a safe transaction for updating points.
-- Skills: BEGIN, COMMIT, ROLLBACK.
BEGIN; -- Start Transaction

-- Update customer loyalty points
UPDATE Customer 
SET loyalty_points = loyalty_points + 50 
WHERE customer_id = 1;

-- Record the transaction in the loyalty log
INSERT INTO LoyaltyTransaction (customer_id, points, transaction_date)
VALUES (1, 50, NOW());

-- If everything is correct, save changes
COMMIT; 
-- If there was an error, use: ROLLBACK;

-- 5. AGGREGATED REPORT BY DESTINATION (JOINS + GROUP BY)
-- Purpose: Find the most popular destinations and total revenue per city.
-- Skills: JOIN, GROUP BY, SUM, COUNT.
SELECT 
    f.destination, 
    COUNT(bf.booking_id) AS total_bookings,
    SUM(f.price) AS total_revenue
FROM Flight f
JOIN BookingFlight bf ON f.flight_id = bf.flight_id
GROUP BY f.destination
HAVING COUNT(bf.booking_id) > 1
ORDER BY total_revenue DESC;



--ROLE & PERMISSION VERIFICATION

-- TEST 1: FOR ROLE 'travel_admin'
-- The Admin should be able to do everything (CRUD on all tables).

-- 1. Create a new test flight
INSERT INTO Flight (airline, origin, destination, seat_class, price, capacity) 
VALUES ('Test Admin Air', 'London', 'Tokyo', 'First', 5000.00, 10);

-- 2. Delete a test user 
DELETE FROM "User" WHERE email = 'agent3@travel.com';

-- 3. View all tables
SELECT * FROM Customer;


--------------------------------------------------------------------------------
-- TEST 2: FOR ROLE 'travel_agent'
-- The Agent can Update Services and Manage Bookings, but cannot Delete Flights.
--------------------------------------------------------------------------------
-- 1. Permission Granted: Update flight price
UPDATE Flight SET price = 850.00 WHERE flight_id = 1;

-- 2. Permission Granted: Delete a canceled booking
DELETE FROM Booking WHERE status = 'Canceled' AND booking_id = 15;

-- 3. Permission Denied: Attempting to delete a Flight (Should throw an error)
DELETE FROM Flight WHERE flight_id = 5;


--------------------------------------------------------------------------------
-- TEST 3: FOR ROLE 'travel_customer'
-- The Customer can Read catalogs and Update their own Profile, but cannot change Prices.
--------------------------------------------------------------------------------
-- 1. Permission Granted: View available accommodations
SELECT * FROM Accommodation;

-- 2. Permission Granted: Update personal preferences
UPDATE Customer SET preferences = 'Always window seat' WHERE customer_id = 5;

-- 3. Permission Denied: Attempting to change flight prices (Should throw an error)
UPDATE Flight SET price = 0.99 WHERE flight_id = 1;

-- 4. Permission Denied: Attempting to see other users' credentials
SELECT * FROM "User";


-- Simple view to see all available flights
CREATE OR REPLACE VIEW available_flights AS
SELECT 
    airline, 
    origin, 
    destination, 
    seat_class, 
    price
FROM flight;

-- Simple view to see customer emails and loyalty points
CREATE OR REPLACE VIEW customer_contacts AS
SELECT 
    u.email, 
    c.loyalty_points, 
    c.preferences
FROM "User" u
JOIN customer c ON u.user_id = c.user_id;



-- Check the views
SELECT * FROM available_flights;
SELECT * FROM customer_contacts;
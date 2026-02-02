-- 1. Creating table for ROLE
CREATE TABLE Role (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE
);

-- 2. Creating table for Flight
CREATE TABLE Flight (
    flight_id SERIAL PRIMARY KEY,
    airline VARCHAR(100) NOT NULL,
    origin VARCHAR(100) NOT NULL,
    destination VARCHAR(100) NOT NULL,
    seat_class VARCHAR(50),
    price DECIMAL(10, 2) NOT NULL,
    capacity INTEGER NOT NULL
);

-- 3. Creating table for Accommodation
CREATE TABLE Accommodation (
    accommodation_id SERIAL PRIMARY KEY,
    type VARCHAR(100) NOT NULL,
    location VARCHAR(255) NOT NULL,
    room_type VARCHAR(100),
    price_per_night DECIMAL(10, 2) NOT NULL
);

-- 4. Creating table for Service
CREATE TABLE Service (
    service_id SERIAL PRIMARY KEY,
    service_name VARCHAR(100) NOT NULL,
    price DECIMAL(10, 2) NOT NULL
);


-- 5. Creating table for Users
CREATE TABLE "User" (
    user_id SERIAL PRIMARY KEY,
    email VARCHAR(150) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    role_id INTEGER REFERENCES Role(role_id)
);

-- 6. Creating table for Customers
CREATE TABLE Customer (
    customer_id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES "User"(user_id) ON DELETE CASCADE,
    loyalty_points INTEGER DEFAULT 0,
    preferences TEXT
);

-- 7. Creating table for Campaign
CREATE TABLE Campaign (
    campaign_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    discount_percentage DECIMAL(5, 2),
    members_only BOOLEAN DEFAULT FALSE
);

-- 8. Creating table for Booking 
CREATE TABLE Booking (
    booking_id SERIAL PRIMARY KEY,
    customer_id INTEGER REFERENCES Customer(customer_id),
    campaign_id INTEGER REFERENCES Campaign(campaign_id),
    booking_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(50) DEFAULT 'Pending',
    total_price DECIMAL(12, 2),
    payment_status VARCHAR(50) DEFAULT 'Unpaid'
);

-- 9. Creating table for Payment
CREATE TABLE Payment (
    payment_id SERIAL PRIMARY KEY,
    booking_id INTEGER REFERENCES Booking(booking_id),
    payment_method VARCHAR(50),
    amount DECIMAL(12, 2) NOT NULL,
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 10. Creating table for Feedback
CREATE TABLE Feedback (
    feedback_id SERIAL PRIMARY KEY,
    booking_id INTEGER REFERENCES Booking(booking_id),
    rating INTEGER CHECK (rating >= 1 AND rating <= 5),
    comment TEXT
);

-- 11. Connection table between Booking and Flight (BookingFlight)
CREATE TABLE BookingFlight (
    booking_id INTEGER REFERENCES Booking(booking_id),
    flight_id INTEGER REFERENCES Flight(flight_id),
    PRIMARY KEY (booking_id, flight_id)
);

-- 12. Connection table between Booking and Accommodation (BookingAccommodation)
CREATE TABLE BookingAccommodation (
    booking_id INTEGER REFERENCES Booking(booking_id),
    accommodation_id INTEGER REFERENCES Accommodation(accommodation_id),
    PRIMARY KEY (booking_id, accommodation_id)
);

-- 13. Connection table between Booking and Service (BookingService)
CREATE TABLE BookingService (
    booking_id INTEGER REFERENCES Booking(booking_id),
    service_id INTEGER REFERENCES Service(service_id),
    PRIMARY KEY (booking_id, service_id)
);

-- 14. Creating table for TaxiTransfer
CREATE TABLE TaxiTransfer (
    transfer_id SERIAL PRIMARY KEY,
    booking_id INTEGER REFERENCES Booking(booking_id),
    transfer_type VARCHAR(100),
    special_requests TEXT,
    price DECIMAL(10, 2)
);

-- 15. Creating table for LoyaltyTransaction
CREATE TABLE LoyaltyTransaction (
    transaction_id SERIAL PRIMARY KEY,
    customer_id INTEGER REFERENCES Customer(customer_id),
    points INTEGER NOT NULL,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
DROP SCHEMA IF EXISTS carsharing CASCADE;
CREATE SCHEMA carsharing;

CREATE TABLE carsharing.car_class (
    class_id INT PRIMARY KEY,
    class_name VARCHAR(50) NOT NULL UNIQUE,
    min_driver_age INT NOT NULL CHECK (min_driver_age >= 18),
    min_license_experience INT NOT NULL CHECK (min_license_experience >= 0),
    price_coefficient NUMERIC(4,2) NOT NULL CHECK (price_coefficient > 0)
);

CREATE TABLE carsharing.client (
    client_id INT PRIMARY KEY,
    last_name VARCHAR(50) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    middle_name VARCHAR(50),
    birth_date DATE NOT NULL CHECK (birth_date < CURRENT_DATE),
    phone VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    registered_at TIMESTAMP NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('active', 'blocked'))
);

CREATE TABLE carsharing.driver_license (
    license_id INT PRIMARY KEY,
    client_id INT REFERENCES carsharing.client(client_id),
    license_number VARCHAR(20) NOT NULL UNIQUE,
    categories VARCHAR(50) NOT NULL,
    issue_date DATE NOT NULL CHECK (issue_date <= CURRENT_DATE),
    expiry_date DATE NOT NULL,
    CHECK (expiry_date > issue_date)
);

CREATE TABLE carsharing.car_model (
    model_id INT PRIMARY KEY,
    class_id INT REFERENCES carsharing.car_class(class_id),
    brand VARCHAR(50) NOT NULL,
    model_name VARCHAR(50) NOT NULL,
    seats INT NOT NULL CHECK (seats > 0),
    transmission VARCHAR(20) NOT NULL,
    fuel_type VARCHAR(20) NOT NULL,
    trunk_volume INT CHECK (trunk_volume > 0)
);

CREATE TABLE carsharing.tariff (
    tariff_id INT PRIMARY KEY,
    class_id INT REFERENCES carsharing.car_class(class_id),
    tariff_name VARCHAR(50) NOT NULL,
    price_per_minute NUMERIC(8,2) NOT NULL CHECK (price_per_minute >= 0),
    price_per_km NUMERIC(8,2) NOT NULL CHECK (price_per_km >= 0),
    parking_price_per_minute NUMERIC(8,2) NOT NULL CHECK (parking_price_per_minute >= 0),
    deposit NUMERIC(10,2) NOT NULL CHECK (deposit >= 0),
    is_active BOOL NOT NULL
);

CREATE TABLE carsharing.car (
    car_id INT PRIMARY KEY,
    model_id INT REFERENCES carsharing.car_model(model_id),
    plate_number VARCHAR(15) NOT NULL UNIQUE,
    vin VARCHAR(17) NOT NULL UNIQUE,
    production_year INT NOT NULL,
    color VARCHAR(30) NOT NULL,
    mileage INT NOT NULL CHECK (mileage >= 0),
    fuel_level INT NOT NULL CHECK (fuel_level BETWEEN 0 AND 100),
    status VARCHAR(20) NOT NULL CHECK (status IN ('free', 'busy', 'maintenance')),
    latitude NUMERIC(8,6) NOT NULL CHECK (latitude BETWEEN -90 AND 90),
    longitude NUMERIC(9,6) NOT NULL CHECK (longitude BETWEEN -180 AND 180)
);

CREATE TABLE carsharing.promocode (
    promocode_id INT PRIMARY KEY,
    tariff_id INT REFERENCES carsharing.tariff(tariff_id),
    code VARCHAR(30) NOT NULL UNIQUE,
    discount_percent NUMERIC(5,2) NOT NULL CHECK (discount_percent > 0 AND discount_percent <= 100),
    valid_from DATE NOT NULL,
    valid_to DATE NOT NULL,
    usage_limit INT CHECK (usage_limit > 0),
    CHECK (valid_to >= valid_from)
);

CREATE TABLE carsharing.maintenance (
    maintenance_id INT PRIMARY KEY,
    car_id INT REFERENCES carsharing.car(car_id),
    maintenance_type VARCHAR(50) NOT NULL,
    start_date TIMESTAMP NOT NULL,
    end_date TIMESTAMP,
    cost NUMERIC(10,2) NOT NULL CHECK (cost >= 0),
    description TEXT,
    CHECK (end_date > start_date)
);

CREATE TABLE carsharing.client_promocode (
    client_id INT REFERENCES carsharing.client(client_id),
    promocode_id INT REFERENCES carsharing.promocode(promocode_id),
    activated_at TIMESTAMP NOT NULL,
    used_at TIMESTAMP,
    PRIMARY KEY (client_id, promocode_id),
    CHECK (used_at >= activated_at)
);

CREATE TABLE carsharing.booking (
    booking_id INT PRIMARY KEY,
    client_id INT REFERENCES carsharing.client(client_id),
    car_id INT REFERENCES carsharing.car(car_id),
    created_at TIMESTAMP NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('active', 'cancelled', 'completed', 'expired')),
    CHECK (expires_at > created_at)
);

CREATE TABLE carsharing.trip (
    trip_id INT PRIMARY KEY,
    booking_id INT REFERENCES carsharing.booking(booking_id),
    tariff_id INT REFERENCES carsharing.tariff(tariff_id),
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP,
    distance_km NUMERIC(10,2) CHECK (distance_km >= 0),
    start_fuel INT NOT NULL CHECK (start_fuel BETWEEN 0 AND 100),
    end_fuel INT CHECK (end_fuel BETWEEN 0 AND 100),
    total_cost NUMERIC(10,2) CHECK (total_cost >= 0),
    CHECK (end_time > start_time)
);

CREATE TABLE carsharing.fine (
    fine_id INT PRIMARY KEY,
    trip_id INT REFERENCES carsharing.trip(trip_id),
    fine_type VARCHAR(50) NOT NULL,
    amount NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    issued_at TIMESTAMP NOT NULL,
    status VARCHAR(20) NOT NULL CHECK (status IN ('paid', 'unpaid'))
);

CREATE TABLE carsharing.payment (
    payment_id INT PRIMARY KEY,
    trip_id INT REFERENCES carsharing.trip(trip_id),
    fine_id INT REFERENCES carsharing.fine(fine_id),
    amount NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    paid_at TIMESTAMP,
    status VARCHAR(20) NOT NULL CHECK (status IN ('pending', 'paid', 'rejected', 'refunded')),
    CHECK (num_nonnulls(trip_id, fine_id) = 1)
);

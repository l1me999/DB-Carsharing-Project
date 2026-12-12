TRUNCATE TABLE
    carsharing.payment,
    carsharing.fine,
    carsharing.trip,
    carsharing.booking,
    carsharing.client_promocode,
    carsharing.maintenance,
    carsharing.promocode,
    carsharing.car,
    carsharing.tariff,
    carsharing.car_model,
    carsharing.driver_license,
    carsharing.client,
    carsharing.car_class
CASCADE;

\copy carsharing.car_class FROM 'data/car_class.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', ENCODING 'UTF8');
\copy carsharing.client FROM 'data/client.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', ENCODING 'UTF8');
\copy carsharing.driver_license FROM 'data/driver_license.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', ENCODING 'UTF8');
\copy carsharing.car_model FROM 'data/car_model.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', ENCODING 'UTF8');
\copy carsharing.tariff FROM 'data/tariff.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', ENCODING 'UTF8');
\copy carsharing.car FROM 'data/car.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', ENCODING 'UTF8');
\copy carsharing.promocode FROM 'data/promocode.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', ENCODING 'UTF8');
\copy carsharing.maintenance FROM 'data/maintenance.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', ENCODING 'UTF8');
\copy carsharing.client_promocode FROM 'data/client_promocode.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', ENCODING 'UTF8');
\copy carsharing.booking FROM 'data/booking.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', ENCODING 'UTF8');
\copy carsharing.trip FROM 'data/trip.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', ENCODING 'UTF8');
\copy carsharing.fine FROM 'data/fine.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', ENCODING 'UTF8');
\copy carsharing.payment FROM 'data/payment.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', NULL '', ENCODING 'UTF8');

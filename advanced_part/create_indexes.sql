CREATE INDEX idx_booking_client_id ON carsharing.booking (client_id);

CREATE INDEX idx_trip_booking_id ON carsharing.trip (booking_id);

CREATE INDEX idx_car_model_class_id ON carsharing.car_model (class_id);

CREATE INDEX idx_maintenance_car_id ON carsharing.maintenance (car_id);

CREATE INDEX idx_fine_trip_id_status ON carsharing.fine (trip_id, status);

CREATE INDEX idx_payment_trip_id_status ON carsharing.payment (trip_id, status);

CREATE INDEX idx_car_model_id_mileage ON carsharing.car (model_id, mileage);

CREATE INDEX idx_fine_type_amount ON carsharing.fine (fine_type, amount DESC);

CREATE INDEX idx_driver_license_expiry_date ON carsharing.driver_license (expiry_date);

CREATE INDEX idx_tariff_active_class_price ON carsharing.tariff (class_id, price_per_minute)
WHERE is_active;

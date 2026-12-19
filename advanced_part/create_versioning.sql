CREATE TABLE IF NOT EXISTS carsharing.tariff_history (
    history_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    tariff_id INT NOT NULL,
    class_id INT,
    tariff_name VARCHAR(50) NOT NULL,
    price_per_minute NUMERIC(8, 2) NOT NULL 
        CHECK (price_per_minute >= 0),
    price_per_km NUMERIC(8, 2) NOT NULL 
        CHECK (price_per_km >= 0),
    parking_price_per_minute NUMERIC(8, 2) NOT NULL 
        CHECK (parking_price_per_minute >= 0),
    deposit NUMERIC(10, 2) NOT NULL
        CHECK (deposit >= 0),
    is_active BOOL NOT NULL,
    changed_at TIMESTAMPTZ NOT NULL
);


CREATE OR REPLACE FUNCTION carsharing.save_tariff_history()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO carsharing.tariff_history (
        tariff_id,
        class_id,
        tariff_name,
        price_per_minute,
        price_per_km,
        parking_price_per_minute,
        deposit,
        is_active,
        changed_at
    )
    VALUES (
        OLD.tariff_id,
        OLD.class_id,
        OLD.tariff_name,
        OLD.price_per_minute,
        OLD.price_per_km,
        OLD.parking_price_per_minute,
        OLD.deposit,
        OLD.is_active,
        clock_timestamp()
    );

    RETURN NULL;
END;
$$;

CREATE OR REPLACE TRIGGER trg_save_tariff_history
AFTER UPDATE ON carsharing.tariff
FOR EACH ROW
WHEN (OLD.* IS DISTINCT FROM NEW.*)
EXECUTE FUNCTION carsharing.save_tariff_history();
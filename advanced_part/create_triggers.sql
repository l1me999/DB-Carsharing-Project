-- 1) Проверка допуска клиента к бронированию автомобиля

CREATE OR REPLACE FUNCTION carsharing.check_booking()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    client_status VARCHAR(20);
    client_birth_date DATE;
    license_issue_date DATE;
    driver_age INT;
    driver_experience INT;
    required_age INT;
    required_experience INT;
BEGIN
    SELECT c.status, c.birth_date
    INTO client_status, client_birth_date
    FROM carsharing.client c
    WHERE c.client_id = NEW.client_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Клиент с ID % не найден', NEW.client_id;
    END IF;

    IF client_status = 'blocked' THEN
        RAISE EXCEPTION 'Клиент с ID % заблокирован', NEW.client_id;
    END IF;

    SELECT cc.min_driver_age, cc.min_license_experience
    INTO required_age, required_experience
    FROM carsharing.car c
    JOIN carsharing.car_model cm ON c.model_id = cm.model_id
    JOIN carsharing.car_class cc ON cm.class_id = cc.class_id
    WHERE c.car_id = NEW.car_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Автомобиль с ID % или его класс не найден', NEW.car_id;
    END IF;

    driver_age := EXTRACT(YEAR FROM AGE(NEW.created_at, client_birth_date));
    
    IF driver_age < required_age THEN
        RAISE EXCEPTION 'Недостаточный возраст водителя. Возраст: %, требуется: %',
                        driver_age, required_age;
    END IF;

    SELECT dl.issue_date
    INTO license_issue_date
    FROM carsharing.driver_license dl
    WHERE dl.client_id = NEW.client_id
          AND NEW.created_at::DATE BETWEEN dl.issue_date AND dl.expiry_date
    ORDER BY dl.issue_date
    LIMIT 1;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'У клиента с ID % отсутствуют действующие водительские права', NEW.client_id;
    END IF;

    driver_experience := EXTRACT(YEAR FROM AGE(NEW.created_at, license_issue_date));

    IF driver_experience < required_experience THEN
        RAISE EXCEPTION 'Недостаточный водительский стаж. Стаж: %, требуется: %',
                         driver_experience, required_experience;
    END IF;

    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trg_check_booking
BEFORE INSERT OR UPDATE OF client_id, car_id, created_at
ON carsharing.booking
FOR EACH ROW
EXECUTE FUNCTION carsharing.check_booking();


CREATE OR REPLACE FUNCTION carsharing.check_trip()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$ 
DECLARE
    booking_status VARCHAR(20);
    booking_created_at TIMESTAMP;
    booking_expires_at TIMESTAMP;
    car_class_id INT;
    tariff_class_id INT;
    tariff_active BOOL;
BEGIN
    SELECT b.status, b.created_at, b.expires_at, cm.class_id
    INTO booking_status, booking_created_at, booking_expires_at, car_class_id
    FROM carsharing.booking b
    JOIN carsharing.car c ON c.car_id = b.car_id
    JOIN carsharing.car_model cm ON c.model_id = cm.model_id
    WHERE b.booking_id = NEW.booking_id;

    IF NOT FOUND OR car_class_id IS NULL THEN
        RAISE EXCEPTION 'Бронирование с ID % или класс автомобиля не найден',
                        NEW.booking_id;
    END IF;

    IF booking_status IN ('cancelled', 'expired') THEN
        RAISE EXCEPTION 'Невозможно создать поездку. Статус бронирования: %', 
                        booking_status;
    END IF;

    IF booking_status = 'completed' AND NEW.end_time IS NULL THEN
        RAISE EXCEPTION 'Невозможно начать новую поездку по завершенному бронированию';
    END IF;

    IF NEW.start_time NOT BETWEEN booking_created_at AND booking_expires_at THEN
        RAISE EXCEPTION 'Время начала поездки выходит за пределы бронирования';
    END IF;

    SELECT t.class_id, t.is_active
    INTO tariff_class_id, tariff_active
    FROM carsharing.tariff t
    WHERE t.tariff_id = NEW.tariff_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Тариф с ID % не найден', NEW.tariff_id;
    END IF;

    IF NOT tariff_active THEN
        RAISE EXCEPTION 'Тариф с ID % неактивен', NEW.tariff_id;
    END IF;

    IF car_class_id IS DISTINCT FROM tariff_class_id THEN
        RAISE EXCEPTION 'Класс тарифа не соответствует классу автомобиля';
    END IF;

    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trg_check_trip
BEFORE INSERT OR UPDATE OF booking_id, tariff_id, start_time
ON carsharing.trip
FOR EACH ROW
EXECUTE FUNCTION carsharing.check_trip();


-- 3) Проверка корректности платежа за поездку или штраф

CREATE OR REPLACE FUNCTION carsharing.check_payment()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    expected_amount NUMERIC(10, 2);
    payment_allowed_from TIMESTAMP;
BEGIN
    IF NEW.trip_id IS NOT NULL THEN
        SELECT t.total_cost, t.end_time
        INTO expected_amount, payment_allowed_from
        FROM carsharing.trip t
        WHERE t.trip_id = NEW.trip_id;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Поездка с ID % не найдена', NEW.trip_id;
        END IF;

        IF payment_allowed_from IS NULL OR expected_amount IS NULL THEN
            RAISE EXCEPTION 'Невозможно оплатить незавершённую поездку или поездку без рассчитанной стоимости';
        END IF;
    ELSE
        SELECT f.amount, f.issued_at
        INTO expected_amount, payment_allowed_from
        FROM carsharing.fine f
        WHERE f.fine_id = NEW.fine_id;

        IF NOT FOUND THEN
            RAISE EXCEPTION 'Штраф с ID % не найден',
                            NEW.fine_id;
        END IF;
    END IF;

    IF NEW.amount <> expected_amount THEN
        RAISE EXCEPTION 'Некорректная сумма платежа. Указано: %, требуется: %',
                        NEW.amount, expected_amount;
    END IF;

    IF NEW.status IN ('paid', 'refunded') AND NEW.paid_at IS NULL THEN
        RAISE EXCEPTION 'Для платежа со статусом % необходимо указать время оплаты',
                        NEW.status;
    END IF;

    IF NEW.status IN ('pending', 'rejected') AND NEW.paid_at IS NOT NULL THEN
        RAISE EXCEPTION 'Для платежа со статусом % время оплаты должно отсутствовать',
                        NEW.status;
    END IF;

    IF NEW.paid_at < payment_allowed_from THEN
        RAISE EXCEPTION 'Время оплаты не может быть раньше %',
                        payment_allowed_from;
    END IF;

    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trg_check_payment
BEFORE INSERT OR UPDATE
ON carsharing.payment
FOR EACH ROW
EXECUTE FUNCTION carsharing.check_payment();
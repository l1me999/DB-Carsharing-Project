BEGIN;

DO $$
BEGIN
    -- 1) Бронирование для активного клиента проходит
    INSERT INTO carsharing.booking (
        booking_id, client_id, car_id, created_at, expires_at, status
    )
    VALUES (1001, 44, 29, '2025-02-02 09:00:00', '2025-02-02 09:20:00', 'active');

    -- Замена клиента на заблокированного должна вызывать ошибку
    BEGIN 
        UPDATE carsharing.booking
        SET client_id = 8
        WHERE booking_id = 1001;

        RAISE EXCEPTION 'Проверка бронирования не пройдена: UPDATE выполнился';
    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM <> 'Клиент с ID 8 заблокирован' THEN
                RAISE;
            END IF;
            RAISE NOTICE 'Бронирование: допустимая запись принята, клиент №8 отклонен';
    END;

    -- 2) Поездка начинается в пределах брони и использует тариф Economy
    INSERT INTO carsharing.trip (
        trip_id, booking_id, tariff_id, start_time, end_time,
        distance_km, start_fuel, end_fuel, total_cost
    )
    VALUES (1001, 1001, 2, '2025-02-02 09:05:00', '2025-02-02 09:30:00',
            10.00, 72, 69, 258.00);

    -- Активный тариф Comfort не подходит автомобилю Economy
    BEGIN
        UPDATE carsharing.trip
        SET tariff_id = 10
        WHERE trip_id = 1001;

        RAISE EXCEPTION 'Проверка поездки не пройдена: UPDATE выполнился';
    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM <> 'Класс тарифа не соответствует классу автомобиля' THEN
                RAISE;
            END IF;
            RAISE NOTICE 'Поездка: тариф Economy принят, тариф Comfort отклонен';
    END;

    -- 3) Сумма платежа совпадает со стоимостью завершенной поездки
    INSERT INTO carsharing.payment (
        payment_id, trip_id, amount, paid_at, status
    )
    VALUES (1001, 1001, 258.00, '2025-02-02 09:35:00', 'paid');

    -- Платеж на сумму меньше стоимости поездки должен быть отклонен
    BEGIN
        UPDATE carsharing.payment
        SET amount = 100.00
        WHERE payment_id = 1001;

        RAISE EXCEPTION 'Проверка платежа не пройдена: UPDATE выполнился';
    EXCEPTION
        WHEN raise_exception THEN
            IF SQLERRM NOT LIKE 'Некорректная сумма платежа.%' THEN
                RAISE;
            END IF;
            RAISE NOTICE 'Платеж: сумма 258.00 принята, сумма 100.00 отклонена';
    END;
END;
$$;

ROLLBACK;
    
BEGIN;

DO $$
DECLARE
    initial_price NUMERIC(8, 2);
    last_history_id BIGINT;
    archived_prices NUMERIC[];
BEGIN
    SELECT price_per_minute
    INTO initial_price
    FROM carsharing.tariff
    WHERE tariff_id = 2;

    IF initial_price IS DISTINCT FROM 9.20 THEN
        RAISE EXCEPTION 'Для проверки тариф №2 должен стоить 9.20 за минуту';
    END IF;

    SELECT COALESCE(MAX(history_id), 0)
    INTO last_history_id
    FROM carsharing.tariff_history
    WHERE tariff_id = 2;

    UPDATE carsharing.tariff
    SET price_per_minute = 11.50
    WHERE tariff_id = 2;

    UPDATE carsharing.tariff
    SET price_per_minute = 13.00
    WHERE tariff_id = 2;

    -- Повторное присваивание той же цены не должно создавать версию
    UPDATE carsharing.tariff
    SET price_per_minute = 13.00
    WHERE tariff_id = 2;

    SELECT ARRAY_AGG(price_per_minute ORDER BY history_id)
    INTO archived_prices
    FROM carsharing.tariff_history
    WHERE tariff_id = 2 AND history_id > last_history_id;

    IF archived_prices IS DISTINCT FROM ARRAY[9.20, 11.50] THEN
        RAISE EXCEPTION 'Ожидались две прежние цены: 9.20 и 11.50. Получено: %',
                        archived_prices;
    END IF;

    RAISE NOTICE 'Версионность работает. Сохранены две прежние цены: %',
                  archived_prices;
END;
$$;

ROLLBACK;

--1) Выводим список всех свободных автомобилей, их марку, модель, класс, уровень топлива и координаты.

SELECT 
    c.car_id,
    c.plate_number,
    cm.brand,
    cm.model_name,
    cc.class_name,
    c.fuel_level,
    c.latitude,
    c.longitude
FROM carsharing.car c
JOIN carsharing.car_model cm ON c.model_id = cm.model_id
JOIN carsharing.car_class cc ON cm.class_id = cc.class_id
WHERE c.status = 'free'
ORDER BY cc.class_name, c.fuel_level DESC;

--2) Выводим клиентов у которых права истекают в ближайшие 2 года или уже истекли, их имя, фамилию, дату рождения, дату окончания действия прав и номер прав.

SELECT
    c.client_id,
    c.first_name,
    c.last_name,
    c.birth_date,
    dl.expiry_date,
    dl.license_number
FROM carsharing.client c
JOIN carsharing.driver_license dl ON c.client_id = dl.client_id
WHERE dl.expiry_date <= CURRENT_DATE + INTERVAL '2 year'
ORDER BY dl.expiry_date;

--3) Выводим клиентов с неоплаченными штрафами, их имя, фамилию, номер телефона и сумму штрафов.

SELECT
    c.client_id,
    c.first_name,
    c.last_name,
    c.phone,
    SUM(f.amount) AS unpaid_fine_amount
FROM carsharing.client c
JOIN carsharing.booking b ON c.client_id = b.client_id
JOIN carsharing.trip t ON b.booking_id = t.booking_id
JOIN carsharing.fine f ON t.trip_id = f.trip_id
WHERE f.status = 'unpaid'
GROUP BY c.client_id, c.first_name, c.last_name, c.phone
ORDER BY unpaid_fine_amount DESC;

--4) Выводим количество поездок и выручку по каждому классу автомобилей.

SELECT
    cc.class_name,
    COUNT(t.trip_id) AS total_trips,
    SUM(t.total_cost) AS total_amount
FROM carsharing.car_class cc
JOIN carsharing.car_model cm ON cc.class_id = cm.class_id
JOIN carsharing.car c ON cm.model_id = c.model_id
JOIN carsharing.booking b ON c.car_id = b.car_id
JOIN carsharing.trip t ON b.booking_id = t.booking_id
WHERE t.end_time IS NOT NULL
GROUP BY cc.class_name
ORDER BY total_amount DESC;

--5)Выводим расходы на техобслуживание по каждому автомобилю, включая марку, модель, класс, дату окончания обслуживания и стоимость.

SELECT
    c.car_id,
    cm.brand,
    cm.model_name,
    cc.class_name,
    m.end_date,
    m.cost
FROM carsharing.car c
JOIN carsharing.car_model cm ON c.model_id = cm.model_id
JOIN carsharing.car_class cc ON cm.class_id = cc.class_id
JOIN carsharing.maintenance m ON c.car_id = m.car_id
ORDER BY cc.class_name, m.cost DESC;

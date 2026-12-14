-- Завдання 1
select max(days_to_delivery) as max_days_to_delivery from analytics.fct_sales;
-- Максимум днів = 16

-- Завдання 2
-- 2026-01-01 [SELECT 30]
-- 2026-04-01 [SELECT 15]

-- Завдання 3
-- Очікується 365 днів. Журнал [SELECT 365]

-- Завдання 4.2
INSERT INTO raw.payments (payment_id, sale_id, payment_date, amount, payment_kind,
                          customer_id, customer_name, customer_city, showroom, brand, model, loaded_at)
VALUES ('259', '10116', '2026-06-30', '430000', 'balance',
        '2112', 'Богдан Клименко', 'Львів', 'Львів', 'Hyundai', 'Elantra', '2026-07-01 02:00:00+00');
-- Звичайний запуск [MERGE 1]
-- Повна перебудова [SELECT 259]

-- Завдання 5.2
UPDATE raw.sales SET delivery_date = '2026-07-02' WHERE sale_id = '10116';

select sale_id, delivery_date, dbt_valid_from, dbt_valid_to
from analytics_snapshots.sales_snapshot
where sale_id = '10116'
order by dbt_valid_from;
-- Очікуються 2 версії. Порожня delivery_date у першої, із заповненим dbt_valid_to.
-- Фактична кількість версій = 2

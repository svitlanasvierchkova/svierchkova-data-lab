-- Завдання 2.2
-- stg_sales створюється як view.

-- Завдання 3.2
-- dim_car: [SELECT 11] — 11 рядків.

-- Завдання 4
select brand, sum(revenue) as total_revenue
from analytics.brand_monthly_revenue
group by brand
order by total_revenue desc nulls last, brand asc;
-- Найбільша виручка: Škoda.

-- Завдання 5
-- У цій реалізації stg_payments напряму читають dim_car і dim_showroom.
-- Так, fct_sales залежить від stg_payments через dim_car і dim_showroom.

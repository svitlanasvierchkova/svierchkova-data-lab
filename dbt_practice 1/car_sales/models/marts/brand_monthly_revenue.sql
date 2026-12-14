select
    c.brand,
    date_trunc('month', s.sale_date)::date as sales_month,
    count(*) as cars_sold,
    sum(s.sale_price) as revenue
from {{ ref('fct_sales') }} s
join {{ ref('dim_car') }} c on s.car_key = c.car_key
group by 1, 2

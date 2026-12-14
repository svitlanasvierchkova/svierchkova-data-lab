select
    s.sale_id, s.sale_date, s.delivery_date,
    c.car_key, r.showroom_key, s.customer_id,
    s.payment_type, s.sale_price, s.discount
from {{ ref('stg_sales') }} s
left join {{ ref('dim_car') }} c on s.brand = c.brand and s.model = c.model
left join {{ ref('dim_showroom') }} r on s.showroom = r.showroom

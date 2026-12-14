select
    sale_id::integer as sale_id,
    sale_date::date as sale_date,
    nullif(trim(delivery_date), '')::date as delivery_date,
    brand,
    model,
    customer_id::integer as customer_id,
    showroom,
    payment_type,
    sale_price::integer as sale_price,
    nullif(trim(discount), '')::integer as discount
from {{ source('raw', 'sales') }}

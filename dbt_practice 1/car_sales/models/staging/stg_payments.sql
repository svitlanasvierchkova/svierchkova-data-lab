select
    payment_id::integer as payment_id,
    sale_id::integer as sale_id,
    payment_date::date as payment_date,
    amount::integer as amount,
    payment_kind,
    customer_id::integer as customer_id,
    showroom,
    brand,
    model,
    loaded_at
from {{ source('raw', 'payments') }}

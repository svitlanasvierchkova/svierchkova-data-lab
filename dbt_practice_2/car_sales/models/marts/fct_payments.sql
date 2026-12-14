{{ config(materialized='incremental', unique_key='payment_id', incremental_strategy='merge') }}

with payments as (
    select * from {{ ref('stg_payments') }}
    {% if is_incremental() %}
    where loaded_at > (select coalesce(max(loaded_at), '-infinity') from {{ this }})
    {% endif %}
)
select
    p.payment_id, p.sale_id, p.payment_date,
    c.car_key, r.showroom_key, p.customer_id,
    p.payment_kind, p.amount, p.loaded_at
from payments p
left join {{ ref('dim_car') }} c on p.brand = c.brand and p.model = c.model
left join {{ ref('dim_showroom') }} r on p.showroom = r.showroom

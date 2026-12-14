with cars as (
    select brand, model from {{ ref('stg_sales') }}
    union
    select brand, model from {{ ref('stg_payments') }}
)
select row_number() over (order by brand, model) as car_key, brand, model
from cars

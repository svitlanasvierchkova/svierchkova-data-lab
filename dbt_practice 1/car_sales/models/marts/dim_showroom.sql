with locations as (
    select showroom from {{ ref('stg_sales') }}
    union
    select showroom from {{ ref('stg_payments') }}
)
select row_number() over (order by l.showroom) as showroom_key, l.showroom, s.region
from locations l
left join {{ ref('showrooms') }} s on l.showroom = s.showroom

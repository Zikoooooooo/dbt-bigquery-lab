select *
from {{ source("lab3", "customers") }}
qualify row_number() over (partition by customer_id order by updated_at desc) = 1

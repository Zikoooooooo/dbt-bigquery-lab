select *
from {{ source("lab3", "cars") }}
qualify row_number() over (partition by vinNumber_id order by updated_at desc) = 1

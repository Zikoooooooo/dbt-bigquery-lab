select *
from {{ source("lab3", "transactions") }}
qualify row_number() over (partition by transaction_id order by updated_at desc) = 1

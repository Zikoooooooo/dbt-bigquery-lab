select *
from {{ source("lab3", "models") }}
qualify row_number() over (partition by model_id order by updated_at desc) = 1

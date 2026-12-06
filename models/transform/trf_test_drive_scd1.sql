select *
from {{ source("lab3", "test_drive") }}
qualify row_number() over (partition by drive_id order by updated_at desc) = 1

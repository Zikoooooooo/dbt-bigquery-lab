select *
from {{ source("lab3", "employees") }}
qualify row_number() over (partition by employee_id order by updated_at desc) = 1

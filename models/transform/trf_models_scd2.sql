{{
    config(
        materialized = 'table'
    )
}}

-- ekstrakcja daty z timestampu dla kolumny updated_at
with base as (

    select *, 
        CAST(DATE(updated_at) AS DATE) as reference_date
    from {{ source("lab3", "models") }}

),

-- ustalenie ostatniej wersji każdego rekordu dla danego dnia
last_version_per_day as (

    select *
    from base
    qualify row_number() over (partition by model_id, reference_date order by updated_at desc) = 1

),

-- dodanie kolumn valmodel_id_from i valmodel_id_to, typowych dla SCD typu 2
version_bounds as (

    select
        *,
        reference_date,
        reference_date as valid_from,
        lead(reference_date) over (partition by model_id order by reference_date) - 1 as valmodel_id_to
    from last_version_per_day

)

-- dodanie klucza zastępczego (ang. surrogate key) i flagi aktywnej wersji
select
    md5(model_id || reference_date) as test_sk,
    *,
    valmodel_id_from,
    valmodel_id_to,
    case when valmodel_id_to is null then true else false end as is_active
from version_bounds

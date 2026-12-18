select
    immune_id,
    pat_id,
    imm_csn,
    immunzatn_id,
    immune_date,
    immnztn_status_c,
    dose,
    lot,
    site_c,
    route_c
from {{ source('epic','immune') }}

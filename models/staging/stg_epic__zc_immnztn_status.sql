select
    immnztn_status_c,
    name
from {{ source('epic','zc_immnztn_status') }}

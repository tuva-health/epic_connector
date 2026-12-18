select 
    cancel_reason_c,
    name
from {{ source('epic','zc_cancel_reason') }}
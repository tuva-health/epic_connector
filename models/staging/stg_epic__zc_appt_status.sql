select 
    appt_status_c,
    name
from {{ source('epic','zc_appt_status') }}
select
    immunzatn_id,
    name
from {{ source('epic','clarity_immunzatn') }}

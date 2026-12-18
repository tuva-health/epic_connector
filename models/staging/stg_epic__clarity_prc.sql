select 
    prc_id, -- internal id for the visit type
    prc_name -- name of the visit type
from {{ source('epic','clarity_prc') }}
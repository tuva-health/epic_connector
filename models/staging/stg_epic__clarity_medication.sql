select 
    medication_id,
    name,
    strength
from {{ source('epic','clarity_medication') }}
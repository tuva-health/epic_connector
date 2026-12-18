select 
    result_flag_c,
    name
from {{ source('epic','zc_result_flag') }}
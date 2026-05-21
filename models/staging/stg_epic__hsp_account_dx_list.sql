select
    hsp_account_id,
    line, -- indicates the priority of the diagnosis on the hospital account. 1 = primary, 2 = secondary, etc.
    dx_id
from {{ source('epic','hsp_account_dx_list') }}

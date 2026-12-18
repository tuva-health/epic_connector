select 
    pat_enc_csn_id,
    pat_id,
    enc_type_c,
    contact_date,
    visit_prov_id,
    primary_loc_id,
    hsp_account_id,
    appt_status_c,
    appt_time,
    appt_length,
    appt_prc_id,
    cancel_reason_c
from {{ source('epic','pat_enc') }}
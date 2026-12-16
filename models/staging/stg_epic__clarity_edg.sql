select 
    dx_id, -- internal id for the diagnosis
    dx_name, -- internal name of the diagnosis
    record_type_c, -- 1 = term, 2 = code, 3 = both code and term
    ref_bill_code, -- code used for billing
    ref_bill_code_set_c, -- the set of the bill code (icd version)
    -- Blank codes become null so the ICD-10 to ICD-9 fallback downstream still works.
    nullif({{ the_tuva_project.trim('icd9_code') }}, '') as icd9_code,
    nullif({{ the_tuva_project.trim('icd10_code') }}, '') as icd10_code
from {{ source('epic','clarity_edg') }} edg
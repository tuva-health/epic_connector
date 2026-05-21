
-- Might consider switching the main table to be HSP_ACCOUNT as that provides a more consistent set of data with what is
-- derived from claims. As it is, you'd need to worry about duplicates in the billing fields if treating this the same as claims-based encounters.
--
-- Columns still cast to NULL are blocked on sources that are not in the current Clarity extract:
--   * ms/apr/drg_* require a DRG history table (e.g. hsp_acct_drg_hx) joined to clarity_drg and zc_drg_type.
--   * admit_source_description, admit_type_description, discharge_disposition_description require zc_adm_source,
--     zc_adm_type, and zc_pat_status (or the local equivalents) to be added to _sources.yml.
--   * paid/allowed/charge_amount require a hospital billing summary table.

select 
    cast(enc.pat_enc_csn_id as {{ dbt.type_string() }}) AS encounter_id,
    cast(enc.pat_id as {{ dbt.type_string() }}) AS person_id,
    cast(enc.pat_id as {{ dbt.type_string() }}) AS patient_id,
    cast(enc.enc_type_c as {{ dbt.type_string() }}) AS encounter_type,
    cast(coalesce(hsp.adm_date_time, enc.contact_date) as date) as encounter_start_date,
    cast(hsp.disch_date_time as date) as encounter_end_date, 
    cast({{ dbt.datediff('hsp.adm_date_time', 'hsp.disch_date_time', 'day') }} as {{ dbt.type_numeric() }}) as length_of_stay,
    cast(hsp.admission_source_c as {{ dbt.type_string() }}) as admit_source_code,
    cast(null as {{ dbt.type_string() }}) as admit_source_description,
    cast(hsp.admission_type_c as {{ dbt.type_string() }}) as admit_type_code,
    cast(null as {{ dbt.type_string() }}) as admit_type_description,
    cast(hsp.patient_status_c as {{ dbt.type_string() }}) as discharge_disposition_code,
    cast(null as {{ dbt.type_string() }}) as discharge_disposition_description,
    cast(enc.visit_prov_id as {{ dbt.type_string() }}) as attending_provider_id,
    cast(ser.prov_name as {{ dbt.type_string() }}) as attending_provider_name,
    cast(enc.primary_loc_id as {{ dbt.type_string() }}) as facility_id,
    cast(loc.loc_name as {{ dbt.type_string() }}) as facility_name,
    cast(case when dx.icd10_code is not null then 'icd-10-cm' else 'icd-9-cm' end as {{ dbt.type_string() }}) as primary_diagnosis_code_type,
    cast(coalesce(dx.icd10_code, dx.icd9_code) as {{ dbt.type_string() }}) as primary_diagnosis_code,
    cast(dx.dx_name as {{ dbt.type_string() }}) as primary_diagnosis_description,
    cast(null as {{ dbt.type_string() }}) as ms_drg_code,
    cast(null as {{ dbt.type_string() }}) as ms_drg_description,
    cast(null as {{ dbt.type_string() }}) as apr_drg_code,
    cast(null as {{ dbt.type_string() }}) as apr_drg_description,
    cast(null as {{ dbt.type_numeric() }}) as paid_amount,
    cast(null as {{ dbt.type_numeric() }}) as allowed_amount,
    cast(null as {{ dbt.type_numeric() }}) as charge_amount,
    cast('epic' as {{ dbt.type_string() }}) as data_source,
    cast(null as {{ dbt.type_string() }}) as file_name,
    cast(null as {{ dbt.type_timestamp() }}) as ingest_datetime
from {{ ref('stg_epic__pat_enc') }} as enc
    left outer join {{ ref('stg_epic__clarity_ser') }} as ser 
    on enc.visit_prov_id = ser.prov_id
    left outer join {{ ref('stg_epic__clarity_loc') }} as loc 
    on enc.primary_loc_id = loc.loc_id
    left outer join {{ ref('stg_epic__pat_enc_hsp') }} as enc_hsp 
    on enc.pat_enc_csn_id = enc_hsp.pat_enc_csn_id
    left outer join {{ ref('stg_epic__hsp_account') }} as hsp
    on enc_hsp.hsp_account_id = hsp.hsp_account_id
    left outer join {{ ref('stg_epic__hsp_account_dx_list') }} as dxl
    on enc_hsp.hsp_account_id = dxl.hsp_account_id
    and dxl.line = 1
    left outer join {{ ref('stg_epic__clarity_edg') }} as dx
    on dxl.dx_id = dx.dx_id
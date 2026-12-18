-- Appointments from PAT_ENC, one row per patient encounter that has an appointment status.
-- PAT_ENC is used instead of PAT_ENC_APPT, which has one row per provider on the appointment and repeats joint appointments.
-- A row counts as an appointment when APPT_STATUS_C is not null. Organizations can narrow this further by ENC_TYPE_C if needed.
-- Encounter ids are the PAT_ENC contact serial numbers, so encounter_id equals appointment_id and links to the encounter model.
-- end_datetime is start_datetime plus APPT_LENGTH minutes, and is null when either value is null.
-- location_id is PRIMARY_LOC_ID, which matches CLARITY_LOC.LOC_ID in the location model. DEPARTMENT_ID is an alternative for sites that key locations by department.
-- type and status keep the Epic source text: the visit type name and the site's ZC_APPT_STATUS name. Core 1.0 does not check them against a vocabulary.
-- reason is null: it would come from PAT_ENC_RSN_VISIT and its reason-for-visit master table, whose name is not verified in public Epic documentation.
-- cancellation_reason is the ZC_CANCEL_REASON name, only when the status name contains 'cancel' (matches 'Canceled' and 'Cancelled').
-- Category codes are cast to string on both sides of each lookup join, because some sites store them as numbers.

with appointments as (
    select *
    from {{ ref('stg_epic__pat_enc') }}
    where appt_status_c is not null
)

select
    cast(pe.pat_enc_csn_id as {{ dbt.type_string() }}) as appointment_id,
    cast(pe.pat_id as {{ dbt.type_string() }}) as person_id,
    cast(pe.pat_id as {{ dbt.type_string() }}) as patient_id,
    cast(pe.pat_enc_csn_id as {{ dbt.type_string() }}) as encounter_id,
    cast(pe.appt_time as {{ dbt.type_timestamp() }}) as start_datetime,
    cast(
        case
            when pe.appt_time is not null and pe.appt_length is not null
                then {{ dbt.dateadd('minute', 'cast(pe.appt_length as ' ~ dbt.type_int() ~ ')', 'cast(pe.appt_time as ' ~ dbt.type_timestamp() ~ ')') }}
        end
    as {{ dbt.type_timestamp() }}) as end_datetime,
    cast(pe.appt_length as {{ dbt.type_int() }}) as duration,
    cast(pe.primary_loc_id as {{ dbt.type_string() }}) as location_id,
    cast(pe.visit_prov_id as {{ dbt.type_string() }}) as practitioner_id,
    cast(prc.prc_name as {{ dbt.type_string() }}) as type,
    cast(zas.name as {{ dbt.type_string() }}) as status,
    cast(null as {{ dbt.type_string() }}) as reason,
    cast(
        case
            when lower({{ the_tuva_project.trim('cast(zas.name as ' ~ dbt.type_string() ~ ')') }}) like '%cancel%'
                then zcr.name
        end
    as {{ dbt.type_string() }}) as cancellation_reason,
    cast(null as {{ dbt.type_timestamp() }}) as ingest_datetime,
    cast('epic' as {{ dbt.type_string() }}) as data_source
from appointments as pe
    left outer join {{ ref('stg_epic__clarity_prc') }} as prc
    on cast(pe.appt_prc_id as {{ dbt.type_string() }}) = cast(prc.prc_id as {{ dbt.type_string() }})
    left outer join {{ ref('stg_epic__zc_appt_status') }} as zas
    on cast(pe.appt_status_c as {{ dbt.type_string() }}) = cast(zas.appt_status_c as {{ dbt.type_string() }})
    left outer join {{ ref('stg_epic__zc_cancel_reason') }} as zcr
    on cast(pe.cancel_reason_c as {{ dbt.type_string() }}) = cast(zcr.cancel_reason_c as {{ dbt.type_string() }})

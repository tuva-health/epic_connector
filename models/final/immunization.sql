-- Immunization administrations from IMMUNE, one row per IMMUNE_ID.
--
-- source_code is the Epic immunization id (IMMUNE.IMMUNZATN_ID), not CVX. No CVX column is documented
-- in the public Epic EHI export for IMMUNE or CLARITY_IMMUNZATN, so source_code_type is 'epic_immunzatn_id'.
-- Core only checks source_code against CVX terminology when source_code_type is 'cvx'.

select
    cast(imm.immune_id as {{ dbt.type_string() }}) as immunization_id,
    cast(imm.pat_id as {{ dbt.type_string() }}) as person_id,
    cast(imm.pat_id as {{ dbt.type_string() }}) as patient_id,
    -- Null for historical or otherwise unlinked immunizations.
    cast(imm.imm_csn as {{ dbt.type_string() }}) as encounter_id,
    cast(case
        when imm.immunzatn_id is not null then 'epic_immunzatn_id'
    end as {{ dbt.type_string() }}) as source_code_type,
    cast(imm.immunzatn_id as {{ dbt.type_string() }}) as source_code,
    cast(ci.name as {{ dbt.type_string() }}) as source_description,
    -- Map the standard ZC_IMMNZTN_STATUS names to FHIR immunization status codes.
    -- Sites with custom status names can extend this case expression; unmatched names become null.
    cast(case lower({{ the_tuva_project.trim('zis.name') }})
        when 'given' then 'completed'
        when 'deferred' then 'not-done'
        when 'refused' then 'not-done'
        when 'incomplete' then 'not-done'
        when 'partially administered' then 'not-done'
        when 'deleted' then 'entered-in-error'
        when 'invalid' then 'entered-in-error'
    end as {{ dbt.type_string() }}) as status,
    -- Left null: the lookup table for IMMUNE.DEFER_REASON_C is not verified, and its values
    -- (for example Patient Refused, Contraindication) are not ActReason or SNOMED codes.
    cast(null as {{ dbt.type_string() }}) as status_reason,
    cast(imm.immune_date as date) as occurrence_date,
    cast(imm.dose as {{ dbt.type_string() }}) as source_dose,
    cast(imm.lot as {{ dbt.type_string() }}) as lot_number,
    cast(zs.title as {{ dbt.type_string() }}) as body_site,
    cast(zr.name as {{ dbt.type_string() }}) as route,
    -- Primary location of the linked encounter, which matches the location model's key (CLARITY_LOC.LOC_ID).
    cast(pe.primary_loc_id as {{ dbt.type_string() }}) as location_id,
    -- Left null: IMMUNE.GIVEN_BY_USER_ID is a user id (CLARITY_EMP), not a provider id (CLARITY_SER).
    cast(null as {{ dbt.type_string() }}) as practitioner_id,
    cast(null as {{ dbt.type_timestamp() }}) as ingest_datetime,
    cast('epic' as {{ dbt.type_string() }}) as data_source
from {{ ref('stg_epic__immune') }} as imm
    left outer join {{ ref('stg_epic__clarity_immunzatn') }} as ci
    on imm.immunzatn_id = ci.immunzatn_id
    left outer join {{ ref('stg_epic__zc_immnztn_status') }} as zis
    on imm.immnztn_status_c = zis.immnztn_status_c
    left outer join {{ ref('stg_epic__zc_route') }} as zr
    on imm.route_c = zr.route_c
    left outer join {{ ref('stg_epic__zc_site') }} as zs
    on imm.site_c = zs.site_c
    left outer join {{ ref('stg_epic__pat_enc') }} as pe
    on imm.imm_csn = pe.pat_enc_csn_id

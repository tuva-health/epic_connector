-- Typed empty placeholder. Tuva Core 1.0 requires immunization when clinical_enabled.
-- No Epic immunization source is mapped. Structural DQ table_populated fails on this model.

select
    cast(null as {{ dbt.type_string() }}) as immunization_id,
    cast(null as {{ dbt.type_string() }}) as person_id,
    cast(null as {{ dbt.type_string() }}) as patient_id,
    cast(null as {{ dbt.type_string() }}) as encounter_id,
    cast(null as {{ dbt.type_string() }}) as source_code_type,
    cast(null as {{ dbt.type_string() }}) as source_code,
    cast(null as {{ dbt.type_string() }}) as source_description,
    cast(null as {{ dbt.type_string() }}) as status,
    cast(null as {{ dbt.type_string() }}) as status_reason,
    cast(null as date) as occurrence_date,
    cast(null as {{ dbt.type_string() }}) as source_dose,
    cast(null as {{ dbt.type_string() }}) as lot_number,
    cast(null as {{ dbt.type_string() }}) as body_site,
    cast(null as {{ dbt.type_string() }}) as route,
    cast(null as {{ dbt.type_string() }}) as location_id,
    cast(null as {{ dbt.type_string() }}) as practitioner_id,
    cast(null as {{ dbt.type_timestamp() }}) as ingest_datetime,
    cast(null as {{ dbt.type_string() }}) as data_source
from (select 1 as _dummy) as _empty
where 1 = 0

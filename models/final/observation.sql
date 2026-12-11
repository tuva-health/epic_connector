-- Typed empty placeholder. Flowsheet data is the usual Epic source and is not mapped.
-- Tuva Core 1.0 requires observation when clinical_enabled.
-- Structural DQ table_populated fails on this model.

select
    cast(null as {{ dbt.type_string() }}) as observation_id,
    cast(null as {{ dbt.type_string() }}) as person_id,
    cast(null as {{ dbt.type_string() }}) as patient_id,
    cast(null as {{ dbt.type_string() }}) as encounter_id,
    cast(null as {{ dbt.type_string() }}) as panel_id,
    cast(null as date) as observation_date,
    cast(null as {{ dbt.type_string() }}) as observation_type,
    cast(null as {{ dbt.type_string() }}) as source_code_type,
    cast(null as {{ dbt.type_string() }}) as source_code,
    cast(null as {{ dbt.type_string() }}) as source_description,
    cast(null as {{ dbt.type_string() }}) as result,
    cast(null as {{ dbt.type_string() }}) as source_units,
    cast(null as {{ dbt.type_string() }}) as normalized_units,
    cast(null as {{ dbt.type_string() }}) as source_reference_range_low,
    cast(null as {{ dbt.type_string() }}) as source_reference_range_high,
    cast(null as {{ dbt.type_string() }}) as normalized_reference_range_low,
    cast(null as {{ dbt.type_string() }}) as normalized_reference_range_high,
    cast(null as {{ dbt.type_timestamp() }}) as ingest_datetime,
    cast(null as {{ dbt.type_string() }}) as data_source,
    cast(null as {{ dbt.type_string() }}) as file_name
from (select 1 as _dummy) as _empty
where 1 = 0

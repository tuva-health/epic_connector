-- Typed empty placeholder. Tuva Core 1.0 requires appointment when clinical_enabled.
-- No Epic scheduling source is mapped. Structural DQ table_populated fails on this model.

select
    cast(null as {{ dbt.type_string() }}) as appointment_id,
    cast(null as {{ dbt.type_string() }}) as person_id,
    cast(null as {{ dbt.type_string() }}) as patient_id,
    cast(null as {{ dbt.type_string() }}) as encounter_id,
    cast(null as {{ dbt.type_timestamp() }}) as start_datetime,
    cast(null as {{ dbt.type_timestamp() }}) as end_datetime,
    cast(null as {{ dbt.type_int() }}) as duration,
    cast(null as {{ dbt.type_string() }}) as location_id,
    cast(null as {{ dbt.type_string() }}) as practitioner_id,
    cast(null as {{ dbt.type_string() }}) as type,
    cast(null as {{ dbt.type_string() }}) as status,
    cast(null as {{ dbt.type_string() }}) as reason,
    cast(null as {{ dbt.type_string() }}) as cancellation_reason,
    cast(null as {{ dbt.type_timestamp() }}) as ingest_datetime,
    cast(null as {{ dbt.type_string() }}) as data_source
from (select 1 as _dummy) as _empty
where 1 = 0

-- Data can come from various places depending on what you need.
-- The most common place to get this type of data is in flowsheets.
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
    cast('epic' as {{ dbt.type_string() }}) as data_source,
    cast(null as {{ dbt.type_string() }}) as file_name,
    cast(null as {{ dbt.type_timestamp() }}) as ingest_datetime
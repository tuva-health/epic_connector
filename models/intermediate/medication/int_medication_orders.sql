-- This will provide all medication orders.
-- To get administrations, you'll want to bring in the mar_admin_info table. 
-- To get immunizations, you'll want to bring in the immune table.

-- ORDER_MED.QUANTITY is free text (for example '1 vial'). Cast it only when the trimmed value is a plain decimal number, else null.
{%- set quantity_text = the_tuva_project.trim('cast(om.quantity as ' ~ dbt.type_string() ~ ')') %}
select 
    cast(om.order_med_id as {{ dbt.type_string() }}) as medication_id,
    cast(om.pat_id as {{ dbt.type_string() }}) as person_id,
    cast(om.pat_id as {{ dbt.type_string() }}) as patient_id,
    cast(om.pat_enc_csn_id as {{ dbt.type_string() }}) as encounter_id,
    cast(null as date) as dispensing_date,
    cast(om.order_inst as date) as prescribing_date,
    cast('epic.medication_id' as {{ dbt.type_string() }}) as source_code_type,
    cast(om_info.medication_id as {{ dbt.type_string() }}) as source_code,
    cast(med.name as {{ dbt.type_string() }}) as source_description,
    cast(null as {{ dbt.type_string() }}) as ndc_code,
    cast(null as {{ dbt.type_string() }}) as rxnorm_code,
    cast(null as {{ dbt.type_string() }}) as atc_code,
    cast(zc_admin_route.name as {{ dbt.type_string() }}) as route,
    cast(med.strength as {{ dbt.type_string() }}) as strength,
    cast(case
        when {{ the_tuva_project.is_numeric_string(quantity_text) }} then {{ quantity_text }}
    end as {{ dbt.type_numeric() }}) as quantity,
    cast(null as {{ dbt.type_string() }}) as quantity_unit,
    cast(null as {{ dbt.type_numeric() }}) as days_supply,
    cast(om.authrzing_prov_id as {{ dbt.type_string() }}) as practitioner_id,
    cast('epic' as {{ dbt.type_string() }}) as data_source,
    cast(null as {{ dbt.type_string() }}) as file_name,
    cast(null as {{ dbt.type_timestamp() }}) as ingest_datetime
from {{ ref('stg_epic__order_med') }} as om
    inner join {{ ref('stg_epic__order_medinfo') }} as om_info
    on om.order_med_id = om_info.order_med_id
    inner join {{ ref('stg_epic__clarity_medication') }} as med
    on om_info.medication_id = med.medication_id
    left outer join {{ ref('stg_epic__zc_admin_route') }} as zc_admin_route
    -- Route as ordered (ORDER_MED.MED_ROUTE_C), falling back to the medication record's default route when the order route is null or blank.
    on {{ the_tuva_project.trim('cast(zc_admin_route.route_c as ' ~ dbt.type_string() ~ ')') }} = coalesce(
        nullif({{ the_tuva_project.trim('cast(om.med_route_c as ' ~ dbt.type_string() ~ ')') }}, ''),
        nullif({{ the_tuva_project.trim('cast(med.route_c as ' ~ dbt.type_string() ~ ')') }}, '')
    )
-- Exclude pending orders as these are not done yet. A null flag is not pending, so keep those rows.
where (om.is_pending_ord_yn is null or om.is_pending_ord_yn <> 'Y')
    -- Exclude Canceled. Check if there are other org-specific values you'd want to exclude.
    and (om.order_status_c is null or om.order_status_c <> 4)
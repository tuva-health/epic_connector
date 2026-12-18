# Tuva Epic Connector

A dbt package that maps Epic Clarity tables to the Tuva Core v1.0.0 Input Layer. It covers clinical data only: `clinical_enabled` is true and `claims_enabled` is false. Final models are tagged `input_layer`, and Tuva Core reads them through its `input_layer__*` wrappers.

## Setup and usage

Requirements:

- dbt `>=1.10.5,<3.0.0`
- Tuva Core `v1.0.0`, installed from git by `packages.yml` (with dbt_utils `>=1.3.2,<2.0.0`)
- Epic Clarity tables loaded in your warehouse, with the table names listed in [Scope](#scope)

1. Point the connector at your Clarity tables. The `epic` source uses two project vars, set in `dbt_project.yml` or on the command line:

   | Var | Default | Meaning |
   | --- | --- | --- |
   | `input_database` | `tuva_demo` | Database that holds the Clarity tables |
   | `input_schema` | `epic` | Schema that holds the Clarity tables |

2. Install packages and build:

   ```bash
   dbt deps
   dbt build
   ```

   To build only the connector mappings and Core's Input Layer wrappers, run `dbt build --select tag:input_layer`.

3. Optionally, build Core's Structural and Logical Data Quality models with `dbt build --vars '{data_quality_enabled: true}'`. They are off by default.

The connector writes staging models as ephemeral models, intermediate models as views in `epic_intermediate`, and final models as tables in `epic_final`.

Other project settings:

- `require-dbt-version` is `>=1.10.5,<3.0.0`.
- The `require_ref_searches_node_package_before_root` flag is set, as Tuva Core 1.0 requires.
- `data_source` is the constant `'epic'` on every populated table. `file_name` and `ingest_datetime` are null.

## Scope

| Tuva input table | Clarity source tables | Status |
| --- | --- | --- |
| patient | PATIENT, PATIENT_RACE, ZC_SEX, ZC_PATIENT_RACE, ZC_STATE, ZC_COUNTY | Mapped. `middle_name`, `name_suffix`, `ethnicity`, `email`, latitude and longitude are null. |
| encounter | PAT_ENC, PAT_ENC_HSP, HSP_ACCOUNT, CLARITY_SER, CLARITY_LOC | Partial. `encounter_type`, admit and discharge codes are raw Epic values. `facility_npi`, primary diagnosis, DRG and amounts are null. |
| condition | PAT_ENC_DX, PROBLEM_LIST, CLARITY_EDG, PAT_ENC | Mapped from encounter diagnoses and the problem list. |
| procedure | HSP_ACCOUNT_CPT_CODES, HSP_ACCOUNT_PX_LIST, HSP_ACCOUNT | Partial. Built from hospital account procedure lines only. ICD procedure `source_code` is an Epic id, not the procedure code. |
| lab_result | ORDER_RESULTS, ORDER_PROC, ORDER_PROC_2, CLARITY_EAP, ZC_RESULT_FLAG | Partial. ORDER_RESULTS is not filtered to lab orders, and component descriptions are null. |
| medication | ORDER_MED, ORDER_MEDINFO, CLARITY_MEDICATION, ZC_ADMIN_ROUTE | Partial. Medication orders only. Pending and canceled orders are excluded. NDC, RxNorm and ATC codes are null. |
| location | CLARITY_LOC | Partial. `location_id` and `name` only. NPI, type, organization and address are null. |
| practitioner | CLARITY_SER, CLARITY_SER_SPEC, ZC_SPECIALTY | Partial. NPI is null. Names are split from `PROV_NAME`. |
| appointment | none | Typed-empty. |
| immunization | IMMUNE, CLARITY_IMMUNZATN, ZC_IMMNZTN_STATUS, ZC_ROUTE, ZC_SITE, PAT_ENC | Partial. `source_code` is the Epic immunization id, not CVX. `status_reason` and `practitioner_id` are null. |
| observation | none | Typed-empty. |

Core 1.0 requires appointment, immunization and observation when `clinical_enabled` is true. Appointment and observation are created with the 1.0 columns and types and zero rows.

## Caveats and known limitations

### Clarity access and documentation

- Clarity is licensed and configured by each Epic customer. Which tables and columns a site has, and how they are named, can differ by Epic version and site build. Check the staging models against your own Clarity schema before relying on the output.
- Epic's Clarity data dictionary and per-table specifications require an Epic UserWeb or open.epic sign-in. The mappings here were written from the public open.epic EHI export table documentation and have not been checked against a real Clarity extract.
- Epic category lists (`ZC_*` tables and `*_c` columns) are defined per site, so category numbers and names can differ between organizations.

### Site-specific values that are not crosswalked

These columns carry raw Epic category values or names. They are not mapped to Tuva or UB-04 terminology, so Core's Logical Data Quality flags them where it checks terminology. Each site needs its own crosswalk.

| Column | Value as mapped |
| --- | --- |
| `encounter.encounter_type` | Raw `PAT_ENC.ENC_TYPE_C` number. Core expects a lowercase Tuva encounter type. |
| `encounter.admit_source_code`, `admit_type_code`, `discharge_disposition_code` | Raw HSP_ACCOUNT category numbers, not UB-04 codes. |
| `patient.race` | The site's `ZC_PATIENT_RACE` name, from the patient's first race line. It matches Tuva's race terminology only if the site uses the standard names. |
| `condition.status` (problem list) | Raw `PROBLEM_LIST.PROBLEM_STATUS_C` number. |
| `lab_result.status`, `lab_result.specimen` | Raw Epic category numbers. |
| `lab_result.source_abnormal_code` | The site's `ZC_RESULT_FLAG` name for `ORDER_RESULTS.RESULT_FLAG_C` (for example High, Low, Abnormal). Null when the result has no flag. `normalized_abnormal_code` is null. |

`patient.sex` is the exception: it is mapped to lowercase `male` or `female`, and any other or missing value becomes `unknown`.

### Why Clarity and not Epic's FHIR APIs

This connector reads Clarity rather than Epic's FHIR or Bulk FHIR APIs. Epic's Bulk FHIR documentation describes limits that make Bulk FHIR a poor fit for loading a full warehouse:

- Epic supports only the Group export operation, so each export covers a group the organization has defined.
- Epic does not support `_since` or other bulk data operations, so there is no incremental export.
- Epic recommends keeping the cohort around 1,000 patients or fewer, and lists "data synchronization with data warehouses or other databases", "periodic loads of large amounts of clinical data" and "incremental data loads" as poor use cases for bulk data.
- Export files can be downloaded for fourteen days, after which they are deleted.
- Each organization has to authorize the client and the patient groups it may export.

If you have Epic FHIR data, flatten it with Tuva's [FHIR_inferno](https://github.com/tuva-health/FHIR_inferno) and map it with a FHIR connector instead. FHIR_inferno does not ship an Epic-specific configuration today.

### Data gaps

- **appointment, observation** are typed-empty, so Structural Data Quality `table_populated` fails on both. Candidate Clarity sources are PAT_ENC_APPT (appointments) and IP_FLWSHT_MEAS (flowsheet measurements). Neither is a source in this project.
- **Immunization** comes from `IMMUNE`, one row per `IMMUNE_ID`.
  - `source_code` is `IMMUNE.IMMUNZATN_ID`, the Epic immunization id, and `source_code_type` is `epic_immunzatn_id`. No CVX column is documented for IMMUNE or CLARITY_IMMUNZATN in Epic's public EHI export, so CVX is not mapped. `source_description` is `CLARITY_IMMUNZATN.NAME`. Both code fields are null when the row has no immunization id.
  - `status` is the `ZC_IMMNZTN_STATUS` name for `IMMUNE.IMMNZTN_STATUS_C`, mapped to FHIR codes: Given to `completed`; Deferred, Refused, Incomplete and Partially Administered to `not-done`; Deleted and Invalid to `entered-in-error`. Any other or missing name, including a site's custom status name, becomes null. Sites with custom `ZC_IMMNZTN_STATUS` names can extend the case expression in `models/final/immunization.sql`. Deleted and Invalid rows are kept as `entered-in-error` rather than dropped.
  - `status_reason` is null. The lookup table for `IMMUNE.DEFER_REASON_C` is not verified, and its values (for example Patient Refused, Contraindication) are not the ActReason or SNOMED codes Core checks.
  - `practitioner_id` is null. `IMMUNE.GIVEN_BY_USER_ID` is a user id (`CLARITY_EMP`), not a provider id (`CLARITY_SER`).
  - `location_id` is `PAT_ENC.PRIMARY_LOC_ID` of the encounter linked by `IMMUNE.IMM_CSN`, which matches the `location` model's key. It is null when the immunization has no encounter, such as many historical immunizations, or the encounter has no primary location.
  - `route` is `ZC_ROUTE.NAME` and `body_site` is `ZC_SITE.TITLE`. Some public Epic queries read `ZC_ROUTE.TITLE` instead of `NAME`; check the column name against your Clarity schema. `source_dose` is `IMMUNE.DOSE`, the free-text dose, without a unit.
- **`encounter.facility_npi`** is null. `PAT_ENC.PRIMARY_LOC_ID` is an Epic location id, not an NPI, and CLARITY_LOC is used only for `facility_name`.
- **Primary diagnosis and DRG** on encounter are null. HSP_ACCOUNT_DX_LIST is declared as a source but not used, and HSP_ACCOUNT_DRG_LIST is not a source.
- **ICD procedure `source_code`** holds `HSP_ACCOUNT_PX_LIST.FINAL_ICD_PX_ID`, an Epic procedure id, not the ICD-10-PCS code. The code is in CL_ICD_PX, which is not a source here. All ICD procedures are labeled `icd-10-pcs`.
- **CPT procedures** are labeled `code_system = 'hcpcs'`, because Core 1.0 has no separate CPT value. Core's HCPCS terminology is Level II, so CPT codes may not get a normalized code.
- **Procedures** come from hospital account lines only. Professional or outpatient procedures recorded elsewhere in Epic are not included.
- **`encounter.encounter_end_date`** comes from the hospital account discharge time, so it is null for encounters without a hospital account, such as most outpatient visits.
- **Practitioner names** are split from `CLARITY_SER.PROV_NAME` on spaces, taking the first word as the first name and the last word as the last name. This assumes a "FIRST LAST" format. If a site stores "LAST, FIRST", the names will be wrong.
- **Diagnosis codes** come from `CLARITY_EDG.ICD10_CODE`, falling back to `ICD9_CODE`. Both are trimmed, and a blank code is treated as missing. If a site's EDG stores more than one code in these columns, the combined value is passed through as is.
- **`lab_result.accession_number`** is the order id (`ORDER_PROC_ID`), which groups the components of one order. It is not a specimen accession number.
- **Lab results** are not filtered to lab orders, so ORDER_RESULTS rows for other order types are included. `source_order_code` is the Epic procedure code (`epic.proc_code`), and `source_component_code` is the Epic component id (`epic.component_id`). Neither is LOINC.
- **Medication** `source_code` is the Epic medication id (`epic.medication_id`). `dispensing_date`, `quantity_unit` and `days_supply` are null. `ORDER_MED.QUANTITY` is free text, so `quantity` is null unless the trimmed value is a plain decimal number (for example `2.5`, not `1 vial`). `route` is the route on the order (`ORDER_MED.MED_ROUTE_C`), or the medication record's default route (`CLARITY_MEDICATION.ROUTE_C`) when the order has none or is blank. Both are named through `ZC_ADMIN_ROUTE`, and `route` is null when neither is set.
- **Location and practitioner NPI** are null.

### Validation status

The branch was built on DuckDB only, with empty stub tables and a small set of synthetic Epic rows. Snowflake, BigQuery, Redshift, Databricks/Spark and Postgres/Fabric were not run. The SQL uses dbt cross-database macros (`dbt.type_*`, `dbt.concat`, `dbt.split_part`), but it has not been executed on those warehouses. No real Clarity extract was used, so code values, category lists and name formats were not checked against Epic data.

## Contributing and links

- [Tuva connector guide](https://thetuvaproject.com/guides/building-a-connector)
- [Tuva connector template](https://github.com/tuva-health/connector_template)
- [Tuva Core input layer contracts](https://github.com/tuva-health/tuva-core/tree/v1.0.0/models/input_layer)

Licensed under the Apache License 2.0.

select
    site_c,
    title
from {{ source('epic','zc_site') }}

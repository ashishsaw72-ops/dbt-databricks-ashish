-- Run once in the Databricks SQL editor as a metastore admin (needs Unity Catalog).
-- First create these in the Databricks settings, since SQL cannot:
--   1. Group dbt_developers, containing your dbt developers.
--   2. Service principals dbt_ci and dbt_prod, each with its own OAuth secret.
--   3. "Can use" permission on the SQL warehouse for all three.
-- Then replace <CI_APPLICATION_ID> and <PROD_APPLICATION_ID> with the principals' application IDs.

-- If this fails asking for a storage location, add: managed location '<cloud storage path>'
create catalog if not exists analytics_dev;
create catalog if not exists analytics_prod;

-- Developers and CI write to dev only
grant use catalog, create schema on catalog analytics_dev to `dbt_developers`;
grant use catalog, create schema on catalog analytics_dev to `<CI_APPLICATION_ID>`;

-- Only the deploy workflow writes to prod
grant use catalog, create schema on catalog analytics_prod to `<PROD_APPLICATION_ID>`;

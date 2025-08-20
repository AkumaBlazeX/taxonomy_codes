CREATE OR REPLACE PROCEDURE taxonomy.txvw_codebook_date_validation_procedure()
LANGUAGE plpgsql
AS $$
BEGIN
  DROP TABLE IF EXISTS taxonomy.codebook_date_validation;

  --------------------------------------------------------------------------------------------------------------------------------------------------------------------

  CREATE TABLE taxonomy.codebook_date_validation
  AS
  SELECT field_category, 
         field_code, 
         MIN(date_added) AS date_added, 
         MAX(CASE WHEN date_retired IS NULL THEN CURRENT_DATE+1 ELSE date_retired END) AS date_retired
  FROM taxonomy.field_value_code_details_2024
  GROUP BY 1,2;

  ----------------------------------------------------------------------------------------------------------------------------------------------------------

  GRANT ALL ON taxonomy.codebook_date_validation TO PUBLIC;
END;
$$;

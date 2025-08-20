CREATE OR REPLACE PROCEDURE taxonomy.txvw_planner_buyer_procedure()
LANGUAGE plpgsql
AS $$
BEGIN
  DROP TABLE IF EXISTS taxonomy.prisma_social_pb_plc_t1;
  DROP TABLE IF EXISTS taxonomy.prisma_search_pb_plc_t1;
  DROP TABLE IF EXISTS taxonomy.prisma_display_pb_camp_t1;
  DROP TABLE IF EXISTS taxonomy.prisma_display_pb_plc_t1;
  DROP TABLE IF EXISTS taxonomy.prisma_display_pb_pkg_t1;
  DROP TABLE IF EXISTS taxonomy.prisma_social_pb_camp_t1;
  DROP TABLE IF EXISTS taxonomy.prisma_search_pb_camp_t1;

  -----------------------------------------------------------------------------------------------------------------------------------------------------

  CREATE TABLE taxonomy.prisma_social_pb_plc_t1
  AS
  SELECT BTRIM(placement_name) AS placement_name, 
         LISTAGG(DISTINCT (CASE WHEN BTRIM(placement_user) = 'Manuela Mart�nez Romero(MAMAXZ)' 
                           OR BTRIM(placement_user) = 'Manuela Mart????nez Romero(MAMAXZ)'
                      THEN 'Manuela Mart nez Romero(MAMAXZ)' 
                      ELSE BTRIM(placement_user) END), ', ') 
         WITHIN GROUP(ORDER BY BTRIM(placement_user)) AS planner_buyer
  FROM data_source.prisma_latest
  WHERE media = 'L'
  GROUP BY BTRIM(placement_name);  

  --------------------------------------------------------------------------------------------------------------------------------------------------------------------

  CREATE TABLE taxonomy.prisma_search_pb_plc_t1
  AS 
  SELECT BTRIM(placement_name) AS placement_name, 
         LISTAGG(DISTINCT (CASE WHEN BTRIM(placement_user) = 'Manuela Mart�nez Romero(MAMAXZ)' 
                           OR BTRIM(placement_user) = 'Manuela Mart????nez Romero(MAMAXZ)'
                      THEN 'Manuela Mart nez Romero(MAMAXZ)' 
                      ELSE BTRIM(placement_user) END), ', ') 
         WITHIN GROUP(ORDER BY BTRIM(placement_user)) AS planner_buyer
  FROM data_source.prisma_latest
  WHERE media = 'S'
  GROUP BY BTRIM(placement_name);  

  -------------------------------------------------------------------------------------------------------------------------------------------------------------

  CREATE TABLE taxonomy.prisma_display_pb_camp_t1
  AS
  SELECT BTRIM(campaign_name) AS campaign_name, 
         LISTAGG(DISTINCT (CASE WHEN BTRIM(placement_user) = 'Manuela Mart�nez Romero(MAMAXZ)' 
                           OR BTRIM(placement_user) = 'Manuela Mart????nez Romero(MAMAXZ)'
                      THEN 'Manuela Mart nez Romero(MAMAXZ)' 
                      ELSE BTRIM(placement_user) END), ', ') 
         WITHIN GROUP(ORDER BY BTRIM(placement_user)) AS planner_buyer
  FROM data_source.prisma_latest
  WHERE media IN ('D', 'I', 'V')
  GROUP BY BTRIM(campaign_name); 

  -------------------------------------------------------------------------------------------------------------------------------------------------------------

  CREATE TABLE taxonomy.prisma_display_pb_plc_t1
  AS 
  SELECT placement_name,
         LISTAGG(DISTINCT (CASE WHEN BTRIM(placement_user) = 'Manuela Mart�nez Romero(MAMAXZ)' 
                           OR BTRIM(placement_user) = 'Manuela Mart????nez Romero(MAMAXZ)'
                      THEN 'Manuela Mart nez Romero(MAMAXZ)' 
                      ELSE BTRIM(placement_user) END), ', ') 
         WITHIN GROUP(ORDER BY BTRIM(placement_user)) AS planner_buyer
  FROM data_source.prisma_latest
  WHERE media IN ('D', 'I', 'V')
  GROUP BY placement_name; 

  ------------------------------------------------------------------------------------------------------------------------------------------------------------

  CREATE TABLE taxonomy.prisma_display_pb_pkg_t1
  AS SELECT BTRIM(package_name) AS package_name, 
            LISTAGG(DISTINCT (CASE WHEN BTRIM(placement_user) = 'Manuela Mart�nez Romero(MAMAXZ)' 
                           OR BTRIM(placement_user) = 'Manuela Mart????nez Romero(MAMAXZ)'
                      THEN 'Manuela Mart nez Romero(MAMAXZ)' 
                      ELSE BTRIM(placement_user) END), ', ') 
            WITHIN GROUP(ORDER BY BTRIM(placement_user)) AS planner_buyer
  FROM data_source.prisma_latest
  WHERE media IN ('D', 'I', 'V')
  GROUP BY BTRIM(package_name); 

  -----------------------------------------------------------------------------------------------------------------------------------------------------

  CREATE TABLE taxonomy.prisma_social_pb_camp_t1
  AS
  SELECT BTRIM(campaign_name) AS campaign_name, 
         LISTAGG(DISTINCT (CASE WHEN BTRIM(placement_user) = 'Manuela Mart�nez Romero(MAMAXZ)' 
                           OR BTRIM(placement_user) = 'Manuela Mart????nez Romero(MAMAXZ)'
                      THEN 'Manuela Mart nez Romero(MAMAXZ)' 
                      ELSE BTRIM(placement_user) END), ', ') 
         WITHIN GROUP(ORDER BY BTRIM(placement_user)) AS planner_buyer
  FROM data_source.prisma_latest
  WHERE media = 'L'
  GROUP BY BTRIM(campaign_name); 

  ----------------------------------------------------------------------------------------------------------------------------------------------------

  CREATE TABLE taxonomy.prisma_search_pb_camp_t1
  AS
  SELECT BTRIM(campaign_name) AS campaign_name, 
         LISTAGG(DISTINCT (CASE WHEN BTRIM(placement_user) = 'Manuela Mart�nez Romero(MAMAXZ)' 
                           OR BTRIM(placement_user) = 'Manuela Mart????nez Romero(MAMAXZ)'
                      THEN 'Manuela Mart nez Romero(MAMAXZ)' 
                      ELSE BTRIM(placement_user) END), ', ') 
         WITHIN GROUP(ORDER BY BTRIM(placement_user)) AS planner_buyer
  FROM data_source.prisma_latest
  WHERE media = 'S'
  GROUP BY BTRIM(campaign_name); 

  -----------------------------------------------------------------------------------------------------------------------------------------------------

  GRANT ALL ON taxonomy.prisma_social_pb_plc_t1 TO PUBLIC;
  GRANT ALL ON taxonomy.prisma_search_pb_plc_t1 TO PUBLIC;
  GRANT ALL ON taxonomy.prisma_display_pb_camp_t1 TO PUBLIC;
  GRANT ALL ON taxonomy.prisma_display_pb_plc_t1 TO PUBLIC;
  GRANT ALL ON taxonomy.prisma_display_pb_pkg_t1 TO PUBLIC;
  GRANT ALL ON taxonomy.prisma_social_pb_camp_t1 TO PUBLIC;
  GRANT ALL ON taxonomy.prisma_search_pb_camp_t1 TO PUBLIC;

  -----------------------------------------------------------------------------------------------------------------------------------------------------
END;
$$;

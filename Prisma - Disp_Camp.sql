CREATE OR REPLACE PROCEDURE taxonomy.txvw_prisma_display_camp_procedure()
LANGUAGE plpgsql
AS $$
BEGIN
  DROP TABLE IF EXISTS taxonomy.prisma_display_camp_raw_2024;
  DROP TABLE IF EXISTS taxonomy.prisma_display_camp_final_2024 CASCADE;
  DROP VIEW IF EXISTS taxonomy.prisma_display_camp_initial_2024;
  DROP TABLE IF EXISTS taxonomy.prisma_display_camp_item_pos_2024; 

  --------------------------------------------------------------------------------------------------------------------------------------------------------------------

  CREATE TABLE taxonomy.prisma_display_camp_raw_2024
  AS
  SELECT item_start_date,  
         media, 
         client_code,
         client_name,
         product_code,
         product_name,
         campaign_id,
         campaign_name 
  FROM (SELECT T1.*, ROW_NUMBER() OVER (PARTITION BY campaign_id ORDER BY item_start_date DESC, upload_id DESC) AS row_num   
        FROM (SELECT DISTINCT campaign_start_date AS item_start_date,
                              BTRIM(media) AS media,
                              BTRIM(client_code) AS client_code,
                              BTRIM(client_name) AS client_name,
                              BTRIM(product_code) AS product_code,
                              BTRIM(product) AS product_name,
                              BTRIM(campaign_number) AS campaign_id,
                              BTRIM( REPLACE(campaign_name,CHR(160),' ')) as campaign_name,
                              upload_id
              FROM data_source.prisma_latest
              WHERE item_start_date BETWEEN DATE_TRUNC('year', CURRENT_DATE) AND CURRENT_DATE  
              AND media IN ('D', 'I', 'V')
              AND campaign_name IS NOT NULL
              AND campaign_name <> '') T1) T2
  WHERE row_num = 1;

  --------------------------------------------------------------------------------------------------------------------------------------
       
  ALTER TABLE taxonomy.prisma_display_camp_raw_2024 ADD COLUMN channel VARCHAR(256);
  ALTER TABLE taxonomy.prisma_display_camp_raw_2024 ADD COLUMN planner_buyer VARCHAR(MAX);

  --------------------------------------------------------------------------------------------------------------------------------------

  UPDATE taxonomy.prisma_display_camp_raw_2024
  SET channel = CASE WHEN media = 'D' THEN '(Prisma) Audio'
                     WHEN media = 'I' THEN '(Prisma) Display'
                     WHEN media = 'V' AND (product_code = 'DSX' OR product_code = 'DSM') THEN '(Prisma) Video - Sports'
                     WHEN media = 'V' THEN '(Prisma) Video - Non Sports'
                END;

  ----------------------------------------------------------------------------------------------------------------------------------------------------

  UPDATE taxonomy.prisma_display_camp_raw_2024
  SET planner_buyer = taxonomy.prisma_display_pb_camp_t1.planner_buyer
  FROM taxonomy.prisma_display_pb_camp_t1
  WHERE taxonomy.prisma_display_camp_raw_2024.campaign_name = taxonomy.prisma_display_pb_camp_t1.campaign_name;

  --------------------------------------------------------------------------------------------------------------------------------------------------------------------

  CREATE VIEW taxonomy.prisma_display_camp_initial_2024 
  AS
  SELECT item_start_date,
         client_name,
         product_name,
         campaign_id,
         item,
         item_field,
         channel,
         lob,
         CASE WHEN lob = 'ABS' AND channel = '(Prisma) Audio' THEN 'Bob Hunt'
              WHEN lob = 'ABS' AND channel = '(Prisma) Display' THEN 'Mark Guzik'
              WHEN lob = 'ABS' AND channel = '(Prisma) Video - Sports' THEN 'Stacy Grossi'
              WHEN lob = 'ABS' AND channel = '(Prisma) Video - Non Sports' THEN 'Laura Prior'
              WHEN lob = 'Corporate' AND channel = '(Prisma) Audio' THEN 'Bob Hunt'
              WHEN lob = 'Corporate' AND channel = '(Prisma) Display' THEN 'Mark Guzik'
              WHEN lob = 'Corporate' AND channel = '(Prisma) Video - Sports' THEN 'Stacy Grossi'
              WHEN lob = 'Corporate' AND channel = '(Prisma) Video - Non Sports' THEN 'Laura Prior'
              WHEN lob = 'Cricket' AND channel = '(Prisma) Audio' THEN 'Bob Hunt'
              WHEN lob = 'Cricket' AND channel = '(Prisma) Display' THEN 'Jackie Golden'
              WHEN lob = 'Cricket' AND channel = '(Prisma) Video - Sports' THEN 'Stacy Grossi'
              WHEN lob = 'Cricket' AND channel = '(Prisma) Video - Non Sports' THEN 'Laura Prior'
              WHEN lob = 'Fiber' AND channel = '(Prisma) Audio' THEN 'Bob Hunt'
              WHEN lob = 'Fiber' AND channel = '(Prisma) Display' THEN 'Matt Fomby'
              WHEN lob = 'Fiber' AND channel = '(Prisma) Video - Sports' THEN 'Stacy Grossi'
              WHEN lob = 'Fiber' AND channel = '(Prisma) Video - Non Sports' THEN 'Laura Prior'
              WHEN lob = 'Local Mobility' AND channel = '(Prisma) Audio' THEN 'Bob Hunt'
              WHEN lob = 'Local Mobility' AND channel = '(Prisma) Display' THEN 'Taylor Starkey'
              WHEN lob = 'Local Mobility' AND channel = '(Prisma) Video - Sports' THEN 'Stacy Grossi'
              WHEN lob = 'Local Mobility' AND channel = '(Prisma) Video - Non Sports' THEN 'Laura Prior'
              WHEN lob = 'National Mobility' AND channel = '(Prisma) Audio' THEN 'Bob Hunt'
              WHEN lob = 'National Mobility' AND channel = '(Prisma) Display' THEN 'Ashley Payne'
              WHEN lob = 'National Mobility' AND channel = '(Prisma) Video - Sports' THEN 'Stacy Grossi'
              WHEN lob = 'National Mobility' AND channel = '(Prisma) Video - Non Sports' THEN 'Laura Prior'
              WHEN lob = 'Prepaid' AND channel = '(Prisma) Audio' THEN 'Bob Hunt'
              WHEN lob = 'Prepaid' AND channel = '(Prisma) Display' THEN 'Jackie Golden'
              WHEN lob = 'Prepaid' AND channel = '(Prisma) Video - Sports' THEN 'Stacy Grossi'
              WHEN lob = 'Prepaid' AND channel = '(Prisma) Video - Non Sports' THEN 'Laura Prior'
              WHEN lob = 'Purpose' AND channel = '(Prisma) Audio' THEN 'Bob Hunt'
              WHEN lob = 'Purpose' AND channel = '(Prisma) Display' THEN 'Ashley Payne'
              WHEN lob = 'Purpose' AND channel = '(Prisma) Video - Sports' THEN 'Stacy Grossi'
              WHEN lob = 'Purpose' AND channel = '(Prisma) Video - Non Sports' THEN 'Laura Prior'
         END AS investment_stakeholder,
         planner_buyer,
         actual_delimiter,
         CASE WHEN SPLIT_PART (managing_team_a,'_',1) = '1' THEN '1,'
              WHEN SPLIT_PART (managing_team_b,'_',1) = '1' THEN '1,' ELSE '' END +
         CASE WHEN SPLIT_PART (client_a,'_',1) = '2' THEN '2,' 
              WHEN SPLIT_PART (client_b,'_',1) = '2' THEN '2,' ELSE '' END +
         CASE WHEN SPLIT_PART (product_a,'_',1) = '3' THEN '3,' 
              WHEN SPLIT_PART (product_b,'_',1) = '3' THEN '3,'
              WHEN SPLIT_PART (product_c,'_',1) = '3' THEN '3,' ELSE '' END +
         CASE WHEN SPLIT_PART (digital_estimate_no_a,'_',1) = '4' THEN '4,' 
              WHEN SPLIT_PART (digital_estimate_no_b,'_',1) = '4' THEN '4,' ELSE '' END + 
         CASE WHEN SPLIT_PART (client_initiative_a,'_',1) = '5' THEN '5,' 
              WHEN SPLIT_PART (client_initiative_b,'_',1) = '5' THEN '5,' ELSE '' END +
         CASE WHEN SPLIT_PART (campaign_initiative_a,'_',1) = '6' THEN '6,' 
              WHEN SPLIT_PART (campaign_initiative_b,'_',1) = '6' THEN '6,'
              WHEN SPLIT_PART (campaign_initiative_c,'_',1) = '6' THEN '6,' ELSE '' END +
         CASE WHEN SPLIT_PART (funded_by_a,'_',1) = '7' THEN '7,' 
              WHEN SPLIT_PART (funded_by_b,'_',1) = '7' THEN '7,' ELSE '' END +
         CASE WHEN SPLIT_PART (date_range_a,'_',1) = '9' THEN '9,' 
              WHEN SPLIT_PART (date_range_b,'_',1) = '9' THEN '9,' ELSE '' END + 
         CASE WHEN SPLIT_PART (year_a,'_',1) = '10' THEN '10,' 
              WHEN SPLIT_PART (year_b,'_',1) = '10' THEN '10,' ELSE '' END +
         CASE WHEN SPLIT_PART (broadcast_vs_calendar_a,'_',1) = '11' THEN '11,' 
              WHEN SPLIT_PART (broadcast_vs_calendar_b,'_',1) = '11' THEN '11,' ELSE '' END +
         CASE WHEN SPLIT_PART (platform_a,'_',1) = '12' THEN '12,' 
              WHEN SPLIT_PART (platform_b,'_',1) = '12' THEN '12,' ELSE '' END +
         CASE WHEN SPLIT_PART (objective_a,'_',1) = '13' THEN '13,' 
              WHEN SPLIT_PART (objective_b,'_',1) = '13' THEN '13,' ELSE '' END +
         CASE WHEN SPLIT_PART (funnel_a,'_',1) = '14' THEN '14,' 
              WHEN SPLIT_PART (funnel_b,'_',1) = '14' THEN '14,' ELSE '' END +
         CASE WHEN SPLIT_PART (region_a,'_',1) = '15' THEN '15' 
              WHEN SPLIT_PART (region_b,'_',1) = '15' THEN '15' ELSE '' END
         AS incorrect_pos,
         CASE WHEN SPLIT_PART (managing_team_a,'_',1) = '1' THEN SPLIT_PART (managing_team_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (managing_team_b,'_',1) = '1' THEN SPLIT_PART (managing_team_b,'_',2) + ' | ' ELSE '' END +
         CASE WHEN SPLIT_PART (client_a,'_',1) = '2' THEN SPLIT_PART (client_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (client_b,'_',1) = '2' THEN SPLIT_PART (client_b,'_',2) + ' | ' ELSE '' END +
         CASE WHEN SPLIT_PART (product_a,'_',1) = '3' THEN SPLIT_PART (product_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (product_b,'_',1) = '3' THEN SPLIT_PART (product_b,'_',2) + ' | '
              WHEN SPLIT_PART (product_c,'_',1) = '3' THEN SPLIT_PART (product_c,'_',2) + ' | ' ELSE '' END +
         CASE WHEN SPLIT_PART (digital_estimate_no_a,'_',1) = '4' THEN SPLIT_PART(digital_estimate_no_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (digital_estimate_no_b,'_',1) = '4' THEN SPLIT_PART(digital_estimate_no_b,'_',2) + ' | ' ELSE '' END + 
         CASE WHEN SPLIT_PART (client_initiative_a,'_',1) = '5' THEN SPLIT_PART (client_initiative_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (client_initiative_b,'_',1) = '5' THEN SPLIT_PART (client_initiative_b,'_',2) + ' | ' ELSE '' END +
         CASE WHEN SPLIT_PART (campaign_initiative_a,'_',1) = '6' THEN SPLIT_PART (campaign_initiative_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (campaign_initiative_b,'_',1) = '6' THEN SPLIT_PART (campaign_initiative_b,'_',2) + ' | '
              WHEN SPLIT_PART (campaign_initiative_c,'_',1) = '6' THEN SPLIT_PART (campaign_initiative_c,'_',2) + ' | ' ELSE '' END +
         CASE WHEN SPLIT_PART (funded_by_a,'_',1) = '7' THEN SPLIT_PART (funded_by_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (funded_by_b,'_',1) = '7' THEN SPLIT_PART (funded_by_b,'_',2) + ' | ' ELSE '' END +
         CASE WHEN SPLIT_PART (date_range_a,'_',1) = '9' THEN SPLIT_PART(date_range_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (date_range_b,'_',1) = '9' THEN SPLIT_PART(date_range_b,'_',2) + ' | ' ELSE '' END + 
         CASE WHEN SPLIT_PART (year_a,'_',1) = '10' THEN SPLIT_PART (year_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (year_b,'_',1) = '10' THEN SPLIT_PART (year_b,'_',2) + ' | ' ELSE '' END +
         CASE WHEN SPLIT_PART (broadcast_vs_calendar_a,'_',1) = '11' THEN SPLIT_PART (broadcast_vs_calendar_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (broadcast_vs_calendar_b,'_',1) = '11' THEN SPLIT_PART (broadcast_vs_calendar_b,'_',2) + ' | ' ELSE '' END +
         CASE WHEN SPLIT_PART (platform_a,'_',1) = '12' THEN SPLIT_PART (platform_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (platform_b,'_',1) = '12' THEN SPLIT_PART (platform_b,'_',2) + ' | ' ELSE '' END +
         CASE WHEN SPLIT_PART (objective_a,'_',1) = '13' THEN SPLIT_PART (objective_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (objective_b,'_',1) = '13' THEN SPLIT_PART (objective_b,'_',2) + ' | ' ELSE '' END +
         CASE WHEN SPLIT_PART (funnel_a,'_',1) = '14' THEN SPLIT_PART (funnel_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (funnel_b,'_',1) = '14' THEN SPLIT_PART (funnel_b,'_',2) + ' | ' ELSE '' END +
         CASE WHEN SPLIT_PART (region_a,'_',1) = '15' THEN SPLIT_PART (region_a,'_',2)
              WHEN SPLIT_PART (region_b,'_',1) = '15' THEN SPLIT_PART (region_b,'_',2) ELSE '' END
         AS incorrect_codes,
         managing_team_a,
         managing_team_b,
         client_a,                                                          
         client_b,                                                                                                                                          
         product_a,     
         product_b,                                                          
         product_c,                                                                                                                                        
         digital_estimate_no_a,                                                          
         digital_estimate_no_b,                                                                                                                                                                                                                  
         client_initiative_a,                                                          
         client_initiative_b,                                                                                                                                          
         campaign_initiative_a,                                                                                      
         campaign_initiative_b,                                                                  
         campaign_initiative_c,                                                                                                                                         
         funded_by_a,                                                          
         funded_by_b,                                                                                                                                           
         date_range_a,                                                          
         date_range_b,                                                                                                                                       
         year_a,                                                           
         year_b,                                                                                                                                        
         broadcast_vs_calendar_a,                                                           
         broadcast_vs_calendar_b,                                                                                                                                           
         platform_a,                                                           
         platform_b,                                                                                                                                           
         objective_a,                                                           
         objective_b,                                                                                                                                     
         funnel_a,                                                           
         funnel_b,                                                                                                                                         
         region_a,                                                           
         region_b
  FROM (SELECT item_start_date,
               client_name,
               product_name,
               campaign_id,
               campaign_name AS item,
               'Campaign Name' AS item_field,           
               channel,
               CASE WHEN product_code = 'P65' THEN 'Prepaid'
                    WHEN client_code = 'ABU' THEN 'ABS'
                    WHEN client_code = 'ACX' THEN 'Corporate'
                    WHEN client_code = 'AOT' THEN 'Corporate'
                    WHEN client_code = 'ACW' THEN 'Cricket'
                    WHEN client_code = 'AIB' THEN 'Fiber'
                    WHEN client_code = 'ALO' THEN 'Local Mobility'
                    WHEN client_code = 'ALH' THEN 'Local Mobility'
                    WHEN client_code = 'AMB' THEN 'National Mobility'
                    WHEN client_code = 'ATF' THEN 'National Mobility'
                    WHEN client_code = 'AUP' THEN 'Purpose'
               END AS lob,
               planner_buyer,
               regexp_count(item,'[_]') AS actual_delimiter,
               CASE WHEN SPLIT_PART (LOWER(campaign_name),'_',1) NOT IN (SELECT LOWER(field_code)
                                                                         FROM taxonomy.field_value_code_details_2024
                                                                         WHERE field_category = 'Managing Team') 
                                                                         THEN '1' + '_' + SPLIT_PART (campaign_name,'_',1) ELSE ''
               END AS managing_team_a,                                                                                                                                                                                                    
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Managing Team'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(campaign_name),'_',1))
                                            THEN '1' + '_' + SPLIT_PART (campaign_name,'_',1) ELSE ''                                                                                                                                        
               END AS managing_team_b,
               CASE WHEN SPLIT_PART (LOWER(campaign_name),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                         FROM taxonomy.field_value_code_details_2024
                                                                         WHERE field_category = 'Client') 
                                                                         THEN '2' + '_' + SPLIT_PART (campaign_name,'_',2) ELSE ''
               END AS client_a,                                                                                                                                                                                                   
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Client'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(campaign_name),'_',2))
                                            THEN '2' + '_' + SPLIT_PART (campaign_name,'_',2) ELSE ''                                                     
               END AS client_b,
               CASE WHEN SPLIT_PART (LOWER(campaign_name),'_',3) NOT IN (SELECT LOWER(field_code)
                                                                         FROM taxonomy.field_value_code_details_2024
                                                                         WHERE field_category = 'Product') 
                                                                         THEN '3' + '_' + SPLIT_PART (campaign_name,'_',3) ELSE ''
               END AS product_a,     
               CASE WHEN SPLIT_PART (LOWER(campaign_name),'_',2) NOT IN (SELECT LOWER(pt_field_code)
                                                                         FROM taxonomy.pt_ch_rel_2024
                                                                         WHERE pt_field_category = 'Client'
                                                                         AND ch_field_category = 'Product'
                                                                         AND LOWER(ch_field_code) = SPLIT_PART (LOWER(campaign_name),'_',3)) 
                                                                         THEN '3' + '_' + SPLIT_PART (campaign_name,'_',3) ELSE ''
               END AS product_b,                                                                                                                                                                                                
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Product'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(campaign_name),'_',3))
                                            THEN '3' + '_' + SPLIT_PART (campaign_name,'_',3) ELSE ''                                                                                                                                                                                                                                 
               END AS product_c,
               CASE WHEN SPLIT_PART (LOWER(campaign_name),'_',4) NOT IN (SELECT LOWER(field_code)
                                                                         FROM taxonomy.field_value_code_details_2024
                                                                         WHERE field_category = 'Digital Estimate No') 
                                                                         THEN '4' + '_' + SPLIT_PART (campaign_name,'_',4) ELSE ''
               END AS digital_estimate_no_a,                                                                                                                                                                                                    
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Digital Estimate No'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(campaign_name),'_',4))
                                            THEN '4' + '_' + SPLIT_PART (campaign_name,'_',4) ELSE ''                                                                                                                                                                                                                                                                     
               END AS digital_estimate_no_b,                                                                         
               CASE WHEN SPLIT_PART (LOWER(campaign_name),'_',5) NOT IN (SELECT LOWER(field_code)
                                                                         FROM taxonomy.field_value_code_details_2024
                                                                         WHERE field_category = 'Client Initiative') 
                                                                         THEN '5' + '_' + SPLIT_PART (campaign_name,'_',5) ELSE ''
               END AS client_initiative_a,                                                                                                                                                                                                  
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Client Initiative'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(campaign_name),'_',5))
                                            THEN '5' + '_' + SPLIT_PART (campaign_name,'_',5) ELSE ''                                                     
               END AS client_initiative_b,
               CASE WHEN SPLIT_PART (LOWER(campaign_name),'_',6) NOT IN (SELECT LOWER(field_code)
                                                                         FROM taxonomy.field_value_code_details_2024
                                                                         WHERE field_category = 'Campaign Initiative') 
                                                                         THEN '6' + '_' + SPLIT_PART (campaign_name,'_',6) ELSE ''
               END AS campaign_initiative_a,                                                                                      
               CASE WHEN SPLIT_PART (LOWER(campaign_name),'_',2) NOT IN (SELECT LOWER(pt_field_code)
                                                                         FROM taxonomy.pt_ch_rel_2024
                                                                         WHERE pt_field_category = 'Client'
                                                                         AND ch_field_category = 'Campaign Initiative'
                                                                         AND LOWER(ch_field_code) = SPLIT_PART (LOWER(campaign_name),'_',6)) 
                                                                         THEN '6' + '_' + SPLIT_PART (campaign_name,'_',6) ELSE ''   
               END AS campaign_initiative_b,                                                                                                                                                                                                        
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Campaign Initiative'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(campaign_name),'_',6))
                                            THEN '6' + '_' + SPLIT_PART (campaign_name,'_',6) ELSE ''                                                                                                                                                                  
               END AS campaign_initiative_c,
               CASE WHEN SPLIT_PART (LOWER(campaign_name),'_',7) NOT IN (SELECT LOWER(field_code)
                                                                         FROM taxonomy.field_value_code_details_2024
                                                                         WHERE field_category ilike 'Funded By') 
                                                                         THEN '7' + '_' + SPLIT_PART (campaign_name,'_',7) ELSE ''
               END AS funded_by_a,                                                                                                                                                                                                   
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category ilike 'Funded By'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(campaign_name),'_',7))
                                            THEN '7' + '_' + SPLIT_PART (campaign_name,'_',7) ELSE ''                                                     
               END AS funded_by_b,
               CASE WHEN SPLIT_PART (LOWER(campaign_name),'_',9) NOT IN (SELECT LOWER(field_code)
                                                                         FROM taxonomy.field_value_code_details_2024
                                                                         WHERE field_category = 'Date Range') 
                                                                         THEN '9' + '_' + SPLIT_PART (campaign_name,'_',9) ELSE ''
               END AS date_range_a,                                                                                                                                                                                                
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Date Range'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(campaign_name),'_',9))
                                            THEN '9' + '_' + SPLIT_PART (campaign_name,'_',9) ELSE ''                                                     
               END AS date_range_b,
               CASE WHEN SPLIT_PART (LOWER(campaign_name),'_',10) NOT IN (SELECT LOWER(field_code)
                                                                          FROM taxonomy.field_value_code_details_2024
                                                                          WHERE field_category = 'Year') 
                                                                          THEN '10' + '_' + SPLIT_PART (campaign_name,'_',10) ELSE ''
               END AS year_a,                                                                                                                                                                                                  
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Year'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(campaign_name),'_',10))
                                            THEN '10' + '_' + SPLIT_PART (campaign_name,'_',10) ELSE ''                                                      
               END AS year_b,
               CASE WHEN SPLIT_PART (LOWER(campaign_name),'_',11) NOT IN (SELECT LOWER(field_code)
                                                                          FROM taxonomy.field_value_code_details_2024
                                                                          WHERE field_category = 'Broadcast vs. Calendar') 
                                                                          THEN '11' + '_' + SPLIT_PART (campaign_name,'_',11) ELSE ''
               END AS broadcast_vs_calendar_a,                                                                                                                                                                                                      
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Broadcast vs. Calendar'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(campaign_name),'_',11))
                                            THEN '11' + '_' + SPLIT_PART (campaign_name,'_',11) ELSE ''                                                      
               END AS broadcast_vs_calendar_b,
               CASE WHEN SPLIT_PART (LOWER(campaign_name),'_',12) NOT IN (SELECT LOWER(field_code)
                                                                          FROM taxonomy.field_value_code_details_2024
                                                                          WHERE field_category = 'Platform') 
                                                                          THEN '12' + '_' + SPLIT_PART (campaign_name,'_',12) ELSE ''
               END AS platform_a,                                                                                                                                                                                                      
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Platform'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(campaign_name),'_',12))
                                            THEN '12' + '_' + SPLIT_PART (campaign_name,'_',12) ELSE ''                                                      
               END AS platform_b,
               CASE WHEN SPLIT_PART (LOWER(campaign_name),'_',13) NOT IN (SELECT LOWER(field_code)
                                                                          FROM taxonomy.field_value_code_details_2024
                                                                          WHERE field_category = 'Objective') 
                                                                          THEN '13' + '_' + SPLIT_PART (campaign_name,'_',13) ELSE ''
               END AS objective_a,                                                                                                                                                                                               
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Objective'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(campaign_name),'_',13))
                                            THEN '13' + '_' + SPLIT_PART (campaign_name,'_',13) ELSE ''                                                      
               END AS objective_b,
               CASE WHEN SPLIT_PART (LOWER(campaign_name),'_',14) NOT IN (SELECT LOWER(field_code)
                                                                          FROM taxonomy.field_value_code_details_2024
                                                                          WHERE field_category = 'Funnel') 
                                                                          THEN '14' + '_' + SPLIT_PART (campaign_name,'_',14) ELSE ''
               END AS funnel_a,                                                                                                                                                                                                   
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Funnel'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(campaign_name),'_',14))
                                            THEN '14' + '_' + SPLIT_PART (campaign_name,'_',14) ELSE ''                                                      
               END AS funnel_b,
               CASE WHEN SPLIT_PART (LOWER(campaign_name),'_',15) NOT IN (SELECT LOWER(field_code)
                                                                          FROM taxonomy.field_value_code_details_2024
                                                                          WHERE field_category = 'Region') 
                                                                          THEN '15' + '_' + SPLIT_PART (campaign_name,'_',15) ELSE ''
               END AS region_a,                                                                                                                                                                                                     
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Region'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(campaign_name),'_',15))
                                            THEN '15' + '_' + SPLIT_PART (campaign_name,'_',15) ELSE '' 
                                            END AS region_b
               FROM taxonomy.prisma_display_camp_raw_2024)
  WITH NO SCHEMA BINDING;

  --------------------------------------------------------------------------------------------------------------------------------------------------------------------

  CREATE TABLE taxonomy.prisma_display_camp_final_2024
  AS  
  SELECT item_start_date,
         client_name,
         product_name,
         campaign_id,
         item,
         item_field,
         channel,
         lob,
         investment_stakeholder,
         planner_buyer,                   
         desired_delimiter,
         actual_delimiter,
         delimiter_count_status,
         incorrect_pos,
         incorrect_codes,
         managing_team,
         CASE WHEN position_1a <> '' THEN position_1a
              WHEN position_1b <> '' THEN position_1b ELSE '' 
         END AS position_1,
         client,
         CASE WHEN position_2a <> '' THEN position_2a
              WHEN position_2b <> '' THEN position_2b ELSE '' 
         END AS position_2,
         product,
         CASE WHEN position_3a <> '' THEN position_3a
              WHEN position_3b <> '' THEN position_3b
              WHEN position_3c <> '' THEN position_3c ELSE '' 
         END AS position_3,
         digital_estimate_no,
         CASE WHEN position_4a <> '' THEN position_4a
              WHEN position_4b <> '' THEN position_4b ELSE '' 
         END AS position_4,
         client_initiative,
         CASE WHEN position_5a <> '' THEN position_5a
              WHEN position_5b <> '' THEN position_5b ELSE '' 
         END AS position_5,  
         campaign_initiative,
         CASE WHEN position_6a <> '' THEN position_6a
              WHEN position_6b <> '' THEN position_6b
              WHEN position_6c <> '' THEN position_6c ELSE '' 
         END AS position_6,   
         funded_by,
         CASE WHEN position_7a <> '' THEN position_7a
              WHEN position_7b <> '' THEN position_7b ELSE '' 
         END AS position_7,                                              
         --additional_description,
         --CASE WHEN position_8a <> '' THEN position_8a
         --     WHEN position_8b <> '' THEN position_8b ELSE '' 
         --END AS position_8, 
         date_range,
         CASE WHEN position_9a <> '' THEN position_9a
              WHEN position_9b <> '' THEN position_9b ELSE '' 
         END AS position_9,
         year,
         CASE WHEN position_10a <> '' THEN position_10a
              WHEN position_10b <> '' THEN position_10b ELSE '' 
         END AS position_10,
         broadcast_vs_calendar,
         CASE WHEN position_11a <> '' THEN position_11a
              WHEN position_11b <> '' THEN position_11b ELSE '' 
         END AS position_11,
         platform,
         CASE WHEN position_12a <> '' THEN position_12a
              WHEN position_12b <> '' THEN position_12b ELSE '' 
         END AS position_12,
         objective,
         CASE WHEN position_13a <> '' THEN position_13a
              WHEN position_13b <> '' THEN position_13b ELSE '' 
         END AS position_13,
         funnel,
         CASE WHEN position_14a <> '' THEN position_14a
              WHEN position_14b <> '' THEN position_14b ELSE '' 
         END AS position_14,
         region,
         CASE WHEN position_15a <> '' THEN position_15a
              WHEN position_15b <> '' THEN position_15b ELSE '' 
         END AS position_15               
  FROM (SELECT item_start_date,
               client_name,
               product_name,
               campaign_id,
               item,
               item_field,
               channel,
               lob,
               investment_stakeholder,
               planner_buyer,                  
               14 AS desired_delimiter,
               actual_delimiter,
               CASE WHEN actual_delimiter = 14 THEN 'Correct number of underscores'
                    WHEN actual_delimiter > 14 THEN 'Too many underscores. Do not include any underscores in freeform fields'
                    ELSE 'Too little underscores. Certain attributes may be missing'
               END AS delimiter_count_status,
               CASE WHEN RIGHT(incorrect_pos,1) = ',' THEN LEFT(incorrect_pos, LEN(incorrect_pos)-1) ELSE incorrect_pos END AS incorrect_pos,
               CASE WHEN RIGHT(incorrect_pos,1) = ',' THEN LEFT(incorrect_codes, LEN(incorrect_codes)-3) ELSE incorrect_codes END AS incorrect_codes,
               CASE WHEN SPLIT_PART (managing_team_a,'_',1) = '1' THEN SPLIT_PART (managing_team_a,'_',2)
                    WHEN SPLIT_PART (managing_team_b,'_',1) = '1' THEN SPLIT_PART (managing_team_b,'_',2) ELSE '' 
               END AS managing_team,
            
               CASE WHEN SPLIT_PART (managing_team_a,'_',1) = '1' AND SPLIT_PART (managing_team_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (managing_team_a,'_',1) = '1' AND SPLIT_PART (LOWER(managing_team_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                    FROM taxonomy.field_value_code_details_2024)
                                                                                                                    THEN 'Code does not exist' 
                    WHEN SPLIT_PART (managing_team_a,'_',1) = '1' AND SPLIT_PART (LOWER(managing_team_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                    FROM taxonomy.field_value_code_details_2024 
                                                                                                                    WHERE field_category = 'Managing Team')
                                                                                                                    THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_1a,
               CASE WHEN SPLIT_PART (managing_team_b,'_',1) = '1' THEN 'Code trafficked post retirement' ELSE '' END AS position_1b,   
                                                        
               CASE WHEN SPLIT_PART (client_a,'_',1) = '2' THEN SPLIT_PART (client_a,'_',2) 
                    WHEN SPLIT_PART (client_b,'_',1) = '2' THEN SPLIT_PART (client_b,'_',2) ELSE '' 
               END AS client,
            
               CASE WHEN SPLIT_PART (client_a,'_',1) = '2' AND SPLIT_PART (client_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (client_a,'_',1) = '2' AND SPLIT_PART (LOWER(client_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                      FROM taxonomy.field_value_code_details_2024)
                                                                                                      THEN 'Code does not exist' 
                    WHEN SPLIT_PART (client_a,'_',1) = '2' AND SPLIT_PART (LOWER(client_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                      FROM taxonomy.field_value_code_details_2024 WHERE field_category = 'Client')
                                                                                                      THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_2a,                                                                                       
               CASE WHEN SPLIT_PART (client_b,'_',1) = '2' THEN 'Code trafficked post retirement' ELSE '' END AS position_2b,                                                                                      
             
               CASE WHEN SPLIT_PART (product_a,'_',1) = '3' THEN SPLIT_PART (product_a,'_',2) 
                    WHEN SPLIT_PART (product_b,'_',1) = '3' THEN SPLIT_PART (product_b,'_',2)
                    WHEN SPLIT_PART (product_c,'_',1) = '3' THEN SPLIT_PART (product_c,'_',2) ELSE '' 
               END AS product,
            
               CASE WHEN SPLIT_PART (product_a,'_',1) = '3' AND SPLIT_PART (product_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (product_a,'_',1) = '3' AND SPLIT_PART (LOWER(product_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                        FROM taxonomy.field_value_code_details_2024)
                                                                                                        THEN 'Code does not exist' 
                    WHEN SPLIT_PART (product_a,'_',1) = '3' AND SPLIT_PART (LOWER(product_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                        FROM taxonomy.field_value_code_details_2024 
                                                                                                        WHERE field_category = 'Product')
                                                                                                        THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_3a,                                                                                          
               CASE WHEN SPLIT_PART (product_b,'_',1) = '3' AND SPLIT_PART (LOWER(item),'_',2) NOT IN (SELECT LOWER(pt_field_code)
                                                                                                       FROM taxonomy.pt_ch_rel_2024
                                                                                                       WHERE pt_field_category = 'Client'
                                                                                                       AND ch_field_category = 'Product'
                                                                                                       AND LOWER(ch_field_code) = SPLIT_PART (LOWER(product_b),'_',2))                                        
                                                                                                       THEN 'Code exists but not a valid child' ELSE ''                     
               END AS position_3b,
               CASE WHEN SPLIT_PART (product_c,'_',1) = '3' THEN 'Code trafficked post retirement' ELSE '' END AS position_3c,
       
               CASE WHEN SPLIT_PART (digital_estimate_no_a,'_',1) = '4'  THEN SPLIT_PART(digital_estimate_no_a,'_',2)
                    WHEN SPLIT_PART (digital_estimate_no_b,'_',1) = '4'  THEN SPLIT_PART(digital_estimate_no_b,'_',2) ELSE '' 
               END AS digital_estimate_no,
            
               CASE WHEN SPLIT_PART (digital_estimate_no_a,'_',1) = '4' AND SPLIT_PART (digital_estimate_no_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (digital_estimate_no_a,'_',1) = '4' AND LENGTH(SPLIT_PART(digital_estimate_no_a,'_',2)) <> '3' THEN 'Value must have length = 3' 
                    WHEN SPLIT_PART (digital_estimate_no_a,'_',1) = '4' AND SPLIT_PART (LOWER(digital_estimate_no_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                                FROM taxonomy.field_value_code_details_2024)
                                                                                                                                THEN 'Code does not exist' 
                    WHEN SPLIT_PART (digital_estimate_no_a,'_',1) = '4' AND SPLIT_PART (LOWER(digital_estimate_no_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                                FROM taxonomy.field_value_code_details_2024 WHERE field_category = 'Digital Estimate No')
                                                                                                                                THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_4a,
               CASE WHEN SPLIT_PART (digital_estimate_no_b,'_',1) = '4' THEN 'Code trafficked post retirement' ELSE '' END AS position_4b,
       
               CASE WHEN SPLIT_PART (client_initiative_a,'_',1) = '5' THEN SPLIT_PART (client_initiative_a,'_',2) 
                    WHEN SPLIT_PART (client_initiative_b,'_',1) = '5' THEN SPLIT_PART (client_initiative_b,'_',2) ELSE '' 
               END AS client_initiative,
            
               CASE WHEN SPLIT_PART (client_initiative_a,'_',1) = '5' AND SPLIT_PART (client_initiative_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (client_initiative_a,'_',1) = '5' AND SPLIT_PART (LOWER(client_initiative_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                            FROM taxonomy.field_value_code_details_2024)
                                                                                                                            THEN 'Code does not exist' 
                    WHEN SPLIT_PART (client_initiative_a,'_',1) = '5' AND SPLIT_PART (LOWER(client_initiative_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                            FROM taxonomy.field_value_code_details_2024
                                                                                                                            WHERE field_category = 'Client Initiative')
                                                                                                                            THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_5a,
               CASE WHEN SPLIT_PART (client_initiative_b,'_',1) = '5' THEN 'Code trafficked post retirement' ELSE '' END AS position_5b,
       
               CASE WHEN SPLIT_PART (campaign_initiative_a,'_',1) = '6' THEN SPLIT_PART (campaign_initiative_a,'_',2) 
                    WHEN SPLIT_PART (campaign_initiative_b,'_',1) = '6' THEN SPLIT_PART (campaign_initiative_b,'_',2) 
                    WHEN SPLIT_PART (campaign_initiative_c,'_',1) = '6' THEN SPLIT_PART (campaign_initiative_c,'_',2) ELSE '' 
               END AS campaign_initiative,
            
               CASE WHEN SPLIT_PART (campaign_initiative_a,'_',1) = '6' AND SPLIT_PART (campaign_initiative_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (campaign_initiative_a,'_',1) = '6' AND SPLIT_PART (LOWER(campaign_initiative_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                                FROM taxonomy.field_value_code_details_2024)
                                                                                                                                THEN 'Code does not exist' 
                    WHEN SPLIT_PART (campaign_initiative_a,'_',1) = '6' AND SPLIT_PART (LOWER(campaign_initiative_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                                FROM taxonomy.field_value_code_details_2024
                                                                                                                                WHERE field_category = 'Campaign Initiative')
                                                                                                                                THEN 'Code exists but in the wrong field' ELSE ''
                                                                                                                        
               END AS position_6a,                                                      
               CASE WHEN SPLIT_PART (campaign_initiative_b,'_',1) = '6' AND SPLIT_PART (LOWER(item),'_',2) NOT IN (SELECT LOWER(pt_field_code)
                                                                                                                 FROM taxonomy.pt_ch_rel_2024
                                                                                                                 WHERE pt_field_category = 'Client'
                                                                                                                 AND ch_field_category = 'Campaign Initiative'
                                                                                                                 AND LOWER(ch_field_code) = SPLIT_PART (LOWER(campaign_initiative_b),'_',2))                                       
                                                                                                                 THEN 'Code exists but not a valid child' ELSE ''                                                                                                                              
               END AS position_6b,
               CASE WHEN SPLIT_PART (campaign_initiative_c,'_',1) = '6' THEN 'Code trafficked post retirement' ELSE '' END AS position_6c,
       
               CASE WHEN SPLIT_PART (funded_by_a,'_',1) = '7' THEN SPLIT_PART (funded_by_a,'_',2) 
                    WHEN SPLIT_PART (funded_by_b,'_',1) = '7' THEN SPLIT_PART (funded_by_b,'_',2) ELSE '' 
               END AS funded_by,
            
               CASE WHEN SPLIT_PART (funded_by_a,'_',1) = '7' AND SPLIT_PART (funded_by_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (funded_by_a,'_',1) = '7' AND SPLIT_PART (LOWER(funded_by_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                            FROM taxonomy.field_value_code_details_2024)
                                                                                                            THEN 'Code does not exist' 
                    WHEN SPLIT_PART (funded_by_a,'_',1) = '7' AND SPLIT_PART (LOWER(funded_by_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                            FROM taxonomy.field_value_code_details_2024 
                                                                                                            WHERE field_category = 'Funded By')
                                                                                                            THEN 'Code exists but in the wrong field' ELSE '' 
               END AS position_7a,
               CASE WHEN SPLIT_PART (funded_by_b,'_',1) = '7' THEN 'Code trafficked post retirement' ELSE '' END AS position_7b,
       
            
       
               CASE WHEN SPLIT_PART (date_range_a,'_',1) = '9' THEN SPLIT_PART(date_range_a,'_',2) 
                    WHEN SPLIT_PART (date_range_b,'_',1) = '9' THEN SPLIT_PART(date_range_b,'_',2) ELSE '' 
               END AS date_range,
            
               CASE WHEN SPLIT_PART (date_range_a,'_',1) = '9' AND SPLIT_PART (date_range_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (date_range_a,'_',1) = '9' AND SPLIT_PART (LOWER(date_range_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                              FROM taxonomy.field_value_code_details_2024)
                                                                                                              THEN 'Code does not exist' 
                    WHEN SPLIT_PART (date_range_a,'_',1) = '9' AND SPLIT_PART (LOWER(date_range_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                              FROM taxonomy.field_value_code_details_2024 
                                                                                                              WHERE field_category = 'Date Range')
                                                                                                              THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_9a,
               CASE WHEN SPLIT_PART (date_range_b,'_',1) = '9' THEN 'Code trafficked post retirement' ELSE '' END AS position_9b,
       
               CASE WHEN SPLIT_PART (year_a,'_',1) = '10' THEN SPLIT_PART (year_a,'_',2) 
                    WHEN SPLIT_PART (year_b,'_',1) = '10' THEN SPLIT_PART (year_b,'_',2) ELSE '' 
               END AS year,
            
               CASE WHEN SPLIT_PART (year_a,'_',1) = '10' AND SPLIT_PART (year_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (year_a,'_',1) = '10' AND SPLIT_PART (LOWER(year_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                   FROM taxonomy.field_value_code_details_2024)
                                                                                                   THEN 'Code does not exist' 
                    WHEN SPLIT_PART (year_a,'_',1) = '10' AND SPLIT_PART (LOWER(year_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                   FROM taxonomy.field_value_code_details_2024
                                                                                                   WHERE field_category = 'Year')
                                                                                                   THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_10a,
               CASE WHEN SPLIT_PART (year_b,'_',1) = '10' THEN 'Code trafficked post retirement' ELSE '' END AS position_10b,
       
               CASE WHEN SPLIT_PART (broadcast_vs_calendar_a,'_',1) = '11' THEN SPLIT_PART (broadcast_vs_calendar_a,'_',2) 
                    WHEN SPLIT_PART (broadcast_vs_calendar_b,'_',1) = '11' THEN SPLIT_PART (broadcast_vs_calendar_b,'_',2) ELSE '' 
               END AS broadcast_vs_calendar,
            
               CASE WHEN SPLIT_PART (broadcast_vs_calendar_a,'_',1) = '11' AND SPLIT_PART (broadcast_vs_calendar_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (broadcast_vs_calendar_a,'_',1) = '11' AND SPLIT_PART (LOWER(broadcast_vs_calendar_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                                     FROM taxonomy.field_value_code_details_2024)
                                                                                                                                     THEN 'Code does not exist' 
                    WHEN SPLIT_PART (broadcast_vs_calendar_a,'_',1) = '11' AND SPLIT_PART (LOWER(broadcast_vs_calendar_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                                     FROM taxonomy.field_value_code_details_2024
                                                                                                                                     WHERE field_category = 'Broadcast vs. Calendar')
                                                                                                                                     THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_11a,
               CASE WHEN SPLIT_PART (broadcast_vs_calendar_b,'_',1) = '11' THEN 'Code trafficked post retirement' ELSE '' END AS position_11b,
       
               CASE WHEN SPLIT_PART (platform_a,'_',1) = '12' THEN SPLIT_PART (platform_a,'_',2) 
                    WHEN SPLIT_PART (platform_b,'_',1) = '12' THEN SPLIT_PART (platform_b,'_',2) ELSE '' 
               END AS platform,
            
               CASE WHEN SPLIT_PART (platform_a,'_',1) = '12' AND SPLIT_PART (platform_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (platform_a,'_',1) = '12' AND SPLIT_PART (LOWER(platform_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                           FROM taxonomy.field_value_code_details_2024)
                                                                                                           THEN 'Code does not exist' 
                    WHEN SPLIT_PART (platform_a,'_',1) = '12' AND SPLIT_PART (LOWER(platform_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                           FROM taxonomy.field_value_code_details_2024
                                                                                                           WHERE field_category = 'Platform')
                                                                                                           THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_12a,
               CASE WHEN SPLIT_PART (platform_b,'_',1) = '12' THEN 'Code trafficked post retirement' ELSE '' END AS position_12b,
       
               CASE WHEN SPLIT_PART (objective_a,'_',1) = '13' THEN SPLIT_PART (objective_a,'_',2) 
                    WHEN SPLIT_PART (objective_b,'_',1) = '13' THEN SPLIT_PART (objective_b,'_',2) ELSE '' 
               END AS objective,
            
               CASE WHEN SPLIT_PART (objective_a,'_',1) = '13' AND SPLIT_PART (objective_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (objective_a,'_',1) = '13' AND SPLIT_PART (LOWER(objective_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                             FROM taxonomy.field_value_code_details_2024)
                                                                                                             THEN 'Code does not exist' 
                    WHEN SPLIT_PART (objective_a,'_',1) = '13' AND SPLIT_PART (LOWER(objective_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                             FROM taxonomy.field_value_code_details_2024
                                                                                                             WHERE field_category = 'Objective')
                                                                                                             THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_13a,
               CASE WHEN SPLIT_PART (objective_b,'_',1) = '13' THEN 'Code trafficked post retirement' ELSE '' END AS position_13b,
       
               CASE WHEN SPLIT_PART (funnel_a,'_',1) = '14' THEN SPLIT_PART (funnel_a,'_',2) 
                    WHEN SPLIT_PART (funnel_b,'_',1) = '14' THEN SPLIT_PART (funnel_b,'_',2) ELSE '' 
               END AS funnel,
            
               CASE WHEN SPLIT_PART (funnel_a,'_',1) = '14' AND SPLIT_PART (funnel_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (funnel_a,'_',1) = '14' AND SPLIT_PART (LOWER(funnel_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                       FROM taxonomy.field_value_code_details_2024)
                                                                                                       THEN 'Code does not exist' 
                    WHEN SPLIT_PART (funnel_a,'_',1) = '14' AND SPLIT_PART (LOWER(funnel_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                       FROM taxonomy.field_value_code_details_2024
                                                                                                       WHERE field_category = 'Funnel')
                                                                                                       THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_14a,
               CASE WHEN SPLIT_PART (funnel_b,'_',1) = '14' THEN 'Code trafficked post retirement' ELSE '' END AS position_14b,
       
               CASE WHEN SPLIT_PART (region_a,'_',1) = '15' THEN SPLIT_PART (region_a,'_',2) 
                    WHEN SPLIT_PART (region_b,'_',1) = '15' THEN SPLIT_PART (region_b,'_',2) ELSE '' 
               END AS region,
            
               CASE WHEN SPLIT_PART (region_a,'_',1) = '15' AND SPLIT_PART (region_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (region_a,'_',1) = '15' AND SPLIT_PART (LOWER(region_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                       FROM taxonomy.field_value_code_details_2024)
                                                                                                       THEN 'Code does not exist' 
                    WHEN SPLIT_PART (region_a,'_',1) = '15' AND SPLIT_PART (LOWER(region_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                       FROM taxonomy.field_value_code_details_2024
                                                                                                       WHERE field_category = 'Region')
                                                                                                       THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_15a,
               CASE WHEN SPLIT_PART (region_b,'_',1) = '15' THEN 'Code trafficked post retirement' ELSE '' END AS position_15b

        FROM taxonomy.prisma_display_camp_initial_2024)      
      
  WHERE incorrect_pos <> '';

  --------------------------------------------------------------------------------------------------------------------------------------------------------------------

  CREATE TABLE taxonomy.prisma_display_camp_item_pos_2024
  AS SELECT DISTINCT item, incorrect_pos
  FROM taxonomy.prisma_display_camp_initial_2024;

  --------------------------------------------------------------------------------------------------------------------------------------------------------------------

  GRANT ALL ON taxonomy.prisma_display_camp_raw_2024 TO PUBLIC;
  GRANT ALL ON taxonomy.prisma_display_camp_initial_2024 TO PUBLIC;
  GRANT ALL ON taxonomy.prisma_display_camp_final_2024 TO PUBLIC;
  GRANT ALL ON taxonomy.prisma_display_camp_item_pos_2024 TO PUBLIC;


  insert into taxonomy.Errors_Campaign(
  item_start_date,
         prisma_client_name,
         prisma_product_name,
         prisma_campaign_number,
         item,
         item_field,
         channel,
         lob,
         investment_stakeholder,
         planner_buyer,
         desired_delimiter,
         actual_delimiter,
         delimiter_count_status,
         managing_team,
         position_1,
         client,
         position_2,
         product,
         position_3,
         digital_estimate_no,
         position_4,
         client_initiative,
         position_5,
         campaign_initiative,
         position_6,
         funded_by,
         position_7,
         date_range,
         position_9,
         year,
         position_10,
         broadcast_vs_calendar,
         position_11,
         platform,
         position_12,
         objective,
         position_13,
         funnel,
         position_14,
         region,
         position_15,
         date_loaded)

  SELECT item_start_date,
         client_name,
         product_name,
         campaign_id,
         item,
         item_field,
         channel,
         lob,
         investment_stakeholder,
         planner_buyer,
         desired_delimiter,
         actual_delimiter,
         delimiter_count_status,
         managing_team,
         position_1,
         client,
         position_2,
         product,
         position_3,
         digital_estimate_no,
         position_4,
         client_initiative,
         position_5,
         campaign_initiative,
         position_6,
         funded_by,
         position_7,
         date_range,
         position_9,
         year,
         position_10,
         broadcast_vs_calendar,
         position_11,
         platform,
         position_12,
         objective,
         position_13,
         funnel,
         position_14,
         region,
         position_15,
         current_date
  FROM taxonomy.prisma_display_camp_final_2024
  ORDER BY 5,1;
END;
$$;


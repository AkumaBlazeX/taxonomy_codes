CREATE OR REPLACE PROCEDURE taxonomy.txvw_display_placement_procedure()
LANGUAGE plpgsql
AS $$
BEGIN
  DROP TABLE IF EXISTS taxonomy.display_plc_raw_2024;
  DROP TABLE IF EXISTS taxonomy.display_plc_final_2024 CASCADE;
  DROP VIEW IF EXISTS taxonomy.display_plc_initial_2024; 
  DROP TABLE IF EXISTS taxonomy.display_plc_item_pos_2024;

  --------------------------------------------------------------------------------------------------------------------------------------------------------------

  CREATE TABLE taxonomy.display_plc_raw_2024 
  AS
  SELECT T10.date AS item_start_date,
         T6.date AS item_latest_date,
         T6.advertiser_id,
         T6.advertiser_name,
         T6.campaign_id, 
         T6.campaign_name,
         T6.placement_id,
         T6.placement_name,
         T6.impressions,
         T6.spend 
  FROM (SELECT date, 
               advertiser_id,
               advertiser_name,
               campaign_id, 
               campaign_name,
               placement_id,
               placement_name,
               SUM(impressions) AS impressions,
               SUM(spend) AS spend 
        FROM (SELECT T4.*, ROW_NUMBER() OVER (PARTITION BY placement_id ORDER BY date DESC, upload_id DESC) AS row_num   
              FROM (SELECT date,
                           advertiser_id,
                           BTRIM(advertiser_name) AS advertiser_name,
                           campaign_id,
                           BTRIM(campaign_name) AS campaign_name,
                           placement_id,
                           BTRIM( REPLACE(placement_name,CHR(160),' ')) AS placement_name,
                           upload_id,
                           SUM(COALESCE(impressions,0)) AS impressions,
                           SUM(COALESCE(spend,0)) AS spend   
                    FROM taxonomy.dcm_media_overall
                    WHERE placement_id IN (SELECT placement_id FROM
                                          (SELECT placement_id, date FROM
                                          (SELECT T1.*, ROW_NUMBER() OVER (PARTITION BY placement_id ORDER BY date) AS dt_row
                                           FROM
                                          (SELECT DISTINCT placement_id, date
                                           FROM taxonomy.dcm_media_overall WHERE date >= DATE_TRUNC('quarter', CURRENT_DATE)) T1) T2
                                           WHERE dt_row = 1) T3
                                           )
                    AND placement_name IS NOT NULL
                    AND placement_name <> ''                       
                    GROUP BY 1,2,3,4,5,6,7,8) T4) T5
        WHERE row_num = 1
        GROUP BY 1,2,3,4,5,6,7) T6
         
  LEFT JOIN    
            
  (SELECT placement_id, date FROM
  (SELECT placement_id, date FROM
  (SELECT T7.*, ROW_NUMBER() OVER (PARTITION BY placement_id ORDER BY date) AS dt_row
   FROM
  (SELECT DISTINCT placement_id, date
   FROM taxonomy.dcm_media_overall WHERE date >= DATE_TRUNC('quarter', CURRENT_DATE)) T7) T8
   WHERE dt_row = 1) T9
   ) T10
 
  ON T6.placement_id = T10.placement_id;

  ---------------------------------------------------------------------------------------------------------------------------------------------

  DELETE FROM taxonomy.display_plc_raw_2024
  WHERE advertiser_name ILIKE '%Testing, Training and Fun%'
  OR advertiser_name ILIKE '%Search%'
  OR advertiser_name ILIKE '%Social%'
  OR campaign_name LIKE 'L$_%' ESCAPE '$'
  OR campaign_name LIKE 'S$_%' ESCAPE '$'
  OR campaign_name ILIKE 'BidManager_Campaign_DO_NOT_EDIT%'
  OR placement_name LIKE 'L$_%' ESCAPE '$'
  OR placement_name LIKE 'S$_%' ESCAPE '$'
  OR placement_name LIKE 'A$_%' ESCAPE '$'
  OR placement_name LIKE 'G$_%' ESCAPE '$'
  OR placement_name LIKE 'B$_%' ESCAPE '$';

  ------------------------------------------------------------------------------------------------------------------------------------------------------------

  ALTER TABLE taxonomy.display_plc_raw_2024 ADD COLUMN channel VARCHAR(256);
  ALTER TABLE taxonomy.display_plc_raw_2024 ADD COLUMN planner_buyer VARCHAR(MAX);

  ALTER TABLE taxonomy.display_plc_raw_2024 ADD COLUMN prisma_placement_name VARCHAR(MAX);
  ------------------------------------------------------------------------------------------------------------------------------------------------------------

  UPDATE taxonomy.display_plc_raw_2024
  SET channel = CASE WHEN LEFT(campaign_name, 2) = 'D_' THEN 'Audio'
                     WHEN LEFT(campaign_name, 2) = 'I_' THEN 'Display'
                     WHEN LEFT(campaign_name, 2) = 'V_' AND ((SPLIT_PART(campaign_name,'_',3) = 'DSX') OR (SPLIT_PART(campaign_name,'_',3) = 'DSM')) THEN 'Video - Sports'
                     WHEN LEFT(campaign_name, 2) = 'V_' THEN 'Video - Non Sports'
                     END;

  ------------------------------------------------------------------------------------------------------------------------------------------------------------

  UPDATE taxonomy.display_plc_raw_2024
  SET planner_buyer = taxonomy.prisma_display_pb_plc_t1.planner_buyer,
  prisma_placement_name=taxonomy.prisma_display_pb_plc_t1.placement_name
  FROM taxonomy.prisma_display_pb_plc_t1
  WHERE taxonomy.display_plc_raw_2024.placement_name = taxonomy.prisma_display_pb_plc_t1.placement_name;

  -------------------------------------------------------------------------------------------------------------------------------------------------------------

  CREATE VIEW taxonomy.display_plc_initial_2024 
  AS
  SELECT item_start_date,
         item_latest_date, 
         advertiser_id,
         advertiser_name,
         campaign_id,
         campaign_name,
         placement_id,   
         item,   
         item_field,
         channel,
         lob,
         CASE WHEN lob = 'ABS' AND channel = 'Audio' THEN 'Bob Hunt'
              WHEN lob = 'ABS' AND channel = 'Display' THEN 'Mark Guzik'
              WHEN lob = 'ABS' AND channel = 'Video - Sports' THEN 'Stacy Grossi'
              WHEN lob = 'ABS' AND channel = 'Video - Non Sports' THEN 'Laura Prior'
              WHEN lob = 'Corporate' AND channel = 'Audio' THEN 'Bob Hunt'
              WHEN lob = 'Corporate' AND channel = 'Display' THEN 'Mark Guzik'
              WHEN lob = 'Corporate' AND channel = 'Video - Sports' THEN 'Stacy Grossi'
              WHEN lob = 'Corporate' AND channel = 'Video - Non Sports' THEN 'Laura Prior'
              WHEN lob = 'Cricket' AND channel = 'Audio' THEN 'Bob Hunt'
              WHEN lob = 'Cricket' AND channel = 'Display' THEN 'Jackie Golden'
              WHEN lob = 'Cricket' AND channel = 'Video - Sports' THEN 'Stacy Grossi'
              WHEN lob = 'Cricket' AND channel = 'Video - Non Sports' THEN 'Laura Prior'
              WHEN lob = 'Fiber' AND channel = 'Audio' THEN 'Bob Hunt'
              WHEN lob = 'Fiber' AND channel = 'Display' THEN 'Matt Fomby'
              WHEN lob = 'Fiber' AND channel = 'Video - Sports' THEN 'Stacy Grossi'
              WHEN lob = 'Fiber' AND channel = 'Video - Non Sports' THEN 'Laura Prior'
              WHEN lob = 'Local Mobility' AND channel = 'Audio' THEN 'Bob Hunt'
              WHEN lob = 'Local Mobility' AND channel = 'Display' THEN 'Taylor Starkey'
              WHEN lob = 'Local Mobility' AND channel = 'Video - Sports' THEN 'Stacy Grossi'
              WHEN lob = 'Local Mobility' AND channel = 'Video - Non Sports' THEN 'Laura Prior'
              WHEN lob = 'National Mobility' AND channel = 'Audio' THEN 'Bob Hunt'
              WHEN lob = 'National Mobility' AND channel = 'Display' THEN 'Ashley Payne'
              WHEN lob = 'National Mobility' AND channel = 'Video - Sports' THEN 'Stacy Grossi'
              WHEN lob = 'National Mobility' AND channel = 'Video - Non Sports' THEN 'Laura Prior'
              WHEN lob = 'Prepaid' AND channel = 'Audio' THEN 'Bob Hunt'
              WHEN lob = 'Prepaid' AND channel = 'Display' THEN 'Jackie Golden'
              WHEN lob = 'Prepaid' AND channel = 'Video - Sports' THEN 'Stacy Grossi'
              WHEN lob = 'Prepaid' AND channel = 'Video - Non Sports' THEN 'Laura Prior'
              WHEN lob = 'Purpose' AND channel = 'Audio' THEN 'Bob Hunt'
              WHEN lob = 'Purpose' AND channel = 'Display' THEN 'Ashley Payne'
              WHEN lob = 'Purpose' AND channel = 'Video - Sports' THEN 'Stacy Grossi'
              WHEN lob = 'Purpose' AND channel = 'Video - Non Sports' THEN 'Laura Prior' 
         END AS investment_stakeholder,
         planner_buyer,
         impressions,
         spend,
         actual_delimiter,
         CASE WHEN SPLIT_PART (managing_team_a,'_',1) = '1' THEN '1,'
              WHEN SPLIT_PART (managing_team_b,'_',1) = '1' THEN '1,' ELSE '' END +
         CASE WHEN SPLIT_PART (client_a,'_',1) = '2' THEN '2,' 
              WHEN SPLIT_PART (client_b,'_',1) = '2' THEN '2,' ELSE '' END +
         CASE WHEN SPLIT_PART (product_a,'_',1) = '3' THEN '3,' 
              WHEN SPLIT_PART (product_b,'_',1) = '3' THEN '3,'
              WHEN SPLIT_PART (product_c,'_',1) = '3' THEN '3,' ELSE '' END +
         CASE WHEN SPLIT_PART (digital_estimate_no_a,'_',1) = '4' THEN '4,' 
              WHEN SPLIT_PART (digital_estimate_no_b,'_',1) = '4' THEN '4,'
              WHEN SPLIT_PART (digital_estimate_no_c,'_',1) = '4' THEN '4,' ELSE '' END +
         CASE WHEN SPLIT_PART (prisma_partner_a,'_',1) = '5' THEN '5,' 
              WHEN SPLIT_PART (prisma_partner_b,'_',1) = '5' THEN '5,' ELSE '' END +
         CASE WHEN SPLIT_PART (campaign_initiative_a,'_',1) = '6' THEN '6,' 
              WHEN SPLIT_PART (campaign_initiative_b,'_',1) = '6' THEN '6,'
              WHEN SPLIT_PART (campaign_initiative_c,'_',1) = '6' THEN '6,' 
              WHEN SPLIT_PART (campaign_initiative_d,'_',1) = '6' THEN '6,' ELSE '' END +
         CASE WHEN SPLIT_PART (ad_type_a,'_',1) = '7' THEN '7,' 
              WHEN SPLIT_PART (ad_type_b,'_',1) = '7' THEN '7,' ELSE '' END +  
         CASE WHEN SPLIT_PART (screen_type_a,'_',1) = '8' THEN '8,' 
              WHEN SPLIT_PART (screen_type_b,'_',1) = '8' THEN '8,' ELSE '' END + 
         CASE WHEN SPLIT_PART (funnel_a,'_',1) = '9' THEN '9,' 
              WHEN SPLIT_PART (funnel_b,'_',1) = '9' THEN '9,' ELSE '' END +    
         CASE WHEN SPLIT_PART (objective_a,'_',1) = '10' THEN '10,' 
              WHEN SPLIT_PART (objective_b,'_',1) = '10' THEN '10,' ELSE '' END +
         CASE WHEN SPLIT_PART (target_a,'_',1) = '11' THEN '11,' 
              WHEN SPLIT_PART (target_b,'_',1) = '11' THEN '11,' ELSE '' END +      
         CASE WHEN SPLIT_PART (demo_a,'_',1) = '12' THEN '12,' 
              WHEN SPLIT_PART (demo_b,'_',1) = '12' THEN '12,' ELSE '' END +      
         CASE WHEN SPLIT_PART (region_a,'_',1) = '13' THEN '13,' 
              WHEN SPLIT_PART (region_b,'_',1) = '13' THEN '13,' ELSE '' END +  
         CASE WHEN SPLIT_PART (market_a,'_',1) = '14' THEN '14,' 
              WHEN SPLIT_PART (market_b,'_',1) = '14' THEN '14,'
              WHEN SPLIT_PART (market_c,'_',1) = '14' THEN '14,' ELSE '' END + 
         
         CASE WHEN SPLIT_PART (unit_details_a,'_',1) = '16' THEN '16,' 
              WHEN SPLIT_PART (unit_details_b,'_',1) = '16' THEN '16,'
              WHEN SPLIT_PART (unit_details_c,'_',1) = '16' THEN '16,' ELSE '' END +  
         CASE WHEN SPLIT_PART (inventory_type_a,'_',1) = '17' THEN '17,' 
              WHEN SPLIT_PART (inventory_type_b,'_',1) = '17' THEN '17,' ELSE '' END + 
         CASE WHEN SPLIT_PART (audience_group_a,'_',1) = '18' THEN '18,' 
              WHEN SPLIT_PART (audience_group_b,'_',1) = '18' THEN '18,' ELSE '' END +       
         CASE WHEN SPLIT_PART (data_type_a,'_',1) = '19' THEN '19,' 
              WHEN SPLIT_PART (data_type_b,'_',1) = '19' THEN '19,' ELSE '' END +                    
         CASE WHEN SPLIT_PART (data_provider_a,'_',1) = '20' THEN '20,' 
              WHEN SPLIT_PART (data_provider_b,'_',1) = '20' THEN '20,' 
              WHEN SPLIT_PART (data_provider_c,'_',1) = '20' THEN '20,' ELSE '' END +      
         CASE WHEN SPLIT_PART (audience_segment_a,'_',1) = '21' THEN '21,' 
              WHEN SPLIT_PART (audience_segment_b,'_',1) = '21' THEN '21,'
              WHEN SPLIT_PART (audience_segment_c,'_',1) = '21' THEN '21,' ELSE '' END +  
        
         CASE WHEN SPLIT_PART (ad_server_identifier_a,'_',1) = '24' THEN '24,' 
              WHEN SPLIT_PART (ad_server_identifier_b,'_',1) = '24' THEN '24,' ELSE '' END + 
         CASE WHEN SPLIT_PART (cost_method_a,'_',1) = '25' THEN '25' 
              WHEN SPLIT_PART (cost_method_b,'_',1) = '25' THEN '25' ELSE '' END  +
              case when prisma_placement_name is null  then '26' else '' end   
         AS incorrect_pos,
         CASE WHEN SPLIT_PART (managing_team_a,'_',1) = '1' THEN SPLIT_PART (managing_team_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (managing_team_b,'_',1) = '1' THEN SPLIT_PART (managing_team_b,'_',2) + ' | ' ELSE '' END +
         CASE WHEN SPLIT_PART (client_a,'_',1) = '2' THEN SPLIT_PART (client_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (client_b,'_',1) = '2' THEN SPLIT_PART (client_b,'_',2) + ' | ' ELSE '' END +
         CASE WHEN SPLIT_PART (product_a,'_',1) = '3' THEN SPLIT_PART (product_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (product_b,'_',1) = '3' THEN SPLIT_PART (product_b,'_',2) + ' | '
              WHEN SPLIT_PART (product_c,'_',1) = '3' THEN SPLIT_PART (product_c,'_',2) + ' | ' ELSE '' END +
         CASE WHEN SPLIT_PART (digital_estimate_no_a,'_',1) = '4' THEN SPLIT_PART(digital_estimate_no_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (digital_estimate_no_b,'_',1) = '4' THEN SPLIT_PART(digital_estimate_no_b,'_',2) + ' | '
              WHEN SPLIT_PART (digital_estimate_no_c,'_',1) = '4' THEN SPLIT_PART(digital_estimate_no_c,'_',2) + ' | ' ELSE '' END + 
         CASE WHEN SPLIT_PART (prisma_partner_a,'_',1) = '5' THEN SPLIT_PART (prisma_partner_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (prisma_partner_b,'_',1) = '5' THEN SPLIT_PART (prisma_partner_b,'_',2) + ' | ' ELSE '' END +
         CASE WHEN SPLIT_PART (campaign_initiative_a,'_',1) = '6' THEN SPLIT_PART (campaign_initiative_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (campaign_initiative_b,'_',1) = '6' THEN SPLIT_PART (campaign_initiative_b,'_',2) + ' | '
              WHEN SPLIT_PART (campaign_initiative_c,'_',1) = '6' THEN SPLIT_PART (campaign_initiative_c,'_',2) + ' | ' 
              WHEN SPLIT_PART (campaign_initiative_d,'_',1) = '6' THEN SPLIT_PART (campaign_initiative_d,'_',2) + ' | ' ELSE '' END +
         CASE WHEN SPLIT_PART (ad_type_a,'_',1) = '7' THEN SPLIT_PART (ad_type_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (ad_type_b,'_',1) = '7' THEN SPLIT_PART (ad_type_b,'_',2) + ' | ' ELSE '' END +  
         CASE WHEN SPLIT_PART (screen_type_a,'_',1) = '8' THEN SPLIT_PART (screen_type_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (screen_type_b,'_',1) = '8' THEN SPLIT_PART (screen_type_b,'_',2) + ' | ' ELSE '' END +    
         CASE WHEN SPLIT_PART (funnel_a,'_',1) = '9' THEN SPLIT_PART (funnel_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (funnel_b,'_',1) = '9' THEN SPLIT_PART (funnel_b,'_',2) + ' | ' ELSE '' END +     
         CASE WHEN SPLIT_PART (objective_a,'_',1) = '10' THEN SPLIT_PART (objective_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (objective_b,'_',1) = '10' THEN SPLIT_PART (objective_b,'_',2) + ' | ' ELSE '' END +
         CASE WHEN SPLIT_PART (target_a,'_',1) = '11' THEN SPLIT_PART (target_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (target_b,'_',1) = '11' THEN SPLIT_PART (target_b,'_',2) + ' | ' ELSE '' END +  
         CASE WHEN SPLIT_PART (demo_a,'_',1) = '12' THEN SPLIT_PART (demo_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (demo_b,'_',1) = '12' THEN SPLIT_PART (demo_b,'_',2) + ' | ' ELSE '' END +   
         CASE WHEN SPLIT_PART (region_a,'_',1) = '13' THEN SPLIT_PART (region_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (region_b,'_',1) = '13' THEN SPLIT_PART (region_b,'_',2) + ' | ' ELSE '' END +  
         CASE WHEN SPLIT_PART (market_a,'_',1) = '14' THEN SPLIT_PART (market_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (market_b,'_',1) = '14' THEN SPLIT_PART (market_b,'_',2) + ' | '
              WHEN SPLIT_PART (market_c,'_',1) = '14' THEN SPLIT_PART (market_c,'_',2) + ' | ' ELSE '' END +  
            
         CASE WHEN SPLIT_PART (unit_details_a,'_',1) = '16' THEN SPLIT_PART (unit_details_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (unit_details_b,'_',1) = '16' THEN SPLIT_PART (unit_details_b,'_',2) + ' | '
              WHEN SPLIT_PART (unit_details_c,'_',1) = '16' THEN SPLIT_PART (unit_details_c,'_',2) + ' | ' ELSE '' END +  
         CASE WHEN SPLIT_PART (inventory_type_a,'_',1) = '17' THEN SPLIT_PART (inventory_type_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (inventory_type_b,'_',1) = '17' THEN SPLIT_PART (inventory_type_b,'_',2) + ' | ' ELSE '' END +  
         CASE WHEN SPLIT_PART (audience_group_a,'_',1) = '18' THEN SPLIT_PART (audience_group_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (audience_group_b,'_',1) = '18' THEN SPLIT_PART (audience_group_b,'_',2) + ' | ' ELSE '' END +   
         CASE WHEN SPLIT_PART (data_type_a,'_',1) = '19' THEN SPLIT_PART (data_type_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (data_type_b,'_',1) = '19' THEN SPLIT_PART (data_type_b,'_',2) + ' | ' ELSE '' END +         
         CASE WHEN SPLIT_PART (data_provider_a,'_',1) = '20' THEN SPLIT_PART (data_provider_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (data_provider_b,'_',1) = '20' THEN SPLIT_PART (data_provider_b,'_',2) + ' | '
              WHEN SPLIT_PART (data_provider_c,'_',1) = '20' THEN SPLIT_PART (data_provider_c,'_',2) + ' | ' ELSE '' END +   
         CASE WHEN SPLIT_PART (audience_segment_a,'_',1) = '21' THEN SPLIT_PART (audience_segment_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (audience_segment_b,'_',1) = '21' THEN SPLIT_PART (audience_segment_b,'_',2) + ' | '
              WHEN SPLIT_PART (audience_segment_c,'_',1) = '21' THEN SPLIT_PART (audience_segment_c,'_',2) + ' | ' ELSE '' END +  
        
         CASE WHEN SPLIT_PART (ad_server_identifier_a,'_',1) = '24' THEN SPLIT_PART (ad_server_identifier_a,'_',2) + ' | ' 
              WHEN SPLIT_PART (ad_server_identifier_b,'_',1) = '24' THEN SPLIT_PART (ad_server_identifier_b,'_',2) + ' | ' ELSE '' END + 
         CASE WHEN SPLIT_PART (cost_method_a,'_',1) = '25' THEN SPLIT_PART (cost_method_a,'_',2)
              WHEN SPLIT_PART (cost_method_b,'_',1) = '25' THEN SPLIT_PART (cost_method_b,'_',2) ELSE '' END                                                          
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
         digital_estimate_no_c,
         prisma_partner_a,                                                          
         prisma_partner_b,                                                                                                                                          
         campaign_initiative_a,                                                                                      
         campaign_initiative_b,                                                                  
         campaign_initiative_c,     
         campaign_initiative_d,                                                                                                                                    
         ad_type_a,
         ad_type_b,
         screen_type_a,
         screen_type_b,
         funnel_a,
         funnel_b,
         objective_a,
         objective_b,
         target_a,
         target_b,
         demo_a,
         demo_b,
         region_a,
         region_b,
         market_a,
         market_b,
         market_c,
         --inventory_partner_a,                                                           
         --inventory_partner_b,                                                                                                                                           
         unit_details_a,     
         unit_details_b,                                                          
         unit_details_c,                                                                                                                                        
         inventory_type_a,                                                           
         inventory_type_b,                                                                                                                                           
         audience_group_a,                                                          
         audience_group_b,                                                                                                                                           
         data_type_a,                                                           
         data_type_b,                                                                                                                                        
         data_provider_a,     
         data_provider_b,                                                          
         data_provider_c,                                                                                                                                        
         audience_segment_a,     
         audience_segment_b,                                                          
         audience_segment_c,                                                                                                                                        
         --placement_number_a,
         --placement_number_b,
         --placement_freeform_a,
         --placement_freeform_b,
         ad_server_identifier_a,
         ad_server_identifier_b,
         cost_method_a,
         cost_method_b,
         prisma_placement_name
  FROM (SELECT item_start_date,
               item_latest_date, 
               advertiser_id,
               advertiser_name,
               campaign_id,
               campaign_name,
               placement_id, 
               placement_name AS item,           
               'Placement Name' AS item_field,
               channel,
               CASE WHEN SPLIT_PART (placement_name,'_',3) = 'P65' THEN 'Prepaid'
                    WHEN SPLIT_PART (placement_name,'_',2) = 'ABU' THEN 'ABS'
                    WHEN SPLIT_PART (placement_name,'_',2) = 'ACX' THEN 'Corporate'
                    WHEN SPLIT_PART (placement_name,'_',2) = 'ACW' THEN 'Cricket'
                    WHEN SPLIT_PART (placement_name,'_',2) = 'AIB' THEN 'Fiber'
                    WHEN SPLIT_PART (placement_name,'_',2) = 'ALO' THEN 'Local Mobility'
                    WHEN SPLIT_PART (placement_name,'_',2) = 'ALH' THEN 'Local Mobility'
                    WHEN SPLIT_PART (placement_name,'_',2) = 'AMB' THEN 'National Mobility'
                    WHEN SPLIT_PART (placement_name,'_',2) = 'AOT' THEN 'National Mobility'
                    WHEN SPLIT_PART (placement_name,'_',2) = 'ATF' THEN 'National Mobility'
                    WHEN SPLIT_PART (placement_name,'_',2) = 'AUP' THEN 'Purpose'
                    WHEN SPLIT_PART (campaign_name,'_',3) = 'P65' THEN 'Prepaid'
                    WHEN SPLIT_PART (campaign_name,'_',2) = 'ABU' THEN 'ABS'
                    WHEN SPLIT_PART (campaign_name,'_',2) = 'ACX' THEN 'Corporate'
                    WHEN SPLIT_PART (campaign_name,'_',2) = 'ACW' THEN 'Cricket'
                    WHEN SPLIT_PART (campaign_name,'_',2) = 'AIB' THEN 'Fiber'
                    WHEN SPLIT_PART (campaign_name,'_',2) = 'ALO' THEN 'Local Mobility'
                    WHEN SPLIT_PART (campaign_name,'_',2) = 'ALH' THEN 'Local Mobility'
                    WHEN SPLIT_PART (campaign_name,'_',2) = 'AMB' THEN 'National Mobility'
                    WHEN SPLIT_PART (campaign_name,'_',2) = 'AOT' THEN 'National Mobility'
                    WHEN SPLIT_PART (campaign_name,'_',2) = 'ATF' THEN 'National Mobility'
                    WHEN SPLIT_PART (campaign_name,'_',2) = 'AUP' THEN 'Purpose'
               END AS lob,     
               planner_buyer, 
               regexp_count(item,'[_]') AS actual_delimiter,           
               impressions,
               spend,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',1) NOT IN (SELECT LOWER(field_code)
                                                                      FROM taxonomy.field_value_code_details_2024
                                                                      WHERE field_category = 'Managing Team') 
                                                                      THEN '1' + '_' + SPLIT_PART (placement_name,'_',1) ELSE ''
               END AS managing_team_a,                                                                                                                                                                                                 
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Managing Team'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',1))
                                            THEN '1' + '_' + SPLIT_PART (placement_name,'_',1) ELSE ''                                                                                                                                        
               END AS managing_team_b,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                      FROM taxonomy.field_value_code_details_2024
                                                                      WHERE field_category = 'Client') 
                                                                      THEN '2' + '_' + SPLIT_PART (placement_name,'_',2) ELSE ''
               END AS client_a,                                                                                                                                                                                                  
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Client'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',2))
                                            THEN '2' + '_' + SPLIT_PART (placement_name,'_',2) ELSE ''                                                     
               END AS client_b,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',3) NOT IN (SELECT LOWER(field_code)
                                                                      FROM taxonomy.field_value_code_details_2024
                                                                      WHERE field_category = 'Product') 
                                                                      THEN '3' + '_' + SPLIT_PART (placement_name,'_',3) ELSE ''
               END AS product_a,     
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',2) NOT IN (SELECT LOWER(pt_field_code)
                                                                      FROM taxonomy.pt_ch_rel_2024 
                                                                      WHERE pt_field_category = 'Client'
                                                                      AND ch_field_category = 'Product'
                                                                      AND LOWER(ch_field_code) = SPLIT_PART (LOWER(placement_name),'_',3)) 
                                                                      THEN '3' + '_' + SPLIT_PART (placement_name,'_',3) ELSE ''
               END AS product_b,                                                                                                                                                                                                 
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Product'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',3))
                                            THEN '3' + '_' + SPLIT_PART (placement_name,'_',3) ELSE ''                                                                                                                                                                                                                                 
               END AS product_c,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',4) NOT IN (SELECT LOWER(field_code)
                                                                      FROM taxonomy.field_value_code_details_2024
                                                                      WHERE field_category = 'Digital Estimate No') 
                                                                      THEN '4' + '_' + SPLIT_PART (placement_name,'_',4) ELSE ''
               END AS digital_estimate_no_a,       
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',1) NOT IN (SELECT LOWER(pt_field_code)
                                                                   FROM taxonomy.pt_ch_rel_2024 
                                                                   WHERE pt_field_category = 'Managing Team'
                                                                   AND ch_field_category = 'Digital Estimate No'
                                                                   AND LOWER(ch_field_code) = SPLIT_PART (LOWER(placement_name),'_',4)) 
                                                                   THEN '4' + '_' + SPLIT_PART (placement_name,'_',4) ELSE ''
               END AS digital_estimate_no_b,                                                                                                                                                 
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Digital Estimate No'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',4))
                                            THEN '4' + '_' + SPLIT_PART (placement_name,'_',4) ELSE ''                                                                                                                                                                                                                                                                     
               END AS digital_estimate_no_c,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',5) NOT IN (SELECT LOWER(field_code)
                                                                      FROM taxonomy.field_value_code_details_2024
                                                                      WHERE field_category = 'Prisma Partner') 
                                                                      THEN '5' + '_' + SPLIT_PART (placement_name,'_',5) ELSE ''
               END AS prisma_partner_a,                                                                                                                                                                                                   
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Prisma Partner'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',5))
                                            THEN '5' + '_' + SPLIT_PART (placement_name,'_',5) ELSE ''                                                     
               END AS prisma_partner_b,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',6) NOT IN (SELECT LOWER(field_code)
                                                                      FROM taxonomy.field_value_code_details_2024
                                                                      WHERE field_category = 'Campaign Initiative') 
                                                                      THEN '6' + '_' + SPLIT_PART (placement_name,'_',6) ELSE ''
               END AS campaign_initiative_a,                                                                                      
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',2) NOT IN (SELECT LOWER(pt_field_code)
                                                                      FROM taxonomy.pt_ch_rel_2024 
                                                                      WHERE pt_field_category = 'Client'
                                                                      AND ch_field_category = 'Campaign Initiative'
                                                                      AND LOWER(ch_field_code) = SPLIT_PART (LOWER(placement_name),'_',6)) 
                                                                      THEN '6' + '_' + SPLIT_PART (placement_name,'_',6) ELSE ''   
               END AS campaign_initiative_b,                                                                                                                                                                                                          
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Campaign Initiative'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',6))
                                            THEN '6' + '_' + SPLIT_PART (placement_name,'_',6) ELSE ''                                                                                                                                                                  
               END AS campaign_initiative_c,
               CASE WHEN lob = 'Fiber' AND SPLIT_PART (LOWER(campaign_name),'_',6) IN (SELECT LOWER(field_code)
                                                                                       FROM taxonomy.field_value_code_details_2024
                                                                                       WHERE field_category = 'Campaign Initiative')
                                       AND SPLIT_PART (LOWER(placement_name),'_',6) <> SPLIT_PART (LOWER(campaign_name),'_',6)
                                       AND (SPLIT_PART(LOWER(placement_name),'_',6)<>'hloc' and SPLIT_PART (LOWER(campaign_name),'_',6)<> 'bau')
                                       THEN '6' + '_' + SPLIT_PART (placement_name,'_',6) ELSE ''                                                                                                                                                                  
               END AS campaign_initiative_d,  
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',7) NOT IN (SELECT LOWER(field_code)
                                                                      FROM taxonomy.field_value_code_details_2024
                                                                      WHERE field_category = 'Ad Type') 
                                                                      THEN '7' + '_' + SPLIT_PART (placement_name,'_',7) ELSE ''
               END AS ad_type_a,                                                                                                                                                                                                 
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Ad Type'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',7))
                                            THEN '7' + '_' + SPLIT_PART (placement_name,'_',7) ELSE ''                                                      
               END AS ad_type_b,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',8) NOT IN (SELECT LOWER(field_code)
                                                                      FROM taxonomy.field_value_code_details_2024
                                                                      WHERE field_category = 'Screen Type') 
                                                                      THEN '8' + '_' + SPLIT_PART (placement_name,'_',8) ELSE ''
               END AS screen_type_a,                                                                                                                                                                                               
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Screen Type'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',8))
                                            THEN '8' + '_' + SPLIT_PART (placement_name,'_',8) ELSE ''                                                      
               END AS screen_type_b,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',9) NOT IN (SELECT LOWER(field_code)
                                                                       FROM taxonomy.field_value_code_details_2024
                                                                       WHERE field_category = 'Funnel') 
                                                                       THEN '9' + '_' + SPLIT_PART (placement_name,'_',9) ELSE ''
               END AS funnel_a,                                                                                                                                                                                                     
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Funnel'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',9))
                                            THEN '9' + '_' + SPLIT_PART (placement_name,'_',9) ELSE ''                                                      
               END AS funnel_b,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',10) NOT IN (SELECT LOWER(field_code)
                                                                          FROM taxonomy.field_value_code_details_2024
                                                                          WHERE field_category = 'Objective') 
                                                                          THEN '10' + '_' + SPLIT_PART (placement_name,'_',10) ELSE ''
               END AS objective_a,                                                                                                                                                                                                
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Objective'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',10))
                                            THEN '10' + '_' + SPLIT_PART (placement_name,'_',10) ELSE ''                                                      
               END AS objective_b,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',11) NOT IN (SELECT LOWER(field_code)
                                                                       FROM taxonomy.field_value_code_details_2024
                                                                       WHERE field_category = 'Target') 
                                                                       THEN '11' + '_' + SPLIT_PART (placement_name,'_',11) ELSE ''
               END AS target_a,                                                                                                                                                                                                   
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Target'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',11))
                                            THEN '11' + '_' + SPLIT_PART (placement_name,'_',11) ELSE ''                                                      
               END AS target_b,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',12) NOT IN (SELECT LOWER(field_code)
                                                                       FROM taxonomy.field_value_code_details_2024
                                                                       WHERE field_category = 'Demo') 
                                                                       THEN '12' + '_' + SPLIT_PART (placement_name,'_',12) ELSE ''
               END AS demo_a,                                                                                                                                                                                                     
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Demo'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',12))
                                            THEN '12' + '_' + SPLIT_PART (placement_name,'_',12) ELSE ''                                                      
               END AS demo_b,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',13) NOT IN (SELECT LOWER(field_code)
                                                                       FROM taxonomy.field_value_code_details_2024
                                                                       WHERE field_category = 'Region') 
                                                                       THEN '13' + '_' + SPLIT_PART (placement_name,'_',13) ELSE ''
               END AS region_a,                                                                                                                                                                                                      
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Region'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',13))
                                            THEN '13' + '_' + SPLIT_PART (placement_name,'_',13) ELSE ''                                                      
               END AS region_b,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',14) NOT IN (SELECT LOWER(field_code)
                                                                       FROM taxonomy.field_value_code_details_2024
                                                                       WHERE field_category = 'Market') 
                                                                       THEN '14' + '_' + SPLIT_PART (placement_name,'_',14) ELSE ''
               END AS market_a,     
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',13) NOT IN (SELECT LOWER(pt_field_code)
                                                                       FROM taxonomy.pt_ch_rel_2024 
                                                                       WHERE pt_field_category = 'Region'
                                                                       AND ch_field_category = 'Market'
                                                                       AND LOWER(ch_field_code) = SPLIT_PART (LOWER(placement_name),'_',14)) 
                                                                       THEN '14' + '_' + SPLIT_PART (placement_name,'_',14) ELSE ''
               END AS market_b,                                                                                                                                                                                                 
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Market'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',14))
                                            THEN '14' + '_' + SPLIT_PART (placement_name,'_',14) ELSE ''                                                                                                                                                                                                                                 
               END AS market_c,
             
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',16) NOT IN (SELECT LOWER(field_code)
                                                                       FROM taxonomy.field_value_code_details_2024
                                                                       WHERE field_category = 'Unit Details') 
                                                                       THEN '16' + '_' + SPLIT_PART (placement_name,'_',16) ELSE ''
               END AS unit_details_a,     
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',7) NOT IN (SELECT LOWER(pt_field_code)
                                                                       FROM taxonomy.pt_ch_rel_2024 
                                                                       WHERE pt_field_category = 'Ad Type'
                                                                       AND ch_field_category = 'Unit Details'
                                                                       AND LOWER(ch_field_code) = SPLIT_PART (LOWER(placement_name),'_',16)) 
                                                                       THEN '16' + '_' + SPLIT_PART (placement_name,'_',16) ELSE ''
               END AS unit_details_b,                                                                                                                                                                                                 
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Unit Details'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',16))
                                            THEN '16' + '_' + SPLIT_PART (placement_name,'_',16) ELSE ''                                                                                                                                                                                                                                 
               END AS unit_details_c,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',17) NOT IN (SELECT LOWER(field_code)
                                                                       FROM taxonomy.field_value_code_details_2024
                                                                       WHERE field_category = 'Inventory Type') 
                                                                       THEN '17' + '_' + SPLIT_PART (placement_name,'_',17) ELSE ''
               END AS inventory_type_a,                                                                                                                                                                                                      
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Inventory Type'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',17))
                                            THEN '17' + '_' + SPLIT_PART (placement_name,'_',17) ELSE ''                                                      
               END AS inventory_type_b,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',18) NOT IN (SELECT LOWER(field_code)
                                                                       FROM taxonomy.field_value_code_details_2024
                                                                       WHERE field_category = 'Audience Group') 
                                                                       THEN '18' + '_' + SPLIT_PART (placement_name,'_',18) ELSE ''
               END AS audience_group_a,                                                                                                                                                                                                    
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Audience Group'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',18))
                                            THEN '18' + '_' + SPLIT_PART (placement_name,'_',18) ELSE ''                                                     
               END AS audience_group_b,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',19) NOT IN (SELECT LOWER(field_code)
                                                                       FROM taxonomy.field_value_code_details_2024
                                                                       WHERE field_category = 'Data Type') 
                                                                       THEN '19' + '_' + SPLIT_PART (placement_name,'_',19) ELSE ''
               END AS data_type_a,                                                                                                                                                                                                  
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Data Type'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',19))
                                            THEN '19' + '_' + SPLIT_PART (placement_name,'_',19) ELSE ''                                                      
               END AS data_type_b,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',20) NOT IN (SELECT LOWER(field_code)
                                                                       FROM taxonomy.field_value_code_details_2024
                                                                       WHERE field_category = 'Data Provider') 
                                                                       THEN '20' + '_' + SPLIT_PART (placement_name,'_',20) ELSE ''
               END AS data_provider_a,     
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',19) NOT IN (SELECT LOWER(pt_field_code)
                                                                       FROM taxonomy.pt_ch_rel_2024 
                                                                       WHERE pt_field_category = 'Data Type'
                                                                       AND ch_field_category = 'Data Provider'
                                                                       AND LOWER(ch_field_code) = SPLIT_PART (LOWER(placement_name),'_',20)) 
                                                                       THEN '20' + '_' + SPLIT_PART (placement_name,'_',20) ELSE ''
               END AS data_provider_b,                                                                                                                                                                                                 
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Data Provider'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',20))
                                            THEN '20' + '_' + SPLIT_PART (placement_name,'_',20) ELSE ''                                                                                                                                                                                                                                 
               END AS data_provider_c,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',21) NOT IN (SELECT LOWER(field_code)
                                                                       FROM taxonomy.field_value_code_details_2024
                                                                       WHERE field_category = 'Audience Segment') 
                                                                       THEN '21' + '_' + SPLIT_PART (placement_name,'_',21) ELSE ''
               END AS audience_segment_a,     
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',18) NOT IN (SELECT LOWER(pt_field_code)
                                                                      FROM taxonomy.pt_ch_rel_2024 
                                                                      WHERE pt_field_category = 'Audience Group'
                                                                      AND ch_field_category = 'Audience Segment'
                                                                      AND LOWER(ch_field_code) = SPLIT_PART (LOWER(placement_name),'_',21)) 
                                                                      THEN '21' + '_' + SPLIT_PART (placement_name,'_',21) ELSE ''
               END AS audience_segment_b,                                                                                                                                                                                                  
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Audience Segment'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',21))
                                            THEN '21' + '_' + SPLIT_PART (placement_name,'_',21) ELSE ''                                                                                                                                                                                                                                 
               END AS audience_segment_c,
             
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',24) NOT IN (SELECT LOWER(field_code)
                                                                       FROM taxonomy.field_value_code_details_2024
                                                                       WHERE field_category = 'Ad Server Identifier') 
                                                                       THEN '24' + '_' + SPLIT_PART (placement_name,'_',24) ELSE ''
               END AS ad_server_identifier_a,                                                                                                                                                                                                    
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Ad Server Identifier'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',24))
                                            THEN '24' + '_' + SPLIT_PART (placement_name,'_',24) ELSE ''                                                      
               END AS ad_server_identifier_b,
               CASE WHEN SPLIT_PART (LOWER(placement_name),'_',25) NOT IN (SELECT LOWER(field_code)
                                                                       FROM taxonomy.field_value_code_details_2024
                                                                       WHERE field_category = 'Cost Method') 
                                                                       THEN '25' + '_' + SPLIT_PART (placement_name,'_',25) ELSE ''
               END AS cost_method_a,                                                                                                                                                                                                      
               CASE WHEN item_start_date > (SELECT date_retired  
                                            FROM taxonomy.codebook_date_validation
                                            WHERE field_category = 'Cost Method'
                                            AND LOWER(field_code) = SPLIT_PART (LOWER(placement_name),'_',25))
                                            THEN '25' + '_' + SPLIT_PART (placement_name,'_',25) ELSE ''                                                      
               END AS cost_method_b,
                prisma_placement_name 
                          
        FROM taxonomy.display_plc_raw_2024)

  WITH NO SCHEMA BINDING;

  -------------------------------------------------------------------------------------------------------------------------------------------------------------

  CREATE TABLE taxonomy.display_plc_final_2024 
  AS 
  SELECT item_start_date,
         item_latest_date, 
         advertiser_id,
         advertiser_name,
         campaign_id,
         campaign_name,
         placement_id,
         item, 
         item_field,
         channel,
         lob,
         investment_stakeholder,
         planner_buyer,       
         impressions,
         spend,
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
              WHEN position_4b <> '' THEN position_4b
              WHEN position_4c <> '' THEN position_4c ELSE '' 
         END AS position_4,
         prisma_partner,
         CASE WHEN position_5a <> '' THEN position_5a
              WHEN position_5b <> '' THEN position_5b ELSE '' 
         END AS position_5,
         campaign_initiative,
         CASE WHEN position_6a <> '' THEN position_6a
              WHEN position_6b <> '' THEN position_6b
              WHEN position_6c <> '' THEN position_6c 
              WHEN position_6d <> '' THEN position_6d ELSE '' 
         END AS position_6,
         ad_type,
         CASE WHEN position_7a <> '' THEN position_7a
              WHEN position_7b <> '' THEN position_7b ELSE '' 
         END AS position_7,
         screen_type,
         CASE WHEN position_8a <> '' THEN position_8a
              WHEN position_8b <> '' THEN position_8b ELSE '' 
         END AS position_8,       
         funnel,
         CASE WHEN position_9a <> '' THEN position_9a
              WHEN position_9b <> '' THEN position_9b ELSE '' 
         END AS position_9, 
         objective,
         CASE WHEN position_10a <> '' THEN position_10a
              WHEN position_10b <> '' THEN position_10b ELSE '' 
         END AS position_10,
         target,
         CASE WHEN position_11a <> '' THEN position_11a
              WHEN position_11b <> '' THEN position_11b ELSE '' 
         END AS position_11, 
         demo,
         CASE WHEN position_12a <> '' THEN position_12a
              WHEN position_12b <> '' THEN position_12b ELSE '' 
         END AS position_12,
         region,
         CASE WHEN position_13a <> '' THEN position_13a
              WHEN position_13b <> '' THEN position_13b ELSE '' 
         END AS position_13,
         market,
         CASE WHEN position_14a <> '' THEN position_14a
              WHEN position_14b <> '' THEN position_14b
              WHEN position_14c <> '' THEN position_14c ELSE '' 
         END AS position_14,
         --inventory_partner,
         --CASE WHEN position_15a <> '' THEN position_15a
         --     WHEN position_15b <> '' THEN position_15b ELSE '' 
         --END AS position_15,
         unit_details,
         CASE WHEN position_16a <> '' THEN position_16a
              WHEN position_16b <> '' THEN position_16b
              WHEN position_16c <> '' THEN position_16c ELSE '' 
         END AS position_16,
         inventory_type,
         CASE WHEN position_17a <> '' THEN position_17a
              WHEN position_17b <> '' THEN position_17b ELSE '' 
         END AS position_17,
         audience_group,
         CASE WHEN position_18a <> '' THEN position_18a
              WHEN position_18b <> '' THEN position_18b ELSE '' 
         END AS position_18,
         data_type,
         CASE WHEN position_19a <> '' THEN position_19a
              WHEN position_19b <> '' THEN position_19b ELSE '' 
         END AS position_19,
         data_provider,
         CASE WHEN position_20a <> '' THEN position_20a
              WHEN position_20b <> '' THEN position_20b
              WHEN position_20c <> '' THEN position_20c ELSE '' 
         END AS position_20,
         audience_segment,
         CASE WHEN position_21a <> '' THEN position_21a
              WHEN position_21b <> '' THEN position_21b
              WHEN position_21c <> '' THEN position_21c ELSE '' 
         END AS position_21,
         --placement_number,
         --CASE WHEN position_22a <> '' THEN position_22a
         --     WHEN position_22b <> '' THEN position_22b ELSE '' 
         --END AS position_22,
         --placement_freeform,
         --CASE WHEN position_23a <> '' THEN position_23a
         --     WHEN position_23b <> '' THEN position_23b ELSE '' 
         --END AS position_23, 
         ad_server_identifier,
         CASE WHEN position_24a <> '' THEN position_24a
              WHEN position_24b <> '' THEN position_24b ELSE '' 
         END AS position_24,
         cost_method,
         CASE WHEN position_25a <> '' THEN position_25a
              WHEN position_25b <> '' THEN position_25b ELSE '' 
         END AS position_25,
         item_present_in_prisma
  FROM (SELECT item_start_date,
               item_latest_date, 
               advertiser_id,
               advertiser_name,
               campaign_id,
               campaign_name,
               placement_id,
               item, 
               item_field,
               channel,
               lob,
               investment_stakeholder,
               planner_buyer,       
               impressions,
               spend,
               24 AS desired_delimiter,
               actual_delimiter,
               CASE WHEN actual_delimiter = 24 THEN 'Correct number of underscores'
                    WHEN actual_delimiter > 24 THEN 'Too many underscores. Do not include any underscores in freeform fields'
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
                    WHEN SPLIT_PART (digital_estimate_no_b,'_',1) = '4'  THEN SPLIT_PART(digital_estimate_no_b,'_',2)
                    WHEN SPLIT_PART (digital_estimate_no_c,'_',1) = '4'  THEN SPLIT_PART(digital_estimate_no_c,'_',2) ELSE '' 
               END AS digital_estimate_no,
            
               CASE WHEN SPLIT_PART (digital_estimate_no_a,'_',1) = '4' AND SPLIT_PART (digital_estimate_no_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (digital_estimate_no_a,'_',1) = '4' AND LENGTH(SPLIT_PART(digital_estimate_no_a,'_',2)) <> '3' THEN 'Value must have length = 3' 
                    WHEN SPLIT_PART (digital_estimate_no_a,'_',1) = '4' AND SPLIT_PART (LOWER(digital_estimate_no_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                                    FROM taxonomy.field_value_code_details_2024)
                                                                                                                                    THEN 'Code does not exist' 
                    WHEN SPLIT_PART (digital_estimate_no_a,'_',1) = '4' AND SPLIT_PART (LOWER(digital_estimate_no_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                                    FROM taxonomy.field_value_code_details_2024 
                                                                                                                                    WHERE field_category = 'Digital Estimate No')
                                                                                                                                    THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_4a,
               CASE WHEN SPLIT_PART (digital_estimate_no_b,'_',1) = '4' AND SPLIT_PART (LOWER(item),'_',1) NOT IN (SELECT LOWER(pt_field_code)
                                                                                                                    FROM taxonomy.pt_ch_rel_2024 
                                                                                                                    WHERE pt_field_category = 'Managing Team'
                                                                                                                    AND ch_field_category = 'Digital Estimate No'
                                                                                                                    AND LOWER(ch_field_code) = SPLIT_PART (LOWER(digital_estimate_no_b),'_',2))                                        
                                                                                                                    THEN 'Code exists but not a valid child' ELSE ''                     
               END AS position_4b,
               CASE WHEN SPLIT_PART (digital_estimate_no_c,'_',1) = '4' THEN 'Code trafficked post retirement' ELSE '' END AS position_4c,
       
               CASE WHEN SPLIT_PART (prisma_partner_a,'_',1) = '5' THEN SPLIT_PART (prisma_partner_a,'_',2) 
                    WHEN SPLIT_PART (prisma_partner_b,'_',1) = '5' THEN SPLIT_PART (prisma_partner_b,'_',2) ELSE '' 
               END AS prisma_partner,
            
               CASE WHEN SPLIT_PART (prisma_partner_a,'_',1) = '5' AND SPLIT_PART (prisma_partner_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (prisma_partner_a,'_',1) = '5' AND SPLIT_PART (LOWER(prisma_partner_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                          FROM taxonomy.field_value_code_details_2024)
                                                                                                                          THEN 'Code does not exist' 
                    WHEN SPLIT_PART (prisma_partner_a,'_',1) = '5' AND SPLIT_PART (LOWER(prisma_partner_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                          FROM taxonomy.field_value_code_details_2024
                                                                                                                          WHERE field_category = 'Prisma Partner')
                                                                                                                          THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_5a,
               CASE WHEN SPLIT_PART (prisma_partner_b,'_',1) = '5' THEN 'Code trafficked post retirement' ELSE '' END AS position_5b,
       
               CASE WHEN SPLIT_PART (campaign_initiative_a,'_',1) = '6' THEN SPLIT_PART (campaign_initiative_a,'_',2) 
                    WHEN SPLIT_PART (campaign_initiative_b,'_',1) = '6' THEN SPLIT_PART (campaign_initiative_b,'_',2) 
                    WHEN SPLIT_PART (campaign_initiative_c,'_',1) = '6' THEN SPLIT_PART (campaign_initiative_c,'_',2) 
                    WHEN SPLIT_PART (campaign_initiative_d,'_',1) = '6' THEN SPLIT_PART (campaign_initiative_d,'_',2) ELSE '' 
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
               CASE WHEN SPLIT_PART (campaign_initiative_d,'_',1) = '6' THEN 'Campaign Initiative hierarchical mismatch' ELSE '' END AS position_6d,
             
               CASE WHEN SPLIT_PART (ad_type_a,'_',1) = '7' THEN SPLIT_PART (ad_type_a,'_',2) 
                    WHEN SPLIT_PART (ad_type_b,'_',1) = '7' THEN SPLIT_PART (ad_type_b,'_',2) ELSE '' 
               END AS ad_type,
            
               CASE WHEN SPLIT_PART (ad_type_a,'_',1) = '7' AND SPLIT_PART (ad_type_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (ad_type_a,'_',1) = '7' AND SPLIT_PART (LOWER(ad_type_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                             FROM taxonomy.field_value_code_details_2024)
                                                                                                             THEN 'Code does not exist' 
                    WHEN SPLIT_PART (ad_type_a,'_',1) = '7' AND SPLIT_PART (LOWER(ad_type_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                             FROM taxonomy.field_value_code_details_2024
                                                                                                             WHERE field_category = 'Ad Type')
                                                                                                             THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_7a,
               CASE WHEN SPLIT_PART (ad_type_b,'_',1) = '7' THEN 'Code trafficked post retirement' ELSE '' END AS position_7b,
             
               CASE WHEN SPLIT_PART (screen_type_a,'_',1) = '8' THEN SPLIT_PART (screen_type_a,'_',2) 
                    WHEN SPLIT_PART (screen_type_b,'_',1) = '8' THEN SPLIT_PART (screen_type_b,'_',2) ELSE '' 
               END AS screen_type,
            
               CASE WHEN SPLIT_PART (screen_type_a,'_',1) = '8' AND SPLIT_PART (screen_type_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (screen_type_a,'_',1) = '8' AND SPLIT_PART (LOWER(screen_type_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                     FROM taxonomy.field_value_code_details_2024)
                                                                                                                     THEN 'Code does not exist' 
                    WHEN SPLIT_PART (screen_type_a,'_',1) = '8' AND SPLIT_PART (LOWER(screen_type_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                     FROM taxonomy.field_value_code_details_2024
                                                                                                                     WHERE field_category = 'Screen Type')
                                                                                                                     THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_8a,
               CASE WHEN SPLIT_PART (screen_type_b,'_',1) = '8' THEN 'Code trafficked post retirement' ELSE '' END AS position_8b,
             
               CASE WHEN SPLIT_PART (funnel_a,'_',1) = '9' THEN SPLIT_PART (funnel_a,'_',2) 
                    WHEN SPLIT_PART (funnel_b,'_',1) = '9' THEN SPLIT_PART (funnel_b,'_',2) ELSE '' 
               END AS funnel,
            
               CASE WHEN SPLIT_PART (funnel_a,'_',1) = '9' AND SPLIT_PART (funnel_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (funnel_a,'_',1) = '9' AND SPLIT_PART (LOWER(funnel_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                       FROM taxonomy.field_value_code_details_2024)
                                                                                                       THEN 'Code does not exist' 
                    WHEN SPLIT_PART (funnel_a,'_',1) = '9' AND SPLIT_PART (LOWER(funnel_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                       FROM taxonomy.field_value_code_details_2024
                                                                                                       WHERE field_category = 'Funnel')
                                                                                                       THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_9a,
               CASE WHEN SPLIT_PART (funnel_b,'_',1) = '9' THEN 'Code trafficked post retirement' ELSE '' END AS position_9b,
             
               CASE WHEN SPLIT_PART (objective_a,'_',1) = '10' THEN SPLIT_PART (objective_a,'_',2) 
                    WHEN SPLIT_PART (objective_b,'_',1) = '10' THEN SPLIT_PART (objective_b,'_',2) ELSE '' 
               END AS objective,
            
               CASE WHEN SPLIT_PART (objective_a,'_',1) = '10' AND SPLIT_PART (objective_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (objective_a,'_',1) = '10' AND SPLIT_PART (LOWER(objective_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                             FROM taxonomy.field_value_code_details_2024)
                                                                                                             THEN 'Code does not exist' 
                    WHEN SPLIT_PART (objective_a,'_',1) = '10' AND SPLIT_PART (LOWER(objective_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                             FROM taxonomy.field_value_code_details_2024
                                                                                                             WHERE field_category = 'Objective')
                                                                                                             THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_10a,
               CASE WHEN SPLIT_PART (objective_b,'_',1) = '10' THEN 'Code trafficked post retirement' ELSE '' END AS position_10b,
             
               CASE WHEN SPLIT_PART (target_a,'_',1) = '11' THEN SPLIT_PART (target_a,'_',2) 
                    WHEN SPLIT_PART (target_b,'_',1) = '11' THEN SPLIT_PART (target_b,'_',2) ELSE '' 
               END AS target,
            
               CASE WHEN SPLIT_PART (target_a,'_',1) = '11' AND SPLIT_PART (target_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (target_a,'_',1) = '11' AND SPLIT_PART (LOWER(target_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                           FROM taxonomy.field_value_code_details_2024)
                                                                                                           THEN 'Code does not exist' 
                    WHEN SPLIT_PART (target_a,'_',1) = '11' AND SPLIT_PART (LOWER(target_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                           FROM taxonomy.field_value_code_details_2024
                                                                                                           WHERE field_category = 'Target')
                                                                                                           THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_11a,
               CASE WHEN SPLIT_PART (target_b,'_',1) = '11' THEN 'Code trafficked post retirement' ELSE '' END AS position_11b,
             
               CASE WHEN SPLIT_PART (demo_a,'_',1) = '12' THEN SPLIT_PART (demo_a,'_',2) 
                    WHEN SPLIT_PART (demo_b,'_',1) = '12' THEN SPLIT_PART (demo_b,'_',2) ELSE '' 
               END AS demo,
            
               CASE WHEN SPLIT_PART (demo_a,'_',1) = '12' AND SPLIT_PART (demo_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (demo_a,'_',1) = '12' AND SPLIT_PART (LOWER(demo_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                       FROM taxonomy.field_value_code_details_2024)
                                                                                                       THEN 'Code does not exist' 
                    WHEN SPLIT_PART (demo_a,'_',1) = '12' AND SPLIT_PART (LOWER(demo_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                       FROM taxonomy.field_value_code_details_2024
                                                                                                       WHERE field_category = 'Demo')
                                                                                                       THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_12a,
               CASE WHEN SPLIT_PART (demo_b,'_',1) = '12' THEN 'Code trafficked post retirement' ELSE '' END AS position_12b,
             
               CASE WHEN SPLIT_PART (region_a,'_',1) = '13' THEN SPLIT_PART(region_a,'_',2) 
                    WHEN SPLIT_PART (region_b,'_',1) = '13' THEN SPLIT_PART(region_b,'_',2) ELSE '' 
               END AS region,
            
               CASE WHEN SPLIT_PART (region_a,'_',1) = '13' AND SPLIT_PART (region_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (region_a,'_',1) = '13' AND SPLIT_PART (LOWER(region_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                           FROM taxonomy.field_value_code_details_2024)
                                                                                                           THEN 'Code does not exist' 
                    WHEN SPLIT_PART (region_a,'_',1) = '13' AND SPLIT_PART (LOWER(region_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                           FROM taxonomy.field_value_code_details_2024 
                                                                                                           WHERE field_category = 'Region')
                                                                                                           THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_13a,
               CASE WHEN SPLIT_PART (region_b,'_',1) = '13' THEN 'Code trafficked post retirement' ELSE '' END AS position_13b,
             
               CASE WHEN SPLIT_PART (market_a,'_',1) = '14' THEN SPLIT_PART (market_a,'_',2) 
                    WHEN SPLIT_PART (market_b,'_',1) = '14' THEN SPLIT_PART (market_b,'_',2)
                    WHEN SPLIT_PART (market_c,'_',1) = '14' THEN SPLIT_PART (market_c,'_',2) ELSE '' 
               END AS market,
            
               CASE WHEN SPLIT_PART (market_a,'_',1) = '14' AND SPLIT_PART (market_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (market_a,'_',1) = '14' AND SPLIT_PART (LOWER(market_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                           FROM taxonomy.field_value_code_details_2024)
                                                                                                           THEN 'Code does not exist' 
                    WHEN SPLIT_PART (market_a,'_',1) = '14' AND SPLIT_PART (LOWER(market_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                           FROM taxonomy.field_value_code_details_2024 
                                                                                                           WHERE field_category = 'Market')
                                                                                                           THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_14a,                                                                                          
               CASE WHEN SPLIT_PART (market_b,'_',1) = '14' AND SPLIT_PART (LOWER(item),'_',13) NOT IN (SELECT LOWER(pt_field_code)
                                                                                                        FROM taxonomy.pt_ch_rel_2024 
                                                                                                        WHERE pt_field_category = 'Region'
                                                                                                        AND ch_field_category = 'Market'
                                                                                                        AND LOWER(ch_field_code) = SPLIT_PART (LOWER(market_b),'_',2))                                        
                                                                                                        THEN 'Code exists but not a valid child' ELSE ''                     
               END AS position_14b,
               CASE WHEN SPLIT_PART (market_c,'_',1) = '14' THEN 'Code trafficked post retirement' ELSE '' END AS position_14c,
             
             
             
               CASE WHEN SPLIT_PART (unit_details_a,'_',1) = '16' THEN SPLIT_PART (unit_details_a,'_',2) 
                    WHEN SPLIT_PART (unit_details_b,'_',1) = '16' THEN SPLIT_PART (unit_details_b,'_',2)
                    WHEN SPLIT_PART (unit_details_c,'_',1) = '16' THEN SPLIT_PART (unit_details_c,'_',2) ELSE '' 
               END AS unit_details,
            
               CASE WHEN SPLIT_PART (unit_details_a,'_',1) = '16' AND SPLIT_PART (unit_details_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (unit_details_a,'_',1) = '16' AND SPLIT_PART (LOWER(unit_details_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                       FROM taxonomy.field_value_code_details_2024)
                                                                                                                       THEN 'Code does not exist' 
                    WHEN SPLIT_PART (unit_details_a,'_',1) = '16' AND SPLIT_PART (LOWER(unit_details_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                       FROM taxonomy.field_value_code_details_2024 
                                                                                                                       WHERE field_category = 'Unit Details')
                                                                                                                       THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_16a,                                                                                          
               CASE WHEN SPLIT_PART (unit_details_b,'_',1) = '16' AND SPLIT_PART (LOWER(item),'_',7) NOT IN (SELECT LOWER(pt_field_code)
                                                                                                             FROM taxonomy.pt_ch_rel_2024 
                                                                                                             WHERE pt_field_category = 'Ad Type'
                                                                                                             AND ch_field_category = 'Unit Details'
                                                                                                             AND LOWER(ch_field_code) = SPLIT_PART (LOWER(unit_details_b),'_',2))                                        
                                                                                                             THEN 'Code exists but not a valid child' ELSE ''                     
               END AS position_16b,
               CASE WHEN SPLIT_PART (unit_details_c,'_',1) = '16' THEN 'Code trafficked post retirement' ELSE '' END AS position_16c,
             
               CASE WHEN SPLIT_PART (inventory_type_a,'_',1) = '17' THEN SPLIT_PART (inventory_type_a,'_',2) 
                    WHEN SPLIT_PART (inventory_type_b,'_',1) = '17' THEN SPLIT_PART (inventory_type_b,'_',2) ELSE '' 
               END AS inventory_type,
            
               CASE WHEN SPLIT_PART (inventory_type_a,'_',1) = '17' AND SPLIT_PART (inventory_type_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (inventory_type_a,'_',1) = '17' AND SPLIT_PART (LOWER(inventory_type_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                           FROM taxonomy.field_value_code_details_2024)
                                                                                                                           THEN 'Code does not exist' 
                    WHEN SPLIT_PART (inventory_type_a,'_',1) = '17' AND SPLIT_PART (LOWER(inventory_type_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                           FROM taxonomy.field_value_code_details_2024
                                                                                                                           WHERE field_category = 'Inventory Type')
                                                                                                                           THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_17a,
               CASE WHEN SPLIT_PART (inventory_type_b,'_',1) = '17' THEN 'Code trafficked post retirement' ELSE '' END AS position_17b,
             
               CASE WHEN SPLIT_PART (audience_group_a,'_',1) = '18' THEN SPLIT_PART (audience_group_a,'_',2) 
                    WHEN SPLIT_PART (audience_group_b,'_',1) = '18' THEN SPLIT_PART (audience_group_b,'_',2) ELSE '' 
               END AS audience_group,
            
               CASE WHEN SPLIT_PART (audience_group_a,'_',1) = '18' AND SPLIT_PART (audience_group_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (audience_group_a,'_',1) = '18' AND SPLIT_PART (LOWER(audience_group_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                           FROM taxonomy.field_value_code_details_2024)
                                                                                                                           THEN 'Code does not exist' 
                    WHEN SPLIT_PART (audience_group_a,'_',1) = '18' AND SPLIT_PART (LOWER(audience_group_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                           FROM taxonomy.field_value_code_details_2024 
                                                                                                                           WHERE field_category = 'Audience Group')
                                                                                                                           THEN 'Code exists but in the wrong field' ELSE '' 
               END AS position_18a,
               CASE WHEN SPLIT_PART (audience_group_b,'_',1) = '18' THEN 'Code trafficked post retirement' ELSE '' END AS position_18b,
             
               CASE WHEN SPLIT_PART (data_type_a,'_',1) = '19' THEN SPLIT_PART (data_type_a,'_',2) 
                    WHEN SPLIT_PART (data_type_b,'_',1) = '19' THEN SPLIT_PART (data_type_b,'_',2) ELSE '' 
               END AS data_type,
            
               CASE WHEN SPLIT_PART (data_type_a,'_',1) = '19' AND SPLIT_PART (data_type_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (data_type_a,'_',1) = '19' AND SPLIT_PART (LOWER(data_type_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                 FROM taxonomy.field_value_code_details_2024)
                                                                                                                 THEN 'Code does not exist' 
                    WHEN SPLIT_PART (data_type_a,'_',1) = '19' AND SPLIT_PART (LOWER(data_type_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                 FROM taxonomy.field_value_code_details_2024
                                                                                                                 WHERE field_category = 'Data Type')
                                                                                                                 THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_19a,
               CASE WHEN SPLIT_PART (data_type_b,'_',1) = '19' THEN 'Code trafficked post retirement' ELSE '' END AS position_19b,
             
               CASE WHEN SPLIT_PART (data_provider_a,'_',1) = '20' THEN SPLIT_PART (data_provider_a,'_',2) 
                    WHEN SPLIT_PART (data_provider_b,'_',1) = '20' THEN SPLIT_PART (data_provider_b,'_',2)
                    WHEN SPLIT_PART (data_provider_c,'_',1) = '20' THEN SPLIT_PART (data_provider_c,'_',2) ELSE '' 
               END AS data_provider,
            
               CASE WHEN SPLIT_PART (data_provider_a,'_',1) = '20' AND SPLIT_PART (data_provider_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (data_provider_a,'_',1) = '20' AND SPLIT_PART (LOWER(data_provider_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                         FROM taxonomy.field_value_code_details_2024)
                                                                                                                         THEN 'Code does not exist' 
                    WHEN SPLIT_PART (data_provider_a,'_',1) = '20' AND SPLIT_PART (LOWER(data_provider_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                         FROM taxonomy.field_value_code_details_2024 
                                                                                                                         WHERE field_category = 'Data Provider')
                                                                                                                         THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_20a,                                                                                          
               CASE WHEN SPLIT_PART (data_provider_b,'_',1) = '20' AND SPLIT_PART (LOWER(item),'_',19) NOT IN (SELECT LOWER(pt_field_code)
                                                                                                               FROM taxonomy.pt_ch_rel_2024 
                                                                                                               WHERE pt_field_category = 'Data Type'
                                                                                                               AND ch_field_category = 'Data Provider'
                                                                                                               AND LOWER(ch_field_code) = SPLIT_PART (LOWER(data_provider_b),'_',2))                                        
                                                                                                               THEN 'Code exists but not a valid child' ELSE ''                     
               END AS position_20b,
               CASE WHEN SPLIT_PART (data_provider_c,'_',1) = '20' THEN 'Code trafficked post retirement' ELSE '' END AS position_20c,
             
               CASE WHEN SPLIT_PART (audience_segment_a,'_',1) = '21' THEN SPLIT_PART (audience_segment_a,'_',2) 
                    WHEN SPLIT_PART (audience_segment_b,'_',1) = '21' THEN SPLIT_PART (audience_segment_b,'_',2)
                    WHEN SPLIT_PART (audience_segment_c,'_',1) = '21' THEN SPLIT_PART (audience_segment_c,'_',2) ELSE '' 
               END AS audience_segment,
            
               CASE WHEN SPLIT_PART (audience_segment_a,'_',1) = '21' AND SPLIT_PART (audience_segment_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (audience_segment_a,'_',1) = '21' AND SPLIT_PART (LOWER(audience_segment_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                               FROM taxonomy.field_value_code_details_2024)
                                                                                                                               THEN 'Code does not exist' 
                    WHEN SPLIT_PART (audience_segment_a,'_',1) = '21' AND SPLIT_PART (LOWER(audience_segment_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                               FROM taxonomy.field_value_code_details_2024 
                                                                                                                               WHERE field_category = 'Audience Segment')
                                                                                                                               THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_21a,                                                                                          
               CASE WHEN SPLIT_PART (audience_segment_b,'_',1) = '21' AND SPLIT_PART (LOWER(item),'_',20) NOT IN (SELECT LOWER(pt_field_code)
                                                                                                                FROM taxonomy.pt_ch_rel_2024 
                                                                                                                WHERE pt_field_category = 'Data Provider'
                                                                                                                AND ch_field_category = 'Audience Segment'
                                                                                                                AND LOWER(ch_field_code) = SPLIT_PART (LOWER(audience_segment_b),'_',2))                                        
                                                                                                                THEN 'Code exists but not a valid child' ELSE ''                     
               END AS position_21b,
               CASE WHEN SPLIT_PART (audience_segment_c,'_',1) = '21' THEN 'Code trafficked post retirement' ELSE '' END AS position_21c,
             
             
             
             
             
               CASE WHEN SPLIT_PART (ad_server_identifier_a,'_',1) = '24' THEN SPLIT_PART (ad_server_identifier_a,'_',2) 
                    WHEN SPLIT_PART (ad_server_identifier_b,'_',1) = '24' THEN SPLIT_PART (ad_server_identifier_b,'_',2) ELSE '' 
               END AS ad_server_identifier,
            
               CASE WHEN SPLIT_PART (ad_server_identifier_a,'_',1) = '24' AND SPLIT_PART (ad_server_identifier_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (ad_server_identifier_a,'_',1) = '24' AND SPLIT_PART (LOWER(ad_server_identifier_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                                       FROM taxonomy.field_value_code_details_2024)
                                                                                                                                       THEN 'Code does not exist' 
                    WHEN SPLIT_PART (ad_server_identifier_a,'_',1) = '24' AND SPLIT_PART (LOWER(ad_server_identifier_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                                       FROM taxonomy.field_value_code_details_2024
                                                                                                                                       WHERE field_category = 'Ad Server Identifier')
                                                                                                                                       THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_24a,
               CASE WHEN SPLIT_PART (ad_server_identifier_b,'_',1) = '24' THEN 'Code trafficked post retirement' ELSE '' END AS position_24b,
             
               CASE WHEN SPLIT_PART (cost_method_a,'_',1) = '25' THEN SPLIT_PART (cost_method_a,'_',2) 
                    WHEN SPLIT_PART (cost_method_b,'_',1) = '25' THEN SPLIT_PART (cost_method_b,'_',2) ELSE '' 
               END AS cost_method,
            
               CASE WHEN SPLIT_PART (cost_method_a,'_',1) = '25' AND SPLIT_PART (cost_method_a,'_',2) = '' THEN 'Field is empty'
                    WHEN SPLIT_PART (cost_method_a,'_',1) = '25' AND SPLIT_PART (LOWER(cost_method_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                     FROM taxonomy.field_value_code_details_2024)
                                                                                                                     THEN 'Code does not exist' 
                    WHEN SPLIT_PART (cost_method_a,'_',1) = '25' AND SPLIT_PART (LOWER(cost_method_a),'_',2) NOT IN (SELECT LOWER(field_code)
                                                                                                                     FROM taxonomy.field_value_code_details_2024
                                                                                                                     WHERE field_category = 'Cost Method')
                                                                                                                     THEN 'Code exists but in the wrong field' ELSE ''
               END AS position_25a,
               CASE WHEN SPLIT_PART (cost_method_b,'_',1) = '25' THEN 'Code trafficked post retirement' ELSE '' END AS position_25b,
               case when prisma_placement_name is null then 'No' else 'Yes' end as item_present_in_prisma
             
        FROM taxonomy.display_plc_initial_2024)
      
  WHERE incorrect_pos <> '';

  -------------------------------------------------------------------------------------------------------------------------------------------------------------

  CREATE TABLE taxonomy.display_plc_item_pos_2024
  AS SELECT DISTINCT item, incorrect_pos
  FROM taxonomy.display_plc_initial_2024;

  -------------------------------------------------------------------------------------------------------------------------------------------------------------

  GRANT ALL ON taxonomy.display_plc_raw_2024 TO PUBLIC;
  GRANT ALL ON taxonomy.display_plc_initial_2024 TO PUBLIC;
  GRANT ALL ON taxonomy.display_plc_final_2024 TO PUBLIC;
  GRANT ALL ON taxonomy.display_plc_item_pos_2024 TO PUBLIC;

-------------------------------------------------------------------------------------------------------------------------------------------------------------

-- For Taxonomy Report Generation

-------------------------------------------------------------------------------------------------------------------------------------------------------------

-- For ABS Report Generation
/*
SELECT CASE WHEN (SPLIT_PART (campaign_name,'_',3) = 'MBY' OR SPLIT_PART(campaign_name,'_',3) = 'DEX' OR SPLIT_PART(campaign_name,'_',3) = 'DSX') THEN 'Mobility'
            WHEN SPLIT_PART (campaign_name,'_',3) = 'NWF' THEN 'IPBB'
            WHEN SPLIT_PART (campaign_name,'_',3) = 'AVT' THEN 'AlienVault'
            WHEN SPLIT_PART (campaign_name,'_',3) = 'FRN' THEN 'FirstNet'
            WHEN SPLIT_PART (campaign_name,'_',3) = 'BVP' THEN 'BVP'
            WHEN SPLIT_PART (campaign_name,'_',3) = 'PBS' THEN 'PBS'
            WHEN SPLIT_PART (campaign_name,'_',3) = 'EMN' THEN 'STS' 
            WHEN SPLIT_PART (campaign_name,'_',3) = 'AIA' THEN 'AIA'
       END AS lob,                    
       advertiser_id,
       advertiser_name,
       campaign_id,
       campaign_name,
       placement_id,
       item,
       incorrect_pos,
       incorrect_codes
FROM taxonomy.display_plc_final_2024
WHERE lob = 'ABS';
*/
-------------------------------------------------------------------------------------------------------------------------------------------------------------
  -- Step 1: Create temp mapping table for all unique parents
  DROP TABLE IF EXISTS taxonomy.temp_parent_code_map;

  CREATE TABLE taxonomy.temp_parent_code_map AS
  SELECT DISTINCT
      cb.parent,
      fvcd.field_code  -- The actual code (e.g., BLAVITY.COM)
  FROM taxonomy.field_value_code_details_2024_new cb
  LEFT JOIN taxonomy.field_value_code_details_2024 fvcd
      ON cb.parent = fvcd.field_value
  WHERE cb.parent IS NOT NULL;


  -- Step 2: Pull the field_code and code for programmatic publishers
  DROP TABLE IF EXISTS taxonomy.temp_programmatic_publisher_codes;

  CREATE TABLE taxonomy.temp_programmatic_publisher_codes AS
  SELECT
      tpcm.field_code AS parent_code,  -- The actual code (e.g., BLAVITY.COM)
      cb.code
  FROM taxonomy.field_value_code_details_2024_new cb
  JOIN taxonomy.temp_parent_code_map tpcm
      ON cb.parent = tpcm.parent
  WHERE cb.attribute = 'Programmatic Publisher'
    AND tpcm.field_code IS NOT NULL
    AND cb.code IS NOT NULL;


  -- Step 3: Final publisher flat table
  DROP TABLE IF EXISTS taxonomy.programmatic_publisher_flat;

  CREATE TABLE taxonomy.programmatic_publisher_flat (
      publisher_code VARCHAR(200)
  );


  -- Step 4: Insert parent codes only
  INSERT INTO taxonomy.programmatic_publisher_flat (publisher_code)
  SELECT DISTINCT
      parent_code
  FROM taxonomy.temp_programmatic_publisher_codes
  WHERE parent_code IS NOT NULL;


  -- Step 5: Insert combined parent:code values
  INSERT INTO taxonomy.programmatic_publisher_flat (publisher_code)
  SELECT DISTINCT
      parent_code || ':' || code
  FROM taxonomy.temp_programmatic_publisher_codes
  WHERE parent_code IS NOT NULL
    AND code IS NOT NULL;



  -- Step 6: Create a cleaned version of display placement data
  DROP TABLE IF EXISTS taxonomy.display_prismapartner_error_correct;
  CREATE TABLE taxonomy.display_prismapartner_error_correct AS
  SELECT item_start_date,
         item_latest_date,
         advertiser_id,
         advertiser_name,
         campaign_id,
         campaign_name,
         placement_id,
         item,
         item_field,
         channel,
         lob,
         investment_stakeholder,
         planner_buyer,      
         impressions,
         spend,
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
         prisma_partner,
         position_5,
         campaign_initiative,
         position_6,
         ad_type,
         position_7,
         screen_type,
         position_8,
         funnel,
         position_9,
         objective,
         position_10,
         target,
         position_11,
         demo,
         position_12,
         region,
         position_13,
         market,
         position_14,
         unit_details,
         position_16,
         inventory_type,
         position_17,
         audience_group,
         position_18,
         data_type,
         position_19,
         data_provider,
         position_20,
         audience_segment,
         position_21,
         ad_server_identifier,
         position_24,
         cost_method,
         position_25,
         item_present_in_prisma
  FROM taxonomy.display_plc_final_2024
  WHERE campaign_name NOT ILIKE '%2024%'
  ORDER BY 8,1;

  -- Step 7: Delete records where prisma_partner is in valid publisher list
  DELETE FROM taxonomy.display_prismapartner_error_correct
  WHERE prisma_partner IN (
      SELECT publisher_code FROM taxonomy.programmatic_publisher_flat
  );

  -- Step 8: Insert the remaining error records into Errors_Placement
  INSERT INTO taxonomy.Errors_Placement(
    item_start_date,
    item_latest_date,
    advertiser_id,
    advertiser_name,
    campaign_id,
    campaign_name,
    ad_id,
    item,
    item_field,
    channel,
    lob,
    investment_stakeholder,
    planner_buyer,
    impressions,
    spend,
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
    prisma_partner,
    position_5,
    campaign_initiative,
    position_6,
    ad_type,
    position_7,
    screen_type,
    position_8,
    funnel,
    position_9,
    objective,
    position_10,
    target,
    position_11,
    demo,
    position_12,
    region,
    position_13,
    market,
    position_14,
    unit_details,
    position_16,
    inventory_type,
    position_17,
    audience_group,
    position_18,
    data_type,
    position_19,
    data_provider,
    position_20,
    audience_segment,
    position_21,
    ad_server_identifier,
    position_24,
    cost_method,
    position_25,
    item_present_in_prisma,
    date_loaded
  )
  SELECT item_start_date,
         item_latest_date,
         advertiser_id,
         advertiser_name,
         campaign_id,
         campaign_name,
         placement_id,
         item, 
         item_field,
         channel,
         lob,
         investment_stakeholder,
         planner_buyer,       
         impressions,
         spend,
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
         prisma_partner,
         position_5,
         campaign_initiative,
         position_6,
         ad_type,
         position_7,
         screen_type,
         position_8,
         funnel,
         position_9,
         objective,
         position_10,
         target,
         position_11,
         demo,
         position_12,
         region,
         position_13,
         market,
         position_14,
         unit_details,
         position_16,
         inventory_type,
         position_17,
         audience_group,
         position_18,
         data_type,
         position_19,
         data_provider,
         position_20,
         audience_segment,
         position_21,
         ad_server_identifier,
         position_24,
         cost_method,
         position_25,
         item_present_in_prisma,
         CURRENT_DATE
  FROM taxonomy.display_prismapartner_error_correct
  WHERE campaign_name ILIKE '%2025%';

  -- Step 9: Clean up temp tables
  DROP TABLE IF EXISTS taxonomy.display_prismapartner_error_correct;
  DROP TABLE IF EXISTS taxonomy.programmatic_publisher_flat;
  DROP TABLE IF EXISTS taxonomy.temp_parent_code_map;
  DROP TABLE IF EXISTS taxonomy.temp_programmatic_publisher_codes;

END;
$$;





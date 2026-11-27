-- GoogleSQL / BigQuery
-- Recuperadas y adaptadas; estimaciones y agrupación reconstruidas.
SELECT COUNT(opportunity_id) AS Total_Opportunities FROM `DataSet_CRMsales.sales_pipeline`;
SELECT deal_stage, COUNT(opportunity_id) AS Total_Opportunities, ROUND(COUNT(opportunity_id)*100.0/(SELECT COUNT(*) FROM `DataSet_CRMsales.sales_pipeline`),2) AS Percentage FROM `DataSet_CRMsales.sales_pipeline` GROUP BY deal_stage ORDER BY Total_Opportunities DESC;
SELECT opportunity_status, COUNT(*) AS Total_Opportunities, ROUND(COUNT(*)*100.0/(SELECT COUNT(*) FROM `DataSet_CRMsales.sales_pipeline`),2) AS Percentage FROM `DataSet_CRMsales.sales_pipeline` GROUP BY opportunity_status ORDER BY Total_Opportunities DESC;
SELECT SUM(close_value) AS Won_Deal_Value FROM `DataSet_CRMsales.sales_pipeline` WHERE deal_stage='Won';
SELECT ST.sales_agent, SUM(SP.close_value) AS Total_Value, DENSE_RANK() OVER(ORDER BY SUM(SP.close_value) DESC) AS Ranking FROM `DataSet_CRMsales.sales_pipeline` SP JOIN `DataSet_CRMsales.sales_teams` ST ON SP.sales_agent=ST.sales_agent WHERE SP.deal_stage='Won' GROUP BY ST.sales_agent ORDER BY Total_Value DESC, ST.sales_agent LIMIT 10;
SELECT ROUND(SUM(estimated_value),2) AS Estimated_Lost_Deal_Value FROM `DataSet_CRMsales.sales_pipeline` WHERE deal_stage='Lost';
SELECT ROUND(SUM(estimated_value),2) AS Estimated_Open_Pipeline_Value FROM `DataSet_CRMsales.sales_pipeline` WHERE deal_stage IN ('Engaging','Prospecting');

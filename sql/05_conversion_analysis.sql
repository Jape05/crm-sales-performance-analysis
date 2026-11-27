-- GoogleSQL / BigQuery
-- CTE recuperadas; ranking de volumen reconstruido.
WITH Conversion_rate AS (
 SELECT SUM(CASE WHEN deal_stage='Won' THEN 1 ELSE 0 END) AS Won_Opportunities,
 SUM(CASE WHEN deal_stage='Lost' THEN 1 ELSE 0 END) AS Lost_Opportunities FROM `DataSet_CRMsales.sales_pipeline`
)
SELECT ROUND(Won_Opportunities*1.0/(Won_Opportunities+Lost_Opportunities)*100,2) AS Win_Rate,
 ROUND(Lost_Opportunities*1.0/(Won_Opportunities+Lost_Opportunities)*100,2) AS Loss_Rate FROM Conversion_rate;
WITH Conversion_rate_by_agent AS (
 SELECT sales_agent, SUM(CASE WHEN deal_stage='Won' THEN 1 ELSE 0 END) AS Won,
 SUM(CASE WHEN deal_stage='Lost' THEN 1 ELSE 0 END) AS Lost FROM `DataSet_CRMsales.sales_pipeline` GROUP BY sales_agent
)
SELECT sales_agent, Won, Lost, ROUND(Won*1.0/(Won+Lost)*100,2) AS Win_Rate, Won+Lost AS Closed_Opportunities FROM Conversion_rate_by_agent WHERE Won+Lost>0 ORDER BY Win_Rate DESC, Closed_Opportunities DESC;
SELECT sales_agent, COUNT(opportunity_id) AS Closed_Opportunities FROM `DataSet_CRMsales.sales_pipeline` WHERE deal_stage IN ('Won','Lost') GROUP BY sales_agent ORDER BY Closed_Opportunities DESC, sales_agent LIMIT 10;

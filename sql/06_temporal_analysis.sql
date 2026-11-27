-- GoogleSQL / BigQuery
-- Consultas aportadas: strftime sustituido por FORMAT_DATE; orden por Period.
SELECT FORMAT_DATE('%Y-%m',close_date) AS Period, SUM(close_value) AS Total_Value FROM `DataSet_CRMsales.sales_pipeline` WHERE deal_stage='Won' GROUP BY Period ORDER BY Period;
SELECT FORMAT_DATE('%Y-%m',close_date) AS Period, SUM(CASE WHEN deal_stage='Won' THEN 1 ELSE 0 END) AS Won_Opportunities, SUM(CASE WHEN deal_stage='Lost' THEN 1 ELSE 0 END) AS Loss_Opportunities FROM `DataSet_CRMsales.sales_pipeline` WHERE deal_stage IN ('Won','Lost') GROUP BY Period ORDER BY Period;
SELECT MIN(close_date) AS First_Close, MAX(close_date) AS Last_Close FROM `DataSet_CRMsales.sales_pipeline`;
WITH Monthly_Conversion_Rate AS (
 SELECT FORMAT_DATE('%Y-%m',close_date) AS Period, SUM(CASE WHEN deal_stage='Won' THEN 1 ELSE 0 END) AS Won_Opportunities, SUM(CASE WHEN deal_stage='Lost' THEN 1 ELSE 0 END) AS Loss_Opportunities FROM `DataSet_CRMsales.sales_pipeline` WHERE deal_stage IN ('Won','Lost') GROUP BY Period
)
SELECT Period, Won_Opportunities, Loss_Opportunities, ROUND(Won_Opportunities*1.0/(Won_Opportunities+Loss_Opportunities)*100,2) AS Win_Rate FROM Monthly_Conversion_Rate ORDER BY Period;

-- GoogleSQL / BigQuery
-- Reconstrucción: inspección de tablas disponibles (pipeline definitivo)
SELECT * FROM `DataSet_CRMsales.sales_pipeline` LIMIT 20;
SELECT * FROM `DataSet_CRMsales.accounts` LIMIT 20;
SELECT * FROM `DataSet_CRMsales.products`;
SELECT * FROM `DataSet_CRMsales.sales_teams`;
SELECT 'sales_pipeline' AS Table_Name, COUNT(*) AS Total FROM `DataSet_CRMsales.sales_pipeline`
UNION ALL SELECT 'accounts', COUNT(*) FROM `DataSet_CRMsales.accounts`
UNION ALL SELECT 'products', COUNT(*) FROM `DataSet_CRMsales.products`
UNION ALL SELECT 'sales_teams', COUNT(*) FROM `DataSet_CRMsales.sales_teams`;
SELECT deal_stage, COUNT(*) AS Total FROM `DataSet_CRMsales.sales_pipeline` GROUP BY deal_stage ORDER BY Total DESC;
SELECT MIN(engage_date) AS First_Engage, MAX(engage_date) AS Last_Engage, MIN(close_date) AS First_Close, MAX(close_date) AS Last_Close FROM `DataSet_CRMsales.sales_pipeline`;

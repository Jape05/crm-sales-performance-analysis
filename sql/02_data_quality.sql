-- GoogleSQL / BigQuery
-- Reconstrucción: claves, nulos, integridad y fechas
SELECT opportunity_id, COUNT(*) AS Total FROM `DataSet_CRMsales.sales_pipeline` GROUP BY opportunity_id HAVING COUNT(*) > 1;
SELECT account, COUNT(*) AS Total FROM `DataSet_CRMsales.accounts` GROUP BY account HAVING COUNT(*) > 1;
SELECT product, COUNT(*) AS Total FROM `DataSet_CRMsales.products` GROUP BY product HAVING COUNT(*) > 1;
SELECT sales_agent, COUNT(*) AS Total FROM `DataSet_CRMsales.sales_teams` GROUP BY sales_agent HAVING COUNT(*) > 1;
SELECT COUNT(*) AS Total,
 SUM(CASE WHEN account IS NULL OR TRIM(account) = '' THEN 1 ELSE 0 END) AS Missing_Account,
 SUM(CASE WHEN engage_date IS NULL THEN 1 ELSE 0 END) AS Missing_Engage,
 SUM(CASE WHEN close_date IS NULL THEN 1 ELSE 0 END) AS Missing_Close,
 SUM(CASE WHEN close_value IS NULL THEN 1 ELSE 0 END) AS Missing_Value
FROM `DataSet_CRMsales.sales_pipeline`;
SELECT COUNT(*) AS Missing_Parent FROM `DataSet_CRMsales.accounts` WHERE subsidiary_of IS NULL;
SELECT SP.product, COUNT(*) AS Total FROM `DataSet_CRMsales.sales_pipeline` SP LEFT JOIN `DataSet_CRMsales.products` P ON SP.product=P.product WHERE P.product IS NULL GROUP BY SP.product;
SELECT SP.sales_agent, COUNT(*) AS Total FROM `DataSet_CRMsales.sales_pipeline` SP LEFT JOIN `DataSet_CRMsales.sales_teams` ST ON SP.sales_agent=ST.sales_agent WHERE ST.sales_agent IS NULL GROUP BY SP.sales_agent;
SELECT SP.account, COUNT(*) AS Total FROM `DataSet_CRMsales.sales_pipeline` SP LEFT JOIN `DataSet_CRMsales.accounts` A ON SP.account=A.account WHERE A.account IS NULL AND SP.account IS NOT NULL AND TRIM(SP.account) != '' GROUP BY SP.account;
SELECT SUM(CASE WHEN close_date < engage_date THEN 1 ELSE 0 END) AS Earlier,
 SUM(CASE WHEN close_date = engage_date THEN 1 ELSE 0 END) AS Equal_Dates,
 SUM(CASE WHEN close_date > engage_date THEN 1 ELSE 0 END) AS Later,
 SUM(CASE WHEN close_date IS NULL THEN 1 ELSE 0 END) AS Missing_Close FROM `DataSet_CRMsales.sales_pipeline`;
SELECT deal_stage, COUNT(*) AS Total,
 SUM(CASE WHEN account IS NULL OR TRIM(account) = '' THEN 1 ELSE 0 END) AS Missing_Account,
 ROUND(SUM(CASE WHEN account IS NULL OR TRIM(account) = '' THEN 1 ELSE 0 END)*100.0/COUNT(*),2) AS Missing_Within_Stage_Pct,
 ROUND(SUM(CASE WHEN account IS NULL OR TRIM(account) = '' THEN 1 ELSE 0 END)*100.0/(SELECT COUNT(*) FROM `DataSet_CRMsales.sales_pipeline`),2) AS Missing_Of_All_Pct,
 MIN(close_value) AS Min_Value, MAX(close_value) AS Max_Value, COUNT(close_value) AS Nonnull_Value
FROM `DataSet_CRMsales.sales_pipeline` GROUP BY deal_stage;

-- Si el pipeline ya está limpio, no se esperan los 1480 errores GTXPro originales.

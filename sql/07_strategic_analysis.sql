-- GoogleSQL / BigQuery
-- Consultas aportadas, adaptadas a GoogleSQL.
SELECT product, SUM(close_value) AS Total_Value FROM `DataSet_CRMsales.sales_pipeline` WHERE deal_stage='Won' GROUP BY product ORDER BY Total_Value DESC;
SELECT A.sector AS Business_Sector, SUM(SP.close_value) AS Total_Value FROM `DataSet_CRMsales.sales_pipeline` SP JOIN `DataSet_CRMsales.accounts` A ON SP.account=A.account WHERE SP.deal_stage='Won' GROUP BY A.sector ORDER BY Total_Value DESC;
SELECT account AS Client, SUM(close_value) AS Total_Value, DENSE_RANK() OVER(ORDER BY SUM(close_value) DESC) AS Ranking FROM `DataSet_CRMsales.sales_pipeline` WHERE deal_stage='Won' GROUP BY Client ORDER BY Total_Value DESC;
SELECT ST.regional_office AS regional_offices, SUM(SP.close_value) AS Total_Value FROM `DataSet_CRMsales.sales_pipeline` SP JOIN `DataSet_CRMsales.sales_teams` ST ON SP.sales_agent=ST.sales_agent WHERE SP.deal_stage='Won' GROUP BY regional_offices ORDER BY Total_Value DESC;
WITH Conversion_Rate AS (
 SELECT product, SUM(CASE WHEN deal_stage='Won' THEN 1 ELSE 0 END) AS Won, SUM(CASE WHEN deal_stage='Lost' THEN 1 ELSE 0 END) AS Loss FROM `DataSet_CRMsales.sales_pipeline` GROUP BY product
)
SELECT product, Won, Loss, ROUND(Won*1.0/(Won+Loss)*100,2) AS Win_Rate FROM Conversion_Rate WHERE Won+Loss>0 ORDER BY Win_Rate DESC;
SELECT A.office_location AS Country, SUM(SP.close_value) AS Total_Value FROM `DataSet_CRMsales.sales_pipeline` SP JOIN `DataSet_CRMsales.accounts` A ON SP.account=A.account WHERE SP.deal_stage='Won' GROUP BY Country ORDER BY Total_Value DESC;
-- Complemento reconstruido para la dona del dashboard
SELECT CASE WHEN A.office_location='United States' THEN 'United States' ELSE 'Other Countries' END AS Country_Group, SUM(SP.close_value) AS Total_Value FROM `DataSet_CRMsales.sales_pipeline` SP JOIN `DataSet_CRMsales.accounts` A ON SP.account=A.account WHERE SP.deal_stage='Won' GROUP BY Country_Group ORDER BY Total_Value DESC;

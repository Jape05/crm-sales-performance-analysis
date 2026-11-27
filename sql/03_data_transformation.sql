-- GoogleSQL / BigQuery
-- Reconstrucción no destructiva. Ejecutar SELECT y comparar antes de guardar.
-- Origen: tabla disponible, incluso si ya está transformada. Recalcula desde los ocho campos base.
WITH Normalized AS (
 SELECT opportunity_id, sales_agent,
 CASE WHEN product = 'GTXPro' THEN 'GTX Pro' ELSE product END AS product,
 account, deal_stage, engage_date, close_date, close_value
 FROM `DataSet_CRMsales.sales_pipeline`
), Product_Averages AS (
 SELECT product, ROUND(AVG(close_value),2) AS Avg_Won_Value
 FROM Normalized WHERE deal_stage='Won' GROUP BY product
)
SELECT N.*,
 CASE WHEN N.deal_stage IN ('Lost','Engaging','Prospecting') THEN P.Avg_Won_Value END AS estimated_value,
 CASE WHEN N.deal_stage='Won' THEN 'Closed Won' WHEN N.deal_stage='Lost' THEN 'Closed Lost' WHEN N.deal_stage IN ('Engaging','Prospecting') THEN 'Open' END AS opportunity_status
FROM Normalized N LEFT JOIN Product_Averages P ON N.product=P.product;
-- No sobrescribir la tabla existente; consulta de reproducción de la lógica.
-- Validación de la tabla definitiva existente:
SELECT opportunity_status, COUNT(*) AS Total, SUM(close_value) AS Observed_Value, ROUND(SUM(estimated_value),2) AS Estimated_Value FROM `DataSet_CRMsales.sales_pipeline` GROUP BY opportunity_status;

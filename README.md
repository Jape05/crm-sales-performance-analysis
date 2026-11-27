# CRM Sales Performance & Strategic Analysis

**Español** | [English](README_EN.md)

**Análisis de Datos e Inteligencia de Negocio**  
**Autor:** Jesús Perdomo  
**Tecnologías:** SQL · Google BigQuery · Looker Studio


**[Ver informe interactivo en Looker Studio](https://datastudio.google.com/reporting/e0247e6f-8f07-4b9e-b640-5f2e8107d05e)**

## 1. Resumen ejecutivo

Proyecto integral de análisis comercial de una empresa B2B de productos tecnológicos, basado en 8.800 oportunidades de un CRM. El objetivo es convertir los datos en información útil para evaluar el rendimiento comercial, la efectividad de los vendedores, las tendencias temporales y la concentración del negocio.

El flujo incluye exploración, validación, limpieza, transformación, consultas SQL y cuatro páginas de análisis en Looker Studio. Los cierres registrados abarcan del 1 de marzo al 31 de diciembre de 2017.

## 2. Objetivos de negocio

- Evaluar el volumen, estado y valor de las oportunidades comerciales.
- Medir la conversión y comparar la efectividad y carga de trabajo de los agentes.
- Identificar variaciones mensuales en valor ganado, volumen y conversión.
- Analizar productos, sectores, cuentas, oficinas regionales y concentración geográfica.
- Formular recomendaciones basadas en los resultados y sus limitaciones.

## 3. Dataset y modelo de datos

Fuente: [CRM Sales Opportunities — Maven Analytics](https://mavenanalytics.io/data-playground/crm-sales-opportunities).

| Tabla | Registros | Función | Clave lógica |
|---|---:|---|---|
| sales_pipeline | 8.800 | Oportunidades comerciales | opportunity_id |
| accounts | 85 | Empresas clientes | account |
| products | 7 | Catálogo de productos | product |
| sales_teams | 35 | Agentes y estructura comercial | sales_agent |

El diccionario original contiene 21 registros descriptivos. La tabla central pasa de ocho a diez columnas tras la transformación. Las relaciones son lógicas de uno a muchos; no se presupone que BigQuery imponga restricciones de claves.

```mermaid
erDiagram
    accounts o|--o{ sales_pipeline : account
    products ||--o{ sales_pipeline : product
    sales_teams ||--o{ sales_pipeline : sales_agent
```

`accounts.office_location` identifica la ubicación del cliente; `sales_teams.regional_office` identifica la oficina del equipo comercial. Son dimensiones diferentes.

## 4. Herramientas y metodología

- CSV: datos originales y versión transformada.
- SQL: exploración, agregaciones condicionales, JOIN, CTE, rankings y análisis temporal.
- Google BigQuery: almacenamiento y ejecución de consultas GoogleSQL.
- Looker Studio: visualización, campos calculados y consultas personalizadas para los KPIs líderes.

Flujo: CSV → exploración y calidad → transformación → BigQuery/SQL → Looker Studio → insights y recomendaciones.

## 5. Calidad de datos

| Validación | Resultado original |
|---|---:|
| IDs de oportunidad duplicados | 0 |
| Nombre GTXPro inconsistente con el catálogo | 1.480 |
| Cuenta sin asignar | 1.425 (16,19 %) |
| engage_date nula | 500 |
| close_date nula | 2.089 |
| close_value nulo | 2.089 |
| Cierre anterior o igual al contacto | 0 |
| Cierre posterior al contacto | 6.711 |
| subsidiary_of nulo | 70 de 85 |

Las cuentas ausentes corresponden a oportunidades abiertas; ninguna oportunidad ganada o perdida carece de cuenta. Los nulos de fechas y valores se interpretan según la etapa, no se imputan automáticamente. La ausencia de empresa matriz no demuestra un error. Los nombres originales `technolgy` y `Philipines` son inconsistencias ortográficas adicionales observadas; no se afirma que se hayan corregido en el CSV.

## 6. Limpieza y transformación

1. Normalización de `GTXPro` a `GTX Pro` en 1.480 registros.
2. Creación de `estimated_value`: promedio histórico de `close_value` de oportunidades Won del mismo producto, redondeado a dos decimales, asignado a Lost, Engaging y Prospecting. Se conserva `close_value` original; Lost contiene cero y las oportunidades abiertas tienen valor nulo.
3. Creación de `opportunity_status`: Won → Closed Won; Lost → Closed Lost; Engaging y Prospecting → Open.

La estimación es una referencia económica histórica, no un ingreso, una pérdida contable ni una previsión ponderada por probabilidad. El valor ganado tampoco equivale necesariamente a facturación cobrada.

## 7. Análisis SQL

| Etapa | Archivo | Contenido |
|---|---|---|
| 01 | `01_data_exploration.sql` | Estructura y recuentos |
| 02 | `02_data_quality.sql` | Claves, nulos, integridad y fechas |
| 03 | `03_data_transformation.sql` | Reproducción no destructiva de transformaciones |
| 04 | `04_commercial_performance.sql` | Volumen, valor y ranking comercial |
| 05 | `05_conversion_analysis.sql` | Conversión general y por agente |
| 06 | `06_temporal_analysis.sql` | Evolución mensual y rango de fechas |
| 07 | `07_strategic_analysis.sql` | Productos, sectores, cuentas y geografía |

Las consultas se reconstruyeron o adaptaron a GoogleSQL y el autor comprobó su ejecución en BigQuery. Las etapas 1–3 consultan la tabla disponible `DataSet_CRMsales.sales_pipeline`, ya transformada; por tanto, no reproducen automáticamente los errores históricos del CSV original. Para auditarlos se debe consultar el archivo original por separado. La etapa 3 no sobrescribe la tabla.

## 8. Dashboards y resultados

### 8.1 Commercial Performance

![Commercial Performance](dashboards/01_commercial_performance.png)

| Indicador | Resultado |
|---|---:|
| Total Opportunities | 8.800 |
| Closed Won | 4.238 (48,16 %) |
| Closed Lost | 2.473 (28,10 %) |
| Open | 2.089 (23,74 %) |
| Won Deal Value | $10.005.534 |
| Estimated Lost Deal Value | $5.935.434,90 |
| Estimated Open Pipeline Value | $4.956.858,70 |

### 8.2 Conversion & Sales Effectiveness

![Conversion & Sales Effectiveness](dashboards/02_conversion_effectiveness.png)

Win Rate = Won / (Won + Lost); Loss Rate = Lost / (Won + Lost). Se excluyen las oportunidades abiertas.

De 6.711 oportunidades cerradas, el 63,15 % se ganó y el 36,85 % se perdió. Hayden Neloms lidera la conversión (70,39 %; 152 cierres), mientras que Darcel Schlecht lidera el volumen (553 cierres; 63,11 % de conversión). Volumen y efectividad deben evaluarse conjuntamente.

### 8.3 Temporal Sales Analysis

![Temporal Sales Analysis](dashboards/03_temporal_sales_analysis.png)

Junio lidera el valor ganado ($1.338.466) y la conversión (82,84 %). Julio registra el menor valor ganado ($696.932), un descenso del 47,93 % respecto a junio. Abril registra la menor conversión (48,63 %).

Los meses de marzo, junio, septiembre y diciembre presentan conversiones de 82,07 %, 82,84 %, 79,21 % y 78,49 %. El patrón coincide con cierres trimestrales, pero diez meses no permiten demostrar estacionalidad ni causalidad.

### 8.4 Strategic Sales Analysis

![Strategic Sales Analysis](dashboards/04_strategic_sales_analysis.png)

| Indicador | Resultado |
|---|---|
| Producto líder por valor | GTX Pro — $3.510.578 |
| Sector líder | Retail — $1.867.528 |
| Cuenta líder | Kan-code — $341.455 |
| Oficina regional líder | West — $3.568.647 |
| Concentración de los tres productos líderes | 83,52 % |
| Concentración en Estados Unidos | 84,22 % |

MG Special presenta la mayor conversión (64,84 %) pero el menor valor ganado ($43.768). GTK 500 tiene una conversión del 60 % basada en solo 25 cierres. Kan-code representa el 3,41 % del valor total; esto no descarta concentración en grupos de clientes.

## 9. Recomendaciones de negocio

| Hallazgo | Acción propuesta |
|---|---|
| 36,85 % de cierres perdidos | Investigar motivos de pérdida y segmentar por producto y agente. |
| Diferencias entre volumen y conversión | Comparar prácticas comerciales controlando por cartera y complejidad de las operaciones. |
| Picos al cierre de trimestre | Contrastar con objetivos, incentivos y datos de otros años. |
| Concentración por producto y país | Evaluar riesgos y oportunidades de diversificación antes de reasignar recursos. |
| Pipeline abierto estimado | Priorizar la revisión de oportunidades y recopilar probabilidades y valores específicos por operación. |

## 10. Limitaciones

- Datos históricos de un caso de práctica; no representan una empresa actual identificada.
- Sin información suficiente sobre margen, costes, cobros, motivos de pérdida o campañas.
- La estimación por producto no refleja descuentos, cantidades ni probabilidad de cierre.
- Los rankings de conversión pueden verse afectados por tamaños de muestra y composición de la cartera.
- Los KPIs líderes obtenidos mediante consultas personalizadas con LIMIT 1 representan líderes globales; no se garantiza que se recalculen con filtros del informe.

## 11. Conclusión

El proyecto integra preparación de datos, SQL y visualización para distinguir volumen, valor y efectividad comercial. Los resultados permiten priorizar investigaciones y plantear acciones, sin confundir asociaciones descriptivas con causas demostradas.

## 12. Repositorio y acceso

Estructura del repositorio:

```text
crm-sales-performance-analysis/
├── dashboards/
├── data/
│   ├── raw/
│   └── processed/
├── sql/
├── README.md
└── README_EN.md
```

**Dashboard interactivo:** [Looker Studio](https://datastudio.google.com/reporting/e0247e6f-8f07-4b9e-b640-5f2e8107d05e).

**Datos:** fuente original Maven Analytics (enlace en la sección 3). Los CSV originales y transformados se organizan en `data/raw/` y `data/processed/`. Consultar las condiciones de uso en la fuente original.

**Reproducción:** importar las cuatro tablas en BigQuery con fechas DATE e importes numéricos; interpretar los separadores españoles del CSV transformado antes de cargarlo. Los scripts validados utilizan `DataSet_CRMsales.sales_pipeline` como tabla central. Para reproducir las validaciones previas a la limpieza, cargar primero la versión original; para reproducir los análisis finales, utilizar la versión transformada. La etapa 3 no sobrescribe la tabla.

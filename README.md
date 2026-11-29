# Campeonato Mundial de Formula 1 (1950-2024)

Proyecto final de Sistemas Gerenciales.

## Descripcion

Implementacion de un Data Warehouse para el analisis historico
de la Formula 1 mediante Azure, Terraform y Tableau.

## Arquitectura

RAW -> Bronze -> Silver -> Gold -> Tableau

- RAW: almacenamiento de los 14 archivos CSV originales.
- Bronze: carga de los siete archivos necesarios en Azure SQL.
- Silver: limpieza, normalizacion, deduplicacion y validacion.
- Gold: modelo dimensional de seis dimensiones y dos hechos.
- Tableau: dashboards interactivos para el analisis de Formula 1.

## Estructura del repositorio

- Terraform: infraestructura de Azure.
- Dataset: archivos CSV originales.
- ADF: datasets, dataflows, pipelines y servicios vinculados.
- SQL: estructuras de las capas y vistas auxiliares.
- Gold_CSV: datos procesados para Tableau.

## Resultados de Gold

| Tabla | Registros |
|---|---:|
| dim_circuit | 77 |
| dim_constructor | 212 |
| dim_date | 27394 |
| dim_driver | 861 |
| dim_race | 1125 |
| dim_status | 139 |
| fact_race_results | 26735 |
| fact_pit_stops | 11362 |
| Total | 67905 |

## Seguridad

Las credenciales y los archivos de estado de Terraform
no se incluyen intencionalmente en el repositorio.

El informe PDF y el libro empaquetado de Tableau se
entregan por separado.

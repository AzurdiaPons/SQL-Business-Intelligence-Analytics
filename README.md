# SQL Business Intelligence Analytics (AdventureWorks)

## Descripción del Proyecto
Este repositorio contiene una suite de consultas SQL avanzadas desarrolladas para transformar datos crudos del esquema `AdventureWorks` en **insights de negocio estratégicos**. 

El objetivo principal es demostrar habilidades en la limpieza de datos, segmentación de clientes y análisis de tendencias temporales para la toma de decisiones.

## Análisis Incluidos
* **Análisis de Deserción (Churn Analysis):** Identificación de clientes inactivos (91-365 días) utilizando `CROSS JOIN` y `DATEDIFF` para campañas de reactivación.
* **Segmentación de Clientes:** Clasificación de clientes "En Riesgo" cruzada con su valor histórico de compras (LTV) para priorización de marketing.
* **Tendencias de Ventas (MoM Growth):** Análisis de crecimiento mensual utilizando `LAG()` y `COALESCE` para detectar variaciones en ingresos.
* **Ranking de Productos:** Clasificación de desempeño por categoría mediante `DENSE_RANK()`.

## Stack Tecnológico
* **Lenguaje:** T-SQL (SQL Server)
* **Técnicas Clave:** CTEs, Window Functions, Joins Multitabla, Funciones de Fecha.

## Estructura del Repositorio
- `/scripts`: Scripts SQL categorizados por tipo de análisis.

---
*Autor: Julio Gerardo Azurdia Pons | 2026*


--================================================================================
--Proyecto: Análisis de Tendencia de Ventas (Month-over-Month)
--Autor: Julio Gerardo Azurdia Pons
--Descripción: Implementación de CTEs y Window Functions (LAG) para el cálculo 
             --de variaciones mensuales en los ingresos por ventas.
             
--Objetivo: Identificar el crecimiento/decrecimiento mensual para soportar
 --         la toma de decisiones estratégicas.
--================================================================================

WITH CTE_VentasMensuales AS (
	SELECT 
	D.CalendarYear,
	D.MonthNumberOfYear,
	SUM(F.SalesAmount) AS total_ventas
FROM FactInternetSales AS F
JOIN DimDate as D on F.OrderDateKey = D.DateKey
		GROUP BY D.CalendarYear, D.MonthNumberOfYear
)

SELECT 
	CalendarYear,
	MonthNumberOfYear,
	Total_ventas,
LAG(Total_ventas) over (order by CalendarYear, MonthNumberOfYear) AS Ventas_Anterior,
	Total_ventas - Lag(Total_ventas) OVER (ORDER BY CalendarYear, MonthNumberOfYear) as Diferencia
		FROM CTE_VentasMensuales
		order by CalendarYear, MonthNumberOfYear;


/*
--------------------------------------------------------------------------------
DESCRIPCIÓN: Identificación de los 5 clientes con mayor volumen de compra 
             para optimizar programas de fidelización (filtro > 10,000).

TÉCNICAS APLICADAS:
- CTEs (Common Table Expressions)
- Agregaciones (SUM)
- JOINs

OBJETIVO: Obtener el Top 5 de clientes estratégicos para ventas.
TABLAS UTILIZADAS: FactInternetSales, DimCustomer
FECHA: 2026-07-04
--------------------------------------------------------------------------------
*/


WITH CTE_TotalPorCliente AS (
	SELECT
	F.CustomerKey, 
	C.FirstName + ' ' + C.LastName as FullName, 
	SUM(F.salesAmount) as total_Ventas
from FactInternetSales AS F
	JOIN DimCustomer as C on F.CustomerKey = C.CustomerKey
group by F.CustomerKey, C.FirstName, C.LastName
)

SELECT TOP 5 
	FullName,
	Total_Ventas
from CTE_TotalPorCliente
	where Total_Ventas > 10000
Order By total_Ventas DESC;

/*
--------------------------------------------------------------------------------
DESCRIPCIÓN: 

TÉCNICAS APLICADAS:
- CTEs
- Window Functions (DENSE_RANK, PARTITION BY)
- Agregaciones (SUM)

OBJETIVO: 
TABLAS UTILIZADAS: FactInternetSales, DimProduct, DimProductSubcategory, DimProductCategory
FECHA: 2026-07-04
--------------------------------------------------------------------------------
*/

select * from DimProduct;
SELECT * FROM FactInternetSales;
SELECT * FROM DimProductSubcategory
select * from DimProductCategory;

/*
--------------------------------------------------------------------------------
DESCRIPCIÓN: Ranking de productos más vendidos por categoría utilizando 
             Window Functions para clasificar el desempeño.

TÉCNICAS APLICADAS:
- CTEs (Common Table Expressions)
- Window Functions (DENSE_RANK, PARTITION BY)
- Agregaciones (SUM)
- JOINs multitabla

OBJETIVO: Identificar el ranking de ventas de productos por categoría.
TABLAS UTILIZADAS: FactInternetSales, DimProduct, DimProductCategory
FECHA: 2026-07-04
--------------------------------------------------------------------------------
*/

WITH CTE_Productos AS (
    SELECT
        F.ProductKey AS Clave, 
        P.EnglishProductName AS Nombre,
        C.EnglishProductCategoryName AS Categoria,
        SUM(F.SalesAmount) AS Total_VentasProducto 
    FROM FactInternetSales AS F
    JOIN DimProduct AS P ON F.ProductKey = P.ProductKey
    JOIN DimProductSubcategory AS Sub ON P.ProductSubcategoryKey = Sub.ProductSubcategoryKey
    JOIN DimProductCategory AS C ON Sub.ProductCategoryKey = C.ProductCategoryKey
    GROUP BY F.ProductKey, P.EnglishProductName, C.EnglishProductCategoryName
)
SELECT
    Clave, 
    Nombre, 
    Categoria, 
    Total_VentasProducto, 
    DENSE_RANK() OVER (PARTITION BY Categoria ORDER BY Total_VentasProducto DESC) AS Ranking
FROM CTE_Productos
ORDER BY Categoria ASC, 
Ranking ASC;


/*
--------------------------------------------------------------------------------
DESCRIPCIÓN: Identificación de clientes con inactividad superior a 1 año 
             (Análisis de Deserción/Churn).

TÉCNICAS APLICADAS:
- CTEs
- Agregaciones (MAX)
- Funciones de Fecha (DATEDIFF)
- CROSS JOIN (para fecha de referencia dinámica)

OBJETIVO: Obtener una lista de clientes para campañas de reactivación.
TABLAS UTILIZADAS: FactInternetSales, DimCustomer
FECHA: 2026-07-04
--------------------------------------------------------------------------------
*/


-- 1. Capturamos la última fecha de compra por cliente

WITH CTE_Ultimascompras AS (
    SELECT 
        CustomerKey,
        MAX(OrderDate) FechaUltima
    FROM FactInternetSales 
    Group BY CustomerKey
),

-- 2. Capturamos la última fecha de compra en toda la base (Fecha de referencia)

CTE_FechaReferencia AS (
    SELECT MAX (OrderDate) as FechaBase
    FROM FactInternetSales
    )

-- 3. Hacemos la diferencia de fecha y filtramos los inactivos
SELECT 
    C.FirstName + ' ' + C.LastName AS Cliente,
    U.FechaUltima,
    DATEDIFF(Day, U.fechaUltima, R.FechaBase) AS Días_Ultima_Compra
  FROM CTE_Ultimascompras AS U
    JOIN DimCustomer AS C On U.CustomerKey = C.CustomerKey
    CROSS JOIN CTE_FechaReferencia AS R
WHERE DATEDIFF(day, U.FechaUltima, R.FechaBase) BETWEEN 91 AND 365
   ORDER BY Días_Ultima_Compra desc;

/*
--------------------------------------------------------------------------------
DESCRIPCIÓN: Segmentación de clientes "En Riesgo" (90-365 días inactivos)
             incluyendo el valor histórico de sus compras para priorización.

TÉCNICAS APLICADAS:
- CTEs (Common Table Expressions)
- Agregaciones (MAX para fecha, SUM para ventas)
- CROSS JOIN (Comparativa global)
- Filtros de rango (BETWEEN)

OBJETIVO: Identificar clientes valiosos que han dejado de comprar recientemente 
          para campañas de reactivación enfocadas en ROI.
TABLAS UTILIZADAS: FactInternetSales, DimCustomer
FECHA: 2026-07-04
--------------------------------------------------------------------------------
*/

-- 1. Capturamos la última compra y el valor histórico total por cliente
WITH CTE_DataClientes As (
    SELECT
        CustomerKey,
        Max(OrderDate) as UltimaFecha,
        Sum(salesAmount) as VentasHistoricas
    From FactInternetSales
    Group by CustomerKey
),

-- 2. Capturamos la fecha de referencia dinámica
CTE_FechaReferencia AS (
    SELECT MAX(OrderDate) as fechaBase
FROM FactInternetSales
)
 SELECT top 5
    C.FirstName + ' ' + C.LastName as FullName, 
    U.UltimaFecha, 
    U.VentasHistoricas, 
    DATEDIFF(DAY, U.UltimaFecha, R.FechaBase) as Dias_Inactivo
FROM CTE_DataClientes AS U
    JOIN DimCustomer as C on U.CustomerKey = C.CustomerKey
CROSS JOIN CTE_FechaReferencia AS R
WHERE DATEDIFF(DAY, U.UltimaFecha, R.fechaBase) BETWEEN 91 AND 365
ORDER BY U.VentasHistoricas DESC;

/*
--------------------------------------------------------------------------------
DESCRIPCIÓN: Análisis de crecimiento mensual (MoM) para detectar tendencias 
             de ventas año con año.

TÉCNICAS APLICADAS:
- Agregaciones (SUM)
- Window Functions (LAG)
- Funciones de Fecha (YEAR, MONTH)

OBJETIVO: Identificar meses de crecimiento vs. decrecimiento.
TABLAS UTILIZADAS: FactInternetSales
FECHA: 2026-07-04
*/

select * from FactInternetSales;
select * from DimDate;

WITH CTE_VentasAño AS (
SELECT
    D.EnglishMonthName AS Mes,
    D.MonthNumberOfYear AS MesNum,
    D.CalendarYear AS Año,
SUM(F.SalesAmount) AS Total_Ventas
    FROM FactInternetSales as F
JOIN DimDate as D on F.OrderDateKey = D.DateKey
    Group by MonthNumberOfYear, D.EnglishMonthName, D.CalendarYear
)
SELECT 
    Mes,
    Año,
    Total_Ventas,
COALESCE (LAG (Total_Ventas) over (order by Año, MesNum), 0) as Ventas_anteriores,
    Total_Ventas - COALESCE (LAG (Total_Ventas) over (order by Año, MesNum), 0) as Diferencia
FROM CTE_VentasAño
    order by año, MesNum;
   


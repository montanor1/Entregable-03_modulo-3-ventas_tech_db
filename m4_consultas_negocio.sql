-- Motor utilizado: SQL Server (SSMS / VS Code mssql)
-- Proyecto: Ventas_Tech_DB | Pre-entrega 4: Extrayendo métricas clave con SQL
-- Autora: VANIA MONTANO
-- Requisito: haber ejecutado antes ventas_tech_db.sql (Checkpoint M3), que crea y carga la base.
-- Alcance: se trabaja solo sobre la tabla ventas; los productos y clientes se identifican por ID.

USE Ventas_Tech_DB;
GO

-- =====================================================================
-- Consulta 1: Resumen ejecutivo mensual
-- Propósito: total facturado, cantidad de pedidos y ticket promedio por mes.
-- Nota: con los datos del M3 todas las ventas son de marzo de 2024, por lo que devuelve una sola fila.
-- =====================================================================
SELECT
    MONTH(fecha_venta)                                   AS mes,
    SUM(cantidad * precio_unitario)                      AS total_facturado,
    COUNT(*)                                             AS cantidad_pedidos,
    CAST(AVG(cantidad * precio_unitario) AS DECIMAL(10,2)) AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;
GO

-- =====================================================================
-- Consulta 2: Ranking de productos
-- Propósito: top 5 de id_producto por total facturado, con unidades vendidas.
-- =====================================================================
SELECT TOP 5
    id_producto,
    SUM(cantidad)                   AS unidades_vendidas,
    SUM(cantidad * precio_unitario) AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;
GO

-- =====================================================================
-- Consulta 3: Clientes recurrentes
-- Propósito: clientes con más de un pedido, con cantidad de pedidos y total gastado.
-- =====================================================================
SELECT
    id_cliente,
    COUNT(*)                        AS cantidad_pedidos,
    SUM(cantidad * precio_unitario) AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;
GO

-- =====================================================================
-- Consulta 4: Productos por encima / por debajo del promedio
-- Propósito: etiquetar cada producto según su facturación frente al promedio de los
--            totales por producto (no el promedio de las filas de ventas).
-- =====================================================================
WITH totales_producto AS (
    SELECT
        id_producto,
        SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)
SELECT
    id_producto,
    total_facturado,
    CASE
        WHEN total_facturado > (SELECT AVG(total_facturado) FROM totales_producto)
            THEN 'Por encima'
        ELSE 'Por debajo'
    END AS comparacion_promedio
FROM totales_producto
ORDER BY total_facturado DESC;
GO

-- =====================================================================
-- HALLAZGOS
-- 1) El producto 1 concentra el 56% de la facturación ($3.600 de $6.444) con solo 3 unidades vendidas;
--    junto con el producto 3 suman el 77% del total y son los únicos dos que quedan por encima del promedio por producto ($1.074).
-- 2) El producto 2 es el más vendido en unidades (13), pero factura apenas $364 (6% del total):
--    el volumen de unidades no se traduce en facturación, que depende del precio de cada artículo.
-- 3) Los 5 clientes son recurrentes (todos con 2 pedidos); el cliente 1 es el que más gasta ($2.640, 41% del total),
--    así que la base compra más de una vez y el ticket promedio por pedido es de $644,40.
-- =====================================================================

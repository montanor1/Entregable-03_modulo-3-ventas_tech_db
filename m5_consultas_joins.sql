-- Motor utilizado: SQL Server (SSMS / VS Code mssql)
-- Proyecto: Ventas_Tech_DB | Pre-entrega 5: Cruzando tablas para enriquecer el análisis
-- Autor/a: VANIA MONTANO
-- Requisito: haber ejecutado antes ventas_tech_db.sql (Checkpoint M3), que crea y carga la base.

USE Ventas_Tech_DB;
GO

-- =====================================================================
-- Consulta 1: Vista base del proyecto (INNER JOIN)
-- Propósito: una sola fila por venta con fecha, cliente, ciudad, producto, categoría,
--            cantidad, precio unitario y total. Es la fuente principal para Power BI:
--            ciudad y categoría sirven para agrupar; fecha, para filtrar.
-- =====================================================================
SELECT
    v.id_venta,
    v.fecha_venta,
    c.id_cliente,
    c.nombre              AS nombre_cliente,
    c.ciudad,
    p.nombre_producto,
    cat.nombre_categoria  AS categoria,
    v.cantidad,
    v.precio_unitario,
    v.cantidad * v.precio_unitario AS total_venta
FROM ventas AS v
INNER JOIN clientes   AS c   ON v.id_cliente   = c.id_cliente
INNER JOIN productos  AS p   ON v.id_producto  = p.id_producto
INNER JOIN categorias AS cat ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta, v.id_venta;
-- Hallazgo: las 10 ventas cruzan con cliente, producto y categoría sin perder ninguna fila en el INNER JOIN y
-- suman $6.444; Computación aporta $4.950 (77%) y Buenos Aires es la ciudad que más compra ($2.640, 41%).
GO

-- =====================================================================
-- Consulta 2: Clientes sin ventas (LEFT JOIN)
-- Propósito: detectar clientes registrados que nunca compraron, para que CRM los contacte.
-- =====================================================================
SELECT
    c.nombre,
    c.email,
    c.fecha_registro
FROM clientes AS c
LEFT JOIN ventas AS v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;
-- Hallazgo: 0 de los 5 clientes registrados quedaron sin compras: todos compraron al menos una vez.
-- Para CRM significa que no hay clientes inactivos que reactivar con estos datos; el foco puede pasar a fomentar la recompra.
GO

-- =====================================================================
-- Consulta 3: Productos sin ventas (LEFT JOIN)
-- Propósito: identificar artículos del catálogo sin movimiento, para que el área de producto
--            decida si los promociona, los reprecia o los retira.
-- =====================================================================
SELECT
    p.nombre_producto,
    cat.nombre_categoria AS categoria,
    p.precio
FROM productos AS p
LEFT JOIN ventas     AS v   ON p.id_producto  = v.id_producto
LEFT JOIN categorias AS cat ON p.id_categoria = cat.id_categoria
WHERE v.id_venta IS NULL;
-- Hallazgo: 0 de los 6 productos del catálogo están sin ventas: todos tuvieron al menos un movimiento.
-- Para producto significa que no hay artículos para retirar por falta de rotación; el siguiente paso es ver cuáles rotan menos en unidades.
GO

-- =====================================================================
-- Consulta 4: Consolidado por canal (UNION ALL)
-- Propósito: comparar el monto vendido en dos períodos del mes. La columna "canal" no existe
--            en las tablas: se crea como valor literal en cada SELECT para identificar el origen.
--            Los rangos de fecha no se superponen, así que cada venta se cuenta una sola vez.
-- =====================================================================
SELECT canal, SUM(total) AS total_canal
FROM (
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Período 1 (05 al 10 de marzo)' AS canal
    FROM ventas
    WHERE fecha_venta BETWEEN '2024-03-05' AND '2024-03-10'
    UNION ALL
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Período 2 (11 al 15 de marzo)' AS canal
    FROM ventas
    WHERE fecha_venta BETWEEN '2024-03-11' AND '2024-03-15'
) AS consolidado
GROUP BY canal
ORDER BY canal;
-- Hallazgo: el período 1 vendió $3.620 (56%) y el período 2 $2.824 (44%) del total de $6.444; la primera semana
-- concentra más monto, sobre todo por la venta de 2 laptops el 05/03 ($2.400).
GO

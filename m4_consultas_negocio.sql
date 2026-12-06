-- ══════════════════════════════════════════
-- RetailPro — Consultas SQL de negocio (M4)
-- Base de datos: Ventas_Tech_DB
-- Autor: Micaela Vincenzetti
-- Fecha: 2026-12-05
-- Motor: SQL Server (SSMS)
-- ══════════════════════════════════════════

USE Ventas_Tech_DB;
GO


-- ── CONSULTA 1: Resumen ejecutivo mensual ─
-- Total facturado, cantidad de pedidos y ticket promedio por mes.
-- El total de cada venta se calcula como cantidad * precio_unitario.
-- Con los datos de M3 todas las ventas son de marzo, así que el
-- resultado tiene una sola fila (es lo esperado).
SELECT MONTH(fecha_venta)                 AS mes,
       SUM(cantidad * precio_unitario)    AS total_facturado,
       COUNT(*)                           AS cantidad_pedidos,
       AVG(cantidad * precio_unitario)    AS ticket_promedio
FROM ventas
GROUP BY MONTH(fecha_venta)
ORDER BY mes;


-- ── CONSULTA 2: Ranking de productos ──────
-- Top 5 de id_producto por total facturado, con las unidades vendidas.
SELECT TOP 5
       id_producto,
       SUM(cantidad)                      AS unidades_vendidas,
       SUM(cantidad * precio_unitario)    AS total_facturado
FROM ventas
GROUP BY id_producto
ORDER BY total_facturado DESC;


-- ── CONSULTA 3: Clientes recurrentes ──────
-- Clientes con más de un pedido, con la cantidad de pedidos y el total gastado.
-- HAVING filtra después de agrupar (WHERE no puede usar COUNT).
SELECT id_cliente,
       COUNT(*)                           AS cantidad_pedidos,
       SUM(cantidad * precio_unitario)    AS total_gastado
FROM ventas
GROUP BY id_cliente
HAVING COUNT(*) > 1
ORDER BY total_gastado DESC;


-- ── CONSULTA 4: Productos por encima/por debajo del promedio ─
-- Primero se calcula el total facturado por producto (CTE con WITH) y
-- después se lo compara contra el promedio de esos totales por producto
-- (no contra el promedio de las filas de ventas).
-- Un producto igual al promedio queda como 'Por debajo'.
WITH totales_producto AS (
    SELECT id_producto,
           SUM(cantidad * precio_unitario) AS total_facturado
    FROM ventas
    GROUP BY id_producto
)
SELECT id_producto,
       total_facturado,
       (SELECT AVG(total_facturado) FROM totales_producto) AS promedio_por_producto,
       CASE
           WHEN total_facturado > (SELECT AVG(total_facturado) FROM totales_producto)
               THEN 'Por encima'
           ELSE 'Por debajo'
       END AS posicion_vs_promedio
FROM totales_producto
ORDER BY total_facturado DESC;


-- ── HALLAZGOS ─────────────────────────────
-- 1. El producto 1 concentra el 55,9% de la facturación del período
--    ($3.600 de $6.444), y junto con el producto 3 suman el 76,8%.
--    Solo esos dos quedan por encima del promedio por producto ($1.074).
-- 2. El producto 2 es el más vendido en unidades (13), pero genera solo
--    $364 (5,6% del total): vender mucho volumen no implica facturar mucho.
-- 3. Los 5 clientes son recurrentes (todos hicieron exactamente 2 pedidos),
--    y el cliente 1 es el que más gastó ($2.640, el 41,0% del total).

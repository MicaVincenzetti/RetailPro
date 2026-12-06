-- ══════════════════════════════════════════
-- RetailPro — Consultas con JOINs (M5)
-- Base de datos: Ventas_Tech_DB
-- Autor: Micaela Vincenzetti
-- Fecha: 2026-12-05
-- Motor: SQL Server (SSMS)
-- ══════════════════════════════════════════

USE Ventas_Tech_DB;
GO


-- ── CONSULTA 1: Vista base del proyecto (INNER JOIN) ─
-- Propósito: una sola fila por venta con cliente, ciudad, producto, categoría,
-- cantidad, precio y total. Es la fuente de datos principal para Power BI.
SELECT v.id_venta,
       v.fecha_venta,
       c.id_cliente,
       c.nombre                          AS nombre_cliente,
       c.ciudad,
       p.nombre_producto,
       cat.nombre_categoria,
       v.cantidad,
       v.precio_unitario,
       v.cantidad * v.precio_unitario    AS total_venta
FROM ventas v
INNER JOIN clientes   c   ON v.id_cliente   = c.id_cliente
INNER JOIN productos  p   ON v.id_producto  = p.id_producto
INNER JOIN categorias cat ON p.id_categoria = cat.id_categoria
ORDER BY v.fecha_venta, v.id_venta;
-- Hallazgo: las 10 ventas se cruzan con cliente, producto y categoría sin perder
-- ninguna fila. Computación concentra $4.950 de los $6.444 facturados (76,8%) y
-- Buenos Aires es la ciudad que más compra ($2.640, 41% del total).


-- ── CONSULTA 2: Clientes sin ventas (LEFT JOIN) ─
-- Propósito: detectar clientes registrados que nunca compraron, para que CRM los contacte.
SELECT c.nombre,
       c.email,
       c.fecha_registro
FROM clientes c
LEFT JOIN ventas v ON c.id_cliente = v.id_cliente
WHERE v.id_venta IS NULL;
-- Hallazgo: 0 de los 5 clientes registrados nunca compraron: todos hicieron al menos una compra
-- (de hecho, 2 cada uno). CRM no tiene clientes inactivos que reactivar, por lo que el foco
-- pasa a fidelizar a los recurrentes.


-- ── CONSULTA 3: Productos sin ventas (LEFT JOIN) ─
-- Propósito: identificar artículos del catálogo sin movimiento, para que el área de producto decida.
SELECT p.nombre_producto,
       cat.nombre_categoria,
       p.precio
FROM productos p
LEFT JOIN ventas v        ON p.id_producto  = v.id_producto
LEFT JOIN categorias cat  ON p.id_categoria = cat.id_categoria
WHERE v.id_venta IS NULL;
-- Hallazgo: 0 de los 6 productos del catálogo están sin ventas: todo el catálogo tuvo movimiento.
-- Producto no tiene artículos sin rotación, pero puede revisar el de menor facturación
-- (Auriculares BT Pro, $360).


-- ── CONSULTA 4: Consolidado por canal (UNION ALL) ─
-- Propósito: totalizar la facturación por período. La columna canal no existe en
-- las tablas: se crea como valor literal en cada SELECT. Se usa UNION ALL para que
-- cada venta se cuente una sola vez, aunque coincida con otra en todos sus valores.
SELECT canal,
       SUM(total) AS total_canal
FROM (
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Marzo 1-10' AS canal
    FROM ventas
    WHERE fecha_venta < '2024-03-11'
    UNION ALL
    SELECT fecha_venta, cantidad * precio_unitario AS total, 'Marzo 11-31' AS canal
    FROM ventas
    WHERE fecha_venta >= '2024-03-11'
) AS consolidado
GROUP BY canal
ORDER BY canal;
-- Hallazgo: la primera parte de marzo facturó $3.620 (56,2%) y la segunda $2.824 (43,8%).
-- La suma da $6.444, igual al total de M4: el UNION ALL no perdió ni duplicó ventas.

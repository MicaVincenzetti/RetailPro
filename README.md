# RetailPro

Proyecto integrador del curso de Data Analyst: un sistema de análisis de ventas para RetailPro, una empresa distribuidora de tecnología. Este repositorio se va completando módulo a módulo, desde la base de datos hasta el dashboard.

## Módulo 4: consultas SQL de negocio

El archivo `m4_consultas_negocio.sql` contiene cuatro consultas sobre la tabla `ventas` de la base **Ventas_Tech_DB** (creada en el Módulo 3). Responden preguntas del equipo comercial usando funciones de agregación, `GROUP BY`, `HAVING`, `CASE WHEN` y `WITH`.

| # | Consulta | Técnicas | Resultado con los datos de M3 |
|---|---|---|---|
| 1 | Resumen ejecutivo mensual: total facturado, cantidad de pedidos y ticket promedio por mes | `SUM`, `COUNT`, `AVG`, `GROUP BY MONTH()` | Una fila (marzo): $6.444, 10 pedidos y ticket de $644,40 |
| 2 | Ranking de productos: top 5 por total facturado, con unidades vendidas | `GROUP BY`, `ORDER BY`, `TOP 5` | Productos 1, 3, 5, 6 y 2 |
| 3 | Clientes recurrentes: más de un pedido, con cantidad y total gastado | `GROUP BY`, `HAVING COUNT(*) > 1` | Los 5 clientes, con 2 pedidos cada uno |
| 4 | Productos por encima o por debajo del promedio de facturación por producto | `WITH` (CTE), subconsulta, `CASE WHEN` | Por encima: productos 1 y 3. Por debajo: 2, 4, 5 y 6 |

El total de cada venta se calcula como `cantidad * precio_unitario`. En esta etapa se trabaja con IDs; los nombres de productos y clientes se obtienen más adelante cruzando tablas con `JOIN` (Módulo 5).

### Hallazgos

- El producto 1 concentra el 55,9% de la facturación ($3.600 de $6.444), y junto con el producto 3 suman el 76,8%.
- El producto 2 es el más vendido en unidades (13), pero genera solo el 5,6% de la facturación: más volumen no implica más ingresos.
- Los 5 clientes son recurrentes y el cliente 1 es el que más gastó ($2.640, el 41% del total).

### Cómo ejecutarlo (SQL Server / SSMS)

1. Ejecutá antes el script de la base del Módulo 3 (`ventas_tech_db.sql`) para tener `Ventas_Tech_DB` cargada.
2. Abrí `m4_consultas_negocio.sql`. El script ya incluye `USE Ventas_Tech_DB;`.
3. Ejecutalo con **F5**. Se obtiene un resultado por consulta.

Si usás PostgreSQL, hay que reemplazar `MONTH(fecha_venta)` por `EXTRACT(MONTH FROM fecha_venta)` y `TOP 5` por `LIMIT 5` al final de la consulta.

**Autora:** Micaela Vincenzetti

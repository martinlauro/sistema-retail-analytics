-- ================================================
-- PROYECTO: Sistema de Análisis Comercial - Retail
-- Autor: Martin Lauro
-- Base de datos: SQL Server
-- ================================================

-- 1. CREAR BASE DE DATOS
CREATE DATABASE retail_analytics;
GO
USE retail_analytics;
GO

-- ================================================
-- 2. CREAR TABLAS
-- ================================================

CREATE TABLE categorias (
    id_categoria   INT PRIMARY KEY IDENTITY(1,1),
    nombre         VARCHAR(50) NOT NULL,
    descripcion    VARCHAR(200)
);

CREATE TABLE productos (
    id_producto    INT PRIMARY KEY IDENTITY(1,1),
    codigo         VARCHAR(20) NOT NULL UNIQUE,
    nombre         VARCHAR(100) NOT NULL,
    id_categoria   INT NOT NULL,
    precio_compra  DECIMAL(10,2) NOT NULL,
    precio_venta   DECIMAL(10,2) NOT NULL,
    stock          INT DEFAULT 0,
    FOREIGN KEY (id_categoria) REFERENCES categorias(id_categoria)
);

CREATE TABLE clientes (
    id_cliente     INT PRIMARY KEY IDENTITY(1,1),
    razon_social   VARCHAR(100) NOT NULL,
    documento      VARCHAR(20) NOT NULL UNIQUE,
    email          VARCHAR(100),
    ciudad         VARCHAR(50),
    pais           VARCHAR(50) DEFAULT 'Argentina',
    fecha_alta     DATE DEFAULT GETDATE()
);

CREATE TABLE proveedores (
    id_proveedor   INT PRIMARY KEY IDENTITY(1,1),
    razon_social   VARCHAR(100) NOT NULL,
    documento      VARCHAR(20) NOT NULL UNIQUE,
    email          VARCHAR(100),
    ciudad         VARCHAR(50),
    pais           VARCHAR(50) DEFAULT 'Argentina'
);

CREATE TABLE ventas (
    id_venta       INT PRIMARY KEY IDENTITY(1,1),
    id_cliente     INT NOT NULL,
    fecha          DATE DEFAULT GETDATE(),
    total_neto     DECIMAL(10,2),
    total_iva      DECIMAL(10,2),
    total          DECIMAL(10,2),
    estado         VARCHAR(20) DEFAULT 'Pagada',
    FOREIGN KEY (id_cliente) REFERENCES clientes(id_cliente)
);

CREATE TABLE venta_detalle (
    id_detalle     INT PRIMARY KEY IDENTITY(1,1),
    id_venta       INT NOT NULL,
    id_producto    INT NOT NULL,
    cantidad       INT NOT NULL,
    precio_venta   DECIMAL(10,2) NOT NULL,
    precio_compra  DECIMAL(10,2) NOT NULL,
    subtotal_venta AS (cantidad * precio_venta),
    subtotal_costo AS (cantidad * precio_compra),
    FOREIGN KEY (id_venta)    REFERENCES ventas(id_venta),
    FOREIGN KEY (id_producto) REFERENCES productos(id_producto)
);

CREATE TABLE pagos (
    id_pago        INT PRIMARY KEY IDENTITY(1,1),
    id_venta       INT NOT NULL,
    fecha          DATE DEFAULT GETDATE(),
    monto          DECIMAL(10,2) NOT NULL,
    medio_pago     VARCHAR(30) CHECK (medio_pago IN ('Efectivo','Transferencia','Tarjeta','Cheque')),
    FOREIGN KEY (id_venta) REFERENCES ventas(id_venta)
);

-- ================================================
-- 3. INSERTAR DATOS
-- ================================================

INSERT INTO categorias (nombre, descripcion) VALUES
('Electrónica',    'Computadoras, tablets y accesorios'),
('Oficina',        'Insumos y mobiliario de oficina'),
('Software',       'Licencias y suscripciones'),
('Servicios',      'Consultoría y capacitación');

INSERT INTO productos (codigo, nombre, id_categoria, precio_compra, precio_venta, stock) VALUES
('ELEC001', 'Notebook HP 15"',          1, 150000, 220000, 15),
('ELEC002', 'Monitor 24" Full HD',      1,  80000, 120000, 20),
('ELEC003', 'Teclado + Mouse Wireless', 1,  15000,  28000, 50),
('OFIC001', 'Silla Ergonómica',         2,  45000,  75000, 10),
('OFIC002', 'Resma A4 x500',            2,   1200,   2500, 200),
('SOFT001', 'Licencia Office 365',      3,  12000,  22000, 100),
('SOFT002', 'Antivirus Empresarial',    3,   8000,  15000, 100),
('SERV001', 'Consultoría IT (hora)',    4,   5000,  12000, 999),
('SERV002', 'Capacitación SQL',         4,   8000,  18000, 999);

INSERT INTO clientes (razon_social, documento, email, ciudad, pais) VALUES
('Grupo Techno SA',       '30-71234567-9', 'compras@techno.com',    'Buenos Aires', 'Argentina'),
('Distribuidora Norte',   '30-68456789-1', 'admin@dnorte.com',      'Córdoba',      'Argentina'),
('Servicios del Sur SRL', '30-55678901-2', 'info@sursrl.com',       'Rosario',      'Argentina'),
('Madrid Digital SL',     'B-12345678',    'compras@madriddig.com', 'Madrid',       'España'),
('Barcelona Tech SL',     'B-87654321',    'info@bcntech.com',      'Barcelona',    'España');

INSERT INTO proveedores (razon_social, documento, email, ciudad, pais) VALUES
('Importadora Central SA', '30-11111111-1', 'ventas@importcentral.com', 'Buenos Aires', 'Argentina'),
('Tech Mayorista SRL',     '30-22222222-2', 'info@techmay.com',         'Buenos Aires', 'Argentina');

INSERT INTO ventas (id_cliente, fecha, total_neto, total_iva, total, estado) VALUES
(1, '2026-03-05', 181818, 38182, 220000, 'Pagada'),
(2, '2026-03-10',  99174, 20826, 120000, 'Pagada'),
(3, '2026-03-15',  23140,  4860,  28000, 'Pagada'),
(1, '2026-03-20', 181818, 38182, 220000, 'Pagada'),
(4, '2026-03-25',  61983, 13017,  75000, 'Pagada'),
(2, '2026-04-03', 181818, 38182, 220000, 'Pagada'),
(5, '2026-04-08',  99174, 20826, 120000, 'Pagada'),
(1, '2026-04-12',  18182,  3818,  22000, 'Pagada'),
(3, '2026-04-18', 181818, 38182, 220000, 'Pagada'),
(4, '2026-04-22',  23140,  4860,  28000, 'Pagada'),
(2, '2026-04-28',  12397,  2603,  15000, 'Pagada'),
(1, '2026-05-02', 181818, 38182, 220000, 'Pagada'),
(5, '2026-05-07',  99174, 20826, 120000, 'Pagada'),
(3, '2026-05-10',  61983, 13017,  75000, 'Pagada'),
(2, '2026-05-14', 181818, 38182, 220000, 'Pendiente'),
(4, '2026-05-18',  14876,  3124,  18000, 'Pendiente');

INSERT INTO venta_detalle (id_venta, id_producto, cantidad, precio_venta, precio_compra) VALUES
(1,  1, 1, 220000, 150000),
(2,  2, 1, 120000,  80000),
(3,  3, 1,  28000,  15000),
(4,  1, 1, 220000, 150000),
(5,  4, 1,  75000,  45000),
(6,  1, 1, 220000, 150000),
(7,  2, 1, 120000,  80000),
(8,  6, 1,  22000,  12000),
(9,  1, 1, 220000, 150000),
(10, 3, 1,  28000,  15000),
(11, 7, 1,  15000,   8000),
(12, 1, 1, 220000, 150000),
(13, 2, 1, 120000,  80000),
(14, 4, 1,  75000,  45000),
(15, 1, 1, 220000, 150000),
(16, 8, 1,  18000,   5000);

INSERT INTO pagos (id_venta, fecha, monto, medio_pago) VALUES
(1,  '2026-03-05', 220000, 'Transferencia'),
(2,  '2026-03-10', 120000, 'Tarjeta'),
(3,  '2026-03-15',  28000, 'Efectivo'),
(4,  '2026-03-20', 220000, 'Transferencia'),
(5,  '2026-03-25',  75000, 'Cheque'),
(6,  '2026-04-03', 220000, 'Transferencia'),
(7,  '2026-04-08', 120000, 'Tarjeta'),
(8,  '2026-04-12',  22000, 'Efectivo'),
(9,  '2026-04-18', 220000, 'Transferencia'),
(10, '2026-04-22',  28000, 'Tarjeta'),
(11, '2026-04-28',  15000, 'Efectivo'),
(12, '2026-05-02', 220000, 'Transferencia'),
(13, '2026-05-07', 120000, 'Tarjeta'),
(14, '2026-05-10',  75000, 'Transferencia');

-- ================================================
-- 4. VIEWS
-- ================================================

GO
CREATE VIEW vw_rentabilidad AS
SELECT
    v.id_venta,
    v.fecha,
    c.razon_social,
    c.pais,
    p.nombre            AS producto,
    cat.nombre          AS categoria,
    vd.cantidad,
    vd.subtotal_venta   AS ingreso,
    vd.subtotal_costo   AS costo,
    vd.subtotal_venta - vd.subtotal_costo AS ganancia,
    CAST((vd.subtotal_venta - vd.subtotal_costo) * 100.0
         / vd.subtotal_venta AS DECIMAL(5,2)) AS margen_pct
FROM ventas v
JOIN clientes c        ON v.id_cliente   = c.id_cliente
JOIN venta_detalle vd  ON v.id_venta     = vd.id_venta
JOIN productos p       ON vd.id_producto = p.id_producto
JOIN categorias cat    ON p.id_categoria = cat.id_categoria;

GO
CREATE VIEW vw_resumen_mensual AS
SELECT
    YEAR(v.fecha)                    AS anio,
    MONTH(v.fecha)                   AS mes,
    DATENAME(MONTH, v.fecha)         AS nombre_mes,
    COUNT(DISTINCT v.id_venta)       AS cantidad_ventas,
    SUM(vd.subtotal_venta)           AS ingresos,
    SUM(vd.subtotal_costo)           AS costos,
    SUM(vd.subtotal_venta - vd.subtotal_costo) AS ganancia,
    CAST(SUM(vd.subtotal_venta - vd.subtotal_costo) * 100.0
         / SUM(vd.subtotal_venta) AS DECIMAL(5,2)) AS margen_pct
FROM ventas v
JOIN venta_detalle vd ON v.id_venta = vd.id_venta
GROUP BY YEAR(v.fecha), MONTH(v.fecha), DATENAME(MONTH, v.fecha);

-- ================================================
-- 5. CONSULTAS DE ANÁLISIS
-- ================================================

-- Ranking de productos por ganancia
SELECT
    p.nombre,
    cat.nombre              AS categoria,
    SUM(vd.cantidad)        AS unidades_vendidas,
    SUM(vd.subtotal_venta)  AS ingresos,
    SUM(vd.subtotal_costo)  AS costos,
    SUM(vd.subtotal_venta - vd.subtotal_costo) AS ganancia,
    CAST(SUM(vd.subtotal_venta - vd.subtotal_costo) * 100.0
         / SUM(vd.subtotal_venta) AS DECIMAL(5,2)) AS margen_pct
FROM venta_detalle vd
JOIN productos p    ON vd.id_producto  = p.id_producto
JOIN categorias cat ON p.id_categoria  = cat.id_categoria
GROUP BY p.nombre, cat.nombre
ORDER BY ganancia DESC;

-- Comparativo mensual con CTE y LAG
WITH mensual AS (
    SELECT
        MONTH(v.fecha)           AS mes,
        DATENAME(MONTH, v.fecha) AS nombre_mes,
        SUM(vd.subtotal_venta)   AS ingresos,
        SUM(vd.subtotal_venta - vd.subtotal_costo) AS ganancia
    FROM ventas v
    JOIN venta_detalle vd ON v.id_venta = vd.id_venta
    GROUP BY MONTH(v.fecha), DATENAME(MONTH, v.fecha)
)
SELECT
    nombre_mes,
    ingresos,
    ganancia,
    LAG(ingresos) OVER (ORDER BY mes)  AS ingresos_mes_anterior,
    ingresos - LAG(ingresos) OVER (ORDER BY mes) AS variacion
FROM mensual
ORDER BY mes;

-- Segmentación de clientes con CASE WHEN
SELECT
    c.razon_social,
    c.pais,
    COUNT(v.id_venta)      AS cantidad_ventas,
    SUM(v.total)           AS total_facturado,
    CASE
        WHEN SUM(v.total) > 500000 THEN 'Cliente A'
        WHEN SUM(v.total) > 200000 THEN 'Cliente B'
        ELSE 'Cliente C'
    END AS segmento
FROM clientes c
JOIN ventas v ON c.id_cliente = v.id_cliente
GROUP BY c.razon_social, c.pais
ORDER BY total_facturado DESC;
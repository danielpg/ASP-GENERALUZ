/*
    Migración de generaluz_db2 desde MySQL a SQL Server.
    Ejecutar en SQL Server Management Studio (SSMS).
*/

IF DB_ID(N'generaluz_db2') IS NULL
BEGIN
    CREATE DATABASE generaluz_db2;
END;
GO

USE generaluz_db2;
GO

SET NOCOUNT ON;
GO

/* Elimina las tablas si ya existen, respetando primero las dependencias. */
IF OBJECT_ID(N'dbo.devolucion', N'U') IS NOT NULL DROP TABLE dbo.devolucion;
IF OBJECT_ID(N'dbo.ventas', N'U') IS NOT NULL DROP TABLE dbo.ventas;
IF OBJECT_ID(N'dbo.mensajes', N'U') IS NOT NULL DROP TABLE dbo.mensajes;
IF OBJECT_ID(N'dbo.usuarios', N'U') IS NOT NULL DROP TABLE dbo.usuarios;
IF OBJECT_ID(N'dbo.productos', N'U') IS NOT NULL DROP TABLE dbo.productos;
IF OBJECT_ID(N'dbo.estado_ventas', N'U') IS NOT NULL DROP TABLE dbo.estado_ventas;
IF OBJECT_ID(N'dbo.detalle_cliente', N'U') IS NOT NULL DROP TABLE dbo.detalle_cliente;
GO

/* Tabla: detalle_cliente */
CREATE TABLE dbo.detalle_cliente (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre NVARCHAR(100) NOT NULL,
    email NVARCHAR(150) NOT NULL,
    telefono NVARCHAR(20) NULL,
    created_at DATETIME2(0) NOT NULL
        CONSTRAINT DF_detalle_cliente_created_at DEFAULT SYSDATETIME()
);
GO

/* Tabla: estado_ventas */
CREATE TABLE dbo.estado_ventas (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre NVARCHAR(50) NOT NULL
);
GO

/* Tabla: mensajes */
CREATE TABLE dbo.mensajes (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre NVARCHAR(100) NOT NULL,
    email NVARCHAR(150) NOT NULL,
    telefono NVARCHAR(20) NULL,
    mensaje NVARCHAR(MAX) NOT NULL,
    created_at DATETIME2(0) NOT NULL
        CONSTRAINT DF_mensajes_created_at DEFAULT SYSDATETIME()
);
GO

/* Tabla: productos */
CREATE TABLE dbo.productos (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    titulo NVARCHAR(150) NOT NULL,
    descripcion NVARCHAR(MAX) NULL,
    precio DECIMAL(10,2) NOT NULL,
    stock INT NULL CONSTRAINT DF_productos_stock DEFAULT (0),
    imagen_url NVARCHAR(MAX) NULL,
    potencia INT NULL,
    created_at DATETIME2(0) NOT NULL
        CONSTRAINT DF_productos_created_at DEFAULT SYSDATETIME()
);
GO

/* Tabla: usuarios */
CREATE TABLE dbo.usuarios (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    nombre NVARCHAR(100) NOT NULL,
    email NVARCHAR(150) NOT NULL,
    password NVARCHAR(255) NOT NULL,
    created_at DATETIME2(0) NOT NULL
        CONSTRAINT DF_usuarios_created_at DEFAULT SYSDATETIME(),
    CONSTRAINT UQ_usuarios_email UNIQUE (email)
);
GO

/* Tabla: ventas */
CREATE TABLE dbo.ventas (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    detalle_cliente_id INT NOT NULL,
    fecha DATETIME2(0) NOT NULL
        CONSTRAINT DF_ventas_fecha DEFAULT SYSDATETIME(),
    total DECIMAL(10,2) NULL,
    precio_total DECIMAL(10,2) NOT NULL,
    producto_id INT NOT NULL,
    estado_venta_id INT NOT NULL,

    CONSTRAINT FK_ventas_estado
        FOREIGN KEY (estado_venta_id)
        REFERENCES dbo.estado_ventas(id),

    CONSTRAINT FK_ventas_detalle_cliente
        FOREIGN KEY (detalle_cliente_id)
        REFERENCES dbo.detalle_cliente(id)
        ON DELETE CASCADE,

    CONSTRAINT FK_ventas_producto
        FOREIGN KEY (producto_id)
        REFERENCES dbo.productos(id)
        ON DELETE CASCADE
);
GO

/* Tabla: devolucion (tabla adicional del script original) */
CREATE TABLE dbo.devolucion (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    venta_id INT NOT NULL,
    fecha DATETIME2(0) NOT NULL
        CONSTRAINT DF_devolucion_fecha DEFAULT SYSDATETIME(),
    motivo NVARCHAR(MAX) NULL,
    monto DECIMAL(10,2) NULL,
    estado NVARCHAR(20) NOT NULL
        CONSTRAINT DF_devolucion_estado DEFAULT N'Solicitada',

    CONSTRAINT CK_devolucion_estado
        CHECK (estado IN (N'Solicitada', N'Aprobada', N'Rechazada', N'Completada')),

    CONSTRAINT FK_devolucion_venta
        FOREIGN KEY (venta_id)
        REFERENCES dbo.ventas(id)
        ON DELETE CASCADE
);
GO

/* Datos: detalle_cliente */
SET IDENTITY_INSERT dbo.detalle_cliente ON;
INSERT INTO dbo.detalle_cliente (id, nombre, email, telefono, created_at) VALUES
(1, N'Daniel Perales', N'test@demo.com', N'23455', '2026-04-19T23:47:00'),
(2, N'Mario Zevallos', N'mario@gmail.com', N'2342345', '2026-04-20T00:20:44');
SET IDENTITY_INSERT dbo.detalle_cliente OFF;
GO

/* Datos: estado_ventas */
SET IDENTITY_INSERT dbo.estado_ventas ON;
INSERT INTO dbo.estado_ventas (id, nombre) VALUES
(1, N'En evaluación'),
(2, N'Pendiente de pago'),
(3, N'Finalizado'),
(4, N'Cancelado');
SET IDENTITY_INSERT dbo.estado_ventas OFF;
GO

/* Datos: mensajes */
SET IDENTITY_INSERT dbo.mensajes ON;
INSERT INTO dbo.mensajes (id, nombre, email, telefono, mensaje, created_at) VALUES
(1, N'Daniel Perales', N'insanet@gmail.com', N'323222', N'as asdasd ', '2026-04-16T08:08:38'),
(2, N'Rocio Mendez', N'micorreo@gmail.com', N'435345345', N'Consultas sobre productos', '2026-04-20T00:20:03');
SET IDENTITY_INSERT dbo.mensajes OFF;
GO

/* Datos: productos */
SET IDENTITY_INSERT dbo.productos ON;
INSERT INTO dbo.productos
    (id, titulo, descripcion, precio, stock, imagen_url, potencia, created_at)
VALUES
(1, N'Generador Electrógeno 2kW Portátil',
 N'Generador compacto ideal para uso doméstico y emergencias.
Cuenta con bajo consumo de combustible y fácil transporte.',
 1200.00, 10, N'/imagenes/productos/generador1.jpg', 500, '2026-04-16T08:02:17'),

(2, N'Generador Electrógeno 5kW Gasolina',
 N'Equipo de mayor potencia adecuado para pequeños negocios y talleres.
Incluye arranque manual y eléctrico para mayor comodidad.',
 3200.00, 10, N'/imagenes/productos/generador2.jpg', 1000, '2026-04-16T08:02:17'),

(3, N'Generador Electrógeno 8kW Diésel',
 N'Generador eficiente diseñado para uso continuo en entornos exigentes.
Dispone de tanque de gran capacidad y menor consumo por hora.',
 5800.00, 10, N'/imagenes/productos/generador3.jpg', 2000, '2026-04-16T08:02:17'),

(4, N'Generador Inverter 3kW Silencioso',
 N'Tecnología inverter ideal para equipos electrónicos sensibles.
Ofrece bajo nivel de ruido y energía estable.',
 2100.00, 10, N'/imagenes/productos/generador4.jpg', 2500, '2026-04-16T08:02:17'),

(5, N'Generador Electrógeno 10kW Industrial',
 N'Equipo robusto pensado para obras y aplicaciones industriales.
Preparado para largas jornadas de trabajo continuo.',
 8500.00, 10, N'/imagenes/productos/generador5.jpg', 3000, '2026-04-16T08:02:17'),

(6, N'Generador Electrógeno 15kW Trifásico',
 N'Generador de alta potencia con salida trifásica para maquinaria pesada.
Ideal para industrias que requieren suministro constante.',
 12000.00, 10, N'/imagenes/productos/generador6.jpg', 8000, '2026-04-16T08:02:17');
SET IDENTITY_INSERT dbo.productos OFF;
GO

/* Datos: usuarios */
SET IDENTITY_INSERT dbo.usuarios ON;
INSERT INTO dbo.usuarios (id, nombre, email, password, created_at) VALUES
(1, N'Daniel Admin', N'admin@demo.com', N'1234', '2026-04-17T05:13:39'),
(2, N'Ernesto Ruiz', N'ernesto@demo.com', N'1234', '2026-04-17T05:13:39'),
(3, N'Lucía Gómez', N'lucia@demo.com',
 N'$2a$10$s5pgunr/IZYOf.PvbFqekuIc00fPLZYM14I3.svmoEXQMShjdLAFe',
 '2026-04-17T05:13:39');
SET IDENTITY_INSERT dbo.usuarios OFF;
GO

/* Datos: ventas */
SET IDENTITY_INSERT dbo.ventas ON;
INSERT INTO dbo.ventas
    (id, detalle_cliente_id, fecha, total, precio_total, producto_id, estado_venta_id)
VALUES
(1, 1, '2026-04-19T23:47:00', 3200.00, 3200.00, 2, 2),
(2, 2, '2026-04-20T00:20:44', 3200.00, 3200.00, 2, 1);
SET IDENTITY_INSERT dbo.ventas OFF;
GO

/*
    La tabla devolucion se crea vacía porque el script original
    no incluye registros INSERT para ella.
*/

PRINT N'Base de datos generaluz_db2 creada correctamente.';
GO

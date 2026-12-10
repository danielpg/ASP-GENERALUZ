/*
    Stored procedures para DSWI-GENERALUZ.
    Ejecutar en la base de datos generaluz_db2 después de crear sus tablas.
    Se puede ejecutar más de una vez: CREATE OR ALTER actualiza los procedimientos.
*/
USE [generaluz_db2];
GO

/* ========================= PRODUCTOS ========================= */
CREATE OR ALTER PROCEDURE dbo.usp_luz_Producto_Listar
    @Buscar NVARCHAR(150) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT id, titulo, descripcion, precio, stock, imagen_url, potencia, created_at
    FROM dbo.productos
    WHERE @Buscar IS NULL OR titulo LIKE N'%' + @Buscar + N'%'
    ORDER BY id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Producto_ListarPaginado
    @Pagina INT,
    @Tamano INT,
    @Total INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT @Total = COUNT(*)
    FROM dbo.productos;

    SELECT id, titulo, descripcion, precio, stock, imagen_url, potencia, created_at
    FROM dbo.productos
    ORDER BY id
    OFFSET (@Pagina - 1) * @Tamano ROWS
    FETCH NEXT @Tamano ROWS ONLY;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Producto_ObtenerPorId
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT id, titulo, descripcion, precio, stock, imagen_url, potencia, created_at
    FROM dbo.productos
    WHERE id = @Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Producto_Insertar
    @Titulo NVARCHAR(150),
    @Descripcion NVARCHAR(MAX) = NULL,
    @Precio DECIMAL(10, 2),
    @Stock INT = NULL,
    @ImagenUrl NVARCHAR(MAX) = NULL,
    @Potencia INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.productos(titulo, descripcion, precio, stock, imagen_url, potencia)
    VALUES(@Titulo, @Descripcion, @Precio, @Stock, @ImagenUrl, @Potencia);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Producto_Actualizar
    @Id INT,
    @Titulo NVARCHAR(150),
    @Descripcion NVARCHAR(MAX) = NULL,
    @Precio DECIMAL(10, 2),
    @Stock INT = NULL,
    @ImagenUrl NVARCHAR(MAX) = NULL,
    @Potencia INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.productos
    SET titulo = @Titulo,
        descripcion = @Descripcion,
        precio = @Precio,
        stock = @Stock,
        imagen_url = @ImagenUrl,
        potencia = @Potencia
    WHERE id = @Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Producto_Eliminar
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.productos
    WHERE id = @Id;
END;
GO

/* ========================= USUARIOS ========================= */
CREATE OR ALTER PROCEDURE dbo.usp_luz_Usuario_Listar
AS
BEGIN
    SET NOCOUNT ON;

    SELECT id, nombre, email, password, created_at
    FROM dbo.usuarios
    ORDER BY nombre;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Usuario_ObtenerPorId
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT id, nombre, email, password, created_at
    FROM dbo.usuarios
    WHERE id = @Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Usuario_ObtenerPorEmail
    @Email NVARCHAR(150)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT id, nombre, email, password, created_at
    FROM dbo.usuarios
    WHERE email = @Email;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Usuario_Insertar
    @Nombre NVARCHAR(100),
    @Email NVARCHAR(150),
    @Password NVARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.usuarios(nombre, email, password)
    VALUES(@Nombre, @Email, @Password);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Usuario_Actualizar
    @Id INT,
    @Nombre NVARCHAR(100),
    @Email NVARCHAR(150),
    @Password NVARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.usuarios
    SET nombre = @Nombre,
        email = @Email,
        password = @Password
    WHERE id = @Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Usuario_Eliminar
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.usuarios
    WHERE id = @Id;
END;
GO

/* ========================= MENSAJES ========================= */
CREATE OR ALTER PROCEDURE dbo.usp_luz_Mensaje_Listar
    @Buscar NVARCHAR(150) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT id, nombre, email, telefono, mensaje, created_at
    FROM dbo.mensajes
    WHERE @Buscar IS NULL
       OR nombre LIKE N'%' + @Buscar + N'%'
       OR email LIKE N'%' + @Buscar + N'%'
    ORDER BY created_at DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Mensaje_ObtenerPorId
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT id, nombre, email, telefono, mensaje, created_at
    FROM dbo.mensajes
    WHERE id = @Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Mensaje_Insertar
    @Nombre NVARCHAR(100),
    @Email NVARCHAR(150),
    @Telefono NVARCHAR(20) = NULL,
    @Mensaje NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.mensajes(nombre, email, telefono, mensaje)
    VALUES(@Nombre, @Email, @Telefono, @Mensaje);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Mensaje_Eliminar
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.mensajes
    WHERE id = @Id;
END;
GO

/* ========================= ESTADOS DE VENTA ========================= */
CREATE OR ALTER PROCEDURE dbo.usp_luz_EstadoVenta_Listar
AS
BEGIN
    SET NOCOUNT ON;

    SELECT id, nombre
    FROM dbo.estado_ventas
    ORDER BY id;
END;
GO

/* ========================= VENTAS ========================= */
CREATE OR ALTER PROCEDURE dbo.usp_luz_Venta_Listar
    @EstadoId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT v.id,
           v.detalle_cliente_id,
           dc.nombre,
           dc.email,
           dc.telefono,
           v.fecha,
           v.total,
           v.precio_total,
           v.producto_id,
           p.titulo,
           v.estado_venta_id,
           ev.nombre
    FROM dbo.ventas AS v
    INNER JOIN dbo.detalle_cliente AS dc ON dc.id = v.detalle_cliente_id
    INNER JOIN dbo.productos AS p ON p.id = v.producto_id
    INNER JOIN dbo.estado_ventas AS ev ON ev.id = v.estado_venta_id
    WHERE @EstadoId IS NULL OR v.estado_venta_id = @EstadoId
    ORDER BY v.fecha DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Venta_ObtenerPorId
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT v.id,
           v.detalle_cliente_id,
           dc.nombre,
           dc.email,
           dc.telefono,
           v.fecha,
           v.total,
           v.precio_total,
           v.producto_id,
           p.titulo,
           v.estado_venta_id,
           ev.nombre
    FROM dbo.ventas AS v
    INNER JOIN dbo.detalle_cliente AS dc ON dc.id = v.detalle_cliente_id
    INNER JOIN dbo.productos AS p ON p.id = v.producto_id
    INNER JOIN dbo.estado_ventas AS ev ON ev.id = v.estado_venta_id
    WHERE v.id = @Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Venta_ActualizarEstado
    @Id INT,
    @EstadoId INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.ventas
    SET estado_venta_id = @EstadoId
    WHERE id = @Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Venta_Insertar
    @DetalleClienteId INT,
    @Total DECIMAL(10, 2) = NULL,
    @PrecioTotal DECIMAL(10, 2),
    @ProductoId INT,
    @EstadoId INT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.ventas(
        detalle_cliente_id,
        total,
        precio_total,
        producto_id,
        estado_venta_id)
    VALUES(
        @DetalleClienteId,
        @Total,
        @PrecioTotal,
        @ProductoId,
        @EstadoId);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Venta_CrearSolicitud
    @Nombre NVARCHAR(100),
    @Email NVARCHAR(150),
    @Telefono NVARCHAR(20) = NULL,
    @ProductoId INT,
    @Precio DECIMAL(10, 2),
    @EstadoId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @DetalleClienteId INT;

        INSERT INTO dbo.detalle_cliente(nombre, email, telefono)
        VALUES(@Nombre, @Email, @Telefono);

        SET @DetalleClienteId = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO dbo.ventas(
            detalle_cliente_id,
            total,
            precio_total,
            producto_id,
            estado_venta_id)
        VALUES(
            @DetalleClienteId,
            @Precio,
            @Precio,
            @ProductoId,
            @EstadoId);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        THROW;
    END CATCH;
END;
GO

/* ========================= DEVOLUCIONES ========================= */
CREATE OR ALTER PROCEDURE dbo.usp_luz_Devolucion_Listar
AS
BEGIN
    SET NOCOUNT ON;

    SELECT d.id,
           d.venta_id,
           dc.nombre,
           p.titulo,
           d.fecha,
           d.motivo,
           d.monto,
           d.estado
    FROM dbo.devolucion AS d
    INNER JOIN dbo.ventas AS v ON v.id = d.venta_id
    INNER JOIN dbo.detalle_cliente AS dc ON dc.id = v.detalle_cliente_id
    INNER JOIN dbo.productos AS p ON p.id = v.producto_id
    ORDER BY d.fecha DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Devolucion_ObtenerPorId
    @Id INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT d.id,
           d.venta_id,
           dc.nombre,
           p.titulo,
           d.fecha,
           d.motivo,
           d.monto,
           d.estado
    FROM dbo.devolucion AS d
    INNER JOIN dbo.ventas AS v ON v.id = d.venta_id
    INNER JOIN dbo.detalle_cliente AS dc ON dc.id = v.detalle_cliente_id
    INNER JOIN dbo.productos AS p ON p.id = v.producto_id
    WHERE d.id = @Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Devolucion_Insertar
    @VentaId INT,
    @Motivo NVARCHAR(MAX) = NULL,
    @Monto DECIMAL(10, 2) = NULL,
    @Estado NVARCHAR(20) = N'Solicitada'
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.devolucion(venta_id, motivo, monto, estado)
    VALUES(@VentaId, @Motivo, @Monto, @Estado);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_luz_Devolucion_Actualizar
    @Id INT,
    @Estado NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.devolucion
    SET estado = @Estado
    WHERE id = @Id;
END;
GO

PRINT N'Procedimientos usp_luz_* instalados correctamente en generaluz_db2.';
GO

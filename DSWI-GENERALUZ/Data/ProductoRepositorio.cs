using System.Data;
using DSWI_GENERALUZ.Models;
using Microsoft.Data.SqlClient;

namespace DSWI_GENERALUZ.Data;

public class ProductoRepositorio(ConexionBD bd) : IProductoRepositorio
{
    private readonly ConexionBD _bd = bd;

    private static ProductoViewModel Leer(SqlDataReader reader)
    {
        return new ProductoViewModel
        {
            ID = reader.GetInt32(0),
            Titulo = reader.GetString(1),
            Descripcion = reader.IsDBNull(2) ? null : reader.GetString(2),
            Precio = reader.GetDecimal(3),
            Stock = reader.IsDBNull(4) ? null : reader.GetInt32(4),
            ImagenUrl = reader.IsDBNull(5) ? null : reader.GetString(5),
            Potencia = reader.IsDBNull(6) ? null : reader.GetInt32(6),
            CreatedAt = reader.GetDateTime(7)
        };
    }

    public List<ProductoViewModel> Listar(string? buscar = null)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Producto_Listar", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@Buscar", SqlDbType.NVarChar, 150).Value =
            (object?)buscar ?? DBNull.Value;

        using var reader = comando.ExecuteReader();
        var productos = new List<ProductoViewModel>();

        while (reader.Read())
        {
            productos.Add(Leer(reader));
        }

        return productos;
    }

    public List<ProductoViewModel> ListarPaginado(
        int pagina,
        int tamano,
        out int total)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Producto_ListarPaginado", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@Pagina", SqlDbType.Int).Value = Math.Max(pagina, 1);
        comando.Parameters.Add("@Tamano", SqlDbType.Int).Value = Math.Max(tamano, 1);
        var parametroTotal = comando.Parameters.Add("@Total", SqlDbType.Int);
        parametroTotal.Direction = ParameterDirection.Output;

        using var reader = comando.ExecuteReader();
        var productos = new List<ProductoViewModel>();

        while (reader.Read())
        {
            productos.Add(Leer(reader));
        }

        total = (int)parametroTotal.Value;
        return productos;
    }

    public ProductoViewModel? ObtenerPorId(int id)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Producto_ObtenerPorId", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@Id", SqlDbType.Int).Value = id;

        using var reader = comando.ExecuteReader();
        return reader.Read() ? Leer(reader) : null;
    }

    public void Insertar(ProductoViewModel producto)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Producto_Insertar", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        AgregarParametros(comando, producto);
        comando.ExecuteNonQuery();
    }

    public void Actualizar(ProductoViewModel producto)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Producto_Actualizar", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@Id", SqlDbType.Int).Value = producto.ID;
        AgregarParametros(comando, producto);
        comando.ExecuteNonQuery();
    }

    public void Eliminar(int id)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Producto_Eliminar", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@Id", SqlDbType.Int).Value = id;
        comando.ExecuteNonQuery();
    }

    private static void AgregarParametros(
        SqlCommand comando,
        ProductoViewModel producto)
    {
        comando.Parameters.Add("@Titulo", SqlDbType.NVarChar, 150).Value = producto.Titulo;
        comando.Parameters.Add("@Descripcion", SqlDbType.NVarChar, -1).Value =
            (object?)producto.Descripcion ?? DBNull.Value;
        comando.Parameters.Add("@Precio", SqlDbType.Decimal).Value = producto.Precio;
        comando.Parameters["@Precio"].Precision = 10;
        comando.Parameters["@Precio"].Scale = 2;
        comando.Parameters.Add("@Stock", SqlDbType.Int).Value =
            (object?)producto.Stock ?? DBNull.Value;
        comando.Parameters.Add("@ImagenUrl", SqlDbType.NVarChar, -1).Value =
            (object?)producto.ImagenUrl ?? DBNull.Value;
        comando.Parameters.Add("@Potencia", SqlDbType.Int).Value =
            (object?)producto.Potencia ?? DBNull.Value;
    }
}

using System.Data;
using DSWI_GENERALUZ.Models;
using Microsoft.Data.SqlClient;

namespace DSWI_GENERALUZ.Data;

public class VentaRepositorio(ConexionBD bd) : IVentaRepositorio
{
    private readonly ConexionBD _bd = bd;

    private static VentaViewModel Leer(SqlDataReader reader)
    {
        return new VentaViewModel
        {
            ID = reader.GetInt32(0),
            DetalleClienteID = reader.GetInt32(1),
            ClienteNombre = reader.GetString(2),
            ClienteEmail = reader.GetString(3),
            ClienteTelefono = reader.IsDBNull(4) ? null : reader.GetString(4),
            Fecha = reader.GetDateTime(5),
            Total = reader.IsDBNull(6) ? null : reader.GetDecimal(6),
            PrecioTotal = reader.GetDecimal(7),
            ProductoID = reader.GetInt32(8),
            ProductoTitulo = reader.GetString(9),
            EstadoVentaID = reader.GetInt32(10),
            EstadoVentaNombre = reader.GetString(11)
        };
    }

    public List<VentaViewModel> Listar(int? estadoId = null)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Venta_Listar", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@EstadoId", SqlDbType.Int).Value =
            (object?)estadoId ?? DBNull.Value;

        using var reader = comando.ExecuteReader();
        var ventas = new List<VentaViewModel>();

        while (reader.Read())
        {
            ventas.Add(Leer(reader));
        }

        return ventas;
    }

    public VentaViewModel? ObtenerPorId(int id)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Venta_ObtenerPorId", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@Id", SqlDbType.Int).Value = id;

        using var reader = comando.ExecuteReader();
        return reader.Read() ? Leer(reader) : null;
    }

    public List<EstadoVentaViewModel> ListarEstados()
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_EstadoVenta_Listar", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        using var reader = comando.ExecuteReader();

        var estados = new List<EstadoVentaViewModel>();
        while (reader.Read())
        {
            estados.Add(new EstadoVentaViewModel
            {
                ID = reader.GetInt32(0),
                Nombre = reader.GetString(1)
            });
        }

        return estados;
    }

    public void ActualizarEstado(int id, int estadoId)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Venta_ActualizarEstado", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@Id", SqlDbType.Int).Value = id;
        comando.Parameters.Add("@EstadoId", SqlDbType.Int).Value = estadoId;
        comando.ExecuteNonQuery();
    }

    public void Crear(VentaViewModel venta)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Venta_Insertar", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@DetalleClienteId", SqlDbType.Int).Value =
            venta.DetalleClienteID;
        comando.Parameters.Add("@Total", SqlDbType.Decimal).Value =
            (object?)venta.Total ?? DBNull.Value;
        comando.Parameters["@Total"].Precision = 10;
        comando.Parameters["@Total"].Scale = 2;
        comando.Parameters.Add("@PrecioTotal", SqlDbType.Decimal).Value = venta.PrecioTotal;
        comando.Parameters["@PrecioTotal"].Precision = 10;
        comando.Parameters["@PrecioTotal"].Scale = 2;
        comando.Parameters.Add("@ProductoId", SqlDbType.Int).Value = venta.ProductoID;
        comando.Parameters.Add("@EstadoId", SqlDbType.Int).Value = venta.EstadoVentaID;
        comando.ExecuteNonQuery();
    }

    public void CrearSolicitud(
        DetalleClienteViewModel cliente,
        int productoId,
        decimal precio,
        int estadoId)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Venta_CrearSolicitud", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@Nombre", SqlDbType.NVarChar, 100).Value = cliente.Nombre;
        comando.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = cliente.Email;
        comando.Parameters.Add("@Telefono", SqlDbType.NVarChar, 20).Value =
            (object?)cliente.Telefono ?? DBNull.Value;
        comando.Parameters.Add("@ProductoId", SqlDbType.Int).Value = productoId;
        comando.Parameters.Add("@Precio", SqlDbType.Decimal).Value = precio;
        comando.Parameters["@Precio"].Precision = 10;
        comando.Parameters["@Precio"].Scale = 2;
        comando.Parameters.Add("@EstadoId", SqlDbType.Int).Value = estadoId;
        comando.ExecuteNonQuery();
    }
}

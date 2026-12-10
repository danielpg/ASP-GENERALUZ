using System.Data;
using DSWI_GENERALUZ.Models;
using Microsoft.Data.SqlClient;

namespace DSWI_GENERALUZ.Data;

public class DevolucionRepositorio(ConexionBD bd) : IDevolucionRepositorio
{
    private readonly ConexionBD _bd = bd;

    private static DevolucionViewModel Leer(SqlDataReader reader)
    {
        return new DevolucionViewModel
        {
            ID = reader.GetInt32(0),
            VentaID = reader.GetInt32(1),
            ClienteNombre = reader.GetString(2),
            ProductoTitulo = reader.GetString(3),
            Fecha = reader.GetDateTime(4),
            Motivo = reader.IsDBNull(5) ? null : reader.GetString(5),
            Monto = reader.IsDBNull(6) ? null : reader.GetDecimal(6),
            Estado = reader.GetString(7)
        };
    }

    public List<DevolucionViewModel> Listar()
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Devolucion_Listar", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        using var reader = comando.ExecuteReader();

        var devoluciones = new List<DevolucionViewModel>();
        while (reader.Read())
        {
            devoluciones.Add(Leer(reader));
        }

        return devoluciones;
    }

    public DevolucionViewModel? ObtenerPorId(int id)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Devolucion_ObtenerPorId", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@Id", SqlDbType.Int).Value = id;

        using var reader = comando.ExecuteReader();
        return reader.Read() ? Leer(reader) : null;
    }

    public void Insertar(DevolucionViewModel devolucion)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Devolucion_Insertar", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@VentaId", SqlDbType.Int).Value = devolucion.VentaID;
        comando.Parameters.Add("@Motivo", SqlDbType.NVarChar, -1).Value =
            (object?)devolucion.Motivo ?? DBNull.Value;
        comando.Parameters.Add("@Monto", SqlDbType.Decimal).Value =
            (object?)devolucion.Monto ?? DBNull.Value;
        comando.Parameters["@Monto"].Precision = 10;
        comando.Parameters["@Monto"].Scale = 2;
        comando.Parameters.Add("@Estado", SqlDbType.NVarChar, 20).Value = devolucion.Estado;
        comando.ExecuteNonQuery();
    }

    public void Actualizar(DevolucionViewModel devolucion)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Devolucion_Actualizar", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@Id", SqlDbType.Int).Value = devolucion.ID;
        comando.Parameters.Add("@Estado", SqlDbType.NVarChar, 20).Value = devolucion.Estado;
        comando.ExecuteNonQuery();
    }
}

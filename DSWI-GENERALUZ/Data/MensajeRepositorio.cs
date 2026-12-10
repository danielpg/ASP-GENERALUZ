using System.Data;
using DSWI_GENERALUZ.Models;
using Microsoft.Data.SqlClient;

namespace DSWI_GENERALUZ.Data;

public class MensajeRepositorio(ConexionBD bd) : IMensajeRepositorio
{
    private readonly ConexionBD _bd = bd;

    private static MensajeViewModel Leer(SqlDataReader reader)
    {
        return new MensajeViewModel
        {
            ID = reader.GetInt32(0),
            Nombre = reader.GetString(1),
            Email = reader.GetString(2),
            Telefono = reader.IsDBNull(3) ? null : reader.GetString(3),
            Mensaje = reader.GetString(4),
            CreatedAt = reader.GetDateTime(5)
        };
    }

    public List<MensajeViewModel> Listar(string? buscar = null)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Mensaje_Listar", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@Buscar", SqlDbType.NVarChar, 150).Value =
            (object?)buscar ?? DBNull.Value;

        using var reader = comando.ExecuteReader();
        var mensajes = new List<MensajeViewModel>();

        while (reader.Read())
        {
            mensajes.Add(Leer(reader));
        }

        return mensajes;
    }

    public MensajeViewModel? ObtenerPorId(int id)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Mensaje_ObtenerPorId", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@Id", SqlDbType.Int).Value = id;

        using var reader = comando.ExecuteReader();
        return reader.Read() ? Leer(reader) : null;
    }

    public void Insertar(MensajeViewModel mensaje)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Mensaje_Insertar", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@Nombre", SqlDbType.NVarChar, 100).Value = mensaje.Nombre;
        comando.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = mensaje.Email;
        comando.Parameters.Add("@Telefono", SqlDbType.NVarChar, 20).Value =
            (object?)mensaje.Telefono ?? DBNull.Value;
        comando.Parameters.Add("@Mensaje", SqlDbType.NVarChar, -1).Value = mensaje.Mensaje;
        comando.ExecuteNonQuery();
    }

    public void Eliminar(int id)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Mensaje_Eliminar", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@Id", SqlDbType.Int).Value = id;
        comando.ExecuteNonQuery();
    }
}

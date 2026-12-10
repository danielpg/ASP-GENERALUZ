using System.Data;
using DSWI_GENERALUZ.Models;
using Microsoft.Data.SqlClient;

namespace DSWI_GENERALUZ.Data;

public class UsuarioRepositorio(ConexionBD bd) : IUsuarioRepositorio
{
    private readonly ConexionBD _bd = bd;

    private static UsuarioViewModel Leer(SqlDataReader reader)
    {
        return new UsuarioViewModel
        {
            ID = reader.GetInt32(0),
            Nombre = reader.GetString(1),
            Email = reader.GetString(2),
            Password = reader.GetString(3),
            CreatedAt = reader.GetDateTime(4)
        };
    }

    public List<UsuarioViewModel> Listar()
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Usuario_Listar", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        using var reader = comando.ExecuteReader();

        var usuarios = new List<UsuarioViewModel>();
        while (reader.Read())
        {
            usuarios.Add(Leer(reader));
        }

        return usuarios;
    }

    public UsuarioViewModel? ObtenerPorId(int id)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Usuario_ObtenerPorId", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@Id", SqlDbType.Int).Value = id;

        using var reader = comando.ExecuteReader();
        return reader.Read() ? Leer(reader) : null;
    }

    public UsuarioViewModel? Validar(string email, string password)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Usuario_ObtenerPorEmail", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = email;

        using var reader = comando.ExecuteReader();

        if (!reader.Read())
        {
            return null;
        }

        var usuario = Leer(reader);
        return usuario.Password == password ? usuario : null;
    }

    public void Insertar(UsuarioViewModel usuario)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Usuario_Insertar", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        AgregarParametros(comando, usuario);
        comando.ExecuteNonQuery();
    }

    public void Actualizar(UsuarioViewModel usuario)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Usuario_Actualizar", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@Id", SqlDbType.Int).Value = usuario.ID;
        AgregarParametros(comando, usuario);
        comando.ExecuteNonQuery();
    }

    public void Eliminar(int id)
    {
        using var conexion = _bd.ObtenerConexion();
        conexion.Open();

        using var comando = new SqlCommand("usp_luz_Usuario_Eliminar", conexion)
        {
            CommandType = CommandType.StoredProcedure
        };
        comando.Parameters.Add("@Id", SqlDbType.Int).Value = id;
        comando.ExecuteNonQuery();
    }

    private static void AgregarParametros(
        SqlCommand comando,
        UsuarioViewModel usuario)
    {
        comando.Parameters.Add("@Nombre", SqlDbType.NVarChar, 100).Value = usuario.Nombre;
        comando.Parameters.Add("@Email", SqlDbType.NVarChar, 150).Value = usuario.Email;
        comando.Parameters.Add("@Password", SqlDbType.NVarChar, 255).Value = usuario.Password;
    }
}

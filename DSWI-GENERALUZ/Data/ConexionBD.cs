using Microsoft.Data.SqlClient;

namespace DSWI_GENERALUZ.Data;

public sealed class ConexionBD(IConfiguration configuration)
{
    private readonly string _cadena = configuration.GetConnectionString("generaluzdb")
        ?? throw new InvalidOperationException(
            "Falta configurar la cadena de conexión 'generaluzdb'.");

    public SqlConnection ObtenerConexion()
    {
        return new SqlConnection(_cadena);
    }
}

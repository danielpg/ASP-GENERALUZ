using DSWI_GENERALUZ.Models;

namespace DSWI_GENERALUZ.Data;

public interface IUsuarioRepositorio
{
    List<UsuarioViewModel> Listar();

    UsuarioViewModel? ObtenerPorId(int id);

    UsuarioViewModel? Validar(string email, string password);

    void Insertar(UsuarioViewModel usuario);

    void Actualizar(UsuarioViewModel usuario);

    void Eliminar(int id);
}

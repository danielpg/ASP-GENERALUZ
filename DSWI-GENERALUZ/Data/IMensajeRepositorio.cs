using DSWI_GENERALUZ.Models;

namespace DSWI_GENERALUZ.Data;

public interface IMensajeRepositorio
{
    List<MensajeViewModel> Listar(string? buscar = null);

    MensajeViewModel? ObtenerPorId(int id);

    void Insertar(MensajeViewModel mensaje);

    void Eliminar(int id);
}

using DSWI_GENERALUZ.Models;

namespace DSWI_GENERALUZ.Data;

public interface IDevolucionRepositorio
{
    List<DevolucionViewModel> Listar();

    DevolucionViewModel? ObtenerPorId(int id);

    void Insertar(DevolucionViewModel devolucion);

    void Actualizar(DevolucionViewModel devolucion);
}

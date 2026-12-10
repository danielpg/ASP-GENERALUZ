using DSWI_GENERALUZ.Models;

namespace DSWI_GENERALUZ.Data;

public interface IVentaRepositorio
{
    List<VentaViewModel> Listar(int? estadoId = null);

    VentaViewModel? ObtenerPorId(int id);

    List<EstadoVentaViewModel> ListarEstados();

    void ActualizarEstado(int id, int estadoId);

    void Crear(VentaViewModel venta);

    void CrearSolicitud(
        DetalleClienteViewModel cliente,
        int productoId,
        decimal precio,
        int estadoId);
}

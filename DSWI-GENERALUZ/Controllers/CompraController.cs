using DSWI_GENERALUZ.Data;
using DSWI_GENERALUZ.Models;
using Microsoft.AspNetCore.Mvc;

namespace DSWI_GENERALUZ.Controllers;

public class CompraController(
    IProductoRepositorio productos,
    IVentaRepositorio ventas) : Controller
{
    [HttpPost("comprar")]
    [ValidateAntiForgeryToken]
    public IActionResult Procesar(
        int productoId,
        string nombre,
        string email,
        string? telefono)
    {
        var producto = productos.ObtenerPorId(productoId);

        if (producto is null)
        {
            return NotFound();
        }

        if (string.IsNullOrWhiteSpace(nombre) || string.IsNullOrWhiteSpace(email))
        {
            return BadRequest("Complete nombre y correo.");
        }

        var cliente = new DetalleClienteViewModel
        {
            Nombre = nombre,
            Email = email,
            Telefono = telefono
        };

        ventas.CrearSolicitud(cliente, producto.ID, producto.Precio, estadoId: 1);

        return Json(new { success = true });
    }
}

using DSWI_GENERALUZ.Data;
using Microsoft.AspNetCore.Mvc;

namespace DSWI_GENERALUZ.Controllers;

public class AdminVentasController(IVentaRepositorio repo) : Controller
{
    [HttpGet("AdminVentas")]
    public IActionResult Index(int? estadoId)
    {
        if (!Autorizado())
        {
            return RedirectToAction("Index", "Login");
        }

        ViewBag.AdminSection = "Ventas";
        ViewBag.Selected = estadoId;

        return View(repo.Listar(estadoId));
    }

    [HttpGet("AdminVentas/Edit/{id:int}")]
    public IActionResult Edit(int id)
    {
        if (!Autorizado())
        {
            return RedirectToAction("Index", "Login");
        }

        var venta = repo.ObtenerPorId(id);

        if (venta is null)
        {
            return NotFound();
        }

        ViewBag.AdminSection = "Ventas";
        ViewBag.Estados = repo.ListarEstados();

        return View(venta);
    }

    [HttpPost("AdminVentas/Edit/{id:int}")]
    [ValidateAntiForgeryToken]
    public IActionResult Edit(int id, int estadoVentaId)
    {
        if (!Autorizado())
        {
            return RedirectToAction("Index", "Login");
        }

        var estadosValidos = repo.ListarEstados();

        if (!estadosValidos.Any(estado => estado.ID == estadoVentaId))
        {
            ModelState.AddModelError("estadoVentaId", "Seleccione un estado válido.");
            ViewBag.AdminSection = "Ventas";
            ViewBag.Estados = estadosValidos;
            var ventaInvalida = repo.ObtenerPorId(id);

            return ventaInvalida is null ? NotFound() : View(ventaInvalida);
        }

        repo.ActualizarEstado(id, estadoVentaId);
        TempData["Exito"] = "Estado de la solicitud actualizado.";

        return RedirectToAction(nameof(Index));
    }

    private bool Autorizado()
    {
        return HttpContext.Session.GetInt32("UsuarioId") is not null;
    }
}


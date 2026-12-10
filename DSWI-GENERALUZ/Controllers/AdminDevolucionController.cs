using DSWI_GENERALUZ.Data;
using DSWI_GENERALUZ.Models;
using Microsoft.AspNetCore.Mvc;

namespace DSWI_GENERALUZ.Controllers;

public class AdminDevolucionController(
    IDevolucionRepositorio repo,
    IVentaRepositorio ventas) : Controller
{
    [HttpGet("AdminDevolucion")]
    public IActionResult Index()
    {
        if (HttpContext.Session.GetInt32("UsuarioId") is null)
        {
            return RedirectToAction("Index", "Login");
        }

        ViewBag.AdminSection = "Devoluciones";
        return View(repo.Listar());
    }

    [HttpGet("AdminDevolucion/Create")]
    public IActionResult Create()
    {
        if (HttpContext.Session.GetInt32("UsuarioId") is null)
        {
            return RedirectToAction("Index", "Login");
        }

        ViewBag.AdminSection = "Devoluciones";
        ViewBag.Ventas = ventas.Listar();
        return View(new DevolucionViewModel());
    }

    [HttpPost("AdminDevolucion/Create")]
    [ValidateAntiForgeryToken]
    public IActionResult Create(DevolucionViewModel devolucion)
    {
        if (HttpContext.Session.GetInt32("UsuarioId") is null)
        {
            return RedirectToAction("Index", "Login");
        }

        if (!ModelState.IsValid)
        {
            ViewBag.AdminSection = "Devoluciones";
            ViewBag.Ventas = ventas.Listar();
            return View(devolucion);
        }

        repo.Insertar(devolucion);
        return RedirectToAction(nameof(Index));
    }

    [HttpPost("AdminDevolucion/Update")]
    [ValidateAntiForgeryToken]
    public IActionResult Update(int id, string estado)
    {
        if (HttpContext.Session.GetInt32("UsuarioId") is null)
        {
            return RedirectToAction("Index", "Login");
        }

        var devolucion = repo.ObtenerPorId(id);
        var estadosValidos = new[] { "Solicitada", "Aprobada", "Rechazada", "Completada" };

        if (devolucion is not null && estadosValidos.Contains(estado))
        {
            devolucion.Estado = estado;
            repo.Actualizar(devolucion);
        }

        return RedirectToAction(nameof(Index));
    }
}


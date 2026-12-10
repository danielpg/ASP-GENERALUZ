using DSWI_GENERALUZ.Data;
using Microsoft.AspNetCore.Mvc;

namespace DSWI_GENERALUZ.Controllers;

public class AdminController(
    IVentaRepositorio ventas,
    IProductoRepositorio productos,
    IMensajeRepositorio mensajes,
    IDevolucionRepositorio devoluciones) : Controller
{
    [HttpGet("Admin")]
    public IActionResult Index()
    {
        if (HttpContext.Session.GetInt32("UsuarioId") is null)
        {
            return RedirectToAction("Index", "Login");
        }

        ViewBag.Ventas = ventas.Listar().Count;
        ViewBag.Productos = productos.Listar().Count;
        ViewBag.Mensajes = mensajes.Listar().Count;
        ViewBag.Devoluciones = devoluciones.Listar().Count;
        ViewBag.AdminSection = "Inicio";

        return View();
    }
}


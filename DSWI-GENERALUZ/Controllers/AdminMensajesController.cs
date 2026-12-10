using DSWI_GENERALUZ.Data;
using Microsoft.AspNetCore.Mvc;

namespace DSWI_GENERALUZ.Controllers;

public class AdminMensajesController(IMensajeRepositorio repo) : Controller
{
    [HttpGet("AdminMensajes")]
    public IActionResult Index(string? search)
    {
        if (HttpContext.Session.GetInt32("UsuarioId") is null)
        {
            return RedirectToAction("Index", "Login");
        }

        ViewBag.Search = search;
        ViewBag.AdminSection = "Mensajes";
        return View(repo.Listar(search));
    }

    [HttpGet("AdminMensajes/Detail/{id:int}")]
    public IActionResult Detail(int id)
    {
        if (HttpContext.Session.GetInt32("UsuarioId") is null)
        {
            return RedirectToAction("Index", "Login");
        }

        var mensaje = repo.ObtenerPorId(id);
        ViewBag.AdminSection = "Mensajes";
        return mensaje is null ? NotFound() : View(mensaje);
    }

    [HttpPost("AdminMensajes/Delete/{id:int}")]
    [ValidateAntiForgeryToken]
    public IActionResult Delete(int id)
    {
        if (HttpContext.Session.GetInt32("UsuarioId") is null)
        {
            return RedirectToAction("Index", "Login");
        }

        repo.Eliminar(id);
        return RedirectToAction(nameof(Index));
    }
}


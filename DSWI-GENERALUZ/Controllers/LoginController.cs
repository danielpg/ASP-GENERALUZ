using DSWI_GENERALUZ.Data;
using Microsoft.AspNetCore.Mvc;

namespace DSWI_GENERALUZ.Controllers;

public class LoginController(IUsuarioRepositorio usuarios) : Controller
{
    [HttpGet("login")]
    [HttpGet("LoginController")]
    public IActionResult Index(string? action)
    {
        if (action == "logout")
        {
            HttpContext.Session.Clear();
            return RedirectToAction(nameof(Index));
        }

        return View();
    }

    [HttpPost("login")]
    [HttpPost("LoginController")]
    [ValidateAntiForgeryToken]
    public IActionResult Index(string email, string password)
    {
        var usuario = usuarios.Validar(email, password);

        if (usuario is null)
        {
            ViewBag.Error = "Correo o contraseña incorrectos.";
            return View();
        }

        HttpContext.Session.SetInt32("UsuarioId", usuario.ID);
        HttpContext.Session.SetString("UsuarioNombre", usuario.Nombre);

        return RedirectToAction("Index", "Admin");
    }
}

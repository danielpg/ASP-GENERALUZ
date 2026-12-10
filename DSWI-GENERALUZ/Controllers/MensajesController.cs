using DSWI_GENERALUZ.Data;
using DSWI_GENERALUZ.Models;
using Microsoft.AspNetCore.Mvc;

namespace DSWI_GENERALUZ.Controllers;

public class MensajesController(IMensajeRepositorio repo) : Controller
{
    [HttpGet("mensajes")]
    [HttpGet("mensajes.html")]
    public IActionResult Index()
    {
        return View(new ContactoViewModel());
    }

    [HttpPost("mensajes/enviar")]
    [ValidateAntiForgeryToken]
    public IActionResult Enviar(ContactoViewModel contacto)
    {
        if (!ModelState.IsValid)
        {
            return View("Index", contacto);
        }

        repo.Insertar(contacto);
        TempData["Exito"] = "Gracias. Estaremos pronto en contacto.";

        return RedirectToAction(nameof(Index));
    }
}

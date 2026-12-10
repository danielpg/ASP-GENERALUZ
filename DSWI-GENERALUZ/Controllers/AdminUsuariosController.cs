using DSWI_GENERALUZ.Data;
using DSWI_GENERALUZ.Models;
using Microsoft.AspNetCore.Mvc;

namespace DSWI_GENERALUZ.Controllers;

public class AdminUsuariosController(IUsuarioRepositorio repo) : Controller
{
    private bool Autorizado()
    {
        return HttpContext.Session.GetInt32("UsuarioId") is not null;
    }

    [HttpGet("AdminUsuarios")]
    public IActionResult Index()
    {
        if (!Autorizado())
        {
            return RedirectToAction("Index", "Login");
        }

        ViewBag.AdminSection = "Usuarios";
        return View(repo.Listar());
    }

    [HttpGet("AdminUsuarios/Create")]
    public IActionResult Create()
    {
        ViewBag.AdminSection = "Usuarios";
        return Autorizado()
            ? View(new UsuarioViewModel())
            : RedirectToAction("Index", "Login");
    }

    [HttpPost("AdminUsuarios/Create")]
    [ValidateAntiForgeryToken]
    public IActionResult Create(UsuarioViewModel usuario)
    {
        if (!Autorizado())
        {
            return RedirectToAction("Index", "Login");
        }

        ViewBag.AdminSection = "Usuarios";
        if (!ModelState.IsValid)
        {
            return View(usuario);
        }

        repo.Insertar(usuario);
        return RedirectToAction(nameof(Index));
    }

    [HttpGet("AdminUsuarios/Edit/{id:int}")]
    public IActionResult Edit(int id)
    {
        if (!Autorizado())
        {
            return RedirectToAction("Index", "Login");
        }

        var usuario = repo.ObtenerPorId(id);
        ViewBag.AdminSection = "Usuarios";
        return usuario is null ? NotFound() : View(usuario);
    }

    [HttpPost("AdminUsuarios/Edit/{id:int}")]
    [ValidateAntiForgeryToken]
    public IActionResult Edit(int id, UsuarioViewModel usuario)
    {
        if (!Autorizado())
        {
            return RedirectToAction("Index", "Login");
        }

        if (id != usuario.ID)
        {
            return BadRequest();
        }

        ViewBag.AdminSection = "Usuarios";
        if (string.IsNullOrWhiteSpace(usuario.Password))
        {
            usuario.Password = repo.ObtenerPorId(id)?.Password ?? string.Empty;
        }

        if (!ModelState.IsValid)
        {
            return View(usuario);
        }

        repo.Actualizar(usuario);
        return RedirectToAction(nameof(Index));
    }

    [HttpPost("AdminUsuarios/Delete/{id:int}")]
    [ValidateAntiForgeryToken]
    public IActionResult Delete(int id)
    {
        if (!Autorizado())
        {
            return RedirectToAction("Index", "Login");
        }

        if (HttpContext.Session.GetInt32("UsuarioId") == id)
        {
            TempData["Error"] = "No puede eliminar su propio usuario.";
            return RedirectToAction(nameof(Index));
        }

        repo.Eliminar(id);
        return RedirectToAction(nameof(Index));
    }
}


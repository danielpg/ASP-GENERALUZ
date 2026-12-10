using DSWI_GENERALUZ.Data;
using DSWI_GENERALUZ.Models;
using Microsoft.AspNetCore.Mvc;

namespace DSWI_GENERALUZ.Controllers;

public class AdminProductosController(IProductoRepositorio repo) : Controller
{
    private bool Autorizado()
    {
        return HttpContext.Session.GetInt32("UsuarioId") is not null;
    }

    [HttpGet("AdminProductos")]
    public IActionResult Index(string? search)
    {
        if (!Autorizado())
        {
            return RedirectToAction("Index", "Login");
        }

        ViewBag.Search = search;
        ViewBag.AdminSection = "Productos";
        return View("Index", repo.Listar(search));
    }

    [HttpGet("AdminProductos/Create")]
    public IActionResult Create()
    {
        return Autorizado()
            ? View(new ProductoViewModel())
            : RedirectToAction("Index", "Login");
    }

    [HttpPost("AdminProductos/Create")]
    [ValidateAntiForgeryToken]
    public IActionResult Create(ProductoViewModel producto)
    {
        if (!Autorizado())
        {
            return RedirectToAction("Index", "Login");
        }

        ViewBag.AdminSection = "Productos";
        if (!ModelState.IsValid)
        {
            return View(producto);
        }

        repo.Insertar(producto);
        TempData["Exito"] = "Producto creado correctamente.";

        return RedirectToAction(nameof(Index));
    }

    [HttpGet("AdminProductos/Edit/{id:int}")]
    public IActionResult Edit(int id)
    {
        if (!Autorizado())
        {
            return RedirectToAction("Index", "Login");
        }

        var producto = repo.ObtenerPorId(id);
        ViewBag.AdminSection = "Productos";
        return producto is null ? NotFound() : View(producto);
    }

    [HttpPost("AdminProductos/Edit/{id:int}")]
    [ValidateAntiForgeryToken]
    public IActionResult Edit(int id, ProductoViewModel producto)
    {
        if (!Autorizado())
        {
            return RedirectToAction("Index", "Login");
        }

        if (id != producto.ID)
        {
            return BadRequest();
        }

        ViewBag.AdminSection = "Productos";
        if (!ModelState.IsValid)
        {
            return View(producto);
        }

        repo.Actualizar(producto);
        TempData["Exito"] = "Producto actualizado.";

        return RedirectToAction(nameof(Index));
    }

    [HttpPost("AdminProductos/Delete/{id:int}")]
    [ValidateAntiForgeryToken]
    public IActionResult Delete(int id)
    {
        if (!Autorizado())
        {
            return RedirectToAction("Index", "Login");
        }

        repo.Eliminar(id);
        TempData["Exito"] = "Producto eliminado.";

        return RedirectToAction(nameof(Index));
    }
}


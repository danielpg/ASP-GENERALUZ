using DSWI_GENERALUZ.Data;
using Microsoft.AspNetCore.Mvc;

namespace DSWI_GENERALUZ.Controllers;

public class CatalogoController(IProductoRepositorio productos) : Controller
{
    [HttpGet("productos")]
    [HttpGet("IndexController")]
    public IActionResult Index()
    {
        return View("Index", productos.Listar());
    }

    [HttpGet("producto/{id:int}")]
    [HttpGet("IndexController/Detalle/{id:int}")]
    public IActionResult Detalle(int id)
    {
        var producto = productos.ObtenerPorId(id);

        return producto is null
            ? NotFound()
            : View("Detalle", producto);
    }
}

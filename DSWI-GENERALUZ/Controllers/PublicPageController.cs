using DSWI_GENERALUZ.Data;
using Microsoft.AspNetCore.Mvc;

namespace DSWI_GENERALUZ.Controllers;

public class PublicPageController(IProductoRepositorio productos) : Controller
{
    [Route("/")]
    [Route("index")]
    [Route("index.html")]
    [Route("home/index")]
    public IActionResult Index()
    {
        return View(productos.Listar().Take(3).ToList());
    }

    [Route("nosotros")]
    [Route("nosotros.html")]
    public IActionResult Nosotros()
    {
        return View();
    }
}

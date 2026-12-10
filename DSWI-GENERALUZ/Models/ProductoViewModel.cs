using System.ComponentModel.DataAnnotations;

namespace DSWI_GENERALUZ.Models;

public class ProductoViewModel
{
    public int ID { get; set; }

    [Required(ErrorMessage = "El título es obligatorio"), StringLength(150)]
    [Display(Name = "Título")]
    public string Titulo { get; set; } = string.Empty;

    public string? Descripcion { get; set; }

    [Range(0, 99999999)]
    [Display(Name = "Precio")]
    public decimal Precio { get; set; }

    public int? Stock { get; set; }

    [Display(Name = "Imagen")]
    public string? ImagenUrl { get; set; }

    public int? Potencia { get; set; }

    public DateTime CreatedAt { get; set; }
}

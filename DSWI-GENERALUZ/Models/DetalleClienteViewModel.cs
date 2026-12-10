using System.ComponentModel.DataAnnotations;

namespace DSWI_GENERALUZ.Models;

public class DetalleClienteViewModel
{
    public int ID { get; set; }

    [Required, StringLength(100)]
    public string Nombre { get; set; } = string.Empty;

    [Required, EmailAddress, StringLength(150)]
    public string Email { get; set; } = string.Empty;

    [StringLength(20)]
    public string? Telefono { get; set; }

    public DateTime CreatedAt { get; set; }
}

using System.ComponentModel.DataAnnotations;

namespace DSWI_GENERALUZ.Models;

public class UsuarioViewModel
{
    public int ID { get; set; }

    [Required, StringLength(100)]
    public string Nombre { get; set; } = string.Empty;

    [Required, EmailAddress, StringLength(150)]
    public string Email { get; set; } = string.Empty;

    [Required, StringLength(255)]
    public string Password { get; set; } = string.Empty;

    public DateTime CreatedAt { get; set; }
}

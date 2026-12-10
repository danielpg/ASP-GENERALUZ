using System.ComponentModel.DataAnnotations;

namespace DSWI_GENERALUZ.Models;

public class DevolucionViewModel
{
    public int ID { get; set; }

    [Required]
    public int VentaID { get; set; }

    public string ClienteNombre { get; set; } = string.Empty;

    public string ProductoTitulo { get; set; } = string.Empty;

    public DateTime Fecha { get; set; }

    public string? Motivo { get; set; }

    public decimal? Monto { get; set; }

    [Required]
    public string Estado { get; set; } = "Solicitada";
}

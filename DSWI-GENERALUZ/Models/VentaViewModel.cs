using System.ComponentModel.DataAnnotations;

namespace DSWI_GENERALUZ.Models;

public class VentaViewModel
{
    public int ID { get; set; }

    [Required]
    public int DetalleClienteID { get; set; }

    public string ClienteNombre { get; set; } = string.Empty;

    public string ClienteEmail { get; set; } = string.Empty;

    public string? ClienteTelefono { get; set; }

    public DateTime Fecha { get; set; }

    public decimal? Total { get; set; }

    [Required]
    public decimal PrecioTotal { get; set; }

    [Required]
    public int ProductoID { get; set; }

    public string ProductoTitulo { get; set; } = string.Empty;

    [Required]
    public int EstadoVentaID { get; set; }

    public string EstadoVentaNombre { get; set; } = string.Empty;
}

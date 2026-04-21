using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.EntityFrameworkCore;

namespace APBD10.Models;

[Table("Shopping_Carts")]
[PrimaryKey(nameof(IdAccount), nameof(IdProduct))]
public class ShoppingCart
{
    [Column("FK_account")]
    public int IdAccount { get; set; }
    
    [ForeignKey(nameof(IdAccount))]
    public Account Account { get; set; }

    [Column("FK_product")]
    public int IdProduct { get; set; }
    
    [ForeignKey(nameof(IdProduct))]
    public Product Product { get; set; }

    [Column("amount")]
    public int Amount { get; set; }
}
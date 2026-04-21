using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using Microsoft.EntityFrameworkCore;

namespace APBD10.Models;

[Table("Products")]
public class Product
{
    [Key]
    [Column("PK_product")]
    public int ProductId { get; set; }
    
    [Column("name")]
    [MaxLength(100)]
    public string ProductName { get; set; }
    
    [Column("weight")]
    [Precision(5,2)]
    public decimal ProductWeight { get; set; }
    
    [Column("width")]
    [Precision(5,2)]
    public decimal ProductWidth { get; set; }
    
    [Column("height")]
    [Precision(5,2)]
    public decimal ProductHeight { get; set; }
    
    [Column("depth")]
    [Precision(5,2)]
    public decimal ProductDepth { get; set; }
    
    public ICollection<Category> Categories { get; set; }
}

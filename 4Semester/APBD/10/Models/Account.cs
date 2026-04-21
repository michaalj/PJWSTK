using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace APBD10.Models;

[Table("Accounts")]
public class Account
{
    [Key]
    [Column("PK_product")]
    public int AccountId { get; set; }
    
    [Column("FK_role")]
    public int AccountRole { get; set; }
    
    [Column("first_name")]
    [MaxLength(50)]
    public string AccountFirstName { get; set; }
    
    [Column("last_name")]
    [MaxLength(50)]
    public string AccountLastName { get; set; }
    
    [Column("email")]
    [MaxLength(80)]
    public string AccountEmail { get; set; }
    
    [Column("phone")]
    [StringLength(9, MinimumLength = 9)]
    [RegularExpression(@"^\d{9}$", ErrorMessage = "Phone number must be 9 digits")]
    public string? AccountPhone { get; set; }
    
    [ForeignKey(nameof(AccountRole))]
    public Role Role { get; set; }
}
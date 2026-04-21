namespace WebApplication4.DTOs;

public class ItemDto
{
    public int ItemId { get; set; }
    public string Name { get; set; }
    public decimal PricePerUnit { get; set; }
    public int LoyaltyPointsPerUnit { get; set; }
    public int Amount { get; set; }
}
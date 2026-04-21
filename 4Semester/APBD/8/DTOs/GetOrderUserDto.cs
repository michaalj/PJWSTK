namespace WebApplication4.DTOs
{
    public class GetOrderUserDto
    {
        public int OrderId { get; set; }
        public List<ItemDto> Items { get; set; }
        public decimal Price { get; set; }
        public int LoyaltyPoints { get; set; }
        public DateTime Date { get; set; }
    }
}
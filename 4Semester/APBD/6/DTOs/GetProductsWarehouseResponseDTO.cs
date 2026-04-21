namespace APBD6.DTOs

{
    public record GetProductsWarehouseResponse(
        int IdProductWarehouse,
        int IdWarehouse,
        int IdProduct,
        int IdOrder,
        int Amount,
        double Price,
        DateTime CreatedAt
        );

}

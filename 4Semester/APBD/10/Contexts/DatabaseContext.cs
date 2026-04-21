using APBD10.Models;
using Microsoft.EntityFrameworkCore;

namespace APBD10.Contexts;

public class DatabaseContext : DbContext
{
    public DbSet<Product> Products { get; set; }

    public DbSet<Category> Categories { get; set; }

    public DbSet<Role> Roles { get; set; }

    public DbSet<Account> Accounts { get; set; }
    
    public DbSet<ShoppingCart> ShoppingCarts { get; set; }

    protected DatabaseContext()
    {
    }

    public DatabaseContext(DbContextOptions options) : base(options)
    {
    }

    
    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Role>().HasData(
            new Role { RoleId = 1, RoleName = "Admin" },
            new Role { RoleId = 2, RoleName = "User" }
        );

        modelBuilder.Entity<Account>().HasData(
            new Account
            {
                AccountId = 1,
                AccountRole = 1,
                AccountFirstName = "John",
                AccountLastName = "Doe",
                AccountEmail = "john.doe@example.com",
                AccountPhone = "123456789"
            },
            new Account
            {
                AccountId = 2,
                AccountRole = 2,
                AccountFirstName = "Jane",
                AccountLastName = "Doe",
                AccountEmail = "jane.doe@example.com",
                AccountPhone = "987654321"
            }
        );

        modelBuilder.Entity<Product>().HasData(
            new Product
            {
                ProductId = 1,
                ProductName = "Product 1",
                ProductWeight = 1.5m,
                ProductWidth = 10.0m,
                ProductHeight = 5.0m,
                ProductDepth = 2.0m
            },
            new Product
            {
                ProductId = 2,
                ProductName = "Product 2",
                ProductWeight = 2.5m,
                ProductWidth = 15.0m,
                ProductHeight = 10.0m,
                ProductDepth = 3.0m
            }
        );

        modelBuilder.Entity<Category>().HasData(
            new Category
            {
                CategoryId = 1,
                CategoryName = "Category 1"
            },
            new Category
            {
                CategoryId = 2,
                CategoryName = "Category 2"
            }
        );

        modelBuilder.Entity<ShoppingCart>().HasData(
            new ShoppingCart
            {
                IdAccount = 1,
                IdProduct = 1,
                Amount = 2
            },
            new ShoppingCart
            {
                IdAccount = 2,
                IdProduct = 2,
                Amount = 3
            }
        );
    }
}
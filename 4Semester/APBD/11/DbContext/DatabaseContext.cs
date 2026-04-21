using JWT.Models;
using Microsoft.EntityFrameworkCore;

namespace JWT.DbContext;

public class DatabaseContext : Microsoft.EntityFrameworkCore.DbContext
{
    protected DatabaseContext()
    {
    }

    public DatabaseContext(DbContextOptions options) : base(options)
    {
    }

    public DbSet<UserRefreshToken> UserRefreshTokens { get; set; }
}

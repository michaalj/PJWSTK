using JWT.Models;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.IdentityModel.Tokens;
using System.ComponentModel.DataAnnotations;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using JWT.DbContext;

namespace JWT.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class AuthController : ControllerBase
    {
        private readonly IConfiguration _config;
        private readonly UserManager<IdentityUser> _userManager;
        private readonly DatabaseContext _context;

        public AuthController(IConfiguration config, UserManager<IdentityUser> userManager, DatabaseContext context)
        {
            _config = config;
            _userManager = userManager;
            _context = context;
        }

        [HttpPost("login")]
        public async Task<IActionResult> Login(LoginRequestModel model)
        {
            var user = await _userManager.FindByNameAsync(model.UserName);
            if (user != null && await _userManager.CheckPasswordAsync(user, model.Password))
            {
                var token = GenerateToken(user);
                var refreshToken = GenerateRefreshToken();
                
                await SaveRefreshToken(user, refreshToken);

                return Ok(new LoginResponseModel
                {
                    Token = token,
                    RefreshToken = refreshToken
                });
            }

            return Unauthorized("Wrong username or password");
        }

        [HttpPost("refresh")]
        public async Task<IActionResult> RefreshToken(RefreshTokenRequestModel requestModel)
        {
            var storedRefreshToken =
                _context.UserRefreshTokens.SingleOrDefault(x => x.RefreshToken == requestModel.RefreshToken);

            if (storedRefreshToken == null || storedRefreshToken.ExpiryDate < DateTime.UtcNow)
            {
                return Unauthorized("Invalid or expired refresh token");
            }

            var user = await _userManager.FindByNameAsync(storedRefreshToken.Username);
            if (user == null)
            {
                return Unauthorized("Invalid token");
            }

            var newToken = GenerateToken(user);
            var newRefreshToken = GenerateRefreshToken();
            
            storedRefreshToken.RefreshToken = newRefreshToken;
            storedRefreshToken.ExpiryDate = DateTime.UtcNow.AddDays(7);
            _context.UserRefreshTokens.Update(storedRefreshToken);
            await _context.SaveChangesAsync();

            return Ok(new LoginResponseModel
            {
                Token = newToken,
                RefreshToken = newRefreshToken
            });
        }

        [HttpPost("register")]
        public async Task<IActionResult> Register(RegisterRequestModel model)
        {
            var userExists = await _userManager.FindByNameAsync(model.UserName);
            if (userExists != null)
                return BadRequest("User already exists");

            var user = new IdentityUser
            {
                UserName = model.UserName,
                Email = model.UserName,
            };

            var result = await _userManager.CreateAsync(user, model.Password);
            if (!result.Succeeded)
                return BadRequest("User creation failed");
            
            var userRefreshToken = new UserRefreshToken
            {
                Username = user.UserName,
                Password = user.PasswordHash
            };
            _context.UserRefreshTokens.Add(userRefreshToken);
            await _context.SaveChangesAsync();

            return Ok("User created successfully");
        }

        private string GenerateToken(IdentityUser user)
        {
            var tokenHandler = new JwtSecurityTokenHandler();
            var key = Encoding.UTF8.GetBytes(_config["JWT:Key"]);
            var tokenDescriptor = new SecurityTokenDescriptor
            {
                Subject = new ClaimsIdentity(new Claim[]
                {
                    new Claim(ClaimTypes.Name, user.UserName)
                }),
                Expires = DateTime.UtcNow.AddMinutes(15),
                SigningCredentials = new SigningCredentials(new SymmetricSecurityKey(key),
                    SecurityAlgorithms.HmacSha256Signature)
            };
            var token = tokenHandler.CreateToken(tokenDescriptor);
            return tokenHandler.WriteToken(token);
        }

        private string GenerateRefreshToken()
        {
            var randomNumber = new byte[32];
            using (var rng = RandomNumberGenerator.Create())
            {
                rng.GetBytes(randomNumber);
                return Convert.ToBase64String(randomNumber);
            }
        }

        private async Task SaveRefreshToken(IdentityUser user, string refreshToken)
        {
            var userToken = new UserRefreshToken
            {
                Username = user.UserName,
                Password = user.PasswordHash,
                RefreshToken = refreshToken,
                ExpiryDate = DateTime.UtcNow.AddDays(7)
            };
            _context.UserRefreshTokens.Add(userToken);
            await _context.SaveChangesAsync();
        }
    }
}

public class RegisterRequestModel
{
    [Required]
    public string UserName { get; set; } = null!;
    [Required]
    public string Password { get; set; } = null!;
}

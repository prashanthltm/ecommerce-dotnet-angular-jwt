using Ecommerce.Api.Models;

namespace Ecommerce.Api.Services;

public interface IJwtService
{
    string GenerateToken(ApplicationUser user);
}

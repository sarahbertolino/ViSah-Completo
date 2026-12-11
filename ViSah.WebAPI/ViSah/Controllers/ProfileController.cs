using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using ViSah.Data;
using ViSah.Interfaces;

namespace ViSah.Controllers;

[ApiController, Authorize, Route("api/profile")]
public class ProfileController(AppDbContext db, ICloudinaryImageService imageService, IConfiguration configuration) : ControllerBase
{
    private int UserId => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    [HttpGet]
    public async Task<IActionResult> Get()
    {
        var profile = await db.Users.AsNoTracking().Where(x => x.Id == UserId)
            .Select(x => new { x.Id, x.Name, x.Email, x.PhotoUrl, x.Role }).SingleOrDefaultAsync();
        if (profile is null)
        {
            return NotFound();
        }

        return Ok(profile);
    }

    [HttpPut]
    public async Task<IActionResult> Update(ProfileInput request)
    {
        var user = await db.Users.FindAsync(UserId);
        if (user is null)
        {
            return NotFound();
        }

        if (string.IsNullOrWhiteSpace(request.Name))
        {
            return BadRequest(new { message = "O nome é obrigatório." });
        }

        user.Name = request.Name.Trim();
        user.PhotoUrl = request.PhotoUrl;
        if (!string.IsNullOrWhiteSpace(request.Password))
        {
            if (request.Password.Length < 8)
                return BadRequest(new { message = "A senha deve conter ao menos 8 caracteres." });
            user.PasswordHash = BCrypt.Net.BCrypt.HashPassword(request.Password);
        }

        await db.SaveChangesAsync();
        return NoContent();
    }

    [HttpPost("photo")]
    [Consumes("multipart/form-data")]
    [RequestSizeLimit(10 * 1024 * 1024)]
    public async Task<IActionResult> UploadPhoto(IFormFile image, CancellationToken cancellationToken)
    {
        try
        {
            var user = await db.Users.FindAsync([UserId], cancellationToken);
            if (user is null) return NotFound();
            var uploadedImage = await imageService.UploadAsync(
                image, configuration["Cloudinary:ProfilePhotosFolder"] ?? "visah/profiles", cancellationToken);
            var previousPublicId = GetCloudinaryPublicId(user.PhotoUrl);
            user.PhotoUrl = uploadedImage.Url;
            try { await db.SaveChangesAsync(cancellationToken); }
            catch
            {
                await TryDeleteImageAsync(uploadedImage.PublicId);
                throw;
            }
            if (previousPublicId is not null) await TryDeleteImageAsync(previousPublicId);
            return Ok(new { photoUrl = uploadedImage.Url });
        }
        catch (ArgumentException exception)
        {
            return BadRequest(new { message = exception.Message });
        }
    }

    private async Task TryDeleteImageAsync(string publicId)
    {
        try { await imageService.DeleteAsync(publicId); }
        catch (Exception) { /* A falha ao limpar a imagem antiga não desfaz a foto já salva. */ }
    }

    private static string? GetCloudinaryPublicId(string? imageUrl)
    {
        if (!Uri.TryCreate(imageUrl, UriKind.Absolute, out var uri) ||
            !uri.Host.EndsWith("cloudinary.com", StringComparison.OrdinalIgnoreCase)) return null;
        var segments = uri.AbsolutePath.Split('/', StringSplitOptions.RemoveEmptyEntries);
        var uploadIndex = Array.FindIndex(segments, segment => segment.Equals("upload", StringComparison.OrdinalIgnoreCase));
        if (uploadIndex < 0 || uploadIndex + 1 >= segments.Length) return null;
        var assetSegments = segments.Skip(uploadIndex + 1).ToArray();
        if (assetSegments.Length > 0 && assetSegments[0].Length > 1 && assetSegments[0][0] == 'v' &&
            assetSegments[0].AsSpan(1).ToString().All(char.IsDigit)) assetSegments = assetSegments.Skip(1).ToArray();
        if (assetSegments.Length == 0) return null;
        var last = assetSegments[^1];
        var extension = last.LastIndexOf('.');
        if (extension > 0) assetSegments[^1] = last[..extension];
        return string.Join('/', assetSegments);
    }
}

public record ProfileInput(string Name, string? PhotoUrl, string? Password);

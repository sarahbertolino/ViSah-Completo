using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using ViSah.Data;
using ViSah.Models;
using ViSah.Interfaces;

namespace ViSah.Controllers;

[ApiController]
[Route("api/artists")]
public class ArtistsController(AppDbContext db, ICoverManagementService coverService) : ControllerBase
{
    [HttpGet]
    public Task<List<Artist>> Get() => db.Artists.AsNoTracking().OrderBy(x => x.Name).ToListAsync();

    [HttpGet("{id:int}")]
    public async Task<IActionResult> Get(int id)
    {
        var artist = await db.Artists.AsNoTracking().Include(a => a.Albums)
            .SingleOrDefaultAsync(a => a.Id == id);
        if (artist is null)
        {
            return NotFound();
        }

        return Ok(artist);
    }

    [Authorize(Roles = "Admin"), HttpPost]
    public async Task<IActionResult> Create(Artist x)
    {
        db.Artists.Add(x);
        await db.SaveChangesAsync();
        return CreatedAtAction(nameof(Get), new { id = x.Id }, x);
    }

    [Authorize(Roles = "Admin"), HttpPost("{id:int}/photo")]
    [Consumes("multipart/form-data")]
    [RequestSizeLimit(10 * 1024 * 1024)]
    public async Task<IActionResult> UploadPhoto(int id, IFormFile image, CancellationToken cancellationToken)
    {
        try
        {
            var uploadedImage = await coverService.UploadArtistPhotoAsync(id, image, cancellationToken);
            if (uploadedImage is null) return NotFound(new { message = "Artista não encontrado." });
            return Ok(new { artistId = id, photoUrl = uploadedImage.Url });
        }
        catch (ArgumentException exception)
        {
            return BadRequest(new { message = exception.Message });
        }
    }

    [Authorize(Roles = "Admin"), HttpPut("{id:int}")]
    public async Task<IActionResult> Update(int id, Artist v)
    {
        var x = await db.Artists.FindAsync(id);
        if (x is null)
        {
            return NotFound();
        }

        x.Name = v.Name;
        x.Biography = v.Biography;
        x.PhotoUrl = v.PhotoUrl;
        await db.SaveChangesAsync();
        return NoContent();
    }

    [Authorize(Roles = "Admin"), HttpDelete("{id:int}")]
    public async Task<IActionResult> Delete(int id)
    {
        var x = await db.Artists.FindAsync(id);
        if (x is null)
        {
            return NotFound();
        }

        if (await db.Tracks.AnyAsync(track => track.ArtistId == id))
        {
            return Conflict(new { message = "Este artista ainda possui músicas. Remova ou reassocie as faixas antes de excluí-lo." });
        }

        var albums = await db.Albums.Where(album => album.ArtistId == id).ToListAsync();
        var favorites = await db.Favorites.Where(favorite => favorite.ArtistId == id).ToListAsync();
        db.Favorites.RemoveRange(favorites);
        db.Albums.RemoveRange(albums);

        db.Artists.Remove(x);
        await db.SaveChangesAsync();
        return NoContent();
    }
}

-- Importação dos EPs de ILLIT para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'ILLIT');
IF @ArtistId IS NULL THROW 50001, 'Artista ILLIT não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'bomb (EP)', '20250616'),
(N'I''LL LIKE YOU (EP)', '20241021'),
(N'SUPER REAL ME (EP)', '20240325');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'bomb (EP)',N'little monster',2,6),
(N'bomb (EP)',N'Billyeoon Goyangi (Do the Dance)',2,6),
(N'bomb (EP)',N'jellyous',2,2),
(N'bomb (EP)',N'oops!',2,6),
(N'bomb (EP)',N'bamsopoong',2,3),
(N'I''LL LIKE YOU (EP)',N'I''ll Like You',2,2),
(N'I''LL LIKE YOU (EP)',N'Cherish (My Love)',2,6),
(N'I''LL LIKE YOU (EP)',N'IYKYK (If You Know You Know)',2,6),
(N'I''LL LIKE YOU (EP)',N'Pimple',2,4),
(N'I''LL LIKE YOU (EP)',N'Tick-Tack',2,6),
(N'SUPER REAL ME (EP)',N'My World',2,3),
(N'SUPER REAL ME (EP)',N'Magnetic',2,6),
(N'SUPER REAL ME (EP)',N'Midnight Fiction',2,3),
(N'SUPER REAL ME (EP)',N'Lucky Girl Syndrome',2,2);

IF EXISTS (SELECT 1 FROM @Tracks t LEFT JOIN dbo.Genres g ON g.Id=t.GenreId WHERE g.Id IS NULL)
    THROW 50002, 'Há gênero ausente no banco.', 1;
IF EXISTS (SELECT 1 FROM @Tracks t LEFT JOIN dbo.Moods m ON m.Id=t.MoodId WHERE m.Id IS NULL)
    THROW 50003, 'Há mood ausente no banco.', 1;

BEGIN TRANSACTION;
INSERT INTO dbo.Albums (Title, ArtistId, ReleaseDate, CoverUrl, CoverPublicId)
SELECT a.Title, @ArtistId, a.ReleaseDate, NULL, NULL
FROM @Albums a
WHERE NOT EXISTS (SELECT 1 FROM dbo.Albums x WHERE x.ArtistId=@ArtistId AND x.Title=a.Title);

INSERT INTO dbo.Tracks (Title, ArtistId, AlbumId, GenreId, MoodId, DurationSeconds, AudioUrl, AudioPublicId, CoverUrl, CoverPublicId, CreatedAt, PlayCount)
SELECT t.Title, @ArtistId, a.Id, t.GenreId, t.MoodId, 180, NULL, NULL, NULL, NULL, SYSUTCDATETIME(), 0
FROM @Tracks t
JOIN dbo.Albums a ON a.ArtistId=@ArtistId AND a.Title=t.AlbumTitle
WHERE NOT EXISTS (SELECT 1 FROM dbo.Tracks x WHERE x.ArtistId=@ArtistId AND x.AlbumId=a.Id AND x.Title=t.Title);
COMMIT TRANSACTION;

SELECT a.Title AS Album, COUNT(t.Id) AS Faixas, a.CoverUrl AS Capa
FROM dbo.Albums a LEFT JOIN dbo.Tracks t ON t.AlbumId=a.Id
WHERE a.ArtistId=@ArtistId AND a.Title IN (SELECT Title FROM @Albums)
GROUP BY a.Title, a.CoverUrl
ORDER BY a.Title;

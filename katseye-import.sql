-- Importação dos EPs de KATSEYE para o ViSahDB.
-- Inclui Unloveu como faixa bônus da edição Target de WILD.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'KATSEYE');
IF @ArtistId IS NULL THROW 50001, 'Artista KATSEYE não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'WILD (EP)', '20260814'),
(N'BEAUTIFUL CHAOS (EP)', '20250627'),
(N'SIS (Soft Is Strong) (EP)', '20240816');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'WILD (EP)',N'PINKY UP',2,6),
(N'WILD (EP)',N'Animal',2,2),
(N'WILD (EP)',N'Hootie Frutti',5,6),
(N'WILD (EP)',N'Bel Air',2,5),
(N'WILD (EP)',N'That Way',2,3),
(N'WILD (EP)',N'Unloveu (Bonus Track)',2,5),
(N'BEAUTIFUL CHAOS (EP)',N'Gnarly',2,6),
(N'BEAUTIFUL CHAOS (EP)',N'Gabriela',2,6),
(N'BEAUTIFUL CHAOS (EP)',N'Gameboy',2,6),
(N'BEAUTIFUL CHAOS (EP)',N'Mean Girls',2,6),
(N'BEAUTIFUL CHAOS (EP)',N'M.I.A',2,6),
(N'SIS (Soft Is Strong) (EP)',N'Debut',2,6),
(N'SIS (Soft Is Strong) (EP)',N'Touch',2,6),
(N'SIS (Soft Is Strong) (EP)',N'My Way',2,2),
(N'SIS (Soft Is Strong) (EP)',N'I''m Pretty',2,2),
(N'SIS (Soft Is Strong) (EP)',N'Tonight I Might',4,4);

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

-- Importação de Addison Rae para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Addison Rae');
IF @ArtistId IS NULL THROW 50001, 'Artista Addison Rae não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Addison', '20250606'),
(N'AR (EP)', '20230818'),
(N'Aquamarine / Arcamarine (Single)', '20241115'),
(N'Obsessed (Single)', '20210318');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'Addison',N'New York',2,6),(N'Addison',N'Diet Pepsi',2,3),(N'Addison',N'Money is Everything',2,6),
(N'Addison',N'Aquamarine',2,6),(N'Addison',N'Lost & Found',2,4),(N'Addison',N'High Fashion',2,6),
(N'Addison',N'Summer Forever',2,2),(N'Addison',N'In the Rain',2,5),(N'Addison',N'Fame is a Gun',2,6),
(N'Addison',N'Times Like These',2,3),(N'Addison',N'Life''s No Fun Through Clear Waters',2,4),(N'Addison',N'Headphones On',2,3),
(N'AR (EP)',N'I got it bad',2,5),(N'AR (EP)',N'2 die 4 (feat. Charli XCX)',2,6),
(N'AR (EP)',N'Nothing On (But the Radio)',2,2),(N'AR (EP)',N'it could''ve been u',2,4),
(N'Aquamarine / Arcamarine (Single)',N'Aquamarine / Arcamarine',2,6),
(N'Obsessed (Single)',N'Obsessed',2,6);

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

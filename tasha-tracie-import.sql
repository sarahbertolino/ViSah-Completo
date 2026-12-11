-- Importação dos EPs oficiais de Tasha & Tracie para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Tasha & Tracie');
IF @ArtistId IS NULL THROW 50001, 'Artista Tasha & Tracie não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Yin Yang (EP)', '20230608'),
(N'Diretoria (EP)', '20210819'),
(N'Rouff (EP)', '20191020');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'Yin Yang (EP)',N'DRAKE DA CAPITAL',3,4),(N'Yin Yang (EP)',N'DESCE LICOR',5,6),
(N'Yin Yang (EP)',N'FECHAMENTO',4,4),(N'Yin Yang (EP)',N'TOM SOBRE TOM',3,4),
(N'Yin Yang (EP)',N'FORTAL',4,3),(N'Yin Yang (EP)',N'DIA DE BAILE',5,6),
(N'Diretoria (EP)',N'Wanna Be''s (intro)',3,4),(N'Diretoria (EP)',N'Rouff',3,6),
(N'Diretoria (EP)',N'Amarrou (feat. Veigh)',3,6),(N'Diretoria (EP)',N'Cheat Code (feat. Vinex)',3,6),
(N'Diretoria (EP)',N'Lui Lui (feat. Febem & ONNiKA)',3,6),(N'Diretoria (EP)',N'SUV (feat. Yunk Vino)',5,6),
(N'Diretoria (EP)',N'Diretoria',3,6),
(N'Rouff (EP)',N'Flo Jo',3,6),(N'Rouff (EP)',N'As Mais Braba',3,6),
(N'Rouff (EP)',N'Yvonne Fair',3,6),(N'Rouff (EP)',N'E.d.b.b',3,6),
(N'Rouff (EP)',N'Cachorraz Kamikaze',5,6);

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

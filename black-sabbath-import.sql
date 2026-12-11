-- Importa os álbuns do Black Sabbath no catálogo do ViSah.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Black Sabbath');
IF @ArtistId IS NULL THROW 50001, 'Artista Black Sabbath não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Master of Reality', '19710721'),
(N'Paranoid', '19700918'),
(N'Black Sabbath', '19700213');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Master of Reality',N'Sweet Leaf',N'Dançante'),
(N'Master of Reality',N'After Forever',N'Alegre'),
(N'Master of Reality',N'Embryo',N'Relax'),
(N'Master of Reality',N'Children of the Grave',N'Dançante'),
(N'Master of Reality',N'Orchid',N'Relax'),
(N'Master of Reality',N'Lord of This World',N'Dançante'),
(N'Master of Reality',N'Solitude',N'Triste'),
(N'Master of Reality',N'Into the Void',N'Profundo'),
(N'Paranoid',N'War Pigs',N'Profundo'),
(N'Paranoid',N'Paranoid',N'Dançante'),
(N'Paranoid',N'Planet Caravan',N'Relax'),
(N'Paranoid',N'Iron Man',N'Dançante'),
(N'Paranoid',N'Electric Funeral',N'Profundo'),
(N'Paranoid',N'Hand of Doom',N'Profundo'),
(N'Paranoid',N'Rat Salad',N'Dançante'),
(N'Paranoid',N'Fairies Wear Boots',N'Dançante'),
(N'Black Sabbath',N'Black Sabbath',N'Profundo'),
(N'Black Sabbath',N'The Wizard',N'Dançante'),
(N'Black Sabbath',N'Behind the Wall of Sleep',N'Profundo'),
(N'Black Sabbath',N'N.I.B.',N'Dançante'),
(N'Black Sabbath',N'Evil Woman',N'Dançante'),
(N'Black Sabbath',N'Sleeping Village',N'Relax'),
(N'Black Sabbath',N'Warning',N'Profundo');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'Rock';
IF @GenreId IS NULL THROW 50002, 'Gênero Rock não encontrado no banco.', 1;

INSERT INTO @Moods (Name, Id)
SELECT Name, Id FROM dbo.Moods
WHERE Name IN (N'Alegre', N'Relax', N'Profundo', N'Dançante', N'Triste');
IF (SELECT COUNT(*) FROM @Moods) <> 5 THROW 50003, 'Falta um ou mais moods necessários no banco.', 1;

INSERT INTO dbo.Albums (Title, ArtistId, ReleaseDate, CoverUrl, CoverPublicId)
SELECT a.Title, @ArtistId, a.ReleaseDate, NULL, NULL
FROM @Albums a
WHERE NOT EXISTS (SELECT 1 FROM dbo.Albums x WHERE x.ArtistId=@ArtistId AND x.Title=a.Title);

INSERT INTO dbo.Tracks (Title, ArtistId, AlbumId, GenreId, MoodId, DurationSeconds, AudioUrl, AudioPublicId, CoverUrl, CoverPublicId, CreatedAt, PlayCount)
SELECT t.Title, @ArtistId, a.Id, @GenreId, m.Id, 180, NULL, NULL, NULL, NULL, SYSUTCDATETIME(), 0
FROM @Tracks t
JOIN dbo.Albums a ON a.ArtistId=@ArtistId AND a.Title=t.AlbumTitle
JOIN @Moods m ON m.Name=t.MoodName
WHERE NOT EXISTS (SELECT 1 FROM dbo.Tracks x WHERE x.ArtistId=@ArtistId AND x.AlbumId=a.Id AND x.Title=t.Title);
COMMIT TRANSACTION;

SELECT a.Title AS Album, COUNT(t.Id) AS Faixas, a.ReleaseDate, a.CoverUrl AS Capa,
       COUNT(DISTINCT t.GenreId) AS Generos,
       MAX(CASE WHEN t.AudioUrl IS NOT NULL THEN 1 ELSE 0 END) AS TemAudio
FROM dbo.Albums a LEFT JOIN dbo.Tracks t ON t.AlbumId=a.Id
WHERE a.ArtistId=@ArtistId AND a.Title IN (SELECT Title FROM @Albums)
GROUP BY a.Title, a.ReleaseDate, a.CoverUrl
ORDER BY a.Title;

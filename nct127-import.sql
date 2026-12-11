-- Importa os álbuns do NCT 127 no catálogo do ViSah.
-- As capas e os arquivos de áudio ficam em branco para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name IN (N'NCT 127', N'NCT127', N'NCT'));
IF @ArtistId IS NULL THROW 50001, 'Artista NCT 127 não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'WALK', '20240715'),
(N'Fact Check', '20231006'),
(N'2 Baddies', '20220916');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'WALK',N'Intro: Wall to Wall',N'Profundo'),
(N'WALK',N'Walk',N'Dançante'),
(N'WALK',N'No Clue',N'Alegre'),
(N'WALK',N'Orange Seoul',N'Alegre'),
(N'WALK',N'Pricey',N'Dançante'),
(N'WALK',N'Time Capsule',N'Relax'),
(N'WALK',N'Can''t Help Myself',N'Dançante'),
(N'WALK',N'Rain Drop',N'Relax'),
(N'WALK',N'Gas',N'Dançante'),
(N'WALK',N'Suddenly',N'Profundo'),
(N'WALK',N'Meaning of Love',N'Profundo'),
(N'Fact Check',N'Fact Check',N'Dançante'),
(N'Fact Check',N'Space',N'Relax'),
(N'Fact Check',N'Parade',N'Dançante'),
(N'Fact Check',N'Angel Eyes',N'Profundo'),
(N'Fact Check',N'Yacht',N'Relax'),
(N'Fact Check',N'Je Ne Sais Quoi',N'Dançante'),
(N'Fact Check',N'Love Is a Beauty',N'Profundo'),
(N'Fact Check',N'Misty',N'Relax'),
(N'Fact Check',N'Real Life',N'Alegre'),
(N'2 Baddies',N'Faster',N'Dançante'),
(N'2 Baddies',N'2 Baddies',N'Dançante'),
(N'2 Baddies',N'Time Lapse',N'Profundo'),
(N'2 Baddies',N'Crash Landing',N'Dançante'),
(N'2 Baddies',N'Designer',N'Dançante'),
(N'2 Baddies',N'Gold Dust',N'Relax'),
(N'2 Baddies',N'Black Clouds',N'Profundo'),
(N'2 Baddies',N'Playback',N'Alegre'),
(N'2 Baddies',N'Tasty',N'Dançante'),
(N'2 Baddies',N'Vitamin',N'Alegre'),
(N'2 Baddies',N'LOL (Laugh-Out-Loud)',N'Alegre'),
(N'2 Baddies',N'1, 2, 7 (Time Stops)',N'Alegre');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'Pop';
IF @GenreId IS NULL THROW 50002, 'Gênero Pop não encontrado no banco.', 1;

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

SELECT a.Title AS Album, COUNT(t.Id) AS Faixas, a.CoverUrl AS Capa,
       COUNT(DISTINCT t.GenreId) AS Generos,
       MAX(CASE WHEN t.AudioUrl IS NOT NULL THEN 1 ELSE 0 END) AS TemAudio
FROM dbo.Albums a LEFT JOIN dbo.Tracks t ON t.AlbumId=a.Id
WHERE a.ArtistId=@ArtistId AND a.Title IN (SELECT Title FROM @Albums)
GROUP BY a.Title, a.CoverUrl
ORDER BY a.Title;

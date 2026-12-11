-- Importa os álbuns do Queen no catálogo do ViSah.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Queen');
IF @ArtistId IS NULL THROW 50001, 'Artista Queen não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Innuendo', '19910204'),
(N'The Game', '19800630'),
(N'A Night at the Opera', '19751121');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Innuendo',N'Innuendo',N'Profundo'),
(N'Innuendo',N'I''m Going Slightly Mad',N'Alegre'),
(N'Innuendo',N'Headlong',N'Dançante'),
(N'Innuendo',N'I Can''t Live With You',N'Dançante'),
(N'Innuendo',N'Don''t Try So Hard',N'Relax'),
(N'Innuendo',N'Ride the Wild Wind',N'Dançante'),
(N'Innuendo',N'All God''s People',N'Alegre'),
(N'Innuendo',N'These Are the Days of Our Lives',N'Triste'),
(N'Innuendo',N'Delilah',N'Alegre'),
(N'Innuendo',N'The Hitman',N'Dançante'),
(N'Innuendo',N'Bijou',N'Relax'),
(N'Innuendo',N'The Show Must Go On',N'Profundo'),
(N'The Game',N'Play the Game',N'Alegre'),
(N'The Game',N'Dragon Attack',N'Dançante'),
(N'The Game',N'Another One Bites the Dust',N'Dançante'),
(N'The Game',N'Need Your Loving Tonight',N'Alegre'),
(N'The Game',N'Crazy Little Thing Called Love',N'Alegre'),
(N'The Game',N'Rock It (Prime Jive)',N'Dançante'),
(N'The Game',N'Don''t Try Suicide',N'Alegre'),
(N'The Game',N'Sail Away Sweet Sister',N'Triste'),
(N'The Game',N'Coming Soon',N'Alegre'),
(N'The Game',N'Save Me',N'Triste'),
(N'A Night at the Opera',N'Death on Two Legs (Dedicated to...)',N'Profundo'),
(N'A Night at the Opera',N'Lazing on a Sunday Afternoon',N'Alegre'),
(N'A Night at the Opera',N'I''m in Love with My Car',N'Dançante'),
(N'A Night at the Opera',N'You''re My Best Friend',N'Alegre'),
(N'A Night at the Opera',N'''39',N'Profundo'),
(N'A Night at the Opera',N'Sweet Lady',N'Dançante'),
(N'A Night at the Opera',N'Seaside Rendezvous',N'Alegre'),
(N'A Night at the Opera',N'The Prophet''s Song',N'Profundo'),
(N'A Night at the Opera',N'Love of My Life',N'Triste'),
(N'A Night at the Opera',N'Good Company',N'Alegre'),
(N'A Night at the Opera',N'Bohemian Rhapsody',N'Profundo'),
(N'A Night at the Opera',N'God Save the Queen',N'Profundo');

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

SELECT a.Title AS Album, COUNT(t.Id) AS Faixas, a.CoverUrl AS Capa,
       COUNT(DISTINCT t.GenreId) AS Generos,
       MAX(CASE WHEN t.AudioUrl IS NOT NULL THEN 1 ELSE 0 END) AS TemAudio
FROM dbo.Albums a LEFT JOIN dbo.Tracks t ON t.AlbumId=a.Id
WHERE a.ArtistId=@ArtistId AND a.Title IN (SELECT Title FROM @Albums)
GROUP BY a.Title, a.CoverUrl
ORDER BY a.Title;

-- Importa os álbuns do Nirvana no catálogo do ViSah.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Nirvana');
IF @ArtistId IS NULL THROW 50001, 'Artista Nirvana não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'In Utero', '19930921'),
(N'Nevermind', '19910924'),
(N'Bleach', '19890615');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'In Utero',N'Serve the Servants',N'Dançante'),
(N'In Utero',N'Scentless Apprentice',N'Dançante'),
(N'In Utero',N'Heart-Shaped Box',N'Profundo'),
(N'In Utero',N'Rape Me',N'Dançante'),
(N'In Utero',N'Frances Farmer Will Have Her Revenge on Seattle',N'Profundo'),
(N'In Utero',N'Dumb',N'Triste'),
(N'In Utero',N'Very Ape',N'Dançante'),
(N'In Utero',N'Milk It',N'Profundo'),
(N'In Utero',N'Pennyroyal Tea',N'Triste'),
(N'In Utero',N'Radio Friendly Unit Shifter',N'Dançante'),
(N'In Utero',N'tourette''s',N'Dançante'),
(N'In Utero',N'All Apologies',N'Triste'),
(N'Nevermind',N'Smells Like Teen Spirit',N'Dançante'),
(N'Nevermind',N'In Bloom',N'Dançante'),
(N'Nevermind',N'Come as You Are',N'Relax'),
(N'Nevermind',N'Breed',N'Dançante'),
(N'Nevermind',N'Lithium',N'Dançante'),
(N'Nevermind',N'Polly',N'Profundo'),
(N'Nevermind',N'Territorial Pissings',N'Dançante'),
(N'Nevermind',N'Drain You',N'Dançante'),
(N'Nevermind',N'Lounge Act',N'Dançante'),
(N'Nevermind',N'Stay Away',N'Dançante'),
(N'Nevermind',N'On a Plain',N'Profundo'),
(N'Nevermind',N'Something in the Way',N'Triste'),
(N'Bleach',N'Blew',N'Dançante'),
(N'Bleach',N'Floyd the Barber',N'Dançante'),
(N'Bleach',N'About a Girl',N'Alegre'),
(N'Bleach',N'School',N'Dançante'),
(N'Bleach',N'Love Buzz',N'Dançante'),
(N'Bleach',N'Paper Cuts',N'Profundo'),
(N'Bleach',N'Negative Creep',N'Dançante'),
(N'Bleach',N'Scoff',N'Dançante'),
(N'Bleach',N'Swap Meet',N'Dançante'),
(N'Bleach',N'Mr. Moustache',N'Dançante'),
(N'Bleach',N'Sifting',N'Profundo');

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

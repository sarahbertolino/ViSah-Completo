-- Importa os álbuns do Stray Kids no catálogo do ViSah.
-- Cria o artista e o gênero K-pop caso ainda não existam.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int;
DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'SUIATSU', '20261125'),
(N'THIS & THAT', '20260807'),
(N'KARMA', '20250822');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreName nvarchar(80), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'SUIATSU',N'SUIATSU',N'K-pop',N'Dançante'),
(N'SUIATSU',N'TEMPLE',N'Rap',N'Dançante'),
(N'SUIATSU',N'Lonely Night',N'Pop',N'Triste'),
(N'SUIATSU',N'LAST TAKE',N'Pop',N'Profundo'),
(N'SUIATSU',N'Christmas Love (Party Version)',N'Pop',N'Alegre'),
(N'SUIATSU',N'SUIATSU (Deep Version)',N'K-pop',N'Profundo'),
(N'SUIATSU',N'SUIATSU (Boost Version)',N'K-pop',N'Dançante'),
(N'THIS & THAT',N'RUN IT',N'Rap',N'Dançante'),
(N'THIS & THAT',N'This & That',N'K-pop',N'Dançante'),
(N'THIS & THAT',N'After You',N'R&B',N'Profundo'),
(N'THIS & THAT',N'FARMING',N'K-pop',N'Dançante'),
(N'THIS & THAT',N'I Do',N'Pop',N'Profundo'),
(N'THIS & THAT',N'Way Out',N'R&B',N'Triste'),
(N'THIS & THAT',N'Back Then',N'Pop',N'Profundo'),
(N'THIS & THAT',N'This & That (Festival Version)',N'K-pop',N'Dançante'),
(N'KARMA',N'BLEEP',N'Rap',N'Dançante'),
(N'KARMA',N'CEREMONY',N'K-pop',N'Dançante'),
(N'KARMA',N'CREED',N'K-pop',N'Profundo'),
(N'KARMA',N'MESS',N'Rap',N'Dançante'),
(N'KARMA',N'In My Head',N'K-pop',N'Dançante'),
(N'KARMA',N'Half Time',N'Pop',N'Relax'),
(N'KARMA',N'Phoenix',N'K-pop',N'Alegre'),
(N'KARMA',N'Ghost',N'Pop',N'Profundo'),
(N'KARMA',N'0801',N'Pop',N'Profundo'),
(N'KARMA',N'CEREMONY (Festival Version)',N'K-pop',N'Dançante'),
(N'KARMA',N'CEREMONY (English Version)',N'K-pop',N'Dançante');

DECLARE @Genres TABLE (Name nvarchar(80), Id int);
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @ArtistId=Id FROM dbo.Artists WHERE Name=N'Stray Kids';
IF @ArtistId IS NULL
BEGIN
    INSERT INTO dbo.Artists (Name,Biography,PhotoUrl,PlayCount)
    VALUES (N'Stray Kids',NULL,NULL,0);
    SET @ArtistId=CONVERT(int,SCOPE_IDENTITY());
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Genres WHERE Name=N'K-pop')
    INSERT INTO dbo.Genres (Name) VALUES (N'K-pop');

INSERT INTO @Genres (Name,Id)
SELECT Name,Id FROM dbo.Genres WHERE Name IN (N'K-pop',N'Pop',N'Rap',N'R&B');
IF (SELECT COUNT(*) FROM @Genres) <> 4 THROW 50002, 'Falta um ou mais gêneros necessários no banco.', 1;

INSERT INTO @Moods (Name,Id)
SELECT Name,Id FROM dbo.Moods WHERE Name IN (N'Alegre',N'Relax',N'Profundo',N'Dançante',N'Triste');
IF (SELECT COUNT(*) FROM @Moods) <> 5 THROW 50003, 'Falta um ou mais moods necessários no banco.', 1;

INSERT INTO dbo.Albums (Title,ArtistId,ReleaseDate,CoverUrl,CoverPublicId)
SELECT a.Title,@ArtistId,a.ReleaseDate,NULL,NULL FROM @Albums a
WHERE NOT EXISTS (SELECT 1 FROM dbo.Albums x WHERE x.ArtistId=@ArtistId AND x.Title=a.Title);

INSERT INTO dbo.Tracks (Title,ArtistId,AlbumId,GenreId,MoodId,DurationSeconds,AudioUrl,AudioPublicId,CoverUrl,CoverPublicId,CreatedAt,PlayCount)
SELECT t.Title,@ArtistId,a.Id,g.Id,m.Id,180,NULL,NULL,NULL,NULL,SYSUTCDATETIME(),0
FROM @Tracks t
JOIN dbo.Albums a ON a.ArtistId=@ArtistId AND a.Title=t.AlbumTitle
JOIN @Genres g ON g.Name=t.GenreName
JOIN @Moods m ON m.Name=t.MoodName
WHERE NOT EXISTS (SELECT 1 FROM dbo.Tracks x WHERE x.ArtistId=@ArtistId AND x.AlbumId=a.Id AND x.Title=t.Title);
COMMIT TRANSACTION;

SELECT a.Title AS Album,COUNT(t.Id) AS Faixas,a.ReleaseDate,COUNT(DISTINCT t.GenreId) AS Generos
FROM dbo.Albums a LEFT JOIN dbo.Tracks t ON t.AlbumId=a.Id
WHERE a.ArtistId=@ArtistId AND a.Title IN (SELECT Title FROM @Albums)
GROUP BY a.Title,a.ReleaseDate ORDER BY a.Title;

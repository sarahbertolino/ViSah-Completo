-- Importa os álbuns da Lady Gaga no catálogo do ViSah.
-- Cria a artista caso ainda não exista.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int;
DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'MAYHEM', '20250307'),
(N'Chromatica', '20200529'),
(N'The Fame Monster', '20091118');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'MAYHEM',N'Disease',N'Dançante'),
(N'MAYHEM',N'Abracadabra',N'Dançante'),
(N'MAYHEM',N'Garden of Eden',N'Dançante'),
(N'MAYHEM',N'Perfect Celebrity',N'Dançante'),
(N'MAYHEM',N'Vanish Into You',N'Profundo'),
(N'MAYHEM',N'Killah (feat. Gesaffelstein)',N'Dançante'),
(N'MAYHEM',N'Zombieboy',N'Dançante'),
(N'MAYHEM',N'LoveDrug',N'Alegre'),
(N'MAYHEM',N'How Bad Do U Want Me',N'Dançante'),
(N'MAYHEM',N'Don''t Call Tonight',N'Dançante'),
(N'MAYHEM',N'Shadow Of A Man',N'Dançante'),
(N'MAYHEM',N'The Beast',N'Profundo'),
(N'MAYHEM',N'Blade of Grass',N'Profundo'),
(N'MAYHEM',N'Die With A Smile (with Bruno Mars)',N'Profundo'),
(N'Chromatica',N'Chromatica I',N'Relax'),
(N'Chromatica',N'Alice',N'Dançante'),
(N'Chromatica',N'Stupid Love',N'Alegre'),
(N'Chromatica',N'Rain On Me (with Ariana Grande)',N'Dançante'),
(N'Chromatica',N'Free Woman',N'Alegre'),
(N'Chromatica',N'Fun Tonight',N'Triste'),
(N'Chromatica',N'Chromatica II',N'Relax'),
(N'Chromatica',N'911',N'Dançante'),
(N'Chromatica',N'Plastic Doll',N'Dançante'),
(N'Chromatica',N'Sour Candy (with BLACKPINK)',N'Dançante'),
(N'Chromatica',N'Enigma',N'Dançante'),
(N'Chromatica',N'Replay',N'Dançante'),
(N'Chromatica',N'Chromatica III',N'Relax'),
(N'Chromatica',N'Sine From Above (with Elton John)',N'Alegre'),
(N'Chromatica',N'1000 Doves',N'Profundo'),
(N'Chromatica',N'Babylon',N'Dançante'),
(N'The Fame Monster',N'Bad Romance',N'Dançante'),
(N'The Fame Monster',N'Alejandro',N'Dançante'),
(N'The Fame Monster',N'Monster',N'Dançante'),
(N'The Fame Monster',N'Speechless',N'Profundo'),
(N'The Fame Monster',N'Dance in the Dark',N'Dançante'),
(N'The Fame Monster',N'Telephone (feat. Beyoncé)',N'Dançante'),
(N'The Fame Monster',N'So Happy I Could Die',N'Dançante'),
(N'The Fame Monster',N'Teeth',N'Dançante');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @ArtistId=Id FROM dbo.Artists WHERE Name=N'Lady Gaga';
IF @ArtistId IS NULL
BEGIN
    INSERT INTO dbo.Artists (Name, Biography, PhotoUrl, PlayCount)
    VALUES (N'Lady Gaga', NULL, NULL, 0);
    SET @ArtistId=CONVERT(int, SCOPE_IDENTITY());
END;

SELECT TOP (1) @GenreId=Id FROM dbo.Genres WHERE Name=N'Pop';
IF @GenreId IS NULL THROW 50002, 'Gênero Pop não encontrado no banco.', 1;

INSERT INTO @Moods (Name,Id)
SELECT Name,Id FROM dbo.Moods
WHERE Name IN (N'Alegre',N'Relax',N'Profundo',N'Dançante',N'Triste');
IF (SELECT COUNT(*) FROM @Moods) <> 5 THROW 50003, 'Falta um ou mais moods necessários no banco.', 1;

INSERT INTO dbo.Albums (Title,ArtistId,ReleaseDate,CoverUrl,CoverPublicId)
SELECT a.Title,@ArtistId,a.ReleaseDate,NULL,NULL FROM @Albums a
WHERE NOT EXISTS (SELECT 1 FROM dbo.Albums x WHERE x.ArtistId=@ArtistId AND x.Title=a.Title);

INSERT INTO dbo.Tracks (Title,ArtistId,AlbumId,GenreId,MoodId,DurationSeconds,AudioUrl,AudioPublicId,CoverUrl,CoverPublicId,CreatedAt,PlayCount)
SELECT t.Title,@ArtistId,a.Id,@GenreId,m.Id,180,NULL,NULL,NULL,NULL,SYSUTCDATETIME(),0
FROM @Tracks t
JOIN dbo.Albums a ON a.ArtistId=@ArtistId AND a.Title=t.AlbumTitle
JOIN @Moods m ON m.Name=t.MoodName
WHERE NOT EXISTS (SELECT 1 FROM dbo.Tracks x WHERE x.ArtistId=@ArtistId AND x.AlbumId=a.Id AND x.Title=t.Title);
COMMIT TRANSACTION;

SELECT a.Title AS Album,COUNT(t.Id) AS Faixas,a.ReleaseDate,COUNT(DISTINCT t.GenreId) AS Generos
FROM dbo.Albums a LEFT JOIN dbo.Tracks t ON t.AlbumId=a.Id
WHERE a.ArtistId=@ArtistId AND a.Title IN (SELECT Title FROM @Albums)
GROUP BY a.Title,a.ReleaseDate ORDER BY a.Title;

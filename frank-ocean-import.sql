-- Importa os álbuns de Frank Ocean no catálogo do ViSah.
-- Cria o artista caso ainda não exista.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int;
DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Blonde', '20160820'),
(N'Endless', '20160819'),
(N'channel ORANGE', '20120710');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Blonde',N'Nikes',N'Dançante'),
(N'Blonde',N'Ivy',N'Triste'),
(N'Blonde',N'Pink + White',N'Alegre'),
(N'Blonde',N'Be Yourself',N'Profundo'),
(N'Blonde',N'Solo',N'Triste'),
(N'Blonde',N'Skyline To',N'Relax'),
(N'Blonde',N'Self Control',N'Triste'),
(N'Blonde',N'Good Guy',N'Triste'),
(N'Blonde',N'Nights',N'Dançante'),
(N'Blonde',N'Solo (Reprise)',N'Relax'),
(N'Blonde',N'Pretty Sweet',N'Dançante'),
(N'Blonde',N'Facebook Story',N'Relax'),
(N'Blonde',N'Close to You',N'Relax'),
(N'Blonde',N'White Ferrari',N'Profundo'),
(N'Blonde',N'Seigfried',N'Profundo'),
(N'Blonde',N'Godspeed',N'Profundo'),
(N'Blonde',N'Futura Free',N'Alegre'),
(N'Endless',N'Device Control',N'Relax'),
(N'Endless',N'At Your Best (You Are Love)',N'Profundo'),
(N'Endless',N'Alabama',N'Profundo'),
(N'Endless',N'Mine',N'Triste'),
(N'Endless',N'U-N-I-T-Y',N'Profundo'),
(N'Endless',N'Ambience 001: In a Certain Way',N'Relax'),
(N'Endless',N'Commes Des Garçons',N'Dançante'),
(N'Endless',N'Ambience 002: Honeybaby',N'Relax'),
(N'Endless',N'Wither',N'Profundo'),
(N'Endless',N'Hublots',N'Profundo'),
(N'Endless',N'In Here Somewhere',N'Relax'),
(N'Endless',N'Slide on Me',N'Dançante'),
(N'Endless',N'Sideways',N'Profundo'),
(N'Endless',N'Florida',N'Profundo'),
(N'Endless',N'Deathwish (ASR)',N'Profundo'),
(N'Endless',N'Rushes',N'Profundo'),
(N'Endless',N'Rushes To',N'Relax'),
(N'Endless',N'Higgs',N'Profundo'),
(N'Endless',N'Mitsubishi Sony',N'Dançante'),
(N'channel ORANGE',N'Start',N'Relax'),
(N'channel ORANGE',N'Thinkin Bout You',N'Profundo'),
(N'channel ORANGE',N'Fertilizer',N'Alegre'),
(N'channel ORANGE',N'Sierra Leone',N'Profundo'),
(N'channel ORANGE',N'Sweet Life',N'Alegre'),
(N'channel ORANGE',N'Not Just Money',N'Relax'),
(N'channel ORANGE',N'Super Rich Kids (feat. Earl Sweatshirt)',N'Dançante'),
(N'channel ORANGE',N'Pilot Jones',N'Relax'),
(N'channel ORANGE',N'Crack Rock',N'Profundo'),
(N'channel ORANGE',N'Pyramids',N'Dançante'),
(N'channel ORANGE',N'Lost',N'Alegre'),
(N'channel ORANGE',N'White (feat. John Mayer)',N'Relax'),
(N'channel ORANGE',N'Monks',N'Dançante'),
(N'channel ORANGE',N'Bad Religion',N'Profundo'),
(N'channel ORANGE',N'Pink Matter (feat. André 3000)',N'Profundo'),
(N'channel ORANGE',N'Forrest Gump',N'Alegre'),
(N'channel ORANGE',N'End',N'Relax');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @ArtistId = Id FROM dbo.Artists WHERE Name=N'Frank Ocean';
IF @ArtistId IS NULL
BEGIN
    INSERT INTO dbo.Artists (Name, Biography, PhotoUrl, PlayCount)
    VALUES (N'Frank Ocean', NULL, NULL, 0);
    SET @ArtistId = CONVERT(int, SCOPE_IDENTITY());
END;

SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name=N'R&B';
IF @GenreId IS NULL THROW 50002, 'Gênero R&B não encontrado no banco.', 1;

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

SELECT a.Title AS Album, COUNT(t.Id) AS Faixas, a.ReleaseDate,
       COUNT(DISTINCT t.GenreId) AS Generos,
       MAX(CASE WHEN t.AudioUrl IS NOT NULL THEN 1 ELSE 0 END) AS TemAudio
FROM dbo.Albums a LEFT JOIN dbo.Tracks t ON t.AlbumId=a.Id
WHERE a.ArtistId=@ArtistId AND a.Title IN (SELECT Title FROM @Albums)
GROUP BY a.Title, a.ReleaseDate ORDER BY a.Title;

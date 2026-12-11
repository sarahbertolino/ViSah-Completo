-- Importação dos álbuns de Tinashe para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Tinashe');
IF @ArtistId IS NULL THROW 50001, 'Artista Tinashe não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Quantum Baby', '20240816'),
(N'BB/ANG3L', '20230908'),
(N'333', '20210806');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'Quantum Baby',N'No Simulation',4,4),
(N'Quantum Baby',N'Getting No Sleep',4,6),
(N'Quantum Baby',N'Thirsty',4,4),
(N'Quantum Baby',N'Red Flags',4,5),
(N'Quantum Baby',N'Cross That Line',4,6),
(N'Quantum Baby',N'When I Get You Alone',4,6),
(N'Quantum Baby',N'No Broke Boys',2,6),
(N'Quantum Baby',N'Nasty',5,6),
(N'BB/ANG3L',N'Treason',4,4),
(N'BB/ANG3L',N'Talk to Me Nice',4,6),
(N'BB/ANG3L',N'Needs',4,6),
(N'BB/ANG3L',N'Uh Huh',4,6),
(N'BB/ANG3L',N'Gravity',4,3),
(N'BB/ANG3L',N'None of My Business',2,6),
(N'BB/ANG3L',N'Tightrope',4,4),
(N'333',N'Let Go',4,3),
(N'333',N'I Can See the Future',2,2),
(N'333',N'X (feat. Jeremih)',4,6),
(N'333',N'Shy Guy',2,6),
(N'333',N'Bouncin',5,6),
(N'333',N'Unconditional',4,4),
(N'333',N'Angels (feat. Kaash Paige)',4,5),
(N'333',N'333 (feat. Absolutely)',4,4),
(N'333',N'Undo (Back to My Heart) (feat. Wax Motif)',4,5),
(N'333',N'Let Me Down Slowly',4,5),
(N'333',N'Last Call',4,4),
(N'333',N'The Chase',2,6),
(N'333',N'Pasadena (feat. Buddy)',2,2),
(N'333',N'Small Reminders',4,3),
(N'333',N'Bouncin'', Pt. 2',5,6),
(N'333',N'It''s a Wrap (feat. Quiet Child & Kudzai)',4,6);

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

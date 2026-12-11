-- Importação de PinkPantheress para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'PinkPantheress');
IF @ArtistId IS NULL THROW 50001, 'Artista PinkPantheress não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Fancy That', '20250509'),
(N'Heaven knows', '20231110'),
(N'to hell with it', '20211015');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'Fancy That',N'Illegal',2,6),(N'Fancy That',N'Girl Like Me',2,6),(N'Fancy That',N'Tonight',2,6),
(N'Fancy That',N'Stars',2,3),(N'Fancy That',N'Intermission',2,3),(N'Fancy That',N'Noises',2,6),
(N'Fancy That',N'Nice to Know You',2,3),(N'Fancy That',N'Stateside',2,6),(N'Fancy That',N'Romeo',2,6),
(N'Heaven knows',N'Another life (feat. Rema)',2,4),(N'Heaven knows',N'True romance',2,3),
(N'Heaven knows',N'Mosquito',2,6),(N'Heaven knows',N'The aisle',2,4),
(N'Heaven knows',N'Nice to meet you (feat. Central Cee)',2,6),(N'Heaven knows',N'Bury me (feat. Kelela)',4,4),
(N'Heaven knows',N'Internet baby (interlude)',2,3),(N'Heaven knows',N'Ophelia',2,4),
(N'Heaven knows',N'Feel complete',2,2),(N'Heaven knows',N'Blue',2,6),(N'Heaven knows',N'Feelings',2,5),
(N'Heaven knows',N'Capable of love',2,4),(N'Heaven knows',N'Boy''s a liar Pt. 2 (feat. Ice Spice)',2,5),
(N'to hell with it',N'Pain',2,5),(N'to hell with it',N'I must apologise',2,5),
(N'to hell with it',N'Last valentines',2,5),(N'to hell with it',N'Passion',2,6),
(N'to hell with it',N'Just for me',2,4),(N'to hell with it',N'Noticed I cried',2,5),
(N'to hell with it',N'Reason',2,4),(N'to hell with it',N'All my friends know',2,6),
(N'to hell with it',N'Nineteen',2,4),(N'to hell with it',N'Break it off',2,6);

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

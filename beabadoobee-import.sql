-- Importação de álbuns e faixas da beabadoobee para o ViSahDB.
-- As capas e os arquivos de áudio ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'beabadoobee');
IF @ArtistId IS NULL THROW 50001, 'Artista beabadoobee não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Pylon', '20260918'),
(N'This Is How Tomorrow Moves', '20240809'),
(N'Beatopia', '20220715');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'Pylon',N'Pylon',2,6),(N'Pylon',N'Sun Has Set',2,5),(N'Pylon',N'Estranged',2,5),(N'Pylon',N'Switchblade',2,6),
(N'Pylon',N'Write Me a Letter',2,4),(N'Pylon',N'It''s Alright',2,3),(N'Pylon',N'In Motion',2,6),(N'Pylon',N'Memories',2,5),
(N'Pylon',N'Nothing to Prove (feat. Hayley Williams)',2,6),(N'Pylon',N'Radio',2,2),(N'Pylon',N'Powerlines (feat. Brendan Yates)',2,6),
(N'Pylon',N'Spark',2,2),(N'Pylon',N'Despite That',2,4),(N'Pylon',N'Satellite',2,3),
(N'This Is How Tomorrow Moves',N'Take A Bite',2,6),(N'This Is How Tomorrow Moves',N'California',2,2),(N'This Is How Tomorrow Moves',N'One Time',2,2),
(N'This Is How Tomorrow Moves',N'Real Man',2,4),(N'This Is How Tomorrow Moves',N'Tie My Shoes',2,2),(N'This Is How Tomorrow Moves',N'Girl Song',2,5),
(N'This Is How Tomorrow Moves',N'Coming Home',2,3),(N'This Is How Tomorrow Moves',N'Ever Seen',2,5),(N'This Is How Tomorrow Moves',N'A Cruel Affair',2,4),
(N'This Is How Tomorrow Moves',N'Post',2,3),(N'This Is How Tomorrow Moves',N'Beaches',2,2),(N'This Is How Tomorrow Moves',N'Everything I Want',2,5),
(N'This Is How Tomorrow Moves',N'The Man Who Left Too Soon',2,5),(N'This Is How Tomorrow Moves',N'This Is How It Went',2,3),
(N'Beatopia',N'Beatopia Cultsong',2,3),(N'Beatopia',N'10:36',2,3),(N'Beatopia',N'Sunny Day',2,2),(N'Beatopia',N'See You Soon',2,3),
(N'Beatopia',N'Ripples',2,5),(N'Beatopia',N'The Perfect Pair',2,6),(N'Beatopia',N'Broken CD',2,5),(N'Beatopia',N'Talk',2,2),
(N'Beatopia',N'Lovesong',2,3),(N'Beatopia',N'Pictures of Us',2,4),(N'Beatopia',N'Fairy Song',2,3),(N'Beatopia',N'Don''t Get the Deal',2,6),
(N'Beatopia',N'Tinkerbell Is Overrated (feat. PinkPantheress)',2,6),(N'Beatopia',N'You''re Here That''s the Thing',2,2);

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

-- Importação de Laufey para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Laufey');
IF @ArtistId IS NULL THROW 50001, 'Artista Laufey não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'A Matter of Time', '20250822'),
(N'Bewitched', '20230908'),
(N'Everything I Know About Love', '20220826');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'A Matter of Time',N'Clockwork',2,4),(N'A Matter of Time',N'Lover Girl',2,2),
(N'A Matter of Time',N'Snow White',2,4),(N'A Matter of Time',N'Castle in Hollywood',4,4),
(N'A Matter of Time',N'Carousel',2,5),(N'A Matter of Time',N'Silver Lining',2,2),
(N'A Matter of Time',N'Too Little, Too Late',2,5),(N'A Matter of Time',N'Cuckoo Ballet (Interlude)',2,3),
(N'A Matter of Time',N'Forget-Me-Not',4,4),(N'A Matter of Time',N'Tough Luck',2,4),
(N'A Matter of Time',N'A Cautionary Tale',2,4),(N'A Matter of Time',N'Mr. Eclectic',4,2),
(N'A Matter of Time',N'Clean Air',2,3),(N'A Matter of Time',N'Sabotage',2,4),
(N'Bewitched',N'Dreamer',2,2),(N'Bewitched',N'Second Best',2,5),
(N'Bewitched',N'Haunted',4,4),(N'Bewitched',N'Must Be Love',2,2),
(N'Bewitched',N'While You Were Sleeping',2,3),(N'Bewitched',N'Lovesick',4,4),
(N'Bewitched',N'California and Me (feat. Philharmonia Orchestra)',2,5),
(N'Bewitched',N'Nocturne (Interlude)',2,3),(N'Bewitched',N'Promise',2,5),
(N'Bewitched',N'From the Start',2,2),(N'Bewitched',N'Misty',4,3),
(N'Bewitched',N'Serendipity',2,2),(N'Bewitched',N'Letter to My 13 Year Old Self',2,4),
(N'Bewitched',N'Bewitched',2,4),
(N'Everything I Know About Love',N'Fragile',4,5),(N'Everything I Know About Love',N'Beautiful Stranger',2,2),
(N'Everything I Know About Love',N'Valentine',2,2),(N'Everything I Know About Love',N'Above the Chinese Restaurant',4,3),
(N'Everything I Know About Love',N'Dear Soulmate',2,2),(N'Everything I Know About Love',N'What Love Will Do to You',2,3),
(N'Everything I Know About Love',N'I''ve Never Been in Love Before',4,3),
(N'Everything I Know About Love',N'Just Like Chet',4,2),
(N'Everything I Know About Love',N'Everything I Know About Love',2,4),
(N'Everything I Know About Love',N'Falling Behind',2,5),(N'Everything I Know About Love',N'Hi',2,2),
(N'Everything I Know About Love',N'Dance With You Tonight',2,6),(N'Everything I Know About Love',N'Night Light',4,3);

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

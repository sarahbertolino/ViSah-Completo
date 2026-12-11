-- Importação dos álbuns de Calvin Harris para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Calvin Harris');
IF @ArtistId IS NULL THROW 50001, 'Artista Calvin Harris não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Funk Wav Bounces Vol. 2', '20220805'),
(N'Funk Wav Bounces Vol. 1', '20170630'),
(N'Motion', '20141031');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'Funk Wav Bounces Vol. 2',N'Intro',5,3),
(N'Funk Wav Bounces Vol. 2',N'New Money (feat. 21 Savage)',3,6),
(N'Funk Wav Bounces Vol. 2',N'Potion (feat. Dua Lipa & Young Thug)',2,6),
(N'Funk Wav Bounces Vol. 2',N'Woman of the Year (feat. Stefflon Don, Chlöe & Coi Leray)',5,6),
(N'Funk Wav Bounces Vol. 2',N'Obsessed (feat. Charlie Puth & Shenseea)',2,6),
(N'Funk Wav Bounces Vol. 2',N'New to You (feat. Normani, Tinashe & Offset)',4,6),
(N'Funk Wav Bounces Vol. 2',N'Ready or Not (feat. Busta Rhymes)',3,6),
(N'Funk Wav Bounces Vol. 2',N'Stay With Me (feat. Justin Timberlake, Halsey & Pharrell Williams)',2,2),
(N'Funk Wav Bounces Vol. 2',N'Stay With Me (Part 2) (feat. Justin Timberlake, Halsey & Pharrell Williams)',2,3),
(N'Funk Wav Bounces Vol. 2',N'Somebody Else (feat. Jorja Smith & Lil Durk)',4,5),
(N'Funk Wav Bounces Vol. 2',N'Nothing More to Say (feat. 6LACK & Donae''o)',4,3),
(N'Funk Wav Bounces Vol. 2',N'Live My Best Life (feat. Snoop Dogg & Latto)',5,2),
(N'Funk Wav Bounces Vol. 2',N'Lean On Me (feat. Swae Lee)',4,3),
(N'Funk Wav Bounces Vol. 2',N'Day One (feat. Pharrell Williams & Pusha T)',3,6),
(N'Funk Wav Bounces Vol. 1',N'Slide (feat. Frank Ocean & Migos)',2,6),
(N'Funk Wav Bounces Vol. 1',N'Cash Out (feat. ScHoolboy Q, PARTYNEXTDOOR & D.R.A.M.)',3,6),
(N'Funk Wav Bounces Vol. 1',N'Heatstroke (feat. Young Thug, Pharrell Williams & Ariana Grande)',2,2),
(N'Funk Wav Bounces Vol. 1',N'Rollin (feat. Future & Khalid)',3,6),
(N'Funk Wav Bounces Vol. 1',N'Prayers Up (feat. Travis Scott & A-Trak)',3,6),
(N'Funk Wav Bounces Vol. 1',N'Holiday (feat. Snoop Dogg, John Legend & Takeoff)',5,2),
(N'Funk Wav Bounces Vol. 1',N'Skrt On Me (feat. Nicki Minaj)',2,6),
(N'Funk Wav Bounces Vol. 1',N'Feels (feat. Pharrell Williams, Katy Perry & Big Sean)',2,2),
(N'Funk Wav Bounces Vol. 1',N'Faking It (feat. Kehlani & Lil Yachty)',2,5),
(N'Funk Wav Bounces Vol. 1',N'Hard to Love (feat. Jessie Reyez)',4,5),
(N'Motion',N'Faith',2,2),
(N'Motion',N'Under Control (with Alesso feat. Hurts)',2,6),
(N'Motion',N'Blame (feat. John Newman)',2,6),
(N'Motion',N'Love Now (feat. All About She)',4,6),
(N'Motion',N'Slow Acid',5,4),
(N'Motion',N'Outside (feat. Ellie Goulding)',2,6),
(N'Motion',N'It Was You (with Firebeatz)',2,6),
(N'Motion',N'Summer',2,6),
(N'Motion',N'Overdrive (with Ummet Ozcan)',2,6),
(N'Motion',N'Ecstasy (feat. Hurts)',2,2),
(N'Motion',N'Pray to God (feat. HAIM)',2,6),
(N'Motion',N'Open Wide (feat. Big Sean)',3,6),
(N'Motion',N'Together (feat. Gwen Stefani)',2,2),
(N'Motion',N'Burnin (with R3HAB)',2,6),
(N'Motion',N'Dollar Signs (feat. Tinashe)',4,6);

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

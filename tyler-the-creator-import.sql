-- Importação de Tyler, The Creator para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Tyler, The Creator');
IF @ArtistId IS NULL THROW 50001, 'Artista Tyler, The Creator não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'CHROMAKOPIA', '20241028'),
(N'CALL ME IF YOU GET LOST', '20210625'),
(N'IGOR', '20190517');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'CHROMAKOPIA',N'St. Chroma (feat. Daniel Caesar)',3,4),(N'CHROMAKOPIA',N'Rah Tah Tah',3,6),
(N'CHROMAKOPIA',N'Noid',3,4),(N'CHROMAKOPIA',N'Darling, I (feat. Teezo Touchdown)',4,4),
(N'CHROMAKOPIA',N'Hey Jane',4,4),(N'CHROMAKOPIA',N'I Killed You',3,4),
(N'CHROMAKOPIA',N'Judge Judy',4,3),(N'CHROMAKOPIA',N'Sticky (feat. GloRilla, Sexyy Red & Lil Wayne)',3,6),
(N'CHROMAKOPIA',N'Take Your Mask Off (feat. Daniel Caesar & Latoiya Williams)',4,4),
(N'CHROMAKOPIA',N'Tomorrow',2,5),(N'CHROMAKOPIA',N'Thought I Was Dead (feat. ScHoolboy Q & Santigold)',3,6),
(N'CHROMAKOPIA',N'Like Him (feat. Lola Young)',4,5),(N'CHROMAKOPIA',N'Balloon (feat. Doechii)',3,6),
(N'CHROMAKOPIA',N'I Hope You Find Your Way Home',2,4),
(N'CALL ME IF YOU GET LOST',N'SIR BAUDELAIRE (feat. DJ Drama)',3,6),(N'CALL ME IF YOU GET LOST',N'CORSO',3,6),
(N'CALL ME IF YOU GET LOST',N'LEMONHEAD (feat. 42 Dugg)',3,6),
(N'CALL ME IF YOU GET LOST',N'WUSYANAME (feat. YoungBoy Never Broke Again & Ty Dolla $ign)',4,2),
(N'CALL ME IF YOU GET LOST',N'LUMBERJACK',3,6),(N'CALL ME IF YOU GET LOST',N'HOT WIND BLOWS (feat. Lil Wayne)',3,6),
(N'CALL ME IF YOU GET LOST',N'MASSA',3,4),(N'CALL ME IF YOU GET LOST',N'RUNITUP (feat. Teezo Touchdown)',3,6),
(N'CALL ME IF YOU GET LOST',N'MANIFESTO (feat. Domo Genesis)',3,4),
(N'CALL ME IF YOU GET LOST',N'SWEET / I THOUGHT YOU WANTED TO DANCE (feat. Brent Faiyaz & Fana Hues)',4,3),
(N'CALL ME IF YOU GET LOST',N'MOMMA TALK',3,4),(N'CALL ME IF YOU GET LOST',N'RISE! (feat. DAISY WORLD)',2,2),
(N'CALL ME IF YOU GET LOST',N'BLESSED',4,2),(N'CALL ME IF YOU GET LOST',N'JUGGERNAUT (feat. Lil Uzi Vert & Pharrell Williams)',3,6),
(N'CALL ME IF YOU GET LOST',N'WILSHIRE',3,4),(N'CALL ME IF YOU GET LOST',N'SAFARI',3,6),
(N'IGOR',N'IGOR''S THEME',3,4),(N'IGOR',N'EARFQUAKE',2,5),(N'IGOR',N'I THINK',5,6),
(N'IGOR',N'EXACTLY WHAT YOU RUN FROM YOU END UP CHASING',2,4),(N'IGOR',N'RUNNING OUT OF TIME',4,4),
(N'IGOR',N'NEW MAGIC WAND',3,6),(N'IGOR',N'A BOY IS A GUN*',4,5),(N'IGOR',N'PUPPET',4,4),
(N'IGOR',N'WHAT''S GOOD',3,6),(N'IGOR',N'GONE, GONE / THANK YOU',4,5),
(N'IGOR',N'I DON''T LOVE YOU ANYMORE',2,5),(N'IGOR',N'ARE WE STILL FRIENDS?',4,4);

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

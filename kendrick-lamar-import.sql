-- Importação dos álbuns de Kendrick Lamar para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Kendrick Lamar');
IF @ArtistId IS NULL THROW 50001, 'Artista Kendrick Lamar não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'GNX', '20241122'),
(N'Mr. Morale & the Big Steppers', '20220513'),
(N'DAMN.', '20170414');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'GNX',N'wacced out murals',3,4),
(N'GNX',N'squabble up',3,6),
(N'GNX',N'luther (feat. SZA)',4,3),
(N'GNX',N'man at the garden',3,4),
(N'GNX',N'hey now (feat. Dody6)',3,6),
(N'GNX',N'reincarnated',3,4),
(N'GNX',N'tv off (feat. Lefty Gunplay)',3,6),
(N'GNX',N'dodger blue (feat. Wallie the Sensei, Siete7x & Roddy Ricch)',3,6),
(N'GNX',N'peekaboo (feat. AzChike)',3,6),
(N'GNX',N'heart pt. 6',3,4),
(N'GNX',N'gnx (feat. Hitta J3, YoungThreat & Peysoh)',3,6),
(N'GNX',N'gloria (feat. SZA)',4,4),
(N'Mr. Morale & the Big Steppers',N'United in Grief',3,4),
(N'Mr. Morale & the Big Steppers',N'N95',3,6),
(N'Mr. Morale & the Big Steppers',N'Worldwide Steppers',3,4),
(N'Mr. Morale & the Big Steppers',N'Die Hard (feat. Blxst & Amanda Reifer)',4,3),
(N'Mr. Morale & the Big Steppers',N'Father Time (feat. Sampha)',3,4),
(N'Mr. Morale & the Big Steppers',N'Rich (Interlude)',3,4),
(N'Mr. Morale & the Big Steppers',N'Rich Spirit',3,4),
(N'Mr. Morale & the Big Steppers',N'We Cry Together (feat. Taylour Paige)',3,5),
(N'Mr. Morale & the Big Steppers',N'Purple Hearts (feat. Summer Walker & Ghostface Killah)',4,3),
(N'Mr. Morale & the Big Steppers',N'Count Me Out',3,4),
(N'Mr. Morale & the Big Steppers',N'Crown',4,5),
(N'Mr. Morale & the Big Steppers',N'Silent Hill (feat. Kodak Black)',3,6),
(N'Mr. Morale & the Big Steppers',N'Savior (Interlude)',3,4),
(N'Mr. Morale & the Big Steppers',N'Savior (feat. Baby Keem & Sam Dew)',3,6),
(N'Mr. Morale & the Big Steppers',N'Auntie Diaries',3,4),
(N'Mr. Morale & the Big Steppers',N'Mr. Morale (feat. Tanna Leone)',3,4),
(N'Mr. Morale & the Big Steppers',N'Mother I Sober (feat. Beth Gibbons)',4,5),
(N'Mr. Morale & the Big Steppers',N'Mirror',3,3),
(N'DAMN.',N'BLOOD.',3,4),
(N'DAMN.',N'DNA.',3,6),
(N'DAMN.',N'YAH.',3,4),
(N'DAMN.',N'ELEMENT.',3,6),
(N'DAMN.',N'FEEL.',3,5),
(N'DAMN.',N'LOYALTY. (feat. Rihanna)',4,6),
(N'DAMN.',N'PRIDE.',3,4),
(N'DAMN.',N'HUMBLE.',3,6),
(N'DAMN.',N'LUST.',3,4),
(N'DAMN.',N'LOVE. (feat. Zacari)',4,3),
(N'DAMN.',N'XXX. (feat. U2)',3,6),
(N'DAMN.',N'FEAR.',3,5),
(N'DAMN.',N'GOD.',3,4),
(N'DAMN.',N'DUCKWORTH.',3,4);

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

-- Importa os álbuns da SZA no catálogo do ViSah.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'SZA');
IF @ArtistId IS NULL THROW 50001, 'Artista SZA não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'SOS Deluxe: LANA', '20241220'),
(N'SOS', '20221209'),
(N'Ctrl', '20170609');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'SOS Deluxe: LANA',N'No More Hiding',N'Profundo'),
(N'SOS Deluxe: LANA',N'What Do I Do',N'Triste'),
(N'SOS Deluxe: LANA',N'30 For 30 (with Kendrick Lamar)',N'Dançante'),
(N'SOS Deluxe: LANA',N'Diamond Boy (DTM)',N'Dançante'),
(N'SOS Deluxe: LANA',N'BMF',N'Dançante'),
(N'SOS Deluxe: LANA',N'Scorsese Baby Daddy',N'Dançante'),
(N'SOS Deluxe: LANA',N'Love Me 4 Me',N'Profundo'),
(N'SOS Deluxe: LANA',N'Chill Baby',N'Relax'),
(N'SOS Deluxe: LANA',N'My Turn',N'Profundo'),
(N'SOS Deluxe: LANA',N'Crybaby',N'Triste'),
(N'SOS Deluxe: LANA',N'Kitchen',N'Relax'),
(N'SOS Deluxe: LANA',N'Get Behind Me (Interlude)',N'Relax'),
(N'SOS Deluxe: LANA',N'Drive',N'Dançante'),
(N'SOS Deluxe: LANA',N'Another Life',N'Triste'),
(N'SOS Deluxe: LANA',N'Saturn',N'Profundo'),
(N'SOS',N'SOS',N'Profundo'),
(N'SOS',N'Kill Bill',N'Dançante'),
(N'SOS',N'Seek & Destroy',N'Dançante'),
(N'SOS',N'Low',N'Dançante'),
(N'SOS',N'Love Language',N'Profundo'),
(N'SOS',N'Blind',N'Triste'),
(N'SOS',N'Used (feat. Don Toliver)',N'Triste'),
(N'SOS',N'Snooze',N'Profundo'),
(N'SOS',N'Notice Me',N'Profundo'),
(N'SOS',N'Gone Girl',N'Triste'),
(N'SOS',N'Smoking on my Ex Pack',N'Dançante'),
(N'SOS',N'Ghost in the Machine (feat. Phoebe Bridgers)',N'Profundo'),
(N'SOS',N'F2F',N'Dançante'),
(N'SOS',N'Nobody Gets Me',N'Triste'),
(N'SOS',N'Conceited',N'Alegre'),
(N'SOS',N'Special',N'Triste'),
(N'SOS',N'Too Late',N'Dançante'),
(N'SOS',N'Far',N'Profundo'),
(N'SOS',N'Shirt',N'Dançante'),
(N'SOS',N'Open Arms (feat. Travis Scott)',N'Profundo'),
(N'SOS',N'I Hate U',N'Triste'),
(N'SOS',N'Good Days',N'Alegre'),
(N'SOS',N'Forgiveless (feat. Ol'' Dirty Bastard)',N'Dançante'),
(N'Ctrl',N'Supermodel',N'Triste'),
(N'Ctrl',N'Love Galore (feat. Travis Scott)',N'Profundo'),
(N'Ctrl',N'Doves in the Wind (feat. Kendrick Lamar)',N'Dançante'),
(N'Ctrl',N'Drew Barrymore',N'Triste'),
(N'Ctrl',N'Prom',N'Alegre'),
(N'Ctrl',N'The Weekend',N'Dançante'),
(N'Ctrl',N'Go Gina',N'Alegre'),
(N'Ctrl',N'Garden (Say It Like Dat)',N'Profundo'),
(N'Ctrl',N'Broken Clocks',N'Profundo'),
(N'Ctrl',N'Anything',N'Triste'),
(N'Ctrl',N'Wavy (Interlude) (feat. James Fauntleroy)',N'Relax'),
(N'Ctrl',N'Normal Girl',N'Profundo'),
(N'Ctrl',N'Pretty Little Birds (feat. Isaiah Rashad)',N'Relax'),
(N'Ctrl',N'20 Something',N'Triste');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'R&B';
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

SELECT a.Title AS Album, COUNT(t.Id) AS Faixas, a.ReleaseDate, a.CoverUrl AS Capa,
       COUNT(DISTINCT t.GenreId) AS Generos,
       MAX(CASE WHEN t.AudioUrl IS NOT NULL THEN 1 ELSE 0 END) AS TemAudio
FROM dbo.Albums a LEFT JOIN dbo.Tracks t ON t.AlbumId=a.Id
WHERE a.ArtistId=@ArtistId AND a.Title IN (SELECT Title FROM @Albums)
GROUP BY a.Title, a.ReleaseDate, a.CoverUrl
ORDER BY a.Title;

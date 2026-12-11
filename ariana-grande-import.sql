-- Importa os álbuns de Ariana Grande no catálogo do ViSah.
-- Cria a artista caso ainda não exista.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int;
DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'petal', '20260731'),
(N'eternal sunshine deluxe: brighter days ahead', '20250328'),
(N'Positions', '20201030');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreName nvarchar(80), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'petal',N'kiss me',N'Pop',N'Profundo'),
(N'petal',N'hate that i made you love me',N'Pop',N'Triste'),
(N'petal',N'petal',N'Pop',N'Profundo'),
(N'petal',N'stay',N'Pop',N'Profundo'),
(N'petal',N'oh well',N'Pop',N'Alegre'),
(N'petal',N'big feelings',N'Pop',N'Profundo'),
(N'petal',N'freak',N'Pop',N'Dançante'),
(N'petal',N'warning signs (interlude)',N'Pop',N'Relax'),
(N'petal',N'like i do',N'Pop',N'Dançante'),
(N'petal',N'never get over me',N'Pop',N'Triste'),
(N'petal',N'bad thing (bunny hop)',N'Pop',N'Alegre'),
(N'petal',N'nowhere, nobody',N'Pop',N'Relax'),
(N'eternal sunshine deluxe: brighter days ahead',N'intro (end of the world)',N'Pop',N'Relax'),
(N'eternal sunshine deluxe: brighter days ahead',N'bye',N'Pop',N'Alegre'),
(N'eternal sunshine deluxe: brighter days ahead',N'don''t wanna break up again',N'R&B',N'Triste'),
(N'eternal sunshine deluxe: brighter days ahead',N'Saturn Returns Interlude',N'Pop',N'Relax'),
(N'eternal sunshine deluxe: brighter days ahead',N'eternal sunshine',N'R&B',N'Profundo'),
(N'eternal sunshine deluxe: brighter days ahead',N'supernatural',N'Pop',N'Dançante'),
(N'eternal sunshine deluxe: brighter days ahead',N'true story',N'Pop',N'Alegre'),
(N'eternal sunshine deluxe: brighter days ahead',N'the boy is mine',N'Pop',N'Dançante'),
(N'eternal sunshine deluxe: brighter days ahead',N'yes, and?',N'Pop',N'Dançante'),
(N'eternal sunshine deluxe: brighter days ahead',N'we can''t be friends (wait for your love)',N'Pop',N'Triste'),
(N'eternal sunshine deluxe: brighter days ahead',N'i wish i hated you',N'R&B',N'Triste'),
(N'eternal sunshine deluxe: brighter days ahead',N'imperfect for you',N'R&B',N'Profundo'),
(N'eternal sunshine deluxe: brighter days ahead',N'ordinary things (feat. Nonna)',N'R&B',N'Profundo'),
(N'eternal sunshine deluxe: brighter days ahead',N'intro (end of the world) - extended',N'Pop',N'Relax'),
(N'eternal sunshine deluxe: brighter days ahead',N'yes, and? (with Mariah Carey) - Remix',N'Pop',N'Dançante'),
(N'eternal sunshine deluxe: brighter days ahead',N'supernatural (with Troye Sivan) - Remix',N'Pop',N'Dançante'),
(N'eternal sunshine deluxe: brighter days ahead',N'the boy is mine (with Brandy, Monica) - Remix',N'Pop',N'Dançante'),
(N'eternal sunshine deluxe: brighter days ahead',N'twilight zone',N'Pop',N'Profundo'),
(N'eternal sunshine deluxe: brighter days ahead',N'warm',N'R&B',N'Profundo'),
(N'eternal sunshine deluxe: brighter days ahead',N'dandelion',N'Pop',N'Alegre'),
(N'eternal sunshine deluxe: brighter days ahead',N'past life',N'R&B',N'Triste'),
(N'eternal sunshine deluxe: brighter days ahead',N'Hampstead',N'Pop',N'Profundo'),
(N'Positions',N'shut up',N'Pop',N'Alegre'),
(N'Positions',N'34+35',N'Pop',N'Dançante'),
(N'Positions',N'motive (with Doja Cat)',N'Pop',N'Dançante'),
(N'Positions',N'just like magic',N'Pop',N'Alegre'),
(N'Positions',N'off the table (with The Weeknd)',N'R&B',N'Profundo'),
(N'Positions',N'six thirty',N'R&B',N'Dançante'),
(N'Positions',N'safety net (feat. Ty Dolla $ign)',N'R&B',N'Profundo'),
(N'Positions',N'my hair',N'R&B',N'Relax'),
(N'Positions',N'nasty',N'R&B',N'Dançante'),
(N'Positions',N'west side',N'R&B',N'Profundo'),
(N'Positions',N'love language',N'R&B',N'Profundo'),
(N'Positions',N'positions',N'Pop',N'Dançante'),
(N'Positions',N'obvious',N'Pop',N'Profundo'),
(N'Positions',N'pov',N'R&B',N'Profundo');

DECLARE @Genres TABLE (Name nvarchar(80), Id int);
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @ArtistId=Id FROM dbo.Artists WHERE Name=N'Ariana Grande';
IF @ArtistId IS NULL
BEGIN
    INSERT INTO dbo.Artists (Name,Biography,PhotoUrl,PlayCount)
    VALUES (N'Ariana Grande',NULL,NULL,0);
    SET @ArtistId=CONVERT(int,SCOPE_IDENTITY());
END;

INSERT INTO @Genres (Name,Id)
SELECT Name,Id FROM dbo.Genres WHERE Name IN (N'Pop',N'R&B');
IF (SELECT COUNT(*) FROM @Genres) <> 2 THROW 50002, 'Falta um ou mais gêneros necessários no banco.', 1;

INSERT INTO @Moods (Name,Id)
SELECT Name,Id FROM dbo.Moods WHERE Name IN (N'Alegre',N'Relax',N'Profundo',N'Dançante',N'Triste');
IF (SELECT COUNT(*) FROM @Moods) <> 5 THROW 50003, 'Falta um ou mais moods necessários no banco.', 1;

INSERT INTO dbo.Albums (Title,ArtistId,ReleaseDate,CoverUrl,CoverPublicId)
SELECT a.Title,@ArtistId,a.ReleaseDate,NULL,NULL FROM @Albums a
WHERE NOT EXISTS (SELECT 1 FROM dbo.Albums x WHERE x.ArtistId=@ArtistId AND x.Title=a.Title);

INSERT INTO dbo.Tracks (Title,ArtistId,AlbumId,GenreId,MoodId,DurationSeconds,AudioUrl,AudioPublicId,CoverUrl,CoverPublicId,CreatedAt,PlayCount)
SELECT t.Title,@ArtistId,a.Id,g.Id,m.Id,180,NULL,NULL,NULL,NULL,SYSUTCDATETIME(),0
FROM @Tracks t
JOIN dbo.Albums a ON a.ArtistId=@ArtistId AND a.Title=t.AlbumTitle
JOIN @Genres g ON g.Name=t.GenreName
JOIN @Moods m ON m.Name=t.MoodName
WHERE NOT EXISTS (SELECT 1 FROM dbo.Tracks x WHERE x.ArtistId=@ArtistId AND x.AlbumId=a.Id AND x.Title=t.Title);
COMMIT TRANSACTION;

SELECT a.Title AS Album,COUNT(t.Id) AS Faixas,a.ReleaseDate,COUNT(DISTINCT t.GenreId) AS Generos
FROM dbo.Albums a LEFT JOIN dbo.Tracks t ON t.AlbumId=a.Id
WHERE a.ArtistId=@ArtistId AND a.Title IN (SELECT Title FROM @Albums)
GROUP BY a.Title,a.ReleaseDate ORDER BY a.Title;

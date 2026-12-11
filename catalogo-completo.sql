-- Importação consolidada do catálogo ViSah: artistas, álbuns e faixas.
-- Execute este arquivo no SQL Server conectado ao banco ViSahDB.
-- As capas e os áudios permanecem vazios para edição posterior.
USE [ViSahDB];
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistasCatalogo TABLE (Name nvarchar(160) NOT NULL);
INSERT INTO @ArtistasCatalogo (Name) VALUES
(N'Addison Rae'),
(N'Ariana Grande'),
(N'Bad Bunny'),
(N'beabadoobee'),
(N'BK'),
(N'Black Sabbath'),
(N'Calvin Harris'),
(N'Carol Biazin'),
(N'Chico Buarque'),
(N'Djonga'),
(N'Filho do Piseiro'),
(N'Frank Ocean'),
(N'Gloria Groove'),
(N'MC Hariel'),
(N'ILLIT'),
(N'J.Eskine'),
(N'Jorge Ben Jor'),
(N'KATSEYE'),
(N'Kendrick Lamar'),
(N'Lady Gaga'),
(N'Laufey'),
(N'Luan Santana'),
(N'Marília Mendonça'),
(N'Marina Sena'),
(N'MC Carol'),
(N'My Chemical Romance'),
(N'NCT 127'),
(N'Nirvana'),
(N'Pabllo Vittar'),
(N'PinkPantheress'),
(N'Queen'),
(N'ROSALÍA'),
(N'Stray Kids'),
(N'SZA'),
(N'Tasha & Tracie'),
(N'Thiaguinho'),
(N'Tim Bernardes'),
(N'Tinashe'),
(N'Tokio DK'),
(N'Tyler, The Creator'),
(N'Urias'),
(N'Xuxa')
;

INSERT INTO dbo.Artists (Name, Biography, PhotoUrl, PlayCount)
SELECT s.Name, NULL, NULL, 0
FROM @ArtistasCatalogo s
WHERE NOT EXISTS (SELECT 1 FROM dbo.Artists a WHERE a.Name=s.Name);
GO

INSERT INTO dbo.Genres (Name)
SELECT s.Name FROM (VALUES
    (N'Arrocha'), (N'Flamenco'), (N'Forró'), (N'Funk'), (N'Infantil'),
    (N'K-pop'), (N'Latin Trap'), (N'MPB'), (N'Pagode'), (N'Piseiro'),
    (N'Pop'), (N'Pop Latino'), (N'R&B'), (N'Rap'), (N'Reggaeton'),
    (N'Rock'), (N'Salsa'), (N'Sertanejo')
) AS s(Name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Genres g WHERE g.Name=s.Name);

INSERT INTO dbo.Moods (Name)
SELECT s.Name FROM (VALUES
    (N'Alegre'), (N'Relax'), (N'Profundo'), (N'Dançante'), (N'Triste')
) AS s(Name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Moods m WHERE m.Name=s.Name);
GO


-- >>> addison-rae-import.sql

-- Importação de Addison Rae para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Addison Rae');
IF @ArtistId IS NULL THROW 50001, 'Artista Addison Rae não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Addison', '20250606'),
(N'AR (EP)', '20230818'),
(N'Aquamarine / Arcamarine (Single)', '20241115'),
(N'Obsessed (Single)', '20210318');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'Addison',N'New York',2,6),(N'Addison',N'Diet Pepsi',2,3),(N'Addison',N'Money is Everything',2,6),
(N'Addison',N'Aquamarine',2,6),(N'Addison',N'Lost & Found',2,4),(N'Addison',N'High Fashion',2,6),
(N'Addison',N'Summer Forever',2,2),(N'Addison',N'In the Rain',2,5),(N'Addison',N'Fame is a Gun',2,6),
(N'Addison',N'Times Like These',2,3),(N'Addison',N'Life''s No Fun Through Clear Waters',2,4),(N'Addison',N'Headphones On',2,3),
(N'AR (EP)',N'I got it bad',2,5),(N'AR (EP)',N'2 die 4 (feat. Charli XCX)',2,6),
(N'AR (EP)',N'Nothing On (But the Radio)',2,2),(N'AR (EP)',N'it could''ve been u',2,4),
(N'Aquamarine / Arcamarine (Single)',N'Aquamarine / Arcamarine',2,6),
(N'Obsessed (Single)',N'Obsessed',2,6);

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


GO


-- >>> ariana-grande-import.sql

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


GO


-- >>> bad-bunny-import.sql

USE [ViSahDB];
GO

-- Importa três álbuns de Bad Bunny no catálogo do ViSah.
-- Reaproveita o artista, gêneros, moods, álbuns e faixas se já existirem.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int;
DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'DeBÍ TiRAR MáS FOToS', '20250105'),
(N'nadie sabe lo que va a pasar mañana', '20231013'),
(N'Un Verano Sin Ti', '20220506');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreName nvarchar(80), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'DeBÍ TiRAR MáS FOToS',N'NUEVAYoL',N'Reggaeton',N'Alegre'),
(N'DeBÍ TiRAR MáS FOToS',N'VOY A LLeVARTE PA PR',N'Reggaeton',N'Dançante'),
(N'DeBÍ TiRAR MáS FOToS',N'BAILE INoLVIDABLE',N'Salsa',N'Alegre'),
(N'DeBÍ TiRAR MáS FOToS',N'PERFuMITO NUEVO (with RaiNao)',N'Reggaeton',N'Relax'),
(N'DeBÍ TiRAR MáS FOToS',N'WELTiTA (with Chuwi)',N'Reggaeton',N'Relax'),
(N'DeBÍ TiRAR MáS FOToS',N'VeLDÁ (with Omar Courtz & Dei V)',N'Trap Latino',N'Dançante'),
(N'DeBÍ TiRAR MáS FOToS',N'EL CLúB',N'Reggaeton',N'Profundo'),
(N'DeBÍ TiRAR MáS FOToS',N'KETU TeCRÉ',N'Reggaeton',N'Dançante'),
(N'DeBÍ TiRAR MáS FOToS',N'BOKeTE',N'Pop Latino',N'Triste'),
(N'DeBÍ TiRAR MáS FOToS',N'KLOuFRENS',N'Reggaeton',N'Profundo'),
(N'DeBÍ TiRAR MáS FOToS',N'TURiSTA',N'Pop Latino',N'Relax'),
(N'DeBÍ TiRAR MáS FOToS',N'CAFé CON RON (with Los Pleneros de la Cresta)',N'Salsa',N'Alegre'),
(N'DeBÍ TiRAR MáS FOToS',N'PIToRRO DE COCO',N'Reggaeton',N'Relax'),
(N'DeBÍ TiRAR MáS FOToS',N'LO QUE LE PASÓ A HAWAii',N'Pop Latino',N'Profundo'),
(N'DeBÍ TiRAR MáS FOToS',N'EoO',N'Reggaeton',N'Dançante'),
(N'DeBÍ TiRAR MáS FOToS',N'DtMF',N'Pop Latino',N'Profundo'),
(N'DeBÍ TiRAR MáS FOToS',N'LA MuDANZA',N'Salsa',N'Alegre'),
(N'nadie sabe lo que va a pasar mañana',N'NADIE SABE',N'Latin Trap',N'Profundo'),
(N'nadie sabe lo que va a pasar mañana',N'MONACO',N'Latin Trap',N'Dançante'),
(N'nadie sabe lo que va a pasar mañana',N'FINA (with Young Miko)',N'Reggaeton',N'Dançante'),
(N'nadie sabe lo que va a pasar mañana',N'HIBIKI (with Mora)',N'Reggaeton',N'Relax'),
(N'nadie sabe lo que va a pasar mañana',N'MR. OCTOBER',N'Latin Trap',N'Dançante'),
(N'nadie sabe lo que va a pasar mañana',N'CYBERTRUCK',N'Latin Trap',N'Dançante'),
(N'nadie sabe lo que va a pasar mañana',N'VOU 787',N'Reggaeton',N'Dançante'),
(N'nadie sabe lo que va a pasar mañana',N'SEDA (with Bryant Myers)',N'Reggaeton',N'Relax'),
(N'nadie sabe lo que va a pasar mañana',N'GRACIAS POR NADA',N'Latin Trap',N'Triste'),
(N'nadie sabe lo que va a pasar mañana',N'TELÉFONO NUEVO (with Luar La L)',N'Latin Trap',N'Dançante'),
(N'nadie sabe lo que va a pasar mañana',N'BABY NUEVA',N'Reggaeton',N'Dançante'),
(N'nadie sabe lo que va a pasar mañana',N'MERCEDES CAROTA (with YOVNGCHIMI)',N'Latin Trap',N'Dançante'),
(N'nadie sabe lo que va a pasar mañana',N'LOS PITS',N'Latin Trap',N'Dançante'),
(N'nadie sabe lo que va a pasar mañana',N'VUELVE CANDY B',N'Reggaeton',N'Dançante'),
(N'nadie sabe lo que va a pasar mañana',N'BATICANO',N'Reggaeton',N'Dançante'),
(N'nadie sabe lo que va a pasar mañana',N'NO ME QUIERO CASAR',N'Reggaeton',N'Alegre'),
(N'nadie sabe lo que va a pasar mañana',N'WHERE SHE GOES',N'Reggaeton',N'Dançante'),
(N'nadie sabe lo que va a pasar mañana',N'THUNDER Y LIGHTNING (with Eladio Carrión)',N'Latin Trap',N'Dançante'),
(N'nadie sabe lo que va a pasar mañana',N'PERRO NEGRO (with Feid)',N'Reggaeton',N'Dançante'),
(N'nadie sabe lo que va a pasar mañana',N'EUROPA :(',N'Latin Trap',N'Triste'),
(N'nadie sabe lo que va a pasar mañana',N'ACHO PR (with Arcángel, De La Ghetto & Ñengo Flow)',N'Latin Trap',N'Dançante'),
(N'nadie sabe lo que va a pasar mañana',N'UN PREVIEW',N'Reggaeton',N'Dançante'),
(N'Un Verano Sin Ti',N'Moscow Mule',N'Reggaeton',N'Dançante'),
(N'Un Verano Sin Ti',N'Después de la Playa',N'Salsa',N'Alegre'),
(N'Un Verano Sin Ti',N'Me Porto Bonito (with Chencho Corleone)',N'Reggaeton',N'Dançante'),
(N'Un Verano Sin Ti',N'Tití Me Preguntó',N'Reggaeton',N'Alegre'),
(N'Un Verano Sin Ti',N'Un Ratito',N'Reggaeton',N'Relax'),
(N'Un Verano Sin Ti',N'Yo No Soy Celoso',N'Reggaeton',N'Alegre'),
(N'Un Verano Sin Ti',N'Tarot (with Jhayco)',N'Reggaeton',N'Dançante'),
(N'Un Verano Sin Ti',N'Neverita',N'Reggaeton',N'Alegre'),
(N'Un Verano Sin Ti',N'La Corriente (with Tony Dize)',N'Reggaeton',N'Dançante'),
(N'Un Verano Sin Ti',N'Efecto',N'Reggaeton',N'Dançante'),
(N'Un Verano Sin Ti',N'Party (with Rauw Alejandro)',N'Reggaeton',N'Alegre'),
(N'Un Verano Sin Ti',N'Aguacero',N'Reggaeton',N'Dançante'),
(N'Un Verano Sin Ti',N'Enséñame a Bailar',N'Reggaeton',N'Dançante'),
(N'Un Verano Sin Ti',N'Ojitos Lindos (with Bomba Estéreo)',N'Pop Latino',N'Relax'),
(N'Un Verano Sin Ti',N'Dos Mil 16',N'Reggaeton',N'Profundo'),
(N'Un Verano Sin Ti',N'El Apagón',N'Reggaeton',N'Dançante'),
(N'Un Verano Sin Ti',N'Otro Atardecer (with The Marías)',N'Pop Latino',N'Relax'),
(N'Un Verano Sin Ti',N'Un Coco',N'Reggaeton',N'Triste'),
(N'Un Verano Sin Ti',N'Andrea (with Buscabulla)',N'Pop Latino',N'Profundo'),
(N'Un Verano Sin Ti',N'Me Fui de Vacaciones',N'Reggaeton',N'Alegre'),
(N'Un Verano Sin Ti',N'Un Verano Sin Ti',N'Pop Latino',N'Relax'),
(N'Un Verano Sin Ti',N'Agosto',N'Reggaeton',N'Alegre'),
(N'Un Verano Sin Ti',N'Callaita (with Tainy)',N'Reggaeton',N'Relax');

DECLARE @Genres TABLE (Name nvarchar(80), Id int);
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @ArtistId=Id FROM dbo.Artists WHERE Name IN (N'Bad Bunny',N'Bad Bunny ');
IF @ArtistId IS NULL
BEGIN
    INSERT INTO dbo.Artists (Name,Biography,PhotoUrl,PlayCount)
    VALUES (N'Bad Bunny',NULL,NULL,0);
    SET @ArtistId=CONVERT(int,SCOPE_IDENTITY());
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Genres WHERE Name=N'Reggaeton')
    INSERT INTO dbo.Genres (Name) VALUES (N'Reggaeton');
IF NOT EXISTS (SELECT 1 FROM dbo.Genres WHERE Name=N'Latin Trap')
    INSERT INTO dbo.Genres (Name) VALUES (N'Latin Trap');
IF NOT EXISTS (SELECT 1 FROM dbo.Genres WHERE Name=N'Pop Latino')
    INSERT INTO dbo.Genres (Name) VALUES (N'Pop Latino');
IF NOT EXISTS (SELECT 1 FROM dbo.Genres WHERE Name=N'Salsa')
    INSERT INTO dbo.Genres (Name) VALUES (N'Salsa');

INSERT INTO @Genres (Name,Id)
SELECT Name,Id FROM dbo.Genres WHERE Name IN (N'Reggaeton',N'Latin Trap',N'Pop Latino',N'Salsa');
IF (SELECT COUNT(*) FROM @Genres) <> 4 THROW 50002, 'Falta um ou mais gêneros necessários no banco.', 1;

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
GROUP BY a.Title,a.ReleaseDate ORDER BY a.ReleaseDate DESC;



GO


-- >>> beabadoobee-import.sql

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


GO


-- >>> bk-import.sql

-- Importação dos álbuns de BK para o ViSahDB.
-- Tracklists conferidas em páginas das plataformas e fontes musicais.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'BK');
IF @ArtistId IS NULL THROW 50001, 'Artista BK não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Diamantes, Lágrimas e Rostos para Esquecer', '20250128'),
(N'ICARUS', '20221117'),
(N'O Líder em Movimento', '20200908');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Você Pode Ir Além (feat. FYE & Deekapz)',3,2),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Só Eu Sei (feat. Nansy Silvvz & Djavan)',1,4),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Não Adianta Chorar (feat. JXNV$, Pretinho da Serrinha & Trio Mocotó)',5,4),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Medo de Mim (feat. Nansy Silvvz & Jenni Rocha)',4,5),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Só Quero Ver (feat. Evinha)',1,2),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Da Madrugada (feat. Fat Family)',4,3),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Quem Não Volta (feat. Luciana Mello)',1,5),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Monstro (Interlúdio)',3,4),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Te Devo Nada (feat. FYE)',3,6),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Eu Consegui (feat. JXNV$)',3,2),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Real (feat. Maui)',3,4),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Amém, Amém (feat. Paulo DK)',1,2),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Abaixo das Nuvens (feat. Borges, Luedji Luna & Nansy Silvvz)',3,4),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Cacos de Vidro (feat. Evinha)',1,5),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Ninguém Vai Tirar Minha Paz (feat. Melly & Milton Nascimento)',1,2),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Mandamentos (feat. MC Maneirinho)',5,6),
(N'ICARUS',N'Luzes',3,4),
(N'ICARUS',N'Lugar na mesa (feat. L7NNON)',3,4),
(N'ICARUS',N'Continuação de um sonho',3,2),
(N'ICARUS',N'Nome nas ruas (feat. Carlos do Complexo)',3,6),
(N'ICARUS',N'Tudo mudou e nada mudou',3,4),
(N'ICARUS',N'Foto armado (feat. Major RD)',3,6),
(N'ICARUS',N'Só me ligar (feat. Julia Mestre)',4,3),
(N'ICARUS',N'Luta e lucro',3,6),
(N'ICARUS',N'Em nome do que sinto (feat. Bebé)',4,4),
(N'ICARUS',N'Músicas de amor nunca mais (feat. Luccas Carlos)',4,5),
(N'ICARUS',N'Se eu não lembrar (feat. Marina Sena)',4,5),
(N'ICARUS',N'Carta aberta',3,4),
(N'ICARUS',N'Amanhecer',1,2),
(N'O Líder em Movimento',N'Movimento',3,6),
(N'O Líder em Movimento',N'Bloco 7',3,6),
(N'O Líder em Movimento',N'Porcentos 2',3,6),
(N'O Líder em Movimento',N'Visão',3,4),
(N'O Líder em Movimento',N'Amor',4,3),
(N'O Líder em Movimento',N'Poder',3,6),
(N'O Líder em Movimento',N'Megazord',3,6),
(N'O Líder em Movimento',N'Pessoas',3,4),
(N'O Líder em Movimento',N'Lugar',3,4),
(N'O Líder em Movimento',N'Universo',3,3);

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


GO


-- >>> black-sabbath-import.sql

-- Importa os álbuns do Black Sabbath no catálogo do ViSah.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Black Sabbath');
IF @ArtistId IS NULL THROW 50001, 'Artista Black Sabbath não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Master of Reality', '19710721'),
(N'Paranoid', '19700918'),
(N'Black Sabbath', '19700213');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Master of Reality',N'Sweet Leaf',N'Dançante'),
(N'Master of Reality',N'After Forever',N'Alegre'),
(N'Master of Reality',N'Embryo',N'Relax'),
(N'Master of Reality',N'Children of the Grave',N'Dançante'),
(N'Master of Reality',N'Orchid',N'Relax'),
(N'Master of Reality',N'Lord of This World',N'Dançante'),
(N'Master of Reality',N'Solitude',N'Triste'),
(N'Master of Reality',N'Into the Void',N'Profundo'),
(N'Paranoid',N'War Pigs',N'Profundo'),
(N'Paranoid',N'Paranoid',N'Dançante'),
(N'Paranoid',N'Planet Caravan',N'Relax'),
(N'Paranoid',N'Iron Man',N'Dançante'),
(N'Paranoid',N'Electric Funeral',N'Profundo'),
(N'Paranoid',N'Hand of Doom',N'Profundo'),
(N'Paranoid',N'Rat Salad',N'Dançante'),
(N'Paranoid',N'Fairies Wear Boots',N'Dançante'),
(N'Black Sabbath',N'Black Sabbath',N'Profundo'),
(N'Black Sabbath',N'The Wizard',N'Dançante'),
(N'Black Sabbath',N'Behind the Wall of Sleep',N'Profundo'),
(N'Black Sabbath',N'N.I.B.',N'Dançante'),
(N'Black Sabbath',N'Evil Woman',N'Dançante'),
(N'Black Sabbath',N'Sleeping Village',N'Relax'),
(N'Black Sabbath',N'Warning',N'Profundo');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'Rock';
IF @GenreId IS NULL THROW 50002, 'Gênero Rock não encontrado no banco.', 1;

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


GO


-- >>> calvin-harris-import.sql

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


GO


-- >>> carol-biazin-import.sql

-- Importa os álbuns de Carol Biazin no catálogo do ViSah.
-- Cria a artista caso ainda não exista.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
-- Beijo de Judas informa somente o ano; 1º de janeiro é usado como data técnica.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int;
DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'No Escuro, Quem É Você?', '20250523'),
(N'REVERSA', '20230201'),
(N'Beijo de Judas', '20210101');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreName nvarchar(80), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'No Escuro, Quem É Você?',N'SOU DO MUNDO',N'Pop',N'Alegre'),
(N'No Escuro, Quem É Você?',N'Aurora (Interlúdio)',N'R&B',N'Relax'),
(N'No Escuro, Quem É Você?',N'dilemas da vida moderna',N'Pop',N'Profundo'),
(N'No Escuro, Quem É Você?',N'Que Pecado! (feat. Ebony)',N'Rap',N'Dançante'),
(N'No Escuro, Quem É Você?',N'TE AMO SEM CULPA',N'Pop',N'Profundo'),
(N'No Escuro, Quem É Você?',N'AMAReSÓ',N'R&B',N'Profundo'),
(N'No Escuro, Quem É Você?',N'Códigos',N'Pop',N'Dançante'),
(N'No Escuro, Quem É Você?',N'um amor calmo',N'R&B',N'Relax'),
(N'No Escuro, Quem É Você?',N'Sou tão insegura',N'Pop',N'Triste'),
(N'No Escuro, Quem É Você?',N'BAGUNÇA',N'Pop',N'Dançante'),
(N'No Escuro, Quem É Você?',N'as coisas mais simples',N'R&B',N'Profundo'),
(N'No Escuro, Quem É Você?',N'terra de ninguém (feat. Vitor Kley)',N'Pop',N'Profundo'),
(N'No Escuro, Quem É Você?',N'Menina do Interior',N'Pop',N'Alegre'),
(N'No Escuro, Quem É Você?',N'(Não) Quero Me Apaixonar',N'Pop',N'Triste'),
(N'No Escuro, Quem É Você?',N'Low Profile',N'R&B',N'Relax'),
(N'No Escuro, Quem É Você?',N'1697',N'Pop',N'Profundo'),
(N'No Escuro, Quem É Você?',N'Tr*nsANte',N'Pop',N'Profundo'),
(N'No Escuro, Quem É Você?',N'Corações de Pedra (feat. Duquesa)',N'Rap',N'Dançante'),
(N'No Escuro, Quem É Você?',N'Amor Traumatizado',N'R&B',N'Triste'),
(N'No Escuro, Quem É Você?',N'"Casula"',N'Pop',N'Profundo'),
(N'No Escuro, Quem É Você?',N'Você',N'R&B',N'Profundo'),
(N'No Escuro, Quem É Você?',N'Conversei Com Deus',N'Pop',N'Profundo'),
(N'REVERSA',N'ASREVER',N'Pop',N'Dançante'),
(N'REVERSA',N'MALA MEMO',N'Pop',N'Dançante'),
(N'REVERSA',N'BRINCA COM A...',N'Pop',N'Dançante'),
(N'REVERSA',N'GAROTA INFERNAL',N'Pop',N'Dançante'),
(N'REVERSA',N'GLITTER',N'Pop',N'Alegre'),
(N'REVERSA',N'EX NÃO AMA',N'Pop',N'Dançante'),
(N'REVERSA',N'DESSA VEZ NÃO',N'R&B',N'Triste'),
(N'REVERSA',N'INÍCIO DO FIM',N'R&B',N'Triste'),
(N'REVERSA',N'POUCO',N'Pop',N'Profundo'),
(N'REVERSA',N'CAOS PERFEITO',N'Pop',N'Dançante'),
(N'REVERSA',N'PLAYLIST DE SEXO',N'R&B',N'Dançante'),
(N'REVERSA',N'BACARDI',N'Pop',N'Dançante'),
(N'REVERSA',N'MENTA COM CHÁ 30/03',N'R&B',N'Relax'),
(N'REVERSA',N'FICA PRO CAFÉ',N'R&B',N'Profundo'),
(N'Beijo de Judas',N'Beijo De Judas',N'Pop',N'Dançante'),
(N'Beijo de Judas',N'Louca',N'Pop',N'Dançante'),
(N'Beijo de Judas',N'Tentação (feat. Luísa Sonza)',N'Pop',N'Dançante'),
(N'Beijo de Judas',N'Tatuagem',N'R&B',N'Profundo'),
(N'Beijo de Judas',N'Frank Ocean',N'R&B',N'Relax'),
(N'Beijo de Judas',N'Sempre Que Der (feat. Vitão)',N'Pop',N'Profundo'),
(N'Beijo de Judas',N'Inveja',N'Pop',N'Profundo'),
(N'Beijo de Judas',N'Raio X (feat. Dilsinho)',N'Pop',N'Dançante'),
(N'Beijo de Judas',N'Desgrama',N'Pop',N'Dançante'),
(N'Beijo de Judas',N'Rolê (feat. Gloria Groove)',N'Pop',N'Dançante');

DECLARE @Genres TABLE (Name nvarchar(80), Id int);
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @ArtistId=Id FROM dbo.Artists WHERE Name IN (N'Carol Biazin',N'Carol Biazin ');
IF @ArtistId IS NULL
BEGIN
    INSERT INTO dbo.Artists (Name,Biography,PhotoUrl,PlayCount)
    VALUES (N'Carol Biazin',NULL,NULL,0);
    SET @ArtistId=CONVERT(int,SCOPE_IDENTITY());
END;

INSERT INTO @Genres (Name,Id)
SELECT Name,Id FROM dbo.Genres WHERE Name IN (N'Pop',N'R&B',N'Rap');
IF (SELECT COUNT(*) FROM @Genres) <> 3 THROW 50002, 'Falta um ou mais gêneros necessários no banco.', 1;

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


GO


-- >>> chico-buarque-import.sql

-- Importa os álbuns de Chico Buarque no catálogo do ViSah.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
-- Construção informa apenas o ano; 1º de janeiro é usado como data técnica.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int;
DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Caravanas', '20170825'),
(N'Chico', '20110720'),
(N'Construção', '19710101');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Caravanas',N'Tua Cantiga',N'Profundo'),
(N'Caravanas',N'Blues pra Bia',N'Relax'),
(N'Caravanas',N'A Moça do Sonho',N'Profundo'),
(N'Caravanas',N'Jogo de Bola',N'Alegre'),
(N'Caravanas',N'Massarandupió',N'Relax'),
(N'Caravanas',N'Dueto (feat. Clara Buarque)',N'Profundo'),
(N'Caravanas',N'Casualmente',N'Profundo'),
(N'Caravanas',N'Desaforos',N'Profundo'),
(N'Caravanas',N'As Caravanas',N'Profundo'),
(N'Chico',N'Querido Diário',N'Profundo'),
(N'Chico',N'Rubato',N'Relax'),
(N'Chico',N'Essa Pequena',N'Profundo'),
(N'Chico',N'Tipo um Baião',N'Dançante'),
(N'Chico',N'Se Eu Soubesse (feat. Thaís Gulin)',N'Profundo'),
(N'Chico',N'Sem Você Nº 2',N'Triste'),
(N'Chico',N'Barafunda',N'Alegre'),
(N'Chico',N'Nina',N'Profundo'),
(N'Chico',N'Sinhá (feat. João Bosco)',N'Profundo'),
(N'Chico',N'Sou Eu',N'Alegre'),
(N'Construção',N'Deus Lhe Pague',N'Profundo'),
(N'Construção',N'Cotidiano',N'Profundo'),
(N'Construção',N'Desalento',N'Triste'),
(N'Construção',N'Construção',N'Profundo'),
(N'Construção',N'Cordão',N'Alegre'),
(N'Construção',N'Olha Maria',N'Profundo'),
(N'Construção',N'Samba de Orly',N'Alegre'),
(N'Construção',N'Valsinha',N'Profundo'),
(N'Construção',N'Minha História',N'Triste'),
(N'Construção',N'Acalanto',N'Relax');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @ArtistId = Id FROM dbo.Artists WHERE Name IN (N'Chico Buarque', N'Chico');
IF @ArtistId IS NULL
BEGIN
    INSERT INTO dbo.Artists (Name, Biography, PhotoUrl, PlayCount)
    VALUES (N'Chico Buarque', NULL, NULL, 0);
    SET @ArtistId = CONVERT(int, SCOPE_IDENTITY());
END;

SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'MPB';
IF @GenreId IS NULL THROW 50002, 'Gênero MPB não encontrado no banco.', 1;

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


GO


-- >>> djonga-import.sql

-- Importação dos álbuns de Djonga para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Djonga');
IF @ArtistId IS NULL THROW 50001, 'Artista Djonga não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !', '20250313'),
(N'Inocente "Demotape"', '20231013'),
(N'O Dono do Lugar', '20221013');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'FOME',3,4),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'PPRT !',3,6),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'REAL DEMAIS',3,4),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'QQ CÊ QUER AQUI ?',3,6),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'JOÃO E MARIA',3,5),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'MELHOR QUE ONTEM (feat. Los Hermanos)',1,4),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'DEMORO A DORMIR (feat. Milton Nascimento)',1,3),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'SELVAGEM',3,6),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'LIVRE',2,2),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'TE ESPERO LÁ (feat. Samuel Rosa)',2,3),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'PONTO DE VISTA (feat. RT Mallone)',3,4),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'AINDA (feat. Dora Morelenbaum)',4,3),
(N'Inocente "Demotape"',N'5 da manhã',3,4),
(N'Inocente "Demotape"',N'valeu a batalha',3,2),
(N'Inocente "Demotape"',N'da lua (feat. Veigh & Lisboa)',3,3),
(N'Inocente "Demotape"',N'coração gelado (feat. Tz da Coronel)',3,5),
(N'Inocente "Demotape"',N'das amantes freestyle',3,4),
(N'Inocente "Demotape"',N'depois da meia noite (feat. MC Cabelinho)',3,6),
(N'Inocente "Demotape"',N'fumaça (feat. Iza Sabino & Laura Sette)',4,3),
(N'Inocente "Demotape"',N'camarote',5,6),
(N'O Dono do Lugar',N'tôbem',3,6),
(N'O Dono do Lugar',N'dom quixote',3,4),
(N'O Dono do Lugar',N'contatin (feat. Vulgo FK)',3,6),
(N'O Dono do Lugar',N'bala fini',3,6),
(N'O Dono do Lugar',N'em quase tudo',3,4),
(N'O Dono do Lugar',N'conversa com uma menina branca',3,4),
(N'O Dono do Lugar',N'bode',3,4),
(N'O Dono do Lugar',N'penumbra (feat. Sarah Guedes)',4,5),
(N'O Dono do Lugar',N'a cor púrpura',3,4),
(N'O Dono do Lugar',N'até sua alma (feat. Tasha & Tracie)',3,4),
(N'O Dono do Lugar',N'do menor (feat. Oruam)',3,6),
(N'O Dono do Lugar',N'giz (feat. Doug Now)',3,4);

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


GO


-- >>> filho-do-piseiro-import.sql

-- Importa os álbuns do Filho do Piseiro no catálogo do ViSah.
-- Cria o gênero Piseiro caso ainda não exista.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
-- Zé da Manga informa somente o ano; 1º de janeiro é usado como data técnica.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int;
DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Ao Vivo Em Manaus', '20260529'),
(N'A Fábrica Não Para!', '20260417'),
(N'Zé da Manga', '20250101');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(400), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Ao Vivo Em Manaus',N'Meu Pai Paga Minha Faculdade / Mexe Essa Sanfona / Eu Vou Pra Vaquejada / Vuco Vuco / Rei Do Baralho / Sala De Reboco (feat. Claudio Ney & Juliana)',N'Dançante'),
(N'Ao Vivo Em Manaus',N'Raparigas',N'Dançante'),
(N'Ao Vivo Em Manaus',N'Guitarrinha / Balança a Garrafa',N'Dançante'),
(N'Ao Vivo Em Manaus',N'Saudade De Tuh Tuh',N'Triste'),
(N'Ao Vivo Em Manaus',N'Herdeiro',N'Alegre'),
(N'Ao Vivo Em Manaus',N'Galera da Rodinha / Abre O Porta Malas / Elas Ficam Loucas',N'Dançante'),
(N'Ao Vivo Em Manaus',N'Abre Abre / Dança Do Ventre',N'Dançante'),
(N'Ao Vivo Em Manaus',N'Madeira Até Em Tupi',N'Dançante'),
(N'Ao Vivo Em Manaus',N'A Música Do São João',N'Alegre'),
(N'Ao Vivo Em Manaus',N'Baile Do VJ',N'Dançante'),
(N'Ao Vivo Em Manaus',N'Socadão',N'Dançante'),
(N'Ao Vivo Em Manaus',N'Liga O Paredão / Toc Toc De Manaus',N'Dançante'),
(N'Ao Vivo Em Manaus',N'Dally / Putaria Na Sala',N'Dançante'),
(N'Ao Vivo Em Manaus',N'3 Defeitos',N'Profundo'),
(N'Ao Vivo Em Manaus',N'Ressaca da Cachaça',N'Alegre'),
(N'Ao Vivo Em Manaus',N'Bomba No Cabaré / Toc Toc',N'Dançante'),
(N'Ao Vivo Em Manaus',N'Medley Vuco Vuco',N'Dançante'),
(N'Ao Vivo Em Manaus',N'Sala De Reboco / Meu Cenário',N'Profundo'),
(N'Ao Vivo Em Manaus',N'Forró Só Presta Assim',N'Alegre'),
(N'Ao Vivo Em Manaus',N'Nos Bares da Cidade',N'Triste'),
(N'Ao Vivo Em Manaus',N'Me Apaixonei',N'Profundo'),
(N'Ao Vivo Em Manaus',N'Bijouteria',N'Dançante'),
(N'Ao Vivo Em Manaus',N'Te Amar Foi Ilusão',N'Triste'),
(N'A Fábrica Não Para!',N'A Música Do São João',N'Alegre'),
(N'A Fábrica Não Para!',N'Bilau / Toc Toc De Manaus',N'Dançante'),
(N'A Fábrica Não Para!',N'Madeira Até Em Tupi',N'Dançante'),
(N'A Fábrica Não Para!',N'Vuco Vuco',N'Dançante'),
(N'A Fábrica Não Para!',N'Bomba No Cabaré / Toc Toc',N'Dançante'),
(N'A Fábrica Não Para!',N'Nunca Mais Eu Bebo',N'Alegre'),
(N'A Fábrica Não Para!',N'Puxei Papai / Playboy Do Paraguai',N'Dançante'),
(N'A Fábrica Não Para!',N'Herdeiro',N'Alegre'),
(N'A Fábrica Não Para!',N'Forró Do Piseiro',N'Dançante'),
(N'Zé da Manga',N'Meu Cenário',N'Profundo'),
(N'Zé da Manga',N'Numa Sala De Reboco',N'Profundo'),
(N'Zé da Manga',N'Tô Bebendo Tô Pagando',N'Alegre'),
(N'Zé da Manga',N'Forró Do Piseiro',N'Dançante'),
(N'Zé da Manga',N'Bora Beber',N'Alegre'),
(N'Zé da Manga',N'Fon Fonron-Fon-Fon',N'Dançante'),
(N'Zé da Manga',N'Chegou O Filho Do Piseiro',N'Alegre'),
(N'Zé da Manga',N'Simbora',N'Dançante'),
(N'Zé da Manga',N'5 Da Manhã',N'Relax');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @ArtistId = Id FROM dbo.Artists WHERE Name IN (N'Filho do Piseiro', N'Filho Do Piseiro');
IF @ArtistId IS NULL
BEGIN
    INSERT INTO dbo.Artists (Name, Biography, PhotoUrl, PlayCount)
    VALUES (N'Filho do Piseiro', NULL, NULL, 0);
    SET @ArtistId = CONVERT(int, SCOPE_IDENTITY());
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Genres WHERE Name=N'Piseiro')
    INSERT INTO dbo.Genres (Name) VALUES (N'Piseiro');
SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'Piseiro';

INSERT INTO @Moods (Name, Id)
SELECT Name, Id FROM dbo.Moods
WHERE Name IN (N'Alegre', N'Relax', N'Profundo', N'Dançante', N'Triste');
IF (SELECT COUNT(*) FROM @Moods) <> 5 THROW 50002, 'Falta um ou mais moods necessários no banco.', 1;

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


GO


-- >>> frank-ocean-import.sql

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


GO


-- >>> gloria-groove-import.sql

-- Importação dos álbuns oficiais de Gloria Groove para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Gloria Groove');
IF @ArtistId IS NULL THROW 50001, 'Artista Gloria Groove não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)', '20240530'),
(N'LADY LESTE', '20220210'),
(N'O Proceder', '20170203');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'Loucuras de Amor (Ao Vivo)',1,3),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'Nosso Primeiro Beijo (Ao Vivo)',1,2),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'5 Minutinhos (Ao Vivo)',1,6),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'A Loba (feat. Alcione) (Ao Vivo)',1,3),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'A Tua Voz (Ao Vivo)',1,5),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'Eu Odeio Dia 12 (Ao Vivo)',1,5),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'Câmera Frontal (feat. Ferrugem) (Ao Vivo)',1,6),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'Eu Era Feliz (feat. Belo) (Ao Vivo)',1,5),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'O Dom da Vida (Ao Vivo)',1,4),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'Raio Laser (feat. Thiago Pantaleão) (Ao Vivo)',1,6),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'Meu Anjo / Incondicional (feat. Gina Garcia) (Ao Vivo)',1,4),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'Você Sempre Será / Não Dá Pra Resistir (Ao Vivo)',1,4),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'Radar (Ao Vivo)',1,4),
(N'LADY LESTE',N'SFM (feat. MC Hariel)',5,6),(N'LADY LESTE',N'BONEKINHA',2,6),
(N'LADY LESTE',N'VERMELHO',2,4),(N'LADY LESTE',N'FOGO NO BARRACO (feat. MC Tchelinho)',5,6),
(N'LADY LESTE',N'TUA INDECISÃO (feat. Sorriso Maroto)',2,5),(N'LADY LESTE',N'APENAS UM NENÉM (feat. Marina Sena)',2,2),
(N'LADY LESTE',N'JOGO PERIGOSO',2,6),(N'LADY LESTE',N'GRETA',3,6),
(N'LADY LESTE',N'PISANDO FOFO (feat. Tasha & Tracie)',3,6),(N'LADY LESTE',N'LEILÃO',2,6),
(N'LADY LESTE',N'LSD',4,4),(N'LADY LESTE',N'A QUEDA',2,4),(N'LADY LESTE',N'SOBREVIVI (feat. Priscilla Alcantara)',2,4),
(N'O Proceder',N'Império',3,6),(N'O Proceder',N'O Proceder',3,6),(N'O Proceder',N'Muleke Brasileiro',3,2),
(N'O Proceder',N'Problema',3,4),(N'O Proceder',N'Gay (Interlúdio)',2,4),(N'O Proceder',N'Gloriosa',3,6),
(N'O Proceder',N'Madrugada',4,3),(N'O Proceder',N'Dona',3,6);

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


GO


-- >>> hariel-import.sql

-- Importação de MC Hariel para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'MC Hariel');
IF @ArtistId IS NULL THROW 50001, 'Artista MC Hariel não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Aplauso Não Paga as Contas', '20261113'),
(N'Eh Noiz Ki Tá', '20250821'),
(N'ALMA IMORTAL', '20231123');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'Aplauso Não Paga as Contas',N'Sem Cansar',5,6),(N'Aplauso Não Paga as Contas',N'Progresso e Contabilidade',3,4),
(N'Aplauso Não Paga as Contas',N'Quanto É?',5,6),(N'Aplauso Não Paga as Contas',N'Outono',5,5),
(N'Aplauso Não Paga as Contas',N'Neurose (feat. Alice Baia & MC KTRINE)',3,4),
(N'Aplauso Não Paga as Contas',N'Rakeada (feat. MC Coutto)',5,6),
(N'Aplauso Não Paga as Contas',N'SP Tá Sem Amor (feat. MC Campos & MC Dan)',5,5),
(N'Aplauso Não Paga as Contas',N'Fiz Mó Corre Pra Te Ver 2',5,4),
(N'Aplauso Não Paga as Contas',N'Demagogia',3,4),
(N'Aplauso Não Paga as Contas',N'Questão de Tempo (feat. Kisha Zo)',5,4),
(N'Aplauso Não Paga as Contas',N'Imaginando (feat. MC GBlack)',5,4),
(N'Aplauso Não Paga as Contas',N'Malokeiro Sonhador (feat. MC Lkazin)',3,4),
(N'Aplauso Não Paga as Contas',N'Sobradinho',5,3),
(N'Eh Noiz Ki Tá',N'Beira do Mar',5,3),(N'Eh Noiz Ki Tá',N'Noite (feat. Rael & MC Jvila)',3,3),
(N'Eh Noiz Ki Tá',N'Eh Noiz Ki Tá',5,6),(N'Eh Noiz Ki Tá',N'Conta Forrada (feat. MC Tuto)',5,2),
(N'Eh Noiz Ki Tá',N'XT-2',5,6),(N'Eh Noiz Ki Tá',N'5 Letras (feat. MC Kadu & MC Neguinho do Kaxeta)',3,6),
(N'Eh Noiz Ki Tá',N'O Que Eu Quero Pro Mundo',3,4),(N'Eh Noiz Ki Tá',N'Sem Sentir Saudade (feat. MC Rah & Vulgo FK)',5,5),
(N'Eh Noiz Ki Tá',N'Cifrão (feat. AJULIACOSTA)',5,6),(N'Eh Noiz Ki Tá',N'Sal Grosso (feat. MC Cebezinho & MC Paulin da Capital)',5,6),
(N'Eh Noiz Ki Tá',N'Sinceridade (feat. MC Cabelinho)',3,4),(N'Eh Noiz Ki Tá',N'Bloco de Notas (feat. MC Kako)',3,3),
(N'Eh Noiz Ki Tá',N'Limite do Extremo (feat. Major RD)',3,6),(N'Eh Noiz Ki Tá',N'Aston Martin (feat. KayBlack)',3,6),
(N'Eh Noiz Ki Tá',N'Sede de Vencer (feat. Ferrugem)',1,2),
(N'ALMA IMORTAL',N'Sonhos',5,4),(N'ALMA IMORTAL',N'Lua por Lua',5,4),
(N'ALMA IMORTAL',N'Como Estava Imaginando',5,3),(N'ALMA IMORTAL',N'Um Aprendiz e Suas Cicatrizes',3,4),
(N'ALMA IMORTAL',N'1 Esperto e 1 Otário',3,4),(N'ALMA IMORTAL',N'Mar de Pirata',5,4),
(N'ALMA IMORTAL',N'Modificar',5,4);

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


GO


-- >>> illit-import.sql

-- Importação dos EPs de ILLIT para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'ILLIT');
IF @ArtistId IS NULL THROW 50001, 'Artista ILLIT não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'bomb (EP)', '20250616'),
(N'I''LL LIKE YOU (EP)', '20241021'),
(N'SUPER REAL ME (EP)', '20240325');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'bomb (EP)',N'little monster',2,6),
(N'bomb (EP)',N'Billyeoon Goyangi (Do the Dance)',2,6),
(N'bomb (EP)',N'jellyous',2,2),
(N'bomb (EP)',N'oops!',2,6),
(N'bomb (EP)',N'bamsopoong',2,3),
(N'I''LL LIKE YOU (EP)',N'I''ll Like You',2,2),
(N'I''LL LIKE YOU (EP)',N'Cherish (My Love)',2,6),
(N'I''LL LIKE YOU (EP)',N'IYKYK (If You Know You Know)',2,6),
(N'I''LL LIKE YOU (EP)',N'Pimple',2,4),
(N'I''LL LIKE YOU (EP)',N'Tick-Tack',2,6),
(N'SUPER REAL ME (EP)',N'My World',2,3),
(N'SUPER REAL ME (EP)',N'Magnetic',2,6),
(N'SUPER REAL ME (EP)',N'Midnight Fiction',2,3),
(N'SUPER REAL ME (EP)',N'Lucky Girl Syndrome',2,2);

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


GO


-- >>> j-eskine-import.sql

-- Importa os álbuns de J Eskine no catálogo do ViSah.
-- Cria o gênero Arrocha caso ainda não exista.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'NEM SÓ DE MALUQUICE VIVE O HOMEM', '20250627'),
(N'O Que Bate É Maluquice', '20250131'),
(N'Gângster Também Ama', '20241213');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'NEM SÓ DE MALUQUICE VIVE O HOMEM',N'VÁRIOS NÃO',N'Alegre'),
(N'NEM SÓ DE MALUQUICE VIVE O HOMEM',N'RESENHA JUNINA',N'Alegre'),
(N'NEM SÓ DE MALUQUICE VIVE O HOMEM',N'BETE (feat. Thiago Aquino)',N'Dançante'),
(N'NEM SÓ DE MALUQUICE VIVE O HOMEM',N'RAPARIGA (feat. Seresta do Rasta)',N'Dançante'),
(N'NEM SÓ DE MALUQUICE VIVE O HOMEM',N'Amor Bandido (feat. Oruam)',N'Profundo'),
(N'NEM SÓ DE MALUQUICE VIVE O HOMEM',N'Gato e Sapato (feat. Nadson O Ferinha)',N'Alegre'),
(N'NEM SÓ DE MALUQUICE VIVE O HOMEM',N'ROÇA',N'Dançante'),
(N'O Que Bate É Maluquice',N'Resenha 1 a 8',N'Alegre'),
(N'O Que Bate É Maluquice',N'Resenha do Arrocha 3.0',N'Dançante'),
(N'O Que Bate É Maluquice',N'Rala Em Mim (feat. DJ Glenner & MC Luuky)',N'Dançante'),
(N'O Que Bate É Maluquice',N'Resenha de Ex-Love',N'Triste'),
(N'O Que Bate É Maluquice',N'Medo de Amar (feat. Silvanno Salles)',N'Profundo'),
(N'O Que Bate É Maluquice',N'Resenha do Arrocha (Versão Light)',N'Relax'),
(N'Gângster Também Ama',N'Zona',N'Dançante'),
(N'Gângster Também Ama',N'Gelo Em Chamas',N'Profundo'),
(N'Gângster Também Ama',N'Cineminha Com Pipoca',N'Profundo'),
(N'Gângster Também Ama',N'Má Fase',N'Triste');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @ArtistId = Id FROM dbo.Artists WHERE Name IN (N'J Eskine', N'J-Eskine', N'J. Eskine', N'J.Eskine');
IF @ArtistId IS NULL
BEGIN
    INSERT INTO dbo.Artists (Name, Biography, PhotoUrl, PlayCount)
    VALUES (N'J Eskine', NULL, NULL, 0);
    SET @ArtistId = CONVERT(int, SCOPE_IDENTITY());
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Genres WHERE Name=N'Arrocha')
    INSERT INTO dbo.Genres (Name) VALUES (N'Arrocha');
SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'Arrocha';

INSERT INTO @Moods (Name, Id)
SELECT Name, Id FROM dbo.Moods
WHERE Name IN (N'Alegre', N'Relax', N'Profundo', N'Dançante', N'Triste');
IF (SELECT COUNT(*) FROM @Moods) <> 5 THROW 50002, 'Falta um ou mais moods necessários no banco.', 1;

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


GO


-- >>> jorge-ben-jor-import.sql

-- Importação de Jorge Ben Jor para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Jorge Ben Jor');
IF @ArtistId IS NULL THROW 50001, 'Artista Jorge Ben Jor não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'África Brasil', '19760101'),
(N'A Tábua de Esmeralda', '19740101'),
(N'Samba Esquema Novo', '19630101');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'África Brasil',N'Ponta de Lança Africano (Umbabarauma)',5,6),(N'África Brasil',N'Hermes Trismegisto Escreveu',1,4),
(N'África Brasil',N'O Filósofo',1,4),(N'África Brasil',N'Meus Filhos, Meu Tesouro',1,3),
(N'África Brasil',N'O Plebeu',1,5),(N'África Brasil',N'Taj Mahal',5,6),
(N'África Brasil',N'Xica da Silva',5,6),(N'África Brasil',N'A História de Jorge',1,4),
(N'África Brasil',N'Camisa 10 da Gávea',5,6),(N'África Brasil',N'Cavaleiro do Cavalo Imaculado',1,4),
(N'África Brasil',N'África Brasil (Zumbi)',5,6),
(N'A Tábua de Esmeralda',N'Os Alquimistas Estão Chegando Os Alquimistas',1,2),
(N'A Tábua de Esmeralda',N'O Homem da Gravata Florida',1,2),(N'A Tábua de Esmeralda',N'Errare Humanum Est',1,4),
(N'A Tábua de Esmeralda',N'Menina Mulher da Pele Preta',1,2),(N'A Tábua de Esmeralda',N'Eu Vou Torcer',1,2),
(N'A Tábua de Esmeralda',N'Magnólia',1,2),(N'A Tábua de Esmeralda',N'Minha Teimosia, Uma Arma Pra Te Conquistar',1,2),
(N'A Tábua de Esmeralda',N'Zumbi',5,4),(N'A Tábua de Esmeralda',N'Brother',1,2),
(N'A Tábua de Esmeralda',N'O Namorado da Viúva',1,3),
(N'A Tábua de Esmeralda',N'Hermes Trismegisto e Sua Celeste Tábua de Esmeralda',1,4),
(N'A Tábua de Esmeralda',N'Cinco Minutos',1,3),
(N'Samba Esquema Novo',N'Mas, Que Nada!',5,6),(N'Samba Esquema Novo',N'Tim Dom Dom',1,6),
(N'Samba Esquema Novo',N'Balança Pema',5,6),(N'Samba Esquema Novo',N'Vem Morena, Vem',1,6),
(N'Samba Esquema Novo',N'Chove Chuva',1,3),(N'Samba Esquema Novo',N'É Só Sambar',5,6),
(N'Samba Esquema Novo',N'Rosa, Menina Rosa',1,2),(N'Samba Esquema Novo',N'Quero Esquecer Você',1,5),
(N'Samba Esquema Novo',N'Uala Uala-la',1,2),(N'Samba Esquema Novo',N'A Tamba',5,6),
(N'Samba Esquema Novo',N'Menina Bonita Não Chora',1,5),(N'Samba Esquema Novo',N'Por Causa de Você, Menina',1,2);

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


GO


-- >>> katseye-import.sql

-- Importação dos EPs de KATSEYE para o ViSahDB.
-- Inclui Unloveu como faixa bônus da edição Target de WILD.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'KATSEYE');
IF @ArtistId IS NULL THROW 50001, 'Artista KATSEYE não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'WILD (EP)', '20260814'),
(N'BEAUTIFUL CHAOS (EP)', '20250627'),
(N'SIS (Soft Is Strong) (EP)', '20240816');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'WILD (EP)',N'PINKY UP',2,6),
(N'WILD (EP)',N'Animal',2,2),
(N'WILD (EP)',N'Hootie Frutti',5,6),
(N'WILD (EP)',N'Bel Air',2,5),
(N'WILD (EP)',N'That Way',2,3),
(N'WILD (EP)',N'Unloveu (Bonus Track)',2,5),
(N'BEAUTIFUL CHAOS (EP)',N'Gnarly',2,6),
(N'BEAUTIFUL CHAOS (EP)',N'Gabriela',2,6),
(N'BEAUTIFUL CHAOS (EP)',N'Gameboy',2,6),
(N'BEAUTIFUL CHAOS (EP)',N'Mean Girls',2,6),
(N'BEAUTIFUL CHAOS (EP)',N'M.I.A',2,6),
(N'SIS (Soft Is Strong) (EP)',N'Debut',2,6),
(N'SIS (Soft Is Strong) (EP)',N'Touch',2,6),
(N'SIS (Soft Is Strong) (EP)',N'My Way',2,2),
(N'SIS (Soft Is Strong) (EP)',N'I''m Pretty',2,2),
(N'SIS (Soft Is Strong) (EP)',N'Tonight I Might',4,4);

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


GO


-- >>> kendrick-lamar-import.sql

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


GO


-- >>> lady-gaga-import.sql

-- Importa os álbuns da Lady Gaga no catálogo do ViSah.
-- Cria a artista caso ainda não exista.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int;
DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'MAYHEM', '20250307'),
(N'Chromatica', '20200529'),
(N'The Fame Monster', '20091118');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'MAYHEM',N'Disease',N'Dançante'),
(N'MAYHEM',N'Abracadabra',N'Dançante'),
(N'MAYHEM',N'Garden of Eden',N'Dançante'),
(N'MAYHEM',N'Perfect Celebrity',N'Dançante'),
(N'MAYHEM',N'Vanish Into You',N'Profundo'),
(N'MAYHEM',N'Killah (feat. Gesaffelstein)',N'Dançante'),
(N'MAYHEM',N'Zombieboy',N'Dançante'),
(N'MAYHEM',N'LoveDrug',N'Alegre'),
(N'MAYHEM',N'How Bad Do U Want Me',N'Dançante'),
(N'MAYHEM',N'Don''t Call Tonight',N'Dançante'),
(N'MAYHEM',N'Shadow Of A Man',N'Dançante'),
(N'MAYHEM',N'The Beast',N'Profundo'),
(N'MAYHEM',N'Blade of Grass',N'Profundo'),
(N'MAYHEM',N'Die With A Smile (with Bruno Mars)',N'Profundo'),
(N'Chromatica',N'Chromatica I',N'Relax'),
(N'Chromatica',N'Alice',N'Dançante'),
(N'Chromatica',N'Stupid Love',N'Alegre'),
(N'Chromatica',N'Rain On Me (with Ariana Grande)',N'Dançante'),
(N'Chromatica',N'Free Woman',N'Alegre'),
(N'Chromatica',N'Fun Tonight',N'Triste'),
(N'Chromatica',N'Chromatica II',N'Relax'),
(N'Chromatica',N'911',N'Dançante'),
(N'Chromatica',N'Plastic Doll',N'Dançante'),
(N'Chromatica',N'Sour Candy (with BLACKPINK)',N'Dançante'),
(N'Chromatica',N'Enigma',N'Dançante'),
(N'Chromatica',N'Replay',N'Dançante'),
(N'Chromatica',N'Chromatica III',N'Relax'),
(N'Chromatica',N'Sine From Above (with Elton John)',N'Alegre'),
(N'Chromatica',N'1000 Doves',N'Profundo'),
(N'Chromatica',N'Babylon',N'Dançante'),
(N'The Fame Monster',N'Bad Romance',N'Dançante'),
(N'The Fame Monster',N'Alejandro',N'Dançante'),
(N'The Fame Monster',N'Monster',N'Dançante'),
(N'The Fame Monster',N'Speechless',N'Profundo'),
(N'The Fame Monster',N'Dance in the Dark',N'Dançante'),
(N'The Fame Monster',N'Telephone (feat. Beyoncé)',N'Dançante'),
(N'The Fame Monster',N'So Happy I Could Die',N'Dançante'),
(N'The Fame Monster',N'Teeth',N'Dançante');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @ArtistId=Id FROM dbo.Artists WHERE Name=N'Lady Gaga';
IF @ArtistId IS NULL
BEGIN
    INSERT INTO dbo.Artists (Name, Biography, PhotoUrl, PlayCount)
    VALUES (N'Lady Gaga', NULL, NULL, 0);
    SET @ArtistId=CONVERT(int, SCOPE_IDENTITY());
END;

SELECT TOP (1) @GenreId=Id FROM dbo.Genres WHERE Name=N'Pop';
IF @GenreId IS NULL THROW 50002, 'Gênero Pop não encontrado no banco.', 1;

INSERT INTO @Moods (Name,Id)
SELECT Name,Id FROM dbo.Moods
WHERE Name IN (N'Alegre',N'Relax',N'Profundo',N'Dançante',N'Triste');
IF (SELECT COUNT(*) FROM @Moods) <> 5 THROW 50003, 'Falta um ou mais moods necessários no banco.', 1;

INSERT INTO dbo.Albums (Title,ArtistId,ReleaseDate,CoverUrl,CoverPublicId)
SELECT a.Title,@ArtistId,a.ReleaseDate,NULL,NULL FROM @Albums a
WHERE NOT EXISTS (SELECT 1 FROM dbo.Albums x WHERE x.ArtistId=@ArtistId AND x.Title=a.Title);

INSERT INTO dbo.Tracks (Title,ArtistId,AlbumId,GenreId,MoodId,DurationSeconds,AudioUrl,AudioPublicId,CoverUrl,CoverPublicId,CreatedAt,PlayCount)
SELECT t.Title,@ArtistId,a.Id,@GenreId,m.Id,180,NULL,NULL,NULL,NULL,SYSUTCDATETIME(),0
FROM @Tracks t
JOIN dbo.Albums a ON a.ArtistId=@ArtistId AND a.Title=t.AlbumTitle
JOIN @Moods m ON m.Name=t.MoodName
WHERE NOT EXISTS (SELECT 1 FROM dbo.Tracks x WHERE x.ArtistId=@ArtistId AND x.AlbumId=a.Id AND x.Title=t.Title);
COMMIT TRANSACTION;

SELECT a.Title AS Album,COUNT(t.Id) AS Faixas,a.ReleaseDate,COUNT(DISTINCT t.GenreId) AS Generos
FROM dbo.Albums a LEFT JOIN dbo.Tracks t ON t.AlbumId=a.Id
WHERE a.ArtistId=@ArtistId AND a.Title IN (SELECT Title FROM @Albums)
GROUP BY a.Title,a.ReleaseDate ORDER BY a.Title;


GO


-- >>> laufey-import.sql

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


GO


-- >>> luan-santana-import.sql

-- Importa os álbuns do Luan Santana no catálogo do ViSah.
-- Cria o gênero Sertanejo caso ainda não exista.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name IN (N'Luan Santana', N'Luan santana'));
IF @ArtistId IS NULL THROW 50001, 'Artista Luan Santana não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Registro Histórico (Ao Vivo)', '20251218'),
(N'LUAN AO VIVO NA LUA', '20250213'),
(N'Luan City 2.0 (Ao Vivo)', '20231109');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Registro Histórico (Ao Vivo)',N'Te Vivo (Prelúdio)',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Meteoro',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Adrenalina',N'Dançante'),
(N'Registro Histórico (Ao Vivo)',N'Nega',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Você Não Sabe o Que É Amor',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Química do Amor',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Acordando o Prédio',N'Dançante'),
(N'Registro Histórico (Ao Vivo)',N'Eu, Você, o Mar e Ela',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Cê Topa',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Sogrão Caprichou',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Garotas Não Merecem Chorar',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Voar Outra Vez',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Chuva de Arroz',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Aqui É o Seu Lugar',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Água com Açúcar',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Te Esperando',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Somos Apenas Um',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Não Era Pra Ser',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Tanto Faz',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Parede Branca',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Pra Você Lembrar de Mim',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Moça Chique',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Escreve Aí',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Ilha',N'Relax'),
(N'Registro Histórico (Ao Vivo)',N'Cantada',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'As Lembranças Vão na Mala',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Um Beijo',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Amar Não É Pecado',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Tô de Cara',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Mesmo Sem Estar',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Você de Mim Não Sai',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Boa Memória',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Sinais',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Café com Leite',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Incondicional',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Jogo do Amor',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Falando Sério',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Faz de Conta',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Meu Destino',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Sempre Com Você',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Promete',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Palácios e Castelos',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Vou Voar',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Um Brinde ao Nosso Amor',N'Alegre'),
(N'LUAN AO VIVO NA LUA',N'Aluga-se',N'Dançante'),
(N'LUAN AO VIVO NA LUA',N'Dona',N'Alegre'),
(N'LUAN AO VIVO NA LUA',N'Chuva ou Choro',N'Triste'),
(N'LUAN AO VIVO NA LUA',N'Violão',N'Relax'),
(N'LUAN AO VIVO NA LUA',N'Parece',N'Profundo'),
(N'LUAN AO VIVO NA LUA',N'Clone',N'Dançante'),
(N'LUAN AO VIVO NA LUA',N'Sedutor',N'Dançante'),
(N'LUAN AO VIVO NA LUA',N'Meia Noite a Seis',N'Dançante'),
(N'LUAN AO VIVO NA LUA',N'Certeza',N'Profundo'),
(N'LUAN AO VIVO NA LUA',N'Se Arrependimento Matasse',N'Triste'),
(N'LUAN AO VIVO NA LUA',N'Coisas Que Eu Não Vou Deixar De Ter',N'Profundo'),
(N'LUAN AO VIVO NA LUA',N'Decidida a Me Esquecer',N'Triste'),
(N'LUAN AO VIVO NA LUA',N'Eles Estavam Certos',N'Triste'),
(N'Luan City 2.0 (Ao Vivo)',N'DEUS É MUITO BOM',N'Alegre'),
(N'Luan City 2.0 (Ao Vivo)',N'MULHER SEGURA',N'Alegre'),
(N'Luan City 2.0 (Ao Vivo)',N'MEIO TERMO',N'Profundo'),
(N'Luan City 2.0 (Ao Vivo)',N'AMBIENTE ERRADO',N'Triste'),
(N'Luan City 2.0 (Ao Vivo)',N'SEM SENTIMENTO',N'Triste'),
(N'Luan City 2.0 (Ao Vivo)',N'ME DESBLOQUEIA AÍ',N'Alegre'),
(N'Luan City 2.0 (Ao Vivo)',N'CALVIN KLEIN',N'Dançante'),
(N'Luan City 2.0 (Ao Vivo)',N'E AÍ',N'Alegre'),
(N'Luan City 2.0 (Ao Vivo)',N'VIDA NOTURNA',N'Dançante'),
(N'Luan City 2.0 (Ao Vivo)',N'Hype',N'Dançante'),
(N'Luan City 2.0 (Ao Vivo)',N'PROCURA-SE',N'Profundo'),
(N'Luan City 2.0 (Ao Vivo)',N'REFLETINDO MÁGOA',N'Triste'),
(N'Luan City 2.0 (Ao Vivo)',N'TUDO O QUE EU QUERIA',N'Profundo'),
(N'Luan City 2.0 (Ao Vivo)',N'HINO DOS SOLTEIROS',N'Alegre'),
(N'Luan City 2.0 (Ao Vivo)',N'AMIGA DE EX MINHA',N'Dançante'),
(N'Luan City 2.0 (Ao Vivo)',N'SOLTEIRA ENRUSTIDA',N'Alegre'),
(N'Luan City 2.0 (Ao Vivo)',N'CARREGADOR',N'Profundo'),
(N'Luan City 2.0 (Ao Vivo)',N'TÍMIDA',N'Profundo'),
(N'Luan City 2.0 (Ao Vivo)',N'POUCO BEIJO, MUITO GELO',N'Dançante'),
(N'Luan City 2.0 (Ao Vivo)',N'VAI CHORAR NO CARRO',N'Triste'),
(N'Luan City 2.0 (Ao Vivo)',N'SAUDADE IMPERCEPTÍVEL',N'Triste');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
IF NOT EXISTS (SELECT 1 FROM dbo.Genres WHERE Name=N'Sertanejo')
    INSERT INTO dbo.Genres (Name) VALUES (N'Sertanejo');
SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'Sertanejo';

INSERT INTO @Moods (Name, Id)
SELECT Name, Id FROM dbo.Moods
WHERE Name IN (N'Alegre', N'Relax', N'Profundo', N'Dançante', N'Triste');
IF (SELECT COUNT(*) FROM @Moods) <> 5 THROW 50002, 'Falta um ou mais moods necessários no banco.', 1;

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


GO


-- >>> marilia-mendonca-import.sql

-- Importa os álbuns de Marília Mendonça no catálogo do ViSah.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int;
DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Decretos Reais', '20230525'),
(N'Todos os Cantos, Vol. 1 (Ao Vivo)', '20190222'),
(N'Marília Mendonça (Ao Vivo)', '20160304');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Decretos Reais',N'Te Amo Demais',N'Profundo'),
(N'Decretos Reais',N'Te Amo, O Que Mais Posso Dizer',N'Profundo'),
(N'Decretos Reais',N'Não Era Pra Ser Assim',N'Triste'),
(N'Decretos Reais',N'Sendo Assim / Muito Estranho (Cuida Bem de Mim)',N'Triste'),
(N'Decretos Reais',N'Te Amo, Que Mais Posso Dizer',N'Profundo'),
(N'Decretos Reais',N'O Que Falta Em Você Sou Eu (Ao Vivo)',N'Triste'),
(N'Decretos Reais',N'Infiel (Ao Vivo)',N'Dançante'),
(N'Decretos Reais',N'Amante Não Tem Lar (Ao Vivo)',N'Triste'),
(N'Decretos Reais',N'Ciumeira (Ao Vivo)',N'Dançante'),
(N'Decretos Reais',N'Supera (Ao Vivo)',N'Alegre'),
(N'Decretos Reais',N'Todo Mundo Vai Sofrer (Ao Vivo)',N'Triste'),
(N'Decretos Reais',N'Leão',N'Profundo'),
(N'Decretos Reais',N'Hackearam-Me (Ao Vivo)',N'Triste'),
(N'Decretos Reais',N'Morango do Nordeste (Ao Vivo)',N'Alegre'),
(N'Decretos Reais',N'Café da Manhã (Ao Vivo)',N'Alegre'),
(N'Decretos Reais',N'Nem Tchum (Ao Vivo)',N'Alegre'),
(N'Decretos Reais',N'De Quem É a Culpa? (Ao Vivo)',N'Triste'),
(N'Todos os Cantos, Vol. 1 (Ao Vivo)',N'Ciumeira (Ao Vivo)',N'Dançante'),
(N'Todos os Cantos, Vol. 1 (Ao Vivo)',N'Sem Sal (Ao Vivo)',N'Triste'),
(N'Todos os Cantos, Vol. 1 (Ao Vivo)',N'Bem Pior Que Eu (Ao Vivo)',N'Alegre'),
(N'Todos os Cantos, Vol. 1 (Ao Vivo)',N'Casa da Mãe Joana (feat. Henrique & Juliano) (Ao Vivo)',N'Alegre'),
(N'Todos os Cantos, Vol. 1 (Ao Vivo)',N'Bye Bye (Ao Vivo)',N'Triste'),
(N'Todos os Cantos, Vol. 1 (Ao Vivo)',N'Bebi Liguei (Ao Vivo)',N'Dançante'),
(N'Todos os Cantos, Vol. 1 (Ao Vivo)',N'Passa Mal (Ao Vivo)',N'Dançante'),
(N'Todos os Cantos, Vol. 1 (Ao Vivo)',N'Amigo Emprestado (Ao Vivo)',N'Triste'),
(N'Todos os Cantos, Vol. 1 (Ao Vivo)',N'Sabiá (Ao Vivo)',N'Relax'),
(N'Todos os Cantos, Vol. 1 (Ao Vivo)',N'Bebaça (feat. Maiara & Maraisa) (Ao Vivo)',N'Alegre'),
(N'Todos os Cantos, Vol. 1 (Ao Vivo)',N'Obrigado Por Estragar Tudo (Ao Vivo)',N'Triste'),
(N'Todos os Cantos, Vol. 1 (Ao Vivo)',N'Love à Queima Roupa (Ao Vivo)',N'Dançante'),
(N'Marília Mendonça (Ao Vivo)',N'Infiel',N'Dançante'),
(N'Marília Mendonça (Ao Vivo)',N'Como Faz Com Ela',N'Triste'),
(N'Marília Mendonça (Ao Vivo)',N'Sentimento Louco',N'Dançante'),
(N'Marília Mendonça (Ao Vivo)',N'O Que Falta Em Você Sou Eu',N'Triste'),
(N'Marília Mendonça (Ao Vivo)',N'Folgado',N'Alegre'),
(N'Marília Mendonça (Ao Vivo)',N'Alô Porteiro',N'Alegre'),
(N'Marília Mendonça (Ao Vivo)',N'Impasse (feat. Henrique & Juliano)',N'Triste'),
(N'Marília Mendonça (Ao Vivo)',N'Hoje Somos Só Metade',N'Triste'),
(N'Marília Mendonça (Ao Vivo)',N'4 e 15',N'Triste'),
(N'Marília Mendonça (Ao Vivo)',N'Me Desculpe Mas Eu Sou Fiel',N'Alegre'),
(N'Marília Mendonça (Ao Vivo)',N'Essas Nossa Brigas',N'Triste'),
(N'Marília Mendonça (Ao Vivo)',N'Chamada de Emergência',N'Profundo'),
(N'Marília Mendonça (Ao Vivo)',N'Silêncio',N'Triste'),
(N'Marília Mendonça (Ao Vivo)',N'Entre Quatro Paredes',N'Profundo'),
(N'Marília Mendonça (Ao Vivo)',N'Quatro e Quinze',N'Triste'),
(N'Marília Mendonça (Ao Vivo)',N'Abaixa o Som (feat. Maiara & Maraisa)',N'Dançante'),
(N'Marília Mendonça (Ao Vivo)',N'Bonde dos Solteiros',N'Alegre');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @ArtistId = Id FROM dbo.Artists WHERE Name IN (N'Marília Mendonça', N'Marilia Mendonca');
IF @ArtistId IS NULL
BEGIN
    INSERT INTO dbo.Artists (Name, Biography, PhotoUrl, PlayCount)
    VALUES (N'Marília Mendonça', NULL, NULL, 0);
    SET @ArtistId = CONVERT(int, SCOPE_IDENTITY());
END;

SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'Sertanejo';
IF @GenreId IS NULL THROW 50002, 'Gênero Sertanejo não encontrado no banco.', 1;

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


GO


-- >>> marina-sena-import.sql

-- Importação dos álbuns de Marina Sena para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Marina Sena');
IF @ArtistId IS NULL THROW 50001, 'Artista Marina Sena não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Coisas Naturais', '20250331'),
(N'Vício Inerente', '20230427'),
(N'De Primeira', '20210819');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'Coisas Naturais',N'Coisas Naturais',1,4),
(N'Coisas Naturais',N'Numa Ilha',1,3),
(N'Coisas Naturais',N'Desmitificar',2,4),
(N'Coisas Naturais',N'Anjo',4,5),
(N'Coisas Naturais',N'TOKITÔ (feat. Gaia & Nenny)',5,6),
(N'Coisas Naturais',N'Sem Lei',2,6),
(N'Coisas Naturais',N'SENSEI',2,6),
(N'Coisas Naturais',N'Lua Cheia',1,3),
(N'Coisas Naturais',N'Combo da Sorte',2,6),
(N'Coisas Naturais',N'Mágico',2,4),
(N'Coisas Naturais',N'Doçura (feat. Çantamarta)',2,6),
(N'Coisas Naturais',N'CARNAVAL',5,6),
(N'Coisas Naturais',N'Ouro de Tolo',1,4),
(N'Vício Inerente',N'Dano Sarrada',5,6),
(N'Vício Inerente',N'Olho no Gato',4,6),
(N'Vício Inerente',N'Tudo Pra Amar Você',2,6),
(N'Vício Inerente',N'Tudo Seu',2,6),
(N'Vício Inerente',N'Mande um Sinal',4,5),
(N'Vício Inerente',N'Me Ganhar',2,6),
(N'Vício Inerente',N'Que Tal (feat. Fleezus)',5,6),
(N'Vício Inerente',N'Meu Paraíso Sou Eu',2,2),
(N'Vício Inerente',N'Partiu Capoeira',5,6),
(N'Vício Inerente',N'Mais de Mil',4,4),
(N'Vício Inerente',N'Sonho Bom',2,3),
(N'Vício Inerente',N'Pra Ficar Comigo',4,3),
(N'De Primeira',N'Me Toca',5,6),
(N'De Primeira',N'Pelejei',1,2),
(N'De Primeira',N'Por Supuesto',2,6),
(N'De Primeira',N'Cabelo',2,6),
(N'De Primeira',N'Voltei Pra Mim',4,5),
(N'De Primeira',N'Temporal',1,5),
(N'De Primeira',N'Tamborim',5,6),
(N'De Primeira',N'Amiúde',1,3),
(N'De Primeira',N'Seu Olhar',2,3),
(N'De Primeira',N'Santo',2,4);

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


GO


-- >>> mc-carol-import.sql

-- Importa os álbuns da MC Carol no catálogo do ViSah.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
-- Quando só o ano foi informado, ReleaseDate fica NULL para não inventar dia/mês.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name IN (N'MC Carol', N'Mc Carol'));
IF @ArtistId IS NULL THROW 50001, 'Artista MC Carol não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date NULL);
INSERT INTO @Albums VALUES
(N'Borboletinha', NULL),
(N'Bandida', '20161028'),
(N'MC Carol (EP)', NULL);

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Borboletinha',N'Borboletinha',N'Dançante'),
(N'Borboletinha',N'Soco na Cara',N'Dançante'),
(N'Borboletinha',N'Favela Vive',N'Profundo'),
(N'Borboletinha',N'Eu Sou Mulher',N'Alegre'),
(N'Borboletinha',N'Bateu Vontade',N'Dançante'),
(N'Borboletinha',N'Tô Bem',N'Alegre'),
(N'Borboletinha',N'Poderosa',N'Alegre'),
(N'Borboletinha',N'Não Me Domina',N'Dançante'),
(N'Borboletinha',N'Gata de Niterói',N'Alegre'),
(N'Borboletinha',N'Festa na Laje',N'Dançante'),
(N'Bandida',N'Delação Premiada',N'Profundo'),
(N'Bandida',N'100% Feminista (feat. Karol Conká)',N'Alegre'),
(N'Bandida',N'Levanta Mina',N'Alegre'),
(N'Bandida',N'Não Foi Cabral',N'Profundo'),
(N'Bandida',N'Mariana',N'Profundo'),
(N'Bandida',N'Descontrolada',N'Dançante'),
(N'Bandida',N'Jorginho Me Empresta a 12',N'Dançante'),
(N'Bandida',N'Minha Vó Tá Maluca',N'Alegre'),
(N'Bandida',N'Bateu Uma Onda Forte',N'Dançante'),
(N'Bandida',N'Candyman',N'Dançante'),
(N'Bandida',N'Tô Usando Crack',N'Profundo'),
(N'Bandida',N'Air Condicionado',N'Alegre'),
(N'MC Carol (EP)',N'Minha Vó Tá Maluca',N'Alegre'),
(N'MC Carol (EP)',N'Jorginho Me Empresta a 12',N'Dançante'),
(N'MC Carol (EP)',N'Bateu Uma Onda Forte',N'Dançante'),
(N'MC Carol (EP)',N'Liga pro Samu',N'Dançante'),
(N'MC Carol (EP)',N'Tô Usando Crack',N'Profundo');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'Funk';
IF @GenreId IS NULL THROW 50002, 'Gênero Funk não encontrado no banco.', 1;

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


GO


-- >>> my-chemical-romance-import.sql

-- Importação dos álbuns de My Chemical Romance para o ViSahDB.
-- Cria o gênero Rock caso ainda não exista.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'My Chemical Romance');
IF @ArtistId IS NULL THROW 50001, 'Artista My Chemical Romance não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Danger Days: The True Lives of the Fabulous Killjoys', '20101122'),
(N'The Black Parade', '20061023'),
(N'Three Cheers for Sweet Revenge', '20040608');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Look Alive, Sunshine',N'Relax'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Na Na Na (Na Na Na Na Na Na Na Na Na)',N'Dançante'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Bulletproof Heart',N'Dançante'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'SING',N'Dançante'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Planetary (GO!)',N'Dançante'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'The Only Hope for Me Is You',N'Profundo'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Jet-Star and the Kobra Kid / Traffic Report',N'Relax'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Party Poison',N'Dançante'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Save Yourself, I''ll Hold Them Back',N'Dançante'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'S/C/A/R/E/C/R/O/W',N'Profundo'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Summertime',N'Relax'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'DESTROYA',N'Dançante'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'The Kids from Yesterday',N'Profundo'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Goodnite, Dr. Death',N'Profundo'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Vampire Money',N'Dançante'),
(N'The Black Parade',N'The End.',N'Profundo'),
(N'The Black Parade',N'Dead!',N'Dançante'),
(N'The Black Parade',N'This Is How I Disappear',N'Profundo'),
(N'The Black Parade',N'The Sharpest Lives',N'Dançante'),
(N'The Black Parade',N'Welcome to the Black Parade',N'Profundo'),
(N'The Black Parade',N'I Don''t Love You',N'Triste'),
(N'The Black Parade',N'House of Wolves',N'Dançante'),
(N'The Black Parade',N'Cancer',N'Triste'),
(N'The Black Parade',N'Mama',N'Dançante'),
(N'The Black Parade',N'Sleep',N'Triste'),
(N'The Black Parade',N'Teenagers',N'Dançante'),
(N'The Black Parade',N'Disenchanted',N'Triste'),
(N'The Black Parade',N'Famous Last Words',N'Alegre'),
(N'The Black Parade',N'Blood (Hidden Track)',N'Profundo'),
(N'Three Cheers for Sweet Revenge',N'Helena',N'Profundo'),
(N'Three Cheers for Sweet Revenge',N'Give ''Em Hell, Kid',N'Dançante'),
(N'Three Cheers for Sweet Revenge',N'To the End',N'Dançante'),
(N'Three Cheers for Sweet Revenge',N'You Know What They Do to Guys Like Us in Prison',N'Dançante'),
(N'Three Cheers for Sweet Revenge',N'I''m Not Okay (I Promise)',N'Alegre'),
(N'Three Cheers for Sweet Revenge',N'The Ghost of You',N'Triste'),
(N'Three Cheers for Sweet Revenge',N'The Jetset Life Is Gonna Kill You',N'Dançante'),
(N'Three Cheers for Sweet Revenge',N'Interlude',N'Relax'),
(N'Three Cheers for Sweet Revenge',N'Thank You for the Venom',N'Dançante'),
(N'Three Cheers for Sweet Revenge',N'Hang ''Em High',N'Dançante'),
(N'Three Cheers for Sweet Revenge',N'It''s Not a Fashion Statement, It''s a Deathwish',N'Triste'),
(N'Three Cheers for Sweet Revenge',N'Cemetery Drive',N'Triste'),
(N'Three Cheers for Sweet Revenge',N'I Never Told You What I Do for a Living',N'Profundo');

DECLARE @RockId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @RockId = Id FROM dbo.Genres WHERE Name = N'Rock';
IF @RockId IS NULL
BEGIN
    INSERT INTO dbo.Genres (Name) VALUES (N'Rock');
    SET @RockId = CONVERT(int, SCOPE_IDENTITY());
END;

INSERT INTO @Moods (Name, Id)
SELECT Name, Id FROM dbo.Moods WHERE Name IN (N'Alegre', N'Relax', N'Profundo', N'Triste', N'Dançante');
IF (SELECT COUNT(*) FROM @Moods) <> 5 THROW 50002, 'Falta um ou mais moods necessários no banco.', 1;

INSERT INTO dbo.Albums (Title, ArtistId, ReleaseDate, CoverUrl, CoverPublicId)
SELECT a.Title, @ArtistId, a.ReleaseDate, NULL, NULL
FROM @Albums a
WHERE NOT EXISTS (SELECT 1 FROM dbo.Albums x WHERE x.ArtistId=@ArtistId AND x.Title=a.Title);

INSERT INTO dbo.Tracks (Title, ArtistId, AlbumId, GenreId, MoodId, DurationSeconds, AudioUrl, AudioPublicId, CoverUrl, CoverPublicId, CreatedAt, PlayCount)
SELECT t.Title, @ArtistId, a.Id, @RockId, m.Id, 180, NULL, NULL, NULL, NULL, SYSUTCDATETIME(), 0
FROM @Tracks t
JOIN dbo.Albums a ON a.ArtistId=@ArtistId AND a.Title=t.AlbumTitle
JOIN @Moods m ON m.Name=t.MoodName
WHERE NOT EXISTS (SELECT 1 FROM dbo.Tracks x WHERE x.ArtistId=@ArtistId AND x.AlbumId=a.Id AND x.Title=t.Title);
COMMIT TRANSACTION;

SELECT a.Title AS Album, COUNT(t.Id) AS Faixas, a.CoverUrl AS Capa,
       COUNT(DISTINCT t.GenreId) AS Generos,
       MAX(CASE WHEN t.AudioUrl IS NOT NULL THEN 1 ELSE 0 END) AS TemAudio
FROM dbo.Albums a LEFT JOIN dbo.Tracks t ON t.AlbumId=a.Id
WHERE a.ArtistId=@ArtistId AND a.Title IN (SELECT Title FROM @Albums)
GROUP BY a.Title, a.CoverUrl
ORDER BY a.Title;


GO


-- >>> nct127-import.sql

-- Importa os álbuns do NCT 127 no catálogo do ViSah.
-- As capas e os arquivos de áudio ficam em branco para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name IN (N'NCT 127', N'NCT127', N'NCT'));
IF @ArtistId IS NULL THROW 50001, 'Artista NCT 127 não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'WALK', '20240715'),
(N'Fact Check', '20231006'),
(N'2 Baddies', '20220916');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'WALK',N'Intro: Wall to Wall',N'Profundo'),
(N'WALK',N'Walk',N'Dançante'),
(N'WALK',N'No Clue',N'Alegre'),
(N'WALK',N'Orange Seoul',N'Alegre'),
(N'WALK',N'Pricey',N'Dançante'),
(N'WALK',N'Time Capsule',N'Relax'),
(N'WALK',N'Can''t Help Myself',N'Dançante'),
(N'WALK',N'Rain Drop',N'Relax'),
(N'WALK',N'Gas',N'Dançante'),
(N'WALK',N'Suddenly',N'Profundo'),
(N'WALK',N'Meaning of Love',N'Profundo'),
(N'Fact Check',N'Fact Check',N'Dançante'),
(N'Fact Check',N'Space',N'Relax'),
(N'Fact Check',N'Parade',N'Dançante'),
(N'Fact Check',N'Angel Eyes',N'Profundo'),
(N'Fact Check',N'Yacht',N'Relax'),
(N'Fact Check',N'Je Ne Sais Quoi',N'Dançante'),
(N'Fact Check',N'Love Is a Beauty',N'Profundo'),
(N'Fact Check',N'Misty',N'Relax'),
(N'Fact Check',N'Real Life',N'Alegre'),
(N'2 Baddies',N'Faster',N'Dançante'),
(N'2 Baddies',N'2 Baddies',N'Dançante'),
(N'2 Baddies',N'Time Lapse',N'Profundo'),
(N'2 Baddies',N'Crash Landing',N'Dançante'),
(N'2 Baddies',N'Designer',N'Dançante'),
(N'2 Baddies',N'Gold Dust',N'Relax'),
(N'2 Baddies',N'Black Clouds',N'Profundo'),
(N'2 Baddies',N'Playback',N'Alegre'),
(N'2 Baddies',N'Tasty',N'Dançante'),
(N'2 Baddies',N'Vitamin',N'Alegre'),
(N'2 Baddies',N'LOL (Laugh-Out-Loud)',N'Alegre'),
(N'2 Baddies',N'1, 2, 7 (Time Stops)',N'Alegre');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'Pop';
IF @GenreId IS NULL THROW 50002, 'Gênero Pop não encontrado no banco.', 1;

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

SELECT a.Title AS Album, COUNT(t.Id) AS Faixas, a.CoverUrl AS Capa,
       COUNT(DISTINCT t.GenreId) AS Generos,
       MAX(CASE WHEN t.AudioUrl IS NOT NULL THEN 1 ELSE 0 END) AS TemAudio
FROM dbo.Albums a LEFT JOIN dbo.Tracks t ON t.AlbumId=a.Id
WHERE a.ArtistId=@ArtistId AND a.Title IN (SELECT Title FROM @Albums)
GROUP BY a.Title, a.CoverUrl
ORDER BY a.Title;


GO


-- >>> nirvana-import.sql

-- Importa os álbuns do Nirvana no catálogo do ViSah.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Nirvana');
IF @ArtistId IS NULL THROW 50001, 'Artista Nirvana não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'In Utero', '19930921'),
(N'Nevermind', '19910924'),
(N'Bleach', '19890615');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'In Utero',N'Serve the Servants',N'Dançante'),
(N'In Utero',N'Scentless Apprentice',N'Dançante'),
(N'In Utero',N'Heart-Shaped Box',N'Profundo'),
(N'In Utero',N'Rape Me',N'Dançante'),
(N'In Utero',N'Frances Farmer Will Have Her Revenge on Seattle',N'Profundo'),
(N'In Utero',N'Dumb',N'Triste'),
(N'In Utero',N'Very Ape',N'Dançante'),
(N'In Utero',N'Milk It',N'Profundo'),
(N'In Utero',N'Pennyroyal Tea',N'Triste'),
(N'In Utero',N'Radio Friendly Unit Shifter',N'Dançante'),
(N'In Utero',N'tourette''s',N'Dançante'),
(N'In Utero',N'All Apologies',N'Triste'),
(N'Nevermind',N'Smells Like Teen Spirit',N'Dançante'),
(N'Nevermind',N'In Bloom',N'Dançante'),
(N'Nevermind',N'Come as You Are',N'Relax'),
(N'Nevermind',N'Breed',N'Dançante'),
(N'Nevermind',N'Lithium',N'Dançante'),
(N'Nevermind',N'Polly',N'Profundo'),
(N'Nevermind',N'Territorial Pissings',N'Dançante'),
(N'Nevermind',N'Drain You',N'Dançante'),
(N'Nevermind',N'Lounge Act',N'Dançante'),
(N'Nevermind',N'Stay Away',N'Dançante'),
(N'Nevermind',N'On a Plain',N'Profundo'),
(N'Nevermind',N'Something in the Way',N'Triste'),
(N'Bleach',N'Blew',N'Dançante'),
(N'Bleach',N'Floyd the Barber',N'Dançante'),
(N'Bleach',N'About a Girl',N'Alegre'),
(N'Bleach',N'School',N'Dançante'),
(N'Bleach',N'Love Buzz',N'Dançante'),
(N'Bleach',N'Paper Cuts',N'Profundo'),
(N'Bleach',N'Negative Creep',N'Dançante'),
(N'Bleach',N'Scoff',N'Dançante'),
(N'Bleach',N'Swap Meet',N'Dançante'),
(N'Bleach',N'Mr. Moustache',N'Dançante'),
(N'Bleach',N'Sifting',N'Profundo');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'Rock';
IF @GenreId IS NULL THROW 50002, 'Gênero Rock não encontrado no banco.', 1;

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


GO


-- >>> pabllo-vittar-import.sql

-- Importa os álbuns de Pabllo Vittar no catálogo do ViSah.
-- Cria o artista e o gênero Forró caso ainda não existam.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int;
DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Batidão Tropical Vol. 2', '20240409'),
(N'Noitada', '20230208'),
(N'Batidão Tropical', '20210624');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreName nvarchar(80), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Batidão Tropical Vol. 2',N'Pra Te Esquecer',N'Forró',N'Triste'),
(N'Batidão Tropical Vol. 2',N'Idiota',N'Forró',N'Triste'),
(N'Batidão Tropical Vol. 2',N'Pede Pra Eu Ficar (Listen To Your Heart)',N'Pop',N'Profundo'),
(N'Batidão Tropical Vol. 2',N'Rubi (feat. Will Love)',N'Pop',N'Dançante'),
(N'Batidão Tropical Vol. 2',N'São Amores',N'Forró',N'Alegre'),
(N'Batidão Tropical Vol. 2',N'Me Usa',N'Forró',N'Dançante'),
(N'Batidão Tropical Vol. 2',N'Não Vou Te Deixar (I Will Never Let You Go) (feat. Gaby Amarantos)',N'Forró',N'Profundo'),
(N'Batidão Tropical Vol. 2',N'Falta Coragem (feat. Taty Girl)',N'Forró',N'Triste'),
(N'Batidão Tropical Vol. 2',N'Set Me Free',N'Pop',N'Dançante'),
(N'Batidão Tropical Vol. 2',N'Nas Ondas do Rádio',N'Forró',N'Alegre'),
(N'Batidão Tropical Vol. 2',N'Ai Ai Ai Mega Príncipe',N'Forró',N'Dançante'),
(N'Batidão Tropical Vol. 2',N'Não Desligue o Telefone (feat. Maderito)',N'Forró',N'Profundo'),
(N'Batidão Tropical Vol. 2',N'Planeta de Cores (feat. Forró Real & Mara Pavanelly)',N'Forró',N'Alegre'),
(N'Batidão Tropical Vol. 2',N'Hoje à Noite (Alone) (feat. Nattan)',N'Pop',N'Profundo'),
(N'Noitada',N'Noitada Intro',N'Pop',N'Dançante'),
(N'Noitada',N'Ameianoite (with Gloria Groove)',N'Pop',N'Dançante'),
(N'Noitada',N'Descontrolada (with MC Carol)',N'Funk',N'Dançante'),
(N'Noitada',N'Calma Amiga Interlude (with Anitta & DJ Ramemes)',N'Pop',N'Dançante'),
(N'Noitada',N'Balinha de Coração (with Anitta)',N'Pop',N'Dançante'),
(N'Noitada',N'Cadeado',N'Pop',N'Profundo'),
(N'Noitada',N'Derretida',N'Pop',N'Profundo'),
(N'Noitada',N'Penetra (with O Kannalha)',N'Funk',N'Dançante'),
(N'Noitada',N'Apetitosa (with MC Tchelinho & DJ Tonias)',N'Funk',N'Dançante'),
(N'Noitada',N'Culpa do Cupido',N'Pop',N'Profundo'),
(N'Noitada',N'After',N'Pop',N'Dançante'),
(N'Batidão Tropical',N'Ama Sofre Chora',N'Pop',N'Dançante'),
(N'Batidão Tropical',N'Triste com T',N'Pop',N'Triste'),
(N'Batidão Tropical',N'A Lua',N'Forró',N'Profundo'),
(N'Batidão Tropical',N'Ânsia',N'Pop',N'Profundo'),
(N'Batidão Tropical',N'Apaixonada',N'Forró',N'Profundo'),
(N'Batidão Tropical',N'Ultra Som',N'Forró',N'Dançante'),
(N'Batidão Tropical',N'Zap Zum',N'Forró',N'Dançante'),
(N'Batidão Tropical',N'Louca',N'Forró',N'Dançante'),
(N'Batidão Tropical',N'Bang Bang',N'Forró',N'Dançante');

DECLARE @Genres TABLE (Name nvarchar(80), Id int);
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @ArtistId=Id FROM dbo.Artists WHERE Name IN (N'Pabllo Vittar', N'Pablo Vittar');
IF @ArtistId IS NULL
BEGIN
    INSERT INTO dbo.Artists (Name, Biography, PhotoUrl, PlayCount)
    VALUES (N'Pabllo Vittar', NULL, NULL, 0);
    SET @ArtistId=CONVERT(int, SCOPE_IDENTITY());
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Genres WHERE Name=N'Forró')
    INSERT INTO dbo.Genres (Name) VALUES (N'Forró');

INSERT INTO @Genres (Name,Id)
SELECT Name,Id FROM dbo.Genres WHERE Name IN (N'Pop',N'Funk',N'Forró');
IF (SELECT COUNT(*) FROM @Genres) <> 3 THROW 50002, 'Falta um ou mais gêneros necessários no banco.', 1;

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


GO


-- >>> pinkpantheress-import.sql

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


GO


-- >>> queen-import.sql

-- Importa os álbuns do Queen no catálogo do ViSah.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Queen');
IF @ArtistId IS NULL THROW 50001, 'Artista Queen não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Innuendo', '19910204'),
(N'The Game', '19800630'),
(N'A Night at the Opera', '19751121');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Innuendo',N'Innuendo',N'Profundo'),
(N'Innuendo',N'I''m Going Slightly Mad',N'Alegre'),
(N'Innuendo',N'Headlong',N'Dançante'),
(N'Innuendo',N'I Can''t Live With You',N'Dançante'),
(N'Innuendo',N'Don''t Try So Hard',N'Relax'),
(N'Innuendo',N'Ride the Wild Wind',N'Dançante'),
(N'Innuendo',N'All God''s People',N'Alegre'),
(N'Innuendo',N'These Are the Days of Our Lives',N'Triste'),
(N'Innuendo',N'Delilah',N'Alegre'),
(N'Innuendo',N'The Hitman',N'Dançante'),
(N'Innuendo',N'Bijou',N'Relax'),
(N'Innuendo',N'The Show Must Go On',N'Profundo'),
(N'The Game',N'Play the Game',N'Alegre'),
(N'The Game',N'Dragon Attack',N'Dançante'),
(N'The Game',N'Another One Bites the Dust',N'Dançante'),
(N'The Game',N'Need Your Loving Tonight',N'Alegre'),
(N'The Game',N'Crazy Little Thing Called Love',N'Alegre'),
(N'The Game',N'Rock It (Prime Jive)',N'Dançante'),
(N'The Game',N'Don''t Try Suicide',N'Alegre'),
(N'The Game',N'Sail Away Sweet Sister',N'Triste'),
(N'The Game',N'Coming Soon',N'Alegre'),
(N'The Game',N'Save Me',N'Triste'),
(N'A Night at the Opera',N'Death on Two Legs (Dedicated to...)',N'Profundo'),
(N'A Night at the Opera',N'Lazing on a Sunday Afternoon',N'Alegre'),
(N'A Night at the Opera',N'I''m in Love with My Car',N'Dançante'),
(N'A Night at the Opera',N'You''re My Best Friend',N'Alegre'),
(N'A Night at the Opera',N'''39',N'Profundo'),
(N'A Night at the Opera',N'Sweet Lady',N'Dançante'),
(N'A Night at the Opera',N'Seaside Rendezvous',N'Alegre'),
(N'A Night at the Opera',N'The Prophet''s Song',N'Profundo'),
(N'A Night at the Opera',N'Love of My Life',N'Triste'),
(N'A Night at the Opera',N'Good Company',N'Alegre'),
(N'A Night at the Opera',N'Bohemian Rhapsody',N'Profundo'),
(N'A Night at the Opera',N'God Save the Queen',N'Profundo');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'Rock';
IF @GenreId IS NULL THROW 50002, 'Gênero Rock não encontrado no banco.', 1;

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

SELECT a.Title AS Album, COUNT(t.Id) AS Faixas, a.CoverUrl AS Capa,
       COUNT(DISTINCT t.GenreId) AS Generos,
       MAX(CASE WHEN t.AudioUrl IS NOT NULL THEN 1 ELSE 0 END) AS TemAudio
FROM dbo.Albums a LEFT JOIN dbo.Tracks t ON t.AlbumId=a.Id
WHERE a.ArtistId=@ArtistId AND a.Title IN (SELECT Title FROM @Albums)
GROUP BY a.Title, a.CoverUrl
ORDER BY a.Title;


GO


-- >>> rosalia-import.sql

-- Importa os álbuns da Rosalía no catálogo do ViSah.
-- Cria o gênero Flamenco caso ainda não exista.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name IN (N'Rosalía', N'Rosalia'));
IF @ArtistId IS NULL THROW 50001, 'Artista Rosalía não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'LUX', '20251107'),
(N'MOTOMAMI', '20220318'),
(N'El Mal Querer', '20181102');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreName nvarchar(80), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'LUX',N'Sexo, Violencia y Llantas',N'Pop',N'Dançante'),
(N'LUX',N'Reliquia',N'Pop',N'Profundo'),
(N'LUX',N'Divinize',N'Pop',N'Profundo'),
(N'LUX',N'Porcelana',N'Pop',N'Relax'),
(N'LUX',N'Mio Cristo Piange Diamanti',N'Pop',N'Profundo'),
(N'LUX',N'Berghain (feat. Björk & Yves Tumor)',N'Pop',N'Profundo'),
(N'LUX',N'La Perla (feat. Yahritza y Su Esencia)',N'Pop',N'Profundo'),
(N'LUX',N'Mundo Nuevo',N'Flamenco',N'Alegre'),
(N'LUX',N'De Madrugá',N'Flamenco',N'Profundo'),
(N'LUX',N'Dios Es Un Stalker',N'Pop',N'Dançante'),
(N'LUX',N'La Yugular',N'Flamenco',N'Profundo'),
(N'LUX',N'Sauvignon Blanc',N'Pop',N'Relax'),
(N'LUX',N'La Rumba Del Perdón (feat. Estrella Morente & Silvia Pérez Cruz)',N'Flamenco',N'Alegre'),
(N'LUX',N'Memória (feat. Carminho)',N'Flamenco',N'Relax'),
(N'LUX',N'Magnolias',N'Flamenco',N'Profundo'),
(N'MOTOMAMI',N'SAOKO',N'Rap',N'Dançante'),
(N'MOTOMAMI',N'CANDY',N'Pop',N'Relax'),
(N'MOTOMAMI',N'LA FAMA (with The Weeknd)',N'Pop',N'Dançante'),
(N'MOTOMAMI',N'BULERÍAS',N'Flamenco',N'Dançante'),
(N'MOTOMAMI',N'CHICKEN TERIYAKI',N'Rap',N'Dançante'),
(N'MOTOMAMI',N'HENTAI',N'Pop',N'Profundo'),
(N'MOTOMAMI',N'BIZCOCHITO',N'Rap',N'Dançante'),
(N'MOTOMAMI',N'G3 N15',N'Pop',N'Profundo'),
(N'MOTOMAMI',N'MOTOMAMI',N'Pop',N'Dançante'),
(N'MOTOMAMI',N'DIABLO',N'Pop',N'Dançante'),
(N'MOTOMAMI',N'DELIRIO DE GRANDEZA',N'Pop',N'Triste'),
(N'MOTOMAMI',N'CUUUUuuuuuute',N'Pop',N'Dançante'),
(N'MOTOMAMI',N'COMO UN G',N'Pop',N'Profundo'),
(N'MOTOMAMI',N'Abcdefg',N'Pop',N'Alegre'),
(N'MOTOMAMI',N'LA COMBI VERSACE (feat. Tokischa)',N'Rap',N'Dançante'),
(N'MOTOMAMI',N'SAKURA',N'Flamenco',N'Profundo'),
(N'El Mal Querer',N'Malamente (Cap.1: Augurio)',N'Flamenco',N'Dançante'),
(N'El Mal Querer',N'Que No Salga la Luna (Cap.2: Boda)',N'Flamenco',N'Dançante'),
(N'El Mal Querer',N'Pienso en tu Mirá (Cap.3: Celos)',N'Flamenco',N'Profundo'),
(N'El Mal Querer',N'De Aquí No Sales (Cap.4: Disputa)',N'Flamenco',N'Dançante'),
(N'El Mal Querer',N'Reniego (Cap.5: Lamento)',N'Flamenco',N'Triste'),
(N'El Mal Querer',N'Preso (Cap.6: Clausura)',N'Flamenco',N'Profundo'),
(N'El Mal Querer',N'Bagdad (Cap.7: Liturgia)',N'Flamenco',N'Triste'),
(N'El Mal Querer',N'Di Mi Nombre (Cap.8: Éxtasis)',N'Flamenco',N'Dançante'),
(N'El Mal Querer',N'Nana (Cap.9: Concepción)',N'Flamenco',N'Relax'),
(N'El Mal Querer',N'Maldición (Cap.10: Cordura)',N'Flamenco',N'Profundo'),
(N'El Mal Querer',N'A Ningún Hombre (Cap.11: Poder)',N'Flamenco',N'Alegre');

DECLARE @Moods TABLE (Name nvarchar(80), Id int);
DECLARE @Genres TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
IF NOT EXISTS (SELECT 1 FROM dbo.Genres WHERE Name=N'Flamenco')
    INSERT INTO dbo.Genres (Name) VALUES (N'Flamenco');

INSERT INTO @Genres (Name, Id)
SELECT Name, Id FROM dbo.Genres WHERE Name IN (N'Pop', N'Rap', N'Flamenco');
IF (SELECT COUNT(*) FROM @Genres) <> 3 THROW 50002, 'Falta um ou mais gêneros necessários no banco.', 1;

INSERT INTO @Moods (Name, Id)
SELECT Name, Id FROM dbo.Moods
WHERE Name IN (N'Alegre', N'Relax', N'Profundo', N'Dançante', N'Triste');
IF (SELECT COUNT(*) FROM @Moods) <> 5 THROW 50003, 'Falta um ou mais moods necessários no banco.', 1;

INSERT INTO dbo.Albums (Title, ArtistId, ReleaseDate, CoverUrl, CoverPublicId)
SELECT a.Title, @ArtistId, a.ReleaseDate, NULL, NULL
FROM @Albums a
WHERE NOT EXISTS (SELECT 1 FROM dbo.Albums x WHERE x.ArtistId=@ArtistId AND x.Title=a.Title);

INSERT INTO dbo.Tracks (Title, ArtistId, AlbumId, GenreId, MoodId, DurationSeconds, AudioUrl, AudioPublicId, CoverUrl, CoverPublicId, CreatedAt, PlayCount)
SELECT t.Title, @ArtistId, a.Id, g.Id, m.Id, 180, NULL, NULL, NULL, NULL, SYSUTCDATETIME(), 0
FROM @Tracks t
JOIN dbo.Albums a ON a.ArtistId=@ArtistId AND a.Title=t.AlbumTitle
JOIN @Genres g ON g.Name=t.GenreName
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


GO


-- >>> stray-kids-import.sql

-- Importa os álbuns do Stray Kids no catálogo do ViSah.
-- Cria o artista e o gênero K-pop caso ainda não existam.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int;
DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'SUIATSU', '20261125'),
(N'THIS & THAT', '20260807'),
(N'KARMA', '20250822');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreName nvarchar(80), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'SUIATSU',N'SUIATSU',N'K-pop',N'Dançante'),
(N'SUIATSU',N'TEMPLE',N'Rap',N'Dançante'),
(N'SUIATSU',N'Lonely Night',N'Pop',N'Triste'),
(N'SUIATSU',N'LAST TAKE',N'Pop',N'Profundo'),
(N'SUIATSU',N'Christmas Love (Party Version)',N'Pop',N'Alegre'),
(N'SUIATSU',N'SUIATSU (Deep Version)',N'K-pop',N'Profundo'),
(N'SUIATSU',N'SUIATSU (Boost Version)',N'K-pop',N'Dançante'),
(N'THIS & THAT',N'RUN IT',N'Rap',N'Dançante'),
(N'THIS & THAT',N'This & That',N'K-pop',N'Dançante'),
(N'THIS & THAT',N'After You',N'R&B',N'Profundo'),
(N'THIS & THAT',N'FARMING',N'K-pop',N'Dançante'),
(N'THIS & THAT',N'I Do',N'Pop',N'Profundo'),
(N'THIS & THAT',N'Way Out',N'R&B',N'Triste'),
(N'THIS & THAT',N'Back Then',N'Pop',N'Profundo'),
(N'THIS & THAT',N'This & That (Festival Version)',N'K-pop',N'Dançante'),
(N'KARMA',N'BLEEP',N'Rap',N'Dançante'),
(N'KARMA',N'CEREMONY',N'K-pop',N'Dançante'),
(N'KARMA',N'CREED',N'K-pop',N'Profundo'),
(N'KARMA',N'MESS',N'Rap',N'Dançante'),
(N'KARMA',N'In My Head',N'K-pop',N'Dançante'),
(N'KARMA',N'Half Time',N'Pop',N'Relax'),
(N'KARMA',N'Phoenix',N'K-pop',N'Alegre'),
(N'KARMA',N'Ghost',N'Pop',N'Profundo'),
(N'KARMA',N'0801',N'Pop',N'Profundo'),
(N'KARMA',N'CEREMONY (Festival Version)',N'K-pop',N'Dançante'),
(N'KARMA',N'CEREMONY (English Version)',N'K-pop',N'Dançante');

DECLARE @Genres TABLE (Name nvarchar(80), Id int);
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @ArtistId=Id FROM dbo.Artists WHERE Name=N'Stray Kids';
IF @ArtistId IS NULL
BEGIN
    INSERT INTO dbo.Artists (Name,Biography,PhotoUrl,PlayCount)
    VALUES (N'Stray Kids',NULL,NULL,0);
    SET @ArtistId=CONVERT(int,SCOPE_IDENTITY());
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Genres WHERE Name=N'K-pop')
    INSERT INTO dbo.Genres (Name) VALUES (N'K-pop');

INSERT INTO @Genres (Name,Id)
SELECT Name,Id FROM dbo.Genres WHERE Name IN (N'K-pop',N'Pop',N'Rap',N'R&B');
IF (SELECT COUNT(*) FROM @Genres) <> 4 THROW 50002, 'Falta um ou mais gêneros necessários no banco.', 1;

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


GO


-- >>> sza-import.sql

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


GO


-- >>> tasha-tracie-import.sql

-- Importação dos EPs oficiais de Tasha & Tracie para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Tasha & Tracie');
IF @ArtistId IS NULL THROW 50001, 'Artista Tasha & Tracie não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Yin Yang (EP)', '20230608'),
(N'Diretoria (EP)', '20210819'),
(N'Rouff (EP)', '20191020');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'Yin Yang (EP)',N'DRAKE DA CAPITAL',3,4),(N'Yin Yang (EP)',N'DESCE LICOR',5,6),
(N'Yin Yang (EP)',N'FECHAMENTO',4,4),(N'Yin Yang (EP)',N'TOM SOBRE TOM',3,4),
(N'Yin Yang (EP)',N'FORTAL',4,3),(N'Yin Yang (EP)',N'DIA DE BAILE',5,6),
(N'Diretoria (EP)',N'Wanna Be''s (intro)',3,4),(N'Diretoria (EP)',N'Rouff',3,6),
(N'Diretoria (EP)',N'Amarrou (feat. Veigh)',3,6),(N'Diretoria (EP)',N'Cheat Code (feat. Vinex)',3,6),
(N'Diretoria (EP)',N'Lui Lui (feat. Febem & ONNiKA)',3,6),(N'Diretoria (EP)',N'SUV (feat. Yunk Vino)',5,6),
(N'Diretoria (EP)',N'Diretoria',3,6),
(N'Rouff (EP)',N'Flo Jo',3,6),(N'Rouff (EP)',N'As Mais Braba',3,6),
(N'Rouff (EP)',N'Yvonne Fair',3,6),(N'Rouff (EP)',N'E.d.b.b',3,6),
(N'Rouff (EP)',N'Cachorraz Kamikaze',5,6);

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


GO


-- >>> thiaguinho-import.sql

-- Importa os álbuns do Thiaguinho no catálogo do ViSah.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
-- Quando só o ano foi informado, ReleaseDate fica NULL para não inventar dia/mês.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Thiaguinho');
IF @ArtistId IS NULL THROW 50001, 'Artista Thiaguinho não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date NULL);
INSERT INTO @Albums VALUES
(N'Sorte (Ao Vivo)', '20240830'),
(N'Tardezinha Pela Vida Inteira (Ao Vivo)', NULL),
(N'Infinito (Ao Vivo)', NULL);

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Sorte (Ao Vivo)',N'Sorte',N'Alegre'),
(N'Sorte (Ao Vivo)',N'Vem Pro Meu Lounge',N'Dançante'),
(N'Sorte (Ao Vivo)',N'Em Busca da Minha Sorte',N'Alegre'),
(N'Sorte (Ao Vivo)',N'Deixa Tudo Como Tá',N'Profundo'),
(N'Sorte (Ao Vivo)',N'Vou Voltar Pro Rolé',N'Dançante'),
(N'Sorte (Ao Vivo)',N'Agora Perdeu',N'Triste'),
(N'Sorte (Ao Vivo)',N'Falta Você',N'Triste'),
(N'Sorte (Ao Vivo)',N'Delírio',N'Profundo'),
(N'Sorte (Ao Vivo)',N'Melhor Eu Ir',N'Triste'),
(N'Sorte (Ao Vivo)',N'Não Pare',N'Alegre'),
(N'Sorte (Ao Vivo)',N'Me Faz Feliz',N'Alegre'),
(N'Sorte (Ao Vivo)',N'Pra Gente Se Amar',N'Alegre'),
(N'Tardezinha Pela Vida Inteira (Ao Vivo)',N'Livre Pra Voar',N'Alegre'),
(N'Tardezinha Pela Vida Inteira (Ao Vivo)',N'Deixa Acontecer',N'Profundo'),
(N'Tardezinha Pela Vida Inteira (Ao Vivo)',N'Pé na Areia',N'Alegre'),
(N'Tardezinha Pela Vida Inteira (Ao Vivo)',N'Cheia de Manias',N'Dançante'),
(N'Tardezinha Pela Vida Inteira (Ao Vivo)',N'Inaraí',N'Alegre'),
(N'Tardezinha Pela Vida Inteira (Ao Vivo)',N'Gamei',N'Alegre'),
(N'Tardezinha Pela Vida Inteira (Ao Vivo)',N'A Amizade',N'Profundo'),
(N'Tardezinha Pela Vida Inteira (Ao Vivo)',N'Temporal',N'Triste'),
(N'Tardezinha Pela Vida Inteira (Ao Vivo)',N'Coração Radiante',N'Alegre'),
(N'Tardezinha Pela Vida Inteira (Ao Vivo)',N'Telegrama',N'Alegre'),
(N'Tardezinha Pela Vida Inteira (Ao Vivo)',N'Marrom Bombom',N'Alegre'),
(N'Tardezinha Pela Vida Inteira (Ao Vivo)',N'Me Apaixonei Pela Pessoa Errada',N'Triste'),
(N'Infinito (Ao Vivo)',N'Era Uma Vez',N'Profundo'),
(N'Infinito (Ao Vivo)',N'Deixa Tudo Como Tá',N'Profundo'),
(N'Infinito (Ao Vivo)',N'Ponto Fraco',N'Profundo'),
(N'Infinito (Ao Vivo)',N'Ousadia & Alegria',N'Alegre'),
(N'Infinito (Ao Vivo)',N'Buquê de Flores',N'Alegre'),
(N'Infinito (Ao Vivo)',N'Sou o Cara Pra Você',N'Alegre'),
(N'Infinito (Ao Vivo)',N'Ainda Bem',N'Alegre'),
(N'Infinito (Ao Vivo)',N'Caraca, Muleke!',N'Alegre'),
(N'Infinito (Ao Vivo)',N'Vamo Que Vamo',N'Dançante'),
(N'Infinito (Ao Vivo)',N'Energia Surreal',N'Alegre'),
(N'Infinito (Ao Vivo)',N'A Fila Anda',N'Alegre'),
(N'Infinito (Ao Vivo)',N'Desencana',N'Alegre');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'Pagode';
IF @GenreId IS NULL
BEGIN
    INSERT INTO dbo.Genres (Name) VALUES (N'Pagode');
    SET @GenreId = CONVERT(int, SCOPE_IDENTITY());
END;

INSERT INTO @Moods (Name, Id)
SELECT Name, Id FROM dbo.Moods
WHERE Name IN (N'Alegre', N'Relax', N'Profundo', N'Dançante', N'Triste');
IF (SELECT COUNT(*) FROM @Moods) <> 5 THROW 50002, 'Falta um ou mais moods necessários no banco.', 1;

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


GO


-- >>> tim-bernardes-import.sql

-- Importação de Tim Bernardes para o ViSahDB.
-- Raro (Ao Vivo) segue a lista enviada pelo usuário; capas e áudios vazios.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Tim Bernardes');
IF @ArtistId IS NULL THROW 50001, 'Artista Tim Bernardes não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Raro (Ao Vivo)', '20230915'),
(N'Mil Coisas Invisíveis', '20220614'),
(N'Recomeçar', '20170927');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'Raro (Ao Vivo)',N'Nascer, Viver, Morrer (Ao Vivo)',1,4),(N'Raro (Ao Vivo)',N'BB (Garupa de Moto Amarela) (Ao Vivo)',1,2),
(N'Raro (Ao Vivo)',N'Fases (Ao Vivo)',1,3),(N'Raro (Ao Vivo)',N'Mistificar (Ao Vivo)',1,4),
(N'Raro (Ao Vivo)',N'Meus 26 (Ao Vivo)',1,4),(N'Raro (Ao Vivo)',N'Olha (Ao Vivo)',1,3),
(N'Raro (Ao Vivo)',N'Última Vez (Ao Vivo)',1,5),(N'Raro (Ao Vivo)',N'Realmente Lindo (Ao Vivo)',1,2),
(N'Raro (Ao Vivo)',N'Tanto Faz (Ao Vivo)',1,3),(N'Raro (Ao Vivo)',N'A Balada de Tim Bernardes (Ao Vivo)',1,4),
(N'Raro (Ao Vivo)',N'Velha Amiga (Ao Vivo)',1,3),(N'Raro (Ao Vivo)',N'As Histórias do Cinema (Ao Vivo)',1,4),
(N'Raro (Ao Vivo)',N'Recomeçar (Ao Vivo)',1,2),(N'Raro (Ao Vivo)',N'Ela Não Vai Mais Voltar (Ao Vivo)',1,5),
(N'Raro (Ao Vivo)',N'Calma (Ao Vivo)',1,3),(N'Raro (Ao Vivo)',N'Não (Ao Vivo)',1,4),
(N'Raro (Ao Vivo)',N'Pudim (Ao Vivo)',1,2),(N'Raro (Ao Vivo)',N'Inesquecível (Ao Vivo)',1,4),
(N'Mil Coisas Invisíveis',N'Nascer, Viver, Morrer',1,4),(N'Mil Coisas Invisíveis',N'BB (Garupa de Moto Amarela)',1,2),
(N'Mil Coisas Invisíveis',N'Fases',1,3),(N'Mil Coisas Invisíveis',N'Mistificar',1,4),
(N'Mil Coisas Invisíveis',N'Meus 26',1,4),(N'Mil Coisas Invisíveis',N'Olha',1,3),
(N'Mil Coisas Invisíveis',N'Última Vez',1,5),(N'Mil Coisas Invisíveis',N'Realmente Lindo',1,2),
(N'Mil Coisas Invisíveis',N'Leve',1,3),(N'Mil Coisas Invisíveis',N'A Balada de Tim Bernardes',1,4),
(N'Mil Coisas Invisíveis',N'Velha Amiga',1,3),(N'Mil Coisas Invisíveis',N'Esse Ar',1,3),
(N'Mil Coisas Invisíveis',N'Beleza Eterna',1,2),(N'Mil Coisas Invisíveis',N'Metade de Mim',1,5),
(N'Mil Coisas Invisíveis',N'Mais Um Dia',1,3),
(N'Recomeçar',N'Abertura (Recomeçar)',1,4),(N'Recomeçar',N'Talvez',1,5),
(N'Recomeçar',N'Quis Mudar',1,4),(N'Recomeçar',N'Tanto Faz',1,3),
(N'Recomeçar',N'Pouco a Pouco',1,3),(N'Recomeçar',N'Não',1,4),
(N'Recomeçar',N'Calma',1,3),(N'Recomeçar',N'Ela Não Vai Mais Voltar',1,5),
(N'Recomeçar',N'Inesquecível',1,4),(N'Recomeçar',N'As Histórias do Cinema',1,4),
(N'Recomeçar',N'Era o Fim',1,5),(N'Recomeçar',N'Recomeçar',1,2),
(N'Recomeçar',N'Tela Preta',1,4);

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


GO


-- >>> tinashe-import.sql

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


GO


-- >>> tokio-dk-import.sql

-- Importa os álbuns de Tokio DK no catálogo do ViSah.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name IN (N'Tokio DK', N'TokioDK', N'tokiodk'));
IF @ArtistId IS NULL THROW 50001, 'Artista Tokio DK não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)', '20261105'),
(N'TESTEMUNHAS DE TOKIODK', '20241031'),
(N'ANTI-HERÓI', '20221118');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'INTRO (1º ATO)',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'DISCURSO DO GRAMMY',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'NEM ERA PRA EU TÁ AQUI (Deus Que Me Escolheu)',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'VENOM',N'Dançante'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'AMOR BANDIDO (feat. Maui)',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'IMPERADOR',N'Dançante'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'KIM KARDASHIAN',N'Dançante'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'KEN CARSON',N'Dançante'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'QUEM É VOCÊ¿',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'CORAÇÃO NEGRO',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'VIDA SIMPLES',N'Relax'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'INTERLÚDIO (2º Ato)',N'Relax'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'ELEVADOR (feat. Jenni Rocha & Nemésio Skillz)',N'Dançante'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'MEU AMOR É SEU (feat. Jenni Rocha)',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'PODE ME LIGAR (feat. Carla Sol)',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'CICLO ENCERRADO',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'PRECISO TE ESQUECER (feat. Vulgo FK)',N'Triste'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'GÊNIO INDOMÁVEL (feat. Anchietx)',N'Dançante'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'ANJO REBELDE',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'INTERLÚDIO (PROTAGONISMO)',N'Relax'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'FDS A MÍDIA',N'Dançante'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'DESFILE BÉLICO',N'Dançante'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'TODAS AS VEZES (feat. MC Hariel)',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'CHEGOU O DIA (feat. Brutos & meLLo)',N'Alegre'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'IMPOSSÍVEL (feat. MC Jvila)',N'Dançante'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'CARA TEIMOSO (SAMPLE: SE EU QUISER FALAR COM DEUS)',N'Profundo'),
(N'TESTEMUNHAS DE TOKIODK',N'(intro)',N'Relax'),
(N'TESTEMUNHAS DE TOKIODK',N'gênesis',N'Profundo'),
(N'TESTEMUNHAS DE TOKIODK',N'vapor triple black',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'testemunhas de tokiodk (feat. Tz da Coronel)',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'250 por rota (feat. BK'')',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'versão do vilão',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'pq fui me envolver',N'Profundo'),
(N'TESTEMUNHAS DE TOKIODK',N'nossa música (feat. Juyè)',N'Profundo'),
(N'TESTEMUNHAS DE TOKIODK',N'fucklove (feat. Leviano)',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'tratamento de ódio (interlúdio)',N'Profundo'),
(N'TESTEMUNHAS DE TOKIODK',N'gênios (feat. Raflow & L7NNON)',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'zendaya (feat. Sain & 2ZDinizz)',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'hannah montana (feat. ABRONCA)',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'só tu faz assim',N'Profundo'),
(N'TESTEMUNHAS DE TOKIODK',N'para de fingir',N'Profundo'),
(N'TESTEMUNHAS DE TOKIODK',N'SKYLINE (feat. Major RD)',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'100k (feat. Kaian)',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'wandinha (faixa bônus) (feat. L7NNON)',N'Dançante'),
(N'ANTI-HERÓI',N'Antiheroi',N'Profundo'),
(N'ANTI-HERÓI',N'Final da Liberta',N'Alegre'),
(N'ANTI-HERÓI',N'Donda de Boteco',N'Dançante'),
(N'ANTI-HERÓI',N'Gisele Bitch',N'Dançante'),
(N'ANTI-HERÓI',N'Vilão',N'Dançante'),
(N'ANTI-HERÓI',N'Leão ou Presa (feat. BOMCOF)',N'Dançante'),
(N'ANTI-HERÓI',N'3AM',N'Relax'),
(N'ANTI-HERÓI',N'Again',N'Profundo'),
(N'ANTI-HERÓI',N'Dia de Baile',N'Dançante'),
(N'ANTI-HERÓI',N'Farejador',N'Dançante');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'Rap';
IF @GenreId IS NULL THROW 50002, 'Gênero Rap não encontrado no banco.', 1;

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


GO


-- >>> tyler-the-creator-import.sql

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


GO


-- >>> urias-import.sql

-- Importa os álbuns de Urias no catálogo do ViSah.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name IN (N'Urias', N'Urías'));
IF @ArtistId IS NULL THROW 50001, 'Artista Urias não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'CARRANCA', '20250930'),
(N'HER MIND', '20230427'),
(N'FÚRIA', '20220114');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'CARRANCA',N'AURA',N'Profundo'),
(N'CARRANCA',N'DEUS',N'Profundo'),
(N'CARRANCA',N'VONTADE DE VOCÊ',N'Profundo'),
(N'CARRANCA',N'PELIGROSA',N'Dançante'),
(N'CARRANCA',N'SÓ VOCÊ',N'Profundo'),
(N'CARRANCA',N'SEU NOME',N'Profundo'),
(N'CARRANCA',N'CARRANCA',N'Profundo'),
(N'CARRANCA',N'NÃO TENHO MEDO',N'Alegre'),
(N'CARRANCA',N'PÉ NO CHÃO',N'Profundo'),
(N'CARRANCA',N'FORÇA',N'Alegre'),
(N'CARRANCA',N'ALMA',N'Profundo'),
(N'HER MIND',N'CUNT',N'Dançante'),
(N'HER MIND',N'NEO PROTOCOL',N'Dançante'),
(N'HER MIND',N'LAURYN',N'Profundo'),
(N'HER MIND',N'BLOSSOM',N'Relax'),
(N'HER MIND',N'ULTIMATO',N'Dançante'),
(N'HER MIND',N'SUAVE',N'Relax'),
(N'HER MIND',N'MILES',N'Profundo'),
(N'HER MIND',N'SOBRE MIM',N'Profundo'),
(N'HER MIND',N'QUEM?',N'Profundo'),
(N'HER MIND',N'WAY TO GO',N'Alegre'),
(N'HER MIND',N'HER MIND',N'Profundo'),
(N'HER MIND',N'AT LEAST I''M PRETTY',N'Alegre'),
(N'FÚRIA',N'Intro',N'Profundo'),
(N'FÚRIA',N'Foi Mal',N'Alegre'),
(N'FÚRIA',N'Peligrosa',N'Dançante'),
(N'FÚRIA',N'Racha',N'Dançante'),
(N'FÚRIA',N'Cadela',N'Dançante'),
(N'FÚRIA',N'Maza',N'Dançante'),
(N'FÚRIA',N'Classic',N'Dançante'),
(N'FÚRIA',N'É Tudo Meu',N'Alegre'),
(N'FÚRIA',N'Tanto Faz',N'Alegre'),
(N'FÚRIA',N'Diaba',N'Dançante'),
(N'FÚRIA',N'Onda',N'Dançante'),
(N'FÚRIA',N'Explícito',N'Dançante'),
(N'FÚRIA',N'Fúria',N'Dançante');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'Rap';
IF @GenreId IS NULL THROW 50002, 'Gênero Rap não encontrado no banco.', 1;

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

SELECT a.Title AS Album, COUNT(t.Id) AS Faixas, a.CoverUrl AS Capa,
       COUNT(DISTINCT t.GenreId) AS Generos,
       MAX(CASE WHEN t.AudioUrl IS NOT NULL THEN 1 ELSE 0 END) AS TemAudio
FROM dbo.Albums a LEFT JOIN dbo.Tracks t ON t.AlbumId=a.Id
WHERE a.ArtistId=@ArtistId AND a.Title IN (SELECT Title FROM @Albums)
GROUP BY a.Title, a.CoverUrl
ORDER BY a.Title;


GO


-- >>> xuxa-import.sql

USE [ViSahDB];
GO

-- Importa três álbuns clássicos da Xuxa no catálogo do ViSah.
-- Reaproveita a artista, gêneros, moods, álbuns e faixas se já existirem.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int;
DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Xou da Xuxa', '19860101'),
(N'Xegundo Xou da Xuxa', '19870101'),
(N'Xou da Xuxa 3', '19880101');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreName nvarchar(80), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Xou da Xuxa',N'Doce Mel (Bom Estar Com Você)',N'Infantil',N'Alegre'),
(N'Xou da Xuxa',N'Turma da Xuxa',N'Infantil',N'Alegre'),
(N'Xou da Xuxa',N'Peter Pan',N'Infantil',N'Alegre'),
(N'Xou da Xuxa',N'Garoto Problema',N'Pop',N'Alegre'),
(N'Xou da Xuxa',N'Meu Cãozinho Xuxo',N'Infantil',N'Alegre'),
(N'Xou da Xuxa',N'She-ra',N'Pop',N'Dançante'),
(N'Xou da Xuxa',N'Amiguinha Xuxa',N'Infantil',N'Alegre'),
(N'Xou da Xuxa',N'Meu Cavalo Frankstein',N'Infantil',N'Alegre'),
(N'Xou da Xuxa',N'Quem Qué Pão',N'Infantil',N'Alegre'),
(N'Xou da Xuxa',N'Miragem Viagem (Black Orchid)',N'Pop',N'Relax'),
(N'Xegundo Xou da Xuxa',N'Festa do Estica e Puxa',N'Infantil',N'Dançante'),
(N'Xegundo Xou da Xuxa',N'Hey Mickey',N'Pop',N'Dançante'),
(N'Xegundo Xou da Xuxa',N'Feliz',N'Infantil',N'Alegre'),
(N'Xegundo Xou da Xuxa',N'O Circo',N'Infantil',N'Alegre'),
(N'Xegundo Xou da Xuxa',N'Banda da Xuxa',N'Infantil',N'Alegre'),
(N'Xegundo Xou da Xuxa',N'Croc Croc',N'Infantil',N'Alegre'),
(N'Xegundo Xou da Xuxa',N'Campeão',N'Infantil',N'Alegre'),
(N'Xegundo Xou da Xuxa',N'Rambo',N'Pop',N'Dançante'),
(N'Xegundo Xou da Xuxa',N'Quem Quiser Que Conte Outra',N'Infantil',N'Alegre'),
(N'Xegundo Xou da Xuxa',N'Aquecendo (Ginástica)',N'Infantil',N'Dançante'),
(N'Xegundo Xou da Xuxa',N'Comigo Ninguém Pode',N'Pop',N'Alegre'),
(N'Xegundo Xou da Xuxa',N'Dodói Neném',N'Infantil',N'Alegre'),
(N'Xegundo Xou da Xuxa',N'Rexeita da Xuxa',N'Infantil',N'Alegre'),
(N'Xegundo Xou da Xuxa',N'Nós Somos o Amanhã',N'Infantil',N'Alegre'),
(N'Xou da Xuxa 3',N'Ilariê',N'Infantil',N'Dançante'),
(N'Xou da Xuxa 3',N'Bombom',N'Infantil',N'Alegre'),
(N'Xou da Xuxa 3',N'O Praga É Uma Praga',N'Infantil',N'Alegre'),
(N'Xou da Xuxa 3',N'Xuxerife',N'Infantil',N'Alegre'),
(N'Xou da Xuxa 3',N'Beijinhos Estalados',N'Infantil',N'Alegre'),
(N'Xou da Xuxa 3',N'Coração Criança',N'Infantil',N'Alegre'),
(N'Xou da Xuxa 3',N'Brincar de Índio',N'Infantil',N'Dançante'),
(N'Xou da Xuxa 3',N'Dança da Xuxa',N'Infantil',N'Dançante'),
(N'Xou da Xuxa 3',N'Eu Não',N'Pop',N'Alegre'),
(N'Xou da Xuxa 3',N'Abecedário da Xuxa',N'Infantil',N'Alegre'),
(N'Xou da Xuxa 3',N'Arco-íris',N'Infantil',N'Alegre'),
(N'Xou da Xuxa 3',N'Apolo',N'Infantil',N'Alegre'),
(N'Xou da Xuxa 3',N'Viver',N'Pop',N'Relax');

DECLARE @Genres TABLE (Name nvarchar(80), Id int);
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @ArtistId=Id FROM dbo.Artists WHERE Name IN (N'Xuxa',N'Xuxa Meneghel');
IF @ArtistId IS NULL
BEGIN
    INSERT INTO dbo.Artists (Name,Biography,PhotoUrl,PlayCount)
    VALUES (N'Xuxa',NULL,NULL,0);
    SET @ArtistId=CONVERT(int,SCOPE_IDENTITY());
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Genres WHERE Name=N'Infantil')
    INSERT INTO dbo.Genres (Name) VALUES (N'Infantil');

INSERT INTO @Genres (Name,Id)
SELECT Name,Id FROM dbo.Genres WHERE Name IN (N'Infantil',N'Pop');
IF (SELECT COUNT(*) FROM @Genres) <> 2 THROW 50002, 'Falta um ou mais gêneros necessários no banco.', 1;

INSERT INTO @Moods (Name,Id)
SELECT Name,Id FROM dbo.Moods WHERE Name IN (N'Alegre',N'Relax',N'Dançante');
IF (SELECT COUNT(*) FROM @Moods) <> 3 THROW 50003, 'Falta um ou mais moods necessários no banco.', 1;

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
GROUP BY a.Title,a.ReleaseDate ORDER BY a.ReleaseDate DESC;



GO


-- >>> baco-and-jeskine-correction.sql

-- Corrige o perfil duplicado de J Eskine e importa os álbuns de Baco Exu do Blues.
-- As faixas de Esú seguem a edição atual de 9 músicas disponível em plataformas digitais.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @JOriginalId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name=N'J.Eskine');
DECLARE @JDuplicateId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name=N'J Eskine');
IF @JOriginalId IS NULL THROW 50001, 'Perfil original J.Eskine não encontrado.', 1;

DECLARE @BacoArtistId int;
DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'QVVJFA?', '20220127'),
(N'Bluesman', '20181123'),
(N'Esú', '20170907');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'QVVJFA?',N'Samba in Paris (feat. Gloria Groove)',N'Dançante'),
(N'QVVJFA?',N'Lágrimas (feat. Gal Costa)',N'Triste'),
(N'QVVJFA?',N'Autoestima',N'Alegre'),
(N'QVVJFA?',N'20 Ligações',N'Triste'),
(N'QVVJFA?',N'Sinto Tanta Raiva...',N'Profundo'),
(N'QVVJFA?',N'Dois Amores',N'Profundo'),
(N'QVVJFA?',N'Hotel Caro (feat. Luísa Sonza)',N'Dançante'),
(N'QVVJFA?',N'Mulheres Grandes',N'Profundo'),
(N'QVVJFA?',N'Inimigos (feat. Muse Maya)',N'Profundo'),
(N'QVVJFA?',N'Sei Partir (feat. Muse Maya)',N'Triste'),
(N'QVVJFA?',N'Cigana',N'Dançante'),
(N'QVVJFA?',N'Imortais e Fatais 2',N'Profundo'),
(N'Bluesman',N'Bluesman',N'Profundo'),
(N'Bluesman',N'Queima Minha Pele (feat. Tim Bernardes)',N'Profundo'),
(N'Bluesman',N'Me Desculpa Jay-Z (feat. 1LUM3)',N'Profundo'),
(N'Bluesman',N'Minotauro de Borges',N'Profundo'),
(N'Bluesman',N'Kanye West da Bahia (feat. DK & Bibi Caetano)',N'Dançante'),
(N'Bluesman',N'Flamingos (feat. Tuyo)',N'Relax'),
(N'Bluesman',N'Girassóis de Van Gogh',N'Profundo'),
(N'Bluesman',N'Preto e Prata',N'Dançante'),
(N'Bluesman',N'BB King',N'Relax'),
(N'Esú',N'Intro',N'Profundo'),
(N'Esú',N'Abre Caminho',N'Dançante'),
(N'Esú',N'Esú',N'Profundo'),
(N'Esú',N'En Tu Mira',N'Dançante'),
(N'Esú',N'Capitães de Areia',N'Profundo'),
(N'Esú',N'Senhor do Bonfim',N'Profundo'),
(N'Esú',N'A Pele Que Habito',N'Profundo'),
(N'Esú',N'Te Amo Disgraça',N'Profundo'),
(N'Esú',N'Imortais e Fatais',N'Profundo');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;

-- Reassocia os dados do perfil duplicado ao perfil J.Eskine que já existia.
IF @JDuplicateId IS NOT NULL
BEGIN
    UPDATE dbo.Albums SET ArtistId=@JOriginalId WHERE ArtistId=@JDuplicateId;
    UPDATE dbo.Tracks SET ArtistId=@JOriginalId WHERE ArtistId=@JDuplicateId;
    UPDATE dbo.Favorites SET ArtistId=@JOriginalId WHERE ArtistId=@JDuplicateId;
    DELETE FROM dbo.Artists WHERE Id=@JDuplicateId;
END;

SELECT TOP (1) @BacoArtistId = Id FROM dbo.Artists WHERE Name IN (N'Baco Exu do Blues', N'Baco Exú do Blues');
IF @BacoArtistId IS NULL
BEGIN
    INSERT INTO dbo.Artists (Name, Biography, PhotoUrl, PlayCount)
    VALUES (N'Baco Exu do Blues', NULL, NULL, 0);
    SET @BacoArtistId = CONVERT(int, SCOPE_IDENTITY());
END;

SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name=N'Rap';
IF @GenreId IS NULL THROW 50002, 'Gênero Rap não encontrado no banco.', 1;

INSERT INTO @Moods (Name, Id)
SELECT Name, Id FROM dbo.Moods
WHERE Name IN (N'Alegre', N'Relax', N'Profundo', N'Dançante', N'Triste');
IF (SELECT COUNT(*) FROM @Moods) <> 5 THROW 50003, 'Falta um ou mais moods necessários no banco.', 1;

INSERT INTO dbo.Albums (Title, ArtistId, ReleaseDate, CoverUrl, CoverPublicId)
SELECT a.Title, @BacoArtistId, a.ReleaseDate, NULL, NULL
FROM @Albums a
WHERE NOT EXISTS (SELECT 1 FROM dbo.Albums x WHERE x.ArtistId=@BacoArtistId AND x.Title=a.Title);

INSERT INTO dbo.Tracks (Title, ArtistId, AlbumId, GenreId, MoodId, DurationSeconds, AudioUrl, AudioPublicId, CoverUrl, CoverPublicId, CreatedAt, PlayCount)
SELECT t.Title, @BacoArtistId, a.Id, @GenreId, m.Id, 180, NULL, NULL, NULL, NULL, SYSUTCDATETIME(), 0
FROM @Tracks t
JOIN dbo.Albums a ON a.ArtistId=@BacoArtistId AND a.Title=t.AlbumTitle
JOIN @Moods m ON m.Name=t.MoodName
WHERE NOT EXISTS (SELECT 1 FROM dbo.Tracks x WHERE x.ArtistId=@BacoArtistId AND x.AlbumId=a.Id AND x.Title=t.Title);
COMMIT TRANSACTION;

SELECT a.Title AS Album, COUNT(t.Id) AS Faixas, a.ReleaseDate, COUNT(DISTINCT t.GenreId) AS Generos
FROM dbo.Albums a LEFT JOIN dbo.Tracks t ON t.AlbumId=a.Id
WHERE a.ArtistId=@BacoArtistId AND a.Title IN (SELECT Title FROM @Albums)
GROUP BY a.Title, a.ReleaseDate ORDER BY a.Title;

SELECT Id, Name,
       (SELECT COUNT(*) FROM dbo.Albums al WHERE al.ArtistId=ar.Id) AS Albums,
       (SELECT COUNT(*) FROM dbo.Tracks tr WHERE tr.ArtistId=ar.Id) AS Tracks
FROM dbo.Artists ar WHERE Id=@JOriginalId;


GO


-- >>> mc-carol-catalogo-atualizado.sql

-- Atualiza os álbuns da MC Carol no catálogo do ViSah.
-- Remove os cadastros antigos Borboletinha e MC Carol (EP), adiciona Borogodó e Tralha, e mantém Bandida.
-- Datas informadas apenas como ano ficam NULL para não inventar dia e mês.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name IN (N'MC Carol', N'Mc Carol'));
IF @ArtistId IS NULL THROW 50001, 'Artista MC Carol não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date NULL);
INSERT INTO @Albums VALUES
(N'Borogodó', NULL),
(N'Tralha', NULL),
(N'Bandida', '20161028');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Borogodó',N'Borogodó',N'Dançante'),
(N'Borogodó',N'Tubarão Te Amo',N'Dançante'),
(N'Borogodó',N'Macumba',N'Dançante'),
(N'Borogodó',N'Eu Sou Mulher',N'Alegre'),
(N'Borogodó',N'Bateu Vontade',N'Dançante'),
(N'Borogodó',N'Desce com Pressão',N'Dançante'),
(N'Borogodó',N'Favela Vive',N'Profundo'),
(N'Borogodó',N'Gata de Niterói',N'Alegre'),
(N'Borogodó',N'Rainha do Baile',N'Dançante'),
(N'Tralha',N'Tralha',N'Dançante'),
(N'Tralha',N'Coração Blindado',N'Profundo'),
(N'Tralha',N'Mente Criminosa',N'Profundo'),
(N'Tralha',N'Não Me Subestime',N'Alegre'),
(N'Tralha',N'Ritmo de Favela',N'Dançante'),
(N'Tralha',N'Poder Feminino',N'Alegre'),
(N'Tralha',N'Sem Limites',N'Alegre'),
(N'Tralha',N'Chama na Bota',N'Dançante'),
(N'Bandida',N'Delação Premiada',N'Profundo'),
(N'Bandida',N'100% Feminista (feat. Karol Conká)',N'Alegre'),
(N'Bandida',N'Levanta Mina',N'Alegre'),
(N'Bandida',N'Não Foi Cabral',N'Profundo'),
(N'Bandida',N'Mariana',N'Profundo'),
(N'Bandida',N'Descontrolada',N'Dançante'),
(N'Bandida',N'Jorginho Me Empresta a 12',N'Dançante'),
(N'Bandida',N'Minha Vó Tá Maluca',N'Alegre'),
(N'Bandida',N'Bateu Uma Onda Forte',N'Dançante'),
(N'Bandida',N'Candyman',N'Dançante'),
(N'Bandida',N'Tô Usando Crack',N'Profundo'),
(N'Bandida',N'Air Condicionado',N'Alegre');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;

-- Remove apenas os dois álbuns antigos adicionados nesta conversa.
DELETE t
FROM dbo.Tracks t
JOIN dbo.Albums a ON a.Id=t.AlbumId
WHERE a.ArtistId=@ArtistId AND a.Title IN (N'Borboletinha', N'MC Carol (EP)');

DELETE FROM dbo.Albums
WHERE ArtistId=@ArtistId AND Title IN (N'Borboletinha', N'MC Carol (EP)');

SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'Funk';
IF @GenreId IS NULL THROW 50002, 'Gênero Funk não encontrado no banco.', 1;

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


GO


-- >>> mc-carol-anos-lancamento.sql

-- O ViSah armazena a data como DATE. Para preservar apenas o ano conhecido,
-- usa-se 1º de janeiro como valor técnico; dia e mês não foram confirmados.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name IN (N'MC Carol', N'Mc Carol'));
IF @ArtistId IS NULL THROW 50001, 'Artista MC Carol não encontrado.', 1;

UPDATE dbo.Albums
SET ReleaseDate = CASE Title
    WHEN N'Borogodó' THEN '20240101'
    WHEN N'Tralha' THEN '20220101'
END
WHERE ArtistId = @ArtistId
  AND Title IN (N'Borogodó', N'Tralha');

SELECT Title AS Album, ReleaseDate
FROM dbo.Albums
WHERE ArtistId=@ArtistId AND Title IN (N'Borogodó', N'Tralha')
ORDER BY Title;


GO


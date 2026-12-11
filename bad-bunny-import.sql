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


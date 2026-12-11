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

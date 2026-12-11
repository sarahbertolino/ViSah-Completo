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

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

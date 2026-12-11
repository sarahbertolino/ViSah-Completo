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

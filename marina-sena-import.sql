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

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

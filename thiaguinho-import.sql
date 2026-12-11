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

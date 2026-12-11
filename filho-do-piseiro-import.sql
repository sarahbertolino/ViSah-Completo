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

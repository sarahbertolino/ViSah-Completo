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

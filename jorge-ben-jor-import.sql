-- Importação de Jorge Ben Jor para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Jorge Ben Jor');
IF @ArtistId IS NULL THROW 50001, 'Artista Jorge Ben Jor não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'África Brasil', '19760101'),
(N'A Tábua de Esmeralda', '19740101'),
(N'Samba Esquema Novo', '19630101');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'África Brasil',N'Ponta de Lança Africano (Umbabarauma)',5,6),(N'África Brasil',N'Hermes Trismegisto Escreveu',1,4),
(N'África Brasil',N'O Filósofo',1,4),(N'África Brasil',N'Meus Filhos, Meu Tesouro',1,3),
(N'África Brasil',N'O Plebeu',1,5),(N'África Brasil',N'Taj Mahal',5,6),
(N'África Brasil',N'Xica da Silva',5,6),(N'África Brasil',N'A História de Jorge',1,4),
(N'África Brasil',N'Camisa 10 da Gávea',5,6),(N'África Brasil',N'Cavaleiro do Cavalo Imaculado',1,4),
(N'África Brasil',N'África Brasil (Zumbi)',5,6),
(N'A Tábua de Esmeralda',N'Os Alquimistas Estão Chegando Os Alquimistas',1,2),
(N'A Tábua de Esmeralda',N'O Homem da Gravata Florida',1,2),(N'A Tábua de Esmeralda',N'Errare Humanum Est',1,4),
(N'A Tábua de Esmeralda',N'Menina Mulher da Pele Preta',1,2),(N'A Tábua de Esmeralda',N'Eu Vou Torcer',1,2),
(N'A Tábua de Esmeralda',N'Magnólia',1,2),(N'A Tábua de Esmeralda',N'Minha Teimosia, Uma Arma Pra Te Conquistar',1,2),
(N'A Tábua de Esmeralda',N'Zumbi',5,4),(N'A Tábua de Esmeralda',N'Brother',1,2),
(N'A Tábua de Esmeralda',N'O Namorado da Viúva',1,3),
(N'A Tábua de Esmeralda',N'Hermes Trismegisto e Sua Celeste Tábua de Esmeralda',1,4),
(N'A Tábua de Esmeralda',N'Cinco Minutos',1,3),
(N'Samba Esquema Novo',N'Mas, Que Nada!',5,6),(N'Samba Esquema Novo',N'Tim Dom Dom',1,6),
(N'Samba Esquema Novo',N'Balança Pema',5,6),(N'Samba Esquema Novo',N'Vem Morena, Vem',1,6),
(N'Samba Esquema Novo',N'Chove Chuva',1,3),(N'Samba Esquema Novo',N'É Só Sambar',5,6),
(N'Samba Esquema Novo',N'Rosa, Menina Rosa',1,2),(N'Samba Esquema Novo',N'Quero Esquecer Você',1,5),
(N'Samba Esquema Novo',N'Uala Uala-la',1,2),(N'Samba Esquema Novo',N'A Tamba',5,6),
(N'Samba Esquema Novo',N'Menina Bonita Não Chora',1,5),(N'Samba Esquema Novo',N'Por Causa de Você, Menina',1,2);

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

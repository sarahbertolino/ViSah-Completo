-- Importação dos álbuns oficiais de Gloria Groove para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Gloria Groove');
IF @ArtistId IS NULL THROW 50001, 'Artista Gloria Groove não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)', '20240530'),
(N'LADY LESTE', '20220210'),
(N'O Proceder', '20170203');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'Loucuras de Amor (Ao Vivo)',1,3),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'Nosso Primeiro Beijo (Ao Vivo)',1,2),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'5 Minutinhos (Ao Vivo)',1,6),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'A Loba (feat. Alcione) (Ao Vivo)',1,3),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'A Tua Voz (Ao Vivo)',1,5),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'Eu Odeio Dia 12 (Ao Vivo)',1,5),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'Câmera Frontal (feat. Ferrugem) (Ao Vivo)',1,6),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'Eu Era Feliz (feat. Belo) (Ao Vivo)',1,5),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'O Dom da Vida (Ao Vivo)',1,4),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'Raio Laser (feat. Thiago Pantaleão) (Ao Vivo)',1,6),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'Meu Anjo / Incondicional (feat. Gina Garcia) (Ao Vivo)',1,4),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'Você Sempre Será / Não Dá Pra Resistir (Ao Vivo)',1,4),
(N'SERENATA DA GG, Vol. 1 (Ao Vivo)',N'Radar (Ao Vivo)',1,4),
(N'LADY LESTE',N'SFM (feat. MC Hariel)',5,6),(N'LADY LESTE',N'BONEKINHA',2,6),
(N'LADY LESTE',N'VERMELHO',2,4),(N'LADY LESTE',N'FOGO NO BARRACO (feat. MC Tchelinho)',5,6),
(N'LADY LESTE',N'TUA INDECISÃO (feat. Sorriso Maroto)',2,5),(N'LADY LESTE',N'APENAS UM NENÉM (feat. Marina Sena)',2,2),
(N'LADY LESTE',N'JOGO PERIGOSO',2,6),(N'LADY LESTE',N'GRETA',3,6),
(N'LADY LESTE',N'PISANDO FOFO (feat. Tasha & Tracie)',3,6),(N'LADY LESTE',N'LEILÃO',2,6),
(N'LADY LESTE',N'LSD',4,4),(N'LADY LESTE',N'A QUEDA',2,4),(N'LADY LESTE',N'SOBREVIVI (feat. Priscilla Alcantara)',2,4),
(N'O Proceder',N'Império',3,6),(N'O Proceder',N'O Proceder',3,6),(N'O Proceder',N'Muleke Brasileiro',3,2),
(N'O Proceder',N'Problema',3,4),(N'O Proceder',N'Gay (Interlúdio)',2,4),(N'O Proceder',N'Gloriosa',3,6),
(N'O Proceder',N'Madrugada',4,3),(N'O Proceder',N'Dona',3,6);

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

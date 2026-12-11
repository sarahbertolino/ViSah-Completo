-- Importação de Tim Bernardes para o ViSahDB.
-- Raro (Ao Vivo) segue a lista enviada pelo usuário; capas e áudios vazios.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Tim Bernardes');
IF @ArtistId IS NULL THROW 50001, 'Artista Tim Bernardes não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Raro (Ao Vivo)', '20230915'),
(N'Mil Coisas Invisíveis', '20220614'),
(N'Recomeçar', '20170927');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'Raro (Ao Vivo)',N'Nascer, Viver, Morrer (Ao Vivo)',1,4),(N'Raro (Ao Vivo)',N'BB (Garupa de Moto Amarela) (Ao Vivo)',1,2),
(N'Raro (Ao Vivo)',N'Fases (Ao Vivo)',1,3),(N'Raro (Ao Vivo)',N'Mistificar (Ao Vivo)',1,4),
(N'Raro (Ao Vivo)',N'Meus 26 (Ao Vivo)',1,4),(N'Raro (Ao Vivo)',N'Olha (Ao Vivo)',1,3),
(N'Raro (Ao Vivo)',N'Última Vez (Ao Vivo)',1,5),(N'Raro (Ao Vivo)',N'Realmente Lindo (Ao Vivo)',1,2),
(N'Raro (Ao Vivo)',N'Tanto Faz (Ao Vivo)',1,3),(N'Raro (Ao Vivo)',N'A Balada de Tim Bernardes (Ao Vivo)',1,4),
(N'Raro (Ao Vivo)',N'Velha Amiga (Ao Vivo)',1,3),(N'Raro (Ao Vivo)',N'As Histórias do Cinema (Ao Vivo)',1,4),
(N'Raro (Ao Vivo)',N'Recomeçar (Ao Vivo)',1,2),(N'Raro (Ao Vivo)',N'Ela Não Vai Mais Voltar (Ao Vivo)',1,5),
(N'Raro (Ao Vivo)',N'Calma (Ao Vivo)',1,3),(N'Raro (Ao Vivo)',N'Não (Ao Vivo)',1,4),
(N'Raro (Ao Vivo)',N'Pudim (Ao Vivo)',1,2),(N'Raro (Ao Vivo)',N'Inesquecível (Ao Vivo)',1,4),
(N'Mil Coisas Invisíveis',N'Nascer, Viver, Morrer',1,4),(N'Mil Coisas Invisíveis',N'BB (Garupa de Moto Amarela)',1,2),
(N'Mil Coisas Invisíveis',N'Fases',1,3),(N'Mil Coisas Invisíveis',N'Mistificar',1,4),
(N'Mil Coisas Invisíveis',N'Meus 26',1,4),(N'Mil Coisas Invisíveis',N'Olha',1,3),
(N'Mil Coisas Invisíveis',N'Última Vez',1,5),(N'Mil Coisas Invisíveis',N'Realmente Lindo',1,2),
(N'Mil Coisas Invisíveis',N'Leve',1,3),(N'Mil Coisas Invisíveis',N'A Balada de Tim Bernardes',1,4),
(N'Mil Coisas Invisíveis',N'Velha Amiga',1,3),(N'Mil Coisas Invisíveis',N'Esse Ar',1,3),
(N'Mil Coisas Invisíveis',N'Beleza Eterna',1,2),(N'Mil Coisas Invisíveis',N'Metade de Mim',1,5),
(N'Mil Coisas Invisíveis',N'Mais Um Dia',1,3),
(N'Recomeçar',N'Abertura (Recomeçar)',1,4),(N'Recomeçar',N'Talvez',1,5),
(N'Recomeçar',N'Quis Mudar',1,4),(N'Recomeçar',N'Tanto Faz',1,3),
(N'Recomeçar',N'Pouco a Pouco',1,3),(N'Recomeçar',N'Não',1,4),
(N'Recomeçar',N'Calma',1,3),(N'Recomeçar',N'Ela Não Vai Mais Voltar',1,5),
(N'Recomeçar',N'Inesquecível',1,4),(N'Recomeçar',N'As Histórias do Cinema',1,4),
(N'Recomeçar',N'Era o Fim',1,5),(N'Recomeçar',N'Recomeçar',1,2),
(N'Recomeçar',N'Tela Preta',1,4);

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

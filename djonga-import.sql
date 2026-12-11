-- Importação dos álbuns de Djonga para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'Djonga');
IF @ArtistId IS NULL THROW 50001, 'Artista Djonga não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !', '20250313'),
(N'Inocente "Demotape"', '20231013'),
(N'O Dono do Lugar', '20221013');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'FOME',3,4),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'PPRT !',3,6),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'REAL DEMAIS',3,4),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'QQ CÊ QUER AQUI ?',3,6),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'JOÃO E MARIA',3,5),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'MELHOR QUE ONTEM (feat. Los Hermanos)',1,4),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'DEMORO A DORMIR (feat. Milton Nascimento)',1,3),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'SELVAGEM',3,6),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'LIVRE',2,2),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'TE ESPERO LÁ (feat. Samuel Rosa)',2,3),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'PONTO DE VISTA (feat. RT Mallone)',3,4),
(N'Quanto Mais Eu Como, Mais Fome Eu Sinto !',N'AINDA (feat. Dora Morelenbaum)',4,3),
(N'Inocente "Demotape"',N'5 da manhã',3,4),
(N'Inocente "Demotape"',N'valeu a batalha',3,2),
(N'Inocente "Demotape"',N'da lua (feat. Veigh & Lisboa)',3,3),
(N'Inocente "Demotape"',N'coração gelado (feat. Tz da Coronel)',3,5),
(N'Inocente "Demotape"',N'das amantes freestyle',3,4),
(N'Inocente "Demotape"',N'depois da meia noite (feat. MC Cabelinho)',3,6),
(N'Inocente "Demotape"',N'fumaça (feat. Iza Sabino & Laura Sette)',4,3),
(N'Inocente "Demotape"',N'camarote',5,6),
(N'O Dono do Lugar',N'tôbem',3,6),
(N'O Dono do Lugar',N'dom quixote',3,4),
(N'O Dono do Lugar',N'contatin (feat. Vulgo FK)',3,6),
(N'O Dono do Lugar',N'bala fini',3,6),
(N'O Dono do Lugar',N'em quase tudo',3,4),
(N'O Dono do Lugar',N'conversa com uma menina branca',3,4),
(N'O Dono do Lugar',N'bode',3,4),
(N'O Dono do Lugar',N'penumbra (feat. Sarah Guedes)',4,5),
(N'O Dono do Lugar',N'a cor púrpura',3,4),
(N'O Dono do Lugar',N'até sua alma (feat. Tasha & Tracie)',3,4),
(N'O Dono do Lugar',N'do menor (feat. Oruam)',3,6),
(N'O Dono do Lugar',N'giz (feat. Doug Now)',3,4);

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

-- Importação dos álbuns de BK para o ViSahDB.
-- Tracklists conferidas em páginas das plataformas e fontes musicais.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'BK');
IF @ArtistId IS NULL THROW 50001, 'Artista BK não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Diamantes, Lágrimas e Rostos para Esquecer', '20250128'),
(N'ICARUS', '20221117'),
(N'O Líder em Movimento', '20200908');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Você Pode Ir Além (feat. FYE & Deekapz)',3,2),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Só Eu Sei (feat. Nansy Silvvz & Djavan)',1,4),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Não Adianta Chorar (feat. JXNV$, Pretinho da Serrinha & Trio Mocotó)',5,4),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Medo de Mim (feat. Nansy Silvvz & Jenni Rocha)',4,5),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Só Quero Ver (feat. Evinha)',1,2),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Da Madrugada (feat. Fat Family)',4,3),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Quem Não Volta (feat. Luciana Mello)',1,5),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Monstro (Interlúdio)',3,4),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Te Devo Nada (feat. FYE)',3,6),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Eu Consegui (feat. JXNV$)',3,2),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Real (feat. Maui)',3,4),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Amém, Amém (feat. Paulo DK)',1,2),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Abaixo das Nuvens (feat. Borges, Luedji Luna & Nansy Silvvz)',3,4),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Cacos de Vidro (feat. Evinha)',1,5),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Ninguém Vai Tirar Minha Paz (feat. Melly & Milton Nascimento)',1,2),
(N'Diamantes, Lágrimas e Rostos para Esquecer',N'Mandamentos (feat. MC Maneirinho)',5,6),
(N'ICARUS',N'Luzes',3,4),
(N'ICARUS',N'Lugar na mesa (feat. L7NNON)',3,4),
(N'ICARUS',N'Continuação de um sonho',3,2),
(N'ICARUS',N'Nome nas ruas (feat. Carlos do Complexo)',3,6),
(N'ICARUS',N'Tudo mudou e nada mudou',3,4),
(N'ICARUS',N'Foto armado (feat. Major RD)',3,6),
(N'ICARUS',N'Só me ligar (feat. Julia Mestre)',4,3),
(N'ICARUS',N'Luta e lucro',3,6),
(N'ICARUS',N'Em nome do que sinto (feat. Bebé)',4,4),
(N'ICARUS',N'Músicas de amor nunca mais (feat. Luccas Carlos)',4,5),
(N'ICARUS',N'Se eu não lembrar (feat. Marina Sena)',4,5),
(N'ICARUS',N'Carta aberta',3,4),
(N'ICARUS',N'Amanhecer',1,2),
(N'O Líder em Movimento',N'Movimento',3,6),
(N'O Líder em Movimento',N'Bloco 7',3,6),
(N'O Líder em Movimento',N'Porcentos 2',3,6),
(N'O Líder em Movimento',N'Visão',3,4),
(N'O Líder em Movimento',N'Amor',4,3),
(N'O Líder em Movimento',N'Poder',3,6),
(N'O Líder em Movimento',N'Megazord',3,6),
(N'O Líder em Movimento',N'Pessoas',3,4),
(N'O Líder em Movimento',N'Lugar',3,4),
(N'O Líder em Movimento',N'Universo',3,3);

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

-- Importação de MC Hariel para o ViSahDB.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'MC Hariel');
IF @ArtistId IS NULL THROW 50001, 'Artista MC Hariel não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Aplauso Não Paga as Contas', '20261113'),
(N'Eh Noiz Ki Tá', '20250821'),
(N'ALMA IMORTAL', '20231123');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreId int, MoodId int);
INSERT INTO @Tracks VALUES
(N'Aplauso Não Paga as Contas',N'Sem Cansar',5,6),(N'Aplauso Não Paga as Contas',N'Progresso e Contabilidade',3,4),
(N'Aplauso Não Paga as Contas',N'Quanto É?',5,6),(N'Aplauso Não Paga as Contas',N'Outono',5,5),
(N'Aplauso Não Paga as Contas',N'Neurose (feat. Alice Baia & MC KTRINE)',3,4),
(N'Aplauso Não Paga as Contas',N'Rakeada (feat. MC Coutto)',5,6),
(N'Aplauso Não Paga as Contas',N'SP Tá Sem Amor (feat. MC Campos & MC Dan)',5,5),
(N'Aplauso Não Paga as Contas',N'Fiz Mó Corre Pra Te Ver 2',5,4),
(N'Aplauso Não Paga as Contas',N'Demagogia',3,4),
(N'Aplauso Não Paga as Contas',N'Questão de Tempo (feat. Kisha Zo)',5,4),
(N'Aplauso Não Paga as Contas',N'Imaginando (feat. MC GBlack)',5,4),
(N'Aplauso Não Paga as Contas',N'Malokeiro Sonhador (feat. MC Lkazin)',3,4),
(N'Aplauso Não Paga as Contas',N'Sobradinho',5,3),
(N'Eh Noiz Ki Tá',N'Beira do Mar',5,3),(N'Eh Noiz Ki Tá',N'Noite (feat. Rael & MC Jvila)',3,3),
(N'Eh Noiz Ki Tá',N'Eh Noiz Ki Tá',5,6),(N'Eh Noiz Ki Tá',N'Conta Forrada (feat. MC Tuto)',5,2),
(N'Eh Noiz Ki Tá',N'XT-2',5,6),(N'Eh Noiz Ki Tá',N'5 Letras (feat. MC Kadu & MC Neguinho do Kaxeta)',3,6),
(N'Eh Noiz Ki Tá',N'O Que Eu Quero Pro Mundo',3,4),(N'Eh Noiz Ki Tá',N'Sem Sentir Saudade (feat. MC Rah & Vulgo FK)',5,5),
(N'Eh Noiz Ki Tá',N'Cifrão (feat. AJULIACOSTA)',5,6),(N'Eh Noiz Ki Tá',N'Sal Grosso (feat. MC Cebezinho & MC Paulin da Capital)',5,6),
(N'Eh Noiz Ki Tá',N'Sinceridade (feat. MC Cabelinho)',3,4),(N'Eh Noiz Ki Tá',N'Bloco de Notas (feat. MC Kako)',3,3),
(N'Eh Noiz Ki Tá',N'Limite do Extremo (feat. Major RD)',3,6),(N'Eh Noiz Ki Tá',N'Aston Martin (feat. KayBlack)',3,6),
(N'Eh Noiz Ki Tá',N'Sede de Vencer (feat. Ferrugem)',1,2),
(N'ALMA IMORTAL',N'Sonhos',5,4),(N'ALMA IMORTAL',N'Lua por Lua',5,4),
(N'ALMA IMORTAL',N'Como Estava Imaginando',5,3),(N'ALMA IMORTAL',N'Um Aprendiz e Suas Cicatrizes',3,4),
(N'ALMA IMORTAL',N'1 Esperto e 1 Otário',3,4),(N'ALMA IMORTAL',N'Mar de Pirata',5,4),
(N'ALMA IMORTAL',N'Modificar',5,4);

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

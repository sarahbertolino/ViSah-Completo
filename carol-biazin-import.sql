-- Importa os álbuns de Carol Biazin no catálogo do ViSah.
-- Cria a artista caso ainda não exista.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
-- Beijo de Judas informa somente o ano; 1º de janeiro é usado como data técnica.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int;
DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'No Escuro, Quem É Você?', '20250523'),
(N'REVERSA', '20230201'),
(N'Beijo de Judas', '20210101');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreName nvarchar(80), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'No Escuro, Quem É Você?',N'SOU DO MUNDO',N'Pop',N'Alegre'),
(N'No Escuro, Quem É Você?',N'Aurora (Interlúdio)',N'R&B',N'Relax'),
(N'No Escuro, Quem É Você?',N'dilemas da vida moderna',N'Pop',N'Profundo'),
(N'No Escuro, Quem É Você?',N'Que Pecado! (feat. Ebony)',N'Rap',N'Dançante'),
(N'No Escuro, Quem É Você?',N'TE AMO SEM CULPA',N'Pop',N'Profundo'),
(N'No Escuro, Quem É Você?',N'AMAReSÓ',N'R&B',N'Profundo'),
(N'No Escuro, Quem É Você?',N'Códigos',N'Pop',N'Dançante'),
(N'No Escuro, Quem É Você?',N'um amor calmo',N'R&B',N'Relax'),
(N'No Escuro, Quem É Você?',N'Sou tão insegura',N'Pop',N'Triste'),
(N'No Escuro, Quem É Você?',N'BAGUNÇA',N'Pop',N'Dançante'),
(N'No Escuro, Quem É Você?',N'as coisas mais simples',N'R&B',N'Profundo'),
(N'No Escuro, Quem É Você?',N'terra de ninguém (feat. Vitor Kley)',N'Pop',N'Profundo'),
(N'No Escuro, Quem É Você?',N'Menina do Interior',N'Pop',N'Alegre'),
(N'No Escuro, Quem É Você?',N'(Não) Quero Me Apaixonar',N'Pop',N'Triste'),
(N'No Escuro, Quem É Você?',N'Low Profile',N'R&B',N'Relax'),
(N'No Escuro, Quem É Você?',N'1697',N'Pop',N'Profundo'),
(N'No Escuro, Quem É Você?',N'Tr*nsANte',N'Pop',N'Profundo'),
(N'No Escuro, Quem É Você?',N'Corações de Pedra (feat. Duquesa)',N'Rap',N'Dançante'),
(N'No Escuro, Quem É Você?',N'Amor Traumatizado',N'R&B',N'Triste'),
(N'No Escuro, Quem É Você?',N'"Casula"',N'Pop',N'Profundo'),
(N'No Escuro, Quem É Você?',N'Você',N'R&B',N'Profundo'),
(N'No Escuro, Quem É Você?',N'Conversei Com Deus',N'Pop',N'Profundo'),
(N'REVERSA',N'ASREVER',N'Pop',N'Dançante'),
(N'REVERSA',N'MALA MEMO',N'Pop',N'Dançante'),
(N'REVERSA',N'BRINCA COM A...',N'Pop',N'Dançante'),
(N'REVERSA',N'GAROTA INFERNAL',N'Pop',N'Dançante'),
(N'REVERSA',N'GLITTER',N'Pop',N'Alegre'),
(N'REVERSA',N'EX NÃO AMA',N'Pop',N'Dançante'),
(N'REVERSA',N'DESSA VEZ NÃO',N'R&B',N'Triste'),
(N'REVERSA',N'INÍCIO DO FIM',N'R&B',N'Triste'),
(N'REVERSA',N'POUCO',N'Pop',N'Profundo'),
(N'REVERSA',N'CAOS PERFEITO',N'Pop',N'Dançante'),
(N'REVERSA',N'PLAYLIST DE SEXO',N'R&B',N'Dançante'),
(N'REVERSA',N'BACARDI',N'Pop',N'Dançante'),
(N'REVERSA',N'MENTA COM CHÁ 30/03',N'R&B',N'Relax'),
(N'REVERSA',N'FICA PRO CAFÉ',N'R&B',N'Profundo'),
(N'Beijo de Judas',N'Beijo De Judas',N'Pop',N'Dançante'),
(N'Beijo de Judas',N'Louca',N'Pop',N'Dançante'),
(N'Beijo de Judas',N'Tentação (feat. Luísa Sonza)',N'Pop',N'Dançante'),
(N'Beijo de Judas',N'Tatuagem',N'R&B',N'Profundo'),
(N'Beijo de Judas',N'Frank Ocean',N'R&B',N'Relax'),
(N'Beijo de Judas',N'Sempre Que Der (feat. Vitão)',N'Pop',N'Profundo'),
(N'Beijo de Judas',N'Inveja',N'Pop',N'Profundo'),
(N'Beijo de Judas',N'Raio X (feat. Dilsinho)',N'Pop',N'Dançante'),
(N'Beijo de Judas',N'Desgrama',N'Pop',N'Dançante'),
(N'Beijo de Judas',N'Rolê (feat. Gloria Groove)',N'Pop',N'Dançante');

DECLARE @Genres TABLE (Name nvarchar(80), Id int);
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @ArtistId=Id FROM dbo.Artists WHERE Name IN (N'Carol Biazin',N'Carol Biazin ');
IF @ArtistId IS NULL
BEGIN
    INSERT INTO dbo.Artists (Name,Biography,PhotoUrl,PlayCount)
    VALUES (N'Carol Biazin',NULL,NULL,0);
    SET @ArtistId=CONVERT(int,SCOPE_IDENTITY());
END;

INSERT INTO @Genres (Name,Id)
SELECT Name,Id FROM dbo.Genres WHERE Name IN (N'Pop',N'R&B',N'Rap');
IF (SELECT COUNT(*) FROM @Genres) <> 3 THROW 50002, 'Falta um ou mais gêneros necessários no banco.', 1;

INSERT INTO @Moods (Name,Id)
SELECT Name,Id FROM dbo.Moods WHERE Name IN (N'Alegre',N'Relax',N'Profundo',N'Dançante',N'Triste');
IF (SELECT COUNT(*) FROM @Moods) <> 5 THROW 50003, 'Falta um ou mais moods necessários no banco.', 1;

INSERT INTO dbo.Albums (Title,ArtistId,ReleaseDate,CoverUrl,CoverPublicId)
SELECT a.Title,@ArtistId,a.ReleaseDate,NULL,NULL FROM @Albums a
WHERE NOT EXISTS (SELECT 1 FROM dbo.Albums x WHERE x.ArtistId=@ArtistId AND x.Title=a.Title);

INSERT INTO dbo.Tracks (Title,ArtistId,AlbumId,GenreId,MoodId,DurationSeconds,AudioUrl,AudioPublicId,CoverUrl,CoverPublicId,CreatedAt,PlayCount)
SELECT t.Title,@ArtistId,a.Id,g.Id,m.Id,180,NULL,NULL,NULL,NULL,SYSUTCDATETIME(),0
FROM @Tracks t
JOIN dbo.Albums a ON a.ArtistId=@ArtistId AND a.Title=t.AlbumTitle
JOIN @Genres g ON g.Name=t.GenreName
JOIN @Moods m ON m.Name=t.MoodName
WHERE NOT EXISTS (SELECT 1 FROM dbo.Tracks x WHERE x.ArtistId=@ArtistId AND x.AlbumId=a.Id AND x.Title=t.Title);
COMMIT TRANSACTION;

SELECT a.Title AS Album,COUNT(t.Id) AS Faixas,a.ReleaseDate,COUNT(DISTINCT t.GenreId) AS Generos
FROM dbo.Albums a LEFT JOIN dbo.Tracks t ON t.AlbumId=a.Id
WHERE a.ArtistId=@ArtistId AND a.Title IN (SELECT Title FROM @Albums)
GROUP BY a.Title,a.ReleaseDate ORDER BY a.Title;

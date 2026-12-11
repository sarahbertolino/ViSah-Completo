USE [ViSahDB];
GO

-- Importa três álbuns clássicos da Xuxa no catálogo do ViSah.
-- Reaproveita a artista, gêneros, moods, álbuns e faixas se já existirem.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int;
DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Xou da Xuxa', '19860101'),
(N'Xegundo Xou da Xuxa', '19870101'),
(N'Xou da Xuxa 3', '19880101');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreName nvarchar(80), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Xou da Xuxa',N'Doce Mel (Bom Estar Com Você)',N'Infantil',N'Alegre'),
(N'Xou da Xuxa',N'Turma da Xuxa',N'Infantil',N'Alegre'),
(N'Xou da Xuxa',N'Peter Pan',N'Infantil',N'Alegre'),
(N'Xou da Xuxa',N'Garoto Problema',N'Pop',N'Alegre'),
(N'Xou da Xuxa',N'Meu Cãozinho Xuxo',N'Infantil',N'Alegre'),
(N'Xou da Xuxa',N'She-ra',N'Pop',N'Dançante'),
(N'Xou da Xuxa',N'Amiguinha Xuxa',N'Infantil',N'Alegre'),
(N'Xou da Xuxa',N'Meu Cavalo Frankstein',N'Infantil',N'Alegre'),
(N'Xou da Xuxa',N'Quem Qué Pão',N'Infantil',N'Alegre'),
(N'Xou da Xuxa',N'Miragem Viagem (Black Orchid)',N'Pop',N'Relax'),
(N'Xegundo Xou da Xuxa',N'Festa do Estica e Puxa',N'Infantil',N'Dançante'),
(N'Xegundo Xou da Xuxa',N'Hey Mickey',N'Pop',N'Dançante'),
(N'Xegundo Xou da Xuxa',N'Feliz',N'Infantil',N'Alegre'),
(N'Xegundo Xou da Xuxa',N'O Circo',N'Infantil',N'Alegre'),
(N'Xegundo Xou da Xuxa',N'Banda da Xuxa',N'Infantil',N'Alegre'),
(N'Xegundo Xou da Xuxa',N'Croc Croc',N'Infantil',N'Alegre'),
(N'Xegundo Xou da Xuxa',N'Campeão',N'Infantil',N'Alegre'),
(N'Xegundo Xou da Xuxa',N'Rambo',N'Pop',N'Dançante'),
(N'Xegundo Xou da Xuxa',N'Quem Quiser Que Conte Outra',N'Infantil',N'Alegre'),
(N'Xegundo Xou da Xuxa',N'Aquecendo (Ginástica)',N'Infantil',N'Dançante'),
(N'Xegundo Xou da Xuxa',N'Comigo Ninguém Pode',N'Pop',N'Alegre'),
(N'Xegundo Xou da Xuxa',N'Dodói Neném',N'Infantil',N'Alegre'),
(N'Xegundo Xou da Xuxa',N'Rexeita da Xuxa',N'Infantil',N'Alegre'),
(N'Xegundo Xou da Xuxa',N'Nós Somos o Amanhã',N'Infantil',N'Alegre'),
(N'Xou da Xuxa 3',N'Ilariê',N'Infantil',N'Dançante'),
(N'Xou da Xuxa 3',N'Bombom',N'Infantil',N'Alegre'),
(N'Xou da Xuxa 3',N'O Praga É Uma Praga',N'Infantil',N'Alegre'),
(N'Xou da Xuxa 3',N'Xuxerife',N'Infantil',N'Alegre'),
(N'Xou da Xuxa 3',N'Beijinhos Estalados',N'Infantil',N'Alegre'),
(N'Xou da Xuxa 3',N'Coração Criança',N'Infantil',N'Alegre'),
(N'Xou da Xuxa 3',N'Brincar de Índio',N'Infantil',N'Dançante'),
(N'Xou da Xuxa 3',N'Dança da Xuxa',N'Infantil',N'Dançante'),
(N'Xou da Xuxa 3',N'Eu Não',N'Pop',N'Alegre'),
(N'Xou da Xuxa 3',N'Abecedário da Xuxa',N'Infantil',N'Alegre'),
(N'Xou da Xuxa 3',N'Arco-íris',N'Infantil',N'Alegre'),
(N'Xou da Xuxa 3',N'Apolo',N'Infantil',N'Alegre'),
(N'Xou da Xuxa 3',N'Viver',N'Pop',N'Relax');

DECLARE @Genres TABLE (Name nvarchar(80), Id int);
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @ArtistId=Id FROM dbo.Artists WHERE Name IN (N'Xuxa',N'Xuxa Meneghel');
IF @ArtistId IS NULL
BEGIN
    INSERT INTO dbo.Artists (Name,Biography,PhotoUrl,PlayCount)
    VALUES (N'Xuxa',NULL,NULL,0);
    SET @ArtistId=CONVERT(int,SCOPE_IDENTITY());
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Genres WHERE Name=N'Infantil')
    INSERT INTO dbo.Genres (Name) VALUES (N'Infantil');

INSERT INTO @Genres (Name,Id)
SELECT Name,Id FROM dbo.Genres WHERE Name IN (N'Infantil',N'Pop');
IF (SELECT COUNT(*) FROM @Genres) <> 2 THROW 50002, 'Falta um ou mais gêneros necessários no banco.', 1;

INSERT INTO @Moods (Name,Id)
SELECT Name,Id FROM dbo.Moods WHERE Name IN (N'Alegre',N'Relax',N'Dançante');
IF (SELECT COUNT(*) FROM @Moods) <> 3 THROW 50003, 'Falta um ou mais moods necessários no banco.', 1;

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
GROUP BY a.Title,a.ReleaseDate ORDER BY a.ReleaseDate DESC;


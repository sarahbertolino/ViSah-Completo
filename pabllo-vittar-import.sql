-- Importa os álbuns de Pabllo Vittar no catálogo do ViSah.
-- Cria o artista e o gênero Forró caso ainda não existam.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int;
DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Batidão Tropical Vol. 2', '20240409'),
(N'Noitada', '20230208'),
(N'Batidão Tropical', '20210624');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), GenreName nvarchar(80), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Batidão Tropical Vol. 2',N'Pra Te Esquecer',N'Forró',N'Triste'),
(N'Batidão Tropical Vol. 2',N'Idiota',N'Forró',N'Triste'),
(N'Batidão Tropical Vol. 2',N'Pede Pra Eu Ficar (Listen To Your Heart)',N'Pop',N'Profundo'),
(N'Batidão Tropical Vol. 2',N'Rubi (feat. Will Love)',N'Pop',N'Dançante'),
(N'Batidão Tropical Vol. 2',N'São Amores',N'Forró',N'Alegre'),
(N'Batidão Tropical Vol. 2',N'Me Usa',N'Forró',N'Dançante'),
(N'Batidão Tropical Vol. 2',N'Não Vou Te Deixar (I Will Never Let You Go) (feat. Gaby Amarantos)',N'Forró',N'Profundo'),
(N'Batidão Tropical Vol. 2',N'Falta Coragem (feat. Taty Girl)',N'Forró',N'Triste'),
(N'Batidão Tropical Vol. 2',N'Set Me Free',N'Pop',N'Dançante'),
(N'Batidão Tropical Vol. 2',N'Nas Ondas do Rádio',N'Forró',N'Alegre'),
(N'Batidão Tropical Vol. 2',N'Ai Ai Ai Mega Príncipe',N'Forró',N'Dançante'),
(N'Batidão Tropical Vol. 2',N'Não Desligue o Telefone (feat. Maderito)',N'Forró',N'Profundo'),
(N'Batidão Tropical Vol. 2',N'Planeta de Cores (feat. Forró Real & Mara Pavanelly)',N'Forró',N'Alegre'),
(N'Batidão Tropical Vol. 2',N'Hoje à Noite (Alone) (feat. Nattan)',N'Pop',N'Profundo'),
(N'Noitada',N'Noitada Intro',N'Pop',N'Dançante'),
(N'Noitada',N'Ameianoite (with Gloria Groove)',N'Pop',N'Dançante'),
(N'Noitada',N'Descontrolada (with MC Carol)',N'Funk',N'Dançante'),
(N'Noitada',N'Calma Amiga Interlude (with Anitta & DJ Ramemes)',N'Pop',N'Dançante'),
(N'Noitada',N'Balinha de Coração (with Anitta)',N'Pop',N'Dançante'),
(N'Noitada',N'Cadeado',N'Pop',N'Profundo'),
(N'Noitada',N'Derretida',N'Pop',N'Profundo'),
(N'Noitada',N'Penetra (with O Kannalha)',N'Funk',N'Dançante'),
(N'Noitada',N'Apetitosa (with MC Tchelinho & DJ Tonias)',N'Funk',N'Dançante'),
(N'Noitada',N'Culpa do Cupido',N'Pop',N'Profundo'),
(N'Noitada',N'After',N'Pop',N'Dançante'),
(N'Batidão Tropical',N'Ama Sofre Chora',N'Pop',N'Dançante'),
(N'Batidão Tropical',N'Triste com T',N'Pop',N'Triste'),
(N'Batidão Tropical',N'A Lua',N'Forró',N'Profundo'),
(N'Batidão Tropical',N'Ânsia',N'Pop',N'Profundo'),
(N'Batidão Tropical',N'Apaixonada',N'Forró',N'Profundo'),
(N'Batidão Tropical',N'Ultra Som',N'Forró',N'Dançante'),
(N'Batidão Tropical',N'Zap Zum',N'Forró',N'Dançante'),
(N'Batidão Tropical',N'Louca',N'Forró',N'Dançante'),
(N'Batidão Tropical',N'Bang Bang',N'Forró',N'Dançante');

DECLARE @Genres TABLE (Name nvarchar(80), Id int);
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @ArtistId=Id FROM dbo.Artists WHERE Name IN (N'Pabllo Vittar', N'Pablo Vittar');
IF @ArtistId IS NULL
BEGIN
    INSERT INTO dbo.Artists (Name, Biography, PhotoUrl, PlayCount)
    VALUES (N'Pabllo Vittar', NULL, NULL, 0);
    SET @ArtistId=CONVERT(int, SCOPE_IDENTITY());
END;

IF NOT EXISTS (SELECT 1 FROM dbo.Genres WHERE Name=N'Forró')
    INSERT INTO dbo.Genres (Name) VALUES (N'Forró');

INSERT INTO @Genres (Name,Id)
SELECT Name,Id FROM dbo.Genres WHERE Name IN (N'Pop',N'Funk',N'Forró');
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

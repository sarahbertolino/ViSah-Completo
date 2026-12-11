-- Importa os álbuns de Urias no catálogo do ViSah.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name IN (N'Urias', N'Urías'));
IF @ArtistId IS NULL THROW 50001, 'Artista Urias não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'CARRANCA', '20250930'),
(N'HER MIND', '20230427'),
(N'FÚRIA', '20220114');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'CARRANCA',N'AURA',N'Profundo'),
(N'CARRANCA',N'DEUS',N'Profundo'),
(N'CARRANCA',N'VONTADE DE VOCÊ',N'Profundo'),
(N'CARRANCA',N'PELIGROSA',N'Dançante'),
(N'CARRANCA',N'SÓ VOCÊ',N'Profundo'),
(N'CARRANCA',N'SEU NOME',N'Profundo'),
(N'CARRANCA',N'CARRANCA',N'Profundo'),
(N'CARRANCA',N'NÃO TENHO MEDO',N'Alegre'),
(N'CARRANCA',N'PÉ NO CHÃO',N'Profundo'),
(N'CARRANCA',N'FORÇA',N'Alegre'),
(N'CARRANCA',N'ALMA',N'Profundo'),
(N'HER MIND',N'CUNT',N'Dançante'),
(N'HER MIND',N'NEO PROTOCOL',N'Dançante'),
(N'HER MIND',N'LAURYN',N'Profundo'),
(N'HER MIND',N'BLOSSOM',N'Relax'),
(N'HER MIND',N'ULTIMATO',N'Dançante'),
(N'HER MIND',N'SUAVE',N'Relax'),
(N'HER MIND',N'MILES',N'Profundo'),
(N'HER MIND',N'SOBRE MIM',N'Profundo'),
(N'HER MIND',N'QUEM?',N'Profundo'),
(N'HER MIND',N'WAY TO GO',N'Alegre'),
(N'HER MIND',N'HER MIND',N'Profundo'),
(N'HER MIND',N'AT LEAST I''M PRETTY',N'Alegre'),
(N'FÚRIA',N'Intro',N'Profundo'),
(N'FÚRIA',N'Foi Mal',N'Alegre'),
(N'FÚRIA',N'Peligrosa',N'Dançante'),
(N'FÚRIA',N'Racha',N'Dançante'),
(N'FÚRIA',N'Cadela',N'Dançante'),
(N'FÚRIA',N'Maza',N'Dançante'),
(N'FÚRIA',N'Classic',N'Dançante'),
(N'FÚRIA',N'É Tudo Meu',N'Alegre'),
(N'FÚRIA',N'Tanto Faz',N'Alegre'),
(N'FÚRIA',N'Diaba',N'Dançante'),
(N'FÚRIA',N'Onda',N'Dançante'),
(N'FÚRIA',N'Explícito',N'Dançante'),
(N'FÚRIA',N'Fúria',N'Dançante');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'Rap';
IF @GenreId IS NULL THROW 50002, 'Gênero Rap não encontrado no banco.', 1;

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

SELECT a.Title AS Album, COUNT(t.Id) AS Faixas, a.CoverUrl AS Capa,
       COUNT(DISTINCT t.GenreId) AS Generos,
       MAX(CASE WHEN t.AudioUrl IS NOT NULL THEN 1 ELSE 0 END) AS TemAudio
FROM dbo.Albums a LEFT JOIN dbo.Tracks t ON t.AlbumId=a.Id
WHERE a.ArtistId=@ArtistId AND a.Title IN (SELECT Title FROM @Albums)
GROUP BY a.Title, a.CoverUrl
ORDER BY a.Title;

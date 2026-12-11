-- Importa os álbuns de Tokio DK no catálogo do ViSah.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name IN (N'Tokio DK', N'TokioDK', N'tokiodk'));
IF @ArtistId IS NULL THROW 50001, 'Artista Tokio DK não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)', '20261105'),
(N'TESTEMUNHAS DE TOKIODK', '20241031'),
(N'ANTI-HERÓI', '20221118');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'INTRO (1º ATO)',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'DISCURSO DO GRAMMY',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'NEM ERA PRA EU TÁ AQUI (Deus Que Me Escolheu)',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'VENOM',N'Dançante'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'AMOR BANDIDO (feat. Maui)',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'IMPERADOR',N'Dançante'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'KIM KARDASHIAN',N'Dançante'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'KEN CARSON',N'Dançante'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'QUEM É VOCÊ¿',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'CORAÇÃO NEGRO',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'VIDA SIMPLES',N'Relax'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'INTERLÚDIO (2º Ato)',N'Relax'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'ELEVADOR (feat. Jenni Rocha & Nemésio Skillz)',N'Dançante'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'MEU AMOR É SEU (feat. Jenni Rocha)',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'PODE ME LIGAR (feat. Carla Sol)',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'CICLO ENCERRADO',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'PRECISO TE ESQUECER (feat. Vulgo FK)',N'Triste'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'GÊNIO INDOMÁVEL (feat. Anchietx)',N'Dançante'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'ANJO REBELDE',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'INTERLÚDIO (PROTAGONISMO)',N'Relax'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'FDS A MÍDIA',N'Dançante'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'DESFILE BÉLICO',N'Dançante'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'TODAS AS VEZES (feat. MC Hariel)',N'Profundo'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'CHEGOU O DIA (feat. Brutos & meLLo)',N'Alegre'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'IMPOSSÍVEL (feat. MC Jvila)',N'Dançante'),
(N'ESTILHAÇOS DE UM ANJO REBELDE (COMPLETO)',N'CARA TEIMOSO (SAMPLE: SE EU QUISER FALAR COM DEUS)',N'Profundo'),
(N'TESTEMUNHAS DE TOKIODK',N'(intro)',N'Relax'),
(N'TESTEMUNHAS DE TOKIODK',N'gênesis',N'Profundo'),
(N'TESTEMUNHAS DE TOKIODK',N'vapor triple black',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'testemunhas de tokiodk (feat. Tz da Coronel)',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'250 por rota (feat. BK'')',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'versão do vilão',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'pq fui me envolver',N'Profundo'),
(N'TESTEMUNHAS DE TOKIODK',N'nossa música (feat. Juyè)',N'Profundo'),
(N'TESTEMUNHAS DE TOKIODK',N'fucklove (feat. Leviano)',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'tratamento de ódio (interlúdio)',N'Profundo'),
(N'TESTEMUNHAS DE TOKIODK',N'gênios (feat. Raflow & L7NNON)',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'zendaya (feat. Sain & 2ZDinizz)',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'hannah montana (feat. ABRONCA)',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'só tu faz assim',N'Profundo'),
(N'TESTEMUNHAS DE TOKIODK',N'para de fingir',N'Profundo'),
(N'TESTEMUNHAS DE TOKIODK',N'SKYLINE (feat. Major RD)',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'100k (feat. Kaian)',N'Dançante'),
(N'TESTEMUNHAS DE TOKIODK',N'wandinha (faixa bônus) (feat. L7NNON)',N'Dançante'),
(N'ANTI-HERÓI',N'Antiheroi',N'Profundo'),
(N'ANTI-HERÓI',N'Final da Liberta',N'Alegre'),
(N'ANTI-HERÓI',N'Donda de Boteco',N'Dançante'),
(N'ANTI-HERÓI',N'Gisele Bitch',N'Dançante'),
(N'ANTI-HERÓI',N'Vilão',N'Dançante'),
(N'ANTI-HERÓI',N'Leão ou Presa (feat. BOMCOF)',N'Dançante'),
(N'ANTI-HERÓI',N'3AM',N'Relax'),
(N'ANTI-HERÓI',N'Again',N'Profundo'),
(N'ANTI-HERÓI',N'Dia de Baile',N'Dançante'),
(N'ANTI-HERÓI',N'Farejador',N'Dançante');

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

SELECT a.Title AS Album, COUNT(t.Id) AS Faixas, a.ReleaseDate, a.CoverUrl AS Capa,
       COUNT(DISTINCT t.GenreId) AS Generos,
       MAX(CASE WHEN t.AudioUrl IS NOT NULL THEN 1 ELSE 0 END) AS TemAudio
FROM dbo.Albums a LEFT JOIN dbo.Tracks t ON t.AlbumId=a.Id
WHERE a.ArtistId=@ArtistId AND a.Title IN (SELECT Title FROM @Albums)
GROUP BY a.Title, a.ReleaseDate, a.CoverUrl
ORDER BY a.Title;

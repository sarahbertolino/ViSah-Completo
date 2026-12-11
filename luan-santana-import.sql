-- Importa os álbuns do Luan Santana no catálogo do ViSah.
-- Cria o gênero Sertanejo caso ainda não exista.
-- Capas e arquivos de áudio ficam vazios para edição posterior.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name IN (N'Luan Santana', N'Luan santana'));
IF @ArtistId IS NULL THROW 50001, 'Artista Luan Santana não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Registro Histórico (Ao Vivo)', '20251218'),
(N'LUAN AO VIVO NA LUA', '20250213'),
(N'Luan City 2.0 (Ao Vivo)', '20231109');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Registro Histórico (Ao Vivo)',N'Te Vivo (Prelúdio)',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Meteoro',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Adrenalina',N'Dançante'),
(N'Registro Histórico (Ao Vivo)',N'Nega',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Você Não Sabe o Que É Amor',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Química do Amor',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Acordando o Prédio',N'Dançante'),
(N'Registro Histórico (Ao Vivo)',N'Eu, Você, o Mar e Ela',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Cê Topa',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Sogrão Caprichou',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Garotas Não Merecem Chorar',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Voar Outra Vez',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Chuva de Arroz',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Aqui É o Seu Lugar',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Água com Açúcar',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Te Esperando',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Somos Apenas Um',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Não Era Pra Ser',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Tanto Faz',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Parede Branca',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Pra Você Lembrar de Mim',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Moça Chique',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Escreve Aí',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Ilha',N'Relax'),
(N'Registro Histórico (Ao Vivo)',N'Cantada',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'As Lembranças Vão na Mala',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Um Beijo',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Amar Não É Pecado',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Tô de Cara',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Mesmo Sem Estar',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Você de Mim Não Sai',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Boa Memória',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Sinais',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Café com Leite',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Incondicional',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Jogo do Amor',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Falando Sério',N'Triste'),
(N'Registro Histórico (Ao Vivo)',N'Faz de Conta',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Meu Destino',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Sempre Com Você',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Promete',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Palácios e Castelos',N'Profundo'),
(N'Registro Histórico (Ao Vivo)',N'Vou Voar',N'Alegre'),
(N'Registro Histórico (Ao Vivo)',N'Um Brinde ao Nosso Amor',N'Alegre'),
(N'LUAN AO VIVO NA LUA',N'Aluga-se',N'Dançante'),
(N'LUAN AO VIVO NA LUA',N'Dona',N'Alegre'),
(N'LUAN AO VIVO NA LUA',N'Chuva ou Choro',N'Triste'),
(N'LUAN AO VIVO NA LUA',N'Violão',N'Relax'),
(N'LUAN AO VIVO NA LUA',N'Parece',N'Profundo'),
(N'LUAN AO VIVO NA LUA',N'Clone',N'Dançante'),
(N'LUAN AO VIVO NA LUA',N'Sedutor',N'Dançante'),
(N'LUAN AO VIVO NA LUA',N'Meia Noite a Seis',N'Dançante'),
(N'LUAN AO VIVO NA LUA',N'Certeza',N'Profundo'),
(N'LUAN AO VIVO NA LUA',N'Se Arrependimento Matasse',N'Triste'),
(N'LUAN AO VIVO NA LUA',N'Coisas Que Eu Não Vou Deixar De Ter',N'Profundo'),
(N'LUAN AO VIVO NA LUA',N'Decidida a Me Esquecer',N'Triste'),
(N'LUAN AO VIVO NA LUA',N'Eles Estavam Certos',N'Triste'),
(N'Luan City 2.0 (Ao Vivo)',N'DEUS É MUITO BOM',N'Alegre'),
(N'Luan City 2.0 (Ao Vivo)',N'MULHER SEGURA',N'Alegre'),
(N'Luan City 2.0 (Ao Vivo)',N'MEIO TERMO',N'Profundo'),
(N'Luan City 2.0 (Ao Vivo)',N'AMBIENTE ERRADO',N'Triste'),
(N'Luan City 2.0 (Ao Vivo)',N'SEM SENTIMENTO',N'Triste'),
(N'Luan City 2.0 (Ao Vivo)',N'ME DESBLOQUEIA AÍ',N'Alegre'),
(N'Luan City 2.0 (Ao Vivo)',N'CALVIN KLEIN',N'Dançante'),
(N'Luan City 2.0 (Ao Vivo)',N'E AÍ',N'Alegre'),
(N'Luan City 2.0 (Ao Vivo)',N'VIDA NOTURNA',N'Dançante'),
(N'Luan City 2.0 (Ao Vivo)',N'Hype',N'Dançante'),
(N'Luan City 2.0 (Ao Vivo)',N'PROCURA-SE',N'Profundo'),
(N'Luan City 2.0 (Ao Vivo)',N'REFLETINDO MÁGOA',N'Triste'),
(N'Luan City 2.0 (Ao Vivo)',N'TUDO O QUE EU QUERIA',N'Profundo'),
(N'Luan City 2.0 (Ao Vivo)',N'HINO DOS SOLTEIROS',N'Alegre'),
(N'Luan City 2.0 (Ao Vivo)',N'AMIGA DE EX MINHA',N'Dançante'),
(N'Luan City 2.0 (Ao Vivo)',N'SOLTEIRA ENRUSTIDA',N'Alegre'),
(N'Luan City 2.0 (Ao Vivo)',N'CARREGADOR',N'Profundo'),
(N'Luan City 2.0 (Ao Vivo)',N'TÍMIDA',N'Profundo'),
(N'Luan City 2.0 (Ao Vivo)',N'POUCO BEIJO, MUITO GELO',N'Dançante'),
(N'Luan City 2.0 (Ao Vivo)',N'VAI CHORAR NO CARRO',N'Triste'),
(N'Luan City 2.0 (Ao Vivo)',N'SAUDADE IMPERCEPTÍVEL',N'Triste');

DECLARE @GenreId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
IF NOT EXISTS (SELECT 1 FROM dbo.Genres WHERE Name=N'Sertanejo')
    INSERT INTO dbo.Genres (Name) VALUES (N'Sertanejo');
SELECT TOP (1) @GenreId = Id FROM dbo.Genres WHERE Name = N'Sertanejo';

INSERT INTO @Moods (Name, Id)
SELECT Name, Id FROM dbo.Moods
WHERE Name IN (N'Alegre', N'Relax', N'Profundo', N'Dançante', N'Triste');
IF (SELECT COUNT(*) FROM @Moods) <> 5 THROW 50002, 'Falta um ou mais moods necessários no banco.', 1;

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

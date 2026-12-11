-- Importação dos álbuns de My Chemical Romance para o ViSahDB.
-- Cria o gênero Rock caso ainda não exista.
-- Capas e áudios ficam vazios para serem adicionados depois.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name = N'My Chemical Romance');
IF @ArtistId IS NULL THROW 50001, 'Artista My Chemical Romance não encontrado.', 1;

DECLARE @Albums TABLE (Title nvarchar(160), ReleaseDate date);
INSERT INTO @Albums VALUES
(N'Danger Days: The True Lives of the Fabulous Killjoys', '20101122'),
(N'The Black Parade', '20061023'),
(N'Three Cheers for Sweet Revenge', '20040608');

DECLARE @Tracks TABLE (AlbumTitle nvarchar(160), Title nvarchar(160), MoodName nvarchar(80));
INSERT INTO @Tracks VALUES
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Look Alive, Sunshine',N'Relax'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Na Na Na (Na Na Na Na Na Na Na Na Na)',N'Dançante'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Bulletproof Heart',N'Dançante'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'SING',N'Dançante'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Planetary (GO!)',N'Dançante'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'The Only Hope for Me Is You',N'Profundo'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Jet-Star and the Kobra Kid / Traffic Report',N'Relax'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Party Poison',N'Dançante'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Save Yourself, I''ll Hold Them Back',N'Dançante'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'S/C/A/R/E/C/R/O/W',N'Profundo'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Summertime',N'Relax'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'DESTROYA',N'Dançante'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'The Kids from Yesterday',N'Profundo'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Goodnite, Dr. Death',N'Profundo'),
(N'Danger Days: The True Lives of the Fabulous Killjoys',N'Vampire Money',N'Dançante'),
(N'The Black Parade',N'The End.',N'Profundo'),
(N'The Black Parade',N'Dead!',N'Dançante'),
(N'The Black Parade',N'This Is How I Disappear',N'Profundo'),
(N'The Black Parade',N'The Sharpest Lives',N'Dançante'),
(N'The Black Parade',N'Welcome to the Black Parade',N'Profundo'),
(N'The Black Parade',N'I Don''t Love You',N'Triste'),
(N'The Black Parade',N'House of Wolves',N'Dançante'),
(N'The Black Parade',N'Cancer',N'Triste'),
(N'The Black Parade',N'Mama',N'Dançante'),
(N'The Black Parade',N'Sleep',N'Triste'),
(N'The Black Parade',N'Teenagers',N'Dançante'),
(N'The Black Parade',N'Disenchanted',N'Triste'),
(N'The Black Parade',N'Famous Last Words',N'Alegre'),
(N'The Black Parade',N'Blood (Hidden Track)',N'Profundo'),
(N'Three Cheers for Sweet Revenge',N'Helena',N'Profundo'),
(N'Three Cheers for Sweet Revenge',N'Give ''Em Hell, Kid',N'Dançante'),
(N'Three Cheers for Sweet Revenge',N'To the End',N'Dançante'),
(N'Three Cheers for Sweet Revenge',N'You Know What They Do to Guys Like Us in Prison',N'Dançante'),
(N'Three Cheers for Sweet Revenge',N'I''m Not Okay (I Promise)',N'Alegre'),
(N'Three Cheers for Sweet Revenge',N'The Ghost of You',N'Triste'),
(N'Three Cheers for Sweet Revenge',N'The Jetset Life Is Gonna Kill You',N'Dançante'),
(N'Three Cheers for Sweet Revenge',N'Interlude',N'Relax'),
(N'Three Cheers for Sweet Revenge',N'Thank You for the Venom',N'Dançante'),
(N'Three Cheers for Sweet Revenge',N'Hang ''Em High',N'Dançante'),
(N'Three Cheers for Sweet Revenge',N'It''s Not a Fashion Statement, It''s a Deathwish',N'Triste'),
(N'Three Cheers for Sweet Revenge',N'Cemetery Drive',N'Triste'),
(N'Three Cheers for Sweet Revenge',N'I Never Told You What I Do for a Living',N'Profundo');

DECLARE @RockId int;
DECLARE @Moods TABLE (Name nvarchar(80), Id int);

BEGIN TRANSACTION;
SELECT TOP (1) @RockId = Id FROM dbo.Genres WHERE Name = N'Rock';
IF @RockId IS NULL
BEGIN
    INSERT INTO dbo.Genres (Name) VALUES (N'Rock');
    SET @RockId = CONVERT(int, SCOPE_IDENTITY());
END;

INSERT INTO @Moods (Name, Id)
SELECT Name, Id FROM dbo.Moods WHERE Name IN (N'Alegre', N'Relax', N'Profundo', N'Triste', N'Dançante');
IF (SELECT COUNT(*) FROM @Moods) <> 5 THROW 50002, 'Falta um ou mais moods necessários no banco.', 1;

INSERT INTO dbo.Albums (Title, ArtistId, ReleaseDate, CoverUrl, CoverPublicId)
SELECT a.Title, @ArtistId, a.ReleaseDate, NULL, NULL
FROM @Albums a
WHERE NOT EXISTS (SELECT 1 FROM dbo.Albums x WHERE x.ArtistId=@ArtistId AND x.Title=a.Title);

INSERT INTO dbo.Tracks (Title, ArtistId, AlbumId, GenreId, MoodId, DurationSeconds, AudioUrl, AudioPublicId, CoverUrl, CoverPublicId, CreatedAt, PlayCount)
SELECT t.Title, @ArtistId, a.Id, @RockId, m.Id, 180, NULL, NULL, NULL, NULL, SYSUTCDATETIME(), 0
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

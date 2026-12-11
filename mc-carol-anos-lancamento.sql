-- O ViSah armazena a data como DATE. Para preservar apenas o ano conhecido,
-- usa-se 1º de janeiro como valor técnico; dia e mês não foram confirmados.
SET NOCOUNT ON;
SET XACT_ABORT ON;

DECLARE @ArtistId int = (SELECT TOP (1) Id FROM dbo.Artists WHERE Name IN (N'MC Carol', N'Mc Carol'));
IF @ArtistId IS NULL THROW 50001, 'Artista MC Carol não encontrado.', 1;

UPDATE dbo.Albums
SET ReleaseDate = CASE Title
    WHEN N'Borogodó' THEN '20240101'
    WHEN N'Tralha' THEN '20220101'
END
WHERE ArtistId = @ArtistId
  AND Title IN (N'Borogodó', N'Tralha');

SELECT Title AS Album, ReleaseDate
FROM dbo.Albums
WHERE ArtistId=@ArtistId AND Title IN (N'Borogodó', N'Tralha')
ORDER BY Title;

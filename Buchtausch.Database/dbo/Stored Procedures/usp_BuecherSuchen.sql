-- Optionale Suchfilter und Umkreissuche. Entfernung in Metern (WGS84).
CREATE PROCEDURE dbo.usp_BuecherSuchen
 @Titel NVARCHAR(200)=NULL, @Autor NVARCHAR(150)=NULL, @Genre NVARCHAR(80)=NULL,
 @Sprache NVARCHAR(30)=NULL, @Breitengrad FLOAT=NULL, @Laengengrad FLOAT=NULL,
 @RadiusKm FLOAT=5, @AusleiherID INT=NULL
AS
BEGIN
 SET NOCOUNT ON;
 IF (@Breitengrad IS NULL AND @Laengengrad IS NOT NULL) OR (@Breitengrad IS NOT NULL AND @Laengengrad IS NULL)
  THROW 51023,N'Beide Koordinaten angeben.',1;
 IF @Breitengrad NOT BETWEEN -90 AND 90 OR @Laengengrad NOT BETWEEN -180 AND 180 OR @RadiusKm IS NULL OR @RadiusKm<=0
  THROW 51024,N'Ungültige Koordinaten oder Radius.',1;
 DECLARE @Mitte GEOGRAPHY=NULL;
 IF @Breitengrad IS NOT NULL SET @Mitte=geography::Point(@Breitengrad,@Laengengrad,4326);
 -- EXISTS verhindert Mehrfachzeilen durch n:m-Beziehungen.
 SELECT v.AngebotID,v.BuchID,v.Titel,v.Sprache,v.Zustand,v.Ort,v.MaxDauerTage,v.[VersandMöglich],
        v.Position.Lat AS Breitengrad,v.Position.Long AS Laengengrad,
        CONVERT(DECIMAL(12,2),v.Position.STDistance(@Mitte)/1000.0) AS EntfernungKm
 FROM dbo.vVerfuegbareAngebote v
 WHERE (@AusleiherID IS NULL OR v.[EigentümerID]<>@AusleiherID)
 AND (@Titel IS NULL OR v.Titel LIKE N'%'+@Titel+N'%')
 AND (@Sprache IS NULL OR v.Sprache=@Sprache)
 AND (@Autor IS NULL OR EXISTS (SELECT 1 FROM dbo.BuchAutor ba JOIN dbo.Autor au ON au.AutorID=ba.AutorID WHERE ba.BuchID=v.BuchID AND au.Name LIKE N'%'+@Autor+N'%'))
 AND (@Genre IS NULL OR EXISTS (SELECT 1 FROM dbo.BuchGenre bg JOIN dbo.Genre g ON g.GenreID=bg.GenreID WHERE bg.BuchID=v.BuchID AND g.Name=@Genre))
 AND (@Mitte IS NULL OR v.Position.STDistance(@Mitte)<=@RadiusKm*1000.0)
 ORDER BY EntfernungKm,v.Titel,v.AngebotID;
END;

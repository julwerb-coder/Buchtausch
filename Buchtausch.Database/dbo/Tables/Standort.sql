-- Adressen mit WGS84-Punkt für die Umkreissuche.
CREATE TABLE [dbo].[Standort] (
    StandortID INT IDENTITY(1,1) CONSTRAINT PK_Standort PRIMARY KEY,
    [Straße] NVARCHAR(100) NOT NULL,
    Hausnr NVARCHAR(10) NOT NULL,
    PLZ NVARCHAR(10) NOT NULL,
    Ort NVARCHAR(100) NOT NULL,
    Position GEOGRAPHY NOT NULL,
    CONSTRAINT CK_Standort_Position CHECK (Position.STSrid = 4326 AND Position.STGeometryType() = N'Point' AND Position.STIsEmpty() = 0)
);
GO
-- Räumlicher Index für geografische Abfragen.
CREATE SPATIAL INDEX SIX_Standort_Position ON dbo.Standort(Position) USING GEOGRAPHY_AUTO_GRID;

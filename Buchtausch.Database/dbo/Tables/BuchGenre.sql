-- Auflösung der n:m-Beziehung Buch–Genre.
CREATE TABLE [dbo].[BuchGenre] (
    BuchID INT NOT NULL CONSTRAINT FK_BuchGenre_Buch REFERENCES dbo.Buch(BuchID),
    GenreID INT NOT NULL CONSTRAINT FK_BuchGenre_Genre REFERENCES dbo.Genre(GenreID),
    CONSTRAINT PK_BuchGenre PRIMARY KEY (BuchID, GenreID)
);
GO
CREATE INDEX IX_BuchGenre_Genre ON dbo.BuchGenre(GenreID, BuchID);

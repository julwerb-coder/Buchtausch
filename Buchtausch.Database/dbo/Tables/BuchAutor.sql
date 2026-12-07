-- Auflösung der n:m-Beziehung Buch–Autor.
CREATE TABLE [dbo].[BuchAutor] (
    BuchID INT NOT NULL CONSTRAINT FK_BuchAutor_Buch REFERENCES dbo.Buch(BuchID),
    AutorID INT NOT NULL CONSTRAINT FK_BuchAutor_Autor REFERENCES dbo.Autor(AutorID),
    CONSTRAINT PK_BuchAutor PRIMARY KEY (BuchID, AutorID)
);
GO
CREATE INDEX IX_BuchAutor_Autor ON dbo.BuchAutor(AutorID, BuchID);

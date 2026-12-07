-- Physisches Exemplar eines Buches.
CREATE TABLE [dbo].[Buchexemplar] (
    ExemplarID INT IDENTITY(1,1) CONSTRAINT PK_Buchexemplar PRIMARY KEY,
    BuchID INT NOT NULL CONSTRAINT FK_Exemplar_Buch REFERENCES dbo.Buch(BuchID),
    [EigentümerID] INT NOT NULL CONSTRAINT FK_Exemplar_Eigentuemer REFERENCES dbo.Benutzer(BenutzerID),
    Zustand NVARCHAR(20) NOT NULL,
    CONSTRAINT CK_Exemplar_Zustand CHECK (Zustand IN (N'Wie neu', N'Sehr gut', N'Gut', N'Gebraucht', N'Abgenutzt'))
);
GO
CREATE INDEX IX_Exemplar_Buch ON dbo.Buchexemplar(BuchID);
GO
CREATE INDEX IX_Exemplar_Eigentuemer ON dbo.Buchexemplar([EigentümerID]);

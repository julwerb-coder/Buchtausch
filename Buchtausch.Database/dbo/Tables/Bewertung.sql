-- Einmalige Bewertung nach der Rückgabe.
CREATE TABLE [dbo].[Bewertung] (
    BewertungID INT IDENTITY(1,1) CONSTRAINT PK_Bewertung PRIMARY KEY,
    AusleiheID INT NOT NULL CONSTRAINT UQ_Bewertung_Ausleihe UNIQUE CONSTRAINT FK_Bewertung_Ausleihe REFERENCES dbo.Ausleihe(AusleiheID),
    Sterne TINYINT NOT NULL,
    Kommentar NVARCHAR(500) NULL,
    ErstelltAm DATETIME2(0) NOT NULL CONSTRAINT DF_Bewertung_Erstellt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT CK_Bewertung_Sterne CHECK (Sterne BETWEEN 1 AND 5)
);

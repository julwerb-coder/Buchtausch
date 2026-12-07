-- Ein Konto kann Eigentümer und Ausleiher sein.
CREATE TABLE [dbo].[Benutzer] (
    BenutzerID INT IDENTITY(1,1) CONSTRAINT PK_Benutzer PRIMARY KEY,
    StandortID INT NOT NULL CONSTRAINT FK_Benutzer_Standort REFERENCES dbo.Standort(StandortID),
    Vorname NVARCHAR(60) NOT NULL,
    Nachname NVARCHAR(60) NOT NULL,
    EMail NVARCHAR(254) NOT NULL CONSTRAINT UQ_Benutzer_EMail UNIQUE,
    Telefon NVARCHAR(30) NULL
);

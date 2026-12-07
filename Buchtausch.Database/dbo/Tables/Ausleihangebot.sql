-- Angebot mit Ausleihbedingungen.
CREATE TABLE [dbo].[Ausleihangebot] (
    AngebotID INT IDENTITY(1,1) CONSTRAINT PK_Ausleihangebot PRIMARY KEY,
    ExemplarID INT NOT NULL CONSTRAINT FK_Angebot_Exemplar REFERENCES dbo.Buchexemplar(ExemplarID),
    StandortID INT NOT NULL CONSTRAINT FK_Angebot_Standort REFERENCES dbo.Standort(StandortID),
    MaxDauerTage TINYINT NOT NULL,
    [VersandMöglich] BIT NOT NULL CONSTRAINT DF_Angebot_Versand DEFAULT (0),
    Aktiv BIT NOT NULL CONSTRAINT DF_Angebot_Aktiv DEFAULT (1),
    ErstelltAm DATETIME2(0) NOT NULL CONSTRAINT DF_Angebot_Erstellt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT CK_Angebot_Dauer CHECK (MaxDauerTage BETWEEN 7 AND 28)
);
GO
-- Je Exemplar maximal ein aktives Angebot.
CREATE UNIQUE INDEX UX_Angebot_AktivesExemplar ON dbo.Ausleihangebot(ExemplarID) WHERE Aktiv = 1;
GO
CREATE INDEX IX_Angebot_Exemplar ON dbo.Ausleihangebot(ExemplarID);
GO
CREATE INDEX IX_Angebot_Standort ON dbo.Ausleihangebot(StandortID);

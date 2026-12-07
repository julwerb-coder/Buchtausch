-- Versanddetails zu einer per Post übergebenen Ausleihe.
CREATE TABLE [dbo].[Versand] (
    VersandID INT IDENTITY(1,1) CONSTRAINT PK_Versand PRIMARY KEY,
    AusleiheID INT NOT NULL CONSTRAINT UQ_Versand_Ausleihe UNIQUE CONSTRAINT FK_Versand_Ausleihe REFERENCES dbo.Ausleihe(AusleiheID),
    ZielStandortID INT NOT NULL CONSTRAINT FK_Versand_Standort REFERENCES dbo.Standort(StandortID),
    VersandAm DATETIME2(0) NULL,
    ZustellungAm DATETIME2(0) NULL,
    Sendungsnr NVARCHAR(80) NULL,
    CONSTRAINT CK_Versand_Zeit CHECK (ZustellungAm IS NULL OR (VersandAm IS NOT NULL AND ZustellungAm >= VersandAm))
);

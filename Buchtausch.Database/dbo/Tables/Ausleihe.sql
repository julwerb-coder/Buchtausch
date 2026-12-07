-- Ausleihe und Rückgabe.
CREATE TABLE [dbo].[Ausleihe] (
    AusleiheID INT IDENTITY(1,1) CONSTRAINT PK_Ausleihe PRIMARY KEY,
    ReservierungID INT NOT NULL CONSTRAINT UQ_Ausleihe_Reservierung UNIQUE CONSTRAINT FK_Ausleihe_Reservierung REFERENCES dbo.Reservierung(ReservierungID),
    Beginn DATETIME2(0) NOT NULL,
    [FälligAm] DATETIME2(0) NOT NULL,
    [RückgabeAm] DATETIME2(0) NULL,
    CONSTRAINT CK_Ausleihe_Zeit CHECK (Beginn <= [FälligAm] AND ([RückgabeAm] IS NULL OR [RückgabeAm] >= Beginn))
);
GO
CREATE INDEX IX_Ausleihe_Faellig ON dbo.Ausleihe([FälligAm]) INCLUDE (ReservierungID) WHERE [RückgabeAm] IS NULL;

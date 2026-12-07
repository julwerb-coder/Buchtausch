-- Abholfenster in UTC; zusammengesetzter Schlüssel dient als FK-Ziel.
CREATE TABLE [dbo].[Abholzeitfenster] (
    ZeitfensterID INT IDENTITY(1,1) CONSTRAINT PK_Abholzeitfenster PRIMARY KEY,
    AngebotID INT NOT NULL CONSTRAINT FK_Zeitfenster_Angebot REFERENCES dbo.Ausleihangebot(AngebotID),
    Beginn DATETIME2(0) NOT NULL,
    Ende DATETIME2(0) NOT NULL,
    CONSTRAINT CK_Zeitfenster_Zeit CHECK (Beginn < Ende),
    CONSTRAINT UQ_Zeitfenster_Angebot UNIQUE (AngebotID, ZeitfensterID),
    CONSTRAINT UQ_Zeitfenster_Zeiten UNIQUE (AngebotID, Beginn, Ende)
);

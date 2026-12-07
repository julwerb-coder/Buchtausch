-- Anfragen; der Status wird über die Geschäftsprozeduren geführt.
CREATE TABLE [dbo].[Reservierung] (
    ReservierungID INT IDENTITY(1,1) CONSTRAINT PK_Reservierung PRIMARY KEY,
    AngebotID INT NOT NULL CONSTRAINT FK_Reservierung_Angebot REFERENCES dbo.Ausleihangebot(AngebotID),
    AusleiherID INT NOT NULL CONSTRAINT FK_Reservierung_Benutzer REFERENCES dbo.Benutzer(BenutzerID),
    ZeitfensterID INT NULL,
    AnfrageAm DATETIME2(0) NOT NULL CONSTRAINT DF_Reservierung_Anfrage DEFAULT (SYSUTCDATETIME()),
    EntscheidungAm DATETIME2(0) NULL,
    DauerTage TINYINT NOT NULL,
    Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Reservierung_Status DEFAULT (N'Offen'),
    [Übergabeart] NVARCHAR(10) NOT NULL,
    CONSTRAINT FK_Reservierung_Zeitfenster FOREIGN KEY (AngebotID, ZeitfensterID) REFERENCES dbo.Abholzeitfenster(AngebotID, ZeitfensterID),
    CONSTRAINT CK_Reservierung_Dauer CHECK (DauerTage BETWEEN 7 AND 28),
    CONSTRAINT CK_Reservierung_Status CHECK (Status IN (N'Offen', N'Bestätigt', N'Abgelehnt', N'Abgelaufen', N'Storniert', N'Überführt')),
    CONSTRAINT CK_Reservierung_Uebergabe CHECK (([Übergabeart] = N'Abholung' AND ZeitfensterID IS NOT NULL) OR ([Übergabeart] = N'Versand' AND ZeitfensterID IS NULL)),
    CONSTRAINT CK_Reservierung_Entscheidung CHECK ((Status = N'Offen' AND EntscheidungAm IS NULL) OR (Status <> N'Offen' AND EntscheidungAm IS NOT NULL AND EntscheidungAm >= AnfrageAm))
);
GO
-- Blockiert parallele offene/bestätigte Anfragen auf demselben Angebot.
CREATE UNIQUE INDEX UX_Reservierung_Aktiv ON dbo.Reservierung(AngebotID) WHERE Status IN (N'Offen', N'Bestätigt');
GO
-- Ein Abholfenster darf nicht mehrfach aktiv reserviert werden.
CREATE UNIQUE INDEX UX_Reservierung_Zeitfenster ON dbo.Reservierung(ZeitfensterID) WHERE ZeitfensterID IS NOT NULL AND Status IN (N'Offen', N'Bestätigt');
GO
CREATE INDEX IX_Reservierung_Ausleiher ON dbo.Reservierung(AusleiherID, AnfrageAm);
GO
CREATE INDEX IX_Reservierung_Angebot ON dbo.Reservierung(AngebotID, Status, AnfrageAm);

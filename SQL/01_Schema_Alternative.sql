-- NUR als Alternative zur SSDT-Veröffentlichung. SSMS: Abfrage > SQLCMD-Modus aktivieren.
-- Stoppt beim ersten Fehler; überschreibt keine bestehende Datenbank.
:ON ERROR EXIT
USE master;
GO
IF DB_ID(N'Buchtausch') IS NOT NULL THROW 51100,N'Buchtausch existiert bereits. Abbruch ohne Änderungen.',1;
GO
CREATE DATABASE Buchtausch;
GO
USE Buchtausch;
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
GO
-- Adressen mit WGS84-Punkt für die Umkreissuche.
CREATE TABLE [dbo].[Standort] (
    StandortID INT IDENTITY(1,1) CONSTRAINT PK_Standort PRIMARY KEY,
    [Straße] NVARCHAR(100) NOT NULL,
    Hausnr NVARCHAR(10) NOT NULL,
    PLZ NVARCHAR(10) NOT NULL,
    Ort NVARCHAR(100) NOT NULL,
    Position GEOGRAPHY NOT NULL,
    CONSTRAINT CK_Standort_Position CHECK (Position.STSrid = 4326 AND Position.STGeometryType() = N'Point' AND Position.STIsEmpty() = 0)
);
GO
-- Räumlicher Index für geografische Abfragen.
CREATE SPATIAL INDEX SIX_Standort_Position ON dbo.Standort(Position) USING GEOGRAPHY_AUTO_GRID;

GO

-- Ein Konto kann Eigentümer und Ausleiher sein.
CREATE TABLE [dbo].[Benutzer] (
    BenutzerID INT IDENTITY(1,1) CONSTRAINT PK_Benutzer PRIMARY KEY,
    StandortID INT NOT NULL CONSTRAINT FK_Benutzer_Standort REFERENCES dbo.Standort(StandortID),
    Vorname NVARCHAR(60) NOT NULL,
    Nachname NVARCHAR(60) NOT NULL,
    EMail NVARCHAR(254) NOT NULL CONSTRAINT UQ_Benutzer_EMail UNIQUE,
    Telefon NVARCHAR(30) NULL
);

GO

-- Verlagsstammdaten.
CREATE TABLE [dbo].[Verlag] (
    VerlagID INT IDENTITY(1,1) CONSTRAINT PK_Verlag PRIMARY KEY,
    Name NVARCHAR(150) NOT NULL CONSTRAINT UQ_Verlag_Name UNIQUE
);

GO

-- Autoren; Namensgleichheit ist zulässig.
CREATE TABLE [dbo].[Autor] (
    AutorID INT IDENTITY(1,1) CONSTRAINT PK_Autor PRIMARY KEY,
    Name NVARCHAR(150) NOT NULL
);

GO

-- Genre-Stammdaten.
CREATE TABLE [dbo].[Genre] (
    GenreID INT IDENTITY(1,1) CONSTRAINT PK_Genre PRIMARY KEY,
    Name NVARCHAR(80) NOT NULL CONSTRAINT UQ_Genre_Name UNIQUE
);

GO

-- Bibliografische Daten unabhängig vom Exemplar.
CREATE TABLE [dbo].[Buch] (
    BuchID INT IDENTITY(1,1) CONSTRAINT PK_Buch PRIMARY KEY,
    VerlagID INT NOT NULL CONSTRAINT FK_Buch_Verlag REFERENCES dbo.Verlag(VerlagID),
    Titel NVARCHAR(200) NOT NULL,
    ISBN NVARCHAR(13) NULL,
    Erscheinungsjahr SMALLINT NOT NULL,
    Sprache NVARCHAR(30) NOT NULL,
    CONSTRAINT CK_Buch_Jahr CHECK (Erscheinungsjahr BETWEEN 1 AND 9999),
    CONSTRAINT CK_Buch_ISBN CHECK (ISBN IS NULL OR (LEN(ISBN) = 13 AND ISBN NOT LIKE N'%[^0-9]%'))
);
GO
-- Mehrere unbekannte ISBN sind erlaubt, vorhandene ISBN müssen eindeutig sein.
CREATE UNIQUE INDEX UX_Buch_ISBN ON dbo.Buch(ISBN) WHERE ISBN IS NOT NULL;
GO
-- Suche nach Titel; zusätzlich Verlagsbezug.
CREATE INDEX IX_Buch_Titel ON dbo.Buch(Titel) INCLUDE (Sprache, VerlagID);
GO
CREATE INDEX IX_Buch_Verlag ON dbo.Buch(VerlagID);

GO

-- Auflösung der n:m-Beziehung Buch–Autor.
CREATE TABLE [dbo].[BuchAutor] (
    BuchID INT NOT NULL CONSTRAINT FK_BuchAutor_Buch REFERENCES dbo.Buch(BuchID),
    AutorID INT NOT NULL CONSTRAINT FK_BuchAutor_Autor REFERENCES dbo.Autor(AutorID),
    CONSTRAINT PK_BuchAutor PRIMARY KEY (BuchID, AutorID)
);
GO
CREATE INDEX IX_BuchAutor_Autor ON dbo.BuchAutor(AutorID, BuchID);

GO

-- Auflösung der n:m-Beziehung Buch–Genre.
CREATE TABLE [dbo].[BuchGenre] (
    BuchID INT NOT NULL CONSTRAINT FK_BuchGenre_Buch REFERENCES dbo.Buch(BuchID),
    GenreID INT NOT NULL CONSTRAINT FK_BuchGenre_Genre REFERENCES dbo.Genre(GenreID),
    CONSTRAINT PK_BuchGenre PRIMARY KEY (BuchID, GenreID)
);
GO
CREATE INDEX IX_BuchGenre_Genre ON dbo.BuchGenre(GenreID, BuchID);

GO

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

GO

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

GO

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

GO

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

GO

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

GO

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

GO

-- Einmalige Bewertung nach der Rückgabe.
CREATE TABLE [dbo].[Bewertung] (
    BewertungID INT IDENTITY(1,1) CONSTRAINT PK_Bewertung PRIMARY KEY,
    AusleiheID INT NOT NULL CONSTRAINT UQ_Bewertung_Ausleihe UNIQUE CONSTRAINT FK_Bewertung_Ausleihe REFERENCES dbo.Ausleihe(AusleiheID),
    Sterne TINYINT NOT NULL,
    Kommentar NVARCHAR(500) NULL,
    ErstelltAm DATETIME2(0) NOT NULL CONSTRAINT DF_Bewertung_Erstellt DEFAULT (SYSUTCDATETIME()),
    CONSTRAINT CK_Bewertung_Sterne CHECK (Sterne BETWEEN 1 AND 5)
);

GO

-- Verfügbarkeit wird dynamisch berechnet. Offene Anfragen verlieren nach 48 h ihre Sperrwirkung.
CREATE VIEW dbo.vVerfuegbareAngebote AS
SELECT a.AngebotID, a.ExemplarID, b.BuchID, b.Titel, b.Sprache, e.Zustand,
       e.[EigentümerID], a.MaxDauerTage, a.[VersandMöglich], a.StandortID,
       s.Ort, s.Position
FROM dbo.Ausleihangebot a
JOIN dbo.Buchexemplar e ON e.ExemplarID = a.ExemplarID
JOIN dbo.Buch b ON b.BuchID = e.BuchID
JOIN dbo.Standort s ON s.StandortID = a.StandortID
WHERE a.Aktiv = 1
AND NOT EXISTS (
    SELECT 1 FROM dbo.Reservierung r
    JOIN dbo.Ausleihangebot h ON h.AngebotID = r.AngebotID
    WHERE h.ExemplarID = a.ExemplarID
      AND (r.Status = N'Bestätigt' OR (r.Status = N'Offen' AND DATEADD(HOUR,48,r.AnfrageAm) > SYSUTCDATETIME()))
)
AND NOT EXISTS (
    SELECT 1 FROM dbo.Ausleihe l
    JOIN dbo.Reservierung r ON r.ReservierungID = l.ReservierungID
    JOIN dbo.Ausleihangebot h ON h.AngebotID = r.AngebotID
    WHERE h.ExemplarID = a.ExemplarID AND l.[RückgabeAm] IS NULL
);

GO

-- Fachlicher Ablaufstatus auch dann korrekt, wenn seit 48 h kein Schreibzugriff stattgefunden hat.
CREATE VIEW dbo.vReservierungsstatus AS
SELECT ReservierungID, AngebotID, AusleiherID, ZeitfensterID, AnfrageAm, EntscheidungAm,
       DauerTage, [Übergabeart], Status AS GespeicherterStatus,
       CASE WHEN Status = N'Offen' AND DATEADD(HOUR,48,AnfrageAm) <= SYSUTCDATETIME()
            THEN N'Abgelaufen' ELSE Status END AS EffektiverStatus
FROM dbo.Reservierung;

GO

-- Nur noch nicht zurückgegebene, fällige Ausleihen.
CREATE VIEW dbo.vUeberfaelligeAusleihen AS
SELECT l.AusleiheID, r.AusleiherID, b.Titel, l.Beginn, l.[FälligAm],
       DATEDIFF(DAY,l.[FälligAm],SYSUTCDATETIME()) AS KalendertageUeberfaellig
FROM dbo.Ausleihe l JOIN dbo.Reservierung r ON r.ReservierungID=l.ReservierungID
JOIN dbo.Ausleihangebot a ON a.AngebotID=r.AngebotID
JOIN dbo.Buchexemplar e ON e.ExemplarID=a.ExemplarID
JOIN dbo.Buch b ON b.BuchID=e.BuchID
WHERE l.[RückgabeAm] IS NULL AND l.[FälligAm] < SYSUTCDATETIME();

GO

-- Aggregation abgeschlossener Bewertungen je Buchtitel.
CREATE VIEW dbo.vBuchbewertungen AS
SELECT b.BuchID,b.Titel,COUNT(w.BewertungID) AS AnzahlBewertungen,
       AVG(CONVERT(DECIMAL(5,2),w.Sterne)) AS DurchschnittSterne
FROM dbo.Buch b LEFT JOIN dbo.Buchexemplar e ON e.BuchID=b.BuchID
LEFT JOIN dbo.Ausleihangebot a ON a.ExemplarID=e.ExemplarID
LEFT JOIN dbo.Reservierung r ON r.AngebotID=a.AngebotID
LEFT JOIN dbo.Ausleihe l ON l.ReservierungID=r.ReservierungID
LEFT JOIN dbo.Bewertung w ON w.AusleiheID=l.AusleiheID
GROUP BY b.BuchID,b.Titel;

GO

-- Neue Anfrage mit maximal 48 Stunden offener Sperre.
CREATE PROCEDURE dbo.usp_ReservierungAnfragen
    @AngebotID INT, @AusleiherID INT, @DauerTage TINYINT,
    @Uebergabeart NVARCHAR(10), @ZeitfensterID INT = NULL,
    @ReservierungID INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- Gemeinsame Sperre schützt alle fachlichen Schreiboperationen vor Parallelzugriff.
        DECLARE @LockResult INT;
        EXEC @LockResult = sys.sp_getapplock @Resource=N'Buchtausch.Geschaeftsprozess', @LockMode=N'Exclusive', @LockOwner=N'Transaction', @LockTimeout=10000;
        IF @LockResult < 0 THROW 51000, N'Geschäftsprozess ist vorübergehend gesperrt.', 1;
        DECLARE @Jetzt DATETIME2(0)=SYSUTCDATETIME();
        -- Abgelaufene offene Anfragen materialisieren; der Lesezugriff berücksichtigt sie bereits.
        UPDATE dbo.Reservierung SET Status=N'Abgelaufen', EntscheidungAm=@Jetzt
        WHERE Status=N'Offen' AND DATEADD(HOUR,48,AnfrageAm)<=@Jetzt;
        -- Angebot, Eigentümer, Dauer und Sperrstatus prüfen.
        IF @AngebotID IS NULL OR @AusleiherID IS NULL OR @DauerTage IS NULL OR @Uebergabeart IS NULL
            THROW 51001,N'Pflichtparameter fehlen.',1;
        IF NOT EXISTS (SELECT 1 FROM dbo.Benutzer WHERE BenutzerID=@AusleiherID)
            THROW 51002,N'Ausleiher unbekannt.',1;
        IF NOT EXISTS (SELECT 1 FROM dbo.vVerfuegbareAngebote WHERE AngebotID=@AngebotID)
            THROW 51003,N'Angebot nicht verfügbar.',1;
        IF EXISTS (SELECT 1 FROM dbo.vVerfuegbareAngebote WHERE AngebotID=@AngebotID AND [EigentümerID]=@AusleiherID)
            THROW 51004,N'Eigene Exemplare können nicht ausgeliehen werden.',1;
        IF @DauerTage<7 OR NOT EXISTS (SELECT 1 FROM dbo.Ausleihangebot WHERE AngebotID=@AngebotID AND MaxDauerTage>=@DauerTage)
            THROW 51005,N'Ausleihdauer unzulässig.',1;
        IF @Uebergabeart=N'Abholung'
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM dbo.Abholzeitfenster WHERE ZeitfensterID=@ZeitfensterID AND AngebotID=@AngebotID AND Beginn>@Jetzt)
                THROW 51006,N'Kein gültiges künftiges Abholzeitfenster.',1;
        END
        ELSE IF @Uebergabeart=N'Versand'
        BEGIN
            IF @ZeitfensterID IS NOT NULL OR NOT EXISTS (SELECT 1 FROM dbo.Ausleihangebot WHERE AngebotID=@AngebotID AND [VersandMöglich]=1)
                THROW 51007,N'Versand nicht möglich oder Zeitfenster angegeben.',1;
        END
        ELSE THROW 51008,N'Unbekannte Übergabeart.',1;
        -- Einfügen einer offenen Anfrage sperrt das Angebot unmittelbar.
        INSERT dbo.Reservierung(AngebotID,AusleiherID,ZeitfensterID,AnfrageAm,DauerTage,Status,[Übergabeart])
        VALUES (@AngebotID,@AusleiherID,@ZeitfensterID,@Jetzt,@DauerTage,N'Offen',@Uebergabeart);
        SET @ReservierungID=CONVERT(INT,SCOPE_IDENTITY());
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

GO

-- Bestätigung oder Ablehnung durch den Eigentümer.
CREATE PROCEDURE dbo.usp_ReservierungEntscheiden
    @ReservierungID INT, @EigentuemerID INT, @Bestaetigen BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- Gemeinsame Sperre schützt alle fachlichen Schreiboperationen vor Parallelzugriff.
        DECLARE @LockResult INT;
        EXEC @LockResult = sys.sp_getapplock @Resource=N'Buchtausch.Geschaeftsprozess', @LockMode=N'Exclusive', @LockOwner=N'Transaction', @LockTimeout=10000;
        IF @LockResult < 0 THROW 51000, N'Geschäftsprozess ist vorübergehend gesperrt.', 1;
        DECLARE @Jetzt DATETIME2(0)=SYSUTCDATETIME();
        -- Abgelaufene offene Anfragen materialisieren; der Lesezugriff berücksichtigt sie bereits.
        UPDATE dbo.Reservierung SET Status=N'Abgelaufen', EntscheidungAm=@Jetzt
        WHERE Status=N'Offen' AND DATEADD(HOUR,48,AnfrageAm)<=@Jetzt;
        -- Nur der Eigentümer des betroffenen Exemplars darf entscheiden.
        IF @Bestaetigen IS NULL OR NOT EXISTS (
         SELECT 1 FROM dbo.Reservierung r JOIN dbo.Ausleihangebot a ON a.AngebotID=r.AngebotID
         JOIN dbo.Buchexemplar e ON e.ExemplarID=a.ExemplarID
         WHERE r.ReservierungID=@ReservierungID AND r.Status=N'Offen' AND e.[EigentümerID]=@EigentuemerID)
         THROW 51009,N'Keine offene Anfrage oder Eigentümer nicht berechtigt.',1;
        IF @Bestaetigen=1 AND EXISTS (SELECT 1 FROM dbo.Reservierung r JOIN dbo.Abholzeitfenster z ON z.ZeitfensterID=r.ZeitfensterID WHERE r.ReservierungID=@ReservierungID AND z.Beginn<=@Jetzt)
         THROW 51010,N'Abholzeitfenster hat bereits begonnen.',1;
        -- Entscheidung und Zeitpunkt werden gemeinsam gespeichert.
        UPDATE dbo.Reservierung SET Status=CASE WHEN @Bestaetigen=1 THEN N'Bestätigt' ELSE N'Abgelehnt' END, EntscheidungAm=@Jetzt WHERE ReservierungID=@ReservierungID;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

GO

-- Stornierung gibt die Reservierungssperre frei.
CREATE PROCEDURE dbo.usp_ReservierungStornieren
    @ReservierungID INT, @BenutzerID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- Gemeinsame Sperre schützt alle fachlichen Schreiboperationen vor Parallelzugriff.
        DECLARE @LockResult INT;
        EXEC @LockResult = sys.sp_getapplock @Resource=N'Buchtausch.Geschaeftsprozess', @LockMode=N'Exclusive', @LockOwner=N'Transaction', @LockTimeout=10000;
        IF @LockResult < 0 THROW 51000, N'Geschäftsprozess ist vorübergehend gesperrt.', 1;
        DECLARE @Jetzt DATETIME2(0)=SYSUTCDATETIME();
        -- Abgelaufene offene Anfragen materialisieren; der Lesezugriff berücksichtigt sie bereits.
        UPDATE dbo.Reservierung SET Status=N'Abgelaufen', EntscheidungAm=@Jetzt
        WHERE Status=N'Offen' AND DATEADD(HOUR,48,AnfrageAm)<=@Jetzt;
        -- Eigentümer oder Ausleiher darf eine noch nicht überführte Anfrage stornieren.
        UPDATE r SET Status=N'Storniert', EntscheidungAm=COALESCE(r.EntscheidungAm,@Jetzt)
        FROM dbo.Reservierung r JOIN dbo.Ausleihangebot a ON a.AngebotID=r.AngebotID
        JOIN dbo.Buchexemplar e ON e.ExemplarID=a.ExemplarID
        WHERE r.ReservierungID=@ReservierungID AND r.Status IN (N'Offen',N'Bestätigt')
        AND (@BenutzerID=r.AusleiherID OR @BenutzerID=e.[EigentümerID]);
        IF @@ROWCOUNT<>1 THROW 51011,N'Stornierung nicht möglich.',1;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

GO

-- Startet Ausleihe bei tatsächlicher Übergabe oder Versand.
CREATE PROCEDURE dbo.usp_AusleiheStarten
    @ReservierungID INT, @EigentuemerID INT, @ZielStandortID INT = NULL,
    @Sendungsnr NVARCHAR(80) = NULL, @AusleiheID INT = NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- Gemeinsame Sperre schützt alle fachlichen Schreiboperationen vor Parallelzugriff.
        DECLARE @LockResult INT;
        EXEC @LockResult = sys.sp_getapplock @Resource=N'Buchtausch.Geschaeftsprozess', @LockMode=N'Exclusive', @LockOwner=N'Transaction', @LockTimeout=10000;
        IF @LockResult < 0 THROW 51000, N'Geschäftsprozess ist vorübergehend gesperrt.', 1;
        DECLARE @Jetzt DATETIME2(0)=SYSUTCDATETIME();
        -- Abgelaufene offene Anfragen materialisieren; der Lesezugriff berücksichtigt sie bereits.
        UPDATE dbo.Reservierung SET Status=N'Abgelaufen', EntscheidungAm=@Jetzt
        WHERE Status=N'Offen' AND DATEADD(HOUR,48,AnfrageAm)<=@Jetzt;
        DECLARE @Dauer TINYINT, @Art NVARCHAR(10), @ExemplarID INT;
        -- Bestätigte Anfrage und Eigentümer prüfen.
        SELECT @Dauer=r.DauerTage,@Art=r.[Übergabeart],@ExemplarID=a.ExemplarID
        FROM dbo.Reservierung r JOIN dbo.Ausleihangebot a ON a.AngebotID=r.AngebotID
        JOIN dbo.Buchexemplar e ON e.ExemplarID=a.ExemplarID
        WHERE r.ReservierungID=@ReservierungID AND r.Status=N'Bestätigt' AND e.[EigentümerID]=@EigentuemerID AND a.Aktiv=1;
        IF @Dauer IS NULL THROW 51012,N'Keine bestätigte Anfrage für diesen Eigentümer.',1;
        IF EXISTS (SELECT 1 FROM dbo.Ausleihe l JOIN dbo.Reservierung r ON r.ReservierungID=l.ReservierungID JOIN dbo.Ausleihangebot a ON a.AngebotID=r.AngebotID WHERE a.ExemplarID=@ExemplarID AND l.[RückgabeAm] IS NULL)
         THROW 51013,N'Exemplar wird bereits ausgeliehen.',1;
        IF @Art=N'Versand' AND NOT EXISTS (SELECT 1 FROM dbo.Standort WHERE StandortID=@ZielStandortID)
         THROW 51014,N'Gültige Versandadresse erforderlich.',1;
        IF @Art=N'Abholung' AND (@ZielStandortID IS NOT NULL OR @Sendungsnr IS NOT NULL)
         THROW 51015,N'Versanddaten bei Abholung unzulässig.',1;
        -- Start und Fälligkeit, Überführung und optionaler Versand sind eine atomare Operation.
        INSERT dbo.Ausleihe(ReservierungID,Beginn,[FälligAm]) VALUES (@ReservierungID,@Jetzt,DATEADD(DAY,@Dauer,@Jetzt));
        SET @AusleiheID=CONVERT(INT,SCOPE_IDENTITY());
        UPDATE dbo.Reservierung SET Status=N'Überführt' WHERE ReservierungID=@ReservierungID;
        IF @Art=N'Versand'
         INSERT dbo.Versand(AusleiheID,ZielStandortID,VersandAm,Sendungsnr) VALUES (@AusleiheID,@ZielStandortID,@Jetzt,@Sendungsnr);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

GO

-- Schließt die laufende Ausleihe ab.
CREATE PROCEDURE dbo.usp_AusleiheRueckgabe
    @AusleiheID INT, @EigentuemerID INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- Gemeinsame Sperre schützt alle fachlichen Schreiboperationen vor Parallelzugriff.
        DECLARE @LockResult INT;
        EXEC @LockResult = sys.sp_getapplock @Resource=N'Buchtausch.Geschaeftsprozess', @LockMode=N'Exclusive', @LockOwner=N'Transaction', @LockTimeout=10000;
        IF @LockResult < 0 THROW 51000, N'Geschäftsprozess ist vorübergehend gesperrt.', 1;
        DECLARE @Jetzt DATETIME2(0)=SYSUTCDATETIME();
        -- Abgelaufene offene Anfragen materialisieren; der Lesezugriff berücksichtigt sie bereits.
        UPDATE dbo.Reservierung SET Status=N'Abgelaufen', EntscheidungAm=@Jetzt
        WHERE Status=N'Offen' AND DATEADD(HOUR,48,AnfrageAm)<=@Jetzt;
        -- Nur der Eigentümer bestätigt die tatsächliche Rückgabe.
        UPDATE l SET [RückgabeAm]=@Jetzt
        FROM dbo.Ausleihe l JOIN dbo.Reservierung r ON r.ReservierungID=l.ReservierungID
        JOIN dbo.Ausleihangebot a ON a.AngebotID=r.AngebotID JOIN dbo.Buchexemplar e ON e.ExemplarID=a.ExemplarID
        WHERE l.AusleiheID=@AusleiheID AND l.[RückgabeAm] IS NULL AND e.[EigentümerID]=@EigentuemerID;
        IF @@ROWCOUNT<>1 THROW 51016,N'Rückgabe nicht möglich.',1;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

GO

-- Erfasst Zustellung und optional die Sendungsnummer.
CREATE PROCEDURE dbo.usp_VersandZustellung
    @AusleiheID INT, @EigentuemerID INT, @Sendungsnr NVARCHAR(80) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- Gemeinsame Sperre schützt alle fachlichen Schreiboperationen vor Parallelzugriff.
        DECLARE @LockResult INT;
        EXEC @LockResult = sys.sp_getapplock @Resource=N'Buchtausch.Geschaeftsprozess', @LockMode=N'Exclusive', @LockOwner=N'Transaction', @LockTimeout=10000;
        IF @LockResult < 0 THROW 51000, N'Geschäftsprozess ist vorübergehend gesperrt.', 1;
        DECLARE @Jetzt DATETIME2(0)=SYSUTCDATETIME();
        -- Abgelaufene offene Anfragen materialisieren; der Lesezugriff berücksichtigt sie bereits.
        UPDATE dbo.Reservierung SET Status=N'Abgelaufen', EntscheidungAm=@Jetzt
        WHERE Status=N'Offen' AND DATEADD(HOUR,48,AnfrageAm)<=@Jetzt;
        -- Versand darf nur für einen tatsächlich versandten Vorgang aktualisiert werden.
        UPDATE v SET ZustellungAm=@Jetzt, Sendungsnr=COALESCE(@Sendungsnr,v.Sendungsnr)
        FROM dbo.Versand v JOIN dbo.Ausleihe l ON l.AusleiheID=v.AusleiheID
        JOIN dbo.Reservierung r ON r.ReservierungID=l.ReservierungID JOIN dbo.Ausleihangebot a ON a.AngebotID=r.AngebotID
        JOIN dbo.Buchexemplar e ON e.ExemplarID=a.ExemplarID
        WHERE v.AusleiheID=@AusleiheID AND e.[EigentümerID]=@EigentuemerID AND v.VersandAm IS NOT NULL AND v.ZustellungAm IS NULL;
        IF @@ROWCOUNT<>1 THROW 51017,N'Zustellung nicht erfassbar.',1;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

GO

-- Einmalige Bewertung einer abgeschlossenen Ausleihe.
CREATE PROCEDURE dbo.usp_BewertungErstellen
    @AusleiheID INT, @AusleiherID INT, @Sterne TINYINT, @Kommentar NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- Gemeinsame Sperre schützt alle fachlichen Schreiboperationen vor Parallelzugriff.
        DECLARE @LockResult INT;
        EXEC @LockResult = sys.sp_getapplock @Resource=N'Buchtausch.Geschaeftsprozess', @LockMode=N'Exclusive', @LockOwner=N'Transaction', @LockTimeout=10000;
        IF @LockResult < 0 THROW 51000, N'Geschäftsprozess ist vorübergehend gesperrt.', 1;
        DECLARE @Jetzt DATETIME2(0)=SYSUTCDATETIME();
        -- Abgelaufene offene Anfragen materialisieren; der Lesezugriff berücksichtigt sie bereits.
        UPDATE dbo.Reservierung SET Status=N'Abgelaufen', EntscheidungAm=@Jetzt
        WHERE Status=N'Offen' AND DATEADD(HOUR,48,AnfrageAm)<=@Jetzt;
        -- Berechtigung und Rückgabe prüfen, dann genau eine Bewertung zulassen.
        IF @Sterne IS NULL OR @Sterne NOT BETWEEN 1 AND 5 THROW 51018,N'Sterne müssen zwischen 1 und 5 liegen.',1;
        IF NOT EXISTS (SELECT 1 FROM dbo.Ausleihe l JOIN dbo.Reservierung r ON r.ReservierungID=l.ReservierungID WHERE l.AusleiheID=@AusleiheID AND r.AusleiherID=@AusleiherID AND l.[RückgabeAm] IS NOT NULL)
         THROW 51019,N'Bewertung erst nach Rückgabe durch Ausleiher.',1;
        IF EXISTS (SELECT 1 FROM dbo.Bewertung WHERE AusleiheID=@AusleiheID) THROW 51020,N'Bereits bewertet.',1;
        INSERT dbo.Bewertung(AusleiheID,Sterne,Kommentar,ErstelltAm) VALUES (@AusleiheID,@Sterne,@Kommentar,@Jetzt);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

GO

-- Aktiviert/deaktiviert ein Angebot; Unique-Index verhindert Doppelangebote.
CREATE PROCEDURE dbo.usp_AngebotAktivSetzen
    @AngebotID INT, @EigentuemerID INT, @Aktiv BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- Gemeinsame Sperre schützt alle fachlichen Schreiboperationen vor Parallelzugriff.
        DECLARE @LockResult INT;
        EXEC @LockResult = sys.sp_getapplock @Resource=N'Buchtausch.Geschaeftsprozess', @LockMode=N'Exclusive', @LockOwner=N'Transaction', @LockTimeout=10000;
        IF @LockResult < 0 THROW 51000, N'Geschäftsprozess ist vorübergehend gesperrt.', 1;
        DECLARE @Jetzt DATETIME2(0)=SYSUTCDATETIME();
        -- Abgelaufene offene Anfragen materialisieren; der Lesezugriff berücksichtigt sie bereits.
        UPDATE dbo.Reservierung SET Status=N'Abgelaufen', EntscheidungAm=@Jetzt
        WHERE Status=N'Offen' AND DATEADD(HOUR,48,AnfrageAm)<=@Jetzt;
        -- Eigentümer prüfen. Deaktivierung während eines laufenden Geschäftsprozesses ist unzulässig.
        IF @Aktiv IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.Ausleihangebot a JOIN dbo.Buchexemplar e ON e.ExemplarID=a.ExemplarID WHERE a.AngebotID=@AngebotID AND e.[EigentümerID]=@EigentuemerID)
         THROW 51021,N'Angebot unbekannt oder Eigentümer nicht berechtigt.',1;
        IF @Aktiv=0 AND (EXISTS (SELECT 1 FROM dbo.Reservierung WHERE AngebotID=@AngebotID AND Status IN (N'Offen',N'Bestätigt')) OR EXISTS (SELECT 1 FROM dbo.Ausleihe l JOIN dbo.Reservierung r ON r.ReservierungID=l.ReservierungID WHERE r.AngebotID=@AngebotID AND l.[RückgabeAm] IS NULL))
         THROW 51022,N'Laufende Reservierung oder Ausleihe.',1;
        UPDATE dbo.Ausleihangebot SET Aktiv=@Aktiv WHERE AngebotID=@AngebotID;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

GO

-- Erstellt ein Angebot für das eigene Exemplar.
CREATE PROCEDURE dbo.usp_AngebotErstellen
    @ExemplarID INT, @EigentuemerID INT, @StandortID INT, @MaxDauerTage TINYINT,
    @VersandMoeglich BIT=0, @AngebotID INT=NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- Gemeinsame Sperre schützt alle fachlichen Schreiboperationen vor Parallelzugriff.
        DECLARE @LockResult INT;
        EXEC @LockResult = sys.sp_getapplock @Resource=N'Buchtausch.Geschaeftsprozess', @LockMode=N'Exclusive', @LockOwner=N'Transaction', @LockTimeout=10000;
        IF @LockResult < 0 THROW 51000, N'Geschäftsprozess ist vorübergehend gesperrt.', 1;
        DECLARE @Jetzt DATETIME2(0)=SYSUTCDATETIME();
        -- Abgelaufene offene Anfragen materialisieren; der Lesezugriff berücksichtigt sie bereits.
        UPDATE dbo.Reservierung SET Status=N'Abgelaufen', EntscheidungAm=@Jetzt
        WHERE Status=N'Offen' AND DATEADD(HOUR,48,AnfrageAm)<=@Jetzt;
        -- Neues Angebot nur für eigenes Exemplar und gültige Bedingungen.
        IF NOT EXISTS (SELECT 1 FROM dbo.Buchexemplar WHERE ExemplarID=@ExemplarID AND [EigentümerID]=@EigentuemerID)
         THROW 51025,N'Exemplar gehört nicht dem angegebenen Eigentümer.',1;
        IF @MaxDauerTage IS NULL OR @MaxDauerTage NOT BETWEEN 7 AND 28 OR @VersandMoeglich IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.Standort WHERE StandortID=@StandortID)
         THROW 51026,N'Ungültige Angebotsbedingungen.',1;
        IF EXISTS (SELECT 1 FROM dbo.Ausleihangebot WHERE ExemplarID=@ExemplarID AND Aktiv=1)
         THROW 51027,N'Es gibt bereits ein aktives Angebot.',1;
        INSERT dbo.Ausleihangebot(ExemplarID,StandortID,MaxDauerTage,[VersandMöglich],Aktiv,ErstelltAm)
        VALUES(@ExemplarID,@StandortID,@MaxDauerTage,@VersandMoeglich,1,@Jetzt);
        SET @AngebotID=CONVERT(INT,SCOPE_IDENTITY());
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

GO

-- Erstellt einen Abholtermin in UTC.
CREATE PROCEDURE dbo.usp_AbholzeitfensterErstellen
    @AngebotID INT, @EigentuemerID INT, @Beginn DATETIME2(0), @Ende DATETIME2(0), @ZeitfensterID INT=NULL OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- Gemeinsame Sperre schützt alle fachlichen Schreiboperationen vor Parallelzugriff.
        DECLARE @LockResult INT;
        EXEC @LockResult = sys.sp_getapplock @Resource=N'Buchtausch.Geschaeftsprozess', @LockMode=N'Exclusive', @LockOwner=N'Transaction', @LockTimeout=10000;
        IF @LockResult < 0 THROW 51000, N'Geschäftsprozess ist vorübergehend gesperrt.', 1;
        DECLARE @Jetzt DATETIME2(0)=SYSUTCDATETIME();
        -- Abgelaufene offene Anfragen materialisieren; der Lesezugriff berücksichtigt sie bereits.
        UPDATE dbo.Reservierung SET Status=N'Abgelaufen', EntscheidungAm=@Jetzt
        WHERE Status=N'Offen' AND DATEADD(HOUR,48,AnfrageAm)<=@Jetzt;
        -- Nur der Eigentümer kann künftige Abholtermine anlegen.
        IF NOT EXISTS (SELECT 1 FROM dbo.Ausleihangebot a JOIN dbo.Buchexemplar e ON e.ExemplarID=a.ExemplarID WHERE a.AngebotID=@AngebotID AND a.Aktiv=1 AND e.[EigentümerID]=@EigentuemerID)
         THROW 51028,N'Kein aktives eigenes Angebot.',1;
        IF @Beginn IS NULL OR @Ende IS NULL OR @Beginn<=@Jetzt OR @Ende<=@Beginn
         THROW 51029,N'Zeitfenster muss in der Zukunft liegen und eine positive Dauer haben.',1;
        INSERT dbo.Abholzeitfenster(AngebotID,Beginn,Ende) VALUES(@AngebotID,@Beginn,@Ende);
        SET @ZeitfensterID=CONVERT(INT,SCOPE_IDENTITY());
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

GO

-- Optionale Suchfilter und Umkreissuche. Entfernung in Metern (WGS84).
CREATE PROCEDURE dbo.usp_BuecherSuchen
 @Titel NVARCHAR(200)=NULL, @Autor NVARCHAR(150)=NULL, @Genre NVARCHAR(80)=NULL,
 @Sprache NVARCHAR(30)=NULL, @Breitengrad FLOAT=NULL, @Laengengrad FLOAT=NULL,
 @RadiusKm FLOAT=5, @AusleiherID INT=NULL
AS
BEGIN
 SET NOCOUNT ON;
 IF (@Breitengrad IS NULL AND @Laengengrad IS NOT NULL) OR (@Breitengrad IS NOT NULL AND @Laengengrad IS NULL)
  THROW 51023,N'Beide Koordinaten angeben.',1;
 IF @Breitengrad NOT BETWEEN -90 AND 90 OR @Laengengrad NOT BETWEEN -180 AND 180 OR @RadiusKm IS NULL OR @RadiusKm<=0
  THROW 51024,N'Ungültige Koordinaten oder Radius.',1;
 DECLARE @Mitte GEOGRAPHY=NULL;
 IF @Breitengrad IS NOT NULL SET @Mitte=geography::Point(@Breitengrad,@Laengengrad,4326);
 -- EXISTS verhindert Mehrfachzeilen durch n:m-Beziehungen.
 SELECT v.AngebotID,v.BuchID,v.Titel,v.Sprache,v.Zustand,v.Ort,v.MaxDauerTage,v.[VersandMöglich],
        v.Position.Lat AS Breitengrad,v.Position.Long AS Laengengrad,
        CONVERT(DECIMAL(12,2),v.Position.STDistance(@Mitte)/1000.0) AS EntfernungKm
 FROM dbo.vVerfuegbareAngebote v
 WHERE (@AusleiherID IS NULL OR v.[EigentümerID]<>@AusleiherID)
 AND (@Titel IS NULL OR v.Titel LIKE N'%'+@Titel+N'%')
 AND (@Sprache IS NULL OR v.Sprache=@Sprache)
 AND (@Autor IS NULL OR EXISTS (SELECT 1 FROM dbo.BuchAutor ba JOIN dbo.Autor au ON au.AutorID=ba.AutorID WHERE ba.BuchID=v.BuchID AND au.Name LIKE N'%'+@Autor+N'%'))
 AND (@Genre IS NULL OR EXISTS (SELECT 1 FROM dbo.BuchGenre bg JOIN dbo.Genre g ON g.GenreID=bg.GenreID WHERE bg.BuchID=v.BuchID AND g.Name=@Genre))
 AND (@Mitte IS NULL OR v.Position.STDistance(@Mitte)<=@RadiusKm*1000.0)
 ORDER BY EntfernungKm,v.Titel,v.AngebotID;
END;

GO

-- Materialisiert den fachlichen Ablauf offener Anfragen.
CREATE PROCEDURE dbo.usp_ReservierungenBereinigen

AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- Gemeinsame Sperre schützt alle fachlichen Schreiboperationen vor Parallelzugriff.
        DECLARE @LockResult INT;
        EXEC @LockResult = sys.sp_getapplock @Resource=N'Buchtausch.Geschaeftsprozess', @LockMode=N'Exclusive', @LockOwner=N'Transaction', @LockTimeout=10000;
        IF @LockResult < 0 THROW 51000, N'Geschäftsprozess ist vorübergehend gesperrt.', 1;
        DECLARE @Jetzt DATETIME2(0)=SYSUTCDATETIME();
        -- Abgelaufene offene Anfragen materialisieren; der Lesezugriff berücksichtigt sie bereits.
        UPDATE dbo.Reservierung SET Status=N'Abgelaufen', EntscheidungAm=@Jetzt
        WHERE Status=N'Offen' AND DATEADD(HOUR,48,AnfrageAm)<=@Jetzt;
        -- Die gemeinsame Aktualisierung oben genügt; keine weiteren Datenänderungen.
        SELECT @Jetzt AS BereinigtAm;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO
-- Schema wurde angelegt. Jetzt 02_Testdaten.sql ausführen.
SELECT DB_NAME() AS Datenbank;
GO

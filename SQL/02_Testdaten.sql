-- Nach erfolgreicher Veröffentlichung einmal ausführen. Nur leere Tabellen werden befüllt.
USE Buchtausch;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
BEGIN TRY
 BEGIN TRANSACTION;
 -- Kein Überschreiben bereits vorhandener Daten; erneute Ausführung bricht ab.
 IF EXISTS (SELECT 1 FROM sys.tables t JOIN sys.partitions p ON p.object_id=t.object_id WHERE t.schema_id=SCHEMA_ID(N'dbo') AND p.index_id IN (0,1) AND p.rows>0)
  THROW 51101,N'Testdaten nur in leere Datenbank einfügen.',1;
 DECLARE @Jetzt DATETIME2(0)=SYSUTCDATETIME();
-- Standort: 12 fiktive Datensätze.
SET IDENTITY_INSERT dbo.Standort ON;
INSERT dbo.Standort (StandortID, [Straße], Hausnr, PLZ, Ort, Position) VALUES
    (1, N'Testweg 1', N'11', N'04109', N'Leipzig', geography::Point(51.3397,12.3731,4326)),
    (2, N'Testweg 2', N'12', N'04107', N'Leipzig', geography::Point(51.329,12.373,4326)),
    (3, N'Testweg 3', N'13', N'04317', N'Leipzig', geography::Point(51.327,12.397,4326)),
    (4, N'Testweg 4', N'14', N'04177', N'Leipzig', geography::Point(51.335,12.329,4326)),
    (5, N'Testweg 5', N'15', N'04155', N'Leipzig', geography::Point(51.361,12.366,4326)),
    (6, N'Testweg 6', N'16', N'04275', N'Leipzig', geography::Point(51.318,12.374,4326)),
    (7, N'Testweg 7', N'17', N'04416', N'Markkleeberg', geography::Point(51.275,12.38,4326)),
    (8, N'Testweg 8', N'18', N'04435', N'Schkeuditz', geography::Point(51.396,12.223,4326)),
    (9, N'Testweg 9', N'19', N'06108', N'Halle (Saale)', geography::Point(51.483,11.97,4326)),
    (10, N'Testweg 10', N'20', N'06667', N'Weißenfels', geography::Point(51.201,11.97,4326)),
    (11, N'Testweg 11', N'21', N'06217', N'Merseburg', geography::Point(51.356,11.996,4326)),
    (12, N'Testweg 12', N'22', N'04357', N'Leipzig', geography::Point(51.376,12.409,4326));
SET IDENTITY_INSERT dbo.Standort OFF;

-- Benutzer: 12 fiktive Datensätze.
SET IDENTITY_INSERT dbo.Benutzer ON;
INSERT dbo.Benutzer (BenutzerID, StandortID, Vorname, Nachname, EMail, Telefon) VALUES
    (1, 1, N'Lena', N'Beispiel', N'leser1@example.invalid', NULL),
    (2, 2, N'Noah', N'Muster', N'leser2@example.invalid', NULL),
    (3, 3, N'Mia', N'Leser', N'leser3@example.invalid', NULL),
    (4, 4, N'Paul', N'Buchner', N'leser4@example.invalid', NULL),
    (5, 5, N'Emilia', N'Fabel', N'leser5@example.invalid', NULL),
    (6, 6, N'Finn', N'Seiten', N'leser6@example.invalid', NULL),
    (7, 7, N'Hannah', N'Wort', N'leser7@example.invalid', NULL),
    (8, 8, N'Elias', N'Zeile', N'leser8@example.invalid', NULL),
    (9, 9, N'Clara', N'Roman', N'leser9@example.invalid', NULL),
    (10, 10, N'Leon', N'Feder', N'leser10@example.invalid', NULL),
    (11, 11, N'Sofia', N'Kapitel', N'leser11@example.invalid', NULL),
    (12, 12, N'Jonas', N'Lesezeit', N'leser12@example.invalid', NULL);
SET IDENTITY_INSERT dbo.Benutzer OFF;

-- Verlag: 12 fiktive Datensätze.
SET IDENTITY_INSERT dbo.Verlag ON;
INSERT dbo.Verlag (VerlagID, Name) VALUES
    (1, N'Fiktiver Verlag Nordlicht'),
    (2, N'Fiktiver Verlag Morgenrot'),
    (3, N'Fiktiver Verlag Feder'),
    (4, N'Fiktiver Verlag Blaustern'),
    (5, N'Fiktiver Verlag Leseinsel'),
    (6, N'Fiktiver Verlag Horizont'),
    (7, N'Fiktiver Verlag Waldweg'),
    (8, N'Fiktiver Verlag Wissensbrücke'),
    (9, N'Fiktiver Verlag Zeitreise'),
    (10, N'Fiktiver Verlag Mondschein'),
    (11, N'Fiktiver Verlag Sonnenwind'),
    (12, N'Fiktiver Verlag Silberblatt');
SET IDENTITY_INSERT dbo.Verlag OFF;

-- Autor: 12 fiktive Datensätze.
SET IDENTITY_INSERT dbo.Autor ON;
INSERT dbo.Autor (AutorID, Name) VALUES
    (1, N'Lena Buchner (fiktiv)'),
    (2, N'Noah Fabel (fiktiv)'),
    (3, N'Mia Seiten (fiktiv)'),
    (4, N'Paul Wort (fiktiv)'),
    (5, N'Emilia Zeile (fiktiv)'),
    (6, N'Finn Roman (fiktiv)'),
    (7, N'Hannah Feder (fiktiv)'),
    (8, N'Elias Kapitel (fiktiv)'),
    (9, N'Clara Lesezeit (fiktiv)'),
    (10, N'Leon Beispiel (fiktiv)'),
    (11, N'Sofia Muster (fiktiv)'),
    (12, N'Jonas Leser (fiktiv)');
SET IDENTITY_INSERT dbo.Autor OFF;

-- Genre: 12 fiktive Datensätze.
SET IDENTITY_INSERT dbo.Genre ON;
INSERT dbo.Genre (GenreID, Name) VALUES
    (1, N'Roman'),
    (2, N'Krimi'),
    (3, N'Fantasy'),
    (4, N'Science-Fiction'),
    (5, N'Sachbuch'),
    (6, N'Reise'),
    (7, N'Natur'),
    (8, N'Informatik'),
    (9, N'Historisch'),
    (10, N'Poesie'),
    (11, N'Abenteuer'),
    (12, N'Drama');
SET IDENTITY_INSERT dbo.Genre OFF;

-- Buch: 12 fiktive Datensätze.
SET IDENTITY_INSERT dbo.Buch ON;
INSERT dbo.Buch (BuchID, VerlagID, Titel, ISBN, Erscheinungsjahr, Sprache) VALUES
    (1, 1, N'Der Garten der Sterne', NULL, 2011, N'Deutsch'),
    (2, 2, N'Ein Winter am Meer', NULL, 2012, N'Deutsch'),
    (3, 3, N'Die verschwundene Bibliothek', NULL, 2013, N'Deutsch'),
    (4, 4, N'Wolken über Leipzig', NULL, 2014, N'Deutsch'),
    (5, 5, N'Das Rätsel der alten Uhr', NULL, 2015, N'Deutsch'),
    (6, 6, N'Mit dem Rad durch Europa', NULL, 2016, N'Englisch'),
    (7, 7, N'Die kleine Welt der Pflanzen', NULL, 2017, N'Deutsch'),
    (8, 8, N'SQL für Bücherfreunde', NULL, 2018, N'Deutsch'),
    (9, 9, N'Geschichten aus dem Morgen', NULL, 2019, N'Deutsch'),
    (10, 10, N'Das Haus im Nebel', NULL, 2020, N'Deutsch'),
    (11, 11, N'Eine Reise zu den Planeten', NULL, 2021, N'Englisch'),
    (12, 12, N'Der Klang der Stille', NULL, 2022, N'Deutsch');
SET IDENTITY_INSERT dbo.Buch OFF;

-- BuchAutor: 14 fiktive Datensätze.
INSERT dbo.BuchAutor (BuchID, AutorID) VALUES
    (1, 1),
    (2, 2),
    (3, 3),
    (4, 4),
    (5, 5),
    (6, 6),
    (7, 7),
    (8, 8),
    (9, 9),
    (10, 10),
    (11, 11),
    (12, 12),
    (3, 4),
    (8, 9);

-- BuchGenre: 14 fiktive Datensätze.
INSERT dbo.BuchGenre (BuchID, GenreID) VALUES
    (1, 3),
    (2, 1),
    (3, 2),
    (4, 1),
    (5, 2),
    (6, 6),
    (7, 7),
    (8, 8),
    (9, 9),
    (10, 2),
    (11, 4),
    (12, 10),
    (3, 11),
    (8, 5);

-- Buchexemplar: 24 fiktive Datensätze.
SET IDENTITY_INSERT dbo.Buchexemplar ON;
INSERT dbo.Buchexemplar (ExemplarID, BuchID, [EigentümerID], Zustand) VALUES
    (1, 1, 1, N'Sehr gut'),
    (2, 2, 2, N'Gut'),
    (3, 3, 3, N'Gebraucht'),
    (4, 4, 4, N'Wie neu'),
    (5, 5, 5, N'Sehr gut'),
    (6, 6, 6, N'Gut'),
    (7, 7, 7, N'Gebraucht'),
    (8, 8, 8, N'Wie neu'),
    (9, 9, 9, N'Sehr gut'),
    (10, 10, 10, N'Gut'),
    (11, 11, 11, N'Gebraucht'),
    (12, 12, 12, N'Wie neu'),
    (13, 1, 2, N'Sehr gut'),
    (14, 2, 3, N'Gut'),
    (15, 3, 4, N'Gebraucht'),
    (16, 4, 5, N'Wie neu'),
    (17, 5, 6, N'Sehr gut'),
    (18, 6, 7, N'Gut'),
    (19, 7, 8, N'Gebraucht'),
    (20, 8, 9, N'Wie neu'),
    (21, 9, 10, N'Sehr gut'),
    (22, 10, 11, N'Gut'),
    (23, 11, 12, N'Gebraucht'),
    (24, 12, 1, N'Wie neu');
SET IDENTITY_INSERT dbo.Buchexemplar OFF;

-- Ausleihangebot: 24 fiktive Datensätze.
SET IDENTITY_INSERT dbo.Ausleihangebot ON;
INSERT dbo.Ausleihangebot (AngebotID, ExemplarID, StandortID, MaxDauerTage, [VersandMöglich], Aktiv, ErstelltAm) VALUES
    (1, 1, 1, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (2, 2, 2, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (3, 3, 3, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (4, 4, 4, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (5, 5, 5, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (6, 6, 6, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (7, 7, 7, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (8, 8, 8, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (9, 9, 9, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (10, 10, 10, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (11, 11, 11, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (12, 12, 12, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (13, 13, 2, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (14, 14, 3, 28, 0, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (15, 15, 4, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (16, 16, 5, 28, 1, 0, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (17, 17, 6, 14, 0, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (18, 18, 7, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (19, 19, 8, 28, 0, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (20, 20, 9, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (21, 21, 10, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (22, 22, 11, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (23, 23, 12, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt))),
    (24, 24, 1, 28, 1, 1, DATEADD(HOUR,0,DATEADD(DAY,-120,@Jetzt)));
SET IDENTITY_INSERT dbo.Ausleihangebot OFF;

-- Abholzeitfenster: 26 fiktive Datensätze.
SET IDENTITY_INSERT dbo.Abholzeitfenster ON;
INSERT dbo.Abholzeitfenster (ZeitfensterID, AngebotID, Beginn, Ende) VALUES
    (1, 1, DATEADD(HOUR,0,DATEADD(DAY,8,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,8,@Jetzt))),
    (2, 2, DATEADD(HOUR,0,DATEADD(DAY,9,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,9,@Jetzt))),
    (3, 3, DATEADD(HOUR,0,DATEADD(DAY,10,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,10,@Jetzt))),
    (4, 4, DATEADD(HOUR,0,DATEADD(DAY,11,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,11,@Jetzt))),
    (5, 5, DATEADD(HOUR,0,DATEADD(DAY,12,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,12,@Jetzt))),
    (6, 6, DATEADD(HOUR,0,DATEADD(DAY,13,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,13,@Jetzt))),
    (7, 7, DATEADD(HOUR,0,DATEADD(DAY,14,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,14,@Jetzt))),
    (8, 8, DATEADD(HOUR,0,DATEADD(DAY,15,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,15,@Jetzt))),
    (9, 9, DATEADD(HOUR,0,DATEADD(DAY,16,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,16,@Jetzt))),
    (10, 10, DATEADD(HOUR,0,DATEADD(DAY,17,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,17,@Jetzt))),
    (11, 11, DATEADD(HOUR,0,DATEADD(DAY,18,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,18,@Jetzt))),
    (12, 12, DATEADD(HOUR,0,DATEADD(DAY,19,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,19,@Jetzt))),
    (13, 13, DATEADD(HOUR,0,DATEADD(DAY,20,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,20,@Jetzt))),
    (14, 14, DATEADD(HOUR,0,DATEADD(DAY,21,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,21,@Jetzt))),
    (15, 15, DATEADD(HOUR,0,DATEADD(DAY,22,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,22,@Jetzt))),
    (16, 16, DATEADD(HOUR,0,DATEADD(DAY,23,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,23,@Jetzt))),
    (17, 17, DATEADD(HOUR,0,DATEADD(DAY,24,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,24,@Jetzt))),
    (18, 18, DATEADD(HOUR,0,DATEADD(DAY,25,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,25,@Jetzt))),
    (19, 19, DATEADD(HOUR,0,DATEADD(DAY,26,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,26,@Jetzt))),
    (20, 20, DATEADD(HOUR,0,DATEADD(DAY,27,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,27,@Jetzt))),
    (21, 21, DATEADD(HOUR,0,DATEADD(DAY,28,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,28,@Jetzt))),
    (22, 22, DATEADD(HOUR,0,DATEADD(DAY,29,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,29,@Jetzt))),
    (23, 23, DATEADD(HOUR,0,DATEADD(DAY,30,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,30,@Jetzt))),
    (24, 24, DATEADD(HOUR,0,DATEADD(DAY,31,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,31,@Jetzt))),
    (25, 17, DATEADD(HOUR,0,DATEADD(DAY,20,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,20,@Jetzt))),
    (26, 18, DATEADD(HOUR,0,DATEADD(DAY,21,@Jetzt)), DATEADD(HOUR,2,DATEADD(DAY,21,@Jetzt)));
SET IDENTITY_INSERT dbo.Abholzeitfenster OFF;

-- Reservierung: 16 fiktive Datensätze.
SET IDENTITY_INSERT dbo.Reservierung ON;
INSERT dbo.Reservierung (ReservierungID, AngebotID, AusleiherID, ZeitfensterID, AnfrageAm, EntscheidungAm, DauerTage, Status, [Übergabeart]) VALUES
    (1, 1, 2, NULL, DATEADD(HOUR,0,DATEADD(DAY,-61,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-60,@Jetzt)), 14, N'Überführt', N'Versand'),
    (2, 2, 3, NULL, DATEADD(HOUR,0,DATEADD(DAY,-60,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-59,@Jetzt)), 14, N'Überführt', N'Versand'),
    (3, 3, 4, NULL, DATEADD(HOUR,0,DATEADD(DAY,-59,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-58,@Jetzt)), 14, N'Überführt', N'Versand'),
    (4, 4, 5, NULL, DATEADD(HOUR,0,DATEADD(DAY,-58,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-57,@Jetzt)), 14, N'Überführt', N'Versand'),
    (5, 5, 6, NULL, DATEADD(HOUR,0,DATEADD(DAY,-57,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-56,@Jetzt)), 14, N'Überführt', N'Versand'),
    (6, 6, 7, NULL, DATEADD(HOUR,0,DATEADD(DAY,-56,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-55,@Jetzt)), 14, N'Überführt', N'Versand'),
    (7, 7, 8, NULL, DATEADD(HOUR,0,DATEADD(DAY,-55,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-54,@Jetzt)), 14, N'Überführt', N'Versand'),
    (8, 8, 9, NULL, DATEADD(HOUR,0,DATEADD(DAY,-54,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-53,@Jetzt)), 14, N'Überführt', N'Versand'),
    (9, 9, 10, NULL, DATEADD(HOUR,0,DATEADD(DAY,-53,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-52,@Jetzt)), 14, N'Überführt', N'Versand'),
    (10, 10, 11, NULL, DATEADD(HOUR,0,DATEADD(DAY,-52,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-51,@Jetzt)), 14, N'Überführt', N'Versand'),
    (11, 11, 12, NULL, DATEADD(HOUR,0,DATEADD(DAY,-22,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-21,@Jetzt)), 14, N'Überführt', N'Versand'),
    (12, 12, 1, NULL, DATEADD(HOUR,0,DATEADD(DAY,-5,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-4,@Jetzt)), 14, N'Überführt', N'Versand'),
    (13, 13, 3, NULL, DATEADD(HOUR,-2,DATEADD(DAY,0,@Jetzt)), NULL, 14, N'Offen', N'Versand'),
    (14, 14, 4, 14, DATEADD(HOUR,-3,DATEADD(DAY,0,@Jetzt)), DATEADD(HOUR,-2,DATEADD(DAY,0,@Jetzt)), 14, N'Bestätigt', N'Abholung'),
    (15, 15, 5, NULL, DATEADD(HOUR,0,DATEADD(DAY,-3,@Jetzt)), NULL, 14, N'Offen', N'Versand'),
    (16, 16, 6, NULL, DATEADD(HOUR,0,DATEADD(DAY,-5,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-4,@Jetzt)), 14, N'Abgelehnt', N'Versand');
SET IDENTITY_INSERT dbo.Reservierung OFF;

-- Ausleihe: 12 fiktive Datensätze.
SET IDENTITY_INSERT dbo.Ausleihe ON;
INSERT dbo.Ausleihe (AusleiheID, ReservierungID, Beginn, [FälligAm], [RückgabeAm]) VALUES
    (1, 1, DATEADD(HOUR,0,DATEADD(DAY,-59,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-45,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-47,@Jetzt))),
    (2, 2, DATEADD(HOUR,0,DATEADD(DAY,-58,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-44,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-46,@Jetzt))),
    (3, 3, DATEADD(HOUR,0,DATEADD(DAY,-57,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-43,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-45,@Jetzt))),
    (4, 4, DATEADD(HOUR,0,DATEADD(DAY,-56,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-42,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-44,@Jetzt))),
    (5, 5, DATEADD(HOUR,0,DATEADD(DAY,-55,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-41,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-43,@Jetzt))),
    (6, 6, DATEADD(HOUR,0,DATEADD(DAY,-54,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-40,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-42,@Jetzt))),
    (7, 7, DATEADD(HOUR,0,DATEADD(DAY,-53,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-39,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-41,@Jetzt))),
    (8, 8, DATEADD(HOUR,0,DATEADD(DAY,-52,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-38,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-40,@Jetzt))),
    (9, 9, DATEADD(HOUR,0,DATEADD(DAY,-51,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-37,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-39,@Jetzt))),
    (10, 10, DATEADD(HOUR,0,DATEADD(DAY,-50,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-36,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-38,@Jetzt))),
    (11, 11, DATEADD(HOUR,0,DATEADD(DAY,-20,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-6,@Jetzt)), NULL),
    (12, 12, DATEADD(HOUR,0,DATEADD(DAY,-3,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,11,@Jetzt)), NULL);
SET IDENTITY_INSERT dbo.Ausleihe OFF;

-- Versand: 12 fiktive Datensätze.
SET IDENTITY_INSERT dbo.Versand ON;
INSERT dbo.Versand (VersandID, AusleiheID, ZielStandortID, VersandAm, ZustellungAm, Sendungsnr) VALUES
    (1, 1, 2, DATEADD(HOUR,0,DATEADD(DAY,-59,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-57,@Jetzt)), N'DEMO-0001'),
    (2, 2, 3, DATEADD(HOUR,0,DATEADD(DAY,-58,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-56,@Jetzt)), N'DEMO-0002'),
    (3, 3, 4, DATEADD(HOUR,0,DATEADD(DAY,-57,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-55,@Jetzt)), N'DEMO-0003'),
    (4, 4, 5, DATEADD(HOUR,0,DATEADD(DAY,-56,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-54,@Jetzt)), N'DEMO-0004'),
    (5, 5, 6, DATEADD(HOUR,0,DATEADD(DAY,-55,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-53,@Jetzt)), N'DEMO-0005'),
    (6, 6, 7, DATEADD(HOUR,0,DATEADD(DAY,-54,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-52,@Jetzt)), N'DEMO-0006'),
    (7, 7, 8, DATEADD(HOUR,0,DATEADD(DAY,-53,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-51,@Jetzt)), N'DEMO-0007'),
    (8, 8, 9, DATEADD(HOUR,0,DATEADD(DAY,-52,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-50,@Jetzt)), N'DEMO-0008'),
    (9, 9, 10, DATEADD(HOUR,0,DATEADD(DAY,-51,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-49,@Jetzt)), N'DEMO-0009'),
    (10, 10, 11, DATEADD(HOUR,0,DATEADD(DAY,-50,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-48,@Jetzt)), N'DEMO-0010'),
    (11, 11, 12, DATEADD(HOUR,0,DATEADD(DAY,-20,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-18,@Jetzt)), N'DEMO-0011'),
    (12, 12, 1, DATEADD(HOUR,0,DATEADD(DAY,-3,@Jetzt)), DATEADD(HOUR,0,DATEADD(DAY,-1,@Jetzt)), N'DEMO-0012');
SET IDENTITY_INSERT dbo.Versand OFF;

-- Bewertung: 10 fiktive Datensätze.
SET IDENTITY_INSERT dbo.Bewertung ON;
INSERT dbo.Bewertung (BewertungID, AusleiheID, Sterne, Kommentar, ErstelltAm) VALUES
    (1, 1, 4, N'Fiktives Feedback: gut lesbares Exemplar.', DATEADD(HOUR,0,DATEADD(DAY,-46,@Jetzt))),
    (2, 2, 5, N'Fiktives Feedback: gut lesbares Exemplar.', DATEADD(HOUR,0,DATEADD(DAY,-45,@Jetzt))),
    (3, 3, 3, N'Fiktives Feedback: gut lesbares Exemplar.', DATEADD(HOUR,0,DATEADD(DAY,-44,@Jetzt))),
    (4, 4, 4, N'Fiktives Feedback: gut lesbares Exemplar.', DATEADD(HOUR,0,DATEADD(DAY,-43,@Jetzt))),
    (5, 5, 5, N'Fiktives Feedback: gut lesbares Exemplar.', DATEADD(HOUR,0,DATEADD(DAY,-42,@Jetzt))),
    (6, 6, 3, N'Fiktives Feedback: gut lesbares Exemplar.', DATEADD(HOUR,0,DATEADD(DAY,-41,@Jetzt))),
    (7, 7, 4, N'Fiktives Feedback: gut lesbares Exemplar.', DATEADD(HOUR,0,DATEADD(DAY,-40,@Jetzt))),
    (8, 8, 5, N'Fiktives Feedback: gut lesbares Exemplar.', DATEADD(HOUR,0,DATEADD(DAY,-39,@Jetzt))),
    (9, 9, 3, N'Fiktives Feedback: gut lesbares Exemplar.', DATEADD(HOUR,0,DATEADD(DAY,-38,@Jetzt))),
    (10, 10, 4, N'Fiktives Feedback: gut lesbares Exemplar.', DATEADD(HOUR,0,DATEADD(DAY,-37,@Jetzt)));
SET IDENTITY_INSERT dbo.Bewertung OFF;

 COMMIT TRANSACTION;
 PRINT N'Testdaten erfolgreich eingefügt.';
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
GO

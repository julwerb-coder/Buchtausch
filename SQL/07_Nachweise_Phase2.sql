-- Phase 2: zusätzliche Nachweisabfragen (nur lesend).
-- Pro Block markieren und F5. Keine Daten neu einfügen.
USE [Buchtausch];
GO

-- T01 / Folie 04
IF (SELECT COUNT(*) FROM dbo.Standort) < 10 THROW 51102,N'T01: Weniger als 10 Datensätze.',1;
SELECT StandortID, [Straße], Hausnr, PLZ, Ort, Position.Lat AS Breitengrad, Position.Long AS Laengengrad FROM dbo.Standort ORDER BY StandortID;
GO

-- T02 / Folie 05
IF (SELECT COUNT(*) FROM dbo.Benutzer) < 10 THROW 51102,N'T02: Weniger als 10 Datensätze.',1;
SELECT BenutzerID, StandortID, Vorname, Nachname, EMail, Telefon FROM dbo.Benutzer ORDER BY BenutzerID;
GO

-- T03 / Folie 06
IF (SELECT COUNT(*) FROM dbo.Verlag) < 10 THROW 51102,N'T03: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Verlag ORDER BY VerlagID;
GO

-- T04 / Folie 07
IF (SELECT COUNT(*) FROM dbo.Autor) < 10 THROW 51102,N'T04: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Autor ORDER BY AutorID;
GO

-- T05 / Folie 08
IF (SELECT COUNT(*) FROM dbo.Genre) < 10 THROW 51102,N'T05: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Genre ORDER BY GenreID;
GO

-- T06 / Folie 09
IF (SELECT COUNT(*) FROM dbo.Buch) < 10 THROW 51102,N'T06: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Buch ORDER BY BuchID;
GO

-- T07 / Folie 10
IF (SELECT COUNT(*) FROM dbo.BuchAutor) < 10 THROW 51102,N'T07: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.BuchAutor ORDER BY BuchID, AutorID;
GO

-- T08 / Folie 11
IF (SELECT COUNT(*) FROM dbo.BuchGenre) < 10 THROW 51102,N'T08: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.BuchGenre ORDER BY BuchID, GenreID;
GO

-- T09 / Folie 12
IF (SELECT COUNT(*) FROM dbo.Buchexemplar) < 10 THROW 51102,N'T09: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Buchexemplar ORDER BY ExemplarID;
GO

-- T10 / Folie 13
IF (SELECT COUNT(*) FROM dbo.Ausleihangebot) < 10 THROW 51102,N'T10: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Ausleihangebot ORDER BY AngebotID;
GO

-- T11 / Folie 14
IF (SELECT COUNT(*) FROM dbo.Abholzeitfenster) < 10 THROW 51102,N'T11: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Abholzeitfenster ORDER BY ZeitfensterID;
GO

-- T12 / Folie 15
IF (SELECT COUNT(*) FROM dbo.Reservierung) < 10 THROW 51102,N'T12: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Reservierung ORDER BY ReservierungID;
GO

-- T13 / Folie 16
IF (SELECT COUNT(*) FROM dbo.Ausleihe) < 10 THROW 51102,N'T13: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Ausleihe ORDER BY AusleiheID;
GO

-- T14 / Folie 17
IF (SELECT COUNT(*) FROM dbo.Versand) < 10 THROW 51102,N'T14: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Versand ORDER BY VersandID;
GO

-- T15 / Folie 18
IF (SELECT COUNT(*) FROM dbo.Bewertung) < 10 THROW 51102,N'T15: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Bewertung ORDER BY BewertungID;
GO

-- M01 / Folie 19: tatsächliche Zeilenanzahl je Tabelle und Gesamtzahl
WITH Bestaende AS (
SELECT N'Standort' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Standort]
UNION ALL
SELECT N'Benutzer' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Benutzer]
UNION ALL
SELECT N'Verlag' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Verlag]
UNION ALL
SELECT N'Autor' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Autor]
UNION ALL
SELECT N'Genre' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Genre]
UNION ALL
SELECT N'Buch' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Buch]
UNION ALL
SELECT N'BuchAutor' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[BuchAutor]
UNION ALL
SELECT N'BuchGenre' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[BuchGenre]
UNION ALL
SELECT N'Buchexemplar' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Buchexemplar]
UNION ALL
SELECT N'Ausleihangebot' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Ausleihangebot]
UNION ALL
SELECT N'Abholzeitfenster' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Abholzeitfenster]
UNION ALL
SELECT N'Reservierung' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Reservierung]
UNION ALL
SELECT N'Ausleihe' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Ausleihe]
UNION ALL
SELECT N'Versand' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Versand]
UNION ALL
SELECT N'Bewertung' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Bewertung]
)
SELECT CASE WHEN GROUPING(Tabelle)=1 THEN N'GESAMT' ELSE Tabelle END AS Tabelle,
       SUM(Datensaetze) AS Datensaetze
FROM Bestaende
GROUP BY GROUPING SETS ((Tabelle), ())
ORDER BY GROUPING(Tabelle), Tabelle;
GO

-- A04 / Folie 21
SELECT b.Titel,a.Name AS Autor FROM dbo.Buch b JOIN dbo.BuchAutor ba ON ba.BuchID=b.BuchID JOIN dbo.Autor a ON a.AutorID=ba.AutorID ORDER BY b.Titel,a.Name;
GO

-- A05 / Folie 22
SELECT b.Titel,g.Name AS Genre FROM dbo.Buch b JOIN dbo.BuchGenre bg ON bg.BuchID=b.BuchID JOIN dbo.Genre g ON g.GenreID=bg.GenreID ORDER BY b.Titel,g.Name;
GO

-- A06 / Folie 23
SELECT u.BenutzerID,u.Vorname,u.Nachname,r.ReservierungID,r.Status,a.AngebotID FROM dbo.Benutzer u JOIN dbo.Reservierung r ON r.AusleiherID=u.BenutzerID JOIN dbo.Ausleihangebot a ON a.AngebotID=r.AngebotID ORDER BY r.ReservierungID;
GO

-- A02 / Folie 24
EXEC dbo.usp_BuecherSuchen @Breitengrad=51.3397,@Laengengrad=12.3731,@RadiusKm=5,@AusleiherID=1;
GO

-- M02 / optionale Metadaten: tatsächliche Objekte
SELECT (SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID(N'dbo')) AS Tabellen,
       (SELECT COUNT(*) FROM sys.views WHERE schema_id=SCHEMA_ID(N'dbo')) AS Views,
       (SELECT COUNT(*) FROM sys.procedures WHERE schema_id=SCHEMA_ID(N'dbo')) AS Prozeduren;
GO

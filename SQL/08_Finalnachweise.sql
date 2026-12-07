-- Phase 3: lesende Nachweise für den finalen Datenbankstand.
-- In SSMS gegen localhost ausführen; kein erneuter Datenimport und kein Deployment.
USE [Buchtausch];
GO
IF DB_NAME() <> N'Buchtausch'
    THROW 51200, N'Falsche Zieldatenbank. Abbruch.', 1;

-- F01: Exakte Zeilenzahlen per COUNT_BIG; keine Mehrfachzählung durch Indizes.
-- Die 15 erwarteten Tabellen werden direkt abgefragt. Metadaten zählen alle dbo-Objekte.
;WITH Bestaende AS (
    SELECT N'Abholzeitfenster' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Abholzeitfenster]
    UNION ALL
    SELECT N'Ausleihangebot' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Ausleihangebot]
    UNION ALL
    SELECT N'Ausleihe' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Ausleihe]
    UNION ALL
    SELECT N'Autor' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Autor]
    UNION ALL
    SELECT N'Benutzer' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Benutzer]
    UNION ALL
    SELECT N'Bewertung' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Bewertung]
    UNION ALL
    SELECT N'Buch' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Buch]
    UNION ALL
    SELECT N'BuchAutor' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[BuchAutor]
    UNION ALL
    SELECT N'Buchexemplar' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Buchexemplar]
    UNION ALL
    SELECT N'BuchGenre' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[BuchGenre]
    UNION ALL
    SELECT N'Genre' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Genre]
    UNION ALL
    SELECT N'Reservierung' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Reservierung]
    UNION ALL
    SELECT N'Standort' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Standort]
    UNION ALL
    SELECT N'Verlag' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Verlag]
    UNION ALL
    SELECT N'Versand' AS Tabelle, COUNT_BIG(*) AS Datensaetze FROM dbo.[Versand]
)
SELECT (SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID(N'dbo') AND is_ms_shipped=0) AS Tabellen,
       (SELECT COUNT(*) FROM sys.views WHERE schema_id=SCHEMA_ID(N'dbo') AND is_ms_shipped=0) AS Views,
       (SELECT COUNT(*) FROM sys.procedures WHERE schema_id=SCHEMA_ID(N'dbo') AND is_ms_shipped=0) AS Prozeduren,
       SUM(Datensaetze) AS Gesamtbestand,
       MIN(Datensaetze) AS KleinsterTabellenbestand,
       SUM(CASE WHEN Datensaetze < 10 THEN 1 ELSE 0 END) AS TabellenUnter10
FROM Bestaende;

-- F02: Physisch zugewiesene Dateigröße, in MB (8-KiB-Seiten / 128).
-- Log und Datendateien getrennt; dies ist nicht die reine Nutzdatenmenge.
SELECT CONVERT(decimal(18,2), SUM(CASE WHEN type=0 THEN CONVERT(bigint,size) ELSE 0 END)/128.0) AS Daten_MB,
       CONVERT(decimal(18,2), SUM(CASE WHEN type=1 THEN CONVERT(bigint,size) ELSE 0 END)/128.0) AS Log_MB,
       CONVERT(decimal(18,2), SUM(CONVERT(bigint,size))/128.0) AS Gesamt_MB,
       SYSUTCDATETIME() AS Messzeit_UTC
FROM sys.database_files;

-- F03: Prüfung der Fremdschlüssel- und CHECK-Constraints; keine Reparaturoption.
-- Erwartet: keine Ergebniszeilen mit Verletzungen. Zusätzlich Meldungsfenster prüfen.
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS, ALL_ERRORMSGS;
SELECT DB_NAME() AS Datenbank, SYSUTCDATETIME() AS Pruefzeit_UTC;

-- F04 (optional): einzelne Dateien und Speicherbelegung zur Vertiefung.
SELECT name AS Dateiname, type_desc AS Dateityp,
       CONVERT(decimal(18,2), size/128.0) AS Dateigroesse_MB
FROM sys.database_files;
EXEC sys.sp_spaceused;

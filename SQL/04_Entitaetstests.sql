-- Ein eigener Testblock pro Entität. Für Screenshots jeweils genau einen Block markieren.
USE Buchtausch;
GO
-- T01: Standort; erwartet mindestens 10 Datensätze, keine Fehler.
IF (SELECT COUNT(*) FROM dbo.Standort) < 10 THROW 51102,N'T01: Weniger als 10 Datensätze.',1;
SELECT StandortID, [Straße], Hausnr, PLZ, Ort, Position.Lat AS Breitengrad, Position.Long AS Laengengrad FROM dbo.Standort ORDER BY StandortID;
GO
-- T02: Benutzer; erwartet mindestens 10 Datensätze, keine Fehler.
IF (SELECT COUNT(*) FROM dbo.Benutzer) < 10 THROW 51102,N'T02: Weniger als 10 Datensätze.',1;
SELECT BenutzerID, StandortID, Vorname, Nachname, EMail, Telefon FROM dbo.Benutzer ORDER BY BenutzerID;
GO
-- T03: Verlag; erwartet mindestens 10 Datensätze, keine Fehler.
IF (SELECT COUNT(*) FROM dbo.Verlag) < 10 THROW 51102,N'T03: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Verlag ORDER BY VerlagID;
GO
-- T04: Autor; erwartet mindestens 10 Datensätze, keine Fehler.
IF (SELECT COUNT(*) FROM dbo.Autor) < 10 THROW 51102,N'T04: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Autor ORDER BY AutorID;
GO
-- T05: Genre; erwartet mindestens 10 Datensätze, keine Fehler.
IF (SELECT COUNT(*) FROM dbo.Genre) < 10 THROW 51102,N'T05: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Genre ORDER BY GenreID;
GO
-- T06: Buch; erwartet mindestens 10 Datensätze, keine Fehler.
IF (SELECT COUNT(*) FROM dbo.Buch) < 10 THROW 51102,N'T06: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Buch ORDER BY BuchID;
GO
-- T07: BuchAutor; erwartet mindestens 10 Datensätze, keine Fehler.
IF (SELECT COUNT(*) FROM dbo.BuchAutor) < 10 THROW 51102,N'T07: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.BuchAutor ORDER BY BuchID, AutorID;
GO
-- T08: BuchGenre; erwartet mindestens 10 Datensätze, keine Fehler.
IF (SELECT COUNT(*) FROM dbo.BuchGenre) < 10 THROW 51102,N'T08: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.BuchGenre ORDER BY BuchID, GenreID;
GO
-- T09: Buchexemplar; erwartet mindestens 10 Datensätze, keine Fehler.
IF (SELECT COUNT(*) FROM dbo.Buchexemplar) < 10 THROW 51102,N'T09: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Buchexemplar ORDER BY ExemplarID;
GO
-- T10: Ausleihangebot; erwartet mindestens 10 Datensätze, keine Fehler.
IF (SELECT COUNT(*) FROM dbo.Ausleihangebot) < 10 THROW 51102,N'T10: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Ausleihangebot ORDER BY AngebotID;
GO
-- T11: Abholzeitfenster; erwartet mindestens 10 Datensätze, keine Fehler.
IF (SELECT COUNT(*) FROM dbo.Abholzeitfenster) < 10 THROW 51102,N'T11: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Abholzeitfenster ORDER BY ZeitfensterID;
GO
-- T12: Reservierung; erwartet mindestens 10 Datensätze, keine Fehler.
IF (SELECT COUNT(*) FROM dbo.Reservierung) < 10 THROW 51102,N'T12: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Reservierung ORDER BY ReservierungID;
GO
-- T13: Ausleihe; erwartet mindestens 10 Datensätze, keine Fehler.
IF (SELECT COUNT(*) FROM dbo.Ausleihe) < 10 THROW 51102,N'T13: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Ausleihe ORDER BY AusleiheID;
GO
-- T14: Versand; erwartet mindestens 10 Datensätze, keine Fehler.
IF (SELECT COUNT(*) FROM dbo.Versand) < 10 THROW 51102,N'T14: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Versand ORDER BY VersandID;
GO
-- T15: Bewertung; erwartet mindestens 10 Datensätze, keine Fehler.
IF (SELECT COUNT(*) FROM dbo.Bewertung) < 10 THROW 51102,N'T15: Weniger als 10 Datensätze.',1;
SELECT * FROM dbo.Bewertung ORDER BY BewertungID;
GO

-- Fachliche Beispielabfragen; jeder Block lässt sich einzeln markieren und mit F5 ausführen.
USE Buchtausch;
GO
-- A01: verfügbare Angebote (ohne gesperrte/ausgeliehene Exemplare).
SELECT AngebotID,Titel,Zustand,Ort,MaxDauerTage,[VersandMöglich] FROM dbo.vVerfuegbareAngebote ORDER BY AngebotID;
GO
-- A02: Umkreissuche um Leipzig, Radius 5 km, ohne eigene Exemplare von Benutzer 1.
EXEC dbo.usp_BuecherSuchen @Breitengrad=51.3397,@Laengengrad=12.3731,@RadiusKm=5,@AusleiherID=1;
GO
-- A03: Suche nach Sprache, Titel, Autor oder Genre (Filter kombinierbar).
EXEC dbo.usp_BuecherSuchen @Sprache=N'Deutsch',@Genre=N'Krimi';
GO
-- A04: Drei-Tabellen-Join 1: Buch – BuchAutor – Autor.
SELECT b.Titel,a.Name AS Autor FROM dbo.Buch b JOIN dbo.BuchAutor ba ON ba.BuchID=b.BuchID JOIN dbo.Autor a ON a.AutorID=ba.AutorID ORDER BY b.Titel,a.Name;
GO
-- A05: Drei-Tabellen-Join 2: Buch – BuchGenre – Genre.
SELECT b.Titel,g.Name AS Genre FROM dbo.Buch b JOIN dbo.BuchGenre bg ON bg.BuchID=b.BuchID JOIN dbo.Genre g ON g.GenreID=bg.GenreID ORDER BY b.Titel,g.Name;
GO
-- A06: Drei-Tabellen-Join 3: Benutzer – Reservierung – Ausleihangebot.
SELECT u.BenutzerID,u.Vorname,u.Nachname,r.ReservierungID,r.Status,a.AngebotID FROM dbo.Benutzer u JOIN dbo.Reservierung r ON r.AusleiherID=u.BenutzerID JOIN dbo.Ausleihangebot a ON a.AngebotID=r.AngebotID ORDER BY r.ReservierungID;
GO
-- A07: fachlicher Reservierungsstatus berücksichtigt Ablauf auch ohne Hintergrundjob.
SELECT * FROM dbo.vReservierungsstatus ORDER BY ReservierungID;
GO
-- A08: aktuell überfällige Ausleihen.
SELECT * FROM dbo.vUeberfaelligeAusleihen ORDER BY [FälligAm];
GO
-- A09: Bewertungen pro Buch.
SELECT * FROM dbo.vBuchbewertungen ORDER BY AnzahlBewertungen DESC,Titel;
GO
-- A10: freie künftige Abholfenster verfügbarer Angebote.
SELECT z.ZeitfensterID,z.AngebotID,v.Titel,z.Beginn,z.Ende FROM dbo.Abholzeitfenster z JOIN dbo.vVerfuegbareAngebote v ON v.AngebotID=z.AngebotID WHERE z.Beginn>SYSUTCDATETIME() ORDER BY z.Beginn;
GO
-- A11: Exemplare und Angebote des Eigentümers 1.
SELECT e.ExemplarID,b.Titel,e.Zustand,a.AngebotID,a.Aktiv FROM dbo.Buchexemplar e JOIN dbo.Buch b ON b.BuchID=e.BuchID LEFT JOIN dbo.Ausleihangebot a ON a.ExemplarID=e.ExemplarID WHERE e.[EigentümerID]=1;
GO
-- A12: Versandhistorie.
SELECT v.VersandID,l.AusleiheID,v.Sendungsnr,v.VersandAm,v.ZustellungAm,s.Ort AS Zielort FROM dbo.Versand v JOIN dbo.Ausleihe l ON l.AusleiheID=v.AusleiheID JOIN dbo.Standort s ON s.StandortID=v.ZielStandortID ORDER BY v.VersandID;
GO

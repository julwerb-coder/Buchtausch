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

-- Nur noch nicht zurückgegebene, fällige Ausleihen.
CREATE VIEW dbo.vUeberfaelligeAusleihen AS
SELECT l.AusleiheID, r.AusleiherID, b.Titel, l.Beginn, l.[FälligAm],
       DATEDIFF(DAY,l.[FälligAm],SYSUTCDATETIME()) AS KalendertageUeberfaellig
FROM dbo.Ausleihe l JOIN dbo.Reservierung r ON r.ReservierungID=l.ReservierungID
JOIN dbo.Ausleihangebot a ON a.AngebotID=r.AngebotID
JOIN dbo.Buchexemplar e ON e.ExemplarID=a.ExemplarID
JOIN dbo.Buch b ON b.BuchID=e.BuchID
WHERE l.[RückgabeAm] IS NULL AND l.[FälligAm] < SYSUTCDATETIME();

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

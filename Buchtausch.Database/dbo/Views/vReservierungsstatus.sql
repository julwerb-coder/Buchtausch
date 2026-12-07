-- Fachlicher Ablaufstatus auch dann korrekt, wenn seit 48 h kein Schreibzugriff stattgefunden hat.
CREATE VIEW dbo.vReservierungsstatus AS
SELECT ReservierungID, AngebotID, AusleiherID, ZeitfensterID, AnfrageAm, EntscheidungAm,
       DauerTage, [Übergabeart], Status AS GespeicherterStatus,
       CASE WHEN Status = N'Offen' AND DATEADD(HOUR,48,AnfrageAm) <= SYSUTCDATETIME()
            THEN N'Abgelaufen' ELSE Status END AS EffektiverStatus
FROM dbo.Reservierung;

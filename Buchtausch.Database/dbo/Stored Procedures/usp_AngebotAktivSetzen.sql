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

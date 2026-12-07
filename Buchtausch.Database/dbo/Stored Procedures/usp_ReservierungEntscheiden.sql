-- Bestätigung oder Ablehnung durch den Eigentümer.
CREATE PROCEDURE dbo.usp_ReservierungEntscheiden
    @ReservierungID INT, @EigentuemerID INT, @Bestaetigen BIT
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
        -- Nur der Eigentümer des betroffenen Exemplars darf entscheiden.
        IF @Bestaetigen IS NULL OR NOT EXISTS (
         SELECT 1 FROM dbo.Reservierung r JOIN dbo.Ausleihangebot a ON a.AngebotID=r.AngebotID
         JOIN dbo.Buchexemplar e ON e.ExemplarID=a.ExemplarID
         WHERE r.ReservierungID=@ReservierungID AND r.Status=N'Offen' AND e.[EigentümerID]=@EigentuemerID)
         THROW 51009,N'Keine offene Anfrage oder Eigentümer nicht berechtigt.',1;
        IF @Bestaetigen=1 AND EXISTS (SELECT 1 FROM dbo.Reservierung r JOIN dbo.Abholzeitfenster z ON z.ZeitfensterID=r.ZeitfensterID WHERE r.ReservierungID=@ReservierungID AND z.Beginn<=@Jetzt)
         THROW 51010,N'Abholzeitfenster hat bereits begonnen.',1;
        -- Entscheidung und Zeitpunkt werden gemeinsam gespeichert.
        UPDATE dbo.Reservierung SET Status=CASE WHEN @Bestaetigen=1 THEN N'Bestätigt' ELSE N'Abgelehnt' END, EntscheidungAm=@Jetzt WHERE ReservierungID=@ReservierungID;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

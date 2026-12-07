-- Erfasst Zustellung und optional die Sendungsnummer.
CREATE PROCEDURE dbo.usp_VersandZustellung
    @AusleiheID INT, @EigentuemerID INT, @Sendungsnr NVARCHAR(80) = NULL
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
        -- Versand darf nur für einen tatsächlich versandten Vorgang aktualisiert werden.
        UPDATE v SET ZustellungAm=@Jetzt, Sendungsnr=COALESCE(@Sendungsnr,v.Sendungsnr)
        FROM dbo.Versand v JOIN dbo.Ausleihe l ON l.AusleiheID=v.AusleiheID
        JOIN dbo.Reservierung r ON r.ReservierungID=l.ReservierungID JOIN dbo.Ausleihangebot a ON a.AngebotID=r.AngebotID
        JOIN dbo.Buchexemplar e ON e.ExemplarID=a.ExemplarID
        WHERE v.AusleiheID=@AusleiheID AND e.[EigentümerID]=@EigentuemerID AND v.VersandAm IS NOT NULL AND v.ZustellungAm IS NULL;
        IF @@ROWCOUNT<>1 THROW 51017,N'Zustellung nicht erfassbar.',1;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

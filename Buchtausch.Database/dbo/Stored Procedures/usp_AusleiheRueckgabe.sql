-- Schließt die laufende Ausleihe ab.
CREATE PROCEDURE dbo.usp_AusleiheRueckgabe
    @AusleiheID INT, @EigentuemerID INT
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
        -- Nur der Eigentümer bestätigt die tatsächliche Rückgabe.
        UPDATE l SET [RückgabeAm]=@Jetzt
        FROM dbo.Ausleihe l JOIN dbo.Reservierung r ON r.ReservierungID=l.ReservierungID
        JOIN dbo.Ausleihangebot a ON a.AngebotID=r.AngebotID JOIN dbo.Buchexemplar e ON e.ExemplarID=a.ExemplarID
        WHERE l.AusleiheID=@AusleiheID AND l.[RückgabeAm] IS NULL AND e.[EigentümerID]=@EigentuemerID;
        IF @@ROWCOUNT<>1 THROW 51016,N'Rückgabe nicht möglich.',1;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

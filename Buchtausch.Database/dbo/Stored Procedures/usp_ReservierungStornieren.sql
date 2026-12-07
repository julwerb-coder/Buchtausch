-- Stornierung gibt die Reservierungssperre frei.
CREATE PROCEDURE dbo.usp_ReservierungStornieren
    @ReservierungID INT, @BenutzerID INT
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
        -- Eigentümer oder Ausleiher darf eine noch nicht überführte Anfrage stornieren.
        UPDATE r SET Status=N'Storniert', EntscheidungAm=COALESCE(r.EntscheidungAm,@Jetzt)
        FROM dbo.Reservierung r JOIN dbo.Ausleihangebot a ON a.AngebotID=r.AngebotID
        JOIN dbo.Buchexemplar e ON e.ExemplarID=a.ExemplarID
        WHERE r.ReservierungID=@ReservierungID AND r.Status IN (N'Offen',N'Bestätigt')
        AND (@BenutzerID=r.AusleiherID OR @BenutzerID=e.[EigentümerID]);
        IF @@ROWCOUNT<>1 THROW 51011,N'Stornierung nicht möglich.',1;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

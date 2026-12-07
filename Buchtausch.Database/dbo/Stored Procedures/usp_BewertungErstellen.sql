-- Einmalige Bewertung einer abgeschlossenen Ausleihe.
CREATE PROCEDURE dbo.usp_BewertungErstellen
    @AusleiheID INT, @AusleiherID INT, @Sterne TINYINT, @Kommentar NVARCHAR(500) = NULL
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
        -- Berechtigung und Rückgabe prüfen, dann genau eine Bewertung zulassen.
        IF @Sterne IS NULL OR @Sterne NOT BETWEEN 1 AND 5 THROW 51018,N'Sterne müssen zwischen 1 und 5 liegen.',1;
        IF NOT EXISTS (SELECT 1 FROM dbo.Ausleihe l JOIN dbo.Reservierung r ON r.ReservierungID=l.ReservierungID WHERE l.AusleiheID=@AusleiheID AND r.AusleiherID=@AusleiherID AND l.[RückgabeAm] IS NOT NULL)
         THROW 51019,N'Bewertung erst nach Rückgabe durch Ausleiher.',1;
        IF EXISTS (SELECT 1 FROM dbo.Bewertung WHERE AusleiheID=@AusleiheID) THROW 51020,N'Bereits bewertet.',1;
        INSERT dbo.Bewertung(AusleiheID,Sterne,Kommentar,ErstelltAm) VALUES (@AusleiheID,@Sterne,@Kommentar,@Jetzt);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

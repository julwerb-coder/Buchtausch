-- Erstellt einen Abholtermin in UTC.
CREATE PROCEDURE dbo.usp_AbholzeitfensterErstellen
    @AngebotID INT, @EigentuemerID INT, @Beginn DATETIME2(0), @Ende DATETIME2(0), @ZeitfensterID INT=NULL OUTPUT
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
        -- Nur der Eigentümer kann künftige Abholtermine anlegen.
        IF NOT EXISTS (SELECT 1 FROM dbo.Ausleihangebot a JOIN dbo.Buchexemplar e ON e.ExemplarID=a.ExemplarID WHERE a.AngebotID=@AngebotID AND a.Aktiv=1 AND e.[EigentümerID]=@EigentuemerID)
         THROW 51028,N'Kein aktives eigenes Angebot.',1;
        IF @Beginn IS NULL OR @Ende IS NULL OR @Beginn<=@Jetzt OR @Ende<=@Beginn
         THROW 51029,N'Zeitfenster muss in der Zukunft liegen und eine positive Dauer haben.',1;
        INSERT dbo.Abholzeitfenster(AngebotID,Beginn,Ende) VALUES(@AngebotID,@Beginn,@Ende);
        SET @ZeitfensterID=CONVERT(INT,SCOPE_IDENTITY());
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

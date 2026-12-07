-- Erstellt ein Angebot für das eigene Exemplar.
CREATE PROCEDURE dbo.usp_AngebotErstellen
    @ExemplarID INT, @EigentuemerID INT, @StandortID INT, @MaxDauerTage TINYINT,
    @VersandMoeglich BIT=0, @AngebotID INT=NULL OUTPUT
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
        -- Neues Angebot nur für eigenes Exemplar und gültige Bedingungen.
        IF NOT EXISTS (SELECT 1 FROM dbo.Buchexemplar WHERE ExemplarID=@ExemplarID AND [EigentümerID]=@EigentuemerID)
         THROW 51025,N'Exemplar gehört nicht dem angegebenen Eigentümer.',1;
        IF @MaxDauerTage IS NULL OR @MaxDauerTage NOT BETWEEN 7 AND 28 OR @VersandMoeglich IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.Standort WHERE StandortID=@StandortID)
         THROW 51026,N'Ungültige Angebotsbedingungen.',1;
        IF EXISTS (SELECT 1 FROM dbo.Ausleihangebot WHERE ExemplarID=@ExemplarID AND Aktiv=1)
         THROW 51027,N'Es gibt bereits ein aktives Angebot.',1;
        INSERT dbo.Ausleihangebot(ExemplarID,StandortID,MaxDauerTage,[VersandMöglich],Aktiv,ErstelltAm)
        VALUES(@ExemplarID,@StandortID,@MaxDauerTage,@VersandMoeglich,1,@Jetzt);
        SET @AngebotID=CONVERT(INT,SCOPE_IDENTITY());
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

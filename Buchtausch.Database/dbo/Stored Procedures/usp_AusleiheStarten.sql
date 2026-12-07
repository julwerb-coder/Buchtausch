-- Startet Ausleihe bei tatsächlicher Übergabe oder Versand.
CREATE PROCEDURE dbo.usp_AusleiheStarten
    @ReservierungID INT, @EigentuemerID INT, @ZielStandortID INT = NULL,
    @Sendungsnr NVARCHAR(80) = NULL, @AusleiheID INT = NULL OUTPUT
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
        DECLARE @Dauer TINYINT, @Art NVARCHAR(10), @ExemplarID INT;
        -- Bestätigte Anfrage und Eigentümer prüfen.
        SELECT @Dauer=r.DauerTage,@Art=r.[Übergabeart],@ExemplarID=a.ExemplarID
        FROM dbo.Reservierung r JOIN dbo.Ausleihangebot a ON a.AngebotID=r.AngebotID
        JOIN dbo.Buchexemplar e ON e.ExemplarID=a.ExemplarID
        WHERE r.ReservierungID=@ReservierungID AND r.Status=N'Bestätigt' AND e.[EigentümerID]=@EigentuemerID AND a.Aktiv=1;
        IF @Dauer IS NULL THROW 51012,N'Keine bestätigte Anfrage für diesen Eigentümer.',1;
        IF EXISTS (SELECT 1 FROM dbo.Ausleihe l JOIN dbo.Reservierung r ON r.ReservierungID=l.ReservierungID JOIN dbo.Ausleihangebot a ON a.AngebotID=r.AngebotID WHERE a.ExemplarID=@ExemplarID AND l.[RückgabeAm] IS NULL)
         THROW 51013,N'Exemplar wird bereits ausgeliehen.',1;
        IF @Art=N'Versand' AND NOT EXISTS (SELECT 1 FROM dbo.Standort WHERE StandortID=@ZielStandortID)
         THROW 51014,N'Gültige Versandadresse erforderlich.',1;
        IF @Art=N'Abholung' AND (@ZielStandortID IS NOT NULL OR @Sendungsnr IS NOT NULL)
         THROW 51015,N'Versanddaten bei Abholung unzulässig.',1;
        -- Start und Fälligkeit, Überführung und optionaler Versand sind eine atomare Operation.
        INSERT dbo.Ausleihe(ReservierungID,Beginn,[FälligAm]) VALUES (@ReservierungID,@Jetzt,DATEADD(DAY,@Dauer,@Jetzt));
        SET @AusleiheID=CONVERT(INT,SCOPE_IDENTITY());
        UPDATE dbo.Reservierung SET Status=N'Überführt' WHERE ReservierungID=@ReservierungID;
        IF @Art=N'Versand'
         INSERT dbo.Versand(AusleiheID,ZielStandortID,VersandAm,Sendungsnr) VALUES (@AusleiheID,@ZielStandortID,@Jetzt,@Sendungsnr);
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

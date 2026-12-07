-- Neue Anfrage mit maximal 48 Stunden offener Sperre.
CREATE PROCEDURE dbo.usp_ReservierungAnfragen
    @AngebotID INT, @AusleiherID INT, @DauerTage TINYINT,
    @Uebergabeart NVARCHAR(10), @ZeitfensterID INT = NULL,
    @ReservierungID INT = NULL OUTPUT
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
        -- Angebot, Eigentümer, Dauer und Sperrstatus prüfen.
        IF @AngebotID IS NULL OR @AusleiherID IS NULL OR @DauerTage IS NULL OR @Uebergabeart IS NULL
            THROW 51001,N'Pflichtparameter fehlen.',1;
        IF NOT EXISTS (SELECT 1 FROM dbo.Benutzer WHERE BenutzerID=@AusleiherID)
            THROW 51002,N'Ausleiher unbekannt.',1;
        IF NOT EXISTS (SELECT 1 FROM dbo.vVerfuegbareAngebote WHERE AngebotID=@AngebotID)
            THROW 51003,N'Angebot nicht verfügbar.',1;
        IF EXISTS (SELECT 1 FROM dbo.vVerfuegbareAngebote WHERE AngebotID=@AngebotID AND [EigentümerID]=@AusleiherID)
            THROW 51004,N'Eigene Exemplare können nicht ausgeliehen werden.',1;
        IF @DauerTage<7 OR NOT EXISTS (SELECT 1 FROM dbo.Ausleihangebot WHERE AngebotID=@AngebotID AND MaxDauerTage>=@DauerTage)
            THROW 51005,N'Ausleihdauer unzulässig.',1;
        IF @Uebergabeart=N'Abholung'
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM dbo.Abholzeitfenster WHERE ZeitfensterID=@ZeitfensterID AND AngebotID=@AngebotID AND Beginn>@Jetzt)
                THROW 51006,N'Kein gültiges künftiges Abholzeitfenster.',1;
        END
        ELSE IF @Uebergabeart=N'Versand'
        BEGIN
            IF @ZeitfensterID IS NOT NULL OR NOT EXISTS (SELECT 1 FROM dbo.Ausleihangebot WHERE AngebotID=@AngebotID AND [VersandMöglich]=1)
                THROW 51007,N'Versand nicht möglich oder Zeitfenster angegeben.',1;
        END
        ELSE THROW 51008,N'Unbekannte Übergabeart.',1;
        -- Einfügen einer offenen Anfrage sperrt das Angebot unmittelbar.
        INSERT dbo.Reservierung(AngebotID,AusleiherID,ZeitfensterID,AnfrageAm,DauerTage,Status,[Übergabeart])
        VALUES (@AngebotID,@AusleiherID,@ZeitfensterID,@Jetzt,@DauerTage,N'Offen',@Uebergabeart);
        SET @ReservierungID=CONVERT(INT,SCOPE_IDENTITY());
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;

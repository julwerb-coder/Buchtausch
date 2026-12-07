# Manueller Paralleltest in SSMS

Ziel: Nachweisen, dass zwei gleichzeitig schreibende Sitzungen kein Exemplar doppelt reservieren. Die folgenden Anweisungen in zwei getrennten SSMS-Abfragefenstern ausführen, beide mit Verbindung zu localhost und Datenbank Buchtausch. Voraussetzung: unveränderte Testdaten, Angebot 18 ist frei. Keine sonstigen Schreibtests parallel ausführen.

## Sitzung A: Anfrage mit offener äußerer Transaktion

```sql
USE Buchtausch;
BEGIN TRANSACTION;
DECLARE @r INT;
EXEC dbo.usp_ReservierungAnfragen
    @AngebotID=18, @AusleiherID=1, @DauerTage=7,
    @Uebergabeart=N'Versand', @ReservierungID=@r OUTPUT;
SELECT @r AS ReservierungA, @@TRANCOUNT AS OffeneTransaktionen;
-- Noch NICHT COMMIT oder ROLLBACK ausführen.
```

## Sitzung B: Gleichzeitige Anfrage

```sql
USE Buchtausch;
BEGIN TRY
    BEGIN TRANSACTION;
    DECLARE @r INT;
    EXEC dbo.usp_ReservierungAnfragen
        @AngebotID=18, @AusleiherID=2, @DauerTage=7,
        @Uebergabeart=N'Versand', @ReservierungID=@r OUTPUT;
    SELECT @r AS ReservierungB;
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
    SELECT ERROR_NUMBER() AS Fehlernummer, ERROR_MESSAGE() AS Meldung;
END CATCH;
```

Solange A offen bleibt, sollte B nach höchstens etwa 10 Sekunden mit Fehler 51000 (Sperre/Timeout) abgewiesen werden. Das zeigt, dass die zweite fachliche Schreiboperation nicht gleichzeitig durch die Prüfung gelangt. Nun A aufräumen:

```sql
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
```

Danach B erneut ausführen: Die Anfrage sollte erfolgreich sein und durch das dortige ROLLBACK wieder verschwinden. Als zusätzlicher Nachweis kann man im Ausgangsbestand `N02` aus `05_Funktionstests.sql` ausführen: Nach bereits bestehender bestätigter Anfrage wird eine weitere Anfrage fachlich mit 51003 abgelehnt. Keinen Test offen stehen lassen: in beiden Fenstern `SELECT @@TRANCOUNT;` prüfen (Soll: 0). Bei einem Fehler in A ebenfalls die Transaktion zurückrollen. Die Prüfungen verursachen keine dauerhaften Änderungen der Fachdatensätze; IDENTITY-Lücken sind normal.

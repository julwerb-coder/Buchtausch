-- Fachliche Funktionstests. Direkt nach Testdatenimport ausführen; UTC-Zeitpunkte sind relativ.
-- Positive Tests rollen Änderungen zurück, negative Tests prüfen erwartete Fehlernummern.
-- IDENTITY-Zähler können trotz ROLLBACK weiterlaufen (normal bei SQL Server).
USE Buchtausch;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
GO
-- P01 Vollständiger Versandprozess
BEGIN TRY
 BEGIN TRANSACTION;
 DECLARE @r INT,@l INT;
 EXEC dbo.usp_ReservierungAnfragen @AngebotID=18,@AusleiherID=1,@DauerTage=14,@Uebergabeart=N'Versand',@ReservierungID=@r OUTPUT;
 IF EXISTS (SELECT 1 FROM dbo.vVerfuegbareAngebote WHERE AngebotID=18) THROW 51990,N'Reservierung sperrt nicht.',1;
 EXEC dbo.usp_ReservierungEntscheiden @ReservierungID=@r,@EigentuemerID=7,@Bestaetigen=1;
 EXEC dbo.usp_AusleiheStarten @ReservierungID=@r,@EigentuemerID=7,@ZielStandortID=1,@Sendungsnr=N'TEST-P01',@AusleiheID=@l OUTPUT;
 IF NOT EXISTS (SELECT 1 FROM dbo.Versand WHERE AusleiheID=@l) THROW 51990,N'Versand fehlt.',1;
 IF EXISTS (SELECT 1 FROM dbo.vVerfuegbareAngebote WHERE AngebotID=18) THROW 51990,N'Aktive Ausleihe sperrt nicht.',1;
 EXEC dbo.usp_VersandZustellung @AusleiheID=@l,@EigentuemerID=7;
 EXEC dbo.usp_AusleiheRueckgabe @AusleiheID=@l,@EigentuemerID=7;
 EXEC dbo.usp_BewertungErstellen @AusleiheID=@l,@AusleiherID=1,@Sterne=5,@Kommentar=N'Test';
 IF NOT EXISTS (SELECT 1 FROM dbo.vVerfuegbareAngebote WHERE AngebotID=18) THROW 51990,N'Angebot nach Rückgabe nicht verfügbar.',1;
 SELECT r.Status,l.[RückgabeAm],v.ZustellungAm,w.Sterne FROM dbo.Reservierung r JOIN dbo.Ausleihe l ON l.ReservierungID=r.ReservierungID JOIN dbo.Versand v ON v.AusleiheID=l.AusleiheID JOIN dbo.Bewertung w ON w.AusleiheID=l.AusleiheID WHERE r.ReservierungID=@r;
 ROLLBACK TRANSACTION;
 SELECT N'P01 Vollständiger Versandprozess' AS Test, N'BESTANDEN' AS Ergebnis;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
GO
-- P02 Ablauf nach 48 Stunden
BEGIN TRY
 BEGIN TRANSACTION;
 DECLARE @r INT;
 IF NOT EXISTS (SELECT 1 FROM dbo.vReservierungsstatus WHERE ReservierungID=15 AND EffektiverStatus=N'Abgelaufen') THROW 51990,N'Ablauf nicht sichtbar.',1;
 IF NOT EXISTS (SELECT 1 FROM dbo.vVerfuegbareAngebote WHERE AngebotID=15) THROW 51990,N'Ablauf gibt Angebot nicht frei.',1;
 EXEC dbo.usp_ReservierungAnfragen @AngebotID=15,@AusleiherID=1,@DauerTage=7,@Uebergabeart=N'Versand',@ReservierungID=@r OUTPUT;
 IF NOT EXISTS (SELECT 1 FROM dbo.Reservierung WHERE ReservierungID=15 AND Status=N'Abgelaufen') THROW 51990,N'Ablauf wurde nicht materialisiert.',1;
 SELECT ReservierungID,Status,AnfrageAm,EntscheidungAm FROM dbo.Reservierung WHERE ReservierungID IN (15,@r);
 ROLLBACK TRANSACTION;
 SELECT N'P02 Ablauf nach 48 Stunden' AS Test, N'BESTANDEN' AS Ergebnis;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
GO
-- P03 Abholung, Ablehnung, Stornierung
BEGIN TRY
 BEGIN TRANSACTION;
 DECLARE @r INT,@l INT;
 EXEC dbo.usp_ReservierungAnfragen @AngebotID=17,@AusleiherID=1,@DauerTage=7,@Uebergabeart=N'Abholung',@ZeitfensterID=17,@ReservierungID=@r OUTPUT;
 EXEC dbo.usp_ReservierungEntscheiden @ReservierungID=@r,@EigentuemerID=6,@Bestaetigen=0;
 IF NOT EXISTS (SELECT 1 FROM dbo.vVerfuegbareAngebote WHERE AngebotID=17) THROW 51990,N'Ablehnung gibt Angebot nicht frei.',1;
 EXEC dbo.usp_ReservierungAnfragen @AngebotID=17,@AusleiherID=1,@DauerTage=7,@Uebergabeart=N'Abholung',@ZeitfensterID=17,@ReservierungID=@r OUTPUT;
 EXEC dbo.usp_ReservierungStornieren @ReservierungID=@r,@BenutzerID=1;
 IF NOT EXISTS (SELECT 1 FROM dbo.vVerfuegbareAngebote WHERE AngebotID=17) THROW 51990,N'Stornierung gibt Angebot nicht frei.',1;
 EXEC dbo.usp_ReservierungAnfragen @AngebotID=17,@AusleiherID=1,@DauerTage=7,@Uebergabeart=N'Abholung',@ZeitfensterID=17,@ReservierungID=@r OUTPUT;
 EXEC dbo.usp_ReservierungEntscheiden @ReservierungID=@r,@EigentuemerID=6,@Bestaetigen=1;
 EXEC dbo.usp_AusleiheStarten @ReservierungID=@r,@EigentuemerID=6,@AusleiheID=@l OUTPUT;
 IF EXISTS (SELECT 1 FROM dbo.Versand WHERE AusleiheID=@l) THROW 51990,N'Versand bei Abholung angelegt.',1;
 EXEC dbo.usp_AusleiheRueckgabe @AusleiheID=@l,@EigentuemerID=6;
 SELECT ReservierungID,Status,[Übergabeart] FROM dbo.Reservierung WHERE AngebotID=17;
 ROLLBACK TRANSACTION;
 SELECT N'P03 Abholung, Ablehnung, Stornierung' AS Test, N'BESTANDEN' AS Ergebnis;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
GO
-- P04 Angebot deaktivieren und aktivieren
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.usp_AngebotAktivSetzen @AngebotID=18,@EigentuemerID=7,@Aktiv=0;
 IF EXISTS (SELECT 1 FROM dbo.vVerfuegbareAngebote WHERE AngebotID=18) THROW 51990,N'Deaktivierung unwirksam.',1;
 EXEC dbo.usp_AngebotAktivSetzen @AngebotID=18,@EigentuemerID=7,@Aktiv=1;
 IF NOT EXISTS (SELECT 1 FROM dbo.vVerfuegbareAngebote WHERE AngebotID=18) THROW 51990,N'Aktivierung unwirksam.',1;
 ROLLBACK TRANSACTION;
 SELECT N'P04 Angebot deaktivieren und aktivieren' AS Test, N'BESTANDEN' AS Ergebnis;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
GO
-- P07 Neues Angebot und Abholzeitfenster
BEGIN TRY
 BEGIN TRANSACTION;
 DECLARE @a INT,@z INT,@b DATETIME2(0)=DATEADD(DAY,2,SYSUTCDATETIME()),@e DATETIME2(0)=DATEADD(DAY,3,SYSUTCDATETIME());
 EXEC dbo.usp_AngebotErstellen @ExemplarID=16,@EigentuemerID=5,@StandortID=5,@MaxDauerTage=14,@VersandMoeglich=0,@AngebotID=@a OUTPUT;
 EXEC dbo.usp_AbholzeitfensterErstellen @AngebotID=@a,@EigentuemerID=5,@Beginn=@b,@Ende=@e,@ZeitfensterID=@z OUTPUT;
 IF NOT EXISTS (SELECT 1 FROM dbo.Abholzeitfenster WHERE ZeitfensterID=@z AND AngebotID=@a) THROW 51990,N'Zeitfenster fehlt.',1;
 SELECT @a AS NeuesAngebot,@z AS NeuesZeitfenster;
 ROLLBACK TRANSACTION;
 SELECT N'P07 Neues Angebot und Abholzeitfenster' AS Test, N'BESTANDEN' AS Ergebnis;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW;
END CATCH;
GO
-- N01 Eigene Exemplare: erwartet Fehler 51004. Keine Datenänderung bleibt bestehen.
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.usp_ReservierungAnfragen 18,7,7,N'Versand';
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW 51999,N'Erwartete Ablehnung blieb aus.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER() <> 51004 THROW;
 SELECT N'N01 Eigene Exemplare' AS Test,N'BESTANDEN' AS Ergebnis,ERROR_NUMBER() AS Fehlernummer,ERROR_MESSAGE() AS Meldung;
END CATCH;
GO
-- N02 Doppelte Reservierung: erwartet Fehler 51003. Keine Datenänderung bleibt bestehen.
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.usp_ReservierungAnfragen 14,1,7,N'Abholung',14;
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW 51999,N'Erwartete Ablehnung blieb aus.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER() <> 51003 THROW;
 SELECT N'N02 Doppelte Reservierung' AS Test,N'BESTANDEN' AS Ergebnis,ERROR_NUMBER() AS Fehlernummer,ERROR_MESSAGE() AS Meldung;
END CATCH;
GO
-- N03 Aktive Ausleihe: erwartet Fehler 51003. Keine Datenänderung bleibt bestehen.
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.usp_ReservierungAnfragen 11,1,7,N'Versand';
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW 51999,N'Erwartete Ablehnung blieb aus.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER() <> 51003 THROW;
 SELECT N'N03 Aktive Ausleihe' AS Test,N'BESTANDEN' AS Ergebnis,ERROR_NUMBER() AS Fehlernummer,ERROR_MESSAGE() AS Meldung;
END CATCH;
GO
-- N04 Dauer über Angebotsgrenze: erwartet Fehler 51005. Keine Datenänderung bleibt bestehen.
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.usp_ReservierungAnfragen 17,1,21,N'Abholung',17;
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW 51999,N'Erwartete Ablehnung blieb aus.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER() <> 51005 THROW;
 SELECT N'N04 Dauer über Angebotsgrenze' AS Test,N'BESTANDEN' AS Ergebnis,ERROR_NUMBER() AS Fehlernummer,ERROR_MESSAGE() AS Meldung;
END CATCH;
GO
-- N05 Versand nicht angeboten: erwartet Fehler 51007. Keine Datenänderung bleibt bestehen.
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.usp_ReservierungAnfragen 17,1,7,N'Versand';
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW 51999,N'Erwartete Ablehnung blieb aus.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER() <> 51007 THROW;
 SELECT N'N05 Versand nicht angeboten' AS Test,N'BESTANDEN' AS Ergebnis,ERROR_NUMBER() AS Fehlernummer,ERROR_MESSAGE() AS Meldung;
END CATCH;
GO
-- N06 Fremdes Zeitfenster: erwartet Fehler 51006. Keine Datenänderung bleibt bestehen.
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.usp_ReservierungAnfragen 17,1,7,N'Abholung',18;
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW 51999,N'Erwartete Ablehnung blieb aus.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER() <> 51006 THROW;
 SELECT N'N06 Fremdes Zeitfenster' AS Test,N'BESTANDEN' AS Ergebnis,ERROR_NUMBER() AS Fehlernummer,ERROR_MESSAGE() AS Meldung;
END CATCH;
GO
-- N07 Falscher Eigentümer: erwartet Fehler 51009. Keine Datenänderung bleibt bestehen.
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.usp_ReservierungEntscheiden 13,1,1;
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW 51999,N'Erwartete Ablehnung blieb aus.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER() <> 51009 THROW;
 SELECT N'N07 Falscher Eigentümer' AS Test,N'BESTANDEN' AS Ergebnis,ERROR_NUMBER() AS Fehlernummer,ERROR_MESSAGE() AS Meldung;
END CATCH;
GO
-- N08 Bewertung vor Rückgabe: erwartet Fehler 51019. Keine Datenänderung bleibt bestehen.
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.usp_BewertungErstellen 11,12,5;
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW 51999,N'Erwartete Ablehnung blieb aus.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER() <> 51019 THROW;
 SELECT N'N08 Bewertung vor Rückgabe' AS Test,N'BESTANDEN' AS Ergebnis,ERROR_NUMBER() AS Fehlernummer,ERROR_MESSAGE() AS Meldung;
END CATCH;
GO
-- N09 Doppelte Bewertung: erwartet Fehler 51020. Keine Datenänderung bleibt bestehen.
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.usp_BewertungErstellen 1,2,5;
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW 51999,N'Erwartete Ablehnung blieb aus.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER() <> 51020 THROW;
 SELECT N'N09 Doppelte Bewertung' AS Test,N'BESTANDEN' AS Ergebnis,ERROR_NUMBER() AS Fehlernummer,ERROR_MESSAGE() AS Meldung;
END CATCH;
GO
-- N10 Ungültiger Fremdschlüssel: erwartet Fehler 547. Keine Datenänderung bleibt bestehen.
BEGIN TRY
 BEGIN TRANSACTION;
 INSERT dbo.BuchAutor(BuchID,AutorID) VALUES (999999,1);
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW 51999,N'Erwartete Ablehnung blieb aus.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER() <> 547 THROW;
 SELECT N'N10 Ungültiger Fremdschlüssel' AS Test,N'BESTANDEN' AS Ergebnis,ERROR_NUMBER() AS Fehlernummer,ERROR_MESSAGE() AS Meldung;
END CATCH;
GO
-- N11 Sterne außerhalb Wertebereich: erwartet Fehler 547. Keine Datenänderung bleibt bestehen.
BEGIN TRY
 BEGIN TRANSACTION;
 UPDATE dbo.Bewertung SET Sterne=6 WHERE BewertungID=1;
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW 51999,N'Erwartete Ablehnung blieb aus.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER() <> 547 THROW;
 SELECT N'N11 Sterne außerhalb Wertebereich' AS Test,N'BESTANDEN' AS Ergebnis,ERROR_NUMBER() AS Fehlernummer,ERROR_MESSAGE() AS Meldung;
END CATCH;
GO
-- N12 Doppeltes aktives Angebot: erwartet Fehler 2601. Keine Datenänderung bleibt bestehen.
BEGIN TRY
 BEGIN TRANSACTION;
 INSERT dbo.Ausleihangebot(ExemplarID,StandortID,MaxDauerTage,Aktiv) VALUES (18,7,14,1);
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW 51999,N'Erwartete Ablehnung blieb aus.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER() <> 2601 THROW;
 SELECT N'N12 Doppeltes aktives Angebot' AS Test,N'BESTANDEN' AS Ergebnis,ERROR_NUMBER() AS Fehlernummer,ERROR_MESSAGE() AS Meldung;
END CATCH;
GO
-- N13 Ungültiger Abholtermin: erwartet Fehler 547. Keine Datenänderung bleibt bestehen.
BEGIN TRY
 BEGIN TRANSACTION;
 INSERT dbo.Abholzeitfenster(AngebotID,Beginn,Ende) VALUES (18,SYSUTCDATETIME(),DATEADD(DAY,-1,SYSUTCDATETIME()));
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW 51999,N'Erwartete Ablehnung blieb aus.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER() <> 547 THROW;
 SELECT N'N13 Ungültiger Abholtermin' AS Test,N'BESTANDEN' AS Ergebnis,ERROR_NUMBER() AS Fehlernummer,ERROR_MESSAGE() AS Meldung;
END CATCH;
GO
-- N14 Deaktivierung bei bestätigter Anfrage: erwartet Fehler 51022. Keine Datenänderung bleibt bestehen.
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.usp_AngebotAktivSetzen 14,3,0;
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW 51999,N'Erwartete Ablehnung blieb aus.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER() <> 51022 THROW;
 SELECT N'N14 Deaktivierung bei bestätigter Anfrage' AS Test,N'BESTANDEN' AS Ergebnis,ERROR_NUMBER() AS Fehlernummer,ERROR_MESSAGE() AS Meldung;
END CATCH;
GO
-- N15 Start ohne bestätigte Anfrage: erwartet Fehler 51012. Keine Datenänderung bleibt bestehen.
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.usp_AusleiheStarten 16,5;
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW 51999,N'Erwartete Ablehnung blieb aus.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER() <> 51012 THROW;
 SELECT N'N15 Start ohne bestätigte Anfrage' AS Test,N'BESTANDEN' AS Ergebnis,ERROR_NUMBER() AS Fehlernummer,ERROR_MESSAGE() AS Meldung;
END CATCH;
GO
-- N16 Abgelaufene Anfrage bestätigen: erwartet Fehler 51009. Keine Datenänderung bleibt bestehen.
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.usp_ReservierungEntscheiden 15,4,1;
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW 51999,N'Erwartete Ablehnung blieb aus.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER() <> 51009 THROW;
 SELECT N'N16 Abgelaufene Anfrage bestätigen' AS Test,N'BESTANDEN' AS Ergebnis,ERROR_NUMBER() AS Fehlernummer,ERROR_MESSAGE() AS Meldung;
END CATCH;
GO
-- N17 Offene Anfrage sperrt sofort: erwartet Fehler 51003. Keine Datenänderung bleibt bestehen.
BEGIN TRY
 BEGIN TRANSACTION;
 EXEC dbo.usp_ReservierungAnfragen 13,1,7,N'Versand';
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 THROW 51999,N'Erwartete Ablehnung blieb aus.',1;
END TRY
BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK TRANSACTION;
 IF ERROR_NUMBER() <> 51003 THROW;
 SELECT N'N17 Offene Anfrage sperrt sofort' AS Test,N'BESTANDEN' AS Ergebnis,ERROR_NUMBER() AS Fehlernummer,ERROR_MESSAGE() AS Meldung;
END CATCH;
GO
-- P05: Erwartete überfällige Ausleihe (ID 11; kurz nach Import).
IF NOT EXISTS (SELECT 1 FROM dbo.vUeberfaelligeAusleihen WHERE AusleiheID=11) THROW 51990,N'Überfällige Ausleihe fehlt.',1;
SELECT N'P05 Überfällige Ausleihe' AS Test,N'BESTANDEN' AS Ergebnis;
SELECT * FROM dbo.vUeberfaelligeAusleihen;
GO
-- P06: Alle 15 Tabellen enthalten >=10 Einträge, geprüft in 04_Entitaetstests.sql.
-- Integritätsprüfung: Datenbank-Constraints erneut überprüfen; erwartet keine Ergebniszeilen mit Verletzungen.
DBCC CHECKCONSTRAINTS WITH ALL_CONSTRAINTS;
GO

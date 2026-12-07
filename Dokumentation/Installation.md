# Installations- und Entwicklungsanleitung

## 1. Installation

Visual Studio Installer: Workload **Datenspeicherung und -verarbeitung**, Komponente **SQL Server Data Tools**. Bei fehlenden Targets den Installer erneut öffnen und die Komponenten nachinstallieren. LocalDB ist nicht nötig. Falls beim Build ein fehlendes .NET Framework 4.7.2 Targeting Pack gemeldet wird, dieses über den Installer ergänzen oder die Projekteigenschaften auf ein installiertes kompatibles Framework anpassen; es handelt sich trotzdem nicht um ein C#-Projekt.

SQL Server: https://www.microsoft.com/de-de/sql-server/sql-server-downloads . Developer wählen; bei der benutzerdefinierten Installation Datenbank-Engine-Dienste, Standardinstanz (`MSSQLSERVER`), Windows-Authentifizierung und „Aktuellen Benutzer hinzufügen“. Keine Zusatzfeatures erforderlich. Falls bereits eine Standardinstanz installiert ist, diese verwenden. Kein zweiter Server notwendig. Eine benannte Instanz (z. B. `SQLEXPRESS`) muss als `localhost\SQLEXPRESS` angesprochen werden; in diesem Fall das Publish-Profil entsprechend anpassen. LocalDB (`(localdb)\MSSQLLocalDB`) ist ein anderer Instanztyp.

SSMS: https://learn.microsoft.com/de-de/ssms/install/install . SSMS ist das Verwaltungstool, nicht die Datenbank-Engine selbst.

## 2. Verbindung prüfen

SSMS starten. Servertyp Datenbank-Engine; Servername `localhost`; Windows-Authentifizierung. Bei lokalem selbstsigniertem Zertifikat „Serverzertifikat vertrauen“ aktivieren. Das ist nur für diese lokale Entwicklungsumgebung gedacht. In einer produktiven Umgebung ein vertrauenswürdiges Zertifikat verwenden.

```sql
SELECT @@VERSION AS Version,
       SERVERPROPERTY('InstanceName') AS Instanz,
       SUSER_SNAME() AS WindowsLogin;
```

Falls die Verbindung fehlschlägt, Windows-Dienste (`services.msc`) öffnen und prüfen, ob SQL Server (MSSQLSERVER) vorhanden und gestartet ist. Falls nicht vorhanden, Datenbank-Engine installieren. Bei „Login failed“ prüfen, ob das Windows-Konto bei der Installation als SQL-Administrator eingerichtet wurde. Bei einem Zertifikatsfehler zuerst die lokalen Verbindungseinstellungen prüfen. Keine unnötigen Firewallfreigaben, keine Portweiterleitung und keine Änderung auf Mixed Mode vornehmen.

## 3. Projekt öffnen und veröffentlichen

Die mitgelieferte `.sln` öffnen. Im Projektmappen-Explorer stehen die SQL-Dateien unter `dbo`. `Tables` enthält das Tabellenschema, `Views` die berechneten Sichten und `Stored Procedures` die fachlichen Schnittstellen. Die Standard-Zielplattform ist SQL Server 2022; alle eingesetzten SQL-Funktionen sind dort verfügbar. SQL Server 2025 wird von der SSDT-Version für Visual Studio 2026 unterstützt. Wenn der Zielserver als neuer gemeldet wird, in den Projekteigenschaften die Zielplattform SQL Server 2025 auswählen (wenn angeboten); nicht wahllos Warnungen ignorieren.

Projektmappe erstellen (Strg+Umschalt+B). Nach einem erfolgreichen Build befindet sich das Datenbankmodell im DACPAC. Rechtsklick Projekt > Veröffentlichen. Zielverbindung mit localhost und Windows-Authentifizierung herstellen. Zielname exakt `Buchtausch`. Das mitgelieferte Profil ist optional; die Zielverbindung lässt sich vollständig über den Dialog konfigurieren. Veröffentlichung zunächst für eine neue Datenbank durchführen. Option „Block on possible data loss“ beibehalten. In SSMS anschließend Datenbanken aktualisieren.

Wenn das Projektformat nicht erkannt wird, SSDT prüfen. Als Wiederherstellung kann in Visual Studio über Datei > Neu > Projekt ein **SQL Server Database Project** namens `Buchtausch.Database` erstellt und die mitgelieferten `dbo`-Dateien über „Vorhandenes Element hinzufügen“ als Build-Objekte hinzugefügt werden. Nicht den gesamten Ordner `SQL` als Build-Element aufnehmen; er enthält ausführbare Skripte, keine deklarativen Schemaobjekte. Alternativ `01_Schema_Alternative.sql` über SQLCMD-Modus in SSMS ausführen (siehe README). Das ist kein zweiter notwendiger Installationsschritt.

## 4. Daten und Tests

SSMS > Datei öffnen > `02_Testdaten.sql`. Alle Anweisungen per F5 ausführen. Die Datei setzt UTC-Zeitpunkte relativ zum Importzeitpunkt. Für die stabilen Test-IDs die mitgelieferten Daten zunächst unverändert lassen. Anschließend die Dateien 03 bis 06 gemäß README ausführen. Die Funktionstests mit Transaktionen rollen die Teständerungen zurück; IDENTITY-Werte können trotzdem weiterlaufen. Die Metadaten sind nicht fest vorgegeben. Bei jeder Fehlermeldung Nummer, Text, Dateiname und Zeile notieren.

Die SQLCMD-Option ist nur für `01_Schema_Alternative.sql` notwendig. Das Datenbankschema wird entweder über Visual Studio oder über diese Datei eingerichtet, nicht über beide Wege nacheinander. `02_Testdaten.sql` ist für eine leere Datenbank gedacht, nicht zur Aktualisierung laufender Daten. Testdaten nie in einer produktiven Datenbank installieren.

## 5. Weiterentwickeln

- Schemaänderungen in den deklarativen Dateien des SSDT-Projekts vornehmen und erneut bauen. Eine neue Veröffentlichung kann Daten verändern; die Vorschau und mögliche Datenverlustwarnungen prüfen.
- Für neue Testabfragen oder Testfälle die Dateien 03–05 ergänzen. Schemaänderungen auch im alternativen Schema-Skript nachziehen.
- Screenshots erst nach erfolgreicher Ausführung aufnehmen; die Query und die Ergebnistabelle müssen lesbar sein. Für die spätere Präsentation je Entität mindestens einen Screenshot aus 04 sichern, zusätzlich fachliche Tests aus 03 und 05.
- Vor Änderungen an den Testdaten eine lokale Sicherung erstellen, wenn der Datenbestand erhalten bleiben soll. Bei einer Neuinstallation nur eine eindeutig identifizierte, entbehrliche Testdatenbank nach eigener Bestätigung entfernen. Dieses Paket enthält absichtlich kein automatisches DROP DATABASE.
- Git lokal initialisieren (optional). Nach jeder funktionierenden Teilstufe sinnvoll committen. Die IU-Aufgabenstellung, private Informationen, Anmeldedaten oder Unternehmensdaten nicht veröffentlichen. GitHub und finale Abgabeunterlagen folgen erst in der Finalisierungsphase.

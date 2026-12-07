# Buchtausch – relationale SQL-Datenbank

Projekt zum IU-Modul DLBDSPBDM01_D. Das Schema folgt den 15 Entitäten und den Attributen des ausgearbeiteten Konzeptionsdokuments. Der hier enthaltene Entwicklungsstand ist die technische Grundlage für die spätere Erarbeitungs-/Reflexionsphase; er ist noch kein Abgabeportfolio und enthält keine vorgetäuschten Screenshots oder Testergebnisse.

## Voraussetzungen

- Windows, Visual Studio 2026 mit Workload „Datenspeicherung und -verarbeitung“ und SQL Server Data Tools (SSDT).
- SQL Server 2025 Developer (Standard Developer oder Enterprise Developer; nur Entwicklung/Test), Datenbank-Engine, Standardinstanz `MSSQLSERVER`, Windows-Authentifizierung, aktueller Windows-Benutzer als SQL-Administrator. SQL Server 2022 ist ebenfalls als Ziel vorgesehen.
- SQL Server Management Studio (SSMS).
- Optional Git für die lokale Versionsverwaltung; für Phase 3 später ein GitHub-Repository.
- Der lokale Rechner ist der Datenbankserver (`localhost`). Keine Cloud, kein Benutzername/Passwort für SQL Server, keine zusätzliche App, kein NuGet-Paket notwendig.

## Schnellstart – empfohlener Weg

1. ZIP vollständig in einen normalen Ordner entpacken, z. B. `C:\Projekte\Buchtausch`. Nicht direkt aus dem ZIP öffnen.
2. In SSMS zu `localhost` mit Windows-Authentifizierung verbinden. Bei einem lokalen selbstsignierten Zertifikat „Serverzertifikat vertrauen“ auswählen. Prüfen: `SELECT @@VERSION, SERVERPROPERTY('InstanceName');`. Bei Standardinstanz ist InstanceName NULL. Falls keine Verbindung möglich: erst den SQL-Server-Dienst prüfen (siehe Installationsanleitung).
3. `Buchtausch.sln` in Visual Studio öffnen. Im Projektmappen-Explorer das Projekt `Buchtausch.Database` auswählen. Die Projektdatei nutzt das klassische SSDT-Format und die Zielplattform SQL Server 2022 (kompatibler Funktionsumfang für den geplanten SQL Server 2025). Wenn VS die Zielplattform anpassen möchte, SQL Server 2025 wählen, sofern diese Option verfügbar ist.
4. **Erstellen > Projektmappe erstellen** (Strg+Umschalt+B). Bei Erfolg wird unter `Buchtausch.Database\bin\Debug` ein DACPAC erstellt. Falls der Build fehlschlägt, genaue Meldung aus Ausgabe/Fehlerliste sichern; nicht die Datenbank blind ändern.
5. Rechtsklick auf das Datenbankprojekt > **Veröffentlichen**. Zielverbindung `localhost`, Windows-Authentifizierung, Datenbank `Buchtausch`; lokales Zertifikat vertrauen. Optional das Profil `Localhost.publish.xml` laden. Die Option zum Blockieren möglicher Datenverluste aktiv lassen; keine Neu-Erstellung oder Löschung vorhandener Daten verlangen. Zunächst auf eine noch nicht vorhandene Datenbank veröffentlichen. Bei einer vorhandenen gleichnamigen Datenbank erst prüfen, ob sie zu diesem Projekt gehört.
6. In SSMS Objekt-Explorer > Datenbanken > Aktualisieren. `Buchtausch` sollte erscheinen. Unter Tabellen sollten 15 eigene Tabellen vorhanden sein. Systemtabellen nicht mitzählen.
7. In SSMS `SQL\02_Testdaten.sql` öffnen (Datei > Öffnen > Datei), F5. Die Datei füllt leere Tabellen mit fiktiven Daten; erneute Ausführung bricht ab, ohne Daten zu überschreiben. Die Datenbank heißt fest `Buchtausch`. Keine Skripte in anderen Datenbanken ausführen.
8. `SQL\06_Metadaten.sql` öffnen und F5. Soll: 15 Tabellen, 4 Views, 12 Prozeduren; mindestens 10 Zeilen in jeder Tabelle. Speichergröße und Serverversion sind installationsabhängig.
9. `SQL\03_Abfragen.sql`, `04_Entitaetstests.sql` und `05_Funktionstests.sql` nacheinander ausführen. Für einzelne Screenshots jeweils den Testblock ohne `GO` markieren, nachdem die Datenbank `Buchtausch` ausgewählt wurde. Die Ausgabe der Funktionstests sollte `BESTANDEN` lauten. SQL-Meldungen bei den bewusst negativen Fällen werden im Testskript abgefangen.
10. Optional den manuellen Paralleltest aus `Dokumentation/Paralleltest.md` durchführen. Alle Prüfergebnisse und Fehlermeldungen aus der echten Instanz aufbewahren. Erst nach erfolgreicher lokaler Ausführung mit der Abgabedokumentation beginnen.

## Alternativer Weg – ausschließlich SSMS

Wenn das Visual-Studio-Projekt nicht lädt oder nicht veröffentlicht werden kann, lässt sich das gleiche Schema auch über das eigenständige Skript installieren. Dieser Weg ist eine Alternative, nicht zusätzlich zur erfolgreichen Veröffentlichung auszuführen.

1. SSMS mit `localhost` verbinden. `SQL/01_Schema_Alternative.sql` öffnen.
2. Im Menü **Abfrage > SQLCMD-Modus** aktivieren. Das Skript benötigt SQLCMD wegen `:ON ERROR EXIT` (Abbruch beim ersten Fehler). F5. Das Skript erstellt `Buchtausch` und alle Objekte, sofern die Datenbank noch nicht existiert. Eine bereits vorhandene Datenbank wird nicht gelöscht. Bei Fehler nach Erstellung der Datenbank kann eine teilweise eingerichtete Datenbank verbleiben; Ursache zuerst prüfen. Keine Wiederholung auf einer unklaren vorhandenen Datenbank.
3. SQLCMD-Modus danach wieder deaktivieren; mit `02_Testdaten.sql` und den weiteren Schritten fortfahren. Das Datenbankprojekt bleibt der Quellcode für spätere Entwicklung und Versionierung.

## Aufbau

```
Buchtausch.sln
Buchtausch.Database/
  Buchtausch.Database.sqlproj
  Localhost.publish.xml
  dbo/
    Tables/              15 Tabellen samt Constraints und Indizes
    Views/               4 dynamische Sichten
    Stored Procedures/   12 Prozeduren
SQL/
  01_Schema_Alternative.sql   alternative Schema-Installation
  02_Testdaten.sql            fiktive Testdaten (einmalig)
  03_Abfragen.sql             fachliche Beispielabfragen
  04_Entitaetstests.sql        je ein Test je Entität
  05_Funktionstests.sql        positive und negative Tests
  06_Metadaten.sql            Tabellenanzahl, Zeilen, Speicher
Dokumentation/
  Installation.md
  Architektur_und_Geschaeftsregeln.md
  Testplan.md
  Paralleltest.md
```

Das Visual-Studio-Projekt ist die maßgebliche Schemaquelle. Das alternative Schema-Skript ist aus denselben Objekten zusammengestellt; bei Änderungen am Projekt muss es ebenfalls aktualisiert werden. Die externen Test-/Abfrageskripte werden bewusst nicht als SSDT-Build-Objekte eingebunden.

## Fachlicher Umfang

Verwaltung von Benutzern, Adressen, Katalog, Exemplaren und Angeboten; Suche nach Titel, Autor, Genre, Sprache und Entfernung; Abholung und Versand; Reservierungen, Entscheidungen, Ausleihe, Rückgabe und Bewertungen. Offene Anfragen verlieren nach 48 Stunden die Sperrwirkung, auch ohne SQL-Agent-Job. Die Schreibprozeduren aktualisieren abgelaufene Statuswerte bei erfolgreicher Transaktion. Bestätigte Anfragen bleiben bis Überführung oder Stornierung gesperrt. Berechnete Verfügbarkeit und Entfernung werden nicht redundant gespeichert.

Die Prozeduren sind die vorgesehenen Schnittstellen für fachliche Änderungen. Direkte Administratorzugriffe (etwa Änderung von Stammdaten in SSMS) sind möglich und können fachliche Regeln umgehen, die nicht deklarativ durch Constraints abgesichert sind. Die Benutzer-IDs sind Fachidentitäten, keine SQL-Logins; der Windows-Login ist nur der technische Entwicklungszugang. Eine authentifizierende Anwendung oder produktive Rollen-/Rechtearchitektur gehört nicht zur Aufgabenstellung.

## Prüfstatus

Die Quelltexte, Dateistruktur und die erwarteten Testdaten wurden statisch überprüft. Ein SQL-Server-/SSDT-Build und die Laufzeitprüfungen müssen auf Windows nachgeholt werden. Die erwarteten Ergebnisse im Testplan sind keine bereits gemessenen Ergebnisse. Auch die Antwortzeiten der Abfragen und die Verwendung einzelner Indizes sind erst lokal zu verifizieren.

Microsoft-Dokumentation:
- https://learn.microsoft.com/de-de/sql/ssdt/download-sql-server-data-tools-ssdt
- https://learn.microsoft.com/en-us/sql/ssdt/project-oriented-offline-database-development
- https://learn.microsoft.com/en-us/sql/database-engine/install-windows/install-sql-server-from-the-installation-wizard-setup

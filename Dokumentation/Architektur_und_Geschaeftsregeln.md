# Architektur und Geschäftsregeln

## Maßgebliches Modell

Die Tabellen- und Attributnamen stammen aus dem Konzeptionsdokument. Die zusätzlichen Views, Indizes und Stored Procedures sind technische Ergänzungen; sie führen keine weiteren fachlichen Entitäten ein. SQL-Objekte liegen im Schema `dbo`.

| Entität | Beziehungen / Zweck |
|---|---|
| Standort | Adresse und WGS84-Punkt; 1:n Benutzer, Angebote und Versandziel |
| Benutzer | Standort 1:n; Benutzer besitzt Exemplare und stellt Reservierungen |
| Verlag | Verlag 1:n Buch |
| Autor | Autor n:m Buch über BuchAutor |
| Genre | Genre n:m Buch über BuchGenre |
| Buch | Bibliografische Daten; Buch 1:n Exemplar |
| BuchAutor | Zusammengesetzter PK aus BuchID und AutorID |
| BuchGenre | Zusammengesetzter PK aus BuchID und GenreID |
| Buchexemplar | Genau ein Buch und Eigentümer; 1:n Angebote (maximal eines aktiv) |
| Ausleihangebot | Genau ein Exemplar und Standort; 1:n Zeitfenster und Reservierungen |
| Abholzeitfenster | Genau ein Angebot; 0:n historische Reservierungen, maximal eine aktive |
| Reservierung | Angebot, Ausleiher, optional ein Zeitfenster des Angebots; 0:1 Ausleihe |
| Ausleihe | Genau eine Reservierung; 0:1 Versand, 0:1 Bewertung |
| Versand | Genau eine Ausleihe und Zielstandort |
| Bewertung | Genau eine Ausleihe |

Die Zuordnungstabellen eliminieren Wiederholungen für Autoren und Genres. Titel, Exemplar, Angebot und Transaktionen werden getrennt gespeichert. Die Verfügbarkeit ist eine abgeleitete Eigenschaft, Entfernung eine berechnete Größe. Die Kombination AngebotID/ZeitfensterID in Reservierung erlaubt eine direkte zusammengesetzte Fremdschlüsselprüfung, damit ein Abholfenster immer zum richtigen Angebot gehört. Bei nichtleerer ZeitfensterID ist AngebotID auch aus dem Zeitfenster ableitbar; diese begrenzte Redundanz ist eine bewusste Integritätsentscheidung des vorgegebenen Modells und muss bei der Begründung der 3NF differenziert betrachtet werden (keine pauschale Behauptung einer strengen 3NF ohne diese Ausnahme).

## Status und Regeln

- Offen → Bestätigt / Abgelehnt / Abgelaufen / Storniert. Bestätigt → Überführt / Storniert. Eine Überführung erfolgt erst bei Beginn der Ausleihe, nicht bei Bestätigung.
- Die fachliche Sperrwirkung offener Anfragen endet genau an der 48-h-Grenze (UTC, sekundengenaue Speicherung). Die View `vReservierungsstatus` liefert den effektiven Status; `vVerfuegbareAngebote` ignoriert abgelaufene offene Anfragen. Bei erfolgreichen Schreiboperationen wird der gespeicherte Status bereinigt; eine explizite Bereinigung ist ebenfalls möglich. Kein SQL Agent erforderlich.
- Die gefilterten Unique-Indizes begrenzen aktive Angebote pro Exemplar und offene/bestätigte Anfragen pro Angebot und Zeitfenster. Eine aktive Ausleihe sperrt das Exemplar auch über frühere Angebote hinweg. Die Schreibprozeduren schützen zusätzlich durch eine gemeinsame transaktionsgebundene Anwendungssperre (`sp_getapplock`). Das ist leicht nachvollziehbar und für den Prototyp ausreichend; bei hoher Last wäre eine Sperre pro Exemplar geeigneter.
- Eigene Exemplare, unzulässige Dauer, fehlende Versandoption, falsches Zeitfenster oder falsche Eigentümer-ID werden bei den vorgesehenen Prozeduren abgelehnt. Abholungstermine müssen bei Anfragen künftig sein, eine Bestätigung ist ebenfalls nur vor Terminbeginn möglich. Die tatsächliche Übergabe kann in Abstimmung früher oder später dokumentiert werden (kein erzwungener Startzeitpunkt); diese Entscheidung ermöglicht die sofortige Testausführung. Die Datenbank führt keine automatische Stornierung bestätigter Anfragen durch.
- Rückgabe beendet die laufende Ausleihe. Der Eigentümer dokumentiert die Rückgabe; die tatsächliche Kommunikation zwischen Personen liegt außerhalb des Datenbankprototyps. Versand ist nur für die Versandoption vorgesehen; die Versandadresse wird beim Start angegeben. Nur der Ausleiher darf nach Rückgabe einmal bewerten.
- Die gespeicherten Nutzer-IDs werden durch eine spätere Anwendung an die jeweilige Identität gebunden. Der SQL-Prototyp prüft die fachliche Zuordnung, implementiert aber keine sichere Anmeldung oder Rechteprüfung gegen einen böswilligen direkten Datenbankadministrator. Direkte DML außerhalb der vorgesehenen Schnittstellen kann komplexe Geschäftsregeln umgehen. Stammdaten können administrativ über SQL gepflegt werden; bei Änderungen an historischen Angeboten, Eigentümern oder Katalogdaten ist die Konsistenz zu erhalten.
- Die Mindestanzahl von 10 Datensätzen pro Tabelle wird auch für Versand und Bewertung durch abgeschlossene fiktive Ausleihen erreicht. Keine künstlichen Statustabellen mit zehn unpassenden Werten.

## Schnittstellen

| Prozedur | Zweck |
|---|---|
| usp_AngebotErstellen | Angebot des Eigentümers erstellen |
| usp_AbholzeitfensterErstellen | Künftiges Abholzeitfenster hinzufügen |
| usp_AngebotAktivSetzen | Angebot aktivieren/deaktivieren |
| usp_ReservierungAnfragen | Anfragen mit Sperr- und Dauerprüfung |
| usp_ReservierungEntscheiden | Eigentümer bestätigt/lehnt ab |
| usp_ReservierungStornieren | Beteiligter storniert |
| usp_AusleiheStarten | Beginn, Fälligkeit, Überführung, ggf. Versand |
| usp_VersandZustellung | Zustellung dokumentieren |
| usp_AusleiheRueckgabe | Ausleihe abschließen |
| usp_BewertungErstellen | Bewertung nach Rückgabe |
| usp_ReservierungenBereinigen | Abgelaufene Anfragen materialisieren |
| usp_BuecherSuchen | Flexible Filter und optionale Umkreissuche |

## Räumliche Suche und Performance

`GEOGRAPHY` verwendet SRID 4326; `STDistance` liefert Meter. Die Abfrage filtert nach Radius und liefert Koordinaten und Kilometerwerte. Ein räumlicher Index sowie Indizes auf häufig verwendeten Schlüsseln unterstützen die Abfragen. Ob der Optimizer die jeweiligen Indizes tatsächlich nutzt, wird anhand des tatsächlichen Ausführungsplans beurteilt; bei kleinen Datenmengen sind Scans oft günstiger. Suche mit führendem Platzhalter benötigt in der Regel einen Scan. Die Datenbank enthält keine Kartenoberfläche und keine externen Geocoding-Dienste.

## Hinweise für die spätere Reflexion

Die Datenbank ist ein operatives relationales Modell für den konkreten Buchtausch-Anwendungsfall, kein zusätzliches Data-Warehouse. Die abgeleiteten Sichten liefern bereits eine Grundlage für Auswertungen. Die Verfügbarkeit wird als fachliche Sperrfreiheit definiert; für konkrete Abholung muss zusätzlich ein künftiger Termin gewählt werden. Ein verfügbares Angebot ohne künftige Termine kann weiterhin sichtbar sein und der Eigentümer kann neue Termine einstellen. Alle Zeitangaben sind UTC.

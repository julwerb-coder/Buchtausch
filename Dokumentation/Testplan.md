# Testplan – Soll-Ergebnisse (noch nicht ausgeführt)

Vorbedingungen: Schema eingerichtet, `02_Testdaten.sql` einmal erfolgreich ausgeführt, keine manuellen Änderungen an Test-IDs. Testdaten haben relative Zeitpunkte. Die Testfälle möglichst unmittelbar nach dem Import ausführen, da offene Anfragen nach 48 Stunden ablaufen und Zeitfenster irgendwann in der Vergangenheit liegen.

## Entitätstests – 04_Entitaetstests.sql

| Test | Tabelle | Soll-Zeilen direkt nach Import |
|---|---|---:|
| T01 | Standort | 12 |
| T02 | Benutzer | 12 |
| T03 | Verlag | 12 |
| T04 | Autor | 12 |
| T05 | Genre | 12 |
| T06 | Buch | 12 |
| T07 | BuchAutor | 14 |
| T08 | BuchGenre | 14 |
| T09 | Buchexemplar | 24 |
| T10 | Ausleihangebot | 24 |
| T11 | Abholzeitfenster | 26 |
| T12 | Reservierung | 16 |
| T13 | Ausleihe | 12 |
| T14 | Versand | 12 |
| T15 | Bewertung | 10 |
| | Summe | 224 |

Alle Entitätstests prüfen mindestens 10 Zeilen und liefern die Tabelleninhalte. Abweichungen von den exakten Sollzahlen können nach absichtlichen eigenen Änderungen auftreten. Fiktive Daten: Namen, Straßen, Titel, Verlage und Sendungsnummern; E-Mails unter example.invalid. Die geografischen Punkte orientieren sich an realen Stadtlagen, nicht an realen Nutzeradressen. ISBN bleibt optional leer.

## Fachliche Abfragen – 03_Abfragen.sql

A01: 19 verfügbare Angebote unmittelbar nach Import (Angebote 11–14 und 16 nicht verfügbar; Angebot 15 trotz gespeicherter offener Anfrage fachlich verfügbar). A02: nur verfügbare Exemplare im Umkreis 5 km um Leipzig, keine eigenen Exemplare von Benutzer 1. A03: deutschsprachige Krimis. A04/A05: jeweils 14 Zuordnungen über drei Tabellen. A06: 16 Reservierungen mit Benutzer und Angebot. A07: Reservierung 15 hat effektiven Status Abgelaufen. A08: Ausleihe 11 ist überfällig; Ausleihe 12 zunächst nicht. A09: 12 Buchtitel und ihre Bewertungshistorie, NULL-Durchschnitt bei fehlenden Bewertungen. A10: freie künftige Zeitfenster. A11: Exemplare und Angebote von Benutzer 1. A12: 12 Versandvorgänge.

## Automatisierte Funktionstests – 05_Funktionstests.sql

| Test | Erwartung |
|---|---|
| P01 | Vollständiger Versandprozess, Sperren, Zustellung, Rückgabe, Bewertung und Freigabe |
| P02 | Ablauf nach 48 Stunden, erneute Anfrage möglich |
| P03 | Abholung, Ablehnung, Stornierung, Überführung, Rückgabe |
| P04 | Angebot deaktivierbar und wieder aktivierbar |
| P07 | Neues Angebot mit künftigem Zeitfenster |
| N01 | Eigene Exemplare abgelehnt (51004) |
| N02 | Doppelreservierung abgelehnt (51003) |
| N03 | Aktive Ausleihe blockiert (51003) |
| N04 | Dauer oberhalb Angebotsgrenze abgelehnt (51005) |
| N05 | Versand nicht erlaubt (51007) |
| N06 | Fremdes Zeitfenster abgelehnt (51006) |
| N07 | Falscher Eigentümer abgelehnt (51009) |
| N08 | Bewertung vor Rückgabe abgelehnt (51019) |
| N09 | Zweite Bewertung abgelehnt (51020) |
| N10 | Ungültiger FK abgelehnt (547) |
| N11 | Sterne außerhalb 1–5 abgelehnt (547) |
| N12 | Zweites aktives Angebot abgelehnt (2601) |
| N13 | Ungültiges Zeitfenster abgelehnt (547) |
| N14 | Deaktivierung bei bestätigter Anfrage abgelehnt (51022) |
| N15 | Start ohne Bestätigung abgelehnt (51012) |
| N16 | Bestätigung einer abgelaufenen Anfrage abgelehnt (51009) |
| N17 | Bereits offene Anfrage blockiert sofort (51003) |
| P05 | Überfällige Ausleihe 11 wird erkannt |
| DBCC | Keine Constraint-Verletzungen (keine Ergebniszeilen mit Verletzungen) |

Die Tests P01–P04 und P07 rollen alle fachlichen Änderungen am Ende zurück. Negative Tests prüfen den tatsächlich auftretenden Fehlercode und rollen zurück. `BESTANDEN` wird erst im jeweiligen erfolgreichen Testblock ausgegeben. Ein unerwarteter Fehler wird weitergeworfen. Bei der Ausführung einer kompletten Datei kann SSMS danach weitere GO-Blöcke ausführen; daher zusätzlich das Meldungsfenster auf unerwartete Fehler prüfen, nicht allein die letzten Ergebnisse betrachten. Die Tests verändern unter Umständen die IDENTITY-Zähler. Das ist erwartetes SQL-Server-Verhalten und kein Datenintegritätsproblem.

## Nachweise für die spätere Erarbeitungsphase

- Pro Entität eine Folie mit dokumentiertem SQL-Statement, Testabfrage, tatsächlichem Ergebnis/Screenshot. Mindestens 15 Folien insgesamt.
- Zusätzliche Nachweise: drei Dreitabellen-Joins, räumliche Suche, positive Geschäftsprozesse, bewusst negative Fehlerfälle, Paralleltest, Metadaten.
- Speicherdaten und Abfragepläne lokal messen; keine Schätzwerte als Messwerte ausgeben.
- Screenshots erst bei tatsächlicher Ausführung erzeugen. Das vorliegende Dokument ist nur der technische Testplan, keine Abgabedokumentation.

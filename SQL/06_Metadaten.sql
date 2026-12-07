-- Metadaten für die spätere Finalisierung, mit tatsächlichen Ergebnissen aus der lokalen Instanz.
USE Buchtausch;
GO
-- Anzahl der eigenen Tabellen, Views, Prozeduren und Fremdschlüssel.
SELECT (SELECT COUNT(*) FROM sys.tables WHERE schema_id=SCHEMA_ID(N'dbo')) AS Tabellen,
       (SELECT COUNT(*) FROM sys.views WHERE schema_id=SCHEMA_ID(N'dbo')) AS Views,
       (SELECT COUNT(*) FROM sys.procedures WHERE schema_id=SCHEMA_ID(N'dbo')) AS Prozeduren,
       (SELECT COUNT(*) FROM sys.foreign_keys WHERE schema_id=SCHEMA_ID(N'dbo')) AS Fremdschluessel;
GO
-- Zeilenanzahl pro Tabelle über Heap oder Clustered Index (keine Mehrfachzählung durch Sekundärindizes).
SELECT t.name AS Tabelle,SUM(p.rows) AS Datensaetze FROM sys.tables t JOIN sys.partitions p ON p.object_id=t.object_id WHERE t.schema_id=SCHEMA_ID(N'dbo') AND p.index_id IN (0,1) GROUP BY t.name ORDER BY t.name;
GO
-- Speichergröße in MB; Daten- und Logdateien unterscheiden.
SELECT name,type_desc,CONVERT(DECIMAL(12,2),size/128.0) AS DateigroesseMB FROM sys.database_files;
GO
-- Reservierter, genutzter und ungenutzter Speicher.
EXEC sys.sp_spaceused;
GO
-- SQL-Server-Version und Instanz dokumentieren.
SELECT @@VERSION AS Serverversion,SERVERPROPERTY(N'Edition') AS Edition,DB_NAME() AS Datenbank;
GO

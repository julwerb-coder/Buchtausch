-- Bibliografische Daten unabhängig vom Exemplar.
CREATE TABLE [dbo].[Buch] (
    BuchID INT IDENTITY(1,1) CONSTRAINT PK_Buch PRIMARY KEY,
    VerlagID INT NOT NULL CONSTRAINT FK_Buch_Verlag REFERENCES dbo.Verlag(VerlagID),
    Titel NVARCHAR(200) NOT NULL,
    ISBN NVARCHAR(13) NULL,
    Erscheinungsjahr SMALLINT NOT NULL,
    Sprache NVARCHAR(30) NOT NULL,
    CONSTRAINT CK_Buch_Jahr CHECK (Erscheinungsjahr BETWEEN 1 AND 9999),
    CONSTRAINT CK_Buch_ISBN CHECK (ISBN IS NULL OR (LEN(ISBN) = 13 AND ISBN NOT LIKE N'%[^0-9]%'))
);
GO
-- Mehrere unbekannte ISBN sind erlaubt, vorhandene ISBN müssen eindeutig sein.
CREATE UNIQUE INDEX UX_Buch_ISBN ON dbo.Buch(ISBN) WHERE ISBN IS NOT NULL;
GO
-- Suche nach Titel; zusätzlich Verlagsbezug.
CREATE INDEX IX_Buch_Titel ON dbo.Buch(Titel) INCLUDE (Sprache, VerlagID);
GO
CREATE INDEX IX_Buch_Verlag ON dbo.Buch(VerlagID);

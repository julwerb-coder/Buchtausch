-- Verlagsstammdaten.
CREATE TABLE [dbo].[Verlag] (
    VerlagID INT IDENTITY(1,1) CONSTRAINT PK_Verlag PRIMARY KEY,
    Name NVARCHAR(150) NOT NULL CONSTRAINT UQ_Verlag_Name UNIQUE
);

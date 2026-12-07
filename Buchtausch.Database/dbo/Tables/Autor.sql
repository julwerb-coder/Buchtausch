-- Autoren; Namensgleichheit ist zulässig.
CREATE TABLE [dbo].[Autor] (
    AutorID INT IDENTITY(1,1) CONSTRAINT PK_Autor PRIMARY KEY,
    Name NVARCHAR(150) NOT NULL
);

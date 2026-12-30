/* 01_creation_tables.sql — Projet 1 INF5173 */
USE NorthwindDW;
GO

-- Suppression dans l'ordre inverse des clés étrangères (permet de relancer le script)
DROP TABLE IF EXISTS dbo.ControleExecution;
DROP TABLE IF EXISTS dbo.JournalChargement;
DROP TABLE IF EXISTS dbo.VenteMois;
DROP TABLE IF EXISTS dbo.RejetsVente;
DROP TABLE IF EXISTS dbo.FaitVente;
DROP TABLE IF EXISTS dbo.DimDate;
DROP TABLE IF EXISTS dbo.DimProduit;
DROP TABLE IF EXISTS dbo.DimClient;
GO

/* ===== DIMENSIONS ===== */
CREATE TABLE dbo.DimDate (
    DateKey      INT      NOT NULL CONSTRAINT PK_DimDate PRIMARY KEY,   -- AAAAMMJJ
    DateComplete DATE     NOT NULL CONSTRAINT UQ_DimDate_DateComplete UNIQUE,
    Annee        SMALLINT NOT NULL,
    Trimestre    TINYINT  NOT NULL CONSTRAINT CK_DimDate_Trimestre CHECK (Trimestre BETWEEN 1 AND 4),
    Mois         TINYINT  NOT NULL CONSTRAINT CK_DimDate_Mois CHECK (Mois BETWEEN 1 AND 12),
    Jour         TINYINT  NOT NULL CONSTRAINT CK_DimDate_Jour CHECK (Jour BETWEEN 1 AND 31)
);

CREATE TABLE dbo.DimProduit (
    ProduitKey   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DimProduit PRIMARY KEY,
    ProductID    INT           NOT NULL CONSTRAINT UQ_DimProduit_ProductID UNIQUE,
    NomProduit   NVARCHAR(40)  NOT NULL,
    NomCategorie NVARCHAR(15)  NOT NULL
);

CREATE TABLE dbo.DimClient (
    ClientKey    INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DimClient PRIMARY KEY,
    CustomerID   NVARCHAR(5)   NOT NULL CONSTRAINT UQ_DimClient_CustomerID UNIQUE,
    NomClient    NVARCHAR(40)  NOT NULL,
    Ville        NVARCHAR(15)  NULL,
    Pays         NVARCHAR(15)  NULL
);
GO

/* ===== FAITS ===== */
CREATE TABLE dbo.FaitVente (
    OrderID       INT           NOT NULL,
    ProduitKey    INT           NOT NULL CONSTRAINT FK_FaitVente_DimProduit REFERENCES dbo.DimProduit(ProduitKey),
    ClientKey     INT           NOT NULL CONSTRAINT FK_FaitVente_DimClient  REFERENCES dbo.DimClient(ClientKey),
    DateKey       INT           NOT NULL CONSTRAINT FK_FaitVente_DimDate    REFERENCES dbo.DimDate(DateKey),
    Quantite      INT           NOT NULL CONSTRAINT CK_FaitVente_Quantite CHECK (Quantite > 0),
    PrixUnitaire  DECIMAL(19,4) NOT NULL CONSTRAINT CK_FaitVente_Prix CHECK (PrixUnitaire >= 0),
    TauxRemise    DECIMAL(4,2)  NOT NULL CONSTRAINT CK_FaitVente_Taux CHECK (TauxRemise BETWEEN 0 AND 1),
    MontantBrut   DECIMAL(19,4) NOT NULL,
    MontantRemise DECIMAL(19,4) NOT NULL,
    MontantNet    DECIMAL(19,4) NOT NULL,
    CONSTRAINT PK_FaitVente PRIMARY KEY (OrderID, ProduitKey)   -- le grain
);
CREATE INDEX IX_FaitVente_DateKey   ON dbo.FaitVente(DateKey);
CREATE INDEX IX_FaitVente_ClientKey ON dbo.FaitVente(ClientKey);
GO

/* ===== REJETS (valeurs brutes de la source) ===== */
CREATE TABLE dbo.RejetsVente (
    RejetID     INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_RejetsVente PRIMARY KEY,
    OrderID     INT           NULL,
    ProductID   INT           NULL,
    CustomerID  NVARCHAR(5)   NULL,
    OrderDate   DATETIME      NULL,
    Quantity    SMALLINT      NULL,
    UnitPrice   MONEY         NULL,
    Discount    REAL          NULL,
    MotifRejet  NVARCHAR(100) NOT NULL,
    ErrorCode   INT           NULL,   -- rempli seulement pour les erreurs de conversion
    ErrorColumn INT           NULL,
    DateRejet   DATETIME2(0)  NOT NULL CONSTRAINT DF_RejetsVente_Date DEFAULT SYSDATETIME()
);

/* ===== SYNTHÈSE MENSUELLE ===== */
CREATE TABLE dbo.VenteMois (
    Annee              SMALLINT      NOT NULL,
    Mois               TINYINT       NOT NULL,
    QuantiteTotale     INT           NOT NULL,
    MontantBrutTotal   DECIMAL(19,4) NOT NULL,
    MontantRemiseTotal DECIMAL(19,4) NOT NULL,
    MontantNetTotal    DECIMAL(19,4) NOT NULL,
    CONSTRAINT PK_VenteMois PRIMARY KEY (Annee, Mois)
);

/* ===== TABLES TECHNIQUES DE CONTRÔLE ===== */
CREATE TABLE dbo.JournalChargement (
    ExecutionID   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_JournalChargement PRIMARY KEY,
    DateExecution DATETIME2(0) NOT NULL CONSTRAINT DF_Journal_Date DEFAULT SYSDATETIME(),
    NbLues        INT NOT NULL,
    NbChargees    INT NOT NULL,
    NbRejetees    INT NOT NULL
);

CREATE TABLE dbo.ControleExecution (
    ControleID      INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ControleExecution PRIMARY KEY,
    DateControle    DATETIME2(0)  NOT NULL CONSTRAINT DF_Controle_Date DEFAULT SYSDATETIME(),
    NbDimDate       INT NOT NULL,
    NbDimProduit    INT NOT NULL,
    NbDimClient     INT NOT NULL,
    NbFaitVente     INT NOT NULL,
    NbRejets        INT NOT NULL,
    NbVenteMois     INT NOT NULL,
    QuantiteTotale  INT NOT NULL,
    MontantNetTotal DECIMAL(19,4) NOT NULL
);
GO
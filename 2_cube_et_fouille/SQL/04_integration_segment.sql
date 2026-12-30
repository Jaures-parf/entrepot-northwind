/* 04_integration_segment.sql — Projet 2 INF5173
   Intègre le segment calculé en Python (étape 3) dans DimClient de EntrepotVentesRef.
   Prérequis : la table dbo.SegmentsClients importée depuis segments_clients.csv
   (SSMS > clic droit sur EntrepotVentesRef > Tâches > Importer un fichier plat). */
USE EntrepotVentesRef;
GO

-- 0. Contrôle de l'import : attendu 89 lignes
SELECT COUNT(*) AS NbLignesImportees FROM dbo.SegmentsClients;

-- 1. Ajouter la colonne Segment à DimClient (si elle n'existe pas encore)
IF COL_LENGTH('dbo.DimClient', 'Segment') IS NULL
    ALTER TABLE dbo.DimClient ADD Segment nvarchar(50) NULL;
GO

-- 2. Remplir le segment des clients ayant commandé (script relançable : on repart de zéro)
UPDATE dbo.DimClient SET Segment = NULL;

UPDATE c
SET    c.Segment = s.Segment
FROM   dbo.DimClient       AS c
JOIN   dbo.SegmentsClients AS s ON s.CustomerID = c.CustomerID;

-- 3. Les clients sans commande
UPDATE dbo.DimClient
SET    Segment = N'Sans commande'
WHERE  Segment IS NULL;
GO

-- 4. Contrôles
SELECT Segment, COUNT(*) AS NbClients
FROM dbo.DimClient
GROUP BY Segment
ORDER BY NbClients DESC;                  -- 28, 25, 24, 12 et 2 « Sans commande » (total 91)

SELECT CustomerID, NomClient
FROM dbo.DimClient
WHERE Segment = N'Sans commande';         -- FISSA et PARIS

SELECT c.Segment, SUM(f.MontantNet) AS MontantNet
FROM dbo.FaitVente AS f
JOIN dbo.DimClient AS c ON c.ClientKey = f.ClientKey
GROUP BY c.Segment
ORDER BY MontantNet DESC;                 -- 882 930,20 · 285 837,28 · 79 791,03 · 17 234,52
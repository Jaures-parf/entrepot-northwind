/*  — Vérification 1 : lignes, doublons, orphelins */
USE NorthwindDW;

-- 1a. Lignes lues = chargées + rejetées (comptage SQL)
SELECT s.LignesSource, f.LignesChargees, r.LignesRejetees,
       CASE WHEN s.LignesSource = f.LignesChargees + r.LignesRejetees
            THEN 'OK' ELSE 'ÉCART' END AS Resultat
FROM (SELECT COUNT(*) AS LignesSource   FROM NorthwindSource.dbo.[Order Details]) AS s
CROSS JOIN (SELECT COUNT(*) AS LignesChargees FROM dbo.FaitVente)   AS f
CROSS JOIN (SELECT COUNT(*) AS LignesRejetees FROM dbo.RejetsVente) AS r;

-- 1b. Même contrôle avec les compteurs Row Count enregistrés par SSIS
SELECT TOP (1) ExecutionID, DateExecution, NbLues, NbChargees, NbRejetees,
       CASE WHEN NbLues = NbChargees + NbRejetees THEN 'OK' ELSE 'ÉCART' END AS Resultat
FROM dbo.JournalChargement
ORDER BY ExecutionID DESC;

-- 1c. Doublons au grain (doit renvoyer 0 ligne)
SELECT OrderID, ProduitKey, COUNT(*) AS NbOccurrences
FROM dbo.FaitVente
GROUP BY OrderID, ProduitKey
HAVING COUNT(*) > 1;

-- 1d. Clés étrangères orphelines (tout doit valoir 0)
SELECT SUM(CASE WHEN d.DateKey    IS NULL THEN 1 ELSE 0 END) AS SansDate,
       SUM(CASE WHEN p.ProduitKey IS NULL THEN 1 ELSE 0 END) AS SansProduit,
       SUM(CASE WHEN c.ClientKey  IS NULL THEN 1 ELSE 0 END) AS SansClient
FROM dbo.FaitVente AS f
LEFT JOIN dbo.DimDate    AS d ON d.DateKey    = f.DateKey
LEFT JOIN dbo.DimProduit AS p ON p.ProduitKey = f.ProduitKey
LEFT JOIN dbo.DimClient  AS c ON c.ClientKey  = f.ClientKey;


-- Vérification 4a : photo des totaux (à lancer après CHAQUE exécution)
INSERT INTO dbo.ControleExecution
    (NbDimDate, NbDimProduit, NbDimClient, NbFaitVente, NbRejets, NbVenteMois,
     QuantiteTotale, MontantNetTotal)
SELECT (SELECT COUNT(*) FROM dbo.DimDate),
       (SELECT COUNT(*) FROM dbo.DimProduit),
       (SELECT COUNT(*) FROM dbo.DimClient),
       (SELECT COUNT(*) FROM dbo.FaitVente),
       (SELECT COUNT(*) FROM dbo.RejetsVente),
       (SELECT COUNT(*) FROM dbo.VenteMois),
       (SELECT SUM(Quantite)   FROM dbo.FaitVente),
       (SELECT SUM(MontantNet) FROM dbo.FaitVente);

       -- Vérification 2 : montant net attendu depuis les sources vs FaitVente
WITH Source AS (
    SELECT od.OrderID, od.ProductID, od.Quantity,
           CAST(od.UnitPrice AS DECIMAL(19,4))                         AS Prix,
           CAST(od.Discount  AS DECIMAL(10,6))                         AS RemiseBrute,
           CAST(ROUND(CAST(od.Discount AS DECIMAL(10,6)), 2) AS DECIMAL(4,2)) AS Taux,
           o.OrderID AS OrderID_Commande, o.OrderDate,
           LTRIM(RTRIM(o.CustomerID)) AS CustomerID
    FROM NorthwindSource.dbo.[Order Details] AS od
    LEFT JOIN NorthwindSource.dbo.Orders AS o ON o.OrderID = od.OrderID
),
Valides AS (
    SELECT s.*,
           CAST(s.Prix * s.Quantity AS DECIMAL(19,4))                  AS Brut,
           CAST(ROUND(s.Prix * s.Quantity * s.Taux, 4) AS DECIMAL(19,4)) AS Remise
    FROM Source AS s
    WHERE s.OrderID_Commande IS NOT NULL
      AND s.Quantity > 0
      AND s.Prix >= 0
      AND s.RemiseBrute BETWEEN 0 AND 1
      AND s.OrderDate IS NOT NULL
      AND EXISTS (SELECT 1 FROM dbo.DimProduit AS p WHERE p.ProductID  = s.ProductID)
      AND EXISTS (SELECT 1 FROM dbo.DimClient  AS c WHERE c.CustomerID = s.CustomerID)
)
SELECT COUNT(*)                 AS LignesAttendues,
       SUM(Brut)                AS BrutAttendu,
       SUM(Remise)              AS RemiseAttendue,
       SUM(Brut - Remise)       AS NetAttendu,
       (SELECT SUM(MontantNet) FROM dbo.FaitVente) AS NetEntrepot,
       SUM(Brut - Remise) - (SELECT SUM(MontantNet) FROM dbo.FaitVente) AS Ecart
FROM Valides;

-- Calcul « naïf » avec Discount en virgule flottante, pour expliquer l'écart
SELECT SUM(UnitPrice * Quantity * (1 - Discount)) AS NetNaifFloat
FROM NorthwindSource.dbo.[Order Details];

-- Vérification 3 : VenteMois = somme du détail de FaitVente, par année et mois
WITH Detail AS (
    SELECT d.Annee, d.Mois,
           SUM(f.Quantite)      AS Quantite,
           SUM(f.MontantBrut)   AS Brut,
           SUM(f.MontantRemise) AS Remise,
           SUM(f.MontantNet)    AS Net
    FROM dbo.FaitVente AS f
    JOIN dbo.DimDate   AS d ON d.DateKey = f.DateKey
    GROUP BY d.Annee, d.Mois
)
SELECT COALESCE(v.Annee, x.Annee) AS Annee,
       COALESCE(v.Mois,  x.Mois)  AS Mois,
       v.MontantNetTotal, x.Net AS NetDetail,
       CASE WHEN v.QuantiteTotale     = x.Quantite
             AND v.MontantBrutTotal   = x.Brut
             AND v.MontantRemiseTotal = x.Remise
             AND v.MontantNetTotal    = x.Net
            THEN 'OK' ELSE 'ÉCART' END AS Resultat
FROM dbo.VenteMois AS v
FULL OUTER JOIN Detail AS x ON x.Annee = v.Annee AND x.Mois = v.Mois
ORDER BY Annee, Mois;


-- Vérification 4a : photo des totaux (à lancer après CHAQUE exécution)
INSERT INTO dbo.ControleExecution
    (NbDimDate, NbDimProduit, NbDimClient, NbFaitVente, NbRejets, NbVenteMois,
     QuantiteTotale, MontantNetTotal)
SELECT (SELECT COUNT(*) FROM dbo.DimDate),
       (SELECT COUNT(*) FROM dbo.DimProduit),
       (SELECT COUNT(*) FROM dbo.DimClient),
       (SELECT COUNT(*) FROM dbo.FaitVente),
       (SELECT COUNT(*) FROM dbo.RejetsVente),
       (SELECT COUNT(*) FROM dbo.VenteMois),
       (SELECT SUM(Quantite)   FROM dbo.FaitVente),
       (SELECT SUM(MontantNet) FROM dbo.FaitVente);

-- Vérification 4b : comparer les deux dernières photos
SELECT * FROM dbo.ControleExecution ORDER BY ControleID;

WITH Deux AS (SELECT TOP (2) * FROM dbo.ControleExecution ORDER BY ControleID DESC)
SELECT CASE WHEN COUNT(DISTINCT CONCAT(NbDimDate, '|', NbDimProduit, '|', NbDimClient, '|',
                                      NbFaitVente, '|', NbRejets, '|', NbVenteMois, '|',
                                      QuantiteTotale, '|', MontantNetTotal)) = 1
            THEN 'IDENTIQUE : aucun doublon ajouté' ELSE 'DIFFÉRENT' END AS Resultat
FROM Deux;

-- Les deux exécutions sont aussi visibles dans le journal SSIS
SELECT * FROM dbo.JournalChargement ORDER BY ExecutionID;

-- Vérification 4b : comparer les deux dernières photos
SELECT * FROM dbo.ControleExecution ORDER BY ControleID;

WITH Deux AS (SELECT TOP (2) * FROM dbo.ControleExecution ORDER BY ControleID DESC)
SELECT CASE WHEN COUNT(DISTINCT CONCAT(NbDimDate, '|', NbDimProduit, '|', NbDimClient, '|',
                                      NbFaitVente, '|', NbRejets, '|', NbVenteMois, '|',
                                      QuantiteTotale, '|', MontantNetTotal)) = 1
            THEN 'IDENTIQUE : aucun doublon ajouté' ELSE 'DIFFÉRENT' END AS Resultat
FROM Deux;

-- Les deux exécutions sont aussi visibles dans le journal SSIS
SELECT * FROM dbo.JournalChargement ORDER BY ExecutionID;
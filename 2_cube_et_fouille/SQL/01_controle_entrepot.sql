/* 01_controle_entrepot.sql — Projet 2 INF5173
   Contrôle de l'entrepôt de référence avant le cube et les notebooks. */
USE EntrepotVentesRef;

-- 1. Faits : attendu 2155 lignes et 1 265 793,04 $
SELECT COUNT(*) AS NbLignes, SUM(MontantNet) AS MontantNet
FROM dbo.FaitVente;

-- 2. Libellés de la hiérarchie Année > Trimestre > Mois : attendu 480, 8, 23, 0
SELECT COUNT(*)                         AS NbDates,
       COUNT(DISTINCT TrimestreLibelle) AS NbTrimestres,   -- 1994-T3 à 1996-T2
       COUNT(DISTINCT MoisLibelle)      AS NbMois,         -- 1994-08 à 1996-06
       SUM(CASE WHEN TrimestreLibelle IS NULL OR MoisLibelle IS NULL
                THEN 1 ELSE 0 END)      AS LibellesManquants
FROM dbo.DimDate;

-- 3. Ce que contrôlent les notebooks : attendu 89 clients et 830 commandes
SELECT COUNT(DISTINCT c.CustomerID) AS ClientsAyantCommande,
       COUNT(DISTINCT f.OrderID)    AS Commandes
FROM dbo.FaitVente AS f
JOIN dbo.DimClient AS c ON c.ClientKey = f.ClientKey;

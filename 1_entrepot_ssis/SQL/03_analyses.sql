/* 03_analyses.sql */
USE NorthwindDW;

-- Q1. Montant net par année et par mois
SELECT Annee, Mois, QuantiteTotale, MontantNetTotal
FROM dbo.VenteMois
ORDER BY Annee, Mois;

-- Q1 bis. Total par année, avec le nombre de mois couverts
SELECT Annee, COUNT(*) AS NbMois, SUM(MontantNetTotal) AS MontantNetAnnee
FROM dbo.VenteMois
GROUP BY Annee
ORDER BY Annee;

-- Q2a. Les 10 produits qui génèrent le plus de ventes nettes
SELECT TOP (10) p.NomProduit, p.NomCategorie,
       SUM(f.MontantNet) AS MontantNet,
       CAST(100.0 * SUM(f.MontantNet) / (SELECT SUM(MontantNet) FROM dbo.FaitVente) AS DECIMAL(5,2)) AS PctTotal
FROM dbo.FaitVente AS f
JOIN dbo.DimProduit AS p ON p.ProduitKey = f.ProduitKey
GROUP BY p.NomProduit, p.NomCategorie
ORDER BY MontantNet DESC;

-- Q2b. Ventes nettes par catégorie
SELECT p.NomCategorie,
       SUM(f.MontantNet) AS MontantNet,
       CAST(100.0 * SUM(f.MontantNet) / (SELECT SUM(MontantNet) FROM dbo.FaitVente) AS DECIMAL(5,2)) AS PctTotal
FROM dbo.FaitVente AS f
JOIN dbo.DimProduit AS p ON p.ProduitKey = f.ProduitKey
GROUP BY p.NomCategorie
ORDER BY MontantNet DESC;

-- Q3. Les 10 clients qui génèrent le plus de ventes nettes
SELECT TOP (10) c.NomClient, c.Ville, c.Pays,
       SUM(f.MontantNet) AS MontantNet,
       CAST(100.0 * SUM(f.MontantNet) / (SELECT SUM(MontantNet) FROM dbo.FaitVente) AS DECIMAL(5,2)) AS PctTotal
FROM dbo.FaitVente AS f
JOIN dbo.DimClient AS c ON c.ClientKey = f.ClientKey
GROUP BY c.NomClient, c.Ville, c.Pays
ORDER BY MontantNet DESC;
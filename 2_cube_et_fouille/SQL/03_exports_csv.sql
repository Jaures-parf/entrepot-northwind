/* 03_exports_csv.sql — Projet 2 INF5173
   Les 4 requêtes des notebooks, exportées en CSV pour les notebooks. */
USE EntrepotVentesRef;

-- Grille 1 -> ventes_clients.csv (étape 3)
SELECT c.CustomerID, c.NomClient, f.OrderID, d.DateComplete, f.MontantNet
FROM dbo.FaitVente  AS f
JOIN dbo.DimDate    AS d ON d.DateKey   = f.DateKey
JOIN dbo.DimClient  AS c ON c.ClientKey = f.ClientKey;

-- Grille 2 -> lignes_produits.csv (étape 4)
SELECT f.OrderID, p.NomProduit, p.NomCategorie
FROM dbo.FaitVente  AS f
JOIN dbo.DimProduit AS p ON p.ProduitKey = f.ProduitKey;

-- Grille 3 -> lignes_ventes.csv (étape 5)
SELECT f.OrderID, f.Quantite, f.MontantNet
FROM dbo.FaitVente AS f;

-- Grille 4 -> commandes.csv (étape 5)
SELECT o.OrderID, o.Freight, o.ShipVia
FROM NorthwindSource.dbo.Orders AS o;
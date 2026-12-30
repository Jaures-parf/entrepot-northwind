USE NorthwindDW;
SELECT (SELECT COUNT(*) FROM dbo.DimDate)    AS NbDates,     -- 480
       (SELECT COUNT(*) FROM dbo.DimProduit) AS NbProduits,  -- 77
       (SELECT COUNT(*) FROM dbo.DimClient)  AS NbClients;   -- 91

-- Preuve du nettoyage : la ville de LEHMS avait un espace final
-- (DATALENGTH compte les octets ; LEN ignore les espaces finaux et ne prouverait rien)
SELECT s.City, DATALENGTH(s.City) AS OctetsSource,
       d.Ville, DATALENGTH(d.Ville) AS OctetsEntrepot   -- 30 puis 28
FROM NorthwindSource.dbo.Customers AS s
JOIN dbo.DimClient AS d ON d.CustomerID = s.CustomerID
WHERE s.CustomerID = 'LEHMS';
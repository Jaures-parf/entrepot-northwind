/* 02_droits_compte_ssas.sql — Projet 2 INF5173
   Donne au compte de service SSAS le droit de LIRE l'entrepôt.
   La source de données du cube utilise l'emprunt d'identité « Utiliser le compte de service » :
   aucun mot de passe n'est stocké dans le projet.
   À adapter : NT Service\MSOLAP$INF5173 correspond à l'instance nommée INF5173.
   Pour l'instance par défaut, remplacer par NT Service\MSSQLServerOLAPService. */
USE master;
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = N'NT Service\MSOLAP$INF5173')
    CREATE LOGIN [NT Service\MSOLAP$INF5173] FROM WINDOWS;
GO

USE EntrepotVentesRef;
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = N'NT Service\MSOLAP$INF5173')
    CREATE USER [NT Service\MSOLAP$INF5173] FOR LOGIN [NT Service\MSOLAP$INF5173];
ALTER ROLE db_datareader ADD MEMBER [NT Service\MSOLAP$INF5173];
GO

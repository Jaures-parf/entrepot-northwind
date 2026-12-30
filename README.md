# Entrepôt de données Northwind : de l'ETL à la fouille

[English version](README.en.md)

**Une chaîne décisionnelle complète sur SQL Server : entrepôt en étoile alimenté par SSIS, cube OLAP, puis fouille de données en Python, dont le résultat revient enrichir l'entrepôt.**

```mermaid
flowchart LR
  S[(Base Northwind)] --> E[SSIS<br/>conversion, contrôles, rejets]
  E --> W[(Entrepôt<br/>schéma en étoile)]
  W --> C[Cube SSAS]
  W --> P[Python<br/>fouille de données]
  P -- segment de clients --> W
```

## Partie 1 : l'entrepôt

![Flux de contrôle du package SSIS](images/01_flux_controle_principal.png)

- **Modèle** : une table de faits au grain « un produit dans une commande », trois dimensions (date, produit, client).
- **Chargement** : un seul package SSIS, rechargeable sans créer de doublons.
- **Qualité** : chaque ligne illisible ou sans correspondance va dans une table de rejets, avec son motif.

| Contrôle | Résultat |
|---|---|
| Lignes lues = chargées + rejetées | 2 155 = 2 155 + 0 |
| Montant net, source et entrepôt | 1 265 793,04 $ des deux côtés |
| Clés orphelines, doublons | 0 |
| Deux chargements de suite | Totaux identiques |

## Partie 2 : le cube et la fouille

| Question | Méthode | Réponse |
|---|---|---|
| Qui sont les bons clients ? | RFM et K-means (k = 4) | 28 clients sur 89 font 69,8 % des ventes |
| Quels produits vont ensemble ? | Apriori | Sirop d'érable et Sir Rodney's Scones : lift de 7,09, mais sur 8 commandes seulement |
| Peut-on prévoir les frais de port ? | Régression et arbre de décision | L'arbre repère 84 % des commandes à frais élevés (F1 de 0,795) |

Le segment est ensuite réintégré dans `DimClient` : le cube permet alors d'analyser les ventes par segment et par catégorie.

![Ventes nettes par catégorie et par segment dans le cube](images/cube_13a_analyse4_segment.png)

**Un choix de modélisation à noter.** Le taux de remise n'est pas stocké comme mesure à additionner : deux lignes remisées à 10 % donneraient 20 %. Il est calculé après agrégation (6,55 % en moyenne).

## Les limites

- Northwind est une petite base de démonstration : 830 commandes, de 1994 à 1996.
- La segmentation est solide pour les profils extrêmes, plus fragile entre les deux (accord moyen avec une classification hiérarchique : ARI de 0,565).
- La régression des frais de port se trompe de 42 $ en moyenne : utile pour budgéter, pas pour annoncer un prix. Il manque le poids et la distance.

## Lancer le projet

**Les notebooks s'exécutent tels quels**, sans SQL Server :

```bash
pip install -r requirements.txt
cd 2_cube_et_fouille/notebooks
jupyter notebook
```

**Pour l'entrepôt** (SQL Server 2022, Visual Studio 2022 avec l'extension Integration Services) :

1. Créer les bases `NorthwindSource` et `NorthwindDW`, puis importer les tables Categories, Customers, Order Details, Orders et Products de Northwind dans la première.
2. Exécuter `1_entrepot_ssis/SQL/01_creation_tables.sql`.
3. Ouvrir `Projet1_SSIS.sln`, adapter le serveur dans `CM_Source` et `CM_DW`, puis exécuter `Principal.dtsx`.
4. Lancer `02_controles.sql` et `03_analyses.sql`.

**Pour le cube**, la solution SSAS s'appuie sur un entrepôt de référence fourni dans le cours (`EntrepotVentesRef`), de même structure que celui de la partie 1. Son script n'est pas redistribué ici.

Les connexions utilisent l'authentification Windows : aucun mot de passe n'est stocké.

## Contenu

| Élément | Rôle |
|---|---|
| `1_entrepot_ssis/SSIS/`, `1_entrepot_ssis/SQL/` | Package de chargement, création, contrôles et analyses |
| `2_cube_et_fouille/SSAS/`, `2_cube_et_fouille/SQL/` | Cube et intégration du segment |
| `2_cube_et_fouille/notebooks/` | Segmentation, associations, prédiction (avec les sorties) |
| `rapports/` | Les deux rapports |

## Contexte

Projet individuel, cours INF5173 (Fouille et entreposage de données), Université du Québec en Outaouais, automne 2026.

**Compétences :** SQL Server, T-SQL, SSIS, SSAS, modélisation dimensionnelle, OLAP, Python, scikit-learn, qualité des données.

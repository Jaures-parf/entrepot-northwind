# Northwind data warehouse: from ETL to data mining

[Version française](README.md)

**A complete BI pipeline on SQL Server: a star-schema warehouse loaded with SSIS, an OLAP cube, then data mining in Python whose results feed back into the warehouse.**

```mermaid
flowchart LR
  S[(Northwind database)] --> E[SSIS<br/>conversion, checks, rejects]
  E --> W[(Warehouse<br/>star schema)]
  W --> C[SSAS cube]
  W --> P[Python<br/>data mining]
  P -- customer segment --> W
```

## Part 1: the warehouse

![Control flow of the SSIS package](images/01_flux_controle_principal.png)

- **Model**: one fact table at the grain "one product in one order", three dimensions (date, product, customer).
- **Loading**: a single SSIS package that can be rerun without creating duplicates.
- **Quality**: every unreadable or unmatched row goes to a reject table with the reason.

| Check | Result |
|---|---|
| Rows read = loaded + rejected | 2,155 = 2,155 + 0 |
| Net amount, source and warehouse | $1,265,793.04 on both sides |
| Orphan keys, duplicates | 0 |
| Two consecutive loads | Identical totals |

## Part 2: the cube and data mining

| Question | Method | Answer |
|---|---|---|
| Who are the best customers? | RFM and K-means (k = 4) | 28 of 89 customers generate 69.8% of sales |
| Which products go together? | Apriori | Maple syrup and Sir Rodney's Scones: lift of 7.09, but on only 8 orders |
| Can freight costs be predicted? | Regression and decision tree | The tree catches 84% of high-freight orders (F1 of 0.795) |

The segment is then written back to `DimClient`, so the cube can analyse sales by segment and category.

![Net sales by category and segment in the cube](images/cube_13a_analyse4_segment.png)

**A modelling choice worth noting.** The discount rate is not stored as an additive measure: two lines discounted by 10% would add up to 20%. It is computed after aggregation (6.55% on average).

## Limitations

- Northwind is a small demo database: 830 orders from 1994 to 1996.
- Segmentation is robust for the extreme profiles and weaker in between (moderate agreement with hierarchical clustering: ARI of 0.565).
- The freight regression is off by $42 on average: useful for budgeting, not for quoting a price. Weight and distance are missing.

## Run it

**The notebooks run as they are**, without SQL Server:

```bash
pip install -r requirements.txt
cd 2_cube_et_fouille/notebooks
jupyter notebook
```

**For the warehouse** (SQL Server 2022, Visual Studio 2022 with the Integration Services extension):

1. Create the `NorthwindSource` and `NorthwindDW` databases, then import Northwind's Categories, Customers, Order Details, Orders and Products tables into the first one.
2. Run `1_entrepot_ssis/SQL/01_creation_tables.sql`.
3. Open `Projet1_SSIS.sln`, set your server in `CM_Source` and `CM_DW`, then run `Principal.dtsx`.
4. Run `02_controles.sql` and `03_analyses.sql`.

**For the cube**, the SSAS solution relies on a reference warehouse supplied in the course (`EntrepotVentesRef`), with the same structure as the one in part 1. Its script is not redistributed here.

Connections use Windows authentication: no password is stored.

## Contents

| Item | Purpose |
|---|---|
| `1_entrepot_ssis/SSIS/`, `1_entrepot_ssis/SQL/` | Loading package, creation, checks and analyses |
| `2_cube_et_fouille/SSAS/`, `2_cube_et_fouille/SQL/` | Cube and segment integration |
| `2_cube_et_fouille/notebooks/` | Segmentation, associations, prediction (with outputs, in French) |
| `rapports/` | Both reports (in French) |

## Context

Individual project, Data Mining and Warehousing course INF5173, Université du Québec en Outaouais, fall 2026.

**Skills:** SQL Server, T-SQL, SSIS, SSAS, dimensional modelling, OLAP, Python, scikit-learn, data quality.

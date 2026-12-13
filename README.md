# Data Warehouse Project

A SQL Server data warehouse built from CRM and ERP CSV files. The project organizes raw source data into **Bronze**, **Silver**, and **Gold** layers, with a star schema in Gold for sales analysis.

## Architecture

The pipeline loads source files into Bronze, cleans and standardizes them in Silver, then exposes business friendly Gold views for reporting and analysis.

![End-to-end warehouse data flow](full_dataflow.drawio.png)

### Project diagrams

| Area | Diagram |
|---|---|
| Database schemas | ![Database schemas](start_schema.drawio.png) |
| Overall warehouse architecture | ![Warehouse architecture](architecture/archiecture_data_warehouse.drawio.png) |
| Bronze layer | ![Bronze layer data flow](scripts/Bronze%20Layer/bronze_layer_dataflow.drawio.png) |
| Silver layer data flow | ![Silver layer data flow](scripts/Silver%20Layer/current_data_flow_silver_layer.png) |
| Silver database exploration | ![Silver database exploration](scripts/Silver%20Layer/data_base_explorting.drawio.png) |
| Full data flow | ![Full data flow](full_dataflow.drawio.png) |

## Data flow

```text
CRM CSVs ─┐
          ├─> Bronze (raw landing) ─> Silver (cleaned and standardized)
ERP CSVs ─┘                              │
                                        └─> Gold views (sales star schema)
```

- **Bronze** stores source-shaped CRM and ERP tables and loads CSVs with SQL Server `BULK INSERT`.
- **Silver** applies cleanup and harmonization, including date conversion, deduplication, descriptive labels, and corrected sales values.
- **Gold** presents a sales fact view and customer and product dimension views for analytics.

## Gold model

The Gold layer is a star schema. Join dimensions to the fact table using their surrogate keys (`customer_key` and `product_key`). The dimensions connect through the fact table.

| View | Grain | Purpose |
|---|---|---|
| `gold.fact_sales` | One sales order record | Quantity, price, sales amount, order and shipping dates |
| `gold.dim_customers` | One customer | Customer identity, gender, marital status, birth date and country |
| `gold.dim_products` | One current product | Product, category, subcategory, cost and product line |

See the [Gold layer data catalog](scripts/Gold%20Layer/data_catalog.md) for columns, joins, business rules, and example analysis queries.

Example: sales by country

```sql
SELECT c.country, SUM(f.sales_amount) AS total_sales
FROM gold.fact_sales AS f
LEFT JOIN gold.dim_customers AS c
    ON f.customer_key = c.customer_key
GROUP BY c.country
ORDER BY total_sales DESC;
```

## Repository layout

```text
data source/
  source_crm/                 CRM input CSV files
  source_erp/                 ERP input CSV files
architecture/                 Warehouse architecture diagram
scripts/
  init_database_schema.sql    Creates the database and layer schemas
  Bronze Layer/               Bronze tables and full-load procedure
  Silver Layer/               Silver tables, transformations and load scripts
  Gold Layer/                 Gold views and data catalog
```

## Requirements

- Microsoft SQL Server with permission to create databases, schemas, tables, and procedures.
- A SQL client such as SQL Server Management Studio or Azure Data Studio.
- Access for the SQL Server service account to read the CSV files used by `BULK INSERT`.

## Setup and load

Run the scripts in SQL Server in this order:

1. Run [`scripts/init_database_schema.sql`](scripts/init_database_schema.sql) to create the `DataWarehouse` database and the `branze`, `silver`, and `gold` schemas.
2. Create the Bronze tables with [`scripts/Bronze Layer/DDL/create_tables.sql`](scripts/Bronze%20Layer/DDL/create_tables.sql), then create the load procedure with [`scripts/Bronze Layer/DDL/full_load_procedure.sql`](scripts/Bronze%20Layer/DDL/full_load_procedure.sql).
3. Create the Silver tables with [`scripts/Silver Layer/DDL/create_tables_silver_layer.sql`](scripts/Silver%20Layer/DDL/create_tables_silver_layer.sql), then create the Silver load procedure with [`scripts/Silver Layer/load_silver_proceduer.sql`](scripts/Silver%20Layer/load_silver_proceduer.sql).
4. Update the CSV paths in `scripts/Bronze Layer/DDL/full_load_procedure.sql` to locations accessible to the SQL Server service account. The current procedure uses paths from the original development machine.
5. Execute `branze.load_branze` to load the CRM and ERP source files into Bronze.
6. Execute `silver.load_silver` to clean and load the Silver tables.
7. Create the Gold views in order: `customer_dim_view_creation.sql`, `product_dim_view_creation.sql`, then `sales_fact_view_creation.sql`.

> **Caution:** `scripts/init_database_schema.sql` drops and recreates `DataWarehouse` if it already exists. Back up anything you need before running it.

## Source data

The repository includes sample CSV inputs under `data source/source_crm/` and `data source/source_erp/`. CRM files provide customer, product, and sales records; ERP files provide customer demographics and location, and product category details.

## Notes

- The schemas and load scripts use the spelling `branze` for the Bronze schema; keep that spelling when running SQL.
- Gold objects are SQL views over Silver tables. The Gold dimension keys are generated with `ROW_NUMBER()`.
- SQL Server syntax is used throughout. The bulk-load procedure currently contains local file paths that must be adjusted for another environment.

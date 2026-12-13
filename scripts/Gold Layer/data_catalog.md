# Data Catalog – Gold Layer

This catalog documents the **Gold layer** of the data warehouse: business-ready tables designed for analysis, reporting and modeling.

The Gold layer follows a **star schema**: one fact table (`fact_sales`) surrounded by two dimension tables (`dim_customers`, `dim_products`).

## Overview

| Table | Type | Grain (one row = ...) | Primary Key | Description |
|-------|------|-----------------------|-------------|-------------|
| `gold.fact_sales` | Fact | One sales order record | `order_number` | Transactional sales data: what was sold, to whom, when, and for how much |
| `gold.dim_customers` | Dimension | One customer | `customer_key` | Customer attributes (name, gender, marital status, country, birthday) |
| `gold.dim_products` | Dimension | One product | `product_key` | Product attributes (name, category, cost, product line) |

## How the Tables Connect

```mermaid
erDiagram
    dim_customers ||--o{ fact_sales : "customer_key"
    dim_products  ||--o{ fact_sales : "product_key"

    dim_customers {
        int customer_key PK
        nvarchar customer_id
        nvarchar country
    }
    dim_products {
        int product_key PK
        nvarchar product_name
        nvarchar category_name
    }
    fact_sales {
        nvarchar order_number PK
        int product_key FK
        int customer_key FK
        int sales_amount
    }
```

| From (Fact) | To (Dimension) | Join Condition | Relationship |
|-------------|----------------|----------------|--------------|
| `fact_sales.customer_key` | `dim_customers.customer_key` | `f.customer_key = c.customer_key` | Many sales → one customer |
| `fact_sales.product_key` | `dim_products.product_key` | `f.product_key = p.product_key` | Many sales → one product |

> The dimensions are **not** joined to each other. They connect only through the fact table.
> Use **surrogate keys** (`*_key`) for joins, not the business IDs (`customer_id`, `product_id`).

### Base Join Query

```sql
SELECT *
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
    ON f.customer_key = c.customer_key
LEFT JOIN gold.dim_products p
    ON f.product_key = p.product_key;
```

---

## 1. `gold.fact_sales`

**Purpose:** Stores sales transactions. Use it for revenue, quantity and order-timing analysis.

| Column | Data Type | Key | Description |
|--------|-----------|-----|-------------|
| `order_number` | NVARCHAR(50) | PK | Unique identifier of the sales order |
| `product_key` | INT | FK → `dim_products.product_key` | Surrogate key of the product sold |
| `customer_key` | INT | FK → `dim_customers.customer_key` | Surrogate key of the customer who bought |
| `quantity` | INT | | Number of units sold in the order |
| `price` | INT | | Unit selling price of the product |
| `sales_amount` | INT | | Total sales value. **Calculated: `quantity * price`** |
| `order_date` | DATE | | Date the order was placed |
| `shipping_date` | DATE | | Date the order was shipped |
| `due_date` | DATE | | Date the payment/delivery is due |

**Business rule:** `sales_amount = quantity * price`

---

## 2. `gold.dim_customers`

**Purpose:** Describes customers. Use it to slice sales by country, gender, marital status or age.

| Column | Data Type | Key | Description |
|--------|-----------|-----|-------------|
| `customer_key` | INT | PK | Surrogate key, used to join to `fact_sales` |
| `customer_id` | INT | | Business/source-system customer ID |
| `customer_number` | NVARCHAR(50) | | Alphanumeric customer reference code |
| `first_name` | NVARCHAR(50) | | Customer first name |
| `last_name` | NVARCHAR(50) | | Customer last name |
| `gender` | NVARCHAR(50) | | Customer gender (e.g. Male, Female, n/a) |
| `materila_status` | NVARCHAR(50) | | Marital status (e.g. Married, Single). *Column name contains a typo, kept as in the table* |
| `birthday` | DATE | | Customer date of birth |
| `country` | NVARCHAR(50) | | Customer country of residence |
| `create_date` | DATE | | Date the customer record was created |

---

## 3. `gold.dim_products`

**Purpose:** Describes products. Use it to analyze sales by category, sub-category or product line.

| Column | Data Type | Key | Description |
|--------|-----------|-----|-------------|
| `product_key` | INT | PK | Surrogate key, used to join to `fact_sales` |
| `product_id` | INT | | Business/source-system product ID |
| `product_number` | NVARCHAR(50) | | Alphanumeric product code |
| `product_name` | NVARCHAR(50) | | Descriptive name of the product |
| `product_cost` | INT | | Cost of the product to the business |
| `product_line` | NVARCHAR(50) | | Product line/series (e.g. Road, Mountain) |
| `category_id` | NVARCHAR(50) | | Identifier of the product category |
| `category_name` | NVARCHAR(50) | | Product category (e.g. Bikes, Components) |
| `sub_category` | NVARCHAR(50) | | More detailed classification within the category |
| `MAINTENANCE` | BIT (bool) | | Whether the product requires maintenance (`1` = yes, `0` = no) |
| `product_start_date` | DATE | | Date the product became available |

---

## Example Analysis Queries

**Total sales by country**
```sql
SELECT c.country, SUM(f.sales_amount) AS total_sales
FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c ON f.customer_key = c.customer_key
GROUP BY c.country
ORDER BY total_sales DESC;
```

**Total sales and units by product category**
```sql
SELECT p.category_name, SUM(f.sales_amount) AS total_sales, SUM(f.quantity) AS total_quantity
FROM gold.fact_sales f
LEFT JOIN gold.dim_products p ON f.product_key = p.product_key
GROUP BY p.category_name
ORDER BY total_sales DESC;
```

**Monthly sales trend**
```sql
SELECT DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1) AS order_month,
       SUM(sales_amount) AS total_sales
FROM gold.fact_sales
GROUP BY DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1)
ORDER BY order_month;
```

## Notes for Users

- Data types above follow SQL Server syntax. Adjust them if your platform differs (e.g. `VARCHAR`, `TIMESTAMP`).
- Always join through the `*_key` surrogate keys.
- Use `LEFT JOIN` from `fact_sales` so no sales rows are lost if a dimension record is missing.

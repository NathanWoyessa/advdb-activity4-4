# Class Activity 4: Transforming Data into Insights
## Retail Analytics Data Warehouse

**Course:** DBAD-4000-BSA – Advanced Database  
**Group:** Fall 2026 Advanced Database – Group 4  
**Repository:** [advdb-activity4-4](https://github.com/NathanWoyessa/advdb-activity4-4)

---

## 1. Project Overview

This project involves designing and implementing a retail analytics data warehouse that integrates sales, inventory, customer, product, store, and supplier data.

The purpose of the warehouse is to consolidate information from multiple operational datasets into a centralized database that supports analytical queries and business intelligence reporting.

The project uses PostgreSQL 18 to store the warehouse, Python to perform ETL (Extract, Transform, Load) operations, and Tableau to create visualizations that help identify business trends and performance insights.

The resulting warehouse supports analysis of:
- Sales and profitability.
- Customer demographics and loyalty tiers.
- Store and regional performance.
- Inventory levels and restocking activity.
- Product and supplier information.

## 2. Technologies and Tools

| Technology | Purpose |
|---|---|
| PostgreSQL 18 | Relational database and data warehouse |
| Python | ETL and data integration |
| Pandas | Data processing and transformation |
| SQLAlchemy | Python-to-PostgreSQL database connection |
| Tableau | Data visualization and dashboards |
| CSV | Source data storage |
| NeonDB | Proposed cloud database deployment |
| GitHub | Source code and project documentation |

## 3. Repository Structure

The repository contains the following project resources:

```text
advdb-activity4-4/
│
├── dashboards/
│   └── Dashboard screenshots
│
├── data/
│   ├── customers.csv
│   ├── inventory.csv
│   ├── products.csv
│   ├── sales.csv
│   ├── stores.csv
│   ├── suppliers.csv
│   └── class activity.twb
│
├── etl/
│   └── load_retail_data.py
│
├── report/
│   └── Technical report PDF
│
├── sql/
│   └── retail_warehouse_schema.sql
│
├── README.md
└── Table relationships.png
```

## 4. Environment Setup and Configuration

### Prerequisites

Install the following software before running the project:

- PostgreSQL 18
- Python 3
- pgAdmin 4 (for database management)
- Tableau Desktop or Tableau Public

### Python Dependencies

Install the required Python packages:

```bash
pip install pandas sqlalchemy psycopg2-binary
```

### Database Configuration

1. Open pgAdmin and connect to your PostgreSQL 18 server.
2. Create a database for the retail warehouse (for example, `retail_warehouse`).
3. Open the SQL script located at:

```text
sql/retail_warehouse_schema.sql
```

4. Execute the script against your newly created database.

The script creates the `retail_dw` schema and all required dimension and fact tables.

**Important:** The schema script contains DROP TABLE statements to recreate the warehouse. Running it again will delete existing warehouse tables and their data.

### Database Connection

The ETL script uses a PostgreSQL connection string supplied through the `DATABASE_URL` environment variable.

For Windows PowerShell:

```powershell
$env:DATABASE_URL="postgresql+psycopg2://USERNAME:PASSWORD@localhost:5432/retail_warehouse"
```

Replace the username and password with your PostgreSQL credentials.

### Running the ETL Process

After configuring the database and connection string, run:

```bash
python etl/load_retail_data.py
```

The script reads the CSV files from the `data/` directory, transforms the source records, and loads the resulting data into the warehouse.

A successful execution displays:

```text
ETL completed successfully.
```

## 5. Data Warehouse Design

The project uses a relational star-schema design within the `retail_dw` PostgreSQL schema.

The warehouse contains seven tables: five dimension tables and two fact tables.

### Dimension Tables

| Table | Description | Primary Key |
|---|---|---|
| dim_date | Calendar information, including days, months, quarters and years | date_key |
| dim_store | Store names, locations, provinces and regions | store_key |
| dim_customer | Customer demographics, loyalty tiers and segments | customer_key |
| dim_product | Product names, categories, brands and costs | product_key |
| dim_supplier | Supplier names and supplier regions | supplier_key |

### Fact Tables

| Table | Description | Primary Key |
|---|---|---|
| fact_sales | Sales transactions, quantities, discounts, revenue, costs and profit | sales_key |
| fact_inventory_snapshot | Inventory quantities, reorder levels, restocking and inventory value | inventory_key |

### Primary and Foreign Keys

Each dimension table has a primary key used to identify individual records.

The fact tables reference their corresponding dimensions through foreign keys.

**fact_sales** references:
- date_key → dim_date
- store_key → dim_store
- customer_key → dim_customer
- product_key → dim_product

**fact_inventory_snapshot** references:
- date_key → dim_date
- store_key → dim_store
- product_key → dim_product
- supplier_key → dim_supplier

Additionally, `dim_product` references `dim_supplier` through `supplier_key`.

The warehouse also includes indexes on frequently queried date, store and product keys to support analytical queries.

The complete implementation is available in:

`sql/retail_warehouse_schema.sql`

## 6. Source Data

The warehouse uses six CSV datasets containing simulated retail business information.

| Dataset | Records | Description |
|---|---:|---|
| Customers | 150 | Customer profiles, age groups, loyalty tiers and segments |
| Products | 8 | Product categories, brands, prices and supplier references |
| Suppliers | 3 | Supplier identification and regional information |
| Stores | 5 | Store names, cities, provinces and regions |
| Sales | 1,800 | Transaction dates, customers, products, quantities and financial values |
| Inventory | 520 | Inventory snapshots, quantities, reorder levels and restocking |

All six source datasets are located in the `data/` directory.

## 7. ETL Process and Transformations

The ETL process is implemented in Python using Pandas and SQLAlchemy.

The script `etl/load_retail_data.py` performs the following operations:

### Extract

- Reads the six CSV files using Pandas.
- Retrieves customer, product, supplier, store, sales and inventory information.

### Transform

- Combines sales and inventory dates to generate the date dimension.
- Creates date keys in YYYYMMDD format.
- Derives day of the week, month number, month name, quarter and year.
- Maps supplier, store, customer and product identifiers to their corresponding warehouse surrogate keys.
- Joins source sales records with the appropriate dimension keys.
- Joins inventory records with store, product and supplier dimension keys.
- Selects the appropriate columns for each warehouse table.

### Load

The script loads the transformed records into PostgreSQL in the following general order:

1. Supplier dimension.
2. Store dimension.
3. Date dimension.
4. Customer dimension.
5. Product dimension.
6. Sales fact table.
7. Inventory snapshot fact table.

Database transactions are managed through SQLAlchemy to help maintain consistency during the loading process.

## 8. Tableau Visualizations and Business Insights

The project includes a Tableau workbook containing analytical visualizations based on the retail warehouse data.

The following visualizations were created:

### 8.1 Profit by Customer Demographics

Examines profitability across customer age groups and loyalty tiers.

This visualization helps identify which customer demographics contribute to business profitability and supports customer segmentation analysis.

![Customer demographics and profit](Customer%20demographics%20by%20profit.png)

### 8.2 Profit and Discounts by Location

Compares profit and discount amounts across the five retail locations.

This visualization helps evaluate differences in store profitability and discount activity across locations.

![Profit and discounts by location](Profit%20and%20discount%20by%20each%20location.png)

### 8.3 Restocking and Inventory by Store

Displays inventory quantities and restocking activity across different stores and snapshot dates.

This visualization helps monitor inventory availability, compare restocking patterns and identify differences in inventory management between locations.

![Restocking and inventory by store](Restocking%20and%20inventory%20by%20location.png)

### Tableau Workbook

The Tableau workbook is included in:

`data/class activity.twb`

It can be opened using Tableau Desktop. Depending on the local environment, the workbook's data connections may need to be reconfigured.

## 9. Cloud Deployment

The proposed cloud deployment environment for this warehouse is NeonDB, a serverless PostgreSQL platform.

The warehouse schema and tables could be hosted on a NeonDB PostgreSQL database, allowing authorized team members to access the data remotely without maintaining a local database server.

The Python ETL scripts could connect to the cloud database using a PostgreSQL connection string supplied through the `DATABASE_URL` environment variable.

This approach would allow the warehouse to be accessed by different applications and team members while centralizing the retail data.

## 10. Security Measures

Several security measures are relevant to protecting the retail data warehouse:

- **User Access Control:** Database permissions and roles should restrict access to authorized users according to their responsibilities.
- **Encryption in Transit:** Database connections should use SSL/TLS encryption to protect information during transmission.
- **Encryption at Rest:** Stored database information should be protected through encryption at the storage level.
- **Backups:** Regular database backups should be maintained to allow recovery following accidental deletion, system failure or data loss.
- **Credential Protection:** Database passwords and connection strings should be stored securely rather than committed to the GitHub repository.

## 11. Academic Integrity and AI Disclosure

ChatGPT (OpenAI) was used exclusively to assist with drafting and organizing the README.md documentation. The information was based on the group's existing project files and technical report.

The database schema, ETL implementation, datasets, Tableau visualizations and business analysis were completed by the group members. AI assistance was limited to README documentation.

## 12. Project Files

The main project resources are available in this repository:

- [SQL Warehouse Schema](sql/retail_warehouse_schema.sql)
- [Python ETL Script](etl/load_retail_data.py)
- [Source Datasets](data/)
- [Tableau Workbook](data/class%20activity.twb)
- [Dashboard Screenshots](dashboards/)
- [Technical Report](report/)

---

**Course:** DBAD-4000-BSA – Advanced Database  
**Institution:** Southern Alberta Institute of Technology (SAIT)  
**Semester:** Fall 2026  
**Group:** 4
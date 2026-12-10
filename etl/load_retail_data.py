"""Load the included CSV data into PostgreSQL 18. Run schema SQL in pgAdmin first."""
import os
from pathlib import Path
import pandas as pd
from sqlalchemy import create_engine

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "data"
DATABASE_URL = os.getenv("DATABASE_URL")
if not DATABASE_URL:
    raise SystemExit("Set DATABASE_URL before running this script.")
engine = create_engine(DATABASE_URL)

customers = pd.read_csv(DATA/"customers.csv")
products = pd.read_csv(DATA/"products.csv")
suppliers = pd.read_csv(DATA/"suppliers.csv")
stores = pd.read_csv(DATA/"stores.csv")
sales = pd.read_csv(DATA/"sales.csv")
inventory = pd.read_csv(DATA/"inventory.csv")

with engine.begin() as conn:
    suppliers.to_sql("dim_supplier", conn, schema="retail_dw", if_exists="append", index=False, method="multi")
    stores.to_sql("dim_store", conn, schema="retail_dw", if_exists="append", index=False, method="multi")

    all_dates = pd.to_datetime(pd.concat([sales.sale_date, inventory.snapshot_date]).unique())
    date_dim = pd.DataFrame({"full_date": all_dates})
    date_dim["date_key"] = date_dim.full_date.dt.strftime("%Y%m%d").astype(int)
    date_dim["day_of_week"] = date_dim.full_date.dt.day_name()
    date_dim["month_number"] = date_dim.full_date.dt.month
    date_dim["month_name"] = date_dim.full_date.dt.month_name()
    date_dim["quarter_number"] = date_dim.full_date.dt.quarter
    date_dim["year_number"] = date_dim.full_date.dt.year
    date_dim["full_date"] = date_dim.full_date.dt.date
    date_dim[["date_key","full_date","day_of_week","month_number","month_name","quarter_number","year_number"]].to_sql(
        "dim_date", conn, schema="retail_dw", if_exists="append", index=False, method="multi")

    customers.to_sql("dim_customer", conn, schema="retail_dw", if_exists="append", index=False, method="multi")
    supplier_map = pd.read_sql("SELECT supplier_key, supplier_id FROM retail_dw.dim_supplier", conn)
    products = products.merge(supplier_map, on="supplier_id", how="left")
    products[["product_id","product_name","category","brand","unit_cost","supplier_key"]].to_sql(
        "dim_product", conn, schema="retail_dw", if_exists="append", index=False, method="multi")

    stores_map = pd.read_sql("SELECT store_key, store_id FROM retail_dw.dim_store", conn)
    customers_map = pd.read_sql("SELECT customer_key, customer_id FROM retail_dw.dim_customer", conn)
    products_map = pd.read_sql("SELECT product_key, product_id FROM retail_dw.dim_product", conn)

    sales["date_key"] = pd.to_datetime(sales.sale_date).dt.strftime("%Y%m%d").astype(int)
    sales = sales.merge(stores_map, on="store_id").merge(customers_map, on="customer_id").merge(products_map, on="product_id")
    sales[["transaction_id","date_key","store_key","customer_key","product_key","quantity","unit_price","discount_amount","total_sales","total_cost","profit"]].to_sql(
        "fact_sales", conn, schema="retail_dw", if_exists="append", index=False, method="multi", chunksize=500)

    inventory["date_key"] = pd.to_datetime(inventory.snapshot_date).dt.strftime("%Y%m%d").astype(int)
    supplier_map = pd.read_sql("SELECT supplier_key, supplier_id FROM retail_dw.dim_supplier", conn)
    inventory = inventory.merge(stores_map, on="store_id").merge(products_map, on="product_id").merge(supplier_map, on="supplier_id")
    inventory[["date_key","store_key","product_key","supplier_key","quantity_on_hand","reorder_level","units_restocked","inventory_value"]].to_sql(
        "fact_inventory_snapshot", conn, schema="retail_dw", if_exists="append", index=False, method="multi", chunksize=500)

print("ETL completed successfully.")

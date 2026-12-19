import pandas as pd
import os

# ==========================================
# OLIST DATASET PROFILING
# Day 42 - 92-Day Data Analysis Challenge
# ==========================================

# 1. Locate the folder containing the datasets
data_folder = os.path.dirname(os.path.abspath(__file__))

print("=" * 60)
print("OLIST BRAZILIAN E-COMMERCE DATASET PROFILING")
print("=" * 60)

print(f"\nDataset folder: {data_folder}")

# 2. Identify all CSV files
csv_files = [
    file for file in os.listdir(data_folder)
    if file.lower().endswith(".csv")
]

print("\nCSV FILES FOUND")
print("-" * 60)

for file in sorted(csv_files):
    print(file)

print(f"\nTotal CSV files found: {len(csv_files)}")

# 3. Check whether all expected datasets are available
expected_files = [
    "olist_customers_dataset.csv",
    "olist_geolocation_dataset.csv",
    "olist_order_items_dataset.csv",
    "olist_order_payments_dataset.csv",
    "olist_order_reviews_dataset.csv",
    "olist_orders_dataset.csv",
    "olist_products_dataset.csv",
    "olist_sellers_dataset.csv",
    "product_category_name_translation.csv"
]

missing_files = [
    file for file in expected_files
    if file not in csv_files
]

if missing_files:
    print("\nWARNING: Some expected datasets were not found:")
    for file in missing_files:
        print(file)
else:
    print("\nSUCCESS: All nine expected datasets were found.")

print("\n" + "=" * 60)
print("INITIAL FILE CHECK COMPLETED")
print("=" * 60)


# 4. Dataset structural profiling

print("\n\nDATASET STRUCTURAL PROFILING")
print("=" * 60)

for file in sorted(csv_files):

    file_path = os.path.join(data_folder, file)

    # Load dataset
    df = pd.read_csv(file_path)

    print(f"\nDATASET: {file}")
    print("-" * 60)

    # Dataset dimensions
    rows, columns = df.shape

    print(f"Number of rows: {rows:,}")
    print(f"Number of columns: {columns}")

    # Column names and data types
    print("\nColumn names and data types:")
    print(df.dtypes)

    # Memory usage
    memory = df.memory_usage(deep=True).sum() / (1024 ** 2)

    print(f"\nMemory usage: {memory:.2f} MB")

    # 5. Missing Values and Duplicate Records Analysis

print("\n\nDATA QUALITY ASSESSMENT")
print("=" * 60)

for file in sorted(csv_files):

    file_path = os.path.join(data_folder, file)
    df = pd.read_csv(file_path)

    print(f"\nDATASET: {file}")
    print("-" * 60)

    # Missing values
    missing_values = df.isnull().sum()
    total_missing = missing_values.sum()

    print("\nMISSING VALUES:")
    if total_missing == 0:
        print("No missing values found.")
    else:
        print(missing_values[missing_values > 0])
        print(f"Total missing values: {total_missing:,}")

    # Duplicate records
    duplicate_count = df.duplicated().sum()

    print("\nDUPLICATE RECORDS:")
    print(f"Total duplicate rows: {duplicate_count:,}")

    print("\n" + "-" * 60)

    # 6. Order Status and Missing Delivery Date Investigation

orders_path = os.path.join(
    data_folder,
    "olist_orders_dataset.csv"
)

orders_df = pd.read_csv(orders_path)

print("\n\nORDER STATUS ANALYSIS")
print("=" * 60)

# Count orders by status
print("\nOrders by Status:")
print(orders_df["order_status"].value_counts(dropna=False))

# Missing timestamps by order status
date_columns = [
    "order_approved_at",
    "order_delivered_carrier_date",
    "order_delivered_customer_date"
]

print("\nMissing Timestamps by Order Status:")
print("-" * 60)

for column in date_columns:

    print(f"\n{column}")

    missing_by_status = (
        orders_df[orders_df[column].isnull()]
        ["order_status"]
        .value_counts(dropna=False)
    )

    print(missing_by_status)

print("\n" + "=" * 60)
print("ORDER STATUS INVESTIGATION COMPLETED")
print("=" * 60)


# 7. Geolocation Duplicate Investigation

geo_path = os.path.join(
    data_folder,
    "olist_geolocation_dataset.csv"
)

geo_df = pd.read_csv(geo_path)

print("\n\nGEOLOCATION DUPLICATE INVESTIGATION")
print("=" * 60)

# Total records
print(f"\nTotal records: {len(geo_df):,}")

# Unique ZIP-code prefixes
unique_prefixes = geo_df[
    "geolocation_zip_code_prefix"
].nunique()

print(f"Unique ZIP-code prefixes: {unique_prefixes:,}")

# ZIP-code prefixes appearing more than once
prefix_counts = geo_df[
    "geolocation_zip_code_prefix"
].value_counts()

repeated_prefixes = prefix_counts[prefix_counts > 1]

print(
    f"ZIP prefixes appearing more than once: "
    f"{len(repeated_prefixes):,}"
)

# Unique geographic coordinate combinations
unique_coordinates = geo_df[
    ["geolocation_lat", "geolocation_lng"]
].drop_duplicates().shape[0]

print(
    f"Unique latitude/longitude combinations: "
    f"{unique_coordinates:,}"
)

# Maximum records for one ZIP prefix
print(
    f"Maximum records for one ZIP prefix: "
    f"{prefix_counts.max():,}"
)

print("\nTop 10 ZIP prefixes by record count:")
print(prefix_counts.head(10))

print("\n" + "=" * 60)
print("GEOLOCATION INVESTIGATION COMPLETED")
print("=" * 60)

# ============================================================
# 8. NUMERICAL DATA PROFILING
# ============================================================

print("\n" + "=" * 60)
print("NUMERICAL DATA PROFILING")
print("=" * 60)

numeric_columns = {
    "olist_order_items_dataset.csv": [
        "price",
        "freight_value"
    ],
    "olist_order_payments_dataset.csv": [
        "payment_value",
        "payment_installments"
    ],
    "olist_order_reviews_dataset.csv": [
        "review_score"
    ],
    "olist_products_dataset.csv": [
        "product_name_lenght",
        "product_description_lenght",
        "product_photos_qty",
        "product_weight_g",
        "product_length_cm",
        "product_height_cm",
        "product_width_cm"
    ]
}

for filename, columns in numeric_columns.items():

    file_path = os.path.join(data_folder, filename)
    df = pd.read_csv(file_path)

    print(f"\nDATASET: {filename}")
    print("-" * 60)

    for column in columns:

        if column not in df.columns:
            continue

        values = pd.to_numeric(df[column], errors="coerce")

        print(f"\nColumn: {column}")
        print(f"Missing values: {values.isna().sum()}")
        print(f"Minimum: {values.min()}")
        print(f"Maximum: {values.max()}")
        print(f"Mean: {values.mean():.2f}")
        print(f"Median: {values.median():.2f}")
        print(f"Negative values: {(values < 0).sum()}")
        print(f"Zero values: {(values == 0).sum()}")

        # ============================================================
# 9. KEY UNIQUENESS AND RELATIONSHIP CHECKS
# ============================================================

print("\n" + "=" * 60)
print("KEY UNIQUENESS AND RELATIONSHIP CHECKS")
print("=" * 60)

def load_dataset(filename):
    return pd.read_csv(os.path.join(data_folder, filename))


# Load required datasets
customers = load_dataset("olist_customers_dataset.csv")
orders = load_dataset("olist_orders_dataset.csv")
order_items = load_dataset("olist_order_items_dataset.csv")
payments = load_dataset("olist_order_payments_dataset.csv")
reviews = load_dataset("olist_order_reviews_dataset.csv")
products = load_dataset("olist_products_dataset.csv")
sellers = load_dataset("olist_sellers_dataset.csv")
categories = load_dataset("product_category_name_translation.csv")


# ------------------------------------------------------------
# A. PRIMARY KEY UNIQUENESS
# ------------------------------------------------------------

print("\nA. PRIMARY KEY UNIQUENESS")
print("-" * 60)

primary_keys = {
    "Customers": (customers, ["customer_id"]),
    "Orders": (orders, ["order_id"]),
    "Products": (products, ["product_id"]),
    "Sellers": (sellers, ["seller_id"]),
    "Category Translation": (
        categories, ["product_category_name"]
    )
}

for name, (df, columns) in primary_keys.items():
    duplicates = df.duplicated(subset=columns).sum()

    print(f"{name}:")
    print(f"  Records: {len(df)}")
    print(f"  Unique key combinations: "
          f"{df[columns].drop_duplicates().shape[0]}")
    print(f"  Duplicate key combinations: {duplicates}")


# ------------------------------------------------------------
# B. COMPOSITE KEY CHECKS
# ------------------------------------------------------------

print("\nB. COMPOSITE KEY CHECKS")
print("-" * 60)

composite_keys = {
    "Order Items": (
        order_items, ["order_id", "order_item_id"]
    ),
    "Payments": (
        payments, ["order_id", "payment_sequential"]
    )
}

for name, (df, columns) in composite_keys.items():
    duplicates = df.duplicated(subset=columns).sum()

    print(f"{name}:")
    print(f"  Duplicate combinations: {duplicates}")


# ------------------------------------------------------------
# C. CUSTOMER IDENTIFIER INVESTIGATION
# ------------------------------------------------------------

print("\nC. CUSTOMER IDENTIFIER INVESTIGATION")
print("-" * 60)

print("Customer ID unique count:",
      customers["customer_id"].nunique())

print("Customer Unique ID unique count:",
      customers["customer_unique_id"].nunique())

print("Repeated Customer Unique IDs:",
      customers["customer_unique_id"].duplicated().sum())


# ------------------------------------------------------------
# D. FOREIGN KEY / REFERENTIAL INTEGRITY CHECKS
# ------------------------------------------------------------

print("\nD. REFERENTIAL INTEGRITY CHECKS")
print("-" * 60)

relationships = [
    ("Orders -> Customers",
     orders, "customer_id", customers, "customer_id"),

    ("Order Items -> Orders",
     order_items, "order_id", orders, "order_id"),

    ("Order Items -> Products",
     order_items, "product_id", products, "product_id"),

    ("Order Items -> Sellers",
     order_items, "seller_id", sellers, "seller_id"),

    ("Payments -> Orders",
     payments, "order_id", orders, "order_id"),

    ("Reviews -> Orders",
     reviews, "order_id", orders, "order_id")
]

for name, child, child_key, parent, parent_key in relationships:

    unmatched = (
        set(child[child_key].dropna())
        - set(parent[parent_key].dropna())
    )

    print(f"{name}:")
    print(f"  Unmatched records: "
          f"{child[child_key].isin(unmatched).sum()}")
    print(f"  Unmatched unique IDs: {len(unmatched)}")


# ------------------------------------------------------------
# E. GEOGRAPHIC AND CATEGORY KEY INVESTIGATION
# ------------------------------------------------------------

print("\nE. GEOGRAPHIC AND CATEGORY KEY INVESTIGATION")
print("-" * 60)

print("Unique customer ZIP prefixes:",
      customers["customer_zip_code_prefix"].nunique())

print("Unique seller ZIP prefixes:",
      sellers["seller_zip_code_prefix"].nunique())

print("Unique geolocation ZIP prefixes:",
      load_dataset("olist_geolocation_dataset.csv")[
          "geolocation_zip_code_prefix"
      ].nunique())

product_categories = set(
    products["product_category_name"].dropna()
)

translated_categories = set(
    categories["product_category_name"].dropna()
)

print("Product categories without translation:",
      len(product_categories - translated_categories))

print("Translation categories not found in products:",
      len(translated_categories - product_categories))


print("\n" + "=" * 60)
print("KEY AND RELATIONSHIP INVESTIGATION COMPLETED")
print("=" * 60)
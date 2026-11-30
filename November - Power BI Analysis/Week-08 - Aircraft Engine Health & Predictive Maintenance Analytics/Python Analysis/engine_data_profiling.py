import pandas as pd
from pathlib import Path

# ==========================================
# 1. PROJECT PATHS
# ==========================================

BASE_DIR = Path(__file__).resolve().parent.parent
DATA_DIR = BASE_DIR / "Source Data"

# ==========================================
# 2. DEFINE COLUMN NAMES
# ==========================================

columns = (
    ["engine_id", "cycle"]
    + [f"setting_{i}" for i in range(1, 4)]
    + [f"sensor_{i}" for i in range(1, 22)]
)

# ==========================================
# 3. LOAD DATASETS
# ==========================================

train_df = pd.read_csv(
    DATA_DIR / "train_FD001.txt",
    sep=r"\s+",
    header=None,
    names=columns
)

test_df = pd.read_csv(
    DATA_DIR / "test_FD001.txt",
    sep=r"\s+",
    header=None,
    names=columns
)

rul_df = pd.read_csv(
    DATA_DIR / "RUL_FD001.txt",
    header=None,
    names=["RUL"]
)

# ==========================================
# 4. DATASET DIMENSIONS
# ==========================================

print("\n" + "=" * 50)
print("DATASET DIMENSIONS")
print("=" * 50)

print("TRAIN DATASET:", train_df.shape)
print("TEST DATASET:", test_df.shape)
print("RUL DATASET:", rul_df.shape)

# ==========================================
# 5. DATA PREVIEW
# ==========================================

print("\n" + "=" * 50)
print("TRAIN DATA PREVIEW")
print("=" * 50)
print(train_df.head())

print("\n" + "=" * 50)
print("TEST DATA PREVIEW")
print("=" * 50)
print(test_df.head())

print("\n" + "=" * 50)
print("RUL DATA PREVIEW")
print("=" * 50)
print(rul_df.head())

# ==========================================
# 6. INITIAL DATA QUALITY CHECKS
# ==========================================

datasets = {
    "TRAIN": train_df,
    "TEST": test_df,
    "RUL": rul_df
}

for name, df in datasets.items():

    print("\n" + "=" * 50)
    print(f"{name} DATA QUALITY CHECK")
    print("=" * 50)

    print("\nMissing Values:")
    print(df.isnull().sum().sum())

    print("\nDuplicate Rows:")
    print(df.duplicated().sum())

    print("\nData Types:")
    print(df.dtypes.value_counts())

# ==========================================
# 7. ENGINE COVERAGE
# ==========================================

print("\n" + "=" * 50)
print("ENGINE COVERAGE")
print("=" * 50)

print("Training Engines:", train_df["engine_id"].nunique())
print("Testing Engines:", test_df["engine_id"].nunique())

# ==========================================
# 8. OPERATING CYCLE ANALYSIS
# ==========================================

print("\n" + "=" * 50)
print("TRAINING ENGINE CYCLE DISTRIBUTION")
print("=" * 50)

train_cycles = train_df.groupby("engine_id")["cycle"].max()

print(train_cycles.describe())

print("\n" + "=" * 50)
print("TESTING ENGINE CYCLE DISTRIBUTION")
print("=" * 50)

test_cycles = test_df.groupby("engine_id")["cycle"].max()

print(test_cycles.describe())

# ==========================================
# 9. REMAINING USEFUL LIFE SUMMARY
# ==========================================

print("\n" + "=" * 50)
print("REMAINING USEFUL LIFE SUMMARY")
print("=" * 50)

print(rul_df["RUL"].describe())

# ==========================================
# 10. COLUMN INFORMATION
# ==========================================

print("\n" + "=" * 50)
print("COLUMN INFORMATION")
print("=" * 50)

print("Total Columns:", len(train_df.columns))

print("\nColumn Names:")
print(train_df.columns.tolist())

print("\n" + "=" * 50)
print("INITIAL DATA PROFILING COMPLETED")
print("=" * 50)
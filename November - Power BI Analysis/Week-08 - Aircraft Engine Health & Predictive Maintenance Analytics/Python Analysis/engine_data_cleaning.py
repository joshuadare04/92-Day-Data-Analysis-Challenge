import pandas as pd
from pathlib import Path


# ==========================================
# 1. PROJECT PATHS
# ==========================================

BASE_DIR = Path(__file__).resolve().parent.parent

DATA_DIR = BASE_DIR / "Source Data"
PROCESSED_DIR = BASE_DIR / "Processed Data"

# Create output folder if it doesn't exist
PROCESSED_DIR.mkdir(parents=True, exist_ok=True)


# ==========================================
# 2. DEFINE COLUMN NAMES
# ==========================================

columns = (
    ["engine_id", "cycle"]
    + [f"setting_{i}" for i in range(1, 4)]
    + [f"sensor_{i}" for i in range(1, 22)]
)

sensor_columns = [f"sensor_{i}" for i in range(1, 22)]


# ==========================================
# 3. LOAD ORIGINAL DATASETS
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

print("=" * 55)
print("AIRCRAFT ENGINE DATA CLEANING")
print("=" * 55)

print("\nORIGINAL DATASETS LOADED SUCCESSFULLY")

print("Training dataset:", train_df.shape)
print("Testing dataset:", test_df.shape)


# ==========================================
# 4. DATA QUALITY CHECKS
# ==========================================

print("\n" + "=" * 55)
print("DATA QUALITY CHECKS")
print("=" * 55)

print("\nTRAINING DATA")
print("Missing values:", train_df.isnull().sum().sum())
print("Duplicate rows:", train_df.duplicated().sum())

print("\nTESTING DATA")
print("Missing values:", test_df.isnull().sum().sum())
print("Duplicate rows:", test_df.duplicated().sum())


# ==========================================
# 5. IDENTIFY CONSTANT SENSORS
# ==========================================

print("\n" + "=" * 55)
print("CONSTANT SENSOR IDENTIFICATION")
print("=" * 55)

# Identify sensors with only one unique value
# using the training dataset

constant_sensors = [
    column
    for column in sensor_columns
    if train_df[column].nunique() == 1
]

print("\nConstant sensors identified:")
print(constant_sensors)

print("\nTotal constant sensors:", len(constant_sensors))


# ==========================================
# 6. CHECK CONSTANT SENSORS IN TEST DATA
# ==========================================

print("\n" + "=" * 55)
print("CONSTANT SENSOR CHECK - TEST DATA")
print("=" * 55)

for sensor in constant_sensors:
    print(
        f"{sensor}: "
        f"{test_df[sensor].nunique()} unique value(s)"
    )


# ==========================================
# 7. REMOVE CONSTANT SENSORS
# ==========================================

print("\n" + "=" * 55)
print("REMOVING CONSTANT SENSORS")
print("=" * 55)

# Preserve original datasets.
# Remove constant sensors only from analytical copies.

train_cleaned = train_df.drop(columns=constant_sensors)

test_cleaned = test_df.drop(columns=constant_sensors)

print("\nSensors removed:", constant_sensors)

print("\nCleaned training dataset:", train_cleaned.shape)
print("Cleaned testing dataset:", test_cleaned.shape)


# ==========================================
# 8. VALIDATE CLEANED DATASETS
# ==========================================

print("\n" + "=" * 55)
print("CLEANED DATA VALIDATION")
print("=" * 55)

print("\nTRAINING DATA")
print("Missing values:", train_cleaned.isnull().sum().sum())
print("Duplicate rows:", train_cleaned.duplicated().sum())

print("\nTESTING DATA")
print("Missing values:", test_cleaned.isnull().sum().sum())
print("Duplicate rows:", test_cleaned.duplicated().sum())

print("\nRemaining constant sensor columns:")

remaining_constant_sensors = [
    column
    for column in sensor_columns
    if column in train_cleaned.columns
    and train_cleaned[column].nunique() == 1
]

print(remaining_constant_sensors)


# ==========================================
# 9. SAVE CLEANED DATASETS
# ==========================================

train_output = PROCESSED_DIR / "train_FD001_cleaned.csv"
test_output = PROCESSED_DIR / "test_FD001_cleaned.csv"

train_cleaned.to_csv(train_output, index=False)
test_cleaned.to_csv(test_output, index=False)

print("\n" + "=" * 55)
print("CLEANING COMPLETED SUCCESSFULLY")
print("=" * 55)

print("\nCleaned datasets saved to:")
print(train_output)
print(test_output)

print("\nOriginal source files remain unchanged.")
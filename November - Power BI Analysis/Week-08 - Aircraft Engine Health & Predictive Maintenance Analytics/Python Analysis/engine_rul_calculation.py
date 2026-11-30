import pandas as pd
from pathlib import Path


# ==========================================
# 1. PROJECT PATHS
# ==========================================

BASE_DIR = Path(__file__).resolve().parent.parent

PROCESSED_DIR = BASE_DIR / "Processed Data"
DATA_DIR = BASE_DIR / "Source Data"

train_path = PROCESSED_DIR / "train_FD001_cleaned.csv"
test_path = PROCESSED_DIR / "test_FD001_cleaned.csv"
rul_path = DATA_DIR / "RUL_FD001.txt"


# ==========================================
# 2. LOAD CLEANED DATASETS
# ==========================================

train_df = pd.read_csv(train_path)
test_df = pd.read_csv(test_path)

# Load supplied RUL values for the test engines
rul_df = pd.read_csv(
    rul_path,
    sep=r"\s+",
    header=None,
    names=["final_rul"]
)

print("=" * 55)
print("AIRCRAFT ENGINE RUL CALCULATION")
print("=" * 55)

print("\nDATASETS LOADED")

print("Training:", train_df.shape)
print("Testing:", test_df.shape)
print("Test RUL values:", rul_df.shape)


# ==========================================
# 3. VALIDATE ENGINE COUNTS
# ==========================================

train_engines = train_df["engine_id"].nunique()
test_engines = test_df["engine_id"].nunique()
rul_values = len(rul_df)

print("\nENGINE COUNT VALIDATION")

print("Training engines:", train_engines)
print("Testing engines:", test_engines)
print("Available test RUL values:", rul_values)

if test_engines != rul_values:
    raise ValueError(
        "The number of test engines does not match "
        "the number of supplied RUL values."
    )


# ==========================================
# 4. CALCULATE TRAINING RUL
# ==========================================

# Find the final operating cycle for each training engine

train_df["max_cycle"] = (
    train_df.groupby("engine_id")["cycle"]
    .transform("max")
)

# RUL = Final operating cycle - Current operating cycle

train_df["rul"] = (
    train_df["max_cycle"] - train_df["cycle"]
)

print("\nTRAINING RUL CALCULATED")

print(train_df[["engine_id", "cycle", "max_cycle", "rul"]].head())


# ==========================================
# 5. PREPARE TEST RUL VALUES
# ==========================================

# Associate each supplied RUL value with its engine ID.
# The supplied file follows engine IDs 1 through 100.

rul_df["engine_id"] = range(1, len(rul_df) + 1)

# Find the last observed cycle for each test engine

test_df["max_observed_cycle"] = (
    test_df.groupby("engine_id")["cycle"]
    .transform("max")
)

# Map the supplied RUL values to their corresponding engines

final_rul_mapping = rul_df.set_index("engine_id")["final_rul"]

test_df["final_rul"] = test_df["engine_id"].map(
    final_rul_mapping
)

# Calculate RUL at every observed test cycle

test_df["rul"] = (
    test_df["final_rul"]
    + test_df["max_observed_cycle"]
    - test_df["cycle"]
)

print("\nTESTING RUL CALCULATED")

print(
    test_df[
        [
            "engine_id",
            "cycle",
            "max_observed_cycle",
            "final_rul",
            "rul"
        ]
    ].head()
)


# ==========================================
# 6. CREATE ADDITIONAL RUL INDICATORS
# ==========================================

# Apply a commonly used 125-cycle RUL cap.
# This creates an alternative modelling target.

train_df["rul_capped_125"] = train_df["rul"].clip(upper=125)

test_df["rul_capped_125"] = test_df["rul"].clip(upper=125)


# Calculate estimated percentage of engine life consumed.

train_df["life_consumed_pct"] = (
    train_df["cycle"] / train_df["max_cycle"]
) * 100

test_df["life_consumed_pct"] = (
    test_df["cycle"]
    / (test_df["max_observed_cycle"] + test_df["final_rul"])
) * 100

print("\nADDITIONAL INDICATORS CREATED")


# ==========================================
# 7. VALIDATE RUL CALCULATIONS
# ==========================================

print("\n" + "=" * 55)
print("RUL VALIDATION")
print("=" * 55)

print("\nTRAINING RUL SUMMARY")

print(train_df["rul"].describe())

print("\nTESTING RUL SUMMARY")

print(test_df["rul"].describe())

# Confirm that training RUL reaches zero
# at the final observation of every engine.

training_final_rul = (
    train_df.groupby("engine_id")["rul"].last()
)

print(
    "\nTraining engines with final RUL equal to zero:",
    (training_final_rul == 0).sum()
)

# Confirm that the calculated test RUL at each
# engine's last observation matches supplied RUL.

test_final_rul = (
    test_df.groupby("engine_id")["rul"].last()
)

test_rul_check = test_final_rul.equals(
    final_rul_mapping.sort_index()
)

print(
    "Testing final RUL matches supplied values:",
    test_rul_check
)

if not test_rul_check:
    raise ValueError("Test RUL validation failed.")

# Check for invalid negative RUL values

print(
    "\nNegative training RUL values:",
    (train_df["rul"] < 0).sum()
)

print(
    "Negative testing RUL values:",
    (test_df["rul"] < 0).sum()
)


# ==========================================
# 8. CREATE ENGINE-LEVEL SUMMARY
# ==========================================

train_summary = (
    train_df.groupby("engine_id")
    .agg(
        total_cycles=("cycle", "max"),
        minimum_rul=("rul", "min"),
        maximum_rul=("rul", "max"),
        average_life_consumed_pct=("life_consumed_pct", "mean")
    )
    .reset_index()
)

test_summary = (
    test_df.groupby("engine_id")
    .agg(
        last_observed_cycle=("cycle", "max"),
        supplied_final_rul=("final_rul", "first"),
        calculated_rul_at_last_cycle=("rul", "last"),
        life_consumed_pct=("life_consumed_pct", "last")
    )
    .reset_index()
)

print("\nENGINE-LEVEL SUMMARIES CREATED")

print("\nTraining engine summary:")
print(train_summary.head())

print("\nTesting engine summary:")
print(test_summary.head())


# ==========================================
# 9. SAVE PREPARED DATASETS
# ==========================================

train_output = PROCESSED_DIR / "train_FD001_with_RUL.csv"
test_output = PROCESSED_DIR / "test_FD001_with_RUL.csv"

train_summary_output = (
    PROCESSED_DIR / "train_engine_summary.csv"
)

test_summary_output = (
    PROCESSED_DIR / "test_engine_summary.csv"
)

train_df.to_csv(train_output, index=False)
test_df.to_csv(test_output, index=False)

train_summary.to_csv(train_summary_output, index=False)
test_summary.to_csv(test_summary_output, index=False)


# ==========================================
# 10. FINAL REPORT
# ==========================================

print("\n" + "=" * 55)
print("RUL CALCULATION COMPLETED SUCCESSFULLY")
print("=" * 55)

print("\nFILES SAVED:")

print(train_output)
print(test_output)
print(train_summary_output)
print(test_summary_output)

print("\nOriginal source datasets remain unchanged.")
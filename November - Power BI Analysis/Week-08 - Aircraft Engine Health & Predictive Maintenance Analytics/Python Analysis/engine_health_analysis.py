import pandas as pd
import numpy as np
from pathlib import Path


# ==========================================
# 1. PROJECT PATHS
# ==========================================

BASE_DIR = Path(__file__).resolve().parent.parent

PROCESSED_DIR = BASE_DIR / "Processed Data"

OUTPUT_DIR = PROCESSED_DIR / "Health Analysis"

OUTPUT_DIR.mkdir(parents=True, exist_ok=True)


# ==========================================
# 2. LOAD PREPARED DATASETS
# ==========================================

train_df = pd.read_csv(
    PROCESSED_DIR / "train_FD001_with_RUL.csv"
)

test_df = pd.read_csv(
    PROCESSED_DIR / "test_FD001_with_RUL.csv"
)

sensor_columns = [
    column for column in train_df.columns
    if column.startswith("sensor_")
]

print("=" * 60)
print("AIRCRAFT ENGINE HEALTH ANALYSIS")
print("=" * 60)

print("\nDATASETS LOADED")

print("Training dataset:", train_df.shape)
print("Testing dataset:", test_df.shape)
print("Number of sensors:", len(sensor_columns))


# ==========================================
# 3. SENSOR RELATIONSHIP WITH RUL
# ==========================================

print("\n" + "=" * 60)
print("SENSOR RELATIONSHIP WITH REMAINING USEFUL LIFE")
print("=" * 60)

sensor_relationships = []

for sensor in sensor_columns:

    pearson_corr = train_df[sensor].corr(
        train_df["rul"],
        method="pearson"
    )

    spearman_corr = train_df[sensor].corr(
        train_df["rul"],
        method="spearman"
    )

    sensor_relationships.append({
        "sensor": sensor,
        "pearson_correlation": pearson_corr,
        "spearman_correlation": spearman_corr,
        "absolute_spearman_correlation": abs(spearman_corr)
    })


sensor_relationships_df = pd.DataFrame(
    sensor_relationships
)

sensor_relationships_df = (
    sensor_relationships_df
    .sort_values(
        "absolute_spearman_correlation",
        ascending=False
    )
    .reset_index(drop=True)
)

sensor_relationships_df["rank"] = (
    sensor_relationships_df.index + 1
)

print("\nTop 10 sensors by absolute Spearman correlation:")

print(
    sensor_relationships_df[
        [
            "sensor",
            "pearson_correlation",
            "spearman_correlation",
            "rank"
        ]
    ].head(10).to_string(index=False)
)


# ==========================================
# 4. SENSOR BEHAVIOUR ACROSS RUL STAGES
# ==========================================

print("\n" + "=" * 60)
print("SENSOR BEHAVIOUR ACROSS ENGINE LIFE STAGES")
print("=" * 60)

# Divide observations into four RUL stages.

rul_bins = [-np.inf, 30, 60, 120, np.inf]

rul_labels = [
    "Critical: 0-30 cycles",
    "Low: 31-60 cycles",
    "Moderate: 61-120 cycles",
    "High: Above 120 cycles"
]

train_df["rul_stage"] = pd.cut(
    train_df["rul"],
    bins=rul_bins,
    labels=rul_labels
)

# Calculate average sensor readings at each RUL stage.

rul_stage_summary = (
    train_df
    .groupby("rul_stage", observed=False)[sensor_columns]
    .agg(["mean", "std", "count"])
)

rul_stage_summary.columns = [
    f"{sensor}_{stat}"
    for sensor, stat in rul_stage_summary.columns
]

rul_stage_summary = rul_stage_summary.reset_index()

print("\nAverage sensor readings by RUL stage:")

for stage in rul_labels:

    stage_data = train_df[
        train_df["rul_stage"] == stage
    ]

    print(
        f"{stage}: {len(stage_data):,} observations"
    )


# ==========================================
# 5. ENGINE-LEVEL SENSOR TREND ANALYSIS
# ==========================================

print("\n" + "=" * 60)
print("ENGINE-LEVEL SENSOR TREND ANALYSIS")
print("=" * 60)

# Calculate the linear trend of each sensor
# against operating cycles for every engine.

engine_trend_records = []

for engine_id, engine_data in train_df.groupby("engine_id"):

    engine_data = engine_data.sort_values("cycle")

    cycles = engine_data["cycle"].to_numpy()

    record = {
        "engine_id": engine_id,
        "total_cycles": len(engine_data)
    }

    for sensor in sensor_columns:

        readings = engine_data[sensor].to_numpy()

        slope = np.polyfit(cycles, readings, 1)[0]

        record[f"{sensor}_slope"] = slope

    engine_trend_records.append(record)


engine_trends_df = pd.DataFrame(engine_trend_records)

print("\nEngine-level sensor trends calculated.")

print("Engines analysed:", len(engine_trends_df))


# Summarise sensor trend behaviour across all engines.

trend_summary_records = []

for sensor in sensor_columns:

    slopes = engine_trends_df[
        f"{sensor}_slope"
    ]

    trend_summary_records.append({

        "sensor": sensor,

        "average_slope": slopes.mean(),

        "median_slope": slopes.median(),

        "standard_deviation": slopes.std(),

        "engines_with_increasing_trend": (
            slopes > 0
        ).sum(),

        "engines_with_decreasing_trend": (
            slopes < 0
        ).sum()

    })


sensor_trend_summary = pd.DataFrame(
    trend_summary_records
)

sensor_trend_summary = (
    sensor_trend_summary
    .sort_values(
        "standard_deviation",
        ascending=False
    )
    .reset_index(drop=True)
)

print("\nTop 10 sensors by variation in engine-level trends:")

print(
    sensor_trend_summary.head(10).to_string(index=False)
)


# ==========================================
# 6. CREATE ENGINE DEGRADATION SUMMARY
# ==========================================

print("\n" + "=" * 60)
print("ENGINE DEGRADATION SUMMARY")
print("=" * 60)

engine_summary = (
    train_df.groupby("engine_id")
    .agg(
        total_cycles=("cycle", "max"),

        average_rul=("rul", "mean"),

        minimum_rul=("rul", "min"),

        maximum_rul=("rul", "max"),

        average_life_consumed_pct=(
            "life_consumed_pct", "mean"
        )
    )
    .reset_index()
)

print("\nEngine degradation summary:")

print(engine_summary.head())


# ==========================================
# 7. PREPARE TEST ENGINE HEALTH SNAPSHOTS
# ==========================================

print("\n" + "=" * 60)
print("TEST ENGINE HEALTH SNAPSHOTS")
print("=" * 60)

# Select the last available observation for each engine.

test_snapshots = (
    test_df
    .sort_values(["engine_id", "cycle"])
    .groupby("engine_id")
    .tail(1)
    .copy()
)

test_snapshots = test_snapshots[
    [
        "engine_id",
        "cycle",
        "final_rul",
        "rul",
        "rul_capped_125",
        "life_consumed_pct"
    ] + sensor_columns
]

# Add an indicative RUL category.

test_snapshots["rul_stage"] = pd.cut(
    test_snapshots["rul"],
    bins=rul_bins,
    labels=rul_labels
)

print("\nTest engine snapshots prepared.")

print("Number of engines:", len(test_snapshots))

print("\nRUL stage distribution:")

print(
    test_snapshots["rul_stage"]
    .value_counts(sort=False)
)


# ==========================================
# 8. SAVE ANALYSIS OUTPUTS
# ==========================================

print("\n" + "=" * 60)
print("SAVING ANALYSIS OUTPUTS")
print("=" * 60)

outputs = {

    "sensor_rul_relationships.csv":
        sensor_relationships_df,

    "sensor_rul_stage_summary.csv":
        rul_stage_summary,

    "engine_sensor_trends.csv":
        engine_trends_df,

    "sensor_trend_summary.csv":
        sensor_trend_summary,

    "engine_degradation_summary.csv":
        engine_summary,

    "test_engine_health_snapshots.csv":
        test_snapshots

}

for filename, dataframe in outputs.items():

    output_path = OUTPUT_DIR / filename

    dataframe.to_csv(
        output_path,
        index=False
    )

    print(f"Saved: {filename}")


# ==========================================
# 9. FINAL VALIDATION
# ==========================================

print("\n" + "=" * 60)
print("FINAL VALIDATION")
print("=" * 60)

print(
    "\nSensor relationship records:",
    len(sensor_relationships_df)
)

print(
    "RUL stage records:",
    len(rul_stage_summary)
)

print(
    "Engine trend records:",
    len(engine_trends_df)
)

print(
    "Sensor trend summary records:",
    len(sensor_trend_summary)
)

print(
    "Training engines analysed:",
    len(engine_summary)
)

print(
    "Testing engine snapshots:",
    len(test_snapshots)
)

print(
    "\nMissing values in sensor relationship analysis:",
    sensor_relationships_df.isnull().sum().sum()
)

print(
    "Missing values in engine trend analysis:",
    engine_trends_df.isnull().sum().sum()
)


print("\n" + "=" * 60)
print("ENGINE HEALTH ANALYSIS COMPLETED SUCCESSFULLY")
print("=" * 60)

print("\nAll analysis files saved in:")
print(OUTPUT_DIR)
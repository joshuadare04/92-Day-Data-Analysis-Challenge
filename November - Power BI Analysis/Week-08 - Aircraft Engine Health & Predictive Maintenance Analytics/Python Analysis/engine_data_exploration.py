import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns
from pathlib import Path

# ==========================================
# 1. PROJECT PATHS
# ==========================================

BASE_DIR = Path(__file__).resolve().parent.parent
DATA_DIR = BASE_DIR / "Source Data"
CHARTS_DIR = Path(__file__).resolve().parent / "Charts"

# Create Charts folder if it does not exist
CHARTS_DIR.mkdir(parents=True, exist_ok=True)

# ==========================================
# 2. DEFINE COLUMN NAMES
# ==========================================

columns = (
    ["engine_id", "cycle"]
    + [f"setting_{i}" for i in range(1, 4)]
    + [f"sensor_{i}" for i in range(1, 22)]
)

# ==========================================
# 3. LOAD TRAINING DATA
# ==========================================

train_df = pd.read_csv(
    DATA_DIR / "train_FD001.txt",
    sep=r"\s+",
    header=None,
    names=columns
)

# Identify sensor columns
sensor_columns = [f"sensor_{i}" for i in range(1, 22)]

# ==========================================
# 4. ENGINE OPERATING LIFE DISTRIBUTION
# ==========================================

engine_life = train_df.groupby("engine_id")["cycle"].max()

print("\nENGINE OPERATING LIFE DISTRIBUTION")
print(engine_life.describe())

plt.figure(figsize=(10, 5))

plt.hist(
    engine_life,
    bins=15,
    edgecolor="black"
)

plt.title("Distribution of Engine Operating Life")
plt.xlabel("Operating Cycles Before Failure")
plt.ylabel("Number of Engines")
plt.tight_layout()

plt.savefig(
    CHARTS_DIR / "engine_operating_life_distribution.png",
    dpi=300
)

plt.close()

# ==========================================
# 5. SENSOR VARIATION ANALYSIS
# ==========================================

sensor_summary = train_df[sensor_columns].describe().T

sensor_summary["variance"] = train_df[sensor_columns].var()
sensor_summary["unique_values"] = train_df[sensor_columns].nunique()

print("\nSENSOR SUMMARY")
print(sensor_summary)

# Save sensor summary
sensor_summary.to_csv(
    CHARTS_DIR / "sensor_summary.csv"
)

# Identify constant sensors
constant_sensors = [
    sensor for sensor in sensor_columns
    if train_df[sensor].nunique() == 1
]

print("\nCONSTANT SENSORS")
print(constant_sensors)

# ==========================================
# 6. SENSOR CORRELATION ANALYSIS
# ==========================================

correlation_matrix = train_df[sensor_columns].corr()

print("\nSENSOR CORRELATION MATRIX")
print(correlation_matrix.round(2))

# Save correlation matrix
correlation_matrix.to_csv(
    CHARTS_DIR / "sensor_correlation_matrix.csv"
)

plt.figure(figsize=(16, 12))

sns.heatmap(
    correlation_matrix,
    cmap="coolwarm",
    center=0
)

plt.title("Correlation Between Engine Sensors")
plt.tight_layout()

plt.savefig(
    CHARTS_DIR / "sensor_correlation_heatmap.png",
    dpi=300
)

plt.close()

# ==========================================
# 7. SENSOR BEHAVIOUR ACROSS ENGINE CYCLES
# ==========================================

selected_sensors = [
    "sensor_2",
    "sensor_3",
    "sensor_4",
    "sensor_7",
    "sensor_11",
    "sensor_12",
    "sensor_15",
    "sensor_21"
]

# Calculate average sensor readings per operating cycle
cycle_sensor_trends = train_df.groupby("cycle")[selected_sensors].mean()

print("\nAVERAGE SENSOR READINGS BY CYCLE")
print(cycle_sensor_trends.head(10))

# Save cycle sensor trends
cycle_sensor_trends.to_csv(
    CHARTS_DIR / "average_sensor_readings_by_cycle.csv"
)

# Plot and save individual sensor trends
for sensor in selected_sensors:

    plt.figure(figsize=(10, 5))

    plt.plot(
        cycle_sensor_trends.index,
        cycle_sensor_trends[sensor]
    )

    plt.title(f"{sensor} Behaviour Across Operating Cycles")
    plt.xlabel("Operating Cycle")
    plt.ylabel("Average Sensor Reading")

    plt.tight_layout()

    plt.savefig(
        CHARTS_DIR / f"{sensor}_trend.png",
        dpi=300
    )

    plt.close()

# ==========================================
# 8. COMPLETION
# ==========================================

print("\n" + "=" * 50)
print("ENGINE DATA EXPLORATION COMPLETED")
print("=" * 50)

print(f"\nAll charts and analysis files saved to:")
print(CHARTS_DIR)
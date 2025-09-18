import time
import random
from datetime import datetime
from pymongo import MongoClient

# ================== CONFIG ==================
INTERVAL_SEC = 5                   # Sensor update every 5 seconds
WARMUP_MINUTES = 30                # First 30' only small jitter
PH_MIN, PH_MAX = 1.0, 14.0         # pH bounds

# Noise (random jitter) settings
NOISE_STD_WARMUP = 0.03            # very small noise during first 30 minutes
NOISE_STD_NORMAL = 0.05            # small noise after 30 minutes

# Drift settings after warmup
DRIFT_PER_HOUR = 0.5               # drift step per hour
CLAMP_AT_BOUNDS = True             # keep values inside [1–14]

# Mongo settings
SAVE_TO_MONGO = True
MONGO_URI = "mongodb+srv://lp177529:12345678chin@agriducloi.lg253n8.mongodb.net/?retryWrites=true&w=majority"
MONGO_DB = "testdb"
MONGO_COLLECTION = "sensor_ph"

# ============================================

try:
    if SAVE_TO_MONGO:
        mongo_client = MongoClient(MONGO_URI)
        mongo_db = mongo_client[MONGO_DB]
        mongo_col = mongo_db[MONGO_COLLECTION]
        print(f"✅ Connected to MongoDB. Writing to {MONGO_DB}.{MONGO_COLLECTION}")
    else:
        mongo_client = None
        mongo_col = None
except Exception as e:
    print("⚠️ Mongo connection failed:", e)
    mongo_client = None
    mongo_col = None


def clamp(x, lo, hi):
    if not CLAMP_AT_BOUNDS:
        return x
    return max(lo, min(hi, x))


def simulate_ph():
    # Step 1: Initial pH random in full range [1–14]
    current_ph = random.uniform(PH_MIN, PH_MAX)
    start_time = datetime.now()
    last_tick = start_time

    # Decide drift direction after warmup
    if current_ph < 5:
        drift_sign = -1   # decrease
    elif current_ph > 5:
        drift_sign = +1   # increase
    else:
        drift_sign = 0    # stable

    print("▶️  Starting pH simulation...")
    print(f"   Initial pH: {current_ph:.2f}")
    print(f"   Interval: {INTERVAL_SEC}s, Warmup: {WARMUP_MINUTES} minutes, Drift after warmup: {drift_sign * DRIFT_PER_HOUR}/hour")

    while True:
        now = datetime.now()
        elapsed = (now - start_time).total_seconds()

        # Noise level
        if elapsed < WARMUP_MINUTES * 60:
            noise_std = NOISE_STD_WARMUP
            drift_per_sec = 0.0
        else:
            noise_std = NOISE_STD_NORMAL
            drift_per_sec = drift_sign * (DRIFT_PER_HOUR / 3600.0)

        # Time since last tick
        dt = (now - last_tick).total_seconds()
        last_tick = now

        # Apply drift + noise
        jitter = random.gauss(0.0, noise_std)
        proposed = current_ph + drift_per_sec * dt + jitter

        # Clamp inside [1–14]
        current_ph = clamp(proposed, PH_MIN, PH_MAX)

        # Emit reading
        reading = {
            "timestamp": now.isoformat(),
            "ph": round(current_ph, 3),
            "meta": {
                "interval_sec": INTERVAL_SEC,
                "warmup_minutes": WARMUP_MINUTES,
                "drift_per_hour": DRIFT_PER_HOUR,
                "drift_direction": "down" if drift_sign < 0 else "up" if drift_sign > 0 else "stable"
            }
        }

        print(f"{reading['timestamp']} | pH={reading['ph']}")

        # Write to Mongo if enabled
        if mongo_col is not None:
            try:
                mongo_col.insert_one(reading)
            except Exception as e:
                print("⚠️ Mongo write failed:", e)

        time.sleep(INTERVAL_SEC)


if __name__ == "__main__":
    simulate_ph()

"""
================================================================
 ProSem — Stage 2: Gymnasium Simulation Environment
 Air Traffic Slot Allocation — RL Environment
================================================================
 Goal:
   Build a custom Gymnasium environment that simulates an airport
   slot allocation system. Airlines request departure/arrival
   slots; the RL agent decides how to allocate limited capacity.

 State space:
   - Current slot occupancy per zone (normalised)
   - Time features (day, month, is_peak_season)
   - Pending request queue (demand oracle forecasts)
   - Remaining capacity

 Action space:
   Discrete: for each pending request → APPROVE (1) or REJECT (0)
   (MultiDiscrete over the request queue)

 Reward:
   + throughput:   approved flights / total capacity
   - conflict:     penalty when zone capacity is exceeded
   - fairness:     Gini coefficient over airline allocations

 Outputs:
   slot_env.py   ← importable env class used in Stage 3
================================================================
"""

import numpy as np
import pandas as pd
import joblib
import gymnasium as gym
from gymnasium import spaces
from typing import Optional, Tuple, Dict, Any

# ── Load demand oracle from Stage 1 ──────────────────────────────────────────
# (import avoids circular dependency when used as a module)
try:
    from stage1_eda_demand_model import DemandOracle, FEATURES
    _ORACLE_AVAILABLE = True
except ImportError:
    _ORACLE_AVAILABLE = False


# ══════════════════════════════════════════════════════════════════════════════
# CONSTANTS
# ══════════════════════════════════════════════════════════════════════════════

ZONES = ["Spain", "Europe", "Asia", "Africa", "Americas"]

# Maximum number of flights that can depart from the airport per zone per day.
# Loosely based on Barcelona-El Prat capacity ratios from FlightRadar data.
ZONE_CAPACITY = {
    "Spain":    200,
    "Europe":   180,
    "Asia":      30,
    "Africa":    20,
    "Americas":  25,
}

# Airlines present in the dataset (used to track fairness)
AIRLINES = [
    "Vueling Airlines", "Ryanair", "Iberia Airlines", "easyJet Europe",
    "Lufthansa", "Air Europa", "Wizz Air", "easyJet UK", "British Airways",
    "Air France", "Malta Air", "KLM", "TAP  Portugal", "Transavia Holland",
    "Eurowings", "Swiss International Air Lines", "Turkish  Airlines",
    "Emirates Airlines", "Air Nostrum", "American Airlines",
    "Norwegian Air Sweden", "Buzz (Ryanair)", "Wizz Air Malta",
    "Volotea", "Gestión Aérea Ejecutiva",
]

# Queue size: number of simultaneous slot requests the agent sees each step
QUEUE_SIZE = 10

# Reward weights
W_THROUGHPUT = 1.0
W_CONFLICT   = 2.0   # penalty multiplier for over-capacity
W_FAIRNESS   = 0.5   # penalty for unequal airline treatment


# ══════════════════════════════════════════════════════════════════════════════
# HELPER: slot request generator
# ══════════════════════════════════════════════════════════════════════════════

class SlotRequestGenerator:
    """
    Generates a batch of slot requests for a given simulation date.
    When the DemandOracle is available it samples from XGBoost predictions;
    otherwise falls back to historical statistics.
    """

    def __init__(self,
                 historical_path: Optional[str] = None,
                 oracle: Optional[Any] = None):
        self.oracle = oracle
        self.stats: Dict[Tuple[str, str], Dict] = {}

        if historical_path:
            self._fit_stats(historical_path)

    def _fit_stats(self, path: str):
        df = pd.read_csv(path)
        df.columns = ["date", "airline_code", "airline",
                      "zone_code", "zone", "flights"]
        zone_map = {
            "Espanya": "Spain", "Europa": "Europe",
            "Àsia": "Asia", "Àfrica": "Africa", "Amèrica": "Americas",
        }
        df["zone"] = df["zone"].map(zone_map).fillna(df["zone"])
        df["date"] = pd.to_datetime(df["date"])

        for (airline, zone), grp in df.groupby(["airline", "zone"]):
            self.stats[(airline, zone)] = {
                "mean": grp["flights"].mean(),
                "std":  max(grp["flights"].std(), 1.0),
            }

    def sample_queue(self,
                     date: pd.Timestamp,
                     queue_size: int = QUEUE_SIZE,
                     rng: np.random.Generator = None) -> pd.DataFrame:
        """
        Returns a DataFrame of `queue_size` slot requests with columns:
            airline | zone | requested_flights | priority
        """
        if rng is None:
            rng = np.random.default_rng()

        requests = []
        pairs = [(a, z) for a in AIRLINES for z in ZONES]
        chosen = rng.choice(len(pairs), size=queue_size, replace=False)

        for idx in chosen:
            airline, zone = pairs[idx]

            # Demand estimate
            if self.oracle is not None:
                try:
                    demand = self.oracle.predict(airline, zone, date)
                except Exception:
                    demand = self._fallback_demand(airline, zone, rng)
            else:
                demand = self._fallback_demand(airline, zone, rng)

            # Add random noise ±10 % to simulate request variability
            noise    = rng.uniform(0.9, 1.1)
            req_size = max(1, int(demand * noise))

            requests.append({
                "airline":            airline,
                "zone":               zone,
                "requested_flights":  req_size,
                "priority":           rng.uniform(0, 1),   # business priority
            })

        return pd.DataFrame(requests)

    def _fallback_demand(self, airline: str, zone: str,
                         rng: np.random.Generator) -> float:
        key = (airline, zone)
        if key in self.stats:
            mu, sigma = self.stats[key]["mean"], self.stats[key]["std"]
            return max(1.0, rng.normal(mu, sigma))
        return rng.uniform(5, 30)


# ══════════════════════════════════════════════════════════════════════════════
# GYMNASIUM ENVIRONMENT
# ══════════════════════════════════════════════════════════════════════════════

class AirportSlotEnv(gym.Env):
    """
    Custom Gymnasium environment: Airport Slot Allocation.

    The agent operates one simulation *day* per episode.
    At each step it receives a queue of QUEUE_SIZE slot requests
    and must decide which to approve (1) or reject (0).

    Episode ends when either:
      - all days in the simulation window are processed, or
      - a hard capacity violation threshold is breached.

    Observation vector (flat, normalised to [0, 1]):
      [zone_occupancy × 5 | time_features × 4 | request_features × QUEUE_SIZE×3]
      Total length: 5 + 4 + QUEUE_SIZE*3 = 39
    """

    metadata = {"render_modes": ["human", "rgb_array"]}

    def __init__(self,
                 historical_path: str = "2023_TransitAeri_FlightRadar_Ppal_Comp_Zona.csv",
                 oracle: Optional[Any] = None,
                 start_date: str = "2023-01-01",
                 end_date:   str = "2023-12-31",
                 render_mode: Optional[str] = None):

        super().__init__()
        self.render_mode = render_mode

        # Simulation dates
        self.all_dates = pd.date_range(start_date, end_date, freq="D")
        self._date_idx = 0

        # Request generator
        self.request_gen = SlotRequestGenerator(
            historical_path=historical_path,
            oracle=oracle,
        )

        # RNG
        self.rng = np.random.default_rng(seed=42)

        # ── Spaces ────────────────────────────────────────────────────────────
        # Action: binary decision for each queued request
        self.action_space = spaces.MultiBinary(QUEUE_SIZE)

        # Observation: zone occupancies + time + request features
        obs_size = len(ZONES) + 4 + QUEUE_SIZE * 3
        self.observation_space = spaces.Box(
            low=0.0, high=1.0,
            shape=(obs_size,),
            dtype=np.float32,
        )

        # ── Internal state ────────────────────────────────────────────────────
        self._zone_occupancy:    Dict[str, int] = {}
        self._airline_approved:  Dict[str, int] = {}
        self._current_queue:     Optional[pd.DataFrame] = None
        self._episode_stats:     Dict[str, list] = {}

    # ── Reset ─────────────────────────────────────────────────────────────────

    def reset(self, *, seed: Optional[int] = None,
              options: Optional[dict] = None) -> Tuple[np.ndarray, dict]:
        super().reset(seed=seed)
        if seed is not None:
            self.rng = np.random.default_rng(seed)

        self._date_idx        = 0
        self._zone_occupancy  = {z: 0 for z in ZONES}
        self._airline_approved = {a: 0 for a in AIRLINES}
        self._episode_stats   = {
            "throughput":  [],
            "conflicts":   [],
            "fairness":    [],
            "total_reward": [],
        }

        obs, info = self._next_step_setup()
        return obs, info

    # ── Step ──────────────────────────────────────────────────────────────────

    def step(self, action: np.ndarray) -> Tuple[np.ndarray, float, bool, bool, dict]:
        """
        action: binary array of length QUEUE_SIZE
                1 = approve the slot request, 0 = reject
        """
        assert self._current_queue is not None, "Call reset() before step()"
        action = np.asarray(action, dtype=int)

        queue = self._current_queue
        n     = min(len(queue), QUEUE_SIZE)

        approved_flights = 0
        conflicts        = 0

        for i in range(n):
            if action[i] == 1:
                row    = queue.iloc[i]
                zone   = row["zone"]
                req    = int(row["requested_flights"])
                cap    = ZONE_CAPACITY[zone]
                after  = self._zone_occupancy[zone] + req

                if after <= cap:
                    # Approve
                    self._zone_occupancy[zone] += req
                    self._airline_approved[row["airline"]] = (
                        self._airline_approved.get(row["airline"], 0) + req
                    )
                    approved_flights += req
                else:
                    # Conflict: over-capacity
                    conflicts += req - (cap - self._zone_occupancy[zone])
                    self._zone_occupancy[zone] = cap  # cap it

        # ── Reward ────────────────────────────────────────────────────────────
        total_capacity   = sum(ZONE_CAPACITY.values())
        throughput_rate  = approved_flights / max(total_capacity, 1)
        conflict_penalty = conflicts / max(total_capacity, 1)
        fairness_penalty = self._gini_coefficient(
            list(self._airline_approved.values()))

        reward = (
            W_THROUGHPUT * throughput_rate
            - W_CONFLICT  * conflict_penalty
            - W_FAIRNESS  * fairness_penalty
        )

        self._episode_stats["throughput"].append(throughput_rate)
        self._episode_stats["conflicts"].append(conflict_penalty)
        self._episode_stats["fairness"].append(fairness_penalty)
        self._episode_stats["total_reward"].append(reward)

        # ── Advance to next day ───────────────────────────────────────────────
        self._date_idx += 1
        terminated = self._date_idx >= len(self.all_dates)
        truncated  = False

        if not terminated:
            obs, info = self._next_step_setup()
        else:
            obs  = np.zeros(self.observation_space.shape, dtype=np.float32)
            info = self._episode_summary()

        info.update({
            "approved_flights": approved_flights,
            "conflicts":        conflicts,
            "throughput":       throughput_rate,
            "fairness_penalty": fairness_penalty,
        })

        if self.render_mode == "human":
            self.render()

        return obs, float(reward), terminated, truncated, info

    # ── Observation builder ───────────────────────────────────────────────────

    def _next_step_setup(self) -> Tuple[np.ndarray, dict]:
        date  = self.all_dates[self._date_idx]
        queue = self.request_gen.sample_queue(date, QUEUE_SIZE, self.rng)
        self._current_queue = queue

        # Zone occupancy (normalised)
        occ_vec = np.array([
            self._zone_occupancy[z] / ZONE_CAPACITY[z]
            for z in ZONES
        ], dtype=np.float32)

        # Time features (normalised)
        time_vec = np.array([
            date.dayofweek / 6,
            (date.month - 1) / 11,
            date.isocalendar()[1] / 52,
            float(date.month in [7, 8] or
                  (date.month == 12 and date.day >= 22) or
                  (date.month == 1  and date.day <= 6)),
        ], dtype=np.float32)

        # Request features: (normalised_demand, priority, zone_fill_ratio)
        req_feats = []
        for i in range(QUEUE_SIZE):
            if i < len(queue):
                row    = queue.iloc[i]
                zone   = row["zone"]
                demand = row["requested_flights"] / ZONE_CAPACITY[zone]
                prio   = float(row["priority"])
                fill   = self._zone_occupancy[zone] / ZONE_CAPACITY[zone]
            else:
                demand, prio, fill = 0.0, 0.0, 0.0
            req_feats.extend([demand, prio, fill])

        req_vec = np.clip(np.array(req_feats, dtype=np.float32), 0, 1)
        obs     = np.concatenate([occ_vec, time_vec, req_vec])

        info = {"date": date.isoformat(), "queue_size": len(queue)}
        return obs, info

    # ── Utilities ─────────────────────────────────────────────────────────────

    @staticmethod
    def _gini_coefficient(values: list) -> float:
        """
        Gini coefficient ∈ [0, 1].
        0 = perfect equality (all airlines approved same amount).
        1 = maximum inequality.
        """
        arr = np.array(values, dtype=float)
        if arr.sum() == 0:
            return 0.0
        arr   = np.sort(arr)
        n     = len(arr)
        index = np.arange(1, n + 1)
        return float((2 * (index * arr).sum()) / (n * arr.sum()) - (n + 1) / n)

    def _episode_summary(self) -> dict:
        stats = self._episode_stats
        return {
            "episode_mean_throughput": np.mean(stats["throughput"]),
            "episode_mean_conflict":   np.mean(stats["conflicts"]),
            "episode_mean_fairness":   np.mean(stats["fairness"]),
            "episode_total_reward":    np.sum(stats["total_reward"]),
        }

    # ── Render ────────────────────────────────────────────────────────────────

    def render(self):
        date = self.all_dates[self._date_idx - 1]
        print(f"  [{date.date()}]  Zone occupancy:")
        for z in ZONES:
            cap  = ZONE_CAPACITY[z]
            occ  = self._zone_occupancy[z]
            bar  = "█" * int(occ / cap * 20) + "░" * (20 - int(occ / cap * 20))
            print(f"    {z:<10} {bar}  {occ:>4}/{cap}")


# ══════════════════════════════════════════════════════════════════════════════
# QUICK SANITY CHECK
# ══════════════════════════════════════════════════════════════════════════════

if __name__ == "__main__":
    print("=" * 58)
    print("  STAGE 2 — GYMNASIUM ENVIRONMENT SANITY CHECK")
    print("=" * 58)

    DATA = "2023_TransitAeri_FlightRadar_Ppal_Comp_Zona.csv"

    # Optionally load oracle from Stage 1
    oracle = None
    try:
        oracle = DemandOracle.load()
        print("[ENV]  DemandOracle loaded from Stage 1 artefacts.")
    except Exception as e:
        print(f"[ENV]  DemandOracle not found ({e}). Using fallback statistics.")

    env = AirportSlotEnv(
        historical_path=DATA,
        oracle=oracle,
        start_date="2023-01-01",
        end_date="2023-01-31",   # 1 month for quick check
        render_mode="human",
    )

    obs, info = env.reset(seed=0)
    print(f"\n[ENV]  Observation shape : {obs.shape}")
    print(f"[ENV]  Action space      : {env.action_space}")
    print(f"[ENV]  First date        : {info['date']}")
    print(f"[ENV]  Queue size        : {info['queue_size']}")

    total_reward = 0.0
    steps = 0

    while True:
        action = env.action_space.sample()          # random baseline
        obs, reward, terminated, truncated, info = env.step(action)
        total_reward += reward
        steps += 1

        if terminated or truncated:
            break

    print(f"\n[DONE]  Steps:          {steps}")
    print(f"        Total reward:   {total_reward:.4f}")
    print(f"        Mean throughput:{info.get('episode_mean_throughput', 0):.4f}")
    print(f"        Mean conflict:  {info.get('episode_mean_conflict', 0):.4f}")
    print(f"        Mean fairness ↓:{info.get('episode_mean_fairness', 0):.4f}")
    print("\n[DONE]  Stage 2 environment ready for Stage 3 (PPO training).")

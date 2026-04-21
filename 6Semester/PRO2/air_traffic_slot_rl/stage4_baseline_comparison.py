"""
================================================================
 ProSem — Stage 4: Baseline Comparison
 PPO Agent vs FCFS vs Random vs Greedy Heuristic
================================================================
 Goal:
   Evaluate the trained PPO agent against three classic
   slot-allocation baselines used in industry and literature.

 Baselines:
   1. FCFS (First Come, First Served) — current industry standard
      Approve requests in arrival order until capacity is reached.

   2. Random — stochastic lower bound
      Approve each request with probability 0.5 independently.

   3. Greedy — throughput-maximising heuristic
      Always approve if the zone is not yet at capacity,
      prioritising requests with the highest priority score.

 Metrics (per episode, averaged over N_EVAL runs):
   - Throughput rate   : approved_flights / total_capacity
   - Conflict rate     : over-capacity violations / total_capacity
   - Fairness (Gini ↓) : Gini coefficient of airline allocations
   - Total reward      : composite RL reward

 Outputs:
   comparison_results.csv
   comparison_bar_chart.png
   comparison_radar_chart.png
================================================================
"""

import warnings
warnings.filterwarnings("ignore")

import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
from stable_baselines3 import PPO
from stable_baselines3.common.vec_env import DummyVecEnv, VecNormalize

from stage2_gymnasium_env import (
    AirportSlotEnv, ZONE_CAPACITY, ZONES, AIRLINES,
    QUEUE_SIZE, W_THROUGHPUT, W_CONFLICT, W_FAIRNESS,
)

try:
    from stage1_eda_demand_model import DemandOracle
    ORACLE = DemandOracle.load()
except Exception:
    ORACLE = None

DATA        = "2023_TransitAeri_FlightRadar_Ppal_Comp_Zona.csv"
N_EVAL_RUNS = 10      # number of full-year episodes per policy
EVAL_START  = "2023-01-01"
EVAL_END    = "2023-12-31"
PALETTE     = ["#1D9E75", "#3B8BD4", "#D85A30", "#BA7517"]


# ══════════════════════════════════════════════════════════════════════════════
# BASELINE POLICIES
# ══════════════════════════════════════════════════════════════════════════════

class FCFSPolicy:
    """
    First Come, First Served.
    Approve requests in queue order until zone capacity is reached.
    """
    name = "FCFS"

    def predict(self, obs: np.ndarray, env: AirportSlotEnv) -> np.ndarray:
        queue  = env._current_queue
        action = np.zeros(QUEUE_SIZE, dtype=int)
        if queue is None:
            return action

        tmp_occ = dict(env._zone_occupancy)
        for i in range(min(len(queue), QUEUE_SIZE)):
            row = queue.iloc[i]
            z   = row["zone"]
            req = int(row["requested_flights"])
            if tmp_occ.get(z, 0) + req <= ZONE_CAPACITY[z]:
                action[i]   = 1
                tmp_occ[z] += req
        return action


class RandomPolicy:
    """Approve each request independently with p=0.5."""
    name = "Random"

    def __init__(self, seed: int = 0):
        self.rng = np.random.default_rng(seed)

    def predict(self, obs: np.ndarray, env: AirportSlotEnv) -> np.ndarray:
        return self.rng.integers(0, 2, size=QUEUE_SIZE).astype(int)


class GreedyPolicy:
    """
    Greedy heuristic: approve highest-priority requests first,
    subject to zone capacity constraints.
    """
    name = "Greedy"

    def predict(self, obs: np.ndarray, env: AirportSlotEnv) -> np.ndarray:
        queue  = env._current_queue
        action = np.zeros(QUEUE_SIZE, dtype=int)
        if queue is None:
            return action

        # Sort by priority descending, remember original indices
        order    = queue["priority"].argsort()[::-1].values
        tmp_occ  = dict(env._zone_occupancy)

        for orig_i in order:
            if orig_i >= QUEUE_SIZE:
                continue
            row = queue.iloc[orig_i]
            z   = row["zone"]
            req = int(row["requested_flights"])
            if tmp_occ.get(z, 0) + req <= ZONE_CAPACITY[z]:
                action[orig_i] = 1
                tmp_occ[z] += req
        return action


# ══════════════════════════════════════════════════════════════════════════════
# EVALUATION RUNNER
# ══════════════════════════════════════════════════════════════════════════════

def _gini(values):
    arr = np.array(values, dtype=float)
    if arr.sum() == 0:
        return 0.0
    arr = np.sort(arr)
    n   = len(arr)
    idx = np.arange(1, n + 1)
    return float((2 * (idx * arr).sum()) / (n * arr.sum()) - (n + 1) / n)


def evaluate_policy(policy, n_runs: int = N_EVAL_RUNS,
                    use_ppo: bool = False,
                    ppo_model=None,
                    vec_norm_path: str = None) -> dict:
    """
    Runs `n_runs` full-year episodes and returns averaged metrics.
    """
    throughputs, conflicts, fairnesses, rewards = [], [], [], []

    for run in range(n_runs):
        env = AirportSlotEnv(
            historical_path=DATA,
            oracle=ORACLE,
            start_date=EVAL_START,
            end_date=EVAL_END,
        )
        obs, _ = env.reset(seed=run)

        ep_throughput = []
        ep_conflict   = []
        ep_fairness   = []
        ep_reward     = []

        while True:
            if use_ppo and ppo_model is not None:
                # PPO expects a vectorised obs
                action, _ = ppo_model.predict(obs, deterministic=True)
            else:
                action = policy.predict(obs, env)

            obs, reward, terminated, truncated, info = env.step(action)

            ep_throughput.append(info.get("throughput",       0))
            ep_conflict.append(  info.get("conflicts",        0))
            ep_fairness.append(  info.get("fairness_penalty", 0))
            ep_reward.append(reward)

            if terminated or truncated:
                break

        throughputs.append(np.mean(ep_throughput))
        conflicts.append(  np.mean(ep_conflict))
        fairnesses.append( np.mean(ep_fairness))
        rewards.append(    np.sum(ep_reward))

    return {
        "throughput_mean": np.mean(throughputs),
        "throughput_std":  np.std(throughputs),
        "conflict_mean":   np.mean(conflicts),
        "conflict_std":    np.std(conflicts),
        "fairness_mean":   np.mean(fairnesses),
        "fairness_std":    np.std(fairnesses),
        "reward_mean":     np.mean(rewards),
        "reward_std":      np.std(rewards),
    }


# ══════════════════════════════════════════════════════════════════════════════
# VISUALISATION
# ══════════════════════════════════════════════════════════════════════════════

def plot_bar_comparison(results_df: pd.DataFrame):
    metrics = [
        ("throughput_mean", "Throughput rate ↑",  True),
        ("conflict_mean",   "Conflict rate ↓",    False),
        ("fairness_mean",   "Fairness (Gini) ↓",  False),
        ("reward_mean",     "Total reward ↑",      True),
    ]
    std_cols = [
        ("throughput_std", "conflict_std", "fairness_std", "reward_std")
    ]

    fig, axes = plt.subplots(1, 4, figsize=(16, 5))
    fig.suptitle("Baseline Comparison — PPO vs Heuristics",
                 fontsize=14, fontweight="bold")

    policies = results_df["policy"].tolist()
    x        = np.arange(len(policies))

    for ax, (col, title, higher_better) in zip(axes, metrics):
        std_col = col.replace("mean", "std")
        vals    = results_df[col].values
        errs    = results_df[std_col].values if std_col in results_df else None

        bars = ax.bar(x, vals, color=PALETTE, yerr=errs,
                      capsize=4, error_kw={"linewidth": 1})
        ax.set_title(title, fontsize=11)
        ax.set_xticks(x)
        ax.set_xticklabels(policies, rotation=20, ha="right", fontsize=9)
        ax.bar_label(bars,
                     labels=[f"{v:.3f}" for v in vals],
                     padding=3, fontsize=8)

        # Highlight the best policy
        best_idx = np.argmax(vals) if higher_better else np.argmin(vals)
        bars[best_idx].set_edgecolor("black")
        bars[best_idx].set_linewidth(1.5)

    plt.tight_layout()
    plt.savefig("comparison_bar_chart.png", bbox_inches="tight", dpi=130)
    plt.show()
    print("[EVAL]  Saved: comparison_bar_chart.png")


def plot_radar_comparison(results_df: pd.DataFrame):
    """
    Radar / spider chart comparing policies across 4 normalised metrics.
    """
    metrics_raw = ["throughput_mean", "fairness_mean", "conflict_mean", "reward_mean"]
    labels      = ["Throughput ↑", "Fairness ↓\n(inverted)", "Conflict ↓\n(inverted)", "Reward ↑"]
    N           = len(labels)
    angles      = np.linspace(0, 2 * np.pi, N, endpoint=False).tolist()
    angles     += angles[:1]  # close the polygon

    fig, ax = plt.subplots(figsize=(7, 7),
                           subplot_kw={"projection": "polar"})
    ax.set_theta_offset(np.pi / 2)
    ax.set_theta_direction(-1)
    ax.set_thetagrids(np.degrees(angles[:-1]), labels, fontsize=10)
    ax.set_rlabel_position(30)
    ax.set_ylim(0, 1)
    ax.set_title("Policy comparison — radar chart",
                 fontsize=13, fontweight="bold", pad=20)

    # Normalise: higher = better for all axes
    # For fairness and conflict (lower is better) we invert: 1 - normalised
    df_norm = results_df.copy()
    for col in metrics_raw:
        col_min = df_norm[col].min()
        col_max = df_norm[col].max()
        rng     = max(col_max - col_min, 1e-9)
        df_norm[col] = (df_norm[col] - col_min) / rng

    # Invert lower-is-better metrics
    df_norm["fairness_mean"] = 1 - df_norm["fairness_mean"]
    df_norm["conflict_mean"] = 1 - df_norm["conflict_mean"]

    for i, row in df_norm.iterrows():
        values  = [row[m] for m in metrics_raw]
        values += values[:1]
        ax.plot(angles, values, "o-", linewidth=2,
                label=row["policy"], color=PALETTE[i])
        ax.fill(angles, values, alpha=0.12, color=PALETTE[i])

    ax.legend(loc="upper right", bbox_to_anchor=(1.3, 1.1), fontsize=10)
    plt.tight_layout()
    plt.savefig("comparison_radar_chart.png", bbox_inches="tight", dpi=130)
    plt.show()
    print("[EVAL]  Saved: comparison_radar_chart.png")


# ══════════════════════════════════════════════════════════════════════════════
# ENTRY POINT
# ══════════════════════════════════════════════════════════════════════════════

if __name__ == "__main__":
    print("=" * 58)
    print("  STAGE 4 — BASELINE COMPARISON")
    print("=" * 58)

    baselines = [FCFSPolicy(), RandomPolicy(), GreedyPolicy()]
    all_results = []

    for policy in baselines:
        print(f"\n[EVAL]  Evaluating {policy.name} over {N_EVAL_RUNS} runs ...")
        res = evaluate_policy(policy, n_runs=N_EVAL_RUNS)
        res["policy"] = policy.name
        all_results.append(res)
        print(f"        Throughput:  {res['throughput_mean']:.4f} ± {res['throughput_std']:.4f}")
        print(f"        Conflict:    {res['conflict_mean']:.4f} ± {res['conflict_std']:.4f}")
        print(f"        Fairness:    {res['fairness_mean']:.4f} ± {res['fairness_std']:.4f}")
        print(f"        Reward:      {res['reward_mean']:.4f} ± {res['reward_std']:.4f}")

    # ── Load PPO agent ─────────────────────────────────────────────────────────
    ppo_model = None
    try:
        print("\n[EVAL]  Loading PPO agent from Stage 3 ...")
        ppo_model = PPO.load("ppo_slot_agent/best/best_model.zip")
        res = evaluate_policy(None, n_runs=N_EVAL_RUNS,
                              use_ppo=True, ppo_model=ppo_model)
        res["policy"] = "PPO"
        all_results.insert(0, res)   # PPO first in plots
        print(f"        Throughput:  {res['throughput_mean']:.4f} ± {res['throughput_std']:.4f}")
        print(f"        Conflict:    {res['conflict_mean']:.4f} ± {res['conflict_std']:.4f}")
        print(f"        Fairness:    {res['fairness_mean']:.4f} ± {res['fairness_std']:.4f}")
        print(f"        Reward:      {res['reward_mean']:.4f} ± {res['reward_std']:.4f}")
    except FileNotFoundError:
        print("[WARN]  PPO model not found — run stage3_ppo_training.py first.")

    # ── Save & plot ────────────────────────────────────────────────────────────
    results_df = pd.DataFrame(all_results)
    results_df.to_csv("comparison_results.csv", index=False)
    print("\n[EVAL]  Saved: comparison_results.csv")

    plot_bar_comparison(results_df)
    plot_radar_comparison(results_df)

    # ── Statistical summary table ──────────────────────────────────────────────
    print("\n" + "=" * 58)
    print("  SUMMARY TABLE")
    print("=" * 58)
    display_cols = ["policy", "throughput_mean", "conflict_mean",
                    "fairness_mean", "reward_mean"]
    print(results_df[display_cols].to_string(index=False, float_format="{:.4f}".format))

    print("\n[DONE]  Stage 4 complete.")
    print("        → Stage 5: stress_testing_visualisation.py")

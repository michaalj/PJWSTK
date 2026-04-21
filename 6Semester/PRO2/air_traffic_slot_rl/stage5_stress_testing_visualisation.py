"""
================================================================
 ProSem — Stage 5: Stress Testing & Final Visualisation
================================================================
 Goal:
   Evaluate robustness of the PPO agent and baselines under
   three real-world disruption scenarios ("shocks"):

   1. STRIKE        — one major airline (Vueling) cancels 80%
                      of scheduled flights for 14 days.
   2. WEATHER       — random daily capacity reduction (30–60%)
                      across all zones for 7 consecutive days.
   3. HOLIDAY SPIKE — demand surges ×1.8 across all routes
                      during a 10-day peak window.

 For each scenario:
   - Run PPO + all 3 baselines for N_EVAL_RUNS episodes
   - Record throughput, conflict rate, fairness, reward
   - Compare relative degradation vs. baseline (no-shock) runs

 Outputs:
   stress_results.csv
   stress_bar_chart.png
   stress_heatmap.png
   animated_slot_timeline.html   ← interactive Plotly animation
================================================================
"""

import warnings
warnings.filterwarnings("ignore")

import copy
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import matplotlib.colors as mcolors
import plotly.graph_objects as go
from stable_baselines3 import PPO

from stage2_gymnasium_env import (
    AirportSlotEnv, ZONE_CAPACITY, ZONES, AIRLINES, QUEUE_SIZE,
)
from stage4_baseline_comparison import (
    FCFSPolicy, RandomPolicy, GreedyPolicy, evaluate_policy, _gini,
)

try:
    from stage1_eda_demand_model import DemandOracle
    ORACLE = DemandOracle.load()
except Exception:
    ORACLE = None

DATA        = "2023_TransitAeri_FlightRadar_Ppal_Comp_Zona.csv"
N_EVAL_RUNS = 5
PALETTE     = ["#1D9E75", "#3B8BD4", "#D85A30", "#BA7517"]


# ══════════════════════════════════════════════════════════════════════════════
# SHOCK WRAPPERS
# Each wrapper subclasses AirportSlotEnv and overrides the request generator
# to inject the shock during the specified window.
# ══════════════════════════════════════════════════════════════════════════════

class StrikeEnv(AirportSlotEnv):
    """
    Strike shock: Vueling Airlines reduces 80 % of requests
    during the shock window (July 1–14, 2023).
    """
    STRIKE_AIRLINE     = "Vueling Airlines"
    STRIKE_REDUCTION   = 0.80
    SHOCK_START        = pd.Timestamp("2023-07-01")
    SHOCK_END          = pd.Timestamp("2023-07-14")

    def _next_step_setup(self):
        obs, info = super()._next_step_setup()
        date = self.all_dates[self._date_idx - 1]

        if self.SHOCK_START <= date <= self.SHOCK_END:
            q = self._current_queue.copy()
            mask = q["airline"] == self.STRIKE_AIRLINE
            q.loc[mask, "requested_flights"] = (
                q.loc[mask, "requested_flights"] * (1 - self.STRIKE_REDUCTION)
            ).clip(lower=0).astype(int)
            self._current_queue = q
        return obs, info


class WeatherEnv(AirportSlotEnv):
    """
    Weather shock: random 30–60 % capacity reduction across all zones
    for 7 consecutive days (August 5–11, 2023).
    """
    SHOCK_START = pd.Timestamp("2023-08-05")
    SHOCK_END   = pd.Timestamp("2023-08-11")
    REDUCTION   = (0.30, 0.60)   # (min, max) fractional capacity cut

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        self._original_cap = dict(ZONE_CAPACITY)

    def _next_step_setup(self):
        date = self.all_dates[self._date_idx] if self._date_idx < len(self.all_dates) else None

        if date is not None and self.SHOCK_START <= date <= self.SHOCK_END:
            for z in ZONES:
                cut = self.rng.uniform(*self.REDUCTION)
                ZONE_CAPACITY[z] = max(1, int(self._original_cap[z] * (1 - cut)))
        else:
            # Restore original capacities outside shock window
            for z in ZONES:
                ZONE_CAPACITY[z] = self._original_cap[z]

        return super()._next_step_setup()

    def close(self):
        # Always restore capacities on env close
        for z in ZONES:
            ZONE_CAPACITY[z] = self._original_cap[z]
        super().close()


class HolidaySpikeEnv(AirportSlotEnv):
    """
    Holiday spike: demand × 1.8 across all routes during
    Christmas holiday window (December 22–31, 2023).
    """
    SHOCK_START = pd.Timestamp("2023-12-22")
    SHOCK_END   = pd.Timestamp("2023-12-31")
    MULTIPLIER  = 1.8

    def _next_step_setup(self):
        obs, info = super()._next_step_setup()
        date = self.all_dates[self._date_idx - 1]

        if self.SHOCK_START <= date <= self.SHOCK_END:
            q = self._current_queue.copy()
            q["requested_flights"] = (
                q["requested_flights"] * self.MULTIPLIER
            ).astype(int)
            self._current_queue = q
        return obs, info


# ══════════════════════════════════════════════════════════════════════════════
# SHOCK EVALUATION
# ══════════════════════════════════════════════════════════════════════════════

SCENARIOS = {
    "No shock":      AirportSlotEnv,
    "Strike":        StrikeEnv,
    "Weather":       WeatherEnv,
    "Holiday spike": HolidaySpikeEnv,
}


def evaluate_under_shock(env_cls, policy, n_runs: int = N_EVAL_RUNS,
                         use_ppo: bool = False, ppo_model=None) -> dict:
    throughputs, conflicts, fairnesses, rewards = [], [], [], []

    for run in range(n_runs):
        env = env_cls(
            historical_path=DATA,
            oracle=ORACLE,
            start_date="2023-01-01",
            end_date="2023-12-31",
        )
        obs, _ = env.reset(seed=run)

        ep_tp, ep_cf, ep_fa, ep_rw = [], [], [], []

        while True:
            if use_ppo and ppo_model is not None:
                action, _ = ppo_model.predict(obs, deterministic=True)
            else:
                action = policy.predict(obs, env)

            obs, reward, terminated, truncated, info = env.step(action)
            ep_tp.append(info.get("throughput",       0))
            ep_cf.append(info.get("conflicts",        0))
            ep_fa.append(info.get("fairness_penalty", 0))
            ep_rw.append(reward)

            if terminated or truncated:
                env.close()
                break

        throughputs.append(np.mean(ep_tp))
        conflicts.append(  np.mean(ep_cf))
        fairnesses.append( np.mean(ep_fa))
        rewards.append(    np.sum(ep_rw))

    return {
        "throughput": np.mean(throughputs),
        "conflict":   np.mean(conflicts),
        "fairness":   np.mean(fairnesses),
        "reward":     np.mean(rewards),
    }


# ══════════════════════════════════════════════════════════════════════════════
# VISUALISATION
# ══════════════════════════════════════════════════════════════════════════════

def plot_stress_bars(df: pd.DataFrame):
    """
    Grouped bar chart: x = scenario, groups = policies,
    panels = metrics (throughput, conflict, fairness, reward).
    """
    scenarios = df["scenario"].unique().tolist()
    policies  = df["policy"].unique().tolist()
    metrics   = [
        ("throughput", "Throughput rate ↑"),
        ("conflict",   "Conflict rate ↓"),
        ("fairness",   "Fairness (Gini) ↓"),
        ("reward",     "Total reward ↑"),
    ]

    fig, axes = plt.subplots(2, 2, figsize=(16, 10))
    fig.suptitle("Stress Testing — PPO vs Baselines under Disruption Scenarios",
                 fontsize=14, fontweight="bold")

    x    = np.arange(len(scenarios))
    w    = 0.18
    off  = np.linspace(-(len(policies)-1)/2*w, (len(policies)-1)/2*w, len(policies))

    for ax, (col, title) in zip(axes.flat, metrics):
        for i, policy in enumerate(policies):
            vals = [
                df[(df["scenario"] == sc) & (df["policy"] == policy)][col].values
                for sc in scenarios
            ]
            vals = [v[0] if len(v) > 0 else 0 for v in vals]
            ax.bar(x + off[i], vals, w, label=policy, color=PALETTE[i], alpha=0.85)

        ax.set_title(title, fontsize=11)
        ax.set_xticks(x)
        ax.set_xticklabels(scenarios, fontsize=9)
        ax.legend(fontsize=8)

    plt.tight_layout()
    plt.savefig("stress_bar_chart.png", bbox_inches="tight", dpi=130)
    plt.show()
    print("[STRESS]  Saved: stress_bar_chart.png")


def plot_stress_heatmap(df: pd.DataFrame):
    """
    Heatmap: rows = (scenario × policy), columns = metrics.
    Shows relative degradation from no-shock baseline.
    """
    metrics  = ["throughput", "conflict", "fairness", "reward"]
    policies = df["policy"].unique().tolist()

    fig, axes = plt.subplots(1, len(policies), figsize=(16, 5))
    fig.suptitle("Relative degradation vs no-shock baseline (by policy)",
                 fontsize=13, fontweight="bold")

    baseline_higher = {"throughput": True, "reward": True,
                       "conflict": False, "fairness": False}

    for ax, policy in zip(axes, policies):
        sub      = df[df["policy"] == policy].set_index("scenario")
        baseline = sub.loc["No shock", metrics].values

        pct_change = pd.DataFrame(index=sub.index, columns=metrics, dtype=float)
        for sc in sub.index:
            for m in metrics:
                base_val = max(abs(baseline[metrics.index(m)]), 1e-9)
                pct_change.loc[sc, m] = (
                    (sub.loc[sc, m] - baseline[metrics.index(m)]) / base_val * 100
                )

        sns_data = pct_change.astype(float)
        im = ax.imshow(sns_data.values, cmap="RdYlGn", vmin=-50, vmax=50, aspect="auto")
        ax.set_xticks(range(len(metrics)))
        ax.set_xticklabels(metrics, rotation=30, ha="right", fontsize=9)
        ax.set_yticks(range(len(pct_change)))
        ax.set_yticklabels(pct_change.index, fontsize=9)
        ax.set_title(policy, fontsize=11)

        for r in range(len(pct_change)):
            for c in range(len(metrics)):
                val = sns_data.values[r, c]
                ax.text(c, r, f"{val:+.1f}%",
                        ha="center", va="center", fontsize=8,
                        color="black" if abs(val) < 30 else "white")

    plt.colorbar(im, ax=axes[-1], label="% change vs no-shock")
    plt.tight_layout()
    plt.savefig("stress_heatmap.png", bbox_inches="tight", dpi=130)
    plt.show()
    print("[STRESS]  Saved: stress_heatmap.png")


def build_plotly_animation(df: pd.DataFrame):
    """
    Interactive Plotly animation: throughput across scenarios,
    animated frame-by-frame over policies for presentation use.
    Saved as standalone HTML — no server needed.
    """
    policies  = df["policy"].unique().tolist()
    scenarios = df["scenario"].unique().tolist()

    frames = []
    for policy in policies:
        sub  = df[df["policy"] == policy]
        vals = [sub[sub["scenario"] == sc]["throughput"].values[0]
                if len(sub[sub["scenario"] == sc]) > 0 else 0
                for sc in scenarios]
        frames.append(go.Frame(
            data=[go.Bar(x=scenarios, y=vals, marker_color=PALETTE[:len(scenarios)],
                         name=policy)],
            name=policy,
        ))

    init_policy = policies[0]
    init_sub    = df[df["policy"] == init_policy]
    init_vals   = [init_sub[init_sub["scenario"] == sc]["throughput"].values[0]
                   if len(init_sub[init_sub["scenario"] == sc]) > 0 else 0
                   for sc in scenarios]

    fig = go.Figure(
        data=[go.Bar(x=scenarios, y=init_vals,
                     marker_color=PALETTE[:len(scenarios)])],
        frames=frames,
        layout=go.Layout(
            title="Slot allocation throughput under stress scenarios (animated by policy)",
            xaxis_title="Scenario",
            yaxis_title="Throughput rate",
            yaxis=dict(range=[0, 1]),
            updatemenus=[dict(
                type="buttons", showactive=False,
                buttons=[
                    dict(label="▶ Play",
                         method="animate",
                         args=[None, {"frame": {"duration": 1200, "redraw": True},
                                      "fromcurrent": True}]),
                    dict(label="⏸ Pause",
                         method="animate",
                         args=[[None], {"frame": {"duration": 0}, "mode": "immediate"}]),
                ],
            )],
            sliders=[dict(
                steps=[dict(method="animate",
                            args=[[p], {"mode": "immediate",
                                        "frame": {"duration": 600, "redraw": True}}],
                            label=p) for p in policies],
                currentvalue={"prefix": "Policy: "},
            )],
        ),
    )

    fig.write_html("animated_slot_timeline.html")
    print("[STRESS]  Saved: animated_slot_timeline.html")
    return fig


# ══════════════════════════════════════════════════════════════════════════════
# ENTRY POINT
# ══════════════════════════════════════════════════════════════════════════════

if __name__ == "__main__":
    import seaborn  # noqa — used by heatmap fallback
    print("=" * 58)
    print("  STAGE 5 — STRESS TESTING & VISUALISATION")
    print("=" * 58)

    # Load PPO
    ppo_model = None
    try:
        ppo_model = PPO.load("ppo_slot_agent/best/best_model.zip")
        print("[STRESS]  PPO agent loaded.")
    except FileNotFoundError:
        print("[WARN]  PPO model not found — evaluate baselines only.")

    baselines = [FCFSPolicy(), RandomPolicy(), GreedyPolicy()]
    all_rows  = []

    for scenario_name, env_cls in SCENARIOS.items():
        print(f"\n[STRESS]  Scenario: {scenario_name}")

        # Baselines
        for policy in baselines:
            print(f"          Policy: {policy.name} ...", end="", flush=True)
            res = evaluate_under_shock(env_cls, policy, n_runs=N_EVAL_RUNS)
            res.update({"scenario": scenario_name, "policy": policy.name})
            all_rows.append(res)
            print(f"  reward={res['reward']:.3f}")

        # PPO
        if ppo_model is not None:
            print(f"          Policy: PPO ...", end="", flush=True)
            res = evaluate_under_shock(env_cls, None, n_runs=N_EVAL_RUNS,
                                       use_ppo=True, ppo_model=ppo_model)
            res.update({"scenario": scenario_name, "policy": "PPO"})
            all_rows.append(res)
            print(f"  reward={res['reward']:.3f}")

    stress_df = pd.DataFrame(all_rows)
    stress_df.to_csv("stress_results.csv", index=False)
    print("\n[STRESS]  Saved: stress_results.csv")

    plot_stress_bars(stress_df)
    plot_stress_heatmap(stress_df)
    build_plotly_animation(stress_df)

    print("\n[DONE]  Stage 5 complete.")
    print("        Final outputs:")
    print("        → stress_results.csv")
    print("        → stress_bar_chart.png")
    print("        → stress_heatmap.png")
    print("        → animated_slot_timeline.html")
    print("\n  PROJECT COMPLETE — all 5 stages done.")

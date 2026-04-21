"""
================================================================
 ProSem — Stage 3: Reinforcement Learning Agent Training (PPO)
 Library: stable-baselines3
================================================================
 Goal:
   Train a Proximal Policy Optimisation (PPO) agent on the
   AirportSlotEnv environment from Stage 2.

 Why PPO?
   - On-policy, stable training with clipped surrogate loss
   - Works well on discrete/binary action spaces
   - Widely used benchmark in applied RL literature
   - Provides a policy network (MlpPolicy) interpretable with SHAP

 Outputs:
   ppo_slot_agent/         ← model checkpoint dir (Stage 4 loads this)
   training_curves.png
   training_log.csv
================================================================
"""

import warnings
warnings.filterwarnings("ignore")

import os
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from stable_baselines3 import PPO
from stable_baselines3.common.env_util import make_vec_env
from stable_baselines3.common.callbacks import (
    BaseCallback, EvalCallback, CheckpointCallback
)
from stable_baselines3.common.monitor import Monitor
from stable_baselines3.common.vec_env import VecNormalize, DummyVecEnv

from stage2_gymnasium_env import AirportSlotEnv

try:
    from stage1_eda_demand_model import DemandOracle
    ORACLE = DemandOracle.load()
    print("[TRAIN]  DemandOracle loaded.")
except Exception:
    ORACLE = None
    print("[TRAIN]  DemandOracle not found — using fallback statistics.")

DATA = "2023_TransitAeri_FlightRadar_Ppal_Comp_Zona.csv"

# ── Hyperparameters ───────────────────────────────────────────────────────────
PPO_PARAMS = dict(
    policy          = "MlpPolicy",
    learning_rate   = 3e-4,
    n_steps         = 1024,          # steps per rollout per env
    batch_size      = 64,
    n_epochs        = 10,
    gamma           = 0.99,
    gae_lambda      = 0.95,
    clip_range      = 0.2,
    ent_coef        = 0.01,          # exploration entropy bonus
    vf_coef         = 0.5,
    max_grad_norm   = 0.5,
    policy_kwargs   = dict(net_arch=[128, 128]),   # two hidden layers
    verbose         = 1,
)

TOTAL_TIMESTEPS = 500_000       # increase to 1M+ for final paper results
EVAL_FREQ       = 20_000        # evaluate every N environment steps
N_EVAL_EPISODES = 5
CHECKPOINT_FREQ = 50_000


# ══════════════════════════════════════════════════════════════════════════════
# LOGGING CALLBACK
# ══════════════════════════════════════════════════════════════════════════════

class TrainingLogger(BaseCallback):
    """
    Records per-rollout metrics to a CSV for post-hoc analysis and plotting.
    Metrics: mean_reward, mean_ep_len, policy_loss, value_loss, entropy.
    """

    def __init__(self, log_path: str = "training_log.csv"):
        super().__init__()
        self.log_path = log_path
        self.records: list = []

    def _on_rollout_end(self) -> bool:
        if self.logger.name_to_value:
            row = {
                "timestep":    self.num_timesteps,
                "mean_reward": self.logger.name_to_value.get(
                    "rollout/ep_rew_mean", np.nan),
                "mean_ep_len": self.logger.name_to_value.get(
                    "rollout/ep_len_mean", np.nan),
                "policy_loss": self.logger.name_to_value.get(
                    "train/policy_gradient_loss", np.nan),
                "value_loss":  self.logger.name_to_value.get(
                    "train/value_loss", np.nan),
                "entropy":     self.logger.name_to_value.get(
                    "train/entropy_loss", np.nan),
            }
            self.records.append(row)
        return True

    def _on_training_end(self):
        df = pd.DataFrame(self.records)
        df.to_csv(self.log_path, index=False)
        print(f"[TRAIN]  Log saved: {self.log_path}")


# ══════════════════════════════════════════════════════════════════════════════
# ENVIRONMENT FACTORY
# ══════════════════════════════════════════════════════════════════════════════

def make_env(start: str = "2023-01-01",
             end:   str = "2023-12-31",
             seed:  int = 0):
    def _init():
        env = AirportSlotEnv(
            historical_path=DATA,
            oracle=ORACLE,
            start_date=start,
            end_date=end,
        )
        return Monitor(env)
    return _init


# ══════════════════════════════════════════════════════════════════════════════
# TRAINING
# ══════════════════════════════════════════════════════════════════════════════

def train_ppo() -> PPO:
    os.makedirs("ppo_slot_agent", exist_ok=True)

    # ── Training env (vectorised × 4 for faster rollouts) ────────────────────
    train_env = DummyVecEnv([make_env("2023-01-01", "2023-10-31", seed=i)
                             for i in range(4)])
    train_env = VecNormalize(train_env, norm_obs=True, norm_reward=True,
                             clip_obs=10.0)

    # ── Evaluation env (single, held-out Nov–Dec) ─────────────────────────────
    eval_env = DummyVecEnv([make_env("2023-11-01", "2023-12-31", seed=99)])
    eval_env = VecNormalize(eval_env, norm_obs=True, norm_reward=False,
                            clip_obs=10.0, training=False)

    # ── Callbacks ─────────────────────────────────────────────────────────────
    eval_callback = EvalCallback(
        eval_env,
        best_model_save_path="ppo_slot_agent/best",
        log_path="ppo_slot_agent/eval_logs",
        eval_freq=EVAL_FREQ,
        n_eval_episodes=N_EVAL_EPISODES,
        deterministic=True,
        render=False,
        verbose=1,
    )
    checkpoint_cb = CheckpointCallback(
        save_freq=CHECKPOINT_FREQ,
        save_path="ppo_slot_agent/checkpoints",
        name_prefix="ppo_slots",
    )
    logger_cb = TrainingLogger(log_path="training_log.csv")

    # ── PPO agent ─────────────────────────────────────────────────────────────
    model = PPO(
        env=train_env,
        **PPO_PARAMS,
        tensorboard_log="ppo_slot_agent/tb_logs",
        seed=42,
    )

    print("=" * 58)
    print("  STAGE 3 — PPO TRAINING")
    print("=" * 58)
    print(f"  Policy network : {PPO_PARAMS['policy_kwargs']['net_arch']}")
    print(f"  Total timesteps: {TOTAL_TIMESTEPS:,}")
    print(f"  Eval frequency : every {EVAL_FREQ:,} steps")
    print()

    model.learn(
        total_timesteps=TOTAL_TIMESTEPS,
        callback=[eval_callback, checkpoint_cb, logger_cb],
        progress_bar=True,
    )

    # Save final model + normalisation stats
    model.save("ppo_slot_agent/ppo_final")
    train_env.save("ppo_slot_agent/vec_normalise.pkl")
    print("\n[TRAIN]  Model saved: ppo_slot_agent/ppo_final.zip")
    print("[TRAIN]  VecNormalize saved: ppo_slot_agent/vec_normalise.pkl")

    train_env.close()
    eval_env.close()
    return model


# ══════════════════════════════════════════════════════════════════════════════
# PLOT TRAINING CURVES
# ══════════════════════════════════════════════════════════════════════════════

def plot_training_curves(log_path: str = "training_log.csv"):
    df = pd.read_csv(log_path).dropna(subset=["mean_reward"])

    fig, axes = plt.subplots(2, 2, figsize=(14, 8))
    fig.suptitle("PPO Training Curves — Slot Allocation Agent",
                 fontsize=14, fontweight="bold")

    PALETTE = ["#1D9E75", "#3B8BD4", "#D85A30", "#BA7517"]

    metrics = [
        ("mean_reward", "Mean episode reward",      PALETTE[0]),
        ("policy_loss", "Policy gradient loss",     PALETTE[1]),
        ("value_loss",  "Value function loss",      PALETTE[2]),
        ("entropy",     "Entropy (exploration)",    PALETTE[3]),
    ]

    for ax, (col, title, color) in zip(axes.flat, metrics):
        if col not in df.columns:
            continue
        series = df[col].dropna()
        ax.plot(df["timestep"][:len(series)], series, color=color,
                linewidth=1.2, alpha=0.6, label="raw")
        # Smoothed trend
        if len(series) >= 10:
            smoothed = series.rolling(10, min_periods=1).mean()
            ax.plot(df["timestep"][:len(smoothed)], smoothed,
                    color=color, linewidth=2.0, label="smoothed")
        ax.set_title(title, fontsize=11)
        ax.set_xlabel("Timesteps")
        ax.legend(fontsize=8)

    plt.tight_layout()
    plt.savefig("training_curves.png", bbox_inches="tight", dpi=130)
    plt.show()
    print("[TRAIN]  Saved: training_curves.png")


# ══════════════════════════════════════════════════════════════════════════════
# ENTRY POINT
# ══════════════════════════════════════════════════════════════════════════════

if __name__ == "__main__":
    model = train_ppo()
    plot_training_curves()
    print("\n[DONE]  Stage 3 complete.")
    print("        Artefacts ready for Stage 4:")
    print("        → ppo_slot_agent/best/best_model.zip")
    print("        → ppo_slot_agent/vec_normalise.pkl")
    print("        → training_log.csv | training_curves.png")

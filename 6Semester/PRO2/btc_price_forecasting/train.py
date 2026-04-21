"""
BTC Price Direction Forecasting — Training & Evaluation
=========================================================
Features:
  - Walk-forward (time-series) cross-validation
  - Sequence dataset builder
  - Full training loop with early stopping
  - Metrics: Accuracy, F1, ROC-AUC, MCC
  - Attention heatmap export
"""

import numpy as np
import pandas as pd
import torch
import torch.nn as nn
from torch.utils.data import Dataset, DataLoader
from sklearn.preprocessing import RobustScaler
from sklearn.metrics import (
    accuracy_score, f1_score, roc_auc_score,
    matthews_corrcoef, confusion_matrix
)
import matplotlib.pyplot as plt
import seaborn as sns
from typing import Dict, List, Tuple
import os

from models import get_model


# ─── DATASET ───────────────────────────────────────────────────────────────────

class SequenceDataset(Dataset):
    """
    Sliding window dataset. Each sample = (seq_len × n_features, label).
    """

    def __init__(self, X: np.ndarray, y: np.ndarray, seq_len: int = 48):
        self.X       = torch.FloatTensor(X)
        self.y       = torch.FloatTensor(y)
        self.seq_len = seq_len

    def __len__(self):
        return len(self.X) - self.seq_len

    def __getitem__(self, idx):
        x_seq = self.X[idx : idx + self.seq_len]          # (seq_len, n_features)
        label  = self.y[idx + self.seq_len]
        return x_seq, label


# ─── WALK-FORWARD SPLIT ────────────────────────────────────────────────────────

def walk_forward_splits(
    n: int,
    n_folds: int = 5,
    train_ratio: float = 0.7
) -> List[Tuple[np.ndarray, np.ndarray]]:
    """
    Generate walk-forward (expanding window) train/test index splits.

    Unlike random split, this respects time ordering — no future leakage.
    """
    fold_size = n // (n_folds + 1)
    splits = []

    for fold in range(1, n_folds + 1):
        end_train = int(fold * fold_size)
        end_test  = int((fold + 1) * fold_size)
        train_idx = np.arange(0, end_train)
        test_idx  = np.arange(end_train, min(end_test, n))
        splits.append((train_idx, test_idx))

    return splits


# ─── PREPROCESSING ─────────────────────────────────────────────────────────────

def preprocess(df: pd.DataFrame, feature_cols: List[str]) -> Tuple[np.ndarray, np.ndarray]:
    """
    Scale features with RobustScaler (robust to outliers — important for crypto).
    Returns X (n_samples, n_features) and y (n_samples,).
    """
    X = df[feature_cols].values
    y = df["target"].values

    scaler = RobustScaler()
    X_scaled = scaler.fit_transform(X)

    return X_scaled, y, scaler


# ─── TRAINING LOOP ─────────────────────────────────────────────────────────────

def train_epoch(model, loader, optimizer, criterion, device):
    model.train()
    total_loss = 0

    for x_batch, y_batch in loader:
        x_batch = x_batch.to(device)
        y_batch = y_batch.to(device)

        optimizer.zero_grad()
        logits = model(x_batch)
        loss   = criterion(logits, y_batch)
        loss.backward()

        nn.utils.clip_grad_norm_(model.parameters(), max_norm=1.0)
        optimizer.step()
        total_loss += loss.item()

    return total_loss / len(loader)


@torch.no_grad()
def evaluate(model, loader, criterion, device) -> Tuple[float, np.ndarray, np.ndarray]:
    model.eval()
    all_preds, all_probs, all_labels = [], [], []
    total_loss = 0

    for x_batch, y_batch in loader:
        x_batch = x_batch.to(device)
        y_batch = y_batch.to(device)

        logits = model(x_batch)
        loss   = criterion(logits, y_batch)
        total_loss += loss.item()

        probs  = torch.sigmoid(logits).cpu().numpy()
        preds  = (probs > 0.5).astype(int)
        labels = y_batch.cpu().numpy()

        all_probs.extend(probs)
        all_preds.extend(preds)
        all_labels.extend(labels)

    return (
        total_loss / len(loader),
        np.array(all_preds),
        np.array(all_probs),
        np.array(all_labels),
    )


def compute_metrics(y_true, y_pred, y_prob) -> Dict[str, float]:
    return {
        "accuracy": accuracy_score(y_true, y_pred),
        "f1":       f1_score(y_true, y_pred, zero_division=0),
        "roc_auc":  roc_auc_score(y_true, y_prob),
        "mcc":      matthews_corrcoef(y_true, y_pred),
    }


# ─── FULL TRAINING RUN ─────────────────────────────────────────────────────────

def train_model(
    model_name: str,
    df: pd.DataFrame,
    feature_cols: List[str],
    horizon_hours: int = 1,
    seq_len: int = 48,
    epochs: int = 50,
    patience: int = 7,
    batch_size: int = 64,
    lr: float = 1e-3,
    device: str = "auto",
) -> Dict:
    """
    Full training with walk-forward cross-validation.

    Args:
        model_name:    'cnn1d', 'lstm', 'lstm_attention'
        df:            DataFrame from data_pipeline.build_dataset()
        feature_cols:  List of feature column names
        horizon_hours: 1, 4, or 24

    Returns:
        Dict with fold metrics, best model state, loss curves.
    """
    if device == "auto":
        device = "cuda" if torch.cuda.is_available() else "cpu"
    print(f"[Train] Device: {device} | Model: {model_name} | Horizon: {horizon_hours}h")

    X, y, scaler = preprocess(df, feature_cols)
    splits       = walk_forward_splits(len(X), n_folds=5)

    fold_metrics  = []
    best_val_auc  = 0
    best_state    = None
    all_train_loss = []
    all_val_loss   = []

    for fold_idx, (train_idx, test_idx) in enumerate(splits):
        print(f"\n── Fold {fold_idx + 1}/5 ──────────────────────────────")

        X_train, y_train = X[train_idx], y[train_idx]
        X_test,  y_test  = X[test_idx],  y[test_idx]

        train_ds  = SequenceDataset(X_train, y_train, seq_len)
        test_ds   = SequenceDataset(X_test,  y_test,  seq_len)
        train_dl  = DataLoader(train_ds, batch_size=batch_size, shuffle=False)
        test_dl   = DataLoader(test_ds,  batch_size=batch_size, shuffle=False)

        model     = get_model(model_name, input_size=len(feature_cols), seq_len=seq_len)
        model     = model.to(device)
        optimizer = torch.optim.AdamW(model.parameters(), lr=lr, weight_decay=1e-4)
        scheduler = torch.optim.lr_scheduler.CosineAnnealingLR(optimizer, T_max=epochs)
        criterion = nn.BCEWithLogitsLoss()

        best_fold_auc = 0
        no_improve    = 0
        fold_train_loss, fold_val_loss = [], []

        for epoch in range(1, epochs + 1):
            t_loss = train_epoch(model, train_dl, optimizer, criterion, device)
            v_loss, preds, probs, labels = evaluate(model, test_dl, criterion, device)
            scheduler.step()

            metrics = compute_metrics(labels, preds, probs)
            fold_train_loss.append(t_loss)
            fold_val_loss.append(v_loss)

            if epoch % 5 == 0:
                print(f"  Epoch {epoch:3d} | loss={t_loss:.4f} | "
                      f"val_loss={v_loss:.4f} | AUC={metrics['roc_auc']:.4f} | "
                      f"Acc={metrics['accuracy']:.4f}")

            # Early stopping
            if metrics["roc_auc"] > best_fold_auc:
                best_fold_auc = metrics["roc_auc"]
                no_improve    = 0
                if metrics["roc_auc"] > best_val_auc:
                    best_val_auc = metrics["roc_auc"]
                    best_state   = {k: v.clone() for k, v in model.state_dict().items()}
            else:
                no_improve += 1
                if no_improve >= patience:
                    print(f"  ⏹ Early stop at epoch {epoch}")
                    break

        fold_metrics.append(metrics)
        all_train_loss.append(fold_train_loss)
        all_val_loss.append(fold_val_loss)

    # Summary
    print("\n" + "═" * 55)
    print(f"  RESULTS — {model_name} | Horizon: {horizon_hours}h")
    print("═" * 55)
    for metric in ["accuracy", "f1", "roc_auc", "mcc"]:
        vals = [m[metric] for m in fold_metrics]
        print(f"  {metric:10s}: {np.mean(vals):.4f} ± {np.std(vals):.4f}")
    print("═" * 55)

    return {
        "model_name":   model_name,
        "horizon_hours": horizon_hours,
        "fold_metrics": fold_metrics,
        "best_state":   best_state,
        "train_losses": all_train_loss,
        "val_losses":   all_val_loss,
        "scaler":       scaler,
        "feature_cols": feature_cols,
    }


# ─── VISUALIZATION ─────────────────────────────────────────────────────────────

def plot_loss_curves(results: Dict, save_path: str = "plots/loss_curves.png"):
    os.makedirs("plots", exist_ok=True)
    fig, axes = plt.subplots(1, len(results["train_losses"]),
                             figsize=(4 * len(results["train_losses"]), 4),
                             sharey=True)
    fig.suptitle(f"{results['model_name']} — Loss Curves (horizon {results['horizon_hours']}h)")

    for i, (t_loss, v_loss) in enumerate(zip(results["train_losses"], results["val_losses"])):
        ax = axes[i] if len(results["train_losses"]) > 1 else axes
        ax.plot(t_loss, label="Train")
        ax.plot(v_loss, label="Val")
        ax.set_title(f"Fold {i+1}")
        ax.legend()
        ax.set_xlabel("Epoch")

    plt.tight_layout()
    plt.savefig(save_path, dpi=150)
    print(f"[Plot] Saved → {save_path}")


def plot_attention_heatmap(model, sample_x: torch.Tensor, save_path: str = "plots/attention.png"):
    """
    Visualize attention weights for a single sample.
    Only works for LSTMAttention model.
    """
    os.makedirs("plots", exist_ok=True)
    model.eval()
    with torch.no_grad():
        _ = model(sample_x.unsqueeze(0))  # (1, seq_len, n_feat)

    weights = model.get_attention_weights()  # (1, seq_len, seq_len)
    if weights is None:
        print("[Attention] No weights available — use lstm_attention model.")
        return

    w = weights[0].numpy()   # (seq_len, seq_len)
    plt.figure(figsize=(10, 8))
    sns.heatmap(w, cmap="viridis", cbar=True)
    plt.title("Self-Attention Weights (LSTM+Attention)")
    plt.xlabel("Key time step")
    plt.ylabel("Query time step")
    plt.tight_layout()
    plt.savefig(save_path, dpi=150)
    print(f"[Plot] Attention heatmap saved → {save_path}")


def compare_models(all_results: List[Dict]):
    """Print side-by-side comparison table for all trained models."""
    rows = []
    for r in all_results:
        avg = {k: np.mean([m[k] for m in r["fold_metrics"]]) for k in ["accuracy", "f1", "roc_auc", "mcc"]}
        rows.append({"model": r["model_name"], "horizon": f"{r['horizon_hours']}h", **avg})

    comp_df = pd.DataFrame(rows).round(4)
    print("\n" + comp_df.to_string(index=False))
    comp_df.to_csv("plots/model_comparison.csv", index=False)
    return comp_df

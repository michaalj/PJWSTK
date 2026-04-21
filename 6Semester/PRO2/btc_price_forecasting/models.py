"""
BTC Price Direction Forecasting — Model Architectures
======================================================
Models:
  1. CNN1D          — 1D Convolutional baseline
  2. LSTMModel      — Vanilla LSTM
  3. LSTMAttention  — LSTM with Scaled Dot-Product Attention (main model)

All models output a single logit (use BCEWithLogitsLoss during training).
"""

import torch
import torch.nn as nn
import torch.nn.functional as F


# ─── 1. 1D-CNN BASELINE ────────────────────────────────────────────────────────

class CNN1D(nn.Module):
    """
    1D Convolutional Neural Network for time-series classification.
    Treats each feature channel independently across time steps.
    """

    def __init__(self, input_size: int, seq_len: int, dropout: float = 0.3):
        super().__init__()

        self.conv_block = nn.Sequential(
            nn.Conv1d(input_size, 64, kernel_size=3, padding=1),
            nn.BatchNorm1d(64),
            nn.ReLU(),
            nn.Dropout(dropout),

            nn.Conv1d(64, 128, kernel_size=3, padding=1),
            nn.BatchNorm1d(128),
            nn.ReLU(),
            nn.MaxPool1d(kernel_size=2),
            nn.Dropout(dropout),

            nn.Conv1d(128, 64, kernel_size=3, padding=1),
            nn.BatchNorm1d(64),
            nn.ReLU(),
        )

        # Compute flattened size after conv + pool
        conv_out_len = seq_len // 2
        self.fc = nn.Sequential(
            nn.Flatten(),
            nn.Linear(64 * conv_out_len, 128),
            nn.ReLU(),
            nn.Dropout(dropout),
            nn.Linear(128, 1)
        )

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        # x: (batch, seq_len, input_size) → permute for Conv1d
        x = x.permute(0, 2, 1)          # (batch, input_size, seq_len)
        x = self.conv_block(x)
        return self.fc(x).squeeze(-1)   # (batch,)


# ─── 2. VANILLA LSTM ───────────────────────────────────────────────────────────

class LSTMModel(nn.Module):
    """
    Multi-layer LSTM with dropout for time-series binary classification.
    """

    def __init__(
        self,
        input_size: int,
        hidden_size: int = 128,
        num_layers: int = 2,
        dropout: float = 0.3,
    ):
        super().__init__()

        self.lstm = nn.LSTM(
            input_size=input_size,
            hidden_size=hidden_size,
            num_layers=num_layers,
            batch_first=True,
            dropout=dropout if num_layers > 1 else 0.0,
        )

        self.head = nn.Sequential(
            nn.Dropout(dropout),
            nn.Linear(hidden_size, 64),
            nn.ReLU(),
            nn.Linear(64, 1)
        )

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        # x: (batch, seq_len, input_size)
        out, _ = self.lstm(x)           # (batch, seq_len, hidden)
        last    = out[:, -1, :]         # take last time step
        return self.head(last).squeeze(-1)


# ─── 3. LSTM + SELF-ATTENTION (MAIN MODEL) ─────────────────────────────────────

class ScaledDotAttention(nn.Module):
    """
    Single-head Scaled Dot-Product Attention over LSTM hidden states.
    Returns context vector and attention weights (for visualization).
    """

    def __init__(self, hidden_size: int):
        super().__init__()
        self.scale = hidden_size ** 0.5
        self.query = nn.Linear(hidden_size, hidden_size, bias=False)
        self.key   = nn.Linear(hidden_size, hidden_size, bias=False)
        self.value = nn.Linear(hidden_size, hidden_size, bias=False)

    def forward(self, hidden: torch.Tensor):
        # hidden: (batch, seq_len, hidden_size)
        Q = self.query(hidden)   # (batch, seq_len, hidden)
        K = self.key(hidden)
        V = self.value(hidden)

        scores  = torch.bmm(Q, K.transpose(1, 2)) / self.scale   # (batch, seq, seq)
        weights = F.softmax(scores, dim=-1)                        # attention map
        context = torch.bmm(weights, V)                            # (batch, seq, hidden)

        # Mean-pool context across time (could also take last step)
        context = context.mean(dim=1)   # (batch, hidden)
        return context, weights


class LSTMAttention(nn.Module):
    """
    LSTM + Self-Attention for BTC direction classification.

    Key academic feature: `get_attention_weights()` returns attention maps
    that can be visualized as heatmaps over time steps.
    """

    def __init__(
        self,
        input_size: int,
        hidden_size: int = 128,
        num_layers: int = 2,
        dropout: float = 0.3,
    ):
        super().__init__()

        self.lstm = nn.LSTM(
            input_size=input_size,
            hidden_size=hidden_size,
            num_layers=num_layers,
            batch_first=True,
            dropout=dropout if num_layers > 1 else 0.0,
            bidirectional=False,
        )

        self.attention = ScaledDotAttention(hidden_size)
        self._last_attn_weights = None  # store for visualization

        self.head = nn.Sequential(
            nn.LayerNorm(hidden_size),
            nn.Dropout(dropout),
            nn.Linear(hidden_size, 64),
            nn.GELU(),
            nn.Linear(64, 1)
        )

    def forward(self, x: torch.Tensor) -> torch.Tensor:
        # x: (batch, seq_len, input_size)
        out, _  = self.lstm(x)                          # (batch, seq_len, hidden)
        context, attn_w = self.attention(out)            # context: (batch, hidden)
        self._last_attn_weights = attn_w.detach().cpu() # save for heatmap
        return self.head(context).squeeze(-1)            # (batch,)

    def get_attention_weights(self) -> torch.Tensor:
        """Return attention weights from last forward pass. Shape: (batch, seq, seq)."""
        return self._last_attn_weights


# ─── MODEL FACTORY ─────────────────────────────────────────────────────────────

def get_model(
    name: str,
    input_size: int,
    seq_len: int,
    **kwargs
) -> nn.Module:
    """
    Factory function. name ∈ {'cnn1d', 'lstm', 'lstm_attention'}

    Example:
        model = get_model('lstm_attention', input_size=30, seq_len=48)
    """
    name = name.lower()
    models = {
        "cnn1d":         lambda: CNN1D(input_size, seq_len, **kwargs),
        "lstm":          lambda: LSTMModel(input_size, **kwargs),
        "lstm_attention":lambda: LSTMAttention(input_size, **kwargs),
    }
    if name not in models:
        raise ValueError(f"Unknown model '{name}'. Choose from: {list(models.keys())}")

    model = models[name]()
    n_params = sum(p.numel() for p in model.parameters() if p.requires_grad)
    print(f"[Model] {name} | Trainable params: {n_params:,}")
    return model


# ─── QUICK SANITY CHECK ────────────────────────────────────────────────────────

if __name__ == "__main__":
    BATCH, SEQ, FEAT = 32, 48, 30
    x = torch.randn(BATCH, SEQ, FEAT)

    for name in ["cnn1d", "lstm", "lstm_attention"]:
        model = get_model(name, input_size=FEAT, seq_len=SEQ)
        out   = model(x)
        print(f"  Output shape: {out.shape} ✓\n")

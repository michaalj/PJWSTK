# Lab 4 — Fuzzy Logic Speed Control

Control robot speed based on obstacle distance and surface slipperiness using a Mamdani fuzzy inference system.

## Hardware

| Pin | Function |
|---|---|
| 11 | HC-SR04 Trigger |
| 12 | HC-SR04 Echo |
| A0 / A1 | IN1 / IN2 — left motor direction |
| 5 | ENA — left motor speed (PWM) |
| A2 / A3 | IN3 / IN4 — right motor direction |
| 6 | ENB — right motor speed (PWM) |

## Fuzzy Inference Pipeline

### Phase 1 — Fuzzification

**Distance** is mapped to three overlapping membership functions:

| Set | Range | Peak |
|---|---|---|
| `far` | 70–∞ cm | ≥ 100 cm → 1.0 |
| `near` | 50–100 cm | 75 cm |
| `veryNear` | 0–70 cm | ≤ 50 cm → 1.0 |

**Slipperiness** (0–100+) is mapped to three sets:

| Set | Range |
|---|---|
| `low` | 0–60 (full at ≤ 30) |
| `medium` | 30–90 |
| `high` | 60–∞ (full at ≥ 90) |

### Phase 2 — Rule Evaluation

9 rules combine distance × slipperiness → target speed (PWM):

| Distance \ Slip | Low | Medium | High |
|---|---|---|---|
| Far | 255 | 200 | 150 |
| Near | 150 | 100 | 75 |
| Very Near | 30 | 20 | 0 |

Rule weight = product of both membership values.

### Phase 3 — Defuzzification

Center of gravity (weighted average):

```
finalSpeed = Σ(weight × speed) / Σ(weight)
```

## Adjusting Slipperiness

The `slipperiness` variable (default `1000`) is used both as the fuzzy input and as the loop delay. In a real deployment, replace this with a sensor reading (e.g. from an IMU measuring wheel slip). For testing, set it manually:

```cpp
int slipperiness = 20;   // low → robot runs fast
int slipperiness = 80;   // medium
int slipperiness = 200;  // high → robot slows significantly
```

## Serial Debug Output

Each loop prints membership values, weight sum, and weighted speed sum — useful for verifying the fuzzy logic behaviour without an oscilloscope.

## Files

| File | Description |
|---|---|
| `Lab4-FuzzyControl.ino` | Arduino sketch |
| `LAB4_ISS_sterowniki_rozmyte (1).pdf` | Original lab assignment |

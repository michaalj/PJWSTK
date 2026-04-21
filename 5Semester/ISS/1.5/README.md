# Lab 1.5 — System Identification & Wall Approach

Identify DC motor parameters and design a closed-loop PID controller to drive the robot as fast as possible from 5.2 m and stop exactly 20 cm from a wall.

## Task Summary

The robot starts 5.2 m (520 cm) in front of a wall. It must:
- approach at maximum speed
- brake smoothly
- stop at exactly 20 cm without collision

The DC motor is modelled as:

```
G(s) = k / (s * (1 + s*T))
```

where **k** is the motor gain and **T** is the time constant.

## Assignment Steps (from lab PDF)

1. Identify **k** and **T** from the motor's step response (apply fixed voltage, record rotation angle over time)
2. Design open-loop control and simulate
3. Design a **P** controller and simulate
4. Design a **PI** controller — tune gains, simulate, find the stability range of gains
5. Design a **PID** controller — explain the role of P, I, D terms
6. Compute the closed-loop transfer function (plant + PID), check stability
7. Find the state-space model for the transfer function, compare step responses
8. Plot **Bode diagrams** for the open-loop system — determine phase and gain margins
9. Apply **Padé approximation** to model transport delay — find the delay threshold that destabilises the system
10. Apply a **discrete controller** — find the minimum stable sampling frequency

## Implementation (`Lab15-WallApproach.ino`)

### Hardware

| Pin | Function |
|---|---|
| 11 | HC-SR04 Trigger |
| 12 | HC-SR04 Echo |
| A0–A3, 5, 6 | Motor driver (same as Lab 1) |

### Control Strategy

| Zone | Behaviour |
|---|---|
| distance > 80 cm | Full speed (PWM = 200) |
| 20 cm < distance ≤ 80 cm | PID closed-loop braking |
| distance ≤ 20 cm | Hard stop |

Default PID gains: `Kp = 2.5`, `Ki = 0.08`, `Kd = 1.2`

### Tuning

Run a step-response test (apply fixed PWM, log encoder pulses over time) and fit the curve to `G(s) = k / (s*(1+sT))` to find your robot's specific **k** and **T**. Adjust `MOTOR_K`, `MOTOR_T`, and the PID gains in the sketch accordingly.

## Files

| File | Description |
|---|---|
| `Lab15-WallApproach.ino` | Arduino sketch |
| `ISS_projekt1_5 (1).pdf` | Original project assignment |

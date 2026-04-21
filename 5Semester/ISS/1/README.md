# Lab 1 — Odometry

Navigate the AlphaBot by distance and angle using wheel encoder feedback.

## Task

Control the robot via Serial commands. The robot executes each command in sequence, using encoder pulse counting to measure exactly how far it has moved or rotated.

## Hardware

| Pin | Function |
|---|---|
| A0 / A1 | IN1 / IN2 — left motor direction |
| 5 | ENA — left motor speed (PWM) |
| A2 / A3 | IN3 / IN4 — right motor direction |
| 6 | ENB — right motor speed (PWM) |
| 2 (INT0) | Left wheel encoder |
| 3 (INT1) | Right wheel encoder |

**Robot constants:** wheel diameter = 6.5 cm · wheel track = 13 cm · 21 ticks/revolution

## Serial Command Format

Connect at **9600 baud**. Send space-separated command–value pairs:

```
F 50 L 90 F 30 R 45 B 20
```

| Command | Argument | Action |
|---|---|---|
| `F` | distance (cm) | Drive forward |
| `B` | distance (cm) | Drive backward |
| `L` | angle (degrees) | Pivot left in place |
| `R` | angle (degrees) | Pivot right in place |

Commands are processed one at a time. There is a short pause between each to let the robot settle.

## Algorithm

**Straight movement (F / B):**  
Calculates the required number of encoder ticks for the target distance.  
During movement, compares left and right pulse counts and proportionally adjusts motor speeds (gain = 0.3) to keep the robot driving straight. Speed is constrained to 120–185 PWM.

**Rotation (L / R):**  
Calculates arc length for the given angle using the wheel track as turn diameter.  
One wheel drives forward, the other backward. Stops when the outer encoder reaches the target tick count.

## Files

| File | Description |
|---|---|
| `Lab1-Odometria.ino` | Arduino sketch |
| `LAB1_ISS_Odometria 1.pdf` | Original lab assignment |

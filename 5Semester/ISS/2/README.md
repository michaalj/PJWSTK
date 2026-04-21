# Lab 2 — PID Line Follower

Follow a black line on a white surface using a 5-channel reflectance sensor array and a PID feedback controller.

## Hardware

| Pin | Function |
|---|---|
| A0 / A1 | IN1 / IN2 — left motor direction |
| 5 | ENA — left motor speed (PWM) |
| A2 / A3 | IN3 / IN4 — right motor direction |
| 6 | ENB — right motor speed (PWM) |
| TRSensors | 5-channel reflectance array (I2C / dedicated pins) |

## Setup — Sensor Calibration

On power-up the robot spins in place for ~400 samples to calibrate the reflectance sensors across the line. Make sure the robot straddles the line at startup.

## Algorithm

### 1. Position reading

`trs.readLine()` returns a value from **0** (line under sensor 1) to **4000** (line under sensor 5).  
Centre = **2000**.

```
error = position - 2000
```

### 2. Sigmoid non-linear scaling

Scales small errors gently and large errors aggressively — prevents oscillation on straight sections while keeping fast recovery on tight curves.

```
scale = 6.0
sigmoidScale(e) = (scale * e²) / (scale * e² + (2001 - |e|)²)
scaledError = error * sigmoidScale(error)
```

### 3. PID

```
output = Kp * scaledError
       + Ki * ∫scaledError dt
       + Kd * Δ(scaledError)
```

### 4. Motor output

```
leftSpeed  = baseSpeed - output / 2    (clamped 80–250)
rightSpeed = baseSpeed + output / 2    (clamped 80–250)
```

### 5. Line-lost recovery

| Condition | Action |
|---|---|
| Line lost left (error = −2001) | Left = 250, Right = 5 |
| Line lost right (error = +2001) | Left = 5, Right = 250 |

## Default Gains

| Parameter | Value |
|---|---|
| `Kp` | 0.3 |
| `Ki` | 0.0001 |
| `Kd` | 0.3 |
| `baseSpeed` | 110 PWM |

## Dependencies

The `TRSensors` library is required. Extract **`TRSensorsMod.zip`** into your Arduino `libraries/` folder before compiling.

## Files

| File | Description |
|---|---|
| `Lab2-PID.ino` | Arduino sketch |
| `TRSensorsMod.zip` | TRSensors library |
| `LAB2_ISS_PID.pdf` | Original lab assignment |

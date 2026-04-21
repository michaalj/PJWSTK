# Lab 3 — Balance Beam

Keep a ball at the centre of a balance beam by controlling a servo with a PID controller. A Sharp IR distance sensor measures the ball's position along the beam.

## Hardware

| Pin | Function |
|---|---|
| A0 | Sharp IR distance sensor |
| 9 | Servo signal |

> **Important:** The Sharp IR sensor only works correctly when powered from the battery pack. It does not produce reliable readings over USB power alone.

## Principle

The Sharp sensor response follows a **1/x curve** with respect to distance. The reading is linearized using the transformation:

```
distance = 10000 / (rawAnalog - 30) - 53
```

After transformation, a value of **0** represents the ball at the centre of the beam. The PID controller drives the servo to tilt the beam until the error reaches zero.

```
error = 0 - distance
servoPosition = 82° + PID(error)
```

The servo neutral position (82°) keeps the beam horizontal. Positive PID output tilts the beam in one direction; negative tilts it the other.

## Sigmoid Scaling

The sigmoid function amplifies large errors while keeping small corrections gentle, preventing servo hunting near the setpoint:

```
sigmoidScale(e) = (2 * e²) / (2 * e² + (20 - |e|)²)    for |e| < 20
               = 1.0                                       for |e| ≥ 20
```

## Default Gains

| Parameter | Value |
|---|---|
| `Kp` | 0.03 |
| `Ki` | 0.00002 |
| `Kd` | 0.5 |
| Servo neutral | 82° |

## Calibration

The transform constants (`-30`, `-53`) are derived empirically. If you change the sensor mounting position or beam geometry, re-measure the sensor curve and re-fit the constants.

Steps:
1. Place the ball at several known positions along the beam
2. Record the raw analog value at each position
3. Fit `y = a / (x - b) + c` to the data
4. Update the transform constants accordingly

Measurement data from calibration is stored in the Excel files in this folder.

## Files

| File | Description |
|---|---|
| `Lab3-Balance.ino` | Arduino sketch |
| `LAB3-iss.xlsx` | Calibration data |
| `LAB3-iss-pomiary.xlsx` | Measurement data |

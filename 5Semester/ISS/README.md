# ISS — Intelligent Control Systems

Arduino labs for the **Intelligent Control Systems** course at PJWSTK, semester 5.  
Platform: **AlphaBot** differential-drive robot with Arduino Uno.

---

## Platform

| Spec | Value |
|---|---|
| Microcontroller | Arduino Uno |
| Wheel diameter | 6.5 cm |
| Wheel track | 13 cm |
| Encoder resolution | 21 ticks / revolution |
| Motor pins | IN1=A0, IN2=A1, ENA=5, IN3=A2, IN4=A3, ENB=6 |
| Encoder pins | Left = 2 (INT0), Right = 3 (INT1) |

Reference: [AlphaBot User Manual](AlphaBot-User-Manual2.pdf) · [Schematic](AlphaBot_Schematic.pdf)

---

## Labs

| Folder | Topic | Algorithm | Key Hardware |
|---|---|---|---|
| [1/](1/) | Odometry | Proportional encoder balancing | Wheel encoders |
| [1.5/](1.5/) | System ID + Wall Approach | PID closed-loop | HC-SR04 ultrasonic |
| [2/](2/) | Line Following | PID + sigmoid scaling | TRSensors 5-ch reflectance |
| [3/](3/) | Balance Beam | PID + 1/x linearisation | Sharp IR + servo |
| [4/](4/) | Obstacle Avoidance | Mamdani fuzzy logic | HC-SR04 ultrasonic |

Each folder contains its own README with full details, pin assignments, algorithm explanation, and tuning notes.

---

## Dependencies

| Library | Used in | Install |
|---|---|---|
| `TRSensors` | Lab 2 | Extract `2/TRSensorsMod.zip` into Arduino `libraries/` |
| `Servo.h` | Lab 3 | Arduino built-in |

---

## Quick Start

1. Open the `.ino` file for the desired lab in the Arduino IDE
2. Install any required libraries (see table above)
3. Select **Board: Arduino Uno** and the correct COM port
4. Upload

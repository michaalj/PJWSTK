// Lab 1.5 - System Identification and Closed-Loop Control
//
// Task: Robot starts 5.2m in front of a wall. Drive as fast as possible
//       and stop exactly 20cm from the wall without collision.
//
// DC motor transfer function: G(s) = k / (s * (1 + s*T))
//   k - motor gain (identified from step response)
//   T - motor time constant (identified from step response)
//
// Approach: PID controller in closed-loop. The sensor measures distance
// to the wall. Error = currentDistance - targetDistance.
// As error decreases toward 0, motor speed reduces smoothly.

const int TRIG_PIN = 11;
const int ECHO_PIN = 12;

const int IN1 = A0;
const int IN2 = A1;
const int ENA = 5;
const int IN3 = A2;
const int IN4 = A3;
const int ENB = 6;

// Motor transfer function parameters (identified from step response)
// Step: apply fixed PWM, record position (angle) over time
// Fit G(s) = k / (s*(1+sT)) to measured step response
const float MOTOR_K = 1.2;    // gain [rad/V] - adjust after identification
const float MOTOR_T = 0.15;   // time constant [s] - adjust after identification

// PID tuning parameters
// P: reduces distance quickly, I: eliminates steady-state offset, D: dampens overshoot
double Kp = 2.5;
double Ki = 0.08;
double Kd = 1.2;

const float TARGET_DISTANCE = 20.0;   // cm - stop 20cm from wall
const float START_DISTANCE  = 520.0;  // cm - robot starts 5.2m from wall
const int   BASE_SPEED      = 200;    // PWM for full-speed approach
const int   MIN_SPEED       = 60;     // minimum PWM to keep motors moving
const int   BRAKE_DISTANCE  = 80.0;   // cm - begin braking zone

double previousError = 0.0;
double integral      = 0.0;
unsigned long lastTime = 0;

bool running = true;

void setup() {
  pinMode(TRIG_PIN, OUTPUT);
  pinMode(ECHO_PIN, INPUT);

  pinMode(IN1, OUTPUT);
  pinMode(IN2, OUTPUT);
  pinMode(ENA, OUTPUT);
  pinMode(IN3, OUTPUT);
  pinMode(IN4, OUTPUT);
  pinMode(ENB, OUTPUT);

  Serial.begin(9600);

  // Drive forward while approaching
  digitalWrite(IN1, HIGH);
  digitalWrite(IN2, LOW);
  digitalWrite(IN3, LOW);
  digitalWrite(IN4, HIGH);

  lastTime = millis();
  Serial.println("Starting wall approach...");
}

float measureDistance() {
  digitalWrite(TRIG_PIN, LOW);
  delayMicroseconds(2);
  digitalWrite(TRIG_PIN, HIGH);
  delayMicroseconds(10);
  digitalWrite(TRIG_PIN, LOW);

  long duration = pulseIn(ECHO_PIN, HIGH, 30000);
  if (duration == 0) return 999.0;  // timeout = no obstacle detected
  return (duration * 0.0343) / 2.0;
}

int pidControl(float distance) {
  unsigned long now = millis();
  double dt = (now - lastTime) / 1000.0;
  if (dt <= 0.001) dt = 0.001;
  lastTime = now;

  double error = distance - TARGET_DISTANCE;

  double p = Kp * error;

  integral += error * dt;
  integral = constrain(integral, -500.0, 500.0);  // anti-windup
  double i = Ki * integral;

  double derivative = (error - previousError) / dt;
  double d = Kd * derivative;

  previousError = error;

  int speed = (int)(p + i + d);
  return constrain(speed, 0, BASE_SPEED);
}

void loop() {
  if (!running) return;

  float distance = measureDistance();

  Serial.print("Distance: ");
  Serial.print(distance);
  Serial.print(" cm | Target: ");
  Serial.print(TARGET_DISTANCE);
  Serial.print(" cm");

  if (distance <= TARGET_DISTANCE) {
    stopMotors();
    running = false;
    Serial.println("\nTarget reached - stopped.");
    return;
  }

  int speed;
  if (distance > BRAKE_DISTANCE) {
    speed = BASE_SPEED;
  } else {
    speed = pidControl(distance);
    speed = max(speed, MIN_SPEED);
  }

  analogWrite(ENA, speed);
  analogWrite(ENB, speed);

  Serial.print(" | Speed: ");
  Serial.println(speed);

  delay(20);
}

void stopMotors() {
  digitalWrite(IN1, LOW);
  digitalWrite(IN2, LOW);
  digitalWrite(IN3, LOW);
  digitalWrite(IN4, LOW);
  analogWrite(ENA, 0);
  analogWrite(ENB, 0);
}

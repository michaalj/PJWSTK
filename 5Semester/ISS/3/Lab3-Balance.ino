#include <Servo.h>
#include <math.h>

// Lab 3 - Balance Beam
//
// A Sharp IR distance sensor (A0) measures where the ball is on the beam.
// The sensor response follows a 1/x curve, so we linearize it with x' = 1/x.
// A PID controller tilts the servo to keep the ball at the center of the beam.
// Hardware: servo on pin 9, Sharp IR sensor on A0 (battery power required).

double Kp = 0.03;
double Ki = 0.00002;
double Kd = 0.5;

double previousError = 0.0;
double integral      = 0.0;
unsigned long lastTime = 0;

Servo myServo;

const int SENSOR_PIN   = A0;
const int SERVO_NEUTRAL = 82;   // degrees - beam level position

void setup() {
  myServo.attach(9);
  Serial.begin(9600);
  myServo.write(SERVO_NEUTRAL);
  lastTime = millis();
}

// Sigmoid scaling for smooth response across a small error range (max ~20 units)
double sigmoidScale(double error) {
  double scale  = 2.0;
  double absErr = abs(error);
  if (absErr >= 20.0) return 1.0;
  return (scale * pow(absErr, 2)) / (scale * pow(absErr, 2) + pow((20.0 - absErr), 2));
}

// Linearize Sharp IR sensor: raw analog reading -> distance in cm (approx)
// Calibration constants derived from empirical 1/x fit of the sensor curve
double transform(double rawInput) {
  if (rawInput <= 30.0) return 0.0;
  return 10000.0 / (rawInput - 30.0) - 53.0;
}

double pidAlgorithm(double error, double dt) {
  double scaled      = sigmoidScale(error);
  double scaledError = error * scaled;

  double p = Kp * scaledError;

  integral += scaledError * dt;
  double i = Ki * integral;

  double derivative = dt > 0 ? (scaledError - previousError) / dt : 0.0;
  double d          = Kd * derivative;

  previousError = scaledError;

  return p + i + d;
}

void loop() {
  unsigned long now = millis();
  double dt = (now - lastTime) / 1000.0;
  if (dt <= 0.001) dt = 0.001;
  lastTime = now;

  double rawValue   = analogRead(SENSOR_PIN);
  double distance   = transform(rawValue);

  // Setpoint = 0: after linearization, 0 means ball is at the center of the beam
  double error      = 0.0 - distance;
  double pidOutput  = pidAlgorithm(error, dt);

  int servoPos = constrain(SERVO_NEUTRAL + (int)pidOutput, 0, 180);
  myServo.write(servoPos);

  Serial.print("Raw: ");
  Serial.print(rawValue);
  Serial.print("  Dist: ");
  Serial.print(distance);
  Serial.print("  Error: ");
  Serial.print(error);
  Serial.print("  PID: ");
  Serial.print(pidOutput);
  Serial.print("  Servo: ");
  Serial.println(servoPos);

  delay(20);
}

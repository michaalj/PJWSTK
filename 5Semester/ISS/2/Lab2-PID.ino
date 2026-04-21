#include "TRSensors.h"
#include <math.h>

#define NUM_SENSORS 5

const int IN1 = A0;
const int IN2 = A1;
const int ENA = 5;
const int IN3 = A2;
const int IN4 = A3;
const int ENB = 6;

unsigned int sensorValues[NUM_SENSORS];
TRSensors trs;

double Kp = 0.3;
double Ki = 0.0001;
double Kd = 0.3;

double previousError = 0;
double integral      = 0;
int    baseSpeed     = 110;

unsigned long lastTime = 0;

void setup() {
  pinMode(IN1, OUTPUT);
  pinMode(IN2, OUTPUT);
  pinMode(ENA, OUTPUT);
  pinMode(IN3, OUTPUT);
  pinMode(IN4, OUTPUT);
  pinMode(ENB, OUTPUT);

  Serial.begin(9600);
  trs = TRSensors();

  // Spin in place to calibrate sensors over the line
  digitalWrite(IN1, LOW);
  digitalWrite(IN2, HIGH);
  digitalWrite(IN3, HIGH);
  digitalWrite(IN4, LOW);

  for (int i = 0; i < 400; i++) {
    trs.calibrate();
  }

  analogWrite(ENA, baseSpeed);
  analogWrite(ENB, baseSpeed);
}

// Non-linear scaling: amplifies large errors, keeps small errors gentle
double sigmoidScale(int error) {
  double scale = 6.0;
  double absErr = abs(error);
  double output = (scale * pow(absErr, 2)) / (scale * pow(absErr, 2) + pow((2001 - absErr), 2));
  return output;
}

int pidAlgorithm(int error, double dt) {
  double scaled      = sigmoidScale(error);
  double scaledError = error * scaled;

  double p = Kp * scaledError;

  integral += scaledError * dt;
  double i = Ki * integral;

  double derivative = (scaledError - previousError);
  double d          = Kd * derivative;

  previousError = scaledError;

  return (int)(p + i + d);
}

void loop() {
  unsigned long currentTime = millis();
  double dt = (currentTime - lastTime) / 1000.0;
  if (dt <= 0) dt = 0.001;
  lastTime = currentTime;

  int position = trs.readLine(sensorValues);
  int error    = position - 2000;  // 2000 = center of 5-sensor array (range 0-4000)

  if (error == -2001) {
    // Line lost to the left - spin right
    analogWrite(ENA, 250);
    analogWrite(ENB, 5);
  } else if (error == 2001) {
    // Line lost to the right - spin left
    analogWrite(ENA, 5);
    analogWrite(ENB, 250);
  } else {
    int output = pidAlgorithm(error, dt);

    int leftSpeed  = constrain(baseSpeed - output / 2, 80, 250);
    int rightSpeed = constrain(baseSpeed + output / 2, 80, 250);

    analogWrite(ENA, leftSpeed);
    analogWrite(ENB, rightSpeed);
  }

  delay(5);
}

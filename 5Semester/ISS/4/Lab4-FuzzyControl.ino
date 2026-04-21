const int TRIG_PIN = 11;
const int ECHO_PIN = 12;

const int IN1 = A0;
const int IN2 = A1;
const int ENA = 5;
const int IN3 = A2;
const int IN4 = A3;
const int ENB = 6;

long  duration;
float distance;
int   slipperiness = 1000;  // surface slipperiness value (ms delay also used as proxy)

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

  // Drive forward
  digitalWrite(IN1, HIGH);
  digitalWrite(IN2, LOW);
  digitalWrite(IN3, LOW);
  digitalWrite(IN4, HIGH);
}

void loop() {
  distance = measureDistance();

  Serial.print("Distance: ");
  Serial.print(distance);
  Serial.println(" cm");

  int speed = fuzzyControl(distance, slipperiness);

  analogWrite(ENA, speed);
  analogWrite(ENB, speed * 0.91);  // right motor calibration offset

  delay(slipperiness);
}

float measureDistance() {
  digitalWrite(TRIG_PIN, LOW);
  delayMicroseconds(2);
  digitalWrite(TRIG_PIN, HIGH);
  delayMicroseconds(10);
  digitalWrite(TRIG_PIN, LOW);

  duration = pulseIn(ECHO_PIN, HIGH);
  return (duration * 0.0343) / 2.0;
}

int fuzzyControl(float distance, float slip) {
  // Phase 1: Fuzzification

  // Distance membership functions
  float far       = 0.0;
  float near      = 0.0;
  float veryNear  = 0.0;

  if (distance >= 100) {
    far = 1.0;
  } else if (distance > 70 && distance < 100) {
    far = (distance - 70) / 30.0;
  }

  if (distance > 50 && distance < 100) {
    if (distance <= 75) {
      near = (distance - 50) / 25.0;
    } else {
      near = (100 - distance) / 25.0;
    }
  }

  if (distance <= 50) {
    veryNear = 1.0;
  } else if (distance > 50 && distance < 70) {
    veryNear = (70 - distance) / 20.0;
  }

  // Slipperiness membership functions
  float slipLow    = 0.0;
  float slipMedium = 0.0;
  float slipHigh   = 0.0;

  if (slip <= 30) {
    slipLow = 1.0;
  } else if (slip > 30 && slip <= 60) {
    slipLow    = (60 - slip) / 30.0;
    slipMedium = (slip - 30) / 30.0;
  } else if (slip > 60 && slip <= 90) {
    slipMedium = (90 - slip) / 30.0;
    slipHigh   = (slip - 60) / 30.0;
  } else if (slip > 90) {
    slipHigh = 1.0;
  }

  // Phase 2: Rule evaluation (Mamdani min, simplified to product)
  float weightSum        = 0.0;
  float weightedSpeedSum = 0.0;

  // Rules: far
  if (far > 0 && slipLow > 0) {
    float w = far * slipLow;
    weightSum += w; weightedSpeedSum += w * 255;
  }
  if (far > 0 && slipMedium > 0) {
    float w = far * slipMedium;
    weightSum += w; weightedSpeedSum += w * 200;
  }
  if (far > 0 && slipHigh > 0) {
    float w = far * slipHigh;
    weightSum += w; weightedSpeedSum += w * 150;
  }

  // Rules: near
  if (near > 0 && slipLow > 0) {
    float w = near * slipLow;
    weightSum += w; weightedSpeedSum += w * 150;
  }
  if (near > 0 && slipMedium > 0) {
    float w = near * slipMedium;
    weightSum += w; weightedSpeedSum += w * 100;
  }
  if (near > 0 && slipHigh > 0) {
    float w = near * slipHigh;
    weightSum += w; weightedSpeedSum += w * 75;
  }

  // Rules: very near
  if (veryNear > 0 && slipLow > 0) {
    float w = veryNear * slipLow;
    weightSum += w; weightedSpeedSum += w * 30;
  }
  if (veryNear > 0 && slipMedium > 0) {
    float w = veryNear * slipMedium;
    weightSum += w; weightedSpeedSum += w * 20;
  }
  if (veryNear > 0 && slipHigh > 0) {
    float w = veryNear * slipHigh;
    weightSum += w; weightedSpeedSum += w * 0;
  }

  // Phase 3: Defuzzification (center of gravity)
  int finalSpeed = 0;
  if (weightSum > 0) {
    finalSpeed = (int)(weightedSpeedSum / weightSum);
  }

  Serial.print("Far: ");     Serial.print(far);
  Serial.print(", Near: ");  Serial.print(near);
  Serial.print(", VeryNear: "); Serial.println(veryNear);

  Serial.print("SlipLow: ");    Serial.print(slipLow);
  Serial.print(", SlipMed: ");  Serial.print(slipMedium);
  Serial.print(", SlipHigh: "); Serial.println(slipHigh);

  Serial.print("WeightSum: "); Serial.print(weightSum);
  Serial.print(", WeightedSpeedSum: "); Serial.println(weightedSpeedSum);

  return constrain(finalSpeed, 0, 255);
}

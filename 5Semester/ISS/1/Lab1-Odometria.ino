const int IN1 = A0;
const int IN2 = A1;
const int ENA = 5;
const int IN3 = A2;
const int IN4 = A3;
const int ENB = 6;
const int ENCODER_LEFT_PIN = 2;
const int ENCODER_RIGHT_PIN = 3;

const float WHEEL_DIAMETER = 6.5;       // cm
const int TICKS_PER_REVOLUTION = 21;
const float WHEEL_TRACK = 13.0;         // cm, distance between wheels

volatile int leftPulseCount = 0;
volatile int rightPulseCount = 0;

String inputString = "";

void setup() {
  pinMode(IN1, OUTPUT);
  pinMode(IN2, OUTPUT);
  pinMode(ENA, OUTPUT);
  pinMode(IN3, OUTPUT);
  pinMode(IN4, OUTPUT);
  pinMode(ENB, OUTPUT);

  pinMode(ENCODER_LEFT_PIN, INPUT);
  pinMode(ENCODER_RIGHT_PIN, INPUT);

  attachInterrupt(digitalPinToInterrupt(ENCODER_LEFT_PIN), countLeftPulse, RISING);
  attachInterrupt(digitalPinToInterrupt(ENCODER_RIGHT_PIN), countRightPulse, RISING);

  Serial.begin(9600);
  stopMotors();
  Serial.println("Enter commands (e.g. F 50 L 90 R 180 B 30):");
}

void countLeftPulse() {
  leftPulseCount++;
}

void countRightPulse() {
  rightPulseCount++;
}

void loop() {
  if (Serial.available()) {
    inputString = Serial.readString();
    inputString.trim();
    processCommands(inputString);
    inputString = "";
    Serial.println("Enter next commands:");
  }
}

void processCommands(String commandString) {
  int currentIndex = 0;
  int nextIndex = 0;

  while (currentIndex < commandString.length()) {
    nextIndex = commandString.indexOf(' ', currentIndex);
    if (nextIndex == -1) break;

    String letter = commandString.substring(currentIndex, currentIndex + 1);
    currentIndex = nextIndex + 1;

    nextIndex = commandString.indexOf(' ', currentIndex);
    if (nextIndex == -1) nextIndex = commandString.length();

    String numberString = commandString.substring(currentIndex, nextIndex);
    int number = numberString.toInt();

    Serial.print("Command: ");
    Serial.print(letter);
    Serial.print(" ");
    Serial.println(number);

    delay(500);

    if (letter == "F") {
      FORWARD(number);
    } else if (letter == "B") {
      BACKWARD(number);
    } else if (letter == "L") {
      LEFT(number);
    } else if (letter == "R") {
      RIGHT(number);
    }

    currentIndex = nextIndex + 1;
  }
}

void LEFT(int degrees) {
  float turnRadius = WHEEL_TRACK / 2.0;
  float turnCircumference = 2 * PI * turnRadius;
  float wheelCircumference = PI * WHEEL_DIAMETER;
  float turnDistance = (degrees / 360.0) * turnCircumference;
  int totalPulses = (turnDistance / (wheelCircumference / TICKS_PER_REVOLUTION)) / 2;

  leftPulseCount = 0;
  rightPulseCount = 0;

  turnLeft(120, 120);

  while (rightPulseCount < totalPulses) {
    delay(10);
  }

  stopMotors();
  delay(500);
}

void RIGHT(int degrees) {
  float turnRadius = WHEEL_TRACK / 2.0;
  float turnCircumference = 2 * PI * turnRadius;
  float wheelCircumference = PI * WHEEL_DIAMETER;
  float turnDistance = (degrees / 360.0) * turnCircumference;
  int totalPulses = (turnDistance / (wheelCircumference / TICKS_PER_REVOLUTION)) / 2;

  leftPulseCount = 0;
  rightPulseCount = 0;

  turnRight(120, 120);

  while (leftPulseCount < totalPulses) {
    delay(10);
  }

  stopMotors();
  delay(500);
}

void FORWARD(int distanceCm) {
  const float CORRECTION = 0.3;
  int Vl = 120;
  int Vr = 120;

  leftPulseCount = 0;
  rightPulseCount = 0;

  float distancePerTick = (PI * WHEEL_DIAMETER) / TICKS_PER_REVOLUTION;
  int totalPulses = distanceCm / distancePerTick;

  driveForward(Vl, Vr);
  delay(100);

  while ((leftPulseCount < totalPulses) && (rightPulseCount < totalPulses)) {
    int pulseDiff = (leftPulseCount - rightPulseCount) * 0.8;
    Vr += CORRECTION * pulseDiff;
    Vl -= CORRECTION * pulseDiff;

    Vl = constrain(Vl, 120, 185);
    Vr = constrain(Vr, 120, 185);

    driveForward(Vl, Vr);

    if (leftPulseCount < rightPulseCount) {
      analogWrite(ENB, 0);
      delay(10);
      analogWrite(ENB, Vr);
    } else if (rightPulseCount < leftPulseCount) {
      analogWrite(ENA, 0);
      delay(10);
      analogWrite(ENA, Vl);
    }

    delay(10);
  }

  stopMotors();
  delay(500);
}

void BACKWARD(int distanceCm) {
  const float CORRECTION = 0.3;
  int Vl = 120;
  int Vr = 120;

  leftPulseCount = 0;
  rightPulseCount = 0;

  float distancePerTick = (PI * WHEEL_DIAMETER) / TICKS_PER_REVOLUTION;
  int totalPulses = distanceCm / distancePerTick;

  driveBackward(Vl, Vr);
  delay(100);

  while ((leftPulseCount < totalPulses) && (rightPulseCount < totalPulses)) {
    int pulseDiff = (leftPulseCount - rightPulseCount) * 0.8;
    Vr += CORRECTION * pulseDiff;
    Vl -= CORRECTION * pulseDiff;

    Vl = constrain(Vl, 120, 185);
    Vr = constrain(Vr, 120, 185);

    driveBackward(Vl, Vr);

    if (leftPulseCount < rightPulseCount) {
      analogWrite(ENB, 0);
      delay(10);
      analogWrite(ENB, Vr);
    } else if (rightPulseCount < leftPulseCount) {
      analogWrite(ENA, 0);
      delay(10);
      analogWrite(ENA, Vl);
    }

    delay(10);
  }

  stopMotors();
  delay(500);
}

void driveForward(int leftWheel, int rightWheel) {
  digitalWrite(IN1, HIGH);
  digitalWrite(IN2, LOW);
  digitalWrite(IN3, LOW);
  digitalWrite(IN4, HIGH);
  analogWrite(ENA, leftWheel);
  analogWrite(ENB, rightWheel);
}

void driveBackward(int leftWheel, int rightWheel) {
  digitalWrite(IN1, LOW);
  digitalWrite(IN2, HIGH);
  digitalWrite(IN3, HIGH);
  digitalWrite(IN4, LOW);
  analogWrite(ENA, leftWheel);
  analogWrite(ENB, rightWheel);
}

void turnLeft(int leftWheel, int rightWheel) {
  digitalWrite(IN1, LOW);
  digitalWrite(IN2, HIGH);
  digitalWrite(IN3, LOW);
  digitalWrite(IN4, HIGH);
  analogWrite(ENA, leftWheel);
  analogWrite(ENB, rightWheel);
}

void turnRight(int leftWheel, int rightWheel) {
  digitalWrite(IN1, HIGH);
  digitalWrite(IN2, LOW);
  digitalWrite(IN3, HIGH);
  digitalWrite(IN4, LOW);
  analogWrite(ENA, leftWheel);
  analogWrite(ENB, rightWheel);
}

void stopMotors() {
  digitalWrite(IN1, LOW);
  digitalWrite(IN2, LOW);
  digitalWrite(IN3, LOW);
  digitalWrite(IN4, LOW);
  analogWrite(ENA, 0);
  analogWrite(ENB, 0);
}

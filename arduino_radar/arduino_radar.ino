#include <ESP32Servo.h>
#include <Adafruit_NeoPixel.h>

// Pins
#define TRIG_PIN 13
#define ECHO_PIN 12
#define SERVO_PIN 5
#define NEOPIXEL_PIN 4
#define NUMPIXELS 16

// Components
Servo myservo;
Adafruit_NeoPixel pixels(NUMPIXELS, NEOPIXEL_PIN, NEO_GRB + NEO_KHZ800);

// Globals
long currentDistance = 0;
int currentAngle = 0;

long getDistanceCM() {
  digitalWrite(TRIG_PIN, LOW);
  delayMicroseconds(2);
  digitalWrite(TRIG_PIN, HIGH);
  delayMicroseconds(10);
  digitalWrite(TRIG_PIN, LOW);
  long duration = pulseIn(ECHO_PIN, HIGH);
  return duration * 0.034 / 2;
}

void setup() {
  Serial.begin(9600);
  pinMode(TRIG_PIN, OUTPUT);
  pinMode(ECHO_PIN, INPUT);
  myservo.attach(SERVO_PIN);
  pixels.begin();
  pixels.clear();
  pixels.show();
}

void loop() {
  for (currentAngle = 0; currentAngle <= 180; currentAngle++) {
    myservo.write(currentAngle);
    delay(15);
    updateRadar();
  }
  for (currentAngle = 180; currentAngle >= 0; currentAngle--) {
    myservo.write(currentAngle);
    delay(15);
    updateRadar();
  }
}

void updateRadar() {
  currentDistance = getDistanceCM();

  // Send data to Processing
  Serial.print(currentAngle);
  Serial.print(",");
  Serial.print(currentDistance);
  Serial.println(".");

  // NeoPixel logic: turn red if object < 50cm
  if (currentDistance < 50) {
    for (int i = 0; i < NUMPIXELS; i++) {
      pixels.setPixelColor(i, pixels.Color(255, 0, 0)); // Red
    }
  } else {
    pixels.clear();
  }
  pixels.show();
}

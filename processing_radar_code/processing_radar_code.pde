import processing.serial.*;

Serial myPort;

int iAngle = 0;
int iDistance = 0;

// Distance buffer
final int BUFFER_SIZE = 5;
int[] distanceBuffer = new int[BUFFER_SIZE];
int bufferIndex = 0;
boolean bufferFilled = false;

// قائمة النقاط المكتشفة
ArrayList<PVector> detectedPoints = new ArrayList<PVector>();

void setup() {
  size(800, 600);
  println(Serial.list());
  myPort = new Serial(this, Serial.list()[0], 9600); // تأكد من البورت الصحيح
  myPort.bufferUntil('.');
  smooth();
}

void draw() {
  background(0);
  drawRadar();
  drawSweep();
  drawObject();          // إضافة نقطة جديدة (إن وجدت)
  drawDetectedPoints();  // عرض جميع النقاط السابقة
  drawText();
}

void serialEvent(Serial port) {
  String data = port.readStringUntil('.');
  if (data != null) {
    data = trim(data);
    int index = data.indexOf(",");
    if (index > 0 && index < data.length() - 1) {
      try {
        iAngle = int(data.substring(0, index));
        int newDistance = int(data.substring(index + 1));

        // تخزين القيمة في البفر
        distanceBuffer[bufferIndex] = newDistance;
        bufferIndex = (bufferIndex + 1) % BUFFER_SIZE;
        if (bufferIndex == 0) bufferFilled = true;

        // حساب المتوسط
        int count = bufferFilled ? BUFFER_SIZE : bufferIndex;
        int sum = 0;
        for (int i = 0; i < count; i++) {
          sum += distanceBuffer[i];
        }
        iDistance = sum / count;

        // مسح النقاط عند نهاية الدورة
        if (iAngle == 180) {
          detectedPoints.clear();
        }

      } catch (Exception e) {
        println("Parse error: " + data);
      }
    }
  }
}

void drawRadar() {
  pushMatrix();
  translate(width / 2, height / 2); // في وسط الشاشة
  noFill();
  stroke(0, 255, 0);
  strokeWeight(2);

  // الحلقات الشعاعية (المسافة)
  int[] radii = {100, 200, 250};
  String[] labels = {"40 cm", "80 cm", "100 cm"};
  for (int i = 0; i < radii.length; i++) {
    arc(0, 0, radii[i] * 2, radii[i] * 2, PI, TWO_PI);
    fill(0, 255, 0);
    textSize(12);
    textAlign(CENTER);
    text(labels[i], 0, -radii[i] - 5);
    noFill();
  }

  // الخطوط الزاوية
  for (int a = 30; a <= 150; a += 30) {
    float x = 250 * cos(radians(a));
    float y = -250 * sin(radians(a));
    line(0, 0, x, y);

    float tx = (250 + 20) * cos(radians(a));
    float ty = - (250 + 20) * sin(radians(a));
    fill(0, 255, 0);
    textAlign(CENTER, CENTER);
    text(a + "°", tx, ty);
    noFill();
  }

  // الخط المركزي
  line(-250, 0, 250, 0);
  popMatrix();
}

void drawSweep() {
  pushMatrix();
  translate(width / 2, height / 2); // في وسط الشاشة
  stroke(0, 255, 0);
  strokeWeight(3);
  float x = 250 * cos(radians(iAngle));
  float y = -250 * sin(radians(iAngle));
  line(0, 0, x, y);
  popMatrix();
}

void drawObject() {
  if (iDistance > 0 && iDistance < 90) {
    float maxDistanceCm = 100.0;
    float maxRadiusPx = 250.0;
    float r = map(iDistance, 0, maxDistanceCm, 0, maxRadiusPx);
    float x = r * cos(radians(iAngle));
    float y = -r * sin(radians(iAngle));
    detectedPoints.add(new PVector(x, y));
  }
}

void drawDetectedPoints() {
  pushMatrix();
  translate(width / 2, height / 2); // في وسط الشاشة
  fill(255, 0, 0);
  noStroke();
  for (PVector point : detectedPoints) {
    ellipse(point.x, point.y, 6, 6);
  }
  popMatrix();
}

void drawText() {
  fill(0);
  noStroke();
  rect(0, height - 50, width, 50);
  fill(0, 255, 0);
  textSize(20);
  textAlign(LEFT);
  text("Angle: " + iAngle + "°", 20, height - 20);
  text("Distance: " + iDistance + " cm", 200, height - 20);
}

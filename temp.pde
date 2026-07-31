// ================= PENALTY SHOOTOUT (BALL + GOAL ONLY) =================
// Classes: Goal, Ball
// Topics: Arrays (zones, shot history) + Transformation (translate/rotate)
// No goalkeeper - every shot is recorded as a goal once the ball arrives.
// ==========================================================================

Goal goal;
Ball ball;

int round = 1;
int totalRounds = 5;
int[] shotHistory; // array: which zone index was chosen each round

PVector shootSpot = new PVector(350, 380); // where the shooter/ball starts

boolean roundResolved = false;

void setup() {
  size(700, 460);
  goal = new Goal(220, 45, 260, 90);
  ball = new Ball(shootSpot.x, shootSpot.y);
  shotHistory = new int[totalRounds];
}

void draw() {
  background(230, 245, 235);

  // pitch
  noFill();
  stroke(100, 160, 60);
  strokeWeight(3);
  rect(40, 40, 620, 180);

  goal.display();
  ball.display();

  // shooter marker
  fill(216, 90, 48);
  noStroke();
  ellipse(shootSpot.x, shootSpot.y, 20, 20);

  // update moving ball
  ball.update();

  // check if this round is resolved
  if (!ball.isMoving && !roundResolved && ball.hasShot) {
    resolveRound();
  }

  drawScoreboard();

  if (round > totalRounds) {
    drawGameOver();
  }
}

void mousePressed() {
  if (round > totalRounds) return;      // game over, ignore clicks
  if (ball.isMoving) return;            // wait until ball settles
  if (roundResolved) {
    nextRound();
    return;
  }

  int zoneIndex = goal.getZoneClicked(mouseX, mouseY);
  if (zoneIndex != -1) {
    PVector target = goal.getZonePosition(zoneIndex);
    ball.shootTo(target, zoneIndex);
  }
}

void resolveRound() {
  roundResolved = true;
  shotHistory[round - 1] = ball.targetZoneIndex;
}

void nextRound() {
  round++;
  roundResolved = false;
  ball.reset(shootSpot.x, shootSpot.y);
}

void drawScoreboard() {
  fill(240);
  stroke(180);
  strokeWeight(1);
  rect(40, 410, 620, 36, 8);

  fill(30);
  noStroke();
  textAlign(LEFT);
  textSize(14);
  text("Round: " + min(round, totalRounds) + " / " + totalRounds, 60, 433);
  text(round <= totalRounds ? "Click a spot in the goal to shoot" : "Game over", 300, 433);
}

void drawGameOver() {
  fill(0, 180);
  rect(0, 0, width, height);
  fill(255);
  textAlign(CENTER);
  textSize(32);
  text("Shootout complete", width/2, 200);
  textSize(14);
  String historyStr = "";
  for (int i = 0; i < shotHistory.length; i++) {
    historyStr += str(shotHistory[i]);
    if (i < shotHistory.length - 1) historyStr += ", ";
  }
  text("Shot history: " + historyStr, width/2, 240);
}

// ================= GOAL CLASS =================
class Goal {
  float x, y, w, h;
  PVector[] zones;

  Goal(float x, float y, float w, float h) {
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;

    // 6 zones: top-left, top-center, top-right, bottom-left, bottom-center, bottom-right
    zones = new PVector[6];
    float colW = w / 3.0;
    float rowH = h / 2.0;
    int idx = 0;
    for (int row = 0; row < 2; row++) {
      for (int col = 0; col < 3; col++) {
        float zx = x + colW * col + colW / 2.0;
        float zy = y + rowH * row + rowH / 2.0;
        zones[idx] = new PVector(zx, zy);
        idx++;
      }
    }
  }

  void display() {
    // goal frame
    stroke(255);
    strokeWeight(6);
    noFill();
    rect(x, y, w, h);

    // zone markers
    for (int i = 0; i < zones.length; i++) {
      PVector z = zones[i];
      noStroke();
      fill(150, 200, 180, 120);
      ellipse(z.x, z.y, 44, 44);
      fill(40);
      textAlign(CENTER, CENTER);
      textSize(10);
      text(i, z.x, z.y);
    }
  }

  int getZoneClicked(float mx, float my) {
    for (int i = 0; i < zones.length; i++) {
      PVector z = zones[i];
      if (dist(mx, my, z.x, z.y) < 25) {
        return i;
      }
    }
    return -1;
  }

  PVector getZonePosition(int index) {
    return zones[index];
  }
}

// ================= BALL CLASS =================
class Ball {
  PVector pos;
  PVector target;
  boolean isMoving = false;
  boolean hasShot = false;
  int targetZoneIndex = -1;
  float speed = 12;
  float spinAngle = 0;

  Ball(float x, float y) {
    pos = new PVector(x, y);
  }

  void shootTo(PVector t, int zoneIndex) {
    target = t.copy();
    targetZoneIndex = zoneIndex;
    isMoving = true;
    hasShot = true;
  }

  void update() {
    if (isMoving) {
      PVector dir = PVector.sub(target, pos);
      float d = dir.mag();
      if (d < speed) {
        pos = target.copy();
        isMoving = false;
      } else {
        dir.normalize();
        dir.mult(speed);
        pos.add(dir);
        spinAngle += 0.5; // rotation for spin effect
      }
    }
  }

  void display() {
    pushMatrix();
    translate(pos.x, pos.y);
    rotate(spinAngle);
    fill(255);
    stroke(0);
    strokeWeight(1);
    ellipse(0, 0, 16, 16);
    line(0, 0, 8, 0); // marker line so rotation is visible
    popMatrix();
  }

  boolean hasArrived() {
    return !isMoving && hasShot;
  }

  void reset(float x, float y) {
    pos = new PVector(x, y);
    isMoving = false;
    hasShot = false;
    targetZoneIndex = -1;
    spinAngle = 0;
  }
}

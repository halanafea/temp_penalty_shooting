// ================= PENALTY SHOOTOUT (MERGED FINAL VERSION) =================
// Classes: Goal, Ball, Goalkeeper, Button
// Topics: Arrays (zones, shot history) + Transformation (translate/rotate)
//
// =============================================================================

Goal goal;
Ball ball;
Goalkeeper keeper;

int round = 1;
int totalRounds = 5;
int[] shotHistory;
int goals = 0;
int saves = 0;
String result = "";

PVector shootSpot = new PVector(350, 380);

boolean roundResolved = false;
Button playAgainBtn;

void setup() {
  size(700, 460);
  goal = new Goal(220, 45, 260, 90);
  ball = new Ball(shootSpot.x, shootSpot.y);
  keeper = new Goalkeeper(goal.x + goal.w / 2, goal.y + goal.h / 2);
  shotHistory = new int[totalRounds];
  playAgainBtn = new Button(width / 2 - 70, 300, 140, 40);
}

void draw() {
  background(230, 245, 235);

  // pitch outline
  noFill();
  stroke(100, 160, 60);
  strokeWeight(3);
  rect(40, 40, 620, 180);

  goal.display();

  // update and draw keeper behind the ball
  keeper.update();
  keeper.draw();

  ball.display();
  ball.update();

  // shooter marker
  fill(216, 90, 48);
  noStroke();
  ellipse(shootSpot.x, shootSpot.y, 20, 20);

  // wait for both animations to finish before resolving
  if (!ball.isMoving && !roundResolved && ball.hasShot && keeper.diveProgress >= 1.0) {
    resolveRound();
  }

  drawScoreboard();

  if (roundResolved && round <= totalRounds) {
    drawResult();
  }

  if (round > totalRounds) {
    drawGameOver();
  }
}

void mousePressed() {
  // game over - only the button advances
  if (round > totalRounds) {
    if (playAgainBtn.isClicked(mouseX, mouseY)) {
      resetGame();
    }
    return;
  }

  if (ball.isMoving) return; // still animating, ignore

  // advance to next round after result is shown
  if (roundResolved) {
    nextRound();
    return;
  }

  // check if player clicked a zone
  int zoneIndex = goal.getZoneClicked(mouseX, mouseY);
  if (zoneIndex != -1) {
    PVector target = goal.getZonePosition(zoneIndex);
    ball.shootTo(target, zoneIndex);
    keeper.dive(goal.zones); // keeper picks random zone simultaneously
  }
}

void resolveRound() {
  roundResolved = true;
  shotHistory[round - 1] = ball.targetZoneIndex;

  // compare where keeper dove vs where player shot
  if (ball.targetZoneIndex == keeper.choice) {
    result = "SAVED!";
    saves++;
  } else {
    result = "GOAL!";
    goals++;
  }
}

void nextRound() {
  round++;
  roundResolved = false;
  result = "";
  ball.reset(shootSpot.x, shootSpot.y);
  keeper.reset(goal.x + goal.w / 2, goal.y + goal.h / 2);
}

void resetGame() {
  round = 1;
  goals = 0;
  saves = 0;
  result = "";
  roundResolved = false;
  ball.reset(shootSpot.x, shootSpot.y);
  keeper.reset(goal.x + goal.w / 2, goal.y + goal.h / 2);
  shotHistory = new int[totalRounds];
}

void drawResult() {
  textAlign(CENTER);
  textSize(38);
  noStroke();
  if (result.equals("GOAL!")) {
    fill(255, 200, 0); // gold
  } else {
    fill(210, 40, 40); // red
  }
  text(result, width / 2, 320);

  fill(40);
  textSize(13);
  text("Click to continue", width / 2, 355);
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
  text("Goals: " + goals + "   Saves: " + saves, 260, 433);
  if (round <= totalRounds && !roundResolved && !ball.isMoving && !ball.hasShot) {
    fill(80);
    text("Click a spot in the goal to shoot", 430, 433);
  }
}

void drawGameOver() {
  fill(0, 180);
  rect(0, 0, width, height);
  fill(255);
  textAlign(CENTER);
  textSize(32);
  text("Shootout complete!", width / 2, 190);
  textSize(20);
  text("Goals: " + goals + "   Saves: " + saves, width / 2, 235);

  textSize(13);
  fill(200);
  String historyStr = "";
  for (int i = 0; i < shotHistory.length; i++) {
    historyStr += str(shotHistory[i]);
    if (i < shotHistory.length - 1) historyStr += ", ";
  }
  text("Shot history: " + historyStr, width / 2, 265);

  // play again button
  fill(255);
  stroke(255);
  strokeWeight(2);
  rect(playAgainBtn.x, playAgainBtn.y, playAgainBtn.w, playAgainBtn.h, 8);
  fill(30);
  noStroke();
  textAlign(CENTER, CENTER);
  textSize(16);
  text("Play again", playAgainBtn.x + playAgainBtn.w / 2.0, playAgainBtn.y + playAgainBtn.h / 2.0);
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
        spinAngle += 0.5;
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

  void reset(float x, float y) {
    pos = new PVector(x, y);
    isMoving = false;
    hasShot = false;
    targetZoneIndex = -1;
    spinAngle = 0;
  }
}

// ================= GOALKEEPER CLASS =================
// dives to a random zone when the shot is taken
// arms spread using nested pushMatrix / rotate as diveProgress goes 0 to 1
// lerp for movement, same idea as the ball but progress-based
class Goalkeeper {

  // position
  float startX, startY;
  float targetX, targetY;
  float x, y;

  // animation
  float diveProgress;
  boolean diving;
  float armAngle;

  // which zone the keeper picked - compared against ball.targetZoneIndex
  int choice;

  // body size
  float bodyW = 28;
  float bodyH = 48;
  float armLen = 30;
  float armH = 8;
  float headR = 12;

  float diveSpeed = 0.025;

  Goalkeeper(float startX, float startY) {
    this.startX = startX;
    this.startY = startY;
    reset(startX, startY);
  }

  // picks a random zone and starts the dive
  void dive(PVector[] zones) {
    choice = (int) random(zones.length);
    targetX = zones[choice].x;
    targetY = zones[choice].y;
    diving = true;
  }

  void update() {
    if (!diving) return;

    diveProgress += diveSpeed;
    if (diveProgress >= 1.0) {
      diveProgress = 1.0;
      diving = false;
    }

    // move keeper toward the zone
    x = lerp(startX, targetX, diveProgress);
    y = lerp(startY, targetY, diveProgress);

    // arms open up as the dive progresses
    armAngle = map(diveProgress, 0, 1, 0, HALF_PI);
  }

  void draw() {
    pushMatrix();
    translate(x, y);

    // body
    noStroke();
    fill(0, 160, 60);
    rectMode(CENTER);
    rect(0, 0, bodyW, bodyH, 4);

    // head
    fill(255, 210, 170);
    ellipse(0, -bodyH / 2.0 - headR, headR * 2, headR * 2);

    // left arm - pivots at the shoulder
    pushMatrix();
    translate(-bodyW / 2.0, -bodyH / 4.0);
    rotate(-armAngle);
    rectMode(CORNER);
    fill(0, 160, 60);
    rect(-armLen, -armH / 2.0, armLen, armH, 3);
    popMatrix();

    // right arm - same but mirrored
    pushMatrix();
    translate(bodyW / 2.0, -bodyH / 4.0);
    rotate(armAngle);
    rectMode(CORNER);
    fill(0, 160, 60);
    rect(0, -armH / 2.0, armLen, armH, 3);
    popMatrix();

    rectMode(CORNER);
    popMatrix();
  }

  // reset for next round
  void reset(float cx, float cy) {
    startX = cx;
    startY = cy;
    x = cx;
    y = cy;
    targetX = cx;
    targetY = cy;
    diveProgress = 0.0;
    diving = false;
    armAngle = 0.0;
    choice = -1;
  }
}

// ================= BUTTON CLASS =================
class Button {
  float x, y, w, h;

  Button(float x, float y, float w, float h) {
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
  }

  boolean isClicked(float mx, float my) {
    return mx > x && mx < x + w && my > y && my < y + h;
  }
}

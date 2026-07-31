// ================= PENALTY SHOOTOUT =================
// Classes: Goal, Ball, Goalkeeper
// Topics: Arrays (zones, shot history) + Transformation (translate/rotate)
// ======================================================

Goal goal;
Ball ball;
Goalkeeper keeper;

int round = 1;
int totalRounds = 5;
int goals = 0;
int saves = 0;
int[] shotHistory;      // array: which zone index was chosen each round
String[] resultHistory; // "GOAL" or "SAVE" per round

PVector shootSpot = new PVector(350, 380); // where the shooter/ball starts

boolean roundResolved = false;
String lastResultText = "";
int resultTimer = 0;

// simple button rectangle: x, y, w, h
Button playAgainBtn;

void setup() {
  size(700, 460);
  goal = new Goal(220, 45, 260, 90);
  ball = new Ball(shootSpot.x, shootSpot.y);
  keeper = new Goalkeeper(goal);
  shotHistory = new int[totalRounds];
  resultHistory = new String[totalRounds];
  playAgainBtn = new Button(width/2 - 70, 300, 140, 40);
}

void draw() {
  background(230, 245, 235);

  // pitch
  noFill();
  stroke(100, 160, 60);
  strokeWeight(3);
  rect(40, 40, 620, 180);

  goal.display();
  keeper.display();
  ball.display();

  // shooter marker
  fill(216, 90, 48);
  noStroke();
  ellipse(shootSpot.x, shootSpot.y, 20, 20);

  // update moving objects
  ball.update();
  keeper.update();

  // check if this round is resolved
  if (ball.isMoving == false && keeper.isMoving == false && !roundResolved && ball.hasShot) {
    resolveRound();
  }

  drawScoreboard();

  if (resultTimer > 0) {
    fill(0);
    textAlign(CENTER);
    textSize(28);
    text(lastResultText, width/2, 250);
    resultTimer--;
  }

  if (round > totalRounds) {
    drawGameOver();
  }
}

void mousePressed() {
  if (round > totalRounds) {
    if (playAgainBtn.isClicked(mouseX, mouseY)) {
      resetGame();
    }
    return; // game over, ignore all other clicks
  }
  if (ball.isMoving || keeper.isMoving) return; // wait until round settles
  if (roundResolved) {
    // start next round on click after result shown
    nextRound();
    return;
  }

  int zoneIndex = goal.getZoneClicked(mouseX, mouseY);
  if (zoneIndex != -1) {
    PVector target = goal.getZonePosition(zoneIndex);
    ball.shootTo(target, zoneIndex);
    keeper.diveRandom();
  }
}

void resolveRound() {
  roundResolved = true;
  shotHistory[round - 1] = ball.targetZoneIndex;

  boolean saved = (ball.targetZoneIndex == keeper.diveZoneIndex);
  if (saved) {
    saves++;
    lastResultText = "SAVED!";
    resultHistory[round - 1] = "SAVE";
  } else {
    goals++;
    lastResultText = "GOAL!";
    resultHistory[round - 1] = "GOAL";
  }
  resultTimer = 60;
}

void resetGame() {
  round = 1;
  goals = 0;
  saves = 0;
  roundResolved = false;
  lastResultText = "";
  resultTimer = 0;
  shotHistory = new int[totalRounds];
  resultHistory = new String[totalRounds];
  ball.reset(shootSpot.x, shootSpot.y);
  keeper.reset();
}

void nextRound() {
  round++;
  roundResolved = false;
  lastResultText = "";
  ball.reset(shootSpot.x, shootSpot.y);
  keeper.reset();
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
  text("Goals: " + goals, 220, 433);
  text("Saves: " + saves, 340, 433);
  text(round <= totalRounds ? "Click a spot in the goal to shoot" : "Game over - click to see results", 460, 433);
}

void drawGameOver() {
  fill(0, 180);
  rect(0, 0, width, height);
  fill(255);
  textAlign(CENTER);
  textSize(32);
  text("Final Score", width/2, 180);
  textSize(22);
  text("Goals: " + goals + "   Saves: " + saves, width/2, 220);
  textSize(14);
  String historyStr = "";
  for (int i = 0; i < shotHistory.length; i++) {
    historyStr += str(shotHistory[i]);
    if (i < shotHistory.length - 1) historyStr += ", ";
  }
  text("Shot history: " + historyStr, width/2, 260);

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
  int hoverZone = -1;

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

// ================= GOALKEEPER CLASS =================
class Goalkeeper {
  Goal goalRef;
  PVector pos;
  PVector homePos;
  boolean isMoving = false;
  int diveZoneIndex = -1;
  float speed = 8;

  Goalkeeper(Goal g) {
    goalRef = g;
    homePos = new PVector(g.x + g.w / 2.0, g.y + g.h / 2.0);
    pos = homePos.copy();
  }

  void diveRandom() {
    diveZoneIndex = int(random(goalRef.zones.length));
    isMoving = true;
  }

  void update() {
    if (isMoving) {
      PVector target = goalRef.getZonePosition(diveZoneIndex);
      PVector dir = PVector.sub(target, pos);
      float d = dir.mag();
      if (d < speed) {
        pos = target.copy();
        isMoving = false;
      } else {
        dir.normalize();
        dir.mult(speed);
        pos.add(dir);
      }
    }
  }

  void display() {
    pushMatrix();
    translate(pos.x, pos.y);
    fill(30, 90, 200);
    noStroke();
    ellipse(0, -14, 20, 20);       // head
    rect(-9, -4, 18, 26, 4);        // body
    popMatrix();
  }

  void reset() {
    pos = homePos.copy();
    isMoving = false;
    diveZoneIndex = -1;
  }
}

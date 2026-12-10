//Object oriented game - Hot Air balloon landing

PVector pos, vel, acc;
float gravity = 0.01;
float burnerLift = -0.08;
float windPower = 0.04;
float drag = 0.99;
float fuel = 200;
float[] treeX = new float[30];
int numTrees;

float[] terrain;
int padStart, padEnd;
float padY;
String gameState = "PLAYING";

ArrayList<Particle> particles; // to make the basket explode when you crash


//We then make the clouds

int Clouds = 10;

float[] cloudX = new float[Clouds];
float[] cloudY = new float[Clouds];
float[] cloudSpeed = new float[Clouds];
float[] cloudSize = new float[Clouds];

//Background

void setup() {
  //the canvas size goes first
  size(600, 600);
  //after setting the size, we code the clouds
  for (int i = 0; i< Clouds; i++) {
    cloudX[i] = random (width);
    cloudY[i] = random (height);
    cloudSpeed[i] = random (1, 5);
    cloudSize[i] = random (30, 40);
    
  }
  //We make the terrain of the mountains
  terrain = new float[width];
  particles = new ArrayList<Particle>();//and add the explosion
  resetGame();
  
  
}


void resetGame() {
  pos = new PVector(width / 2, 70);
  vel = new PVector(0, 0);
  acc = new PVector(0, 0);
  fuel = 200;
  gameState = "PLAYING";
  particles.clear(); // to remove the particles on restart
  makeMountains();
  numTrees = int(random(10, 30));
  for (int i = 0; i < numTrees; i++) {
    treeX[i] = random(30, width - 30);
  }
}

void makeMountains() {
  
  noiseSeed((long)random(10000));
  float noiseScale = 0.008;
  
  int padWidth = 100;
  padStart = int(random(80, width - 80 - padWidth));
  padEnd = padStart + padWidth;
  
  for (int x = 0; x < width; x++) {
    float n = noise(x * noiseScale);
    terrain[x] = map(n, 0, 1, height * 0.35, height - 30);
  }
  
  padY = terrain[padStart];
  for (int x = padStart; x <= padEnd; x++) {
    terrain[x] = padY;
  }
}


void draw() {
  //color the sky
  background(#DEFEFF);
  
  //add the clouds for the background
  fill (#FFFFFF);
  noStroke ();
  for (int i = 0; i < Clouds; i++) {
    ellipse (cloudX[i], cloudY[i], cloudSize[i]+50, cloudSize[i]);
    cloudX[i] -= cloudSpeed[i];
    if (cloudX[i] < 0) {
      cloudX[i] = width + random (10, 100);
      cloudY[i] = random (height);
      cloudSpeed[i] = random(1, 5);
    }
  }
  drawMountains();
  if (gameState.equals("PLAYING")) {
    updatePhysics();
    checkLanding();
  }
  //add the grass patch
  noStroke();
  fill(#44644C);
  rect(-50, 500, 650, 650);
  fill(#5A7C62);
  rect(-50, 550, 650, 650);

  // Add the trees that will appear at random
  for (int i = 0; i < numTrees; i++) {
    float x = treeX[i];
    fill(#715229);
    rect(x - 10, 480, 20, 50);
    fill(#458B5E);
    triangle(x + 30, 505, x, 400, x - 30, 505);
    triangle(x + 30, 480, x, 400, x - 30, 480);
    triangle(x + 30, 450, x, 400, x - 30, 450);
  }
  if (!gameState.equals("CRASHED")) {
    drawBalloon();
  }
  
  updateAndDrawParticles();
  drawGameOver();
}

void updatePhysics() {
 acc.set(0, gravity);
 
 if (keyPressed) {
   if (keyCode == UP && fuel > 0) {
     acc.y +=burnerLift;
     fuel -= 0.35;
   }
   if (keyCode == LEFT) acc.x -= windPower;
   if (keyCode == RIGHT) acc.x += windPower;
 }
 
  vel.add(acc);
  vel.mult(drag);
  pos.add(vel);
  
  pos.x = constrain(pos.x, 25, width - 25);
  pos.y = max(pos.y, 40);
}

void checkLanding() {
  
  int basketX = int(pos.x);
  float basketBottom = pos.y + 32;
  float groundHeight = terrain [basketX];
  
  if (basketBottom >= groundHeight) {
    boolean onPad = (basketX >= padStart && basketX <= padEnd);
    boolean safeSpeed = (vel.mag() < 1.8);
    
    if (onPad && safeSpeed) {
      gameState = "WON";
      pos.y = padY - 32;
    } else {
      gameState = "CRASHED";
      triggerExplosion(pos.x, pos.y);
    }
    vel.set(0,0);
  }
}

void triggerExplosion(float x, float y) {
  for (int i = 0; i < 80; i++) {
    particles.add(new Particle(x, y));
  }
}

void updateAndDrawParticles() {
  for (int i = particles.size() - 1; i >=0; i--) {
    Particle p = particles.get(i);
    p.update();
    p.display();
    if (p.isDead()) {
      particles.remove(i);
    }
  }
}

void drawMountains(){
  fill(75, 95, 85);
  noStroke();
  beginShape();
  vertex(0, height);
  for (int x = 0; x < width; x++) {
    vertex(x, terrain[x]);
  }
  vertex(width, height);
  endShape(CLOSE);
  
  stroke(245);
  strokeWeight(3);
  for (int x = 0; x < width - 1; x++) {
    if (terrain[x] < height * 0.55) {
      line(x, terrain[x], x + 1, terrain[x + 1]);
    }
  }
  
  noStroke();
  fill(255, 200, 40);
  rect(padStart, padY - 4, padEnd - padStart, 8, 3);
}

void drawBalloon() {
  pushMatrix();
  translate(pos.x, pos.y);
  
  stroke(90, 60, 40);
  strokeWeight(1.5);
  line(-10, 5, -7, 20);
  line(10, 5, 7, 20);
  
  if (keyPressed && keyCode == UP && fuel > 0 && gameState.equals("PLAYING")) {
    noStroke();
    fill(255, 120, 0);
    triangle(-4, 16, 4, 16, 0, 6 + random(4));
  }
  
  noStroke();
  fill(230, 65, 65);
  ellipse(0, -15, 44, 48);
  fill(255, 220, 70);
  ellipse(0, -15, 22, 48);
  
  fill(150, 100, 55);
  rect(-8, 20, 16, 12, 2);
  popMatrix();
}

void drawGameOver() {
  if (!gameState.equals("PLAYING")) {
    textAlign(CENTER);
    textSize(36);
    fill(gameState.equals("WON") ? color(30, 150, 60) : color(210, 40, 40));
    text(gameState.equals("WON") ? "YOU LANDED!" : "YOU CRASHED!", width / 2, height / 2);
  }
}

void keyPressed() {
  if ((key == 'r' || key == 'R') && !gameState.equals("PLAYING")) {
    resetGame();
  }
}

class Particle {
  PVector pPos, pVel;
  float lifespan = 255;
  float size;
  color col;

  Particle(float x, float y) {
    pPos = new PVector(x, y);
    pVel = PVector.random2D();
    pVel.mult(random(1.5, 6.5));
    size = random(5, 14);

    int choice = int(random(4));
    if (choice == 0) col = color(255, 100, 20);
    else if (choice == 1) col = color(255, 210, 50);
    else if (choice == 2) col = color(230, 65, 65);
    else col = color(70, 70, 70);
  }

  void update() {
    pVel.y += 0.08;
    pVel.mult(0.96);
    pPos.add(pVel);
    lifespan -= 4.5;
  }

  void display() {
    noStroke();
    fill(col, lifespan);
    ellipse(pPos.x, pPos.y, size, size);
  }

  boolean isDead() {
    return lifespan <= 0;
  }
}

import 'dart:math';
import 'package:flutter/widgets.dart';
import 'package:flutter/material.dart';

// NUEVO: Clase para las partículas de explosión
class Particle {
  Offset position;
  Offset velocity;
  double life;
  Color color;

  Particle({
    required this.position,
    required this.velocity,
    required this.life,
    required this.color,
  });

  void update(double dt) {
    position += velocity * dt;
    life -= dt * 1.5;
  }
}

class GravityGame {
  final Random random;
  GravityGame({Random? random}) : random = random ?? Random();
  
  Size size = Size.zero;
  Offset ball = Offset.zero, velocity = Offset.zero, target = Offset.zero;
  
  List<Rect> obstacles = [];
  List<Offset> obstacleVelocities = []; 
  
  List<Particle> particles = []; // NUEVO: Lista de partículas

  int score = 0, lives = 3;
  int level = 1; 
  bool running = false;
  bool won = false; 
  
  double get radius => 14;
  double get targetRadius => 12;
  
  void reset(Size s) {
    size = s;
    score = 0;
    lives = 3;
    level = 1;
    won = false;
    running = false;
    ball = Offset(s.width / 2, s.height / 2);
    velocity = Offset.zero;
    particles.clear();
    
    obstacles = [
      Rect.fromLTRB(s.width * .12, s.height * .30, s.width * .45, s.height * .35),
      Rect.fromLTRB(s.width * .55, s.height * .60, s.width * .88, s.height * .65),
      Rect.fromLTRB(s.width * .20, s.height * .78, s.width * .60, s.height * .83),
    ];
    obstacleVelocities = [Offset.zero, Offset.zero, Offset.zero];
    
    relocate();
  }

  bool hits(Offset p, double r, Rect rect) {
    final nearest = Offset(p.dx.clamp(rect.left, rect.right).toDouble(),
        p.dy.clamp(rect.top, rect.bottom).toDouble());
    return (p - nearest).distance <= r;
  }

  void relocate() {
    for (int i = 0; i < 300; i++) {
      final p = Offset(20 + random.nextDouble() * max(0, size.width - 40),
          20 + random.nextDouble() * max(0, size.height - 40));
      if ((p - ball).distance > radius + targetRadius + 12 &&
          !obstacles.any((r) => hits(p, targetRadius + 4, r))) {
        target = p;
        return;
      }
    }
    target = const Offset(20, 20);
  }

  // NUEVO: Método para crear explosiones
  void spawnParticles(Offset pos, Color color, int count) {
    for (int i = 0; i < count; i++) {
      final angle = random.nextDouble() * pi * 2;
      final speed = random.nextDouble() * 150 + 50;
      particles.add(Particle(
        position: pos,
        velocity: Offset(cos(angle) * speed, sin(angle) * speed),
        life: 1.0,
        color: color,
      ));
    }
  }

  int step(Offset tilt, double dt) {
    if (!running || lives <= 0 || won || size.width < 40 || size.height < 40) {
      // Actualizar partículas incluso si el juego no está corriendo
      for (int i = particles.length - 1; i >= 0; i--) {
        particles[i].update(dt);
        if (particles[i].life <= 0) particles.removeAt(i);
      }
      return 0;
    }
    
    // Actualizar partículas
    for (int i = particles.length - 1; i >= 0; i--) {
      particles[i].update(dt);
      if (particles[i].life <= 0) particles.removeAt(i);
    }

    double speedMultiplier = 95.0 + (level * 15.0); 
    velocity = (velocity + tilt * (speedMultiplier * dt)) * pow(.97, dt * 60).toDouble();
    
    double maxSpeed = 450.0 + (level * 50.0);
    if (velocity.distance > maxSpeed) velocity = velocity / velocity.distance * maxSpeed;
    
    var p = ball + velocity * dt;
    if (p.dx < radius || p.dx > size.width - radius) {
      velocity = Offset(-velocity.dx * .65, velocity.dy);
    }
    if (p.dy < radius || p.dy > size.height - radius) {
      velocity = Offset(velocity.dx, -velocity.dy * .65);
    }
    ball = Offset(p.dx.clamp(radius, size.width - radius).toDouble(),
        p.dy.clamp(radius, size.height - radius).toDouble());

    if (level >= 2) {
      for (int i = 0; i < obstacles.length; i++) {
        if (obstacleVelocities[i] == Offset.zero) {
          obstacleVelocities[i] = Offset(random.nextBool() ? 50 : -50, random.nextBool() ? 30 : -30);
        }
        Rect obs = obstacles[i];
        Offset vel = obstacleVelocities[i];
        
        Rect newObs = obs.translate(vel.dx * dt, vel.dy * dt);
        
        if (newObs.left < 0 || newObs.right > size.width) {
          obstacleVelocities[i] = Offset(-vel.dx, vel.dy);
          newObs = obs.translate(vel.dx * dt * -1, vel.dy * dt); 
        }
        if (newObs.top < 0 || newObs.bottom > size.height) {
          obstacleVelocities[i] = Offset(vel.dx, -vel.dy);
          newObs = obs.translate(vel.dx * dt, vel.dy * dt * -1); 
        }
        obstacles[i] = newObs;
      }
    }

    if (obstacles.any((r) => hits(ball, radius, r))) {
      lives--;
      spawnParticles(ball, Colors.redAccent, 30); // Explosión roja al chocar
      ball = Offset(size.width / 2, size.height / 2);
      velocity = Offset.zero;
      if (lives == 0) running = false;
      return -1; 
    }

    if ((ball - target).distance <= radius + targetRadius) {
      score += 10;
      spawnParticles(target, Colors.greenAccent, 20); // Explosión verde al recoger
      
      if (score >= 150) {
        won = true;
        running = false;
        return 2; 
      }
      
      if (score > 0 && score % 50 == 0) {
        level++;
        
        // NUEVO: En el nivel 3 agregamos un obstáculo extra
        if (level == 3 && obstacles.length == 3) {
          obstacles.add(Rect.fromLTRB(size.width * .4, size.height * .45, size.width * .7, size.height * .50));
          obstacleVelocities.add(Offset.zero);
        }
        
        relocate();
      } else {
        relocate();
      }
      return 1; 
    }
    return 0;
  }
}
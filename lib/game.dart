import 'dart:math';
import 'package:flutter/widgets.dart';

class GravityGame {
  final Random random;
  GravityGame({Random? random}) : random = random ?? Random();
  
  Size size = Size.zero;
  Offset ball = Offset.zero, velocity = Offset.zero, target = Offset.zero;
  
  // AHORA LOS OBSTÁCULOS TIENEN VELOCIDAD
  List<Rect> obstacles = [];
  List<Offset> obstacleVelocities = []; 
  
  int score = 0, lives = 3;
  int level = 1; // NUEVO: Nivel actual
  bool running = false;
  bool won = false; // NUEVO: Para saber si ganó
  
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
    
    // Creamos los obstáculos iniciales y sus velocidades
    obstacles = [
      Rect.fromLTRB(s.width * .12, s.height * .30, s.width * .45, s.height * .35),
      Rect.fromLTRB(s.width * .55, s.height * .60, s.width * .88, s.height * .65),
      Rect.fromLTRB(s.width * .20, s.height * .78, s.width * .60, s.height * .83),
    ];
    // Velocidad inicial 0 (estáticos en nivel 1)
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

  int step(Offset tilt, double dt) {
    if (!running || lives <= 0 || won || size.width < 40 || size.height < 40) return 0;
    
    // DIFICULTAD PROGRESIVA: A mayor nivel, más rápido responde la pelota
    double speedMultiplier = 95.0 + (level * 15.0); 
    velocity = (velocity + tilt * (speedMultiplier * dt)) * pow(.97, dt * 60).toDouble();
    
    // Límite de velocidad (también aumenta con el nivel)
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

    // MOVIMIENTO DE OBSTÁCULOS (Solo a partir del nivel 2)
    if (level >= 2) {
      for (int i = 0; i < obstacles.length; i++) {
        if (obstacleVelocities[i] == Offset.zero) {
          // Asignar velocidad aleatoria si no tiene
          obstacleVelocities[i] = Offset(random.nextBool() ? 50 : -50, random.nextBool() ? 30 : -30);
        }
        Rect obs = obstacles[i];
        Offset vel = obstacleVelocities[i];
        
        // Mover obstáculo
        Rect newObs = obs.translate(vel.dx * dt, vel.dy * dt);
        
        // Rebotes en los bordes de la pantalla
        if (newObs.left < 0 || newObs.right > size.width) {
          obstacleVelocities[i] = Offset(-vel.dx, vel.dy);
          newObs = obs.translate(vel.dx * dt * -1, vel.dy * dt); // Corregir posición
        }
        if (newObs.top < 0 || newObs.bottom > size.height) {
          obstacleVelocities[i] = Offset(vel.dx, -vel.dy);
          newObs = obs.translate(vel.dx * dt, vel.dy * dt * -1); // Corregir posición
        }
        obstacles[i] = newObs;
      }
    }

    // Colisión con obstáculos
    if (obstacles.any((r) => hits(ball, radius, r))) {
      lives--;
      ball = Offset(size.width / 2, size.height / 2);
      velocity = Offset.zero;
      if (lives == 0) running = false;
      return -1; // Evento de choque
    }

    // Colisión con el objetivo
    if ((ball - target).distance <= radius + targetRadius) {
      score += 10;
      
      // CONDICIÓN DE VICTORIA
      if (score >= 150) {
        won = true;
        running = false;
        return 2; // Evento de victoria
      }
      
      // SUBIR DE NIVEL cada 50 puntos
      if (score > 0 && score % 50 == 0) {
        level++;
        // Al subir de nivel, movemos la meta y cambiamos un poco la posición de los obstáculos
        relocate();
      } else {
        relocate();
      }
      
      return 1; // Evento de recoger objetivo
    }
    return 0;
  }
}
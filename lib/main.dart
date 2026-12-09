import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'game.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const GravityApp());
}

class GravityApp extends StatelessWidget {
  const GravityApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const GamePage());
}

class GamePage extends StatefulWidget {
  const GamePage({super.key});
  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final game = GravityGame();
  late final Ticker ticker;
  StreamSubscription<AccelerometerEvent>? subscription;
  Offset tilt = Offset.zero;
  double tiltZ = 0;
  Duration? last;
  bool manual = false, sensorError = false, foreground = true;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ticker = createTicker(tick)..start();
    listen();
  }

  void listen() {
    subscription =
        accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
            .listen((e) {
      if (!manual) {
        tilt = Offset(-e.x, e.y);
        tiltZ = e.z;
      }
    }, onError: (Object e) {
      if (mounted) {
        setState(() {
          sensorError = true;
          manual = true;
          tilt = Offset.zero;
          tiltZ = 0;
        });
      }
    });
  }

    void tick(Duration now) {
    final dt = last == null
        ? 0.0
        : ((now - last!).inMicroseconds / 1000000).clamp(0.0, .035).toDouble();
    last = now;
    if (!foreground || !game.running) return;
    final event = game.step(tilt, dt);
    
    if (event == 1) HapticFeedback.selectionClick();
    if (event == -1) HapticFeedback.heavyImpact();
    if (event == 2) HapticFeedback.vibrate(); // Vibración al ganar
    
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (kIsWeb && state == AppLifecycleState.inactive) return;

    foreground = state == AppLifecycleState.resumed;
    if (!foreground) {
      subscription?.pause();
      tilt = Offset.zero;
      tiltZ = 0;
    } else {
      if (subscription?.isPaused ?? false) subscription?.resume();
      last = null;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    subscription?.cancel();
    ticker.dispose();
    super.dispose();
  }

  void start() {
    setState(() {
      if (game.lives == 0) game.reset(game.size);
      game.running = true;
    });
  }

  Widget direction(IconData icon, Offset value) => Listener(
      onPointerDown: (_) => tilt = value,
      onPointerUp: (_) => tilt = Offset.zero,
      onPointerCancel: (_) => tilt = Offset.zero,
      child: Padding(
          padding: const EdgeInsets.all(10), child: Icon(icon, size: 32)));
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Gravity Ball · Flutter'), actions: [
        IconButton(
            tooltip: 'Reiniciar',
            onPressed: () => setState(() => game.reset(game.size)),
            icon: const Icon(Icons.refresh))
      ]),
      body: SafeArea(
          child: Column(children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text('Nivel: ${game.level}',
                      style: const TextStyle(fontSize: 20, color: Colors.indigo, fontWeight: FontWeight.bold)),
                  Text('Puntos: ${game.score}',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                  Text('Vidas: ${game.lives}',
                      style: const TextStyle(fontSize: 20))
                ])),
        SwitchListTile(
            title: Text(sensorError
                ? 'Sensor no disponible · control manual'
                : 'Control manual (emulador)'),
            value: manual,
            onChanged: (v) => setState(() {
                  manual = v;
                  tilt = Offset.zero;
                  tiltZ = 0;
                })),
        Expanded(
            child: Padding(
                padding: const EdgeInsets.all(12),
                child: LayoutBuilder(builder: (context, c) {
                  final s = Size(c.maxWidth, c.maxHeight);
                  if (s != game.size) game.reset(s);
                  return ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Stack(fit: StackFit.expand, children: [
                        CustomPaint(painter: GamePainter(game)),
                                                if (!game.running)
                          Center(
                              child: Card(
                                  child: Padding(
                                      padding: const EdgeInsets.all(20),
                                      child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                                game.won 
                                                    ? '¡Has Ganado! 🏆' 
                                                    : (game.lives == 0 
                                                        ? 'Juego terminado' 
                                                        : 'Gravity Ball'),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .headlineSmall
                                                    ?.copyWith(color: game.won ? Colors.green : null)),
                                            const SizedBox(height: 12),
                                            Text(
                                                game.won
                                                    ? '¡Completaste los niveles con ${game.score} puntos!\nEres un maestro de la gravedad.'
                                                    : (game.lives == 0
                                                        ? 'Puntaje final: ${game.score}'
                                                        : 'Inclina el celular. Recoge los objetivos verdes y evita los obstáculos rojos.\n¡Los obstáculos se mueven a partir del Nivel 2!'),
                                                textAlign: TextAlign.center),
                                            const SizedBox(height: 12),
                                            FilledButton(
                                                onPressed: start,
                                                child: Text(game.won || game.lives == 0
                                                    ? 'Jugar de nuevo'
                                                    : 'Jugar / continuar'))
                                          ]))))
                      ]));
                }))),
        if (manual)
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            direction(Icons.arrow_back, const Offset(-6, 0)),
            direction(Icons.arrow_upward, const Offset(0, -6)),
            direction(Icons.arrow_downward, const Offset(0, 6)),
            direction(Icons.arrow_forward, const Offset(6, 0))
          ]),
        Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
                'X: ${tilt.dx.toStringAsFixed(1)}   Y: ${tilt.dy.toStringAsFixed(1)}   Z: ${tiltZ.toStringAsFixed(1)} m/s²')),
      ])));
}
class GamePainter extends CustomPainter {
  final GravityGame game;
  GamePainter(this.game);
  
  @override
  void paint(Canvas canvas, Size size) {
    // El color del fondo cambia según el nivel
    Color bgStart = const Color(0xff1e1e2f);
    Color bgEnd = const Color(0xff2d2d44);
    
    if (game.level == 2) {
      bgStart = const Color(0xff2a1e3f); // Morado oscuro
      bgEnd = const Color(0xff3d2d5c);
    } else if (game.level >= 3) {
      bgStart = const Color(0xff3f1e1e); // Rojizo oscuro (peligro)
      bgEnd = const Color(0xff5c2d2d);
    }

    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [bgStart, bgEnd],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Cuadrícula
    final grid = Paint()..color = Colors.white.withValues(alpha: 0.05);
    for (double x = 0; x < size.width; x += 32) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    // Obstáculos
    for (final r in game.obstacles) {
      final glowPaint = Paint()
        ..color = Colors.redAccent.withValues(alpha: 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawRRect(
          RRect.fromRectAndRadius(r.inflate(4), const Radius.circular(8)),
          glowPaint);
      canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(6)),
          Paint()..color = Colors.redAccent);
    }

    // Objetivo (Meta)
    final targetGlow = Paint()
      ..color = Colors.greenAccent.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
    canvas.drawCircle(game.target, game.targetRadius + 8, targetGlow);
    canvas.drawCircle(
        game.target, game.targetRadius, Paint()..color = Colors.greenAccent);

    // NUEVO: Dibujar Partículas
    for (final p in game.particles) {
      final particlePaint = Paint()
        ..color = p.color.withValues(alpha: p.life)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(p.position, 3.5 * p.life, particlePaint);
    }

    // Pelota
    final ballGlow = Paint()
      ..color = Colors.orangeAccent.withValues(alpha: 0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
    canvas.drawCircle(game.ball, game.radius + 6, ballGlow);
    canvas.drawCircle(
        game.ball, game.radius, Paint()..color = Colors.deepOrangeAccent);
    
    canvas.drawCircle(
        game.ball - const Offset(4, 4), 4, Paint()..color = Colors.white70);
  }

  @override
  bool shouldRepaint(covariant GamePainter oldDelegate) => true;
}



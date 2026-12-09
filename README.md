# 🎮 Gravity Ball — Flutter (Versión Mejorada)

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white) ![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white) ![Android](https://img.shields.io/badge/Android-3DDC84?logo=android&logoColor=white)

Proyecto didáctico de **Desarrollo de Aplicaciones Móviles**. Basado en el proyecto original, esta versión expande la jugabilidad incorporando un sistema de niveles, dificultad progresiva, partículas y condición de victoria.

El objetivo es controlar una bolita inclinando el celular, recoger objetivos verdes y evitar obstáculos rojos.

## 📚 Contenido

- [Funcionalidades Mejoradas](#funcionalidades-mejoradas)
- [Instalación y Ejecución](#instalación-y-ejecución)
- [Generar la APK](#generar-la-apk)
- [Arquitectura](#arquitectura)
- [Funcionamiento del sensor](#funcionamiento-del-sensor)
- [Física del juego](#física-del-juego)
- [Capturas de Pantalla](#capturas-de-pantalla)
- [Pruebas](#pruebas)

## Funcionalidades Mejoradas

Esta versión incluye todas las funcionalidades base y añade las siguientes mejoras significativas:

| Elemento | Comportamiento |
|---|---|
| 🟠 Bolita | Se mueve según la inclinación del dispositivo (con mayor aceleración a medida que subes de nivel) |
| 🟢 Objetivo | Otorga 10 puntos y cambia de posición. Explota en partículas verdes al recogerlo |
| 🟥 Obstáculos | Restan una vida y devuelven la bolita al centro con explosión de partículas rojas |
| ❤️ Vidas | Tres por partida |
| 🏆 Condición de Victoria | Llegar a 150 puntos (Nivel 3) gana la partida |
| 📈 Niveles | Cada 50 puntos se sube de nivel. En Nivel 2, los obstáculos se mueven. En Nivel 3, aparece un cuarto obstáculo |
| 🎨 Fondo Dinámico | El color del fondo cambia según el nivel (Azul -> Morado -> Rojo) |
| ✨ Partículas (Juice) | Efectos de explosión visual al chocar y al recoger objetivos |
| 📳 Vibración | Retroalimentación háptica al chocar, recoger objetivos y ganar |
| Bordes | Rebote con pérdida de velocidad |
| Control manual | Flechas táctiles para probar sin sensor |
| Ciclo de vida | Pausa al salir de la aplicación |

## Instalación y Ejecución

### 1. Requisitos

- Flutter SDK estable con Dart 3.4 o superior.
- Android Studio, Android SDK y herramientas de plataforma.
- Git y un dispositivo Android o emulador.
- Plugins Flutter y Dart si se utiliza Android Studio como editor.

Comprueba el entorno:

```bash
flutter doctor -v
flutter doctor --android-licenses
2. Preparar el proyecto
Una vez descargado o clonado el proyecto, abre la terminal en la carpeta raíz y ejecuta:

bash
flutter pub get
3. Ejecutar en el celular
Activa las opciones de desarrollador y la depuración USB en Android.

Conecta el teléfono mediante un cable de datos y acepta la autorización de depuración.

Ejecuta:

bash
flutter devices
flutter run
Pulsa Jugar / continuar, inclina suavemente el teléfono y observa el movimiento. Para el emulador, activa Control manual y mantén pulsadas las flechas.

Generar la APK
Para una prueba local (desarrollo):

bash
flutter build apk --debug
Archivo resultante: build/app/outputs/flutter-apk/app-debug.apk.

Para generar la compilación optimizada (entrega final):

bash
flutter build apk --release
Archivo resultante: build/app/outputs/flutter-apk/app-release.apk.

Arquitectura











Estructura del código
text
flutter_gravity_ball/
├── assets/             # Capturas de pantalla del juego
├── lib/
│   ├── main.dart       # Interfaz, sensores, animación y dibujo
│   └── game.dart       # Motor, reglas del juego, niveles y partículas
├── test/
│   └── game_test.dart  # Pruebas del motor
├── android/            # Plataforma generada por Flutter
├── pubspec.yaml        # Dependencias
└── README.md
GravityApp configura Material 3. GamePage es un StatefulWidget que administra el sensor y el ciclo de vida. GravityGame separa las reglas de la interfaz. GamePainter dibuja el escenario utilizando Canvas.

Funcionamiento del sensor
El proyecto utiliza sensors_plus, declarado en pubspec.yaml como ^6.1.2.

El acelerómetro mide aceleración en m/s², incluyendo la componente gravitatoria. No mide directamente el ángulo de inclinación; cuando el teléfono está relativamente quieto, la gravedad proyectada sobre sus ejes permite aproximar la inclinación.

dart
subscription = accelerometerEventStream(
  samplingPeriod: SensorInterval.gameInterval,
).listen((e) {
  if (!manual) tilt = Offset(-e.x, e.y);
});
Eje	Interpretación
X	Horizontal del dispositivo
Y	Vertical del dispositivo
Z	Perpendicular a la pantalla
Se invierte X para adaptar el movimiento a las coordenadas de dibujo en orientación vertical. El juego usa X e Y; Z no interviene. No requiere permiso de ubicación. Los movimientos bruscos también afectan la lectura.

La suscripción se cancela en dispose() y se pausa cuando la aplicación pasa a segundo plano.

Física del juego
El motor utiliza integración discreta: actualiza velocidad y posición en cada cuadro, considerando el tiempo transcurrido (dt).

dart
// Dificultad progresiva
double speedMultiplier = 95.0 + (level * 15.0); 
velocity = (velocity + tilt * (speedMultiplier * dt)) * pow(.97, dt * 60).toDouble();
var p = ball + velocity * dt;
95 + (level * 15): factor de sensibilidad que aumenta con el nivel.

.97: amortiguación que simula fricción.

450: límite de velocidad base en píxeles lógicos por segundo.

.65: factor de restitución al rebotar.

La colisión con un obstáculo rectangular se calcula buscando el punto del rectángulo más cercano al centro de la bolita y comparando la distancia con su radio. Para los objetivos circulares se compara la distancia entre centros con la suma de radios.

Capturas de Pantalla
Nivel 1 (Inicio)	Nivel 2 (Dificultad)	Pantalla de Victoria
https://assets/captura1.jpg	https://assets/captura2.jpg	https://assets/captura3.jpg
Pruebas
bash
flutter analyze
flutter test
Prueba también en un celular físico: inclinación en cuatro direcciones, rebotes, suma de puntos, pérdida de vidas, subida de nivel (cada 50 puntos), aparición de obstáculos móviles y explosiones de partículas.

Solución de problemas
Problema	Acción
No aparece el celular	Revisar cable, autorización USB y flutter devices
Faltan archivos Gradle	Ejecutar flutter create . para regenerar la carpeta android
Dependencias sin resolver	Ejecutar flutter pub get y revisar flutter doctor -v
Sensor no disponible	Activar el control manual
APK no instala	Revisar versión de Android, firma y espacio disponible
Recursos
Documentación de Flutter

Dart

sensors_plus

Sensores de Android

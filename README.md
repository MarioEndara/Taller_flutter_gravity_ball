# 🎮 Gravity Ball — Flutter (Versión Mejorada)

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white) ![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white) ![Android](https://img.shields.io/badge/Android-3DDC84?logo=android&logoColor=white)

Proyecto didáctico de **Desarrollo de Aplicaciones Móviles**. Basado en el proyecto original, esta versión expande la jugabilidad incorporando un sistema de niveles, dificultad progresiva, partículas y condición de victoria.

El objetivo es controlar una bolita inclinando el celular, recoger objetivos verdes y evitar obstáculos rojos.

---

## 📚 Contenido

- [Funcionalidades Mejoradas](#funcionalidades-mejoradas)
- [Instalación y Ejecución](#instalación-y-ejecución)
- [Generar la APK](#generar-la-apk)
- [Arquitectura](#arquitectura)
- [Funcionamiento del sensor](#funcionamiento-del-sensor)
- [Física del juego](#física-del-juego)
- [Capturas de Pantalla](#capturas-de-pantalla)
- [Pruebas](#pruebas)

---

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

---

## Instalación y Ejecución

### 1. Requisitos

- Flutter SDK estable con Dart 3.4 o superior.
- Android Studio, Android SDK y herramientas de plataforma.
- Git y un dispositivo Android o emulador.
- Plugins Flutter y Dart si se utiliza Android Studio como editor.

Comprueba el entorno ejecutando

### 2. Preparar el proyecto
Una vez descargado o clonado el proyecto, abre la terminal en la carpeta raíz y ejecuta:
flutter pub get

### 3. Ejecutar en el celular

Activa las opciones de desarrollador y la depuración USB en Android.

Conecta el teléfono mediante un cable de datos y acepta la autorización de depuración.
flutter devices
flutter run

Pulsa Jugar / continuar, inclina suavemente el teléfono y observa el movimiento. Para el emulador, activa Control manual y mantén pulsadas las flechas.

### Generar el APK

Para una prueba local (desarrollo):
flutter build apk --debug

Archivo resultante: build/app/outputs/flutter-apk/app-debug.apk.

Para generar la compilación optimizada (entrega final):
flutter build apk --release
Archivo resultante: build/app/outputs/flutter-apk/app-release.apk.

### Arquitectura
<img width="2183" height="2880" alt="deepseek_mermaid_20261209_92bea8" src="https://github.com/user-attachments/assets/4b0dcd28-b0e3-40ce-922e-24ee28898a4e" />

### Estructura del Codigo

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

### Funcionamiento del sensor

El proyecto utiliza sensors_plus, declarado en pubspec.yaml como ^6.1.2.

El acelerómetro mide aceleración en m/s², incluyendo la componente gravitatoria. No mide directamente el ángulo de inclinación; cuando el teléfono está relativamente quieto, la gravedad proyectada sobre sus ejes permite aproximar la inclinación.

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

### Fisica del juego

El motor utiliza integración discreta: actualiza velocidad y posición en cada cuadro, considerando el tiempo transcurrido (dt).

La colisión con un obstáculo rectangular se calcula buscando el punto del rectángulo más cercano al centro de la bolita y comparando la distancia con su radio. Para los objetivos circulares se compara la distancia entre centros con la suma de radios.

### Capturas de pantalla
Nivel 1 (Inicio)

<img width="907" height="904" alt="captura1" src="https://github.com/user-attachments/assets/59310fcc-811d-402a-82cf-7169e8cae0f4" />

Nivel 2 (Dificultad)

<img width="906" height="875" alt="captura2" src="https://github.com/user-attachments/assets/3202f226-2e6a-445a-85d2-b157c940490f" />

Pantalla de Victoria
<img width="905" height="913" alt="captura3" src="https://github.com/user-attachments/assets/c707f52e-9872-4423-b2cf-d5cb382b1784" />

### Solución de problemas

<img width="647" height="387" alt="image" src="https://github.com/user-attachments/assets/7b101997-8b78-41b9-99a7-5a066baaf78e" />

  

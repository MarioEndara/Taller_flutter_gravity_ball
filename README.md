# 🎮 Gravity Ball — Flutter

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white) ![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white) ![Android](https://img.shields.io/badge/Android-3DDC84?logo=android&logoColor=white)

Proyecto didáctico de **Desarrollo de Aplicaciones Móviles**. Aprende a utilizar los sensores de un teléfono Android mediante un videojuego desarrollado con Flutter y Dart.

El objetivo es controlar una bolita inclinando el celular, recoger objetivos verdes y evitar obstáculos rojos.

## 📚 Contenido

- [Funcionalidades](#funcionalidades)
- [Instalación](#instalación)
- [Generar la APK](#generar-la-apk)
- [Arquitectura](#arquitectura)
- [Funcionamiento del sensor](#funcionamiento-del-sensor)
- [Física del juego](#física-del-juego)
- [Pruebas](#pruebas)
- [Retos del taller](#retos-del-taller)

## Funcionalidades

| Elemento | Comportamiento |
|---|---|
| 🟠 Bolita | Se mueve según la inclinación del dispositivo |
| 🟢 Objetivo | Otorga 10 puntos y cambia de posición |
| 🟥 Obstáculos | Restan una vida y devuelven la bolita al centro |
| ❤️ Vidas | Tres por partida |
| Bordes | Rebote con pérdida de velocidad |
| Vibración | Retroalimentación háptica al recoger objetivos o chocar |
| Control manual | Flechas táctiles para probar sin sensor |
| Ciclo de vida | Pausa al salir de la aplicación |

## Instalación

### 1. Requisitos

- Flutter SDK estable con Dart 3.4 o superior (dentro de la serie 3.x).
- Android Studio, Android SDK y herramientas de plataforma.
- Git y un dispositivo Android o emulador.
- Plugins Flutter y Dart si se utiliza Android Studio como editor.

Comprueba el entorno:

```bash
flutter doctor -v
flutter doctor --android-licenses

## 2. Clonar el repositorio
bash
git clone https://github.com/jzaldumbide/flutter_gravity_ball.git
cd flutter_gravity_ball

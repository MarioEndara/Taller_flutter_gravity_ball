# 🎮 Gravity Ball — Flutter (Versión Mejorada)

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white) ![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white) ![Android](https://img.shields.io/badge/Android-3DDC84?logo=android&logoColor=white)

Proyecto para el taller de **Desarrollo de Aplicaciones Móviles**. Basado en el proyecto original, esta versión expande la jugabilidad incorporando un sistema de niveles, dificultad progresiva, condiciones de victoria y efectos visuales avanzados (partículas y fondos dinámicos) para mejorar la experiencia de usuario.

## 📚 Contenido

- [Funcionalidades Mejoradas](#funcionalidades-mejoradas)
- [Instalación](#instalación)
- [Generar la APK](#generar-la-apk)
- [Arquitectura](#arquitectura)
- [Funcionamiento del sensor](#funcionamiento-del-sensor)
- [Física del juego](#física-del-juego)
- [Capturas de Pantalla](#capturas-de-pantalla)
- [Pruebas](#pruebas)

## Funcionalidades Mejoradas

Esta versión incluye todas las funcionalidades base y añade las siguientes mejoras:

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

## Instalación

### 1. Requisitos
- Flutter SDK estable con Dart 3.4 o superior.
- Android Studio, Android SDK y herramientas de plataforma.
- Git y un dispositivo Android o emulador.

Comprueba el entorno:
```bash
flutter doctor -v

## generar-la-apk

## Arquitectura
<img width="2183" height="2880" alt="deepseek_mermaid_20261209_92bea8" src="https://github.com/user-attachments/assets/6b5d5d06-8507-49b4-b7f8-8d7d88a8d470" />
## Funcionamiento

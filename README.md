# MobileGame (Godot 4)

Scaffold base para juego móvil en **Godot 4** (GDScript + renderer `GL Compatibility`), pensado para iterar rápido en tablet Linux con pantalla táctil y exportar a **Android APK / AAB**.

## Estructura del proyecto

- `project.godot` — Configuración base (`720x1280` portrait, `canvas_items` + `expand`, `gl_compatibility`, emulación mouse/touch, tema móvil y autoloads).
- `default_bus_layout.tres` — Buses de audio (`Master`, `Music`, `SFX`).
- `resources/mobile_theme.tres` — Tema visual compartido con botones y paneles táctiles.
- `scripts/autoload/`
  - `settings_manager.gd` — Persistencia de opciones en `user://settings.cfg` (audio, vibración, HUD FPS, pantalla completa).
  - `scene_loader.gd` — Transiciones centralizadas y carga asíncrona mediante pantalla de carga.
- `scenes/screens/` & `scripts/screens/`
  - `title_screen.tscn` / `.gd` — Pantalla de inicio (`Jugar`, `Opciones`, `Salir`).
  - `loading_screen.tscn` / `.gd` — Screen loader con `ResourceLoader.load_threaded_request`, barra de progreso y consejos.
  - `settings_screen.tscn` / `.gd` — Pantalla de opciones reutilizable (modo independiente y modal de pausa).
- `scenes/game/game.tscn` & `scripts/game/game.gd` — Escena jugable base con grilla, HUD, menú de pausa y soporte multitáctil.
- `scenes/entities/player.tscn` & `scripts/entities/player.gd` — Entidad jugable que responde a toques y arrastre (`InputEventScreenTouch` / `InputEventScreenDrag`).
- `icon.svg` — Ícono base del proyecto.

## Probar en la tablet (pantalla táctil)

1. Abre el proyecto en Godot 4 o ejecútalo desde terminal:
   ```bash
   godot --path .
   ```
2. Flujo incluido: **Pantalla de inicio** -> **Screen Loader** -> **Juego** (con botón de **Pausa / Opciones** y regreso al menú).

## Pendiente para el final: Compilar APK y Debug en Android

> Nota: Dejamos la configuración de Android para el final una vez que el prototipo base esté corriendo en la tablet.

Checklist para cuando configuremos Android:
1. Instalar **ADB** (`adb`) y **OpenJDK 17** (`openjdk-17-jdk`).
2. Instalar **Android SDK Command-line Tools** (`platforms;android-34` o `35`, `build-tools`, `platform-tools`) y generar `debug.keystore`.
3. Descargar los **Export Templates** de Godot 4 correspondientes a la versión instalada.
4. En el teléfono Android: activar *Opciones de desarrollador* y *Depuración USB* (o *Depuración inalámbrica* por Wi-Fi).
5. Configurar en Godot (`Editor -> Editor Settings -> Export -> Android`) y usar **Remote Deploy (One-Click Deploy)** o `Project -> Export -> Android` para generar la `.apk`.

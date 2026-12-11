# MobileGame (Godot 4)

Prototipo inicial en **Godot 4** (GDScript + renderer `GL Compatibility`) configurado para iterar rápido en la tablet Linux con pantalla táctil y luego desplegar/depurar en Android.

## Estructura del proyecto

- `project.godot` — Configuración base (`720x1280`, `canvas_items` + `expand`, `gl_compatibility`, emulación bidireccional mouse/touch).
- `scenes/main.tscn` & `scripts/main.gd` — Escena principal con grilla de referencia, HUD de FPS/touches y marcadores multitáctiles.
- `scenes/player.tscn` & `scripts/player.gd` — Entidad jugable que responde a toques y arrastre (`InputEventScreenTouch` / `InputEventScreenDrag`).
- `icon.svg` — Ícono base del proyecto.

## Probar en la tablet (pantalla táctil)

1. Abre el proyecto en Godot 4 o ejecútalo desde terminal:
   ```bash
   godot --path .
   ```
2. Toca o arrastra directamente en la pantalla táctil de la tablet (también funciona con mouse/trackpad gracias a `emulate_touch_from_mouse=true`).

## Pendiente para el final: Conexión y Debug en Android

> Nota: Dejamos la configuración de Android para el final una vez que el prototipo base esté corriendo en la tablet.

Checklist para cuando configuremos Android:
1. Instalar **ADB** (`adb`) y **OpenJDK 17** (`openjdk-17-jdk`).
2. Instalar **Android SDK Command-line Tools** (`platforms;android-34` o `35`, `build-tools`, `platform-tools`) y generar `debug.keystore`.
3. Descargar los **Export Templates** de Godot 4 correspondientes a la versión instalada.
4. En el teléfono Android: activar *Opciones de desarrollador* y *Depuración USB* (o *Depuración inalámbrica* por Wi-Fi).
5. Configurar en Godot (`Editor -> Editor Settings -> Export -> Android`) y usar **Remote Deploy (One-Click Deploy)** para depurar directo en el celular.

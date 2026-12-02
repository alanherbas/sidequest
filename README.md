# SideQuest

**La vida real es un mundo abierto. Cada día puede ser una nueva misión secundaria.**

Aplicación móvil de exploración urbana que transforma actividades cotidianas en misiones geolocalizadas. Permite descubrir lugares, publicar experiencias y registrar desafíos completados, con una identidad inspirada en RPG y juegos de mundo abierto. La Paz, Bolivia, será el escenario de demostración.

## Estado

Proyecto Flutter Android inicial. La aplicación actual es el contador de prueba de Flutter identificado como SideQuest. Las funciones del MVP y las integraciones externas están pendientes de implementación.

## MVP previsto

- Registro, inicio y cierre de sesión.
- Explorar misiones, consultar detalles y ubicación en mapa.
- Publicar misiones con fotografía y coordenadas.
- Aceptar y completar manualmente misiones.
- Consultar misiones activas, completadas y progreso personal.

## Tecnologías previstas

Flutter/Dart, MVVM, Provider/ChangeNotifier, go_router, Firebase Authentication, Firestore, SQLite con sqflite, OpenStreetMap con flutter_map y Cloudinary.

La arquitectura separará interfaz, estado, repositorios e integraciones. Las dependencias de las integraciones todavía no están instaladas.

## Ejecución

Entorno verificado: Flutter 3.50.0 stable y Dart 3.14.0. Requiere Android SDK y un dispositivo Android o emulador compatible de 64 bits.

```sh
git clone https://github.com/alanherbas/sidequest.git
cd sidequest
flutter pub get
flutter analyze
flutter test
flutter run -d <id_android>
flutter build apk --debug
```

APK de desarrollo: `build/app/outputs/flutter-apk/app-debug.apk`.

Firebase y Cloudinary no requieren configuración para ejecutar esta versión inicial. Su configuración se documentará al implementar las integraciones; las credenciales privadas no deben publicarse.

## Organización

Proyecto individual. [Tablero Trello](https://trello.com/b/t0qAOJB2/sidequest-proyecto-final-flutter).

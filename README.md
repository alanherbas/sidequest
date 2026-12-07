# SideQuest

**La vida real es un mundo abierto. Cada día puede ser una nueva misión secundaria.**

Aplicación móvil de exploración urbana que transforma actividades cotidianas en misiones geolocalizadas. Permite descubrir lugares, publicar experiencias y registrar desafíos completados, con una identidad inspirada en RPG y juegos de mundo abierto. La Paz, Bolivia, será el escenario de demostración.

## Estado

MVP Android en integración: ocho pantallas, navegación protegida, autenticación Firebase, listado/publicación Firestore, progreso SQLite, mapa OSM y subida Cloudinary implementados. La configuración Firebase real y las reglas están desplegadas. Las pruebas de recorrido en dispositivo están en curso; una implementación escrita no acredita por sí sola funcionamiento remoto.

## Funcionalidades del MVP

- Registro, inicio y cierre de sesión.
- Explorar misiones, consultar detalles y ubicación en mapa.
- Publicar misiones con fotografía y coordenadas.
- Aceptar y completar manualmente misiones.
- Consultar misiones activas, completadas y progreso personal.

## Tecnologías

Flutter/Dart, MVVM, Provider/ChangeNotifier, go_router, Firebase Authentication, Firestore, SQLite con sqflite, OpenStreetMap con flutter_map y Cloudinary.

La arquitectura separa `models/`, `views/`, `viewmodels/`, `repositories/`, `services/`, `routes/`, `widgets/` y `core/`. Provider inyecta los ViewModels y go_router protege rutas según la sesión. Las Views no consultan directamente Firebase, Cloudinary o SQLite.

## Ejecución

Entorno verificado: Flutter 3.50.0 stable y Dart 3.14.0. Requiere Android SDK y un dispositivo Android o emulador compatible de 64 bits.

Instala Firebase CLI y FlutterFire CLI si todavía no están disponibles (`npm install -g firebase-tools` y `dart pub global activate flutterfire_cli`). Ejecuta `firebase login` con una cuenta que tenga acceso al proyecto. En PowerShell, si la política bloquea los lanzadores `.ps1`, usa `npm.cmd` y `firebase.cmd`; no es necesario cambiar la política del equipo.

```sh
git clone https://github.com/alanherbas/sidequest.git
cd sidequest
flutter pub get
# Antes de compilar, generar la configuración local de Firebase:
flutterfire configure --project <tu-proyecto-firebase> --platforms android --android-package-name com.alanherbas.sidequest
flutter analyze
flutter test
flutter run -d <id_android>
flutter build apk --debug
```

APK de desarrollo: `build/app/outputs/flutter-apk/app-debug.apk`.

Firebase: habilitar correo/contraseña, crear Firestore y desplegar `firestore.rules` con `firebase deploy --only firestore --project <tu-proyecto-firebase>`. El proyecto académico configurado es `sidequest-alanherbas`. `google-services.json` y `firebase_options.dart` se generan localmente y no se versionan. Nunca publicar cuentas de servicio ni credenciales administrativas.

Cloudinary utiliza un preset sin firma. Sus valores públicos pueden sustituirse al ejecutar con `--dart-define=CLOUDINARY_CLOUD_NAME=... --dart-define=CLOUDINARY_UPLOAD_PRESET=...`. Nunca incluir un API secret en Flutter. El cliente valida JPG/PNG/WebP y 5 MB. Configurar formatos permitidos y opciones restrictivas en el proveedor; un preset público puede ser abusado y no ofrece seguridad fuerte. Según la documentación de Cloudinary, no existe límite de tamaño por preset: el límite cliente no sustituye los límites de cuenta ni un backend firmado.

Referencia de configuración: [Firebase para Flutter](https://firebase.google.com/docs/flutter/setup) y [presets de Cloudinary](https://cloudinary.com/documentation/upload_presets).

Firestore guarda perfiles privados y misiones compartidas. SQLite guarda progreso personal por `user_id` y `quest_id`, con unicidad y estados activa/completada. La finalización es manual; no hay GPS obligatorio, sincronización de progreso entre dispositivos ni garantía de imágenes remotas offline. Si falla Firestore después de subir una foto, se conserva la URL para reintentar; pueden quedar imágenes huérfanas, sin borrado administrativo desde el cliente.

## Organización

Alan Gael Herbas Robles, integrante único: planificación, análisis, UI/UX, desarrollo, arquitectura, integraciones, pruebas y documentación. [Tablero Trello](https://trello.com/b/t0qAOJB2/sidequest-proyecto-final-flutter).

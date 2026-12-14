# SideQuest

**La vida real es un mundo abierto. Cada día puede ser una nueva misión secundaria.**

Aplicación móvil de exploración urbana que transforma actividades cotidianas en misiones geolocalizadas. Permite descubrir lugares, publicar experiencias y registrar desafíos completados, con una identidad inspirada en RPG y juegos de mundo abierto. La Paz, Bolivia, será el escenario de demostración.

## Estado

Versión Android 1.1.0: cancelación de misiones, experiencias privadas con fotografías y mapas con ubicación del dispositivo y búsqueda. La ampliación se comprobó en Android 15 usando las misiones existentes en modo lectura y una SQLite temporal, sin introducir registros de prueba en la base del integrante. La versión previa del MVP ya verificó Firebase Authentication, publicación Cloudinary → Firestore confirmada por servidor, detalle, marcador, progreso persistente y cierre de sesión.

La prueba entre dos cuentas reales, la revisión del estudiante y el video de defensa se registran por separado; no se presentan como resultados de las pruebas automáticas. [PR de implementación e integración](https://github.com/alanherbas/sidequest/pull/1).

## Funcionalidades del MVP

- Registro, inicio y cierre de sesión.
- Edición del nombre y solicitud de cambio de correo con contraseña actual y enlace de verificación; el correo anterior se mantiene hasta confirmar el nuevo.
- Explorar misiones, consultar detalles y ubicación en mapa.
- Autor y fecha de publicación visibles en las tarjetas de misiones, sin exponer correos de otros usuarios.
- Publicar misiones con fotografía y coordenadas.
- Editar o borrar las propias desde Misiones → Mis publicaciones. El borrado pide confirmación y conserva el historial SQLite ya guardado; las reglas verifican el propietario.
- Aceptar y cancelar misiones activas con confirmación, sin borrar la publicación.
- Completar con un relato obligatorio, hasta cinco fotos opcionales y una segunda confirmación. Consultar «Mi experiencia» en el historial.
- Mapa y selector centrados en la ubicación del dispositivo (con permiso), buscador de lugares/ciudades/países y botón «Mi ubicación».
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

APK de desarrollo: `build/app/outputs/flutter-apk/app-debug.apk`. Para asegurar que contiene la aplicación normal después de ejecutar una prueba de integración: `flutter build apk --debug --target lib/main.dart`. Instalar una actualización con `adb install -r` conserva los datos; desinstalar la app elimina el progreso SQLite.

Firebase: habilitar correo/contraseña, crear Firestore y desplegar `firestore.rules` con `firebase deploy --only firestore --project <tu-proyecto-firebase>`. El proyecto académico configurado es `sidequest-alanherbas`; un colaborador necesita acceso concedido a ese proyecto para generar su configuración. Para una instalación independiente, utilizar un proyecto propio y las mismas reglas. `google-services.json` y `firebase_options.dart` se generan localmente y no se versionan. Nunca publicar cuentas de servicio ni credenciales administrativas.

Cloudinary utiliza un preset sin firma. Sus valores públicos pueden sustituirse al ejecutar con `--dart-define=CLOUDINARY_CLOUD_NAME=... --dart-define=CLOUDINARY_UPLOAD_PRESET=...`. Nunca incluir un API secret en Flutter. El cliente valida JPG/PNG/WebP y 5 MB. Configurar formatos permitidos y opciones restrictivas en el proveedor; un preset público puede ser abusado y no ofrece seguridad fuerte. Según la documentación de Cloudinary, no existe límite de tamaño por preset: el límite cliente no sustituye los límites de cuenta ni un backend firmado.

Referencia de configuración: [Firebase para Flutter](https://firebase.google.com/docs/flutter/setup) y [presets de Cloudinary](https://cloudinary.com/documentation/upload_presets).

Firestore guarda perfiles privados y misiones compartidas. SQLite guarda progreso personal por `user_id` y `quest_id`, con unicidad y estados activa/completada. La finalización es manual; no hay GPS obligatorio, sincronización de progreso entre dispositivos ni garantía de imágenes remotas offline. Si falla Firestore después de subir una foto, se conserva la URL para reintentar; pueden quedar imágenes huérfanas, sin borrado administrativo desde el cliente.

### Experiencias y migración local

SQLite versión 2 añade `experience_text` y `experience_photos` (lista JSON de rutas) mediante `ALTER TABLE`, conservando los registros de la versión 1. Cancelar elimina únicamente la aceptación activa del usuario. Completar exige un relato de hasta 2000 caracteres y admite cero a cinco fotos JPG/PNG/WebP de hasta 5 MB cada una. Se guardan copias en el directorio privado de documentos de la app, separadas por cuenta: no se publica el relato ni se suben estas fotos personales a Firestore/Cloudinary. Los historiales antiguos siguen disponibles aunque no tengan relato. Borrar los datos de la app elimina también estas experiencias y fotos locales.

### Ubicación y búsqueda

`geolocator` solicita ubicación únicamente en primer plano para centrar el mapa y el selector. Si se deniega el permiso, el GPS está desactivado o no responde, se muestra un aviso y siguen disponibles la búsqueda y la selección manual. Al abrir una misión concreta o editar su ubicación, se conserva el punto de esa misión. No hay seguimiento en segundo plano ni verificación GPS de finalización.

Las búsquedas se envían explícitamente al pulsar Buscar/Enter, con Photon sobre datos OSM, caché de sesión y separación mínima de un segundo entre peticiones. No se envía automáticamente la posición del dispositivo al buscador. El servidor de demostración tiene disponibilidad y uso limitados; puede sustituirse con `--dart-define=PLACE_SEARCH_URL=https://tu-servidor/api/`. [API y condiciones de Photon](https://photon.komoot.io/).

`integration_test/experience_upgrade_test.dart` verifica la ampliación con lectura de las misiones existentes, una SQLite temporal y fotos en un directorio temporal. No publica, edita ni borra documentos Firestore. Requiere una sesión iniciada personalmente y ubicación del emulador configurada. No utilizar la prueba anterior `mvp_live_test.dart` sobre datos que se deban preservar: esa prueba anterior sí crea publicaciones técnicas.

## Verificación

- `flutter analyze`: sin observaciones.
- `flutter test`: 22 pruebas aprobadas; la prueba de red Cloudinary se omite por defecto. Incluye validaciones/modelos, reintento sin repetir subida, navegación protegida, cuenta editable, autor visible, SQLite real con unicidad/reapertura/aislamiento, migración v1→v2, cancelación, relato obligatorio, doble confirmación, fotos privadas y búsqueda/ubicación tardía.
- `integration_test/experience_upgrade_test.dart`: ampliación verificada en Android (54 s), con sesión real, lectura Firestore, foto de una misión existente, progreso/fotos temporales, cancelación, relato, dos fotos, segunda confirmación, reapertura, GPS simulado del emulador y búsqueda Photon real. El selector de fotografías se inyecta en esta prueba; la multiselección en galería puede comprobarse manualmente en el dispositivo.
- `integration_test/mvp_live_test.dart`: prueba opt-in del recorrido original, verificado antes de la ampliación en 40 s. La adaptación del formulario se conserva para futuros recorridos; no se ejecutó sobre los datos actuales para evitar publicaciones técnicas.
- `flutter build apk --debug --target lib/main.dart`: compilación Android verificada. Compilar no sustituye probar el recorrido.

La prueba de integración requiere una sesión iniciada personalmente en la app y una imagen propia/autorizada llamada `sidequest-probe.png` en su directorio interno `files/`. Crea una misión técnica real y registra progreso; ejecutarla tiene efectos en los servicios y no elimina sus datos. En un emulador de desarrollo, copiar la imagen mediante `adb push` y `adb shell run-as com.alanherbas.sidequest` antes de ejecutar:

```sh
flutter drive --driver test_driver/integration_test.dart --target integration_test/mvp_live_test.dart -d <id_android> --keep-app-running
```

Las capturas del driver quedan en `build/evidence/`, fuera de Git. `--keep-app-running` conserva la instalación y la sesión al terminar. La prueba inyecta una imagen y coordenadas autorizadas para verificar el flujo remoto; la galería y el selector se comprueban además en la aplicación normal. No introducir contraseñas en comandos ni en archivos de prueba. Las evidencias académicas y documentos se conservan localmente, por decisión del integrante.

OpenStreetMap se muestra con atribución visible y el identificador de la app. El proveedor público de teselas se utiliza para la demostración académica, sin descarga masiva ni navegación GPS. Las categorías y coordenadas permiten usar otras ciudades.

## Organización

Alan Gael Herbas Robles, integrante único: planificación, análisis, UI/UX, desarrollo, arquitectura, integraciones, pruebas y documentación. [Tablero Trello](https://trello.com/b/t0qAOJB2/sidequest-proyecto-final-flutter).

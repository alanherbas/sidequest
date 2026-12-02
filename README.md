# SideQuest

**La vida real es un mundo abierto. Cada día puede ser una nueva misión secundaria.**

Aplicación móvil social de exploración urbana: transforma actividades cotidianas en misiones geolocalizadas para descubrir lugares, publicar experiencias y registrar desafíos completados. Su identidad se inspira en menús de misiones RPG y juegos de mundo abierto. La Paz, Bolivia, será escenario de demostración; las coordenadas permiten otras ciudades.

## Estado real

Fase 01: planificación y proyecto Flutter Android inicial. La aplicación ejecutable es el contador de la plantilla identificado como SideQuest; no es la interfaz final ni contiene misiones simuladas. Firebase, SQLite, mapas, Cloudinary, Provider y go_router **aún no están integrados**. Fase 02 requiere aprobación manual.

- [Repositorio existente](https://github.com/alanherbas/sidequest)
- [Tablero Trello](https://trello.com/b/t0qAOJB2/sidequest-proyecto-final-flutter)
- [Planificación inicial editable](docs/SideQuest_Tarea1_Planificacion_Inicial.docx)
- [Registro de comprobaciones](docs/DEV_LOG.md)
- [Evidencias](docs/evidencias/README.md)

## Integrante y roles

Modalidad individual. Nombre académico completo: **pendiente de confirmación**. Trello identifica la cuenta como Alan Herbas (`hra0036131`); Git está configurado como `alanherbas`. Estos identificadores no sustituyen la confirmación del nombre académico.

El único integrante asume planificación, análisis, UI/UX, Flutter, arquitectura, bases de datos, integraciones, Git/Trello, pruebas y documentación. Las tarjetas registran responsable, prioridad, fecha y aceptación. El conector no habilita asignación nativa de miembros; el responsable consta en la descripción.

## Objetivo y MVP previsto

Incentivar la exploración mediante misiones geolocalizadas e identidad de videojuegos integrando autenticación, persistencia local/nube, mapas e imágenes.

- Registro, login/logout y acceso protegido.
- Explorar misiones, consultar detalles y mapa.
- Publicar con fotografía y coordenadas: subir a Cloudinary, guardar en Firestore y verificar aparición en listado/mapa.
- Aceptar y completar manualmente; consultar activas, completadas y progreso personal en SQLite.

Recorrido: login → explorar → detalle → mapa → aceptar → completar → progreso. Disponible significa ausencia de progreso local; activa/completada se guardan por usuario. No hay comprobación GPS automática.

Fuera del MVP: chats, seguidores, comentarios, likes, rankings globales, push, GPS en tiempo real, IA, pagos, inventarios y niveles complejos. Extras solo tras verificar requisitos obligatorios.

## Tecnologías y arquitectura previstas

Flutter/Dart, MVVM, Provider + ChangeNotifier, go_router, Firebase Authentication, Firestore, SQLite con sqflite, flutter_map/OpenStreetMap, Cloudinary, Git/GitHub y Trello. Android primero; no se exige API REST adicional.

Models: datos; Views: interfaz; ViewModels: estado/presentación; Repositories: datos; Services: integraciones; Widgets: reutilización; Routes: navegación; Core: tema/constantes/utilidades. Las Views no consultarán Firebase, SQLite o Cloudinary directamente. Se crearán capas progresivamente desde Fase 02; hoy existen `lib/main.dart`, `test/` y Android.

## Requisitos y ejecución

Entorno comprobado el 02/12/2026: Flutter **3.50.0 stable**, Dart **3.14.0**, Android SDK 36.0.0 y licencias aceptadas. Se conserva SDK existente. Dependencias iniciales resueltas por la plantilla del SDK y fijadas en `pubspec.lock`; las futuras se verificarán antes de instalar. GitHub CLI no está disponible; Git basta para publicar.

```sh
git clone https://github.com/alanherbas/sidequest.git
cd sidequest
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run -d <id_android>
flutter build apk --debug
```

Si ya tienes esta carpeta, no vuelvas a clonar. Instala SDK e imagen Android de 64 bits compatible mediante Android Studio, o conecta un Android con depuración USB. APK de desarrollo: `build/app/outputs/flutter-apk/app-debug.apk` (no versionado). Firma/distribución de producción pendientes.

## Configuración externa y seguridad

Fase 01 no requiere credenciales externas. Firebase y Cloudinary se configurarán y probarán en fases autorizadas. No incluir API secret de Cloudinary, cuentas de servicio, contraseñas, tokens ni claves de firma en Flutter/Git. Configuración local ignorada; ejemplos futuros sin secretos.

Firestore comparte misiones y mantiene privados los datos de cuenta. SQLite aísla progreso por `user_id` con unicidad `(user_id, quest_id)`; no se promete sincronización entre dispositivos ni imágenes remotas offline. OSM con atribución y política del proveedor respetada. Fotos/formularios/coordenadas con validación, límites de subida y errores sin éxito falso.

## Documentación y entrega

- [Contexto y esquema previsto](docs/PROJECT_CONTEXT.md)
- [Requisitos académicos y evaluación](docs/REQUIREMENTS.md)
- [Fases y fechas provisionales](docs/ROADMAP.md)
- [Dirección artística para revisión](docs/ART_DIRECTION.md)
- [Reglas permanentes](AGENTS.md)

El DOCX oficial establece entrega formal única tras siete días por Teams: informe máximo tres páginas, tabla de aportes, tres pruebas reales, video, demo y defensa. El estudiante indica además entrega inicial del 02/12/2026 a las 12:00 Bolivia. Son entregables distintos. El original se conserva localmente en `ARCHIVOS CONTEXTO IA/`, ignorado en Git.


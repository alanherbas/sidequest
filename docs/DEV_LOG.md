# Registro de desarrollo

## 2026-12-02 — Fase 01, ejecución

Autorización: solo planificación/configuración; Fase 02 requiere confirmación. Plazo inicial 12:00 Bolivia/16:00 UTC; resto del calendario provisional.

### Inspección y decisiones

- Carpeta sin Git/código; solo DOCX oficial. Leído completo con ZIP/XML, incluidas tablas. Original ignorado, no redistribuido.
- git ls-remote --symref devolvió sin referencias y fetch sin ramas: remoto existente vacío. git init -b main; git remote add origin https://github.com/alanherbas/sidequest.git; git fetch origin. No se creó remoto ni se alteró historial.
- Identidad Git existente alanherbas y correo conservados; GitHub CLI no disponible. Push verificará autenticación.
- Flutter 3.50.0 stable, Dart 3.14.0; SDK Android 36.0.0/licencias correctos. No actualizar SDK global. Visual Studio sin C++ para Windows, fuera del objetivo Android.
- flutter create --project-name sidequest --org com.alanherbas --platforms android . creó en raíz. Ajustes de nombre/descripción/label y texto de prueba. Contador técnico, sin diseño final. Plantilla usa material_ui; se conserva dependencia del SDK.
- Trello: comprobados tableros existentes; creado SideQuest privado, cinco listas exactas y 17 tarjetas con prioridad/fecha/responsable/aceptación y checklist. Conector rechaza memberId: "args due/memberId are not enabled"; tampoco expone asignación nativa a tarjeta. Limitación técnica, no rechazo de aprobación. Responsable en descripción; asignación nativa pendiente en UI.
- Nombre académico completo pendiente; cuenta Trello Alan Herbas no se usa como confirmación académica.

### Comandos y comprobaciones

Inspección Git/config/archivos, flutter --version, dart --version, flutter doctor -v, flutter devices, flutter emulators, lectura DOCX y Word COM 16.0 disponible.

flutter analyze: No issues found (30.4 s). flutter test: 1 prueba de widgets aprobada, contador 0→1. flutter build apk --debug: APK generado correctamente, assembleDebug 180.8 s. Logs reales en docs/evidencias. No acreditan futuras integraciones.

flutter emulators --launch Medium_Phone inició Android 8.1 x86 unsupported. Se inició Medium_Phone_2 (Android 15/API35 x86_64) para ejecución compatible. Registrar comprobación real al cerrar.

### Archivos y cierre pendiente

Android, lib/main.dart, test/widget_test.dart, pubspec.yaml/lock, analysis_options.yaml, .gitignore, README, AGENTS y documentos PROJECT_CONTEXT, REQUIREMENTS, ROADMAP, ART_DIRECTION, DEV_LOG. DOCX/evidencias en preparación.

### Cierre técnico de Fase 01 — para revisión manual

APK instalado con ADB en emulator-5556: Success. Actividad com.alanherbas.sidequest/.MainActivity iniciada. UIAutomator confirmó contador 0, toque automatizado en botón Increment y segundo XML confirmó 1. Capturas inicial/posterior recuperadas; captura inicial inspeccionada visualmente. Es interacción automatizada, no prueba manual del estudiante. Ver android_execution.txt, PNG y XML.

Primer commit real: [fd71500511f9520db4e861f46559926270dbe651](https://github.com/alanherbas/sidequest/commit/fd71500511f9520db4e861f46559926270dbe651), chore: initialize SideQuest Flutter project and phase 01 planning. Autor/committer: identidad Git existente alanherbas. Push a main correcto; git ls-remote origin refs/heads/main devolvió el mismo hash. No force push, cambios de permisos ni repositorio alternativo. No fue necesario gh.

DOCX inicial: docs/SideQuest_Tarea1_Planificacion_Inicial.docx, generado en Open XML, XML/ZIP validados y abierto correctamente en Microsoft Word 16.0: **2 páginas, 1 imagen**. Solo párrafos Normal, texto negro, cuerpo 11, título 16, etiquetas en negrita; sin portada, encabezados/pies ni tablas. Contiene tema/nombre/descripción, MVP, identificación/roles, enlaces reales, distribución y evidencias/pendientes. Captura Android real insertada. Nombre académico pendiente explícito. Scripts/datos reproducibles en tools/.

Incidencias de documentación: primer patch rechazado por intentar borrar/agregar README en una sola operación; se aplicó en operaciones separadas. Windows PowerShell interpretó mal un script UTF-8 sin BOM; corregido BOM. El guardado COM de Word no terminó; se descartó ese procedimiento y se generó DOCX Open XML directamente. Reapertura real en Word correcta; exportación PDF opcional no se usa como evidencia de entrega. La validación inicial del generador usaba InnerText del documento XML; corregida a DocumentElement.InnerText. No hay pruebas fallidas ocultas ni DOCX dado por válido solo por extensión.

flutter pub outdated ejecutado: plantilla compatible resuelta; algunas actualizaciones mayores/transitivas disponibles, no instaladas. Se conserva lockfile probado y se comprobarán los paquetes acordados en su fase. Logs convertidos a UTF-8 para lectura en GitHub, sin alterar resultados (solo codificación y espacios finales). git diff --check detectó espacios finales en logs/documentos; corregidos antes del cierre. Búsqueda de secretos: coincidencias de documentación y atributo password=false de XML, no credenciales. Configuraciones privadas/build/original ignorados.

Trello verificado por lectura: exactamente cinco listas; 17 tarjetas sin duplicados, cada una con checklist, responsable documental, prioridad, fecha y aceptación. 01A y 01B terminadas con evidencia; 01C y 01D en revisión por asignación nativa/revisión humana; 13 de fases posteriores pendientes, ninguna bloqueada ni integración futura declarada lista. Conector no permite asignar miembros ni crear etiquetas temáticas; áreas documentadas en descripción (etiquetas eran sugeridas). No se cambió visibilidad del tablero privado ni del repositorio existente. API pública de GitHub consultada sin autenticación: alanherbas/sidequest es público, rama main; esto comprueba lectura pública del repositorio, no una revisión del docente. Snapshot de estados en trello_status_phase01.json; trello_backlog.json conserva el momento de creación.

Segundo avance de documentación preparado con mensaje docs: add initial planning DOCX and verified phase 01 evidence. Incluye DOCX validado y evidencia de primer push. Su hash final se verifica contra remoto y se comunica en el cierre de fase; el DOCX enlaza el primer commit real para evitar autorreferencia. No se creó PR por tratarse del primer avance individual en main sin ramas previas.

### Checklist manual del estudiante (todo pendiente)

1. Abrir DOCX y confirmar nombre académico completo; reemplazar campo pendiente o comunicar el dato para actualizarlo.
2. Abrir SideQuest en emulador Android; pulsar + y comprobar incremento visible. No confundir esta plantilla con el diseño final.
3. Revisar tablero, cinco listas y 17 tareas; tarjeta → Miembros → seleccionar propia cuenta en cada tarjeta. El responsable ya consta en descripción.
4. Verificar acceso docente a GitHub y tablero; invitar al docente al tablero privado mediante Compartir cuando corresponda. No se verificó acceso de otra cuenta ni se cambió visibilidad.
5. Tomar capturas reales de Trello con listas/tareas y GitHub con primer commit. Capturas de navegador pendientes, no fabricadas. El DOCX ya identifica ese pendiente.
6. Revisar MVP, fases y dirección artística provisional. Confirmar Fase 01 antes de iniciar Fase 02.

No se han implementado ni probado Firebase, Firestore, SQLite, OSM, Cloudinary, Provider o go_router. Todas las pruebas funcionales del MVP quedan pendientes. Fase 01 técnicamente preparada para revisión, no aprobada por el estudiante.

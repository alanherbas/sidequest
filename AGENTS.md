# Reglas permanentes de SideQuest

## Alcance y fases

Leer README y docs/DEV_LOG.md antes de trabajar; inspeccionar archivos e historial antes de editar. Fuente académica: Proyecto_Final_Flutter.docx, sintetizada en docs/REQUIREMENTS.md. Las decisiones del estudiante concretan el producto. No inventar datos académicos, fechas oficiales, enlaces, commits ni resultados.

Antes de cada fase explicar objetivo/tareas; implementar solo la autorizada; conservar funcionalidades; ejecutar análisis, compilación y pruebas viables; registrar resultados/checklist manual; esperar confirmación antes de avanzar. Fase 01 no autoriza Firebase, SQLite, mapas, Cloudinary ni interfaces definitivas. Aprobación pendiente no equivale a prueba aprobada. No usar subagentes salvo solicitud explícita.

## Producto y arquitectura

MVP individual en siete días. Usuario protagonista, ciudad mundo abierto, misiones reales; identidad de menú RPG, sin apariencia turística genérica. Priorizar requisitos académicos antes de extras. Tecnologías: Flutter/Dart, MVVM, Provider/ChangeNotifier, go_router, Firebase Auth, Firestore, sqflite, flutter_map/OSM, Cloudinary. No sustituir sin consulta; verificar versiones estables compatibles antes de agregar paquetes y conservar lockfile.

Crear progresivamente Models, Views, ViewModels, Repositories, Services, Widgets, Routes y Core. Sin acceso directo de Views a bases o Cloudinary. Código sencillo y defendible, sin sobreingeniería. Usar async/await, carga, validaciones y errores comprensibles; no mostrar éxito sin comprobar operación real.

SQLite: unicidad user_id/quest_id y aislamiento entre cuentas; active/completed, disponible por ausencia. Completado manual. Foto primero en Cloudinary, luego URL/datos en Firestore; prevenir doble envío y documentar fallos parciales. No prometer sincronización ni imágenes offline.

## Diseño y seguridad

Consultar docs/ART_DIRECTION.md. Fase 01 solo documenta. Revisar moodboard, logo, paleta, tipografía/licencias, iconos, wireframes, componentes, pantallas y animaciones antes del diseño definitivo. Inspiración Persona/Zelda/Fortnite sin copiar recursos protegidos. Centralizar estilos desde Fase 02. Contraste, legibilidad, tamaño táctil, rendimiento y estados además de color. Extras después del MVP.

Nunca publicar contraseñas, tokens, cuentas de servicio, API secret de Cloudinary o claves de firma; no imprimir credenciales en logs. Firestore con autenticación, propietario y validación de tipos/campos; correos privados. Validar fotos/formularios/coordenadas; restringir presets por formato/tamaño/opciones y documentar límites. OSM con atribución/política del proveedor. Recursos con licencia. Cambios destructivos, permisos e historial requieren autorización.

## Git, Trello y evidencias

Usar únicamente https://github.com/alanherbas/sidequest.git. Verificar origin, identidad y remoto; no crear repositorio alternativo, force push ni borrar historial. Commits descriptivos con identidad existente; revisar diff/secretos y verificar hash remoto. Evidencia commit/PR real en Trello.

Tablero: https://trello.com/b/t0qAOJB2/sidequest-proyecto-final-flutter. Listas exactas Pendiente, En proceso, En revisión, Terminado, Bloqueado. Consultar antes de crear; no duplicar. Tarjetas con tarea, responsable, fecha, prioridad, aceptación, checklist pertinente y evidencia. No cerrar sin comprobación. Conector no habilita miembros: responsable en descripción, asignación nativa pendiente en UI; no afirmar asignación nativa realizada.

Actualizar DEV_LOG: fecha/fase, acciones, archivos, decisiones, comandos, resultados, bloqueos, commits y aprobación. Diferenciar pruebas automáticas, interacción automatizada en emulador y revisión humana del estudiante. No fabricar capturas ni usar simulaciones como integraciones. APK/build/secretos no se versionan.

DOCX inicial: editable, texto negro, 1–2 páginas, párrafos normales y etiquetas en negrita; sin portada, encabezados/pies ni tablas complejas ni estilos de encabezado. Es distinto del informe final ≤3 páginas. Nombre académico pendiente de confirmación explícita.


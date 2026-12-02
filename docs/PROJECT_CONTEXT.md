# Contexto y MVP de SideQuest

Tema: exploración urbana, gamificación y experiencias reales. Eslogan: «La vida real es un mundo abierto. Cada día puede ser una nueva misión secundaria».

SideQuest convierte actividades cotidianas en pequeñas misiones geolocalizadas. Usuarios descubren experiencias de otras personas, consultan mapas, publican con fotos, aceptan desafíos y registran progreso. Es una aplicación funcional con identidad RPG/mundo abierto. La Paz será escenario de demostración, sin restricción técnica por ciudad.

Objetivo general: incentivar exploración mediante misiones geolocalizadas integrando autenticación, persistencia local/nube, mapas e imágenes. Específicos: descubrir/publicar experiencias, registrar progreso, aplicar MVVM, cumplir tecnologías acordadas, diseñar experiencia atractiva y mantener evidencias GitHub/Trello.

## MVP y flujos

Registro, login/logout, explorar, detalle, mapa, aceptar, consultar activas, publicar con foto/coordenadas, completar manualmente y consultar completadas/progreso persistente.

Principal: login → explorar → detalle → mapa → aceptar → completar → progreso.
Publicación: login → crear → validar → foto/coordenadas → Cloudinary → Firestore → verificar listado y mapa. Si falla una etapa, informar y permitir recuperación; no éxito falso ni doble envío. Documentar durante integración la estrategia ante imagen subida pero Firestore fallido, sin exponer secretos de borrado en cliente.

Estados: disponible por ausencia de registro local; activa/completada como active/completed en SQLite por usuario. Sin GPS automático. Sesión previamente disponible permite consultar progreso local offline; no prometer login nuevo offline, fotos remotas sin Internet ni sincronización entre dispositivos.

## Pantallas previstas

1. Login: correo/contraseña, identidad, validaciones, carga, errores, acceso a registro.
2. Registro: nombre, correo, contraseña/confirmación; Firebase Authentication.
3. Explorar / Quest Board: progreso/cantidades y tarjetas con foto, título, categoría y resumen; filtros opcionales.
4. Detalle: foto, descripción, objetivo, categoría, ubicación, creador, mapa y aceptar/completar según estado.
5. Crear: título, descripción, categoría, foto, coordenadas seleccionadas y publicación con estado real.
6. Mapa: OSM interactivo, atribución, marcadores útiles/detalle, modo selector por toque.
7. Misiones / Quest Log: activas/completadas, cantidades, detalle y fecha.
8. Perfil: datos propios, cantidades, progreso y logout.

Barra propuesta: Explorar, Mapa, Crear, Misiones, Perfil. go_router con protección según autenticación. Revisar diseño en Fase 02.

## Esquema previsto (aún no implementado)

Firestore users/{uid}: uid, username, email, createdAt. Lectura de correo solo para propietario; no exponer colección de perfiles con correo al público.
Firestore quests/{id}: id, title, description, category, imageUrl, latitude, longitude, createdBy, creatorName, createdAt. IDs coherentes y timestamps de servidor. Usuarios autenticados consultan/publican; reglas validan tipos/campos/propietario y bloquean cambios ajenos. Objetivo y referencia textual del lugar pueden incluirse en description inicialmente; documentar cualquier campo adicional.

SQLite user_quests: id, quest_id, user_id, title, description, category, image_url, latitude, longitude, status, accepted_at, completed_at. UNIQUE(user_id, quest_id); status active/completed; completed_at coherente con estado. Copia local de misión para consulta offline, filtrada siempre por usuario. Definir representación de fechas y migraciones al implementar.

Categorías: Exploración, Naturaleza, Gastronomía, Arte y cultura, Bienestar, Fotografía, Otras. Icono/color/etiqueta comunes, sin sistemas separados.

## Exclusiones y ejemplos

Sin chats, seguidores, comentarios, likes, rankings globales, push, GPS en tiempo real, verificación automática, IA, moderación automática, pagos, tiendas, inventarios, avatares 3D o niveles complejos. Rangos/logros/XP/sonidos/animaciones extra condicionados al MVP verificado.

Ideas conceptuales: Sobre las nubes (mirador/atardecer), Una nueva taza (cafetería), Arte escondido (mural), Desconexión (parque), Explorador urbano (monumento), Nuevos sabores, Un momento para ti, Fuera de la ruta, Cazador de recuerdos. No son datos reales publicados ni evidencia de integración.

## Integrante

Individual. Nombre académico completo pendiente. Cuenta Trello Alan Herbas / hra0036131; Git alanherbas. Todos los roles: planificación, análisis, UI/UX, Flutter, arquitectura, datos, integraciones, Git/Trello, pruebas y documentación. Debe comprender y defender todo el sistema; sin institución/docente inventados.


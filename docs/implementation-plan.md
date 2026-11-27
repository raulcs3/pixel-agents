# Plan de implementación · Content Factory

La auditoría inicial está completa. El código actual fue validado sin modificarlo. El desarrollo se organiza en fases verticales, conservando cada sistema existente y haciendo verificables sus resultados.

## Fase 1 · Base operativa y tareas estructuradas

- Resolver el versionado/arranque del backend para que Godot se conecte a la versión que lleva empaquetada.
- Crear perfiles tipados y una cola local de tareas con ID, agente, estados, tiempos, resultados, archivos, error y mensajes estructurados.
- Mantener el modo de una tarea audiovisual pesada a la vez, pero permitir estados de subtareas coordinadas.
- Registrar operaciones y aplicar límites a rutas/URLs, herramientas y tamaños de entrada.
- Añadir panel de tareas/historial al HUD sin eliminar los paneles actuales.

## Fase 2 · Scout con fuentes legítimas

- Conector sin credenciales para catálogos abiertos y material con licencia explícita, además de importación de vídeos locales.
- YouTube Data API solo como integración opcional configurada por el usuario; no usar scraping de páginas ni extracción de streams.
- Resultados con URL, duración cuando esté publicada, licencia/fuente, contexto, motivo y puntuación heurística explicable.
- Guardar candidatos como datos estructurados y permitir seleccionar material propio/autorizado.

## Fase 3 · Clipper local

- Verificar primero compatibilidad de FFmpeg y Faster-Whisper con Python disponible; aislar herramientas en scripts de instalación reproducibles.
- Procesar vídeo local autorizado: metadatos, transcripción, selección inicial de segmento, vertical 9:16, normalización, subtítulos y exportación MP4 reproducible.
- Mantener estilos configurables y fallback por CPU; medir uso de GPU/RAM antes de activar modelos de visión.
- Guardar los productos en `outputs/projects/<proyecto>/<fecha>/` con manifiesto de proceso.

## Fase 4 · Publisher con aprobación humana

- Preparar borradores de título, descripción, hashtags y traducciones; almacenar clip y metadatos en una cola local.
- Requerir aprobación expresa antes de cualquier envío externo.
- Integrar OAuth de YouTube y TikTok de forma opcional; sin credenciales, completar y probar todo el flujo hasta «Necesita aprobación».
- Guardar estados, IDs/URL de publicación y métricas únicamente cuando una API oficial las exponga.

## Fase 5 · Manager y coordinación

- Interpretar una instrucción, generar subtareas Scout → Clipper → Publisher y pasar resultados por contratos JSON, no por historial conversacional.
- Permitir dirigirse al Manager y a cada agente; presentar progreso y fallos por tarea.
- Usar Ollama por defecto con selección de modelo por perfil/tipo de tarea; APIs externas siempre optativas.

## Fase 6 · Oficina interactiva y perfiles reutilizables

- Asociar perfiles, herramientas y estados reales a los puestos existentes.
- Añadir ventanas Godot móviles/redimensionables para resultados, edición, cola y archivos.
- Abrir URL en navegador externo controlado como primera implementación estable; valorar WebView/CEF como módulo opcional después de revisar compatibilidad/licencias.
- Añadir plantillas de perfiles/oficinas sin acoplar cada nueva especialización a lógica exclusiva.

## Fase 7 · Empaquetado, pruebas y documentación

- Verificar el producto exportado, backend embebido, instalación limpia y recuperación de errores.
- Ejecutar pruebas de API, Ollama, importación local, clip exportado reproducible fuera de Godot, cola y aprobación.
- Documentar instalación, dependencias, modelos, APIs, operaciones, limitaciones y pasos de prueba del usuario.

## Requisitos externos confirmados durante la planificación

- YouTube Data API permite subir con `videos.insert` usando OAuth y el scope `youtube.upload`; las cuotas aplican. Se documentará y probará solo con consentimiento/configuración explícita.
- TikTok exige una app registrada, producto Content Posting, autorización del scope `video.publish` y consentimiento del creador. Los clientes no auditados quedan limitados a visibilidad privada. La integración no debe publicar de forma invisible ni eludir estos requisitos.
- FFmpeg publica código fuente y enlaza builds Windows de terceros; cualquier binario se validará por origen y checksum antes de instalarlo.

Fuentes de requisitos de plataformas: [YouTube Data API: getting started](https://developers.google.com/youtube/data/getting-started), [YouTube `videos.insert`](https://developers.google.com/youtube/v3/docs/videos/insert), [TikTok Content Posting: get started](https://developers.tiktok.com/docs/en/content-posting-api-get-started), [TikTok Direct Post](https://developers.tiktok.com/docs/en/content-posting-api-reference-direct-post), [FFmpeg Windows downloads](https://ffmpeg.org/download.html).

Las fases 2–4 forman el primer flujo de producto utilizable. Las fases de ventanas avanzadas y navegador embebido son posteriores a tener ejecución y resultados fiables.

## Progreso de implementación

### Fase 1 · Registro persistente de tareas directas

- Cada petición existente a `/api/run` crea una ficha con ID UUID, agente, tarea, estado, fechas UTC, resultado, archivos, errores y mensajes de evento.
- El backend conserva hasta 500 fichas en `task_history.json`, mediante escritura atómica.
- `GET /api/tasks` devuelve el historial; `/api/status` incluye las últimas 100 entradas.
- Godot incorpora un historial plegable de las seis tareas recientes. El estado visual sigue conectado al estado real.
- La copia empaquetada `godot_office/backend/office.py` está sincronizada con `office.py`.
- Verificado: sintaxis Python, importación de proyecto Godot, tarea Ollama real, registro consultable, restauración del historial tras reiniciar el backend y arranque headless de la escena con API en el puerto 8766. Entorno de prueba temporal; no se instalaron dependencias.

Al cierre de la fase 1, las tareas directas usaban «Trabajando», «Completado» y «Error». Las fases posteriores añadieron Scout y procesamiento Clipper; el grafo de subtareas, estados de aprobación y permisos por herramienta siguen pendientes. Si falla la escritura del historial, la tarea termina y el fallo de persistencia se omite por ahora.

### Fase 2 · Scout con Wikimedia Commons

- Integrado `POST /api/scout/search` con el Action API oficial de Wikimedia Commons.
- Se filtran archivos de vídeo y se devuelven licencia, condiciones, autor, URLs y duración cuando el catálogo la proporciona. El proceso no descarga medios.
- Cada búsqueda queda como tarea persistente en estado «Investigando» y pasa a «Completado» o «Error» según la respuesta del conector.
- El HUD incluye una búsqueda y presenta candidatos en el panel de resultados con motivo y puntuación heurística declarada.
- Prueba real de «nature»: 3 candidatos devueltos, incluido `Nature montage around Aberfeldy.webm`, con licencia `CC0`. La búsqueda quedó registrada como completada y sus tres candidatos se conservaron en el resultado JSON de la tarea.
- Python y Godot pasaron las comprobaciones de sintaxis/importación después de integrar el panel.
- Se exportó `release/Pixel Agents Content Factory.exe` sin sobrescribir los ejecutables existentes. El ejecutable arrancó en modo headless con código 0 y la escena usó el backend de API en puerto 8766.

La puntuación y el motivo de esta primera búsqueda se basan solo en metadatos; Scout no descarga los candidatos ni calcula momentos interesantes.

### Fase 3 · Clipper local de vídeo

- Integrada la lista de vídeos que el usuario coloca en `inputs/authorized_videos` y una acción para procesarlos en el HUD.
- El backend analiza duración/audio con FFprobe, transcribe con Faster-Whisper small en CPU int8, selecciona momentos por densidad de voz, prepara SRT en español/inglés con Ollama y exporta con FFmpeg. La ficha y preferencias locales admiten 9:16/16:9/1:1, 720p/1080p, subtítulos configurables, selección por estilo/ritmo, música local y contenedores MP4/MOV/MKV. Se mantiene NVENC con alternativa x264.
- Cada fase queda registrada en la ficha de tarea; el manifiesto incluye los archivos y parámetros producidos.
- FFmpeg y el entorno Python aislado están instalados bajo `godot_office/tools`; el modelo pequeño está cacheado en `godot_office/models`.
- El ejecutable nuevo `release/Pixel Agents Content Factory Clipper.exe` se exportó sin sobrescribir builds anteriores. La API del `.exe` reportó herramientas disponibles; se procesó el vídeo sintético local de prueba y se produjeron clips ES/EN, subtítulos y transcripción. Un segundo chequeo consultó Commons desde el mismo ejecutable y devolvió dos resultados con atribución/licencia.

Límites actuales de Clipper: recorte centrado sin seguimiento de caras, selección heurística por densidad de voz, subtítulos estáticos, máximo de 30 minutos/1,5 GB y solo español e inglés. Los estilos avanzados de montaje, música y publicación automática aún no están conectados.

### Fase 4 · Publisher con cola local y aprobación

- Añadido el perfil Publisher al gestor de agentes y reasignado un puesto existente de la oficina; el equipo por defecto al ejecutar Godot es Scout, Clipper y Publisher, conservando las otras especialidades disponibles en el gestor.
- Publisher lista los MP4 producidos por Clipper y usa la transcripción local con Ollama para crear título, descripción y hashtags para YouTube Shorts o TikTok.
- Los borradores se guardan en una cola JSON local persistente y muestran el clip, metadatos, sugerencia de horario y estado de revisión.
- El usuario puede aprobar o rechazar. Aprobar solo autoriza publicación manual: el sistema no sube contenido sin OAuth ni presenta como publicada una tarea que no se ejecutó.
- La decisión se anota en la tarea y queda persistida junto a la cola.
- El build final `release/Pixel Agents Content Factory Final.exe` arranca con Scout, Clipper y Publisher activos. Desde él se consultaron tres resultados de Commons, se detectaron las herramientas de Clipper y Publisher creó un borrador local que sobrevivió al reinicio del backend y quedó esperando aprobación.

Pendiente: OAuth y subida oficial a YouTube/TikTok, registro de URL y métricas. La cola offline sí puede probarse sin credenciales. También quedan pendientes el manager de una sola instrucción que orquesta los tres agentes, la aprobación/revisión integrada del vídeo y las ventanas de navegador.

## Rediseño UI/UX · en progreso

La auditoría previa, la arquitectura, las funcionalidades protegidas y el plan de fases están en [ui-ux-audit.md](ui-ux-audit.md). El proyecto conserva una sola escena principal y construye el HUD desde `main.gd`; no se necesitan escenas nuevas.

Fases de esta iteración: 1 auditoría; 2 shell adaptable y paneles; 3 acciones guiadas y chat; 4 modal de ajustes con controles reales y opciones futuras claramente deshabilitadas; 5 catálogo de personalización separado de la lógica; 6 bienvenida; 7 validación de resolución, regresiones y exportación.


## Rediseño UI/UX · implementado en esta iteración

Fases completadas: auditoría; shell adaptable y paneles; acciones guiadas y chat; modal de ajustes con controles reales y opciones futuras claramente deshabilitadas; catálogo de apariencia separado de los perfiles IA; bienvenida omitible; validación funcional y exportación.

- El HUD ofrece cabecera de servicio, panel lateral con pestañas Perfil/Producción/Avanzado, acciones guiadas y modo inmersivo. Las acciones abren los flujos existentes.
- Se usa `canvas_items` con aspecto `expand`, ventana mínima 1120×700 y márgenes adaptados al tamaño disponible.
- El modal permite cambiar resolución y escala, abrir el gestor de agentes y Publisher, consultar rutas y pedir diagnóstico. Las opciones sin implementación están deshabilitadas y marcadas «Próximamente».
- El catálogo `godot_office/data/catalogs/agent_appearances.json` separa la apariencia de la definición funcional de los agentes y reserva futuras apariencias/temas sin habilitar compras.
- La bienvenida inicial tiene cuatro pasos, permite omitirla y puede abrirse desde Ayuda. Las preferencias locales recuerdan escala, ventana y estado de la bienvenida.
- Verificado: importación y arranque headless de Godot, prueba automatizada `godot_office/tests/ui_smoke_test.gd`, acciones principales y tamaños 1120×700, 1280×800, 1600×900 y 1920×1080.
- La captura y revisión visual manual no estuvo disponible porque el puente Computer Use no arrancó en esta sesión. La documentación de auditoría recoge esta limitación.
- La interfaz no activa todavía adjuntos, selector de idioma/modelo, tema claro, integraciones externas, nube, pagos ni cosméticos interactivos; se muestran como próximos cuando aparecen en Ajustes.

### Fase 7 · Automatizaciones locales de Clipper

- El planificador local revisa las carpetas configuradas mientras la aplicación está abierta. Al crear una automatización, los vídeos que ya estaban en origen quedan marcados como conocidos para evitar procesarlos retroactivamente.
- Se pueden configurar nombre, carpetas locales, perfil, frecuencia (15 min, 1 h, 6 h, 24 h), 1–3 clips, estabilidad mínima del archivo (0–120 min) y modo supervisado/autónomo.
- Supervisado es el valor inicial: detecta vídeos nuevos y crea tareas «Pendiente de aprobación». El usuario puede aprobar u omitirlas; la aprobación valida que el vídeo no haya cambiado y sigue usando `run_clipper_task`, el motor actual. Autónomo procesa un vídeo nuevo por ciclo cuando Clipper está libre y activo.
- La ficha permite editar, pausar, reanudar y eliminar reglas. No se puede borrar un perfil usado por una automatización activa. Las reglas persisten en `clipper_automations.json`; se conserva historial de tareas.
- No hay acceso a nube ni publicación externa. El planificador se detiene al cerrar la aplicación. El escaneo inicial solo recorre archivos de vídeo directamente dentro de la carpeta de origen (no subcarpetas); el modo autónomo no solicita aprobación por archivo.
- Pruebas: persistencia, exclusión de archivos preexistentes, cola supervisada/aprobación omitida y protección de perfiles; sintaxis Python, 13 pruebas unitarias y smoke test de Godot pasan. La inspección real de la UI detectó que el gestor aparecía al iniciar y su selector no había cargado perfiles; se corrigió, quedó oculto al inicio y en `Pixel Agents - Clipper Phase 7.1.exe` se comprobó que el botón abre el gestor con TikTok, supervisado y lista vacía correctamente representados. El primer `.exe` se mantuvo en uso; la compilación corregida usa un archivo y puerto separados. Godot informa de limitaciones del almacén de certificados y escritura de logs en este entorno.

### Fase 8 · Evolución y árbol de habilidades de Clipper

- Se conserva el registro común `agent_progress.json`: cada trabajo real de Clipper completado suma 20 XP y persiste. Los errores no suman experiencia; cada 100 XP avanza un nivel.
- La ficha de Milo incorpora acceso a un árbol visual consultado desde la API. Los hitos se calculan con XP real: editor local desde el inicio, dominio de perfiles a 100 XP, curador de estilos a 200 XP y operador de automatizaciones a 300 XP. Seguimiento de caras aparece como próximo y se identifica claramente como no implementado.
- Los hitos reflejan maestría, no restringen funciones: edición, perfiles, referencias y automatizaciones siguen accesibles desde nivel 1. El sistema de progresión continúa vinculado al gestor común de agentes.
- Pruebas: estado de hitos en 0, 100 y 200 XP; árbol y entrada desde la ficha verificados en smoke test de Godot. Sin dependencias añadidas.

### Vida de la oficina · movimiento de agentes

- Al abrir la oficina, Nexa, Milo y Zenith se reúnen, saludan y muestran un mensaje breve de bienvenida. Después se dispersan por turnos hacia sus puestos y permanecen de pie mientras pasean.
- Los paseos usan nodos de ruta explícitos que evitan escritorios y muebles. Se corrigió el paso de la cafetería, se retiró un tramo que cruzaba un escritorio y se ajustaron las rutas a la zona de descanso.
- Cada tramo comprueba obstáculos con rayos de seguridad y mantiene separación respecto a los demás agentes. Si un tramo no puede completarse, se detiene y muestra un aviso en vez de seguir atravesando un obstáculo.
- En los descansos pueden acercarse al café o a la zona lounge. El punto de espera junto al puesto queda desplazado a un ramal lateral para que no se solape con la silla ni bloquee el pasillo; al trabajar se sientan en ella.
- Las notificaciones temporales aparecen debajo del selector para conservar libre la zona de selección y evitar que ambas capas se tapen.
- Smoke tests: bienvenida y UI; recorridos de los tres agentes a cafetería y lounge y regreso al punto lateral; inicio y fin de trabajo con comprobación de postura y separación de la silla.
- Compilación siguiente: `release/Pixel Agents - Clipper Phase 8.3.exe`.

### Fase 9.0 · Centro de agentes y operaciones

- El selector de retratos sigue en el área central del encabezado de la oficina; la ficha contextual del personaje incluye su estado y última tarea y enlaza con el Centro de agentes.
- El Centro reúne conversaciones persistentes por agente, sesiones recuperables, Kanban, consola derivada de eventos, analítica basada en registros reales y perfiles locales.
- El historial antiguo se migra al nuevo formato de sesiones. Se quitó el borrado automático de conversaciones que ocurría al abrir la aplicación.
- El panel central se puede mover/redimensionar y recuerda su rectángulo. La zona temporal de notificaciones conserva prioridad visual sobre el panel.
- La pose sentada se ajustó para reducir el cruce entre el torso, las piernas y el asiento.
- Alcance y límites: las métricas y perfiles se basan en datos locales; no hay proveedor/modelo alternativo, costes, adjuntos, micrófono ni marketplace externo conectados. Se documenta en [agent-center-operations.md](agent-center-operations.md).
- Validación de 9.0: sintaxis Python, importación del proyecto y arranque headless. La captura de escritorio inicialmente apareció negra; al traer la ventana de Godot al frente se pudo ver la interfaz.
- El Centro queda documentado en [agent-center-operations.md](agent-center-operations.md), incluidos sus límites de proveedor, adjuntos y ventanas todavía no integradas.

### Fase 9.1–9.3 · navegación, ventanas y legibilidad de agentes

- El menú superior permite saltar directamente a Oficina 3D, Centro de agentes, Operaciones, Kanban, Eventos, Analítica y Agentes disponibles.
- Escape cierra los ajustes, el Centro, el roster o la tarjeta contextual según la capa visible. Los clics dentro de esos paneles ya no llegan al selector 3D ni alteran el agente por debajo.
- Centro, Equipo y Ajustes comparten marco movible/redimensionable y guardan su geometría; el menú superior abre directamente la sección solicitada.
- El smoke test de UI confirma navegación directa al Kanban, cierre del Centro, protección de clics y movimiento/redimensionado del marco. El smoke test de navegación termina con `NAVIGATION_SMOKE_OK`, incluida la separación de sillas y compañeros.
- Se exportó `release/Pixel Agents - Clipper Phase 9.3.exe`; inspección visual confirmó etiquetas legibles y separadas para Zenith, Nexa y Milo en la oficina.
- El posicionamiento en pantalla de las etiquetas evita su solapamiento cuando los agentes se agrupan.
- Fase 9.4: la aplicación inicia en una ventana maximizada por defecto; Apariencia permite elegir ventana maximizada o normal y conserva la resolución anterior al usar pantalla completa real.
- Releases: 9.3, 9.2 y 9.1 son las tres versiones recientes. 9.0 y 7.0 siguen en la carpeta porque las aplicaciones están abiertas y Windows bloquea sus ejecutables.

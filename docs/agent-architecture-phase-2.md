# Fase 2 · Arquitectura común de agentes

## Objetivo

Definir una base compartida para que Clipper sea el primer agente configurable sin crear un subsistema exclusivo ni sustituir el flujo audiovisual existente. La oficina conserva sus agentes, API local, chats, tareas e interfaz; las siguientes fases añadirán capacidades mediante contratos aditivos.

## Auditoría de integración

| Área | Implementación actual | Decisión de integración |
| --- | --- | --- |
| Identidad y especialidad | `AGENTS` en `office.py`; apariencia y perfiles de equipo en Godot | Separar la definición técnica del agente de su identidad visible y de las preferencias del usuario. Mantener IDs estables como `presenter`. |
| Preferencias | No hay configuración personal persistente para Clipper | Añadir un almacén común de perfiles por agente bajo el directorio local de datos de la aplicación. |
| Chat | Historial local independiente por agente, limitado a 24 mensajes | Reutilizarlo como conversación reciente; no tratarlo como memoria estructurada ni modificar su contrato en esta fase. |
| Memoria de trabajo | `task_history.json`, hasta 500 tareas con eventos, resultados, archivos y errores | Reutilizarlo como historial episódico verificable. Añadir contexto de configuración a nuevas tareas cuando se implemente la Fase 3. |
| Herramientas | Rutas HTTP dedicadas para Clipper, Scout y Publisher | Mantener cada herramienta explícita y local. Los agentes podrán declarar referencias a herramientas, sin convertir el chat en ejecución arbitraria de comandos. |
| Actividad | Estado global y actividad por agente en `/api/status` | Mantener los estados actuales; los trabajos futuros seguirán usando el mismo contrato de tarea y progreso. |
| Archivos | Entradas autorizadas y salidas locales; el backend comprueba nombre, extensión, tamaño y directorio | Mantener la validación en el backend. Configuración, memoria y automatizaciones no guardan medios dentro de los JSON. |
| Procesamiento audiovisual | `/api/clipper/process` y `run_clipper_task()` generan clips verticales, subtítulos, manifiesto y previsualizaciones | Conservar este motor. Una futura capa de perfil resolverá preferencias y las pasará como opciones compatibles; las opciones nuevas solo se habilitarán cuando tengan implementación real. |

## Modelo común

Una definición describe qué es capaz de hacer un agente; un perfil de usuario describe cómo debe trabajar para una tarea o destino. No se mezclan las preferencias del usuario con el prompt de personalidad ni con la disponibilidad de herramientas.

```text
AgentDefinition (catálogo de producto, estable)
  id, capabilities, default_persona, tool_ids, settings_schema

AgentProfile (datos locales del usuario, versionados)
  id, agent_id, name, platform/template_id, settings, style_reference_ids

AgentRuntimeContext (construido para cada trabajo, inmutable)
  task_id, agent_id, profile_id, settings_snapshot, autonomy_mode,
  granted_permissions, requested_tools

AgentTask (historial operativo existente, extensión aditiva)
  id, agent_id, task, state, timestamps, result, files, errors, messages,
  profile_id?, settings_snapshot?, autonomy_mode?
```

### Contrato de definición

- `id`: identificador técnico estable; no se deriva del nombre visible.
- `identity`: nombre, rol y referencia al avatar/apariencia.
- `personality`: instrucciones del agente separadas de la lógica y de sus preferencias.
- `capabilities`: capacidades declaradas con estado `available`, `partial` o `planned`.
- `settings_schema`: esquema versionado para validar las preferencias específicas del agente.
- `tool_ids`: lista permitida de herramientas registradas; cada herramienta conserva su propia validación.
- `skills`: habilidades con clave estable, estado y criterio de desbloqueo verificable.

### Contrato de perfil

```json
{
  "schema_version": 1,
  "id": "youtube_shorts",
  "agent_id": "presenter",
  "name": "YouTube Shorts",
  "template_id": "youtube_shorts",
  "is_default": false,
  "settings": {},
  "style_reference_ids": [],
  "created_at": "ISO-8601 UTC",
  "updated_at": "ISO-8601 UTC"
}
```

Los perfiles personalizados se guardan como perfiles normales con `template_id: null`; las plantillas iniciales se pueden copiar y editar. El valor predeterminado es un único `profile_id` por agente. Las preferencias generales del agente viven en un perfil dedicado, sin imponer una plataforma.

### Preferencias y compatibilidad

Los ajustes específicos de Clipper se validan contra `settings_schema` y usan unidades/códigos estables. El perfil puede describir formato, duración, resolución, idiomas, subtítulos, estilo, tamaño, posición, ritmo, música y contenedor. Cada opción incluye una capacidad soportada por la implementación actual; la interfaz no deberá presentar como ejecutable una opción `planned`.

Estado de partida observado en Clipper: solo salida 9:16 a 1080×1920, 15/20/30 segundos, 1–3 clips, subtítulos en español o inglés y estilos estáticos. El manifiesto registra los parámetros de la ejecución. Las plantillas TikTok, Shorts y Reels pueden compartir temporalmente 9:16; no se declararán diferencias visuales hasta implementarlas.

## Memoria, historial y aprendizaje

La memoria se divide para que «recordar» no signifique inventar un entrenamiento:

1. **Preferencias explícitas:** perfiles y ajustes guardados por el usuario, con fecha y origen.
2. **Episodios verificables:** tareas existentes, estados, eventos y archivos resultantes.
3. **Conversación reciente:** chat actual con su límite vigente; sirve de contexto conversacional, no de fuente de preferencias confirmadas.
4. **Referencias de estilo:** en una fase posterior, metadatos locales y análisis observables ligados a vídeos de referencia; no almacenar pesos ni afirmar entrenamiento de modelos.

Una recomendación del agente no se convierte en preferencia hasta que el usuario la guarde. Los cambios de perfil y decisiones relevantes se pueden asociar a tareas futuras por medio de una instantánea de configuración; el historial conserva la configuración aplicada aunque el perfil cambie después.

La experiencia y las habilidades futuras se derivarán de eventos reales (por ejemplo, tareas completadas o una habilidad validada), no de puntos arbitrarios por mensajes. El sistema no modifica automáticamente la personalidad ni las preferencias.

## Herramientas y permisos

Cada herramienta declara `tool_id`, agente permitido, parámetros validados, límites de recursos, efectos secundarios y si requiere aprobación. El chat produce una intención estructurada que un enrutador compara con esta lista; nunca ejecuta shell, Python libre ni una URL arbitraria.

Modos comunes:

- `supervised`: valor predeterminado; procesa archivos locales y deja el resultado para revisión.
- `autonomous`: solo tareas locales que el usuario haya permitido, acotadas a carpetas y perfiles elegidos.
- `advanced`: reservado para futuras integraciones externas; no activa publicación en esta fase.

La aprobación no se hereda entre modos ni se interpreta como publicación realizada. Herramientas con efectos externos deberán pedir autorización por operación y usar APIs oficiales.

## Automatizaciones y ejecución

Una automatización futura es una definición local, no un proceso separado:

```text
id, agent_id, name, source_directory, destination_directory,
profile_id, schedule, conditions, enabled, autonomy_mode,
created_at, updated_at, last_run_at, next_run_at
```

Mientras la aplicación esté abierta, un planificador local detecta vencimientos y crea tareas normales con clave de idempotencia. No duplica archivos si una entrada ya tiene una finalización registrada para la misma regla y revisión. Pausar/desactivar impide nuevas tareas, pero no cancela silenciosamente un trabajo en curso. No se crea una tarea del sistema operativo ni se ejecuta con la app cerrada.

## Persistencia local

- La API Python es la autoridad de escritura para perfiles, permisos, referencias indexadas y automatizaciones. Godot consume contratos HTTP; así no hay dos formatos de persistencia para el mismo dato.
- Guardar junto a los datos locales de la aplicación, separados del código empaquetado. Usar JSON versionado y escritura atómica como en `chat_history.json` y `task_history.json`.
- Mantener registros comunes versionados y keyed por `agent_id` en el directorio local de datos: `agent_settings.json` para preferencias y `agent_progress.json` para progresión. Chats, tareas y automatizaciones conservan sus registros propios. Separarlos en carpetas por agente requerirá una migración explícita, no una copia paralela.
- Las plantillas del producto permanecen de solo lectura en recursos versionados. El usuario guarda copias editables en su almacenamiento local.
- Los medios de entrada, referencias y resultados permanecen en carpetas locales de proyecto; los manifiestos apuntan a archivos existentes y no incrustan vídeo.
- Migrar por `schema_version`; una versión no reconocida se conserva y devuelve un error legible en vez de sobrescribirse.

## API propuesta para la siguiente fase

Rutas nuevas, sin cambiar las actuales:

- `GET /api/agents/{agent_id}/profile` y `PUT .../profile` — identidad visible/configuración general permitida.
- `GET /api/agents/{agent_id}/work-profiles` — lista de plantillas y perfiles del usuario.
- `POST /api/agents/{agent_id}/work-profiles` — crear o duplicar perfil validado.
- `PUT` y `DELETE /api/agents/{agent_id}/work-profiles/{profile_id}` — editar y eliminar, protegiendo la última plantilla y la referencia predeterminada.
- `POST /api/agents/{agent_id}/default-profile` — fijar perfil predeterminado.
- `GET /api/agents/{agent_id}/capabilities` — opciones realmente disponibles y límites.
- `GET /api/agents/{agent_id}/memory` — preferencias e historial resumido con paginación; borrar memoria explícita tendrá endpoint separado y confirmación.

Las rutas actuales `/api/clipper/process`, `/api/tasks`, `/api/status`, `/api/agents` y las rutas del chat siguen funcionando. La futura petición de Clipper podrá añadir `profile_id`; el servidor resolverá el perfil, validará su configuración, comprobará capacidades y guardará `settings_snapshot` en la tarea antes de llamar al motor actual.

## Secuencia de integración

1. **Fase 3 · Ficha y configuración:** crear el repositorio común de perfil, el contrato de capacidades y una ficha de agente que use el estado real. Persistir configuración global de Clipper sin habilitar opciones no soportadas.
2. **Fase 4 · Perfiles:** añadir plantillas TikTok/Shorts/Reels, copia, edición, perfiles propios y predeterminado; pasar la instantánea compatible al proceso actual.
3. **Fase 5 · Referencias:** permitir vídeos locales de referencia, análisis medible y guardar descriptores/indicaciones con procedencia.
4. **Fase 6 · Chat:** convertir peticiones en intenciones y llamadas a herramientas permitidas; responder con IDs, estado y archivos de tareas reales.
5. **Fase 7 · Automatizaciones:** añadir planificador local, límites, idempotencia y permisos por carpeta.
6. **Fase 8 · Progresión:** derivar experiencia y habilidades de eventos verificables.
7. **Fase 9 · Regresión:** cubrir perfiles, migraciones, permisos, tareas, salida del motor y el resto de la oficina.

## Fase 3 · Ficha y configuración (completada)

- La API común `GET/POST /api/agents/{agent_id}/profile` devuelve identidad, personalidad, capacidades, actividad, tareas e indicadores; Clipper tiene preferencias tipadas y persistentes.
- Los ajustes de Clipper se guardan en `agent_settings.json` y se aplican antes de iniciar cada trabajo. Una versión o archivo inválido se conserva sin sobrescribir y el servidor rechaza la escritura hasta resolverlo.
- La ficha incluye personalidad, habilidades disponibles, historial resumido y acceso funcional a configuración, historial y chat. La experiencia se concede solo al completar un trabajo de edición: 20 XP por trabajo y 100 XP por nivel; no bloquea capacidades.
- El motor conserva Whisper, Ollama, selección por voz, FFmpeg, SRT/ASS y previsualizaciones. La ficha muestra estado, personalidad, habilidades, historial y XP; la configuración persistente modifica formato de imagen/resolución/subtítulos, estilo y ritmo de selección de momentos, música de fondo local/volumen y contenedor MP4/MOV/MKV.
- El estilo y ritmo alteran la puntuación/ubicación de los momentos seleccionados. La música se copia a `inputs/authorized_music` y se mezcla con el audio original. El manifiesto registra la configuración y pista usadas.
- Perfiles de trabajo, referencias, chat con herramientas y automatizaciones pertenecen a sus fases posteriores y no se presentan como ya disponibles.
- Se exportó `release/Pixel Agents - Clipper Phase 3.exe`; el ejecutable arrancó en headless con código 0.
- Verificación: sintaxis Python; tres pruebas existentes de lógica Clipper; smoke UI/navegación; API local guardado/recarga/rechazo de formato inválido; transcripción sintética real con Faster-Whisper, exportaciones MP4/MOV/MKV y traducción al español con Ollama.

## Fase 4 · Perfiles de trabajo (completada)

- API local persistente con plantillas editables TikTok, YouTube Shorts e Instagram Reels; crear, duplicar, guardar, elegir perfil predeterminado y eliminar perfiles personalizados (máximo 20).
- El proceso valida el ID elegido y aplica su instantánea de ajustes antes de iniciar el motor de Clipper; el manifiesto conserva el perfil usado.
- La ficha permite cambiar de perfil y editar sus preferencias; las previsualizaciones de Clipper solo aparecen al seleccionar Clipper y reconocen MP4/MOV/MKV.
- La prueba UI también comprueba que las previsualizaciones desaparecen con Scout/Publisher, reaparecen con Clipper y que la ficha reconoce MKV; la barra de progreso solo aparece al seleccionar a Clipper.
- Verificación: seis pruebas unitarias de lógica y perfiles; API CRUD con persistencia/recarga, protección de plantillas y rechazo de datos inválidos; integración del ID/ajustes elegido con `run_clipper_task`; smoke UI/navegación y arranque del ejecutable.
- Ejecutable listo: `release/Pixel Agents - Clipper Phase 4.exe` (headless, código de salida 0).

## Fase 5 · Referencias y aprendizaje de estilo (completada en su alcance local)

- El usuario puede importar vídeos locales de hasta 1 GB/10 minutos, guardar instrucciones y análisis, editar sus notas y asociar un estilo guardado a varios perfiles de trabajo.
- FFprobe/FFmpeg miden duración, formato, resolución/FPS, cambios de plano, silencios y audio; Faster-Whisper estima idioma y densidad de voz. Ollama puede resumir estructura narrativa solo desde la transcripción, dejando explícito que es una inferencia textual.
- El selector «Según referencia» aplica al proceso de selección el ritmo sugerido por las métricas. ID, instrucciones y análisis se registran en el manifiesto. El contenido sigue siendo local; no hay entrenamiento de modelos.
- No se infieren OCR/tipografía, clase de transición, zoom, efectos ni género musical. Esos rasgos se conservan como instrucciones aportadas por el usuario y aparecen marcados como no analizados.
- Verificación: análisis real de una referencia sintética con Faster-Whisper/Ollama; API de guardado/edición y protección de referencias vinculadas; prueba de perfil con ritmo de referencia en el flujo real; ocho pruebas unitarias y smoke de interfaz.
- Ejecutable de esta fase: `release/Pixel Agents - Clipper Phase 5.exe`.

## Fase 6 · Chat conectado a herramientas (implementada y verificada)

- El chat de Clipper reconoce comandos locales de creación de clips y consultas del historial de trabajos finalizados hoy.
- Las tareas usan el perfil mencionado o el perfil predeterminado, aceptan cambios explícitos como subtítulos grandes o desactivados y ejecutan `run_clipper_task`, el motor existente.
- Solo lee archivos de `inputs/authorized_videos`; si hay varios y el mensaje no identifica uno, pide el nombre. La salida sigue siendo local y revisable.
- El límite real del motor es de 1–3 clips por tarea; solicitudes mayores se explican sin truncar la petición ni iniciar un trabajo distinto.
- Las solicitudes que no coinciden con estas acciones siguen usando el chat local existente de Ollama. El enrutamiento de herramientas de esta primera versión es determinista y no ejecuta acciones arbitrarias generadas por el modelo.
- Verificado con 10 pruebas unitarias, incluida la selección de perfil, los ajustes explícitos, el rechazo de más de 3 clips y el enrutamiento al ejecutor existente.
- Verificación real con el chat local: procesó un vídeo de 568 s con el perfil Instagram Reels y devolvió 1 clip MP4 de 30 s, subtítulos SRT/ASS y previsualización JPG. El manifiesto confirma 9:16, 1080p y tamaño de subtítulo grande; la tarea aparece completada en historial y el chat recibió los archivos.
- La barra de progreso solo aparece mientras una tarea de Clipper está activa y Milo está seleccionado. Automatizaciones, modo autónomo y procesamiento por lotes quedan para fases posteriores.
- Se corrigió un bloqueo por adquirir el estimador de duración dentro de `state_lock`. La compilación de fase 6 usa el puerto local 8771 para no reutilizar servidores antiguos que pudieran seguir activos.

## Límites y criterios de aceptación de Fase 2

- Fase 2 deja definido un modelo común para todos los agentes y señala qué datos existentes se reutilizan.
- El motor de Clipper y las rutas operativas actuales no se sustituyen.
- Persistencia, tareas, chat, permisos, memoria, habilidades y automatizaciones comparten contratos; Clipper solo añade configuración específica tipada.
- La siguiente fase puede implementar el repositorio y la ficha sin rediseñar el modelo.
- No se habilitan publicación automática, nube, pagos, ejecución arbitraria ni capacidades audiovisuales que aún no existen.

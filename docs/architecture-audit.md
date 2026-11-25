# Auditoría de arquitectura · 25 de noviembre de 2026

## Alcance y método

Auditoría de solo lectura del árbol de trabajo, escenas y scripts Godot, backends Python, configuración de exportación, dependencias instaladas, endpoints locales y registros existentes. Se validó también el arranque headless y una tarea real contra Ollama. No se instalaron dependencias ni se modificaron los archivos de aplicación durante esta auditoría.

El árbol ya tenía cambios locales sin commit antes de empezar: `.gitignore`, `godot_office/README.md`, `godot_office/backend/office.py`, `godot_office/main.gd` y `office.py`. Se conservaron. Los dos backends tenían el mismo SHA-256 al comenzar.

## Estructura existente

- `godot_office/Main.tscn`: una escena raíz, que delega casi toda la construcción en `main.gd`.
- `godot_office/main.gd`: construye por código la oficina 3D, seis avatares procedurales, puestos, rutas, movimiento ambiental, HUD, asignación de tareas, chat, roster y animación según el estado de la API.
- `godot_office/backend/office.py` y `office.py`: copias idénticas del backend Python. El script de construcción copia la versión de la raíz a `godot_office/backend/office.py` antes de exportar.
- `index.html`: interfaz web anterior, conservada como sistema de respaldo.
- `Construir Pixel Agents.ps1`: exporta una aplicación Windows autocontenida con Godot 4.7.2; Python y Ollama continúan siendo dependencias externas.
- `release/`, `outputs/`, `.godot/` y `.user/`: ejecutables, guiones, cachés, plantillas de exportación, configuración y datos de usuario locales. No se inspeccionaron ni alteraron datos ajenos a la auditoría.

La oficina es geometría y materiales creados por script: no hay modelos externos ni animaciones importadas que se puedan destruir. La escena conserva la identidad visual existente. Los seis perfiles iniciales siguen siendo Milo, Mika, Nia, Teo, Luz y Ada. El roster permite retirar/activar agentes y crear perfiles de texto, limitado a seis puestos.

## Backend, API y modelos

El backend usa exclusivamente la biblioteca estándar de Python. Por defecto sirve en `127.0.0.1:8765`; Godot configura `8766` para su instancia empaquetada. Ollama está en `127.0.0.1:11434`. El modelo está fijado en código a `qwen3:4b-instruct`.

Endpoints implementados en el código actual:

- `GET /api/status`, `/api/tasks`, `/api/agents`, `/api/sources`, `/api/code/files`
- `POST /api/agents`, `/api/chat`, `/api/code/propose`, `/api/code/apply`, `/api/research`, `/api/select`, `/api/run`

El flujo real de investigación descarga el RSS y el artículo de Bitcoin Optech, resume con Ollama, redacta y revisa el guion con Ollama, y guarda Markdown en `outputs/scripts/`. La descarga está limitada a una fuente codificada y comprueba el host del destino tras redirecciones. El flujo requiere Noticias y Presentador activos.

El chat por agente se guarda en `chat_history.json`; roster y perfiles personalizados, en `agents_roster.json`. La aplicación almacena los datos en el directorio local configurado para el backend. La tarea normal es global y secuencial, no un grafo de trabajos. La fase 1 añade registros duraderos para `/api/run` en `task_history.json`, consultables por `GET /api/tasks` y desde el historial plegable de Godot. Hoy se usan los estados «Trabajando», «Completado» y «Error»; faltan subtareas y transiciones de espera/aprobación. Ada lista archivos permitidos, prepara una propuesta y solo la aplica tras confirmación explícita, creando copia de seguridad. No ejecuta comandos.

La API escucha solo en loopback, pero no autentica clientes locales. No existen permisos por herramienta, aprobación general de operaciones, cola de publicación ni registro de auditoría de operaciones.

## Dependencias presentes y ausentes

Comprobado en este equipo:

- Godot `4.7.2.stable`, portable dentro de `godot_office/tools/`, con plantilla de exportación Windows instalada.
- Python `3.14.10`.
- Ollama `0.40.18`, servicio local activo, con `qwen3:4b-instruct` y `qwen3:4b` descargados.
- FFmpeg, Whisper/Faster-Whisper y traductor local: no se encontraron como comandos instalados.
- No hay dependencias Python de terceros declaradas o importadas en el backend.
- La salida «No se pudo leer el almacén de certificados raíz» aparece en un log antiguo de Godot. Se debe volver a evaluar en contexto; no impidió el arranque headless actual.

La RTX 3060 de 12 GB y 16 GB de RAM son especificaciones comunicadas por el usuario, no medidas durante esta auditoría.

## Resultados de validación

- AST de Python: los dos archivos de backend pasan el análisis de sintaxis.
- Godot 4.7.2: `--headless --editor --quit`, salida 0.
- Escena principal: `--headless --path godot_office --quit-after 3`, salida 0, sin errores en consola.
- Ollama: tarea local «Responde únicamente con la palabra OK.» aceptada por `/api/run` en una instancia temporal del código actual; terminó con estado `done` y respuesta `OK`.
- Fase 1: una tarea dejó un registro JSON con ID, agente, estado, fechas, resultado, archivos, errores y mensajes; el mismo registro reapareció tras reiniciar el backend de prueba.
- Fase 1: Godot arrancó la escena principal headless con el backend en `127.0.0.1:8766`, salida 0.
- La instancia ya abierta ejecuta `...AppData/Roaming/Godot/app_userdata/PIXEL AGENTS/backend/office.py` en `127.0.0.1:8765` y responde `/api/status` y `/api/sources`, pero da 404 en `/api/agents` y `/api/code/files`. La escena Godot actual apunta a `127.0.0.1:8766` y su arranque empaqueta otra instancia con `PIXEL_AGENTS_PORT=8766`; por tanto, la respuesta antigua de `8765` no demuestra que el servicio de Godot esté desfasado. La instancia antigua no se detuvo durante la auditoría.
- **Comprobación pendiente**: iniciar la aplicación Godot empaquetada y confirmar el estado del servicio en `8766` por separado. No se probó la UI interactiva durante la auditoría.

## Hallazgos y prioridades

1. **Sin Content Factory todavía**: no hay Scout, descubrimiento multiproveedor, Clipper, Publisher ni flujo automático entre especialidades.
2. **Investigación especializada y rígida**: el único conector de fuentes es Bitcoin Optech; no representa búsqueda general ni vídeo.
3. **Sin procesamiento audiovisual**: no hay FFmpeg, transcripción, segmentación, subtítulos, traducción ni exportación de clips.
4. **Coordinación parcial**: hay historial durable para tareas directas, pero no grafo de subtareas, reintentos ni estados de espera/aprobación.
5. **Sin preparación de publicación**: no hay cola, revisión humana ni integración con plataformas.
6. **Sin ventanas de aplicaciones**: no existe WebView ni Chromium integrado. La alternativa de menor riesgo es empezar con ventanas de herramienta propias de Godot y apertura externa de URLs; navegador embebido queda desacoplado.
7. **Perfiles incompletos**: los perfiles solo contienen ID, nombre, especialidad e instrucciones; faltan modelo, herramientas, permisos, memoria y puesto configurable.
8. **Configuración de modelo rígida**: el modelo está codificado como constante; Ollama ya permite probar el flujo, sin depender de APIs comerciales.

## Salvaguardas de continuidad

- Mantener sin sustitución `Main.tscn`, la oficina procedural, los flujos Bitcoin existentes, chat, historial, roster y propuesta revisable de Ada.
- Hacer cambios incrementales sobre el backend actual y verificar que el paquete copia exactamente la versión auditada.
- Usar tareas con estados y resultados persistidos antes de animar el trabajo. El estado visual nunca será la fuente de verdad.
- Mantener acceso de red por conectores explícitos; descargas/publicación requieren acciones confirmables y registro.
- Conservar un modo local con material autorizado y metadatos verificables si faltan credenciales de plataforma.


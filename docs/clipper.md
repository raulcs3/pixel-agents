# Clipper · uso local

Clipper recibe vídeos locales que el usuario tiene derecho a procesar. No descarga el vídeo candidato que encuentra Scout.

## Preparación

1. Ejecuta `scripts/install-media-tools.ps1` si todavía no están instaladas las dependencias locales. El script instala FFmpeg con verificación SHA-256 y crea un entorno Python aislado con Faster-Whisper. PyAV está fijado a 18.1.1 por compatibilidad con la versión publicada de Faster-Whisper.
2. Coloca archivos propios o autorizados (`mp4`, `mov`, `mkv`, `webm`, `avi`, `m4v`) en `inputs/authorized_videos`.
3. Abre la versión actual de Pixel Agents desde `release`. Necesita Python y Ollama con `qwen3:4b-instruct`; el modelo Whisper pequeño ya está cacheado en este proyecto.

## Uso

Selecciona a Milo · Clipper y pulsa **Configurar y crear clips** en Producción (o **Configurar clips** en las acciones del agente). Elige la cantidad de clips (1–3), su duración (15, 20 o 30 segundos) y los idiomas de subtítulos. La cantidad seleccionada es exacta: cada clip debe caber completo y tener voz detectada. Por ejemplo, tres clips de 30 segundos necesitan un vídeo de al menos 90 segundos. Un vídeo externo se copia a `inputs/authorized_videos`; si ya está ahí, se procesa sin duplicarlo.

La ficha de Clipper en **Perfil** muestra su personalidad, habilidades operativas, trabajos completados y experiencia. Desde ella puedes abrir la configuración, el historial de tareas o el chat. Cada trabajo de edición completado suma 20 XP; 100 XP suben un nivel. Los fallos no conceden XP y ninguna habilidad básica se bloquea por nivel.

En la configuración puedes guardar formato (9:16, 16:9 o 1:1), resolución (720p o 1080p), número y duración de clips, idiomas, subtítulos encendidos/apagados, estilo (clásico, negrita o recuadro), tamaño, posición, estilo/ritmo de selección, pista de música local y su volumen, contenedor (MP4/MOV/MKV) y carpeta de salida. Las preferencias se guardan localmente y se aplican a cada trabajo. La música se copia a `inputs/authorized_music` y se mezcla con el audio original.

Cada ejecución crea una carpeta única en `outputs/projects/<vídeo>/<fecha>/<id>/`, por lo que las pruebas posteriores no sustituyen resultados anteriores. Se crean el vídeo y subtítulos por clip e idioma, además de la transcripción JSON, las portadas y el manifiesto. Al terminar, Perfil muestra tarjetas compactas con **Abrir clip**; Producción habilita **Abrir última carpeta de clips**. Si la tarea falla tras crear archivos, esa misma acción permite revisar la carpeta parcial. El manifiesto informa el encoder utilizado. FFmpeg prueba NVIDIA NVENC y recurre a x264 si no está disponible.

En la instalación actual del usuario, el código y las herramientas están en `F:\AI OFFICE`; las carpetas `inputs/authorized_videos` y `outputs/projects` de esa copia enlazan con E: para mantener allí los vídeos y resultados grandes. En otras instalaciones, esas carpetas pueden residir junto al proyecto.

## Alcance comprobado y límites

El procesamiento admite vídeos de hasta 30 minutos y 1,5 GB. La selección de momentos sigue siendo heurística por densidad de voz; el estilo/ritmo ajustan su puntuación y preferencia temporal, no crean transiciones ni cortes multicámara. El encuadre es un recorte central al formato elegido, sin seguimiento de caras. Los subtítulos son estáticos y solo se admiten `es` y `en`; la traducción depende de Ollama. Publisher no descarga contenido y la publicación en redes no está conectada. Revisa transcripción, traducción, licencia y derechos antes de usar o publicar los archivos.

## Estado de evolución · Fase 3 completada

- Preferencias persistentes versionadas en el almacenamiento local de la aplicación, servidas por `/api/agents/presenter/profile` y leídas antes de procesar.
- La API valida los valores y conserva el archivo si detecta una versión o contenido incompatible.
- La configuración anterior de Clipper se mantiene: transcripción Faster-Whisper, traducción opcional con Ollama, H.264, mezcla de audio opcional, manifiesto y previsualizaciones. Los contenedores MP4/MOV/MKV se verificaron con exportación sintética.
- Las referencias audiovisuales y las funciones del chat pendientes de herramienta pertenecen a fases siguientes; perfiles, referencias de estilo, chat de Clipper y automatizaciones locales se han ido incorporando desde entonces.
- Verificado: compilación sintáctica Python, pruebas existentes de lógica y smoke de Godot, API local de preferencias/validación, transcripción Faster-Whisper de muestra, exportaciones MP4/MOV/MKV, subtítulos ASS quemados y traducción de muestra al español con Ollama.

## Estado de evolución · Fase 4 completada

- Incluye TikTok, YouTube Shorts e Instagram Reels, además de perfiles personalizados persistentes con edición, duplicado, perfil predeterminado y eliminación.
- Los ajustes del perfil elegido se envían al motor existente y se registran en el manifiesto de cada trabajo.
- Las previsualizaciones y el progreso de Clipper se ocultan al seleccionar otro agente; la biblioteca resuelve también clips MOV y MKV.
- Las preferencias de cada perfil se guardan en `clipper_profiles.json`. La selección predeterminada se carga al abrir la configuración; los cambios se persisten antes de ejecutar un trabajo.
- Ejecutable actualizado: `release/Pixel Agents - Clipper Phase 4.exe`.
- Verificado con seis pruebas unitarias, CRUD y persistencia de perfiles, enrutamiento de ajustes al motor, smoke UI de cambio entre Clipper/Scout/Publisher y de contenedores, además de arranque del ejecutable.

## Estado de evolución · Fase 5 completada

- Guarda vídeos de referencia e instrucciones en `inputs/authorized_references`; los análisis y notas se conservan en `clipper_references.json`.
- El analizador mide resolución, FPS, cortes, pausas y voz; Faster-Whisper obtiene idioma/transcripción y Ollama puede resumir la estructura narrativa basándose solo en esa transcripción.
- Puedes asociar un estilo a más de un perfil. «Según referencia» aplica al selector de momentos el ritmo recomendado por los datos; la configuración y la procedencia quedan en el manifiesto del trabajo.
- No se analizan automáticamente tipografía, tipo de transición, zoom/encuadre, efectos ni género musical. El análisis los señala como no detectados y permite guardarlos en tus instrucciones. No se entrena ningún modelo.
- Ejecutable: `release/Pixel Agents - Clipper Phase 5.exe`. Verificación: ocho pruebas unitarias, smoke UI/navegación, análisis real de muestra y API/proceso de referencia.

## Estado de evolución · Fase 6 verificada

- El chat de Clipper ejecuta solicitudes reconocidas mediante el procesador existente: usa el perfil mencionado o el predeterminado, aplica cambios explícitos de subtítulos y crea un registro normal de tarea.
- Puede consultar los trabajos de Clipper terminados durante el día. Las solicitudes de creación usan vídeos exclusivamente de `inputs/authorized_videos`; si no se identifica un único archivo, el chat pide que se elija por nombre.
- El motor admite hasta 3 clips por trabajo; una petición superior recibe el límite real. Los resultados siguen en local y pendientes de revisión humana.
- Las peticiones que no son comandos de herramienta siguen usando el chat local de Ollama. El enrutador de tareas usa reglas deterministas y no ejecuta herramientas arbitrarias propuestas por el modelo.
- Verificado con 10 pruebas unitarias y un procesamiento local real desde el chat: 1 clip MP4 de 30 s para Instagram Reels, subtítulos SRT/ASS y JPG de previsualización. El manifiesto confirma formato vertical 9:16, 1080p y subtítulos grandes.
- La barra de progreso se muestra solo mientras Milo está procesando y Clipper está seleccionado. Al seleccionar Scout o Publisher se oculta junto con el panel de Clipper para no mezclar sus resultados.
- La compilación usa el puerto local 8771 para evitar enlazarse a un servidor antiguo en 8768/8769. El backend calcula la estimación fuera del candado de estado para evitar bloqueos.

Publisher y la publicación a redes no están implementados. El resultado se entrega para revisión local; el ejecutable no publica automáticamente.

## Dependencias y referencias

- [FFmpeg: descargas para Windows](https://ffmpeg.org/download.html)
- [Faster-Whisper](https://github.com/SYSTRAN/faster-whisper)
- [PyAV 18.1.1](https://pypi.org/project/av/18.1.1/)
- [Guía de instalación en `scripts/install-media-tools.ps1`](../scripts/install-media-tools.ps1)
# Fase 7 · Automatizaciones locales

Clipper puede vigilar una carpeta local con periodicidad de 15 minutos, 1 hora, 6 horas o 24 horas mientras Pixel Agents permanezca abierto. Las reglas guardan carpeta de origen y destino, perfil, cantidad de clips (1–3), tiempo mínimo de estabilidad del archivo (0–120 minutos) y permiso de ejecución.

El modo supervisado es el predeterminado: los vídeos nuevos generan una tarea pendiente que se puede aprobar u omitir desde la ficha de Milo · Clipper. Al aprobar, se verifica que el archivo siga en la carpeta autorizada y no haya cambiado; después se ejecuta el motor de Clipper existente. El modo autónomo procesa un archivo nuevo por ciclo cuando el agente está disponible. Ningún modo publica en redes.

Las automatizaciones se guardan en `clipper_automations.json`. El primer guardado toma como ya conocidos los vídeos que existían en origen para evitar reprocesarlos. El escaneo se limita a archivos directamente dentro de la carpeta seleccionada, sin recorrer subcarpetas. La aplicación debe estar en marcha; al cerrarla no hay ejecuciones en segundo plano.

La interfaz permite crear, editar, pausar, reanudar y eliminar automatizaciones. Un perfil personalizado no se puede eliminar mientras lo use una regla activa.

## Fase 8 · Evolución y árbol de habilidades

Cada trabajo real completado suma 20 XP persistentes en `agent_progress.json`; los errores no suman. El nivel sube cada 100 XP. La ficha abre un árbol de hitos con estados calculados desde la experiencia guardada: editor local (inicio), dominio de perfiles (100 XP), curador de estilos (200 XP) y operador de automatizaciones (300 XP). El seguimiento de caras figura como próximo, sin presentarse como disponible.

Estos hitos reconocen práctica y no bloquean ninguna herramienta gratuita. Perfiles, referencias y automatizaciones se pueden usar desde el nivel 1.

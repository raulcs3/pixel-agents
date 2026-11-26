# Clipper · uso local

Clipper recibe vídeos locales que el usuario tiene derecho a procesar. No descarga el vídeo candidato que encuentra Scout.

## Preparación

1. Ejecuta `scripts/install-media-tools.ps1` si todavía no están instaladas las dependencias locales. El script instala FFmpeg con verificación SHA-256 y crea un entorno Python aislado con Faster-Whisper. PyAV está fijado a 18.1.1 por compatibilidad con la versión publicada de Faster-Whisper.
2. Coloca archivos propios o autorizados (`mp4`, `mov`, `mkv`, `webm`, `avi`, `m4v`) en `inputs/authorized_videos`.
3. Abre `release/Pixel Agents Content Factory Final.exe`. Necesita Python y Ollama con `qwen3:4b-instruct`; el modelo Whisper pequeño ya está cacheado en este proyecto.

## Uso

Selecciona a Milo · Clipper y pulsa **Configurar y crear clips** en Producción (o **Configurar clips** en las acciones del agente). La ventana guía en orden: seleccionar vídeo, elegir hasta 3 momentos distintos y su duración de 15, 20 o 30 segundos, y seleccionar subtítulos en español o inglés. **Generar clips** queda disponible cuando hay vídeo e idioma seleccionados. Un vídeo externo se copia a `inputs/authorized_videos`; si ya está en esa carpeta, se procesa sin crear un duplicado.

La salida se guarda automáticamente en `outputs/projects/<vídeo>/<fecha>/<id>/`; no se pide elegir carpeta en esta versión. Se crea un MP4 vertical y un SRT por momento e idioma, además de la transcripción JSON y el manifiesto. Al terminar, Producción muestra la ruta exacta y habilita **Abrir última carpeta de clips**. El manifiesto informa el encoder utilizado. FFmpeg prueba NVIDIA NVENC y recurre a x264 si no está disponible.

## Alcance comprobado y límites

El procesamiento admite vídeos de hasta 30 minutos y 1,5 GB. La selección de momentos es heurística por densidad de voz; el encuadre es un recorte central 9:16, sin seguimiento de caras. Los subtítulos son estáticos, no resaltan palabras. Solo se admiten `es` y `en`, y la traducción depende de Ollama. El selector de YouTube aún no está conectado. Revisa transcripción, traducción, licencia y derechos antes de usar o publicar los archivos.

Publisher y la publicación a redes no están implementados. El resultado se entrega para revisión local; el ejecutable no publica automáticamente.

## Dependencias y referencias

- [FFmpeg: descargas para Windows](https://ffmpeg.org/download.html)
- [Faster-Whisper](https://github.com/SYSTRAN/faster-whisper)
- [PyAV 18.1.1](https://pypi.org/project/av/18.1.1/)
- [Guía de instalación en `scripts/install-media-tools.ps1`](../scripts/install-media-tools.ps1)

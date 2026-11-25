# Clipper · uso local

Clipper recibe vídeos locales que el usuario tiene derecho a procesar. No descarga el vídeo candidato que encuentra Scout.

## Preparación

1. Ejecuta `scripts/install-media-tools.ps1` si todavía no están instaladas las dependencias locales. El script instala FFmpeg con verificación SHA-256 y crea un entorno Python aislado con Faster-Whisper. PyAV está fijado a 18.1.1 por compatibilidad con la versión publicada de Faster-Whisper.
2. Coloca archivos propios o autorizados (`mp4`, `mov`, `mkv`, `webm`, `avi`, `m4v`) en `inputs/authorized_videos`.
3. Abre `release/Pixel Agents Content Factory Final.exe`. Necesita Python y Ollama con `qwen3:4b-instruct`; el modelo Whisper pequeño ya está cacheado en este proyecto.

## Uso

En el panel Clipper, actualiza la lista de vídeos, elige uno, escribe `es,en` (o un idioma) y pulsa «Crear clips para revisar». El primer perfil usa a Luz/Presentador. La tarea y sus fases aparecen en el historial de la oficina.

Los resultados quedan en `outputs/projects/<vídeo>/<fecha>/<id>/`: MP4 vertical, SRT, transcripción JSON y manifiesto. El manifiesto informa el encoder utilizado. FFmpeg prueba NVIDIA NVENC y recurre a x264 si no está disponible.

## Alcance comprobado y límites

El flujo completo se ejecutó desde el `.exe` con el clip sintético `inputs/authorized_videos/pixel-agents-synthetic-test.mp4`, generando clips en español e inglés. El procesamiento admite vídeos de hasta 30 minutos y 1,5 GB. La selección del intervalo es heurística por densidad de voz; el encuadre es un recorte central 9:16, sin seguimiento de caras. Los subtítulos son estáticos, no resaltan palabras. Solo se admiten `es` y `en`, y la traducción depende de Ollama. Revisa transcripción, traducción, licencia y derechos antes de usar o publicar los archivos.

Publisher y la publicación a redes no están implementados. El resultado se entrega para revisión local; el ejecutable no publica automáticamente.

## Dependencias y referencias

- [FFmpeg: descargas para Windows](https://ffmpeg.org/download.html)
- [Faster-Whisper](https://github.com/SYSTRAN/faster-whisper)
- [PyAV 18.1.1](https://pypi.org/project/av/18.1.1/)
- [Guía de instalación en `scripts/install-media-tools.ps1`](../scripts/install-media-tools.ps1)

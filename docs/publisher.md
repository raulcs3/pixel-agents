# Publisher · borradores y aprobación humana

Publisher toma clips MP4 de `outputs/projects`, usa la transcripción local como contexto y pide a Ollama un título, una descripción y de 3 a 8 hashtags para YouTube Shorts o TikTok. Los borradores quedan en una cola JSON local bajo la carpeta de datos de la aplicación y reaparecen al reiniciarla.

## Revisión en la oficina

1. En el panel Publisher, actualiza la biblioteca y selecciona un clip de Clipper.
2. Elige `es` o `en` y pulsa el botón de la plataforma.
3. Revisa título, descripción, hashtags y la sugerencia de horario. La hora sugerida es una heurística inicial; no procede de métricas de audiencia.
4. Aprueba o rechaza el borrador. La tarea registra la decisión humana en el historial.

La aprobación solo autoriza el borrador para publicación manual: **no lo sube**. No hay tokens OAuth dentro del código ni publicación automática. La cola muestra expresamente esta limitación.

## APIs de plataformas

La cola local funciona sin credenciales para que se pueda probar la preparación y aprobación. La subida oficial requiere configuración OAuth del propietario, scopes autorizados y, en TikTok, acceso aprobado al producto Content Posting. Ninguna credencial o token se ha solicitado ni almacenado. Los conectores oficiales de subida, el registro de URL y la recogida de métricas quedan para la siguiente fase de integración, tras configurar las aplicaciones de desarrollador y probar la autorización en una cuenta controlada.

Prueba realizada desde el `.exe` final: Publisher generó un borrador con la transcripción del vídeo sintético de prueba. La tarea quedó en «Necesita aprobación»; el borrador siguió `pending_approval` y mantuvo ese estado después de reiniciar la aplicación de prueba. No se aprobó ni se publicó.

- [YouTube Data API: getting started](https://developers.google.com/youtube/data/getting-started)
- [YouTube `videos.insert`](https://developers.google.com/youtube/v3/docs/videos/insert)
- [TikTok Content Posting API: get started](https://developers.tiktok.com/docs/en/content-posting-api-get-started)
- [TikTok Direct Post](https://developers.tiktok.com/docs/en/content-posting-api-reference-direct-post)

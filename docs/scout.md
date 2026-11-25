# Scout · búsqueda inicial en catálogo abierto

## Fuente integrada

Scout consulta el Action API de Wikimedia Commons (`https://commons.wikimedia.org/w/api.php`) usando búsqueda de archivos con filtro `filetype:video` y `imageinfo` para obtener URL de ficha, URL original, tipo MIME, tamaño y metadatos de licencia. Commons documenta los módulos de búsqueda y `imageinfo`; su extensión CommonsMetadata expone campos como autor y condiciones de uso. Referencias: [API:Search](https://www.mediawiki.org/wiki/API:Search), [API:Imageinfo](https://www.mediawiki.org/wiki/API:Imageinfo), [CommonsMetadata](https://www.mediawiki.org/wiki/Extension:CommonsMetadata).

La consulta solo lee metadatos. No descarga el vídeo, no extrae streams de plataformas y no inspecciona contenido protegido mediante scraping. La ficha de cada archivo incluye licencia, condiciones de uso, autor, URL de la página fuente y, si está publicada por la API, duración.

## Candidatos y puntuación

`POST /api/scout/search` recibe `{"topic":"nature","limit":8}`. El límite aceptado es de 1 a 12. Devuelve candidatos con título, origen, URL, duración, momento, razón, puntuación y base de la puntuación.

La puntuación actual es una heurística de coincidencia de términos, duración en rango corto y licencia potencialmente apta para adaptación comercial. El bonus de licencia se limita a metadatos CC0, CC BY o dominio público y excluye CC-NC y CC-ND. `license_editable_hint` es solo una indicación tomada de los metadatos, no una verificación legal. El campo `score_basis` declara los criterios. No mide audio, retención, tendencias, expresiones faciales ni viralidad real. El momento queda pendiente de transcripción y análisis por Clipper; así no se inventa un timestamp a partir del título.

Cada búsqueda crea una tarea en el historial, atribuye la actividad al perfil existente de Nia (ID interno `news`) y conserva el resultado estructurado para transferencia entre fases. La aplicación Godot lo muestra en el panel de resultados y el historial. Aún no se han cambiado los nombres ni la apariencia de los personajes.

## Prueba manual

1. Ejecuta el proyecto Godot actualizado o exporta uno nuevo con `Construir Pixel Agents.ps1`.
2. En el panel derecho, abre «SCOUT · CATÁLOGO DE VÍDEOS ABIERTOS».
3. Escribe una temática en español o inglés y pulsa «Buscar vídeos con licencia abierta».
4. Comprueba URL, licencia, duración disponible, razón y puntuación; abre la página fuente para revisar sus condiciones.
5. Abre «HISTORIAL DE TAREAS» para ver que la búsqueda quedó como completada.

La API pública requiere conexión a Internet. Un error de red queda como tarea fallida con detalle en el historial. La búsqueda no depende de una clave comercial.


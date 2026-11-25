# Fase 2 · refinamiento, navegación y QA

## Auditoría previa

- Proyecto Godot 4.7.2; `Main.tscn` es una raíz `Node3D`; escena, geometría de oficina y HUD se generan desde `main.gd`.
- No hay `NavigationRegion3D`, `NavigationAgent3D`, cuerpos estáticos ni formas de colisión para el mobiliario. La selección sí usa un `Area3D`.
- Los desplazamientos recorren un grafo manual con tweenes; la geometría no valida las rutas y los agentes hacen paseos aleatorios repetidos aun estando disponibles.
- El estado global real llega por `/api/status`; `agent_activity` distingue al agente que trabaja. Se sincroniza la animación del agente global y se libera al terminar.
- Cada agente ya tiene historial de chat independiente en el backend y el HUD envía el ID seleccionado. La firma de render solo compara los mensajes; al cambiar entre dos chats vacíos no se invalida el saludo anterior (causa reproducida por inspección).
- Cada personaje tiene dos `Label3D` flotantes y cada puesto añade otra etiqueta de rol; los monitores muestran «EN ESPERA». La cámara es fija sin controles de zoom, enfoque ni recientesrado.
- La escena usa muebles procedurales y no carga una escena o recurso externo de navmesh. Para navmesh runtime se necesita incluir el suelo de forma explícita y recortar los obstáculos de la distribución actual.

## Plan por bloques

1. Corregir la sincronización de selección, título, destinatario y render de historial.
2. Sustituir el paseo periódico por estados disponibles/ocupados/descanso, y obtener estados del endpoint real por agente.
3. Añadir navegación Godot 3D sobre el suelo real y obstáculos basados en los muebles; evitar movimiento de tween a través de geometría y usar evitación de agentes. Verificar origen, destino, caminos y bloqueo.
4. Unificar etiquetas por configuración; quitar textos redundantes sobre escritorios; sustituir el texto de monitores por elementos visuales por especialidad.
5. Añadir controles de cámara discretos y aviso temporal de finalización/error con acceso al resultado.
6. Revisar pestañas y resultados reduciendo scroll innecesario donde no se oculten controles funcionales.
7. QA headless y API controlada; probar los diez recorridos de usuario hasta donde los servicios externos/entorno local lo permitan; exportar build nuevo y documentar límites.

## Criterios de seguridad de cambios

- No cambiar `Main.tscn`, los perfiles del backend ni los contratos API salvo que una prueba demuestre que hace falta.
- No ejecutar ni aprobar publicaciones; usar tareas innocuas de chat y confirmar estados por la API.
- No intentar instalar software ni modificar archivos fuera de `E:\AI OFFICE`.
- La inspección visual con Computer Use no está disponible actualmente: el puente devuelve `trusted Node process exited unexpectedly`. Se intentarán capturas headless si Godot permite renderizarlas en este entorno y se reportará cualquier límite de QA visual.

## Referencias técnicas

- [Godot 4.7 NavigationMesh](https://docs.godotengine.org/en/4.7/classes/class_navigationmesh.html)
- [Godot 4.7 NavigationRegion3D](https://docs.godotengine.org/en/4.7/classes/class_navigationregion3d.html)
- [Godot 4.7 NavigationObstacle3D](https://docs.godotengine.org/en/4.7/classes/class_navigationobstacle3d.html)

## Cierre y verificación · 25/11/2026

Los siete bloques de esta iteración están implementados:

1. **Selección y chat:** el render usa agente y mensajes como firma; cambiar entre historiales vacíos actualiza saludo, título y destinatario. La prueba UI ahora cubre este caso.
2. **Estados de actividad:** los agentes disponibles esperan en sus puestos; la animación de trabajo, finalización y error se sincroniza con `agent_activity` de `/api/status`. Se eliminaron los paseos aleatorios.
3. **Navegación física:** el navmesh se hornea desde colisiones estáticas del suelo, paredes y mobiliario; cada personaje usa `NavigationAgent3D`, con evitación activa durante el movimiento. Los agentes quietos no bloquean el paso. La prueba cubre ida y vuelta a cafetería y sala de descanso con seis agentes activos.
4. **Señalización:** cada personaje tiene una sola etiqueta superior de nombre/especialidad; las pantallas muestran gráficos por especialidad y cambian de luz según el estado real.
5. **Cámara y avisos:** controles de acercar/alejar, centrar y enfocar al seleccionado; los avisos de final/error duran unos segundos y abren el resultado correspondiente.
6. **Paneles:** Perfil, Producción y Avanzado separan los flujos; las listas de tareas, catálogo y resultado conservan desplazamiento cuando hace falta.
7. **QA y build:** pasan `navigation_smoke_test.gd` y `ui_smoke_test.gd`; Python compila sintácticamente; se exportó y arrancó en headless `release/Pixel Agents Phase 2.exe`.

Comprobaciones ejecutadas con Godot 4.7.2: navmesh de 80 polígonos; seis agentes; rutas a cafetería y a las dos paradas de descanso con regreso; movimiento físico a cafetería y vuelta al puesto; saludos y destinatario del chat; nueve categorías de ajustes; cuatro tamaños de ventana; acciones rápidas, modo inmersivo y guía inicial. El backend de prueba usó un directorio temporal y no llamó a Ollama ni procesó/publicó contenido.

La build también se abrió en una ventana de escritorio: se confirmó que cargan la oficina 3D, el perfil seleccionado, el estado conectado de la API, el panel lateral y el chat; la ventana queda abierta para la revisión del usuario. Las comprobaciones de anclas y límites pasaron en los cuatro tamaños configurados. Godot avisó que no pudo leer el almacén de certificados raíz del sistema; esto no impidió la carga de escena, las pruebas ni la exportación. Para exportar se usó en una carpeta temporal la única plantilla local disponible, Release; no se instalaron ni modificaron plantillas globales.

Para revisar: abre `E:\AI OFFICE\godot_office\project.godot` en Godot 4.7.2 o ejecuta `E:\AI OFFICE\release\Pixel Agents Phase 2.exe`. La compilación nueva conserva los ejecutables anteriores.

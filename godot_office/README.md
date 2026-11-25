# PIXEL AGENTS 3D · Prototipo integrado

Prototipo Godot separado del panel web actual. No sustituye ni modifica la lógica de `office.py` o `index.html`.

## Abrir

1. Abre `release/Pixel Agents.exe` (también lo abre `Abrir oficina 3D.bat`).
2. Ollama y Python deben estar instalados y Ollama debe tener descargado `qwen3:4b-instruct`.
3. El programa inicia el servidor local en segundo plano cuando no lo encuentra. No hace falta abrir el panel web ni el gestor de proyectos.

Para reconstruir el ejecutable, ejecuta `Construir Pixel Agents.ps1` desde la carpeta raíz del proyecto. La exportación incorpora la escena, el panel de control y el servidor Python dentro de un solo `Pixel Agents.exe`; este inicia el servidor oculto. Ollama y el intérprete Python siguen siendo dependencias locales. Los guiones se guardan en `release/outputs/scripts/`.

La escena contiene los cinco agentes de contenido y a Ada, el agente Programador local, con seis puestos, ventanales con skyline, cafetería y sala de descanso. Cada personaje tiene nombre y apariencia propios. Cuando la API indica `working`, el agente asignado se dirige a su puesto, se sienta y su monitor cambia de luz. Al terminar o producirse un error, se levanta y vuelve a pasear.

La etiqueta global y el estado del monitor proceden de `/api/status`. Los paseos y las pausas en cafetería/descanso son animación ambiental; no representan trabajo ni resultados simulados. Godot permite asignar tareas y consultar resultados; la barra inferior añade chat con el agente seleccionado y conserva el historial local en `chat_history.json`. El panel de tareas resume la actividad de los seis agentes. El gestor lateral permite crear agentes personalizados con nombre, especialidad e instrucciones, retirar agentes y eliminar perfiles personalizados después de retirarlos. Hay seis puestos; libera uno antes de crear o activar otro agente. El roster y las instrucciones se guardan localmente en agents_roster.json. No se puede retirar el último agente ni retirar agentes mientras la oficina procesa una tarea. El flujo de investigación requiere Noticias y Presentador activos; las propuestas de código requieren al Programador. El backend procesa una tarea a la vez, así que el estado no simula trabajo concurrente.

Al hacer clic en un personaje de Godot queda seleccionado. El panel web antiguo sigue disponible como herramienta de respaldo durante la transición, pero no forma parte del uso normal del ejecutable.

Godot incluye una mesa de producción para asignar tareas y crear guiones desde el boletín más reciente de Bitcoin Optech. En el flujo de investigación, Noticias extrae y resume el artículo, Presentador redacta y Noticias comprueba el borrador contra la fuente. El guion y las notas incluyen el enlace y la fecha de la fuente. Esta primera fuente requiere conexión a Internet; el análisis y la redacción se ejecutan en Ollama local. Revisa el guion antes de publicarlo.

Clic izquierdo selecciona un personaje. Clic derecho abre sus acciones: asignar una tarea, mandarlo a por café o a descansar. Si está trabajando, la pausa queda en cola hasta que termine la tarea.

El backend actual admite una tarea global simultánea. Por tanto, la escena anima como máximo un agente trabajando a la vez, igual que el servidor existente.

Ada puede leer un archivo de código elegido de la carpeta del proyecto y preparar una propuesta con Ollama. El original permanece intacto hasta que se revisa y confirma desde la interfaz. Al aplicar, el servidor guarda una copia de seguridad en `outputs/code-backups/`. El agente no ejecuta comandos, limita las rutas al proyecto y excluye builds, cachés, herramientas y datos generados. La carpeta del proyecto se detecta en los directorios superiores del ejecutable; si mueves el `.exe` fuera del proyecto, esta función no tendrá acceso hasta volver a colocarlo dentro.

## Archivos

- `project.godot`: configuración del proyecto.
- `Main.tscn`: escena de entrada.
- `main.gd`: diorama procedural, cinco personajes, rutas ambientales y lectura de la API local.
- `tools/`: ejecutable portable oficial de Godot usado para abrir el prototipo.

La versión inicial usa primitivas 3D creadas por código, sin paquetes ni recursos externos. El renderer Compatibility reduce los requisitos gráficos.

## Content Factory · build actual

Para probar la versión actual abre `release/Pixel Agents Content Factory Final.exe` desde la carpeta del proyecto. Por defecto, Godot activa Scout, Clipper y Publisher. Usa la búsqueda de Scout para consultar Commons; coloca vídeos propios/autorizados en `inputs/authorized_videos` y usa el panel Clipper. Publisher lee los MP4 de `outputs/projects`, redacta metadatos localmente y los deja en una cola persistente para aprobación humana. Aprobar un borrador no lo publica.

Ollama con `qwen3:4b-instruct`, Python, FFmpeg y el entorno Faster-Whisper local deben estar disponibles. Publisher aún no incluye subida OAuth; el Manager de una sola instrucción, el navegador y la orquestación automática Scout→Clipper→Publisher siguen en fases posteriores. Consulta [la guía Publisher](../docs/publisher.md), [la guía Clipper](../docs/clipper.md) y el [plan](../docs/implementation-plan.md).

## Interfaz rediseñada

El rediseño incorpora una ventana adaptable (mínimo 1120×700), cabecera de estado, paneles Perfil/Producción/Avanzado, acciones rápidas conectadas a Scout/Clipper/Publisher, modo inmersivo, ajustes para resolución y escala, y una guía inicial que se puede omitir. El catálogo de apariencias está separado de los perfiles de IA. Las funciones aún no implementadas aparecen deshabilitadas como «Próximamente»; por ejemplo, adjuntar archivos, cambiar idioma/modelo, temas de oficina y personalización de pago.

Para crear un ejecutable nuevo sin reemplazar los anteriores: `powershell -ExecutionPolicy Bypass -File "Construir Pixel Agents.ps1" -OutputPath "release/Pixel Agents UX Redesign.exe"`. La auditoría y validación están en [ui-ux-audit.md](../docs/ui-ux-audit.md) y el [plan de implementación](../docs/implementation-plan.md).

## Fase 2 · refinamiento y revisión

Abre `E:\AI OFFICE\godot_office\project.godot` con Godot 4.7.2 para revisar el proyecto fuente. El ejecutable exportado de esta iteración está en `E:\AI OFFICE\release\Pixel Agents Phase 2.exe`; se generó con un nombre nuevo y conserva los ejecutables anteriores.

Para probarlo, selecciona agentes y usa los controles de cámara de la cabecera; haz clic derecho en un personaje para enviarlo por café o a descansar y observa que vuelve por una ruta libre; cambia entre dos chats sin historial para verificar el saludo y destinatario; asigna una tarea local para ver el estado del puesto, el aviso de finalización y el resultado. Las tareas reales necesitan Python y Ollama con `qwen3:4b-instruct`; Scout necesita conexión a Commons. La prueba de navegación también se puede ejecutar sin servicios: `godot_office/tools/Godot_v4.7.2-stable_win64_console.exe --headless --path godot_office --script res://tests/navigation_smoke_test.gd`. La prueba UI usa `res://tests/ui_smoke_test.gd`. El estado de QA y los límites de inspección visual están en [el plan de refinamiento](../docs/phase-2-refinement-plan.md).

El botón superior abre el gestor existente y muestra `MI EQUIPO · 3/3`; el contador identifica el equipo inicial FREE de esta iteración. Los límites PRO/BUSINESS y la ventana modal descritos en la propuesta son trabajo de fases posteriores.

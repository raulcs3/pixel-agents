# PIXEL AGENTS 3D · Prototipo integrado

Prototipo Godot separado del panel web actual. No sustituye ni modifica la lógica de `office.py` o `index.html`.

## Abrir

1. Abre `release/Pixel Agents.exe` (también lo abre `Abrir oficina 3D.bat`).
2. Ollama y Python deben estar instalados y Ollama debe tener descargado `qwen3:4b-instruct`.
3. El programa inicia el servidor local en segundo plano cuando no lo encuentra. No hace falta abrir el panel web ni el gestor de proyectos.

Para reconstruir el ejecutable, ejecuta `Construir Pixel Agents.ps1` desde la carpeta raíz del proyecto. La exportación incorpora la escena, el panel de control y el servidor Python dentro de un solo `Pixel Agents.exe`; este inicia el servidor oculto. Ollama y el intérprete Python siguen siendo dependencias locales. Los guiones se guardan en `release/outputs/scripts/`.

La escena contiene los cinco agentes de contenido y a Ada, el agente Programador local, con seis puestos, ventanales con skyline, cafetería y sala de descanso. Cada personaje tiene nombre y apariencia propios. Cuando la API indica `working`, el agente asignado se dirige a su puesto, se sienta y su monitor cambia de luz. Al terminar o producirse un error, se levanta y vuelve a pasear.

La etiqueta global y el estado del monitor proceden de `/api/status`. Los paseos y las pausas en cafetería/descanso son animación ambiental; no representan trabajo ni resultados simulados. El panel web sigue asignando tareas y mostrando las respuestas de Ollama.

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

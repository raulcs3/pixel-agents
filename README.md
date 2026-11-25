# PIXEL AGENTS

Oficina virtual local para agentes de IA especializados en investigación y creación de contenido sobre criptomonedas.

## Estructura

- `godot_office/`: aplicación 3D en Godot, escena de oficina y su interfaz.
- `office.py`: servicio local que coordina los agentes y Ollama.
- `index.html`: interfaz web anterior, conservada durante la transición a Godot.
- `Construir Pixel Agents.ps1`: sincroniza el servicio y exporta la aplicación para Windows.
- `office.py`: también sirve la API local del agente Programador, que genera propuestas de cambios revisables.

## Datos locales

Las exportaciones, los guiones generados, las cachés y las herramientas de Godot no forman parte del repositorio. Los guiones creados se guardan en `outputs/scripts/`.

## Programador local

Ada usa Ollama para proponer un cambio en un único archivo de la lista. La propuesta se muestra antes de aplicarla; solo se escribe en el archivo original tras pulsar **Revisar y aplicar** y confirmar. Cada aplicación crea una copia en `outputs/code-backups/`. El agente no ejecuta comandos ni modifica archivos fuera del proyecto, y excluye cachés, builds y carpetas locales.

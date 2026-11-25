# Auditoría UI/UX · PIXEL AGENTS

## Estado observado antes del rediseño

- La aplicación abre `godot_office/Main.tscn`; el diorama y casi todo el HUD se construyen por código en `godot_office/main.gd`. No hace falta reemplazar escenas ni modelos.
- El viewport base está fijado en 1280×800 con `canvas_items`; el ajuste de aspecto no está declarado en `project.godot`, por lo que Godot usa el comportamiento predeterminado que añade bandas cuando la relación de aspecto no coincide. El HUD también contiene dimensiones y anclas que asumen esa superficie.
- El encabezado actual es una tarjeta fija de 270 px. El panel derecho ocupa 350–410 px y apila perfil, roster de actividad, historial, programación, Scout, Clipper, Publisher y resultados en un único `ScrollContainer`.
- El chat inferior es funcional y conserva la conversación por agente, pero solo presenta historial, campo de texto y botón Enviar; no hay fila de acciones guiadas ni adjuntos.
- El gestor de agentes existente permite activar/desactivar perfiles y crear perfiles locales. Seis puestos de oficina están disponibles y la actividad visual procede de `/api/status`.
- Las funciones reales están en `office.py` y ya expuestas por botones: tareas, historial, gestión de agentes, Scout (Wikimedia Commons), Clipper (vídeo local) y Publisher (borradores con aprobación). La propuesta de código mantiene confirmación. No se deben duplicar conectores en nuevos widgets.
- No hay sistema de preferencias UI, modal de ajustes, tutorial inicial, catálogo de cosméticos ni tienda. La configuración actual del modelo es `qwen3:4b-instruct`; preferencias y OAuth de plataformas todavía no son configurables desde una pantalla.
- El entorno Computer Use no pudo iniciarse en esta sesión (`setup refresh had errors`). La auditoría visual se completa con inspección del layout/escena y comprobaciones headless; no se afirma una validación visual manual.

## Elementos que se conservan

`Main.tscn`, cámara, oficina procedural, personajes/animaciones, clic y selección, estados reales de trabajo, API local/puerto 8766, backend Ollama, chat e historial, roster, propuesta segura de Ada, búsqueda de Scout, producción de Clipper y cola de Publisher.

## Plan de implementación

1. **Auditoría y baseline.** Registrar nodos, anclas, aspecto, interacciones API y funcionalidades protegidas (este documento).
2. **Shell adaptable.** Declarar política de aspecto expandida, límites mínimos de ventana y márgenes proporcionales; crear encabezado ligero, panel contextual y zonas con pestañas en el panel lateral. Mantener los widgets funcionales existentes dentro de sus áreas.
3. **Perfil y acciones guiadas.** Presentar nombre, especialidad, estado y resumen del agente seleccionado; exponer acciones solo si ya tienen ruta real. Los flujos largos de herramientas permanecen en la pestaña de producción.
4. **Chat de control.** Mantener historial y mensajes libres; añadir acciones rápidas que abren el flujo existente de Scout, Clipper, Publisher o asignación. No ofrecer adjuntar archivos hasta implementar lectura/validación segura.
5. **Ajustes reales.** Modal por categorías. En esta iteración habilitar únicamente opciones conectadas (resolución, escala UI, abrir gestor de agentes, rutas y diagnóstico); marcar lenguaje, tema claro, inicio automático, servicios sociales, cuenta y personalización como próximamente.
6. **Personalización preparada.** Catálogo de datos para apariencias/temas gratuitos y premium, separado de perfiles IA; sin compras ni contenido ficticio habilitado. Vista previa/renderer se abordarán cuando haya recursos definidos.
7. **Ayuda y verificación.** Asistente de bienvenida omitible con rutas a acciones reales; comprobar importación/ejecución Godot, conexión API y anclas en varias resoluciones, documentar limitaciones y build.

## Riesgos de implementación

El HUD es monolítico; cambiarlo completamente de una vez arriesga interacciones. Las preferencias de escala deben aplicarse a controles sin cambiar la cámara 3D. El modo expandido debe conservar la perspectiva y centrar el diorama en el área libre entre los paneles. No se afirmará una comprobación visual a resolución física mientras Computer Use esté indisponible.

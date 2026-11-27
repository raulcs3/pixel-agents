# Centro de agentes y operaciones · fase 9.0

## Auditoría y decisiones

Pixel Agents sigue usando `godot_office/Main.tscn` y su HUD generado desde `godot_office/main.gd`. La oficina 3D, el roster, las conversaciones de Ollama, los registros persistentes de tareas, las notificaciones y los flujos de Scout, Clipper y Publisher se conservan.

El vídeo de referencia muestra un roster compacto, chat por agente, operaciones, Kanban y analítica. Se adoptó la distribución y la navegación, manteniendo el aspecto de Pixel Agents. Los paneles usan datos del backend local; no se añadió un proveedor remoto.

## Conexiones implementadas

- La selección rápida del HUD conserva los retratos. Al seleccionar un personaje directamente se abre una ficha contextual con especialidad, estado, última tarea y acceso al Centro de agentes.
- El Centro de agentes reúne perfiles activos y conversación. Cambiar de agente actualiza la selección 3D y la conversación persistente.
- Las sesiones del chat se guardan por agente en `chat_history.json`. El backend migra automáticamente el formato anterior, que contenía una lista de mensajes por agente, a sesiones con ID, título y fechas. Se conserva el límite existente de 24 mensajes por sesión.
- El chat normal de los agentes se registra también en `task_history.json`; Clipper mantiene su propio registro al procesar vídeo para no duplicar trabajos de producción.
- Operaciones, Kanban y eventos leen el mismo historial de tareas. La consola de eventos reconstruye eventos desde `messages` de cada tarea y conserva los registros antiguos que no tengan esa lista.
- Analítica presenta cantidades observadas de tareas y XP local. Costes, latencia y comparación de rendimiento no se muestran porque el backend actual no los mide.
- El roster de perfiles locales aparece en la vista «Agentes disponibles». No hay marketplace externo conectado; la vista no afirma que instale agentes desde una tienda.
- El Centro se puede mover y redimensionar; su rectángulo se guarda en `user://ui_preferences.json`. Mantiene encima las notificaciones temporales y la ficha contextual.

## Correcciones

- Se eliminó la llamada automática a `POST /api/chat/clear` al arrancar. Abrir la aplicación ya no debe borrar las conversaciones guardadas.
- La postura sentada separa las piernas y los zapatos del volumen del asiento. Se ajustó la altura del asiento para alinearla con el torso, reduciendo el solapamiento visible cuando un agente trabaja o descansa.

## Límites y trabajo pendiente

- Solo existe Ollama con el modelo configurado por esta versión (`qwen3:4b-instruct`); por eso no se ofrece un selector de proveedor/modelo que aparentaría soportar opciones no conectadas.
- El backend conserva hasta 24 mensajes de cada sesión. El endpoint de estado entrega hasta 100 tareas recientes, aunque el archivo local conserva hasta 500; el Kanban refleja la ventana que envía la interfaz.
- Errores se muestran dentro de «En revisión» con etiqueta de estado, porque el Kanban solicitado tiene cuatro columnas. Los cierres omitidos se presentan en «Completado» y mantienen su estado original visible.
- Adjuntos y micrófono siguen desactivados al no existir un flujo backend real para esas entradas.
- El Centro es el primer panel con marco móvil/redimensionable; aún no se ha convertido cada diálogo y herramienta existente en una ventana movible común.
- Desde 9.4, la ventana se inicia maximizada por defecto; Apariencia permite elegir ventana normal. La pantalla completa real restaura el modo y el tamaño anteriores.
- La postura revisada se cargó en Godot sin errores de escena. Queda la inspección visual interactiva prolongada de rutas y animaciones en la oficina real; el arranque headless no demuestra por sí solo que no exista ninguna colisión visual en tiempo de ejecución.

## Revisión posterior · navegación y cierre

- El acceso superior ahora abre un menú para ir directamente a Oficina 3D, Agentes, Operaciones, Kanban, Eventos, Analítica o Agentes disponibles.
- Escape cierra en orden los ajustes, el Centro, el roster y la tarjeta contextual. Los clics sobre esos paneles se excluyen del selector 3D para evitar que un control de interfaz seleccione un personaje situado debajo.
- Centro, Equipo y Ajustes comparten título arrastrable, tirador para redimensionar, límites dentro del viewport y guardado local de posición/tamaño. Las secciones de Operaciones y Analítica siguen dentro de la ventana del Centro; no son ventanas flotantes separadas.
- Escape cierra la ventana superior visible; el botón × sigue disponible en cada encabezado. Los clics dentro de los paneles no llegan al selector 3D.
- La prueba UI valida el menú de módulos, navegación directa al Kanban, cierre del Centro con Escape, clics protegidos y el marco común movible/redimensionable. La prueba de navegación confirma que los tres agentes llegan al café y al lounge, vuelven a sus puntos de espera sin solaparse con la silla ni entre ellos y pueden sentarse y levantarse para trabajar.
- Se exportó `release/Pixel Agents - Clipper Phase 9.3.exe`; menú y Kanban comprobados visualmente, y Escape cierra el Centro. La ventana 9.0 anterior continúa abierta.

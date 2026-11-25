extends SceneTree

const MAIN_SCENE: PackedScene = preload("res://Main.tscn")
const SETTINGS_CATEGORIES: Array[String] = [
	"General", "Apariencia", "Oficina", "Agentes", "Inteligencia artificial",
	"Integraciones", "Almacenamiento", "Cuenta", "Avanzado"
]
const WINDOW_SIZES: Array[Vector2i] = [
	Vector2i(1120, 700), Vector2i(1280, 800), Vector2i(1600, 900), Vector2i(1920, 1080)
]

func _initialize() -> void:
	call_deferred("run_ui_smoke_test")

func run_ui_smoke_test() -> void:
	var original_size: Vector2i = root.size
	var app: Node = MAIN_SCENE.instantiate()
	root.add_child(app)
	await process_frame
	var appearance_specs: Array = app.get("runtime_agent_specs")
	if appearance_specs.size() != 6:
		fail("El catálogo no produjo los seis perfiles visuales esperados.")
		return
	var roster_button: Button = app.get("roster_button")
	if roster_button.text != "MI EQUIPO · 3/3  ▾":
		fail("El botón superior no muestra el contador del plan FREE.")
		return
	for spec in appearance_specs:
		for property in ["appearance_id", "skin", "hair", "shirt", "pants", "accent", "style"]:
			if not spec.has(property):
				fail("Falta la propiedad visual %s en %s." % [property, str(spec.get("id", "agente"))])
				return
	app.set("latest_api_data", {"chat_history": {"bitcoin": [], "altcoins": []}})
	app.set("chat_rendered_signature", "")
	app.call("update_selected_agent_card")
	var chat: RichTextLabel = app.get("chat_transcript")
	if not chat.get_parsed_text().contains("Milo"):
		fail("El chat vacío no mostró el saludo del agente seleccionado.")
		return
	app.set("selected_agent_id", "altcoins")
	app.call("update_selected_agent_card")
	if not chat.get_parsed_text().contains("Mika") or chat.get_parsed_text().contains("Milo"):
		fail("Al cambiar de agente, el saludo del chat no se actualizó.")
		return
	var chat_title: Label = app.get("chat_panel").get_child(0).get_child(0)
	if not chat_title.text.contains("MIKA"):
		fail("El destinatario del chat no se actualizó al cambiar de agente.")
		return
	app.call("show_settings")
	for category in SETTINGS_CATEGORIES:
		app.call("show_settings_category", category)
		await process_frame
		var content: VBoxContainer = app.get("settings_content")
		if content == null or content.get_child_count() == 0:
			fail("La categoría de ajustes %s no mostró contenido." % category)
			return
	for size in WINDOW_SIZES:
		root.size = size
		await process_frame
		if root.size.x < 1120 or root.size.y < 700:
			fail("La ventana no respetó el tamaño mínimo al aplicar %s." % str(size))
			return
		app.call("update_hud_layout")
		var viewport_width: float = app.get_viewport().get_visible_rect().size.x
		var sidebar: Control = app.get("work_panel_control")
		var sidebar_rect := sidebar.get_global_rect()
		if sidebar_rect.size.x < 330.0 or sidebar_rect.size.x > 440.0 or sidebar_rect.end.x > viewport_width + 1.0:
			fail("El panel lateral sale del viewport en %s: %s." % [str(size), str(sidebar_rect)])
			return
		var header: Control = app.get("top_bar_panel").get_child(0)
		var last_header_control: Control = header.get_child(header.get_child_count() - 1)
		if last_header_control.get_global_rect().end.x > app.get("top_bar_panel").get_global_rect().end.x + 1.0:
			fail("Los controles de la cabecera no caben en %s." % str(size))
			return
		var chat_panel: Control = app.get("chat_panel")
		if chat_panel.get_global_rect().end.x > viewport_width + 1.0:
			fail("El chat sale del viewport en %s." % str(size))
			return
	root.size = original_size
	await process_frame
	app.call("show_workflow_section", "scout")
	if (app.get("right_tabs") as TabContainer).current_tab != 1:
		fail("El atajo Investigar no abrió Producción.")
		return
	app.call("show_workflow_section", "clipper")
	app.call("show_workflow_section", "publisher")
	app.call("show_advanced_task")
	if (app.get("right_tabs") as TabContainer).current_tab != 2:
		fail("El atajo Crear contenido no abrió Avanzado.")
		return
	app.call("toggle_focus_mode")
	if (app.get("work_panel_control") is Control and (app.get("work_panel_control") as Control).visible):
		fail("El modo de oficina inmersiva no ocultó el panel.")
		return
	app.call("toggle_focus_mode")
	app.call("show_welcome_tour")
	await process_frame
	var welcome: Control = app.get("welcome_overlay")
	if welcome == null or not welcome.visible:
		fail("La guía de bienvenida no se pudo abrir.")
		return
	welcome.hide()
	app.get("settings_overlay").hide()
	print("UI_SMOKE_OK · saludos por agente · nueve ajustes · acciones · modo inmersivo · cuatro tamaños · guía")
	app.queue_free()
	await process_frame
	quit(0)

func fail(message: String) -> void:
	push_error(message)
	quit(1)

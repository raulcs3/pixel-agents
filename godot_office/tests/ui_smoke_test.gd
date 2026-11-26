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
	root.size = Vector2i(1600, 900)
	await process_frame
	app.call("update_hud_layout")
	var clip_count_picker: OptionButton = app.get("clip_count_picker")
	if clip_count_picker == null or clip_count_picker.get_item_count() != 3 or clip_count_picker.get_item_id(0) != 1:
		fail("El selector de Clipper no ofrece una cantidad clara de uno a tres clips.")
		return
	var preview_test_dir: String = ProjectSettings.globalize_path("res://.godot/clipper_ui_smoke")
	DirAccess.make_dir_recursive_absolute(preview_test_dir)
	var preview_image := Image.create(18, 32, false, Image.FORMAT_RGBA8)
	preview_image.fill(Color("bd7954"))
	var preview_path := preview_test_dir.path_join("preview_01.jpg")
	if preview_image.save_jpg(preview_path) != OK:
		fail("No se pudo preparar la miniatura de Clipper para la prueba visual.")
		return
	var fake_clip := FileAccess.open(preview_test_dir.path_join("clip_01_es.mp4"), FileAccess.WRITE)
	if fake_clip == null:
		fail("No se pudo preparar el clip de ejemplo para la prueba visual.")
		return
	fake_clip.store_8(0)
	fake_clip.close()
	var manifest_file := FileAccess.open(preview_test_dir.path_join("manifest.json"), FileAccess.WRITE)
	if manifest_file == null:
		fail("No se pudo preparar el manifiesto de ejemplo para la prueba visual.")
		return
	manifest_file.store_string(JSON.stringify({"target_languages": ["es"]}))
	manifest_file.close()
	app.call("load_clipper_previews", preview_test_dir)
	await process_frame
	var preview_row: HBoxContainer = app.get("clip_preview_row")
	if preview_row == null or preview_row.get_child_count() != 1:
		fail("La vista de Clipper no mostró exactamente una tarjeta para un clip.")
		return
	var preview_card: PanelContainer = preview_row.get_child(0)
	var preview_content: VBoxContainer = preview_card.get_child(0)
	var open_clip_button := preview_content.get_child(2) as Button if preview_content.get_child_count() == 3 else null
	if open_clip_button == null or open_clip_button.text != "Abrir clip":
		fail("La tarjeta del clip no muestra la portada, etiqueta y botón Abrir clip.")
		return
	var preview_button: TextureButton = preview_content.get_child(0)
	if preview_button.custom_minimum_size.y >= 160.0 or preview_card.custom_minimum_size.x > 140.0:
		fail("La tarjeta de portada de Clipper sigue ocupando demasiado espacio.")
		return
	var profile_scroll := (app.get("profile_stack") as VBoxContainer).get_parent() as ScrollContainer
	if profile_scroll.get_v_scroll_bar().visible:
		fail("El panel de perfil todavía necesita scroll con un único clip en 1600×900.")
		return
	for index in range(2, 4):
		var extra_image := Image.create(18, 32, false, Image.FORMAT_RGBA8)
		extra_image.fill(Color("7b9cba"))
		if extra_image.save_jpg(preview_test_dir.path_join("preview_%02d.jpg" % index)) != OK:
			fail("No se pudo preparar la portada %d para la prueba visual." % index)
			return
		var extra_clip := FileAccess.open(preview_test_dir.path_join("clip_%02d_es.mp4" % index), FileAccess.WRITE)
		if extra_clip == null:
			fail("No se pudo preparar el clip %d para la prueba visual." % index)
			return
		extra_clip.store_8(0)
		extra_clip.close()
	app.call("load_clipper_previews", preview_test_dir)
	await process_frame
	if preview_row.get_child_count() != 3:
		fail("La vista de Clipper no presentó los tres clips generados en una fila.")
		return
	for card_node in preview_row.get_children():
		var card_content := (card_node as PanelContainer).get_child(0) as VBoxContainer
		var card_open_button := card_content.get_child(2) as Button
		if card_open_button == null or card_open_button.text != "Abrir clip":
			fail("Una de las tarjetas no tiene un botón Abrir clip visible.")
			return
	if profile_scroll.get_v_scroll_bar().visible:
		fail("El panel de perfil todavía necesita scroll con tres clips en 1600×900.")
		return
	app.call("load_clipper_previews", "")
	DirAccess.remove_absolute(preview_path)
	DirAccess.remove_absolute(preview_test_dir.path_join("clip_01_es.mp4"))
	DirAccess.remove_absolute(preview_test_dir.path_join("manifest.json"))
	for index in range(2, 4):
		DirAccess.remove_absolute(preview_test_dir.path_join("preview_%02d.jpg" % index))
		DirAccess.remove_absolute(preview_test_dir.path_join("clip_%02d_es.mp4" % index))
	DirAccess.remove_absolute(preview_test_dir)
	var appearance_specs: Array = app.get("runtime_agent_specs")
	if appearance_specs.size() != 6:
		fail("El catálogo no produjo los seis perfiles visuales esperados.")
		return
	var roster_button: Button = app.get("roster_button")
	if roster_button.text != "MI EQUIPO · 3/3  ▾":
		fail("El botón superior no muestra el contador del plan FREE.")
		return
	var demo_roster: Array = [
		{"id":"bitcoin", "name":"Bitcoin", "role":"Analista Bitcoin", "active":false},
		{"id":"altcoins", "name":"Altcoins", "role":"Analista de Altcoins", "active":false},
		{"id":"news", "name":"Nia", "role":"Noticias", "active":true},
		{"id":"opportunities", "name":"Oportunidades", "role":"Analista de Oportunidades", "active":false},
		{"id":"presenter", "name":"Luz", "role":"Presentador", "active":true},
		{"id":"publisher", "name":"Publisher", "role":"Publisher", "active":true},
		{"id":"programmer", "name":"Programador", "role":"Programador", "active":false},
	]
	app.call("apply_agent_roster", demo_roster)
	await process_frame
	var roster_text: String = collect_control_text(app.get("roster_list"))
	if not roster_text.contains("Nexa · Scout") or not roster_text.contains("Milo · Clipper") or not roster_text.contains("Zenith · Publisher"):
		fail("El gestor no mostró los tres agentes FREE con sus nombres nuevos.")
		return
	if roster_text.contains("Bitcoin") or roster_text.contains("Programador") or not roster_text.contains("MÁS AGENTES · PRO"):
		fail("El gestor mostró perfiles extra sin bloquearlos para el plan FREE.")
		return
	if (app.get("roster_list") as VBoxContainer).get_child_count() != 5:
		fail("El gestor debe contener tres agentes y una sola tarjeta PRO bloqueada.")
		return
	for expected in [{"id":"news", "name":"Nexa", "role":"Scout"}, {"id":"presenter", "name":"Milo", "role":"Clipper"}, {"id":"publisher", "name":"Zenith", "role":"Publisher"}]:
		var profile: Dictionary=app.call("get_agent_spec",str(expected["id"]))
		if profile.get("name","")!=expected["name"] or profile.get("role","")!=expected["role"].to_upper():
			fail("El perfil funcional %s no quedó sincronizado con el nombre y especialidad." % str(expected["id"]))
			return
	for spec in appearance_specs:
		for property in ["appearance_id", "skin", "hair", "shirt", "pants", "accent", "style"]:
			if not spec.has(property):
				fail("Falta la propiedad visual %s en %s." % [property, str(spec.get("id", "agente"))])
				return
	app.set("selected_agent_id", "presenter")
	app.set("latest_api_data", {"chat_history": {"presenter": [], "altcoins": []}})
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
	print("UI_SMOKE_OK · equipo FREE · nombres normalizados · saludos · nueve ajustes · acciones · cuatro tamaños · guía")
	app.queue_free()
	await process_frame
	quit(0)

func fail(message: String) -> void:
	push_error(message)
	quit(1)

func collect_control_text(node: Node) -> String:
	var collected: String = ""
	if node is Label:
		collected += (node as Label).text + "\n"
	elif node is Button:
		collected += (node as Button).text + "\n"
	for child in node.get_children():
		collected += collect_control_text(child)
	return collected

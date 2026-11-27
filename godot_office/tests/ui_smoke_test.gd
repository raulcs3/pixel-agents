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
	var initial_active_agents: Array[String]=[]
	for agent in app.get("agents"):
		if typeof(agent)==TYPE_DICTIONARY and bool(agent.get("active",false)):
			initial_active_agents.append(str(agent.get("id","")))
	initial_active_agents.sort()
	if initial_active_agents!=["news","presenter","publisher"]:
		fail("La oficina muestra agentes fuera del equipo FREE antes de recibir el roster del servidor.")
		return
	var welcome_panel:=app.get("welcome_panel") as PanelContainer
	var greeting_agents:=0
	for agent in app.get("agents"):
		if bool(agent.get("active",false)) and str(agent.get("mode",""))=="greeting":
			greeting_agents+=1
	if welcome_panel==null or not welcome_panel.visible or greeting_agents!=3:
		fail("La bienvenida inicial no reúne y anima a los tres agentes activos.")
		return
	var selector:=app.get("agent_selector_panel") as PanelContainer
	var selector_row:=app.get("agent_selector_row") as HBoxContainer
	var notification:=app.get("notification_panel") as PanelContainer
	if selector==null or selector_row==null or selector_row.get_child_count()!=3 or notification==null:
		fail("El selector rápido no muestra retratos para los tres agentes activos.")
		return
	if selector_row.get_child(0).get_child(0).get_child(0).texture==null or notification.anchor_top<=selector.anchor_bottom:
		fail("El selector no tiene retrato o se superpone con las notificaciones.")
		return
	var clip_count_picker: OptionButton = app.get("clip_count_picker")
	if clip_count_picker == null or clip_count_picker.get_item_count() != 3 or clip_count_picker.get_item_id(0) != 1:
		fail("El selector de Clipper no ofrece una cantidad clara de uno a tres clips.")
		return
	if app.get("clipper_profile_picker") == null or app.get("clipper_profiles_status") == null or app.get("clipper_reference_style_picker") == null:
		fail("El panel de Clipper no expone perfiles y selección de estilo de referencia.")
		return
	var clipper_card: VBoxContainer=app.get("clipper_personal_card")
	var has_editor_label:=false
	for child in clipper_card.get_children():
		if child is Button and (child as Button).text=="Configurar como editor": has_editor_label=true
	if not has_editor_label:
		fail("La ficha de Clipper no muestra la etiqueta corregida «Configurar como editor».")
		return
	var has_automation_button:=false
	for child in clipper_card.get_children():
		if child is Button and (child as Button).text=="Automatizaciones locales": has_automation_button=true
	var automation_window: Window=app.get("clipper_automation_window")
	var automation_mode: OptionButton=app.get("clipper_automation_mode")
	if not has_automation_button or automation_window==null or automation_window.visible or automation_mode==null or automation_mode.get_item_metadata(0)!="supervised":
		fail("La ficha de Clipper no ofrece automatizaciones cerradas al inicio con modo supervisado predeterminado.")
		return
	var talent_window: Window=app.get("clipper_talent_window")
	var has_talent_button:=false
	for child in clipper_card.get_children():
		if child is Button and (child as Button).text=="Ver evolución y habilidades": has_talent_button=true
	if not has_talent_button or talent_window==null or talent_window.visible:
		fail("La ficha de Clipper no ofrece el árbol de habilidades cerrado al inicio.")
		return
	var reference_response:=HTTPRequest.new()
	var reference_payload: Dictionary={"references":[{"id":"ref-abcdef123456","name":"Referencia demo","instructions":"","analysis":{"schema_version":1,"recommendations":{"edit_pace":"fast"},"not_analyzed":[]}}]}
	app.call("_on_clipper_references_response",HTTPRequest.RESULT_SUCCESS,200,PackedStringArray(),JSON.stringify(reference_payload).to_utf8_buffer(),reference_response,false,"")
	var reference_style_picker: OptionButton=app.get("clipper_reference_style_picker")
	if reference_style_picker.item_count!=2 or str(reference_style_picker.get_item_metadata(1))!="ref-abcdef123456":
		fail("El selector de perfiles no cargó la referencia de estilo." )
		return
	reference_style_picker.select(1)
	app.call("_on_clipper_reference_style_profile_selected",1)
	var edit_pace_picker: OptionButton=app.get("clipper_edit_pace_picker")
	if edit_pace_picker.selected!=3 or str(app.call("collect_clipper_settings").get("edit_pace",""))!="reference":
		fail("Asociar una referencia no activó su ritmo medido." )
		return
	reference_style_picker.select(0)
	app.call("_on_clipper_reference_style_profile_selected",0)
	edit_pace_picker.select(1)
	app.call("_mark_clipper_settings_changed")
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
	var preview_section: VBoxContainer = app.get("clip_preview_section")
	app.call("set_selected_agent", "presenter", false)
	if preview_section == null or not preview_section.visible:
		fail("La vista de clips no aparece al seleccionar a Clipper.")
		return
	app.call("set_selected_agent", "news", false)
	if preview_section.visible:
		fail("Los clips de Clipper siguen visibles al seleccionar a Scout.")
		return
	app.call("set_selected_agent", "publisher", false)
	if preview_section.visible:
		fail("Los clips de Clipper siguen visibles al seleccionar a Publisher.")
		return
	app.call("set_selected_agent", "presenter", false)
	if not preview_section.visible:
		fail("Los clips de Clipper no reaparecen al volver a seleccionarlo.")
		return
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
	manifest_file=FileAccess.open(preview_test_dir.path_join("manifest.json"),FileAccess.WRITE)
	manifest_file.store_string(JSON.stringify({"target_languages": ["es"], "export_format": "mkv"}))
	manifest_file.close()
	for index in range(1,4):
		var mkv_clip:=FileAccess.open(preview_test_dir.path_join("clip_%02d_es.mkv" % index),FileAccess.WRITE)
		if mkv_clip==null:
			fail("No se pudo preparar el clip MKV %d para la prueba visual." % index)
			return
		mkv_clip.store_8(0)
		mkv_clip.close()
	app.call("load_clipper_previews", preview_test_dir)
	await process_frame
	if preview_row.get_child_count()!=3 or not preview_section.visible:
		fail("La vista de clips no reconoció los contenedores MKV del manifiesto.")
		return
	app.call("load_clipper_previews", "")
	DirAccess.remove_absolute(preview_path)
	DirAccess.remove_absolute(preview_test_dir.path_join("manifest.json"))
	for index in range(1, 4):
		DirAccess.remove_absolute(preview_test_dir.path_join("preview_%02d.jpg" % index))
		DirAccess.remove_absolute(preview_test_dir.path_join("clip_%02d_es.mp4" % index))
		DirAccess.remove_absolute(preview_test_dir.path_join("clip_%02d_es.mkv" % index))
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
		if category=="Apariencia":
			var mode_picker:=app.get("window_start_mode_picker") as OptionButton
			var saved_mode:=str(app.get("window_start_mode"))
			if mode_picker==null or mode_picker.item_count!=2 or mode_picker.get_item_metadata(0)!="maximized" or mode_picker.get_item_metadata(1)!="windowed":
				fail("Apariencia no ofrece las opciones de ventana maximizada y normal.")
				return
			if saved_mode not in ["maximized","windowed"] or mode_picker.selected!=(0 if saved_mode=="maximized" else 1):
				fail("El ajuste de inicio no refleja el modo de ventana guardado.")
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
		var selector_rect: Rect2=(app.get("agent_selector_panel") as Control).get_global_rect()
		if selector_rect.position.x<0.0 or selector_rect.end.x>viewport_width+1.0:
			fail("El selector rápido sale del viewport en %s." % str(size))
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
	var workspace_button:=app.get("workspace_button") as MenuButton
	var workspace_menu:=workspace_button.get_popup() if workspace_button!=null else null
	if workspace_menu==null or workspace_menu.get_item_count()!=8:
		fail("El menú de herramientas no ofrece oficina y las seis secciones del Centro.")
		return
	app.call("_on_workspace_menu_item",3)
	await process_frame
	var workspace_panel:=app.get("workspace_panel") as Control
	var workspace_tabs:=app.get("workspace_tabs") as TabContainer
	if workspace_panel==null or not workspace_panel.visible or workspace_tabs.current_tab!=2:
		fail("El acceso de Kanban no abrió el Centro directamente en la pestaña de tareas.")
		return
	var context_panel:=app.get("context_panel") as Control
	context_panel.show()
	var click_event:=InputEventMouseButton.new()
	click_event.button_index=MOUSE_BUTTON_LEFT
	click_event.pressed=true
	click_event.position=context_panel.get_global_rect().get_center()
	app.call("_input",click_event)
	if not context_panel.visible:
		fail("Un clic dentro de la tarjeta contextual atravesó la interfaz y la cerró.")
		return
	context_panel.hide()
	var escape_event:=InputEventKey.new()
	escape_event.keycode=KEY_ESCAPE
	escape_event.pressed=true
	app.call("_input",escape_event)
	for _frame in range(20):
		await process_frame
	if workspace_panel.visible:
		fail("Escape no cerró el Centro de agentes.")
		return
	root.size=Vector2i(1600,900)
	await process_frame
	var hud:=app.get_node_or_null("HUD · API real/Superficie de interfaz") as Control
	var temp_window:=PanelContainer.new()
	temp_window.set_anchors_preset(Control.PRESET_TOP_LEFT)
	temp_window.position=Vector2(20,20)
	temp_window.custom_minimum_size=Vector2(400,320)
	hud.add_child(temp_window)
	var drag_header:=HBoxContainer.new()
	temp_window.add_child(drag_header)
	var resize_grip:=Button.new()
	temp_window.add_child(resize_grip)
	temp_window.size=Vector2(400,320)
	await process_frame
	app.set("floating_window_rects",{})
	app.call("register_floating_window",temp_window,drag_header,resize_grip,"smoke")
	var drag_press:=InputEventMouseButton.new()
	drag_press.button_index=MOUSE_BUTTON_LEFT
	drag_press.pressed=true
	drag_press.global_position=Vector2(30,30)
	app.call("_on_floating_window_header_input",drag_press,temp_window,"smoke")
	var drag_motion:=InputEventMouseMotion.new()
	drag_motion.global_position=Vector2(100,90)
	app.call("_input",drag_motion)
	if temp_window.global_position.distance_to(Vector2(90,80))>1.0:
		fail("El marco común no siguió el arrastre de la barra de título.")
		return
	app.set("floating_drag_panel",null)
	app.set("floating_drag_key","")
	var resize_press:=InputEventMouseButton.new()
	resize_press.button_index=MOUSE_BUTTON_LEFT
	resize_press.pressed=true
	resize_press.global_position=temp_window.global_position+temp_window.size
	app.call("_on_floating_window_resize_input",resize_press,temp_window,"smoke")
	var resize_motion:=InputEventMouseMotion.new()
	resize_motion.global_position=resize_press.global_position+Vector2(40,30)
	app.call("_input",resize_motion)
	if temp_window.size.distance_to(Vector2(440,350))>1.0:
		fail("El marco común no aplicó el redimensionado desde su esquina.")
		return
	app.set("floating_drag_panel",null)
	app.set("floating_resize_panel",null)
	temp_window.queue_free()
	print("UI_SMOKE_OK · equipo FREE · navegación · Escape · clics protegidos · mover/redimensionar ventanas · cuatro tamaños")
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

extends Node3D

const API_URL := "http://127.0.0.1:8768/api/status"
const AGENT_APPEARANCE_CATALOG := "res://data/catalogs/agent_appearances.json"
const FREE_TEAM_AGENT_IDS: Array[String] = ["news", "presenter", "publisher"]
const FREE_TEAM_AGENT_DEFAULTS := {
	"news": {"name": "Nexa", "role": "Scout"},
	"presenter": {"name": "Milo", "role": "Clipper"},
	"publisher": {"name": "Zenith", "role": "Publisher"},
}
const AGENT_SPECS: Array[Dictionary] = [
	{"id":"bitcoin", "name":"Milo", "role":"BITCOIN", "desk":Vector2(-4.25,-2.55), "row":"north", "start":"west_mid"},
	{"id":"altcoins", "name":"Mika", "role":"ALTCOINS", "desk":Vector2(-1.95,-2.55), "row":"north", "start":"north_west"},
	{"id":"news", "name":"Nexa", "role":"SCOUT", "desk":Vector2(0.35,-2.55), "row":"north", "start":"north_east"},
	{"id":"opportunities", "name":"Teo", "role":"OPORTUNIDADES", "desk":Vector2(-3.15,0.72), "row":"south", "start":"south_west"},
	{"id":"presenter", "name":"Milo", "role":"CLIPPER", "desk":Vector2(-0.65,0.72), "row":"south", "start":"east_south"},
	{"id":"programmer", "name":"Ada", "role":"PROGRAMADOR", "desk":Vector2(1.15,0.72), "row":"south", "start":"lane_programmer"}
]

var http: HTTPRequest
var poll_timer: Timer
var status_label: Label
var selection_label: Label
var agent_summary_label: Label
var connection_label: Label
var service_status_label: Label
var current_task_label: Label
var clipper_progress_section: VBoxContainer
var clipper_progress_label: Label
var clipper_progress_bar: ProgressBar
var clipper_progress_task_id := ""
var clipper_progress_started_msec := 0
var result_meta_label: Label
var phase_label: Label
var task_input: TextEdit
var task_heading_label: Label
var code_file_picker: OptionButton
var code_file_status: Label
var apply_code_button: Button
var apply_code_confirmation: ConfirmationDialog
var code_files_request: HTTPRequest
var code_files_loaded := false
var code_files_request_in_flight := false
var research_focus_input: LineEdit
var scout_topic_input: LineEdit
var clip_folder_label: Label
var clip_count_picker: OptionButton
var clip_duration_picker: OptionButton
var clip_language_es: CheckBox
var clip_language_en: CheckBox
var clip_source_label: Label
var clipper_summary_label: Label
var clipper_generate_button: Button
var clipper_open_results_button: Button
var clipper_dialog: AcceptDialog
var clipper_file_dialog: FileDialog
var clipper_output_dialog: FileDialog
var clipper_source_path := ""
var clipper_source_directory := ""
var clipper_output_directory := ""
var clipper_selected_output_directory := ""
var clipper_results_directory := ""
var clip_preview_section: VBoxContainer
var clip_preview_row: HBoxContainer
var clipper_preview_task_id := ""
var clipper_settings_pending := false
var chat_quick_actions: HBoxContainer
var local_videos_request: HTTPRequest
var publisher_clip_picker: OptionButton
var publisher_language_input: LineEdit
var publisher_queue_picker: OptionButton
var publisher_queue_label: Label
var publisher_clips_request: HTTPRequest
var publisher_queue_request: HTTPRequest
var publisher_clips_loaded_for_task := ""
var publisher_clip_paths: Array[String]=[]
var publisher_queue_ids: Array[String]=[]
var last_action_path := ""
var result_output: TextEdit
var manual_button: Button
var chat_panel: PanelContainer
var chat_transcript: RichTextLabel
var chat_input: LineEdit
var chat_hint: Label
var chat_request: HTTPRequest
var chat_rendered_signature := ""
var startup_chat_clear_requested := false
var startup_chat_clear_complete := false
var agent_activity_labels: Dictionary = {}
var task_history_label: Label
var roster_button: Button
var roster_panel: PanelContainer
var roster_list: VBoxContainer
var roster_status_label: Label
var roster_request: HTTPRequest
var roster_entries: Array = []
var custom_name_input: LineEdit
var custom_role_input: LineEdit
var custom_instructions_input: TextEdit
var custom_create_button: Button
var custom_agent_form_open := false
var roster_loaded := false
var roster_bootstrap_requested := false
var media_bootstrap_requested := false
var action_request: HTTPRequest
var work_panel_control: Control
var right_tabs: TabContainer
var profile_stack: VBoxContainer
var workflow_stack: VBoxContainer
var advanced_stack: VBoxContainer
var top_bar_panel: PanelContainer
var focus_mode_button: Button
var settings_overlay: Control
var settings_content: VBoxContainer
var resolution_picker: OptionButton
var settings_category_buttons: Dictionary={}
var welcome_overlay: Control
var welcome_seen := false
var welcome_page_index := 0
var welcome_title_label: Label
var welcome_body_label: Label
var welcome_next_button: Button
var focus_mode_active := false
var ui_scale_factor := 1.0
var settings_category := "General"
var camera: Camera3D
var navigation_region: NavigationRegion3D
var navigation_mesh_source: NavigationMeshSourceGeometryData3D
var navigation_ready := false
var navigation_status_label: Label
var notification_panel: PanelContainer
var notification_label: Label
var notification_button: Button
var camera_zoom := 1.0
var camera_home_offset := Vector3(12.0,11.8,14.0)
var camera_focus_point := Vector3(0,1.0,-0.2)
var camera_fullscreen_before := false
var active_notification_task := ""
var context_panel: PanelContainer
var context_agent_id := ""
var backend_start_attempted := false
var backend_pid := -1
var backend_retry_deadline := 0
var agents: Array[Dictionary] = []
var requested_breaks: Dictionary = {}
var route_points: Dictionary = {}
var route_graph: Dictionary = {}
var current_agent_id := ""
var selected_agent_id := "bitcoin"
var current_status := "idle"
var latest_api_data: Dictionary = {}
var animation_time := 0.0
var runtime_agent_specs: Array[Dictionary]=[]

func _ready() -> void:
	randomize()
	load_agent_appearance_catalog()
	load_ui_preferences()
	get_window().min_size=Vector2i(1120,700)
	get_tree().root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND
	get_tree().root.content_scale_factor=ui_scale_factor
	get_window().size_changed.connect(save_ui_preferences)
	build_scene()
	build_room_signs()
	setup_api()
	request_status()

func load_agent_appearance_catalog() -> void:
	var fallback: Dictionary={"appearance_id":"default", "tier":"free", "skin":"c98461", "hair":"332b42", "shirt":"3c7189", "pants":"354253", "accent":"e4c95e", "glasses":false, "style":"short"}
	var profiles: Dictionary={}
	if FileAccess.file_exists(AGENT_APPEARANCE_CATALOG):
		var file:=FileAccess.open(AGENT_APPEARANCE_CATALOG,FileAccess.READ)
		if file!=null:
			var parsed: Variant=JSON.parse_string(file.get_as_text())
			if typeof(parsed)==TYPE_DICTIONARY and typeof(parsed.get("profiles",{}))==TYPE_DICTIONARY:
				profiles=parsed.get("profiles",{})
	else:
		push_warning("No se encontró el catálogo de apariencias; se usarán apariencias genéricas de reserva.")
	runtime_agent_specs.clear()
	for base_spec in AGENT_SPECS:
		var profile: Dictionary=base_spec.duplicate(true)
		profile.merge(fallback,false)
		var appearance: Variant=profiles.get(str(profile["id"]),{})
		if typeof(appearance)==TYPE_DICTIONARY:
			profile.merge(appearance,true)
		runtime_agent_specs.append(profile)

func _process(delta: float) -> void:
	animation_time += delta
	for agent in agents:
		if not bool(agent.get("active",true)):
			continue
		var moving: bool = ["walking", "to-desk", "break-travel", "returning"].has(agent["mode"])
		for i in range(agent["legs"].size()):
			var leg: MeshInstance3D = agent["legs"][i]
			leg.rotation.z = sin(animation_time * 8.0 + float(i) * PI) * 0.12 if moving else 0.0
		for i in range(agent["arms"].size()):
			var arm: MeshInstance3D = agent["arms"][i]
			if moving:
				arm.rotation.z = sin(animation_time * 8.0 + float(i + 1) * PI) * 0.10
			elif agent["mode"]=="working":
				arm.rotation.z=sin(animation_time*10.0+float(i)*PI)*0.055

func _input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]):
		return
	if work_panel_control != null and work_panel_control.get_global_rect().has_point(event.position):
		return
	if top_bar_panel!=null and top_bar_panel.get_global_rect().has_point(event.position):
		return
	if roster_button != null and roster_button.get_global_rect().has_point(event.position):
		return
	if roster_panel != null and roster_panel.visible and roster_panel.get_global_rect().has_point(event.position):
		return
	context_panel.hide()
	var agent_id := agent_at_screen(event.position)
	if agent_id.is_empty():
		return
	set_selected_agent(agent_id)
	if event.button_index == MOUSE_BUTTON_RIGHT:
		show_agent_context(agent_id,event.position)

func agent_at_screen(screen_position: Vector2) -> String:
	var camera: Camera3D=get_viewport().get_camera_3d()
	if camera==null: return ""
	var origin: Vector3=camera.project_ray_origin(screen_position)
	var endpoint: Vector3=origin+camera.project_ray_normal(screen_position)*100.0
	var query:=PhysicsRayQueryParameters3D.create(origin,endpoint)
	query.collide_with_areas=true
	query.collide_with_bodies=false
	query.collision_mask=1
	var hit: Dictionary=get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider: Object=hit.get("collider")
		if collider is Area3D and collider.has_meta("agent_id"):
			var hit_agent_id:=str(collider.get_meta("agent_id"))
			for agent in agents:
				if str(agent["id"])==hit_agent_id and bool(agent.get("active",true)):
					return hit_agent_id
	# Respaldo por distancia en pantalla: los avatares siguen paseando mientras se hace clic.
	var nearest_id := ""
	var nearest_distance := 105.0
	for agent in agents:
		if not bool(agent.get("active",true)):
			continue
		var actor: Node3D=agent["actor"]
		var anchor: Vector3=actor.global_position+Vector3(0,1.0,0)
		if camera.is_position_behind(anchor): continue
		var screen_point: Vector2=camera.unproject_position(anchor)
		var distance: float=screen_point.distance_to(screen_position)
		if distance<nearest_distance:
			nearest_distance=distance
			nearest_id=str(agent["id"])
	return nearest_id

func show_agent_context(agent_id: String, screen_position: Vector2) -> void:
	context_agent_id=agent_id
	var spec: Dictionary={}
	for candidate in runtime_agent_specs:
		if str(candidate["id"])==agent_id:
			spec=candidate
			break
	for child in context_panel.get_child(0).get_children():
		if child is Label and child.name=="Agente del menú":
			child.text="ACCIONES · "+str(spec.get("name",agent_id)).to_upper()
	var panel_size:=Vector2(245,148)
	var viewport_size:=get_viewport().get_visible_rect().size
	context_panel.position=Vector2(
		clampf(screen_position.x+10,8,viewport_size.x-panel_size.x-8),
		clampf(screen_position.y+10,8,viewport_size.y-panel_size.y-8)
	)
	context_panel.visible=true

func _on_context_assign() -> void:
	context_panel.hide()
	task_input.grab_focus()
	phase_label.text="Escribe la instrucción para "+str(get_agent_spec(context_agent_id).get("name","agente"))+" y asígnala desde el botón."

func _on_context_cafe() -> void:
	context_panel.hide()
	order_break(context_agent_id,"cafe")

func _on_context_lounge() -> void:
	context_panel.hide()
	order_break(context_agent_id,"lounge")

func order_break(agent_id: String, kind: String) -> void:
	for agent in agents:
		if str(agent["id"])!=agent_id:
			continue
		if agent["mode"]=="working" or agent["mode"]=="to-desk":
			requested_breaks[agent_id]=kind
			phase_label.text="Terminará la tarea en curso antes de ir a descansar."
			return
		if agent["mode"]=="on-break" or agent["mode"]=="break-travel":
			phase_label.text=str(agent["name"])+" ya está en una pausa."
			return
		begin_break(agent,kind)
		phase_label.text="Orden enviada · "+("Va por café" if kind=="cafe" else "Va a la sala de descanso")
		return

func material(color: Color, emission: Color = Color.BLACK, energy: float = 0.0) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 0.88
	if energy > 0.0:
		result.emission_enabled = true
		result.emission = emission
		result.emission_energy_multiplier = energy
	return result

func box(parent: Node3D, object_name: String, size: Vector3, position: Vector3, color: Color, emission: Color = Color.BLACK, energy: float = 0.0) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = object_name
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = position
	item.material_override = material(color, emission, energy)
	parent.add_child(item)
	if parent==self or str(parent.name).begins_with("Puesto ·"):
		add_world_box_collision(parent,object_name,size,position)
	return item

func add_world_box_collision(parent: Node3D, object_name: String, size: Vector3, position: Vector3) -> void:
	var body:=StaticBody3D.new()
	body.name="Colisión · "+object_name
	body.position=position
	body.collision_layer=2
	body.collision_mask=0
	var collision:=CollisionShape3D.new()
	var shape:=BoxShape3D.new()
	shape.size=size
	collision.shape=shape
	body.add_child(collision)
	parent.add_child(body)

func build_navigation_region() -> void:
	var mesh:=NavigationMesh.new()
	mesh.geometry_parsed_geometry_type=NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	mesh.geometry_source_geometry_mode=NavigationMesh.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	mesh.geometry_collision_mask=2
	mesh.agent_radius=0.25
	mesh.agent_height=1.875
	mesh.agent_max_climb=0.25
	mesh.agent_max_slope=40.0
	mesh.cell_size=0.125
	mesh.cell_height=0.125
	mesh.filter_ledge_spans=true
	mesh.filter_low_hanging_obstacles=true
	mesh.filter_walkable_low_height_spans=true
	mesh.sample_partition_type=NavigationMesh.SAMPLE_PARTITION_MONOTONE
	var navigation_map:=get_world_3d().get_navigation_map()
	NavigationServer3D.map_set_cell_size(navigation_map,mesh.cell_size)
	NavigationServer3D.map_set_cell_height(navigation_map,mesh.cell_height)
	NavigationServer3D.map_set_link_connection_radius(navigation_map,0.8)
	navigation_region=NavigationRegion3D.new()
	navigation_region.name="Navegación horneada desde colisiones de la oficina"
	navigation_region.navigation_mesh=mesh
	add_child(navigation_region)
	var cafe_door_link:=NavigationLink3D.new()
	cafe_door_link.name="Paso navegable · puerta cafetería"
	cafe_door_link.start_position=Vector3(2.10,0.225,0.12)
	cafe_door_link.end_position=Vector3(3.55,0.225,0.12)
	cafe_door_link.bidirectional=true
	cafe_door_link.enabled=true
	add_child(cafe_door_link)
	call_deferred("start_navigation_bake")

func start_navigation_bake() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	if navigation_region==null or not is_instance_valid(navigation_region): return
	navigation_mesh_source=NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(navigation_region.navigation_mesh,navigation_mesh_source,self,_on_navigation_geometry_parsed)

func _on_navigation_geometry_parsed() -> void:
	if navigation_region==null or navigation_mesh_source==null: return
	NavigationServer3D.bake_from_source_geometry_data_async(navigation_region.navigation_mesh,navigation_mesh_source,_on_navigation_geometry_baked)

func _on_navigation_geometry_baked() -> void:
	var map:=navigation_region.get_navigation_map()
	var baked_mesh:=navigation_region.navigation_mesh.duplicate(true) as NavigationMesh
	navigation_region.navigation_mesh=baked_mesh
	NavigationServer3D.region_set_map(navigation_region.get_region_rid(),map)
	NavigationServer3D.region_set_enabled(navigation_region.get_region_rid(),true)
	NavigationServer3D.map_force_update(map)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_on_navigation_bake_finished()

func _on_navigation_bake_finished() -> void:
	navigation_ready=navigation_region!=null and navigation_region.navigation_mesh!=null and navigation_region.navigation_mesh.get_polygon_count()>0
	if not navigation_ready:
		push_error("No se pudo generar el suelo navegable de la oficina.")
		if phase_label!=null: phase_label.text="No se pudo preparar la navegación de la oficina. Reinicia la aplicación."
	else:
		print("OFFICE_NAVIGATION_READY · polígonos=%d" % navigation_region.navigation_mesh.get_polygon_count())

func cylinder(parent: Node3D, object_name: String, radius: float, height: float, position: Vector3, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = object_name
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	item.mesh = mesh
	item.position = position
	item.material_override = material(color)
	parent.add_child(item)
	if parent==self:
		var body:=StaticBody3D.new()
		body.name="Colisión · "+object_name
		body.position=position
		body.collision_layer=2
		body.collision_mask=0
		var collision:=CollisionShape3D.new()
		var shape:=CylinderShape3D.new()
		shape.radius=radius
		shape.height=height
		collision.shape=shape
		body.add_child(collision)
		parent.add_child(body)
	return item

func label_3d(parent: Node3D, text: String, position: Vector3, size: int, color: Color, on_top: bool=false, fixed_size: bool=false) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.position = position
	label.font_size = size
	label.pixel_size = 0.00065 if fixed_size else 0.0065
	label.modulate = color
	label.outline_size = 4 if size<=26 else 6
	label.outline_modulate = Color("111723")
	label.no_depth_test = on_top
	label.fixed_size = fixed_size
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	parent.add_child(label)
	return label

func build_scene() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("111723")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("8296b1")
	env.ambient_light_energy = 0.72
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	add_child(world)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-48, -32, 0)
	key_light.light_color = Color("ffd4a1")
	key_light.light_energy = 1.1
	key_light.shadow_enabled = true
	add_child(key_light)
	for light_data in [
		[Vector3(3.9,2.9,-2.5), Color("df9b69"), 1.0],
		[Vector3(4.1,2.7,2.8), Color("f0ac70"), 1.1],
		[Vector3(-1.0,3.0,0.8), Color("68aeca"), 0.55]
	]:
		var lamp := OmniLight3D.new()
		lamp.position = light_data[0]
		lamp.light_color = light_data[1]
		lamp.light_energy = light_data[2]
		lamp.omni_range = 7.0
		add_child(lamp)

	box(self, "Suelo de madera", Vector3(12.0,0.28,10.0), Vector3(0,-0.14,0), Color("49332f"))
	box(self, "Borde frontal", Vector3(12.2,0.18,0.18), Vector3(0,-0.31,5.02), Color("211a20"))
	box(self, "Borde derecho", Vector3(0.18,0.18,10.0), Vector3(6.02,-0.31,0), Color("211a20"))
	box(self, "Pared trasera", Vector3(12.0,3.5,0.22), Vector3(0,1.75,-5.0), Color("202d3b"))
	box(self, "Pared izquierda", Vector3(0.22,3.5,10.0), Vector3(-6.0,1.75,0), Color("29303b"))

	# Ventanales de atardecer y silueta urbana.
	box(self, "Cristal panorámico", Vector3(8.4,2.1,0.08), Vector3(-0.15,2.28,-4.86), Color("28516b"), Color("376f91"), 0.32)
	for x in [-4.3,-2.2,-0.1,2.0,4.0]:
		box(self, "Montante de ventana", Vector3(0.10,2.3,0.15), Vector3(x,2.25,-4.77), Color("d2b58e"))
	box(self, "Marco superior", Vector3(8.6,0.12,0.16), Vector3(-0.15,3.38,-4.77), Color("d6ad7c"))
	box(self, "Marco inferior", Vector3(8.6,0.12,0.16), Vector3(-0.15,1.18,-4.77), Color("d6ad7c"))
	var skyline: Array[Vector3] = [
		Vector3(-4.0,0.85,0.42), Vector3(-3.2,1.28,0.46), Vector3(-2.4,0.72,0.38),
		Vector3(-1.5,1.45,0.50), Vector3(-0.6,0.98,0.42), Vector3(0.35,1.62,0.48),
		Vector3(1.3,1.05,0.42), Vector3(2.25,1.42,0.48), Vector3(3.25,0.9,0.46)
	]
	for i in range(skyline.size()):
		var building: Vector3 = skyline[i]
		box(self, "Skyline %02d" % i, Vector3(building.z,building.y,0.12), Vector3(building.x,1.26+building.y/2.0,-4.68), Color("182532"))
		for row in range(2):
			box(self, "Luz urbana", Vector3(0.055,0.07,0.025), Vector3(building.x,1.48+row*0.28,-4.60), Color("f4bd72"), Color("ffb457"), 1.2)

	# Zonas visuales: oficina a la izquierda, descanso arriba a la derecha y cafetería debajo.
	box(self, "Alfombra azul oficina", Vector3(8.0,0.035,8.1), Vector3(-1.9,0.015,-0.1), Color("3c302e"))
	box(self, "Alfombra azul petróleo · descanso", Vector3(3.45,0.035,4.25), Vector3(4.15,0.02,-2.65), Color("234451"))
	box(self, "Baldosa cafetería", Vector3(3.45,0.035,4.45), Vector3(4.15,0.02,2.7), Color("46535b"))
	# Tabiques con hueco central para circular entre las tres estancias.
	box(self, "Tabique oeste superior", Vector3(0.16,2.45,4.15), Vector3(2.35,1.22,-2.92), Color("222d39"))
	box(self, "Tabique oeste inferior", Vector3(0.16,2.45,4.15), Vector3(2.35,1.22,2.92), Color("222d39"))
	# Apertura de paso de 70 cm para que los personajes puedan cruzar la pared.
	box(self, "Tabique café · tramo oeste", Vector3(0.15,2.3,0.14), Vector3(2.435,1.15,0.12), Color("222d39"))
	box(self, "Tabique café · tramo este", Vector3(0.15,2.3,0.14), Vector3(3.285,1.15,0.12), Color("222d39"))
	box(self, "Tabique descanso", Vector3(1.0,2.3,0.14), Vector3(5.55,1.15,0.12), Color("222d39"))
	build_routes()
	build_office_decor()
	build_lounge()
	build_cafe()
	build_navigation_region()
	for i in range(runtime_agent_specs.size()):
		var spec: Dictionary = runtime_agent_specs[i]
		var station: Dictionary = make_station(spec)
		var avatar: Dictionary = make_character(spec)
		var start_node: String = str(spec["start"])
		var actor: Node3D = avatar["root"]
		actor.position = station["seat"]
		add_child(actor)
		var timer := Timer.new()
		timer.one_shot = true
		add_child(timer)
		var agent: Dictionary = {
			"id":str(spec["id"]), "name":str(spec["name"]), "spec":spec, "slot_spec":spec.duplicate(true), "active":true,
			"actor":actor, "station":station, "legs":avatar["legs"], "shoes":avatar["shoes"],
			"arms":avatar["arms"], "tag":avatar["tag"], "cup":avatar["cup"], "ring":avatar["ring"],
			"node":start_node, "previous":"", "mode":"available", "steps":0,
			"generation":0, "timer":timer, "tween":null, "navigation":null,
			"last_status":"idle", "last_task_id":"", "last_notification_task_id":""
		}
		var nav_agent:=NavigationAgent3D.new()
		nav_agent.name="Navegación · "+str(spec["name"])
		nav_agent.radius=0.24
		nav_agent.height=1.85
		nav_agent.path_desired_distance=0.20
		nav_agent.target_desired_distance=0.24
		nav_agent.path_height_offset=0.225
		nav_agent.avoidance_enabled=false
		nav_agent.neighbor_distance=2.0
		nav_agent.max_neighbors=8
		nav_agent.time_horizon_agents=1.2
		nav_agent.max_speed=1.35
		actor.add_child(nav_agent)
		agent["navigation"]=nav_agent
		set_agent_pose(agent,true)
		add_agent_picker(agent)
		timer.timeout.connect(_on_idle_timeout.bind(agent))
		agents.append(agent)
		agent["ring"].visible = agent["id"] == selected_agent_id
		set_activity(agent, "Disponible")

	# Cafetería separada de descanso por una abertura central.
	camera = Camera3D.new()
	camera.name = "Cámara isométrica"
	camera.position = Vector3(12.0,11.8,14.0)
	camera.fov = 42
	camera.current = true
	camera_home_offset=camera.position-Vector3(0,1.0,-0.2)
	add_child(camera)
	camera.look_at(Vector3(0,1.0,-0.2), Vector3.UP)
	get_viewport().physics_object_picking=true
	build_hud()
	create_notification_hud()

func build_room_signs() -> void:
	add_room_sign("SALA DE\nAGENTES",Vector2(0.20,0.30),"x",-5.88,2.35,0.88,Color("f0d4aa"))
	add_room_sign("SALA DE\nDESCANSO",Vector2(0.48,0.43),"z",-4.88,2.55,0.88,Color("d4e7df"))
	add_room_sign("CAFETERÍA",Vector2(0.31,0.57),"x",2.44,2.15,0.72,Color("f3d09a"))

func add_room_sign(text: String, screen_ratio: Vector2, wall_axis: String, wall_position: float, width: float, height: float, text_color: Color) -> void:
	var viewport_size:=get_viewport().get_visible_rect().size
	var screen_point:=Vector2(viewport_size.x*screen_ratio.x,viewport_size.y*screen_ratio.y)
	var ray_origin:=camera.project_ray_origin(screen_point)
	var ray_direction:=camera.project_ray_normal(screen_point)
	var denominator: float=ray_direction.x if wall_axis=="x" else ray_direction.z
	if absf(denominator)<0.001:
		return
	var origin_axis: float=ray_origin.x if wall_axis=="x" else ray_origin.z
	var distance: float=(wall_position-origin_axis)/denominator
	if distance<=0.0:
		return
	var anchor:=ray_origin+ray_direction*distance
	var sign_root:=Node3D.new()
	sign_root.name="Rótulo de sala · "+text.replace("\n"," ")
	sign_root.position=anchor
	if wall_axis=="x":
		sign_root.position.x=wall_position+0.075
		sign_root.rotation.y=PI/2.0
	else:
		sign_root.position.z=wall_position+0.075
	add_child(sign_root)
	box(sign_root,"Marco del cartel",Vector3(width,height,0.08),Vector3.ZERO,Color("80533d"))
	box(sign_root,"Fondo del cartel",Vector3(width-0.10,height-0.10,0.035),Vector3(0,0,0.055),Color("202b39"))
	var title:=label_3d(sign_root,text,Vector3(0,0,0.085),22,text_color,false,true)
	title.billboard=BaseMaterial3D.BILLBOARD_DISABLED
	title.line_spacing=-2.0

func build_routes() -> void:
	route_points = {
		"north_west":Vector3(-5.25,0,-4.25), "north_east":Vector3(1.65,0,-4.25),
		"east_mid":Vector3(1.65,0,-0.72), "east_south":Vector3(1.65,0,3.65),
		"south_west":Vector3(-5.25,0,3.65), "west_mid":Vector3(-5.25,0,-0.72),
		"door_office":Vector3(2.02,0,0.0), "door_cafe":Vector3(2.75,0,0.28),
		"door_lounge":Vector3(2.75,0,-0.28),
		"cafe_lane":Vector3(2.82,0,3.35), "cafe_stop":Vector3(2.85,0,3.42),
		"lounge_lane":Vector3(2.82,0,-1.0), "lounge_left":Vector3(3.12,0,-2.78),
		"lounge_right":Vector3(5.55,0,-1.0), "lounge_stop":Vector3(4.9,0,-3.05)
	}
	route_graph.clear()
	for point_name in route_points.keys():
		route_graph[point_name] = []
	for edge in [
		["north_west","north_east"], ["north_east","east_mid"], ["east_mid","east_south"],
		["east_south","south_west"], ["south_west","west_mid"], ["west_mid","north_west"],
		["east_mid","door_office"], ["door_office","door_cafe"], ["door_office","door_lounge"],
		["door_cafe","cafe_lane"], ["cafe_lane","cafe_stop"],
		["door_lounge","lounge_lane"], ["lounge_lane","lounge_left"],
		["lounge_lane","lounge_right"], ["lounge_right","lounge_stop"]
	]:
		connect_route(str(edge[0]),str(edge[1]))

	var north_ids: Array[String] = []
	var south_ids: Array[String] = []
	for spec in runtime_agent_specs:
		var agent_id: String = str(spec["id"])
		var desk: Vector2 = spec["desk"]
		if spec["row"] == "north":
			var north_node := "lane_" + agent_id
			route_points[north_node] = Vector3(desk.x,0,-0.85)
			route_graph[north_node] = []
			north_ids.append(agent_id)
		else:
			var south_node := "lane_" + agent_id
			route_points[south_node] = Vector3(desk.x,0,3.65)
			route_graph[south_node] = []
			south_ids.append(agent_id)
	north_ids.sort_custom(func(a: String,b: String)->bool: return route_points["lane_"+a].x < route_points["lane_"+b].x)
	south_ids.sort_custom(func(a: String,b: String)->bool: return route_points["lane_"+a].x < route_points["lane_"+b].x)
	var top_line: Array[String] = ["west_mid"]
	for agent_id in north_ids:
		top_line.append("lane_"+agent_id)
	top_line.append("east_mid")
	var bottom_line: Array[String] = ["south_west"]
	for agent_id in south_ids:
		bottom_line.append("lane_"+agent_id)
	bottom_line.append("east_south")
	for i in range(1,top_line.size()):
		connect_route(top_line[i-1],top_line[i])
	for i in range(1,bottom_line.size()):
		connect_route(bottom_line[i-1],bottom_line[i])

func connect_route(a: String, b: String) -> void:
	if not route_graph.has(a): route_graph[a] = []
	if not route_graph.has(b): route_graph[b] = []
	route_graph[a].append(b)
	route_graph[b].append(a)

func build_office_decor() -> void:
	var bookcase := box(self,"Estantería de libros",Vector3(0.42,1.8,1.9),Vector3(-5.48,0.9,-0.5),Color("603d2e"))
	for y in [0.38,0.95,1.52]:
		box(self,"Baldas",Vector3(0.48,0.08,1.82),Vector3(-5.22,y,-0.5),Color("9a6540"))
	for i in range(12):
		var z: float = -1.3 + float(i%6)*0.29
		var y: float = 0.59 + float(i/6)*0.57
		box(self,"Libro",Vector3(0.18,0.32,0.12),Vector3(-5.20,y,z),[Color("bd7451"),Color("d1af69"),Color("477c79"),Color("516991")][i%4])
	make_plant(Vector3(-5.0,0,4.15))
	make_plant(Vector3(1.15,0,-3.95))
	make_plant(Vector3(-4.95,0,-3.75))

func make_station(spec: Dictionary) -> Dictionary:
	var desk_position: Vector2 = spec["desk"]
	var root := Node3D.new()
	root.name = "Puesto · " + str(spec["role"])
	root.position = Vector3(desk_position.x,0,desk_position.y)
	add_child(root)
	box(root,"Tablero",Vector3(1.62,0.15,0.78),Vector3(0,1.0,0),Color("805036"))
	box(root,"Frente",Vector3(1.48,0.55,0.12),Vector3(0,0.67,0.32),Color("573727"))
	for x in [-0.63,0.63]:
		box(root,"Pata",Vector3(0.1,0.68,0.1),Vector3(x,0.34,0.02),Color("332a2a"))
	box(root,"Base monitor",Vector3(0.38,0.06,0.24),Vector3(0,1.1,-0.24),Color("303b45"))
	box(root,"Cuello monitor",Vector3(0.08,0.20,0.08),Vector3(0,1.22,-0.28),Color("3b444d"))
	var monitor := box(root,"Monitor · estado real",Vector3(0.76,0.54,0.12),Vector3(0,1.59,-0.31),Color("182431"),Color("41677b"),0.65)
	var screen := box(root,"Pantalla activa",Vector3(0.64,0.41,0.025),Vector3(0,1.60,-0.235),Color("244c61"),Color("397e96"),0.7)
	var screen_ui:=Node3D.new()
	screen_ui.name="Interfaz visual · "+str(spec["role"])
	screen_ui.position=Vector3(0,1.60,-0.253)
	root.add_child(screen_ui)
	build_monitor_visuals(screen_ui,spec)
	box(root,"Teclado",Vector3(0.58,0.05,0.19),Vector3(0,1.10,0.12),Color("292e35"))
	box(root,"Taza",Vector3(0.14,0.15,0.14),Vector3(0.58,1.16,0.08),Color(str(spec["accent"])))
	var seat_position := Vector3(desk_position.x,0,desk_position.y+1.08)
	var chair := make_chair(self,seat_position,Color("3d5661"))
	var access_node := "lane_"+str(spec["id"])
	return {"root":root,"monitor":monitor,"screen":screen,"screen_ui":screen_ui,"chair":chair,
		"seat":Vector3(desk_position.x,0,desk_position.y+1.08),"access":access_node,"screen_home":Color("244c61")}

func build_monitor_visuals(parent: Node3D, spec: Dictionary) -> void:
	var role_id:=str(spec.get("id",""))
	if role_id in ["presenter","clipper"]:
		for lane in range(3):
			box(parent,"Pista de edición",Vector3(0.48,0.035,0.008),Vector3(0.04,0.13-float(lane)*0.12,0.0),Color("93a5b4"))
		for clip in [[-0.16,0.16,Color("63a7c7")],[0.09,0.14,Color("da9d5d")],[-0.08,0.18,Color("6cad83")],[0.11,0.12,Color("9a81c7")]]:
			box(parent,"Clip de vídeo",Vector3(clip[1],0.055,0.01),Vector3(clip[0],0.13-randf_range(0.0,0.22),-0.008),clip[2])
	elif role_id in ["news","scout"]:
		box(parent,"Miniatura de búsqueda",Vector3(0.18,0.16,0.012),Vector3(-0.19,0.09,0.0),Color("438097"))
		for row in range(3):
			box(parent,"Resultado de búsqueda",Vector3(0.24-float(row)*0.025,0.025,0.01),Vector3(0.12,0.16-float(row)*0.07,-0.008),Color("b8c6cc"))
	else:
		box(parent,"Documento",Vector3(0.25,0.30,0.012),Vector3(-0.12,0.04,0.0),Color("d6e0df"))
		for row in range(4):
			box(parent,"Línea de documento",Vector3(0.17 if row<3 else 0.11,0.018,0.009),Vector3(-0.12,0.13-float(row)*0.065,-0.009),Color("5b7b8b"))

func make_chair(parent: Node3D, at: Vector3, color: Color) -> Node3D:
	var chair := Node3D.new()
	chair.position = at
	parent.add_child(chair)
	cylinder(chair,"Base silla",0.31,0.07,Vector3(0,0.27,0),Color("252b34"))
	box(chair,"Columna",Vector3(0.11,0.35,0.11),Vector3(0,0.47,0),Color("3c4650"))
	box(chair,"Asiento",Vector3(0.59,0.14,0.54),Vector3(0,0.70,0.05),color)
	box(chair,"Respaldo",Vector3(0.56,0.72,0.14),Vector3(0,1.08,0.31),color.darkened(0.12))
	for x in [-0.24,0.24]:
		box(chair,"Reposabrazos",Vector3(0.09,0.09,0.42),Vector3(x,0.86,0.04),Color("59616a"))
	return chair

func build_lounge() -> void:
	box(self,"Sofá · base",Vector3(2.45,0.55,0.75),Vector3(4.25,0.45,-4.15),Color("6a4253"))
	box(self,"Sofá · respaldo",Vector3(2.45,0.95,0.25),Vector3(4.25,0.93,-4.45),Color("805267"))
	for x in [3.45,4.25,5.05]:
		box(self,"Cojín",Vector3(0.7,0.12,0.56),Vector3(x,0.79,-4.08),Color("a56a72"))
	box(self,"Mesa baja",Vector3(1.45,0.16,0.72),Vector3(4.2,0.58,-2.36),Color("81563d"))
	for x in [3.48,4.92]:
		box(self,"Pata mesa baja",Vector3(0.1,0.54,0.1),Vector3(x,0.27,-2.36),Color("332a2a"))
	make_chair(self,Vector3(3.12,0,-2.78),Color("466e72"))
	make_chair(self,Vector3(5.55,0,-2.78),Color("466e72"))
	box(self,"Cuadro descanso",Vector3(1.05,0.7,0.08),Vector3(4.2,2.55,-4.76),Color("b78960"))
	box(self,"Lienzo",Vector3(0.88,0.52,0.025),Vector3(4.2,2.55,-4.70),Color("42687a"),Color("dfa56b"),0.2)
	box(self,"Estante lounge",Vector3(0.35,1.55,1.25),Vector3(5.65,0.78,-1.75),Color("60402f"))
	for y in [0.42,0.9,1.38]:
		box(self,"Baldas lounge",Vector3(0.42,0.07,1.18),Vector3(5.42,y,-1.75),Color("9a6540"))
	make_plant(Vector3(5.7,0,-3.75))
	make_plant(Vector3(3.0,0,-4.15))
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(4.2,2.6,-3.2)
	lamp.light_color = Color("e6a875")
	lamp.light_energy = 0.75
	lamp.omni_range = 4.5
	add_child(lamp)
	box(self,"Lámpara ambiente",Vector3(0.16,1.7,0.16),Vector3(5.75,0.85,-3.0),Color("574137"))
	cylinder(self,"Pantalla lámpara",0.38,0.25,Vector3(5.75,1.82,-3.0),Color("e4bd81"))

func build_cafe() -> void:
	box(self,"Barra de café",Vector3(3.0,1.0,0.62),Vector3(4.25,0.52,4.35),Color("65402f"))
	box(self,"Encimera",Vector3(3.12,0.14,0.72),Vector3(4.25,1.08,4.32),Color("b98255"))
	box(self,"Máquina café",Vector3(0.68,0.82,0.48),Vector3(3.55,1.55,4.05),Color("49515a"))
	box(self,"Panel máquina",Vector3(0.42,0.34,0.05),Vector3(3.55,1.62,3.78),Color("1f303a"),Color("72c6d9"),1.5)
	box(self,"Dispensador",Vector3(0.13,0.22,0.15),Vector3(3.55,1.12,3.9),Color("c6bda9"))
	for table_data in [[4.0,1.55],[5.2,1.55]]:
		var tx: float = table_data[0]
		var tz: float = table_data[1]
		box(self,"Mesa cafetería",Vector3(1.05,0.13,0.75),Vector3(tx,0.78,tz),Color("805036"))
		for xoff in [-0.38,0.38]:
			for zoff in [-0.25,0.25]:
				box(self,"Pata café",Vector3(0.07,0.75,0.07),Vector3(tx+xoff,0.38,tz+zoff),Color("332a2a"))
		box(self,"Taza sobre mesa",Vector3(0.14,0.16,0.14),Vector3(tx+0.23,0.92,tz-0.1),Color("e3cba3"))
	for x in [4.0,4.9,5.6]:
		cylinder(self,"Taburete",0.28,0.18,Vector3(x,0.47,2.75),Color("48616b"))
		cylinder(self,"Pie taburete",0.07,0.42,Vector3(x,0.21,2.75),Color("343b42"))
	make_plant(Vector3(5.65,0,4.5))

func make_character(spec: Dictionary) -> Dictionary:
	var root := Node3D.new()
	root.name = "Agente · "+str(spec["name"])
	var legs: Array[MeshInstance3D] = []
	var shoes: Array[MeshInstance3D] = []
	var arms: Array[MeshInstance3D] = []
	var shirt_color := Color(str(spec["shirt"]))
	var skin_color := Color(str(spec["skin"]))
	var hair_color := Color(str(spec["hair"]))
	var pants_color := Color(str(spec["pants"]))
	var accent_color := Color(str(spec["accent"]))
	box(root,"Torso",Vector3(0.48,0.58,0.34),Vector3(0,1.0,0),shirt_color)
	box(root,"Cuello",Vector3(0.18,0.12,0.18),Vector3(0,1.33,-0.02),skin_color)
	box(root,"Cabeza",Vector3(0.43,0.4,0.39),Vector3(0,1.57,-0.01),skin_color)
	box(root,"Pelo",Vector3(0.47,0.16,0.43),Vector3(0,1.79,-0.01),hair_color)
	box(root,"Flequillo",Vector3(0.31,0.14,0.1),Vector3(-0.04,1.68,-0.22),hair_color)
	if spec["style"] == "long":
		box(root,"Coleta",Vector3(0.19,0.53,0.20),Vector3(0.23,1.48,0.12),hair_color)
		box(root,"Mechón largo",Vector3(0.12,0.36,0.14),Vector3(-0.23,1.50,-0.02),hair_color)
	elif spec["style"] == "bob":
		box(root,"Melena lateral",Vector3(0.14,0.48,0.28),Vector3(-0.22,1.52,0.03),hair_color)
		box(root,"Melena lateral",Vector3(0.14,0.48,0.28),Vector3(0.22,1.52,0.03),hair_color)
	elif spec["style"] == "curly":
		for curl in [Vector3(-0.2,1.82,-0.03),Vector3(0.0,1.9,-0.04),Vector3(0.2,1.82,-0.03),Vector3(-0.23,1.68,-0.12),Vector3(0.23,1.68,-0.12)]:
			box(root,"Rizo",Vector3(0.18,0.18,0.18),curl,hair_color)
	box(root,"Ojo izq",Vector3(0.045,0.055,0.025),Vector3(-0.1,1.58,-0.22),Color("201e25"))
	box(root,"Ojo der",Vector3(0.045,0.055,0.025),Vector3(0.1,1.58,-0.22),Color("201e25"))
	if spec["glasses"]:
		for x in [-0.1,0.1]:
			box(root,"Gafa",Vector3(0.14,0.1,0.04),Vector3(x,1.58,-0.245),Color("202a31"))
		box(root,"Puente gafas",Vector3(0.08,0.035,0.04),Vector3(0,1.60,-0.25),accent_color)
	if spec["id"] == "news":
		for x in [-0.23,0.23]:
			box(root,"Pendiente",Vector3(0.045,0.08,0.045),Vector3(x,1.42,-0.04),accent_color)
	if spec["style"] == "headset":
		box(root,"Diadema",Vector3(0.48,0.08,0.11),Vector3(0,1.85,0.02),accent_color)
		for x in [-0.25,0.25]:
			box(root,"Auricular",Vector3(0.1,0.24,0.16),Vector3(x,1.62,0.0),accent_color)
	box(root,"Insignia",Vector3(0.12,0.14,0.035),Vector3(0.12,1.12,-0.19),accent_color)
	for x in [-0.15,0.15]:
		var arm := box(root,"Brazo",Vector3(0.16,0.52,0.2),Vector3(x,0.99,-0.02),skin_color)
		arms.append(arm)
	for x in [-0.13,0.13]:
		var leg := box(root,"Pierna",Vector3(0.17,0.42,0.24),Vector3(x,0.48,0.02),pants_color)
		var shoe := box(root,"Zapato",Vector3(0.19,0.12,0.32),Vector3(x,0.25,-0.02),Color("26262d"))
		legs.append(leg)
		shoes.append(shoe)
	var tag := label_3d(root,"●  "+str(spec["name"]).to_upper()+" · "+str(spec["role"]),Vector3(0,2.72,0),17,Color("8ddd91"),true,true)
	var cup := box(root,"Taza en mano",Vector3(0.12,0.15,0.12),Vector3(0.30,0.92,-0.08),Color("e3cba3"))
	cup.visible = false
	var ring := MeshInstance3D.new()
	ring.name="Selección del agente"
	var ring_mesh:=TorusMesh.new()
	ring_mesh.inner_radius=0.38
	ring_mesh.outer_radius=0.49
	ring_mesh.rings=12
	ring_mesh.ring_segments=6
	ring.mesh=ring_mesh
	ring.position=Vector3(0,0.04,0)
	ring.material_override=material(Color("e3bd63"),Color("f0ca70"),0.8)
	ring.visible=false
	root.add_child(ring)
	return {"root":root,"legs":legs,"shoes":shoes,"arms":arms,"tag":tag,"cup":cup,"ring":ring}

func add_agent_picker(agent: Dictionary) -> void:
	var area:=Area3D.new()
	area.name="Selector · "+str(agent["name"])
	area.input_ray_pickable=true
	area.collision_layer=1
	area.collision_mask=0
	area.set_meta("agent_id",str(agent["id"]))
	var capsule:=CapsuleShape3D.new()
	capsule.radius=0.42
	capsule.height=2.25
	var hitbox:=CollisionShape3D.new()
	hitbox.shape=capsule
	hitbox.position=Vector3(0,1.05,0)
	area.add_child(hitbox)
	agent["actor"].add_child(area)
	agent["picker"]=area
	area.input_event.connect(_on_agent_input_event.bind(agent))

func _on_agent_input_event(_camera: Camera3D, event: InputEvent, _position: Vector3, _normal: Vector3, _shape_index: int, agent: Dictionary) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		set_selected_agent(str(agent["id"]))

func set_selected_agent(agent_id: String, sync_api: bool=true) -> void:
	var is_valid:=false
	for agent in agents:
		if str(agent["id"])==agent_id and bool(agent.get("active",true)):
			is_valid=true
			break
	if not is_valid:
		return
	selected_agent_id=agent_id
	for agent in agents:
		agent["ring"].visible=agent["id"]==selected_agent_id
		set_activity(agent,str(agent.get("visual_status","idle")))
		if agent["id"]==selected_agent_id:
			agent["tag"].outline_size=7
			agent["tag"].modulate=agent["tag"].modulate.lightened(0.16)
		else:
			agent["tag"].outline_size=4
	update_selected_agent_card()
	if sync_api:
		send_selection(agent_id)

func send_selection(agent_id: String) -> void:
	var request_node:=HTTPRequest.new()
	request_node.timeout=3.0
	add_child(request_node)
	request_node.request_completed.connect(func(_result: int,_code: int,_headers: PackedStringArray,_body: PackedByteArray)->void: request_node.queue_free())
	var headers:=PackedStringArray(["Content-Type: application/json"])
	var body:=JSON.stringify({"agent":agent_id})
	var error_code:=request_node.request(API_URL.replace("/api/status","/api/select"),headers,HTTPClient.METHOD_POST,body)
	if error_code!=OK:
		request_node.queue_free()

func make_plant(at: Vector3) -> void:
	box(self,"Maceta",Vector3(0.38,0.36,0.38),at+Vector3(0,0.18,0),Color("d5c6a0"))
	for i in range(5):
		var angle: float = TAU*float(i)/5.0
		var leaf := box(self,"Hoja",Vector3(0.12,0.65,0.15),at+Vector3(cos(angle)*0.2,0.66,sin(angle)*0.2),Color("4d8061"))
		leaf.rotation.z=cos(angle)*0.35
		leaf.rotation.x=sin(angle)*0.35

func create_notification_hud() -> void:
	var hud_root:=get_node_or_null("HUD · API real/Superficie de interfaz") as Control
	if hud_root==null: return
	notification_panel=PanelContainer.new()
	notification_panel.name="Aviso temporal"
	notification_panel.anchor_left=0.39
	notification_panel.anchor_right=0.62
	notification_panel.anchor_top=0.105
	notification_panel.anchor_bottom=0.18
	notification_panel.custom_minimum_size=Vector2(0,58)
	notification_panel.add_theme_stylebox_override("panel",make_panel_style(Color("111923"),Color("436b5a")))
	notification_panel.visible=false
	hud_root.add_child(notification_panel)
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",10)
	notification_panel.add_child(row)
	var icon:=Label.new()
	icon.text="●"
	icon.add_theme_color_override("font_color",Color("8ddd91"))
	icon.add_theme_font_size_override("font_size",16)
	row.add_child(icon)
	notification_label=Label.new()
	notification_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	notification_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	row.add_child(notification_label)
	notification_button=Button.new()
	notification_button.text="Ver"
	notification_button.custom_minimum_size=Vector2(118,34)
	notification_button.pressed.connect(open_current_notification)
	row.add_child(notification_button)
	var timer:=Timer.new()
	timer.name="Ocultar aviso"
	timer.wait_time=8.0
	timer.one_shot=true
	add_child(timer)
	timer.timeout.connect(func()->void:
		if notification_panel!=null: notification_panel.hide()
	)
	notification_panel.set_meta("timer",timer)

func show_agent_notification(agent: Dictionary, message: String, failed: bool=false) -> void:
	if notification_panel==null: return
	active_notification_task=str(latest_api_data.get("task_id",""))
	var profile: Dictionary=agent.get("spec",{})
	var name:=str(profile.get("name","Agente"))
	var is_clipper:=str(agent.get("id",""))=="presenter"
	notification_label.text=("Error · " if failed else (message if is_clipper else name+" · "+message))
	notification_label.add_theme_color_override("font_color",Color("ff8171") if failed else Color("d5e5ee"))
	notification_button.set_meta("agent_id",str(agent["id"]))
	notification_button.text="Abrir carpeta" if is_clipper else "Ver"
	notification_panel.show()
	var timer:=notification_panel.get_meta("timer") as Timer
	timer.start()

func open_current_notification() -> void:
	var agent_id:=str(notification_button.get_meta("agent_id",""))
	notification_panel.hide()
	if agent_id.is_empty(): return
	if agent_id=="presenter":
		var results_path:=str(latest_api_data.get("script_path",clipper_results_directory))
		if not results_path.is_empty() and DirAccess.dir_exists_absolute(results_path):
			OS.shell_open(results_path)
		else:
			if phase_label!=null: phase_label.text="No se encuentra la carpeta de clips: "+results_path
		return
	work_panel_control.show()
	chat_panel.show()
	focus_mode_active=false
	if agent_id=="publisher":
		right_tabs.current_tab=1
		request_publisher_queue()
	elif agent_id=="presenter":
		right_tabs.current_tab=0
	else:
		right_tabs.current_tab=2
	set_selected_agent(agent_id)
	if not active_notification_task.is_empty():
		for task in latest_api_data.get("task_history",[]):
			if str(task.get("id",""))==active_notification_task:
				result_output.text=str(task.get("result",""))
				break
func build_hud() -> void:
	var hud := CanvasLayer.new()
	hud.name = "HUD · API real"
	add_child(hud)
	var hud_root:=Control.new()
	hud_root.name="Superficie de interfaz"
	hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	apply_hud_theme(hud_root)
	hud.add_child(hud_root)
	var panel := PanelContainer.new()
	panel.name="Barra superior"
	panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	panel.offset_left=22
	panel.offset_top=16
	panel.offset_right=-22
	panel.offset_bottom=82
	panel.custom_minimum_size=Vector2(0,66)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035,0.050,0.075,0.88)
	style.border_color = Color("b9824b")
	style.set_border_width_all(1)
	style.border_width_left = 3
	style.set_corner_radius_all(8)
	style.content_margin_left=12
	style.content_margin_right=12
	style.content_margin_top=7
	style.content_margin_bottom=7
	panel.add_theme_stylebox_override("panel",style)
	hud_root.add_child(panel)
	top_bar_panel=panel
	var header_row:=HBoxContainer.new()
	header_row.add_theme_constant_override("separation",6)
	panel.add_child(header_row)
	var brand_stack:=VBoxContainer.new()
	brand_stack.add_theme_constant_override("separation",0)
	header_row.add_child(brand_stack)
	var title := Label.new()
	title.text="PIXEL AGENTS"
	title.add_theme_font_size_override("font_size",17)
	title.add_theme_color_override("font_color",Color("f0d4aa"))
	brand_stack.add_child(title)
	var subtitle:=Label.new()
	subtitle.text="CONTENT FACTORY · EQUIPO LOCAL"
	subtitle.add_theme_font_size_override("font_size",9)
	subtitle.add_theme_color_override("font_color",Color("9fb4c8"))
	brand_stack.add_child(subtitle)
	connection_label=Label.new()
	connection_label.text="● Conectando…"
	connection_label.add_theme_font_size_override("font_size",11)
	connection_label.add_theme_color_override("font_color",Color("f2cf78"))
	connection_label.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	header_row.add_child(connection_label)
	service_status_label=Label.new()
	service_status_label.text="Selecciona un agente"
	service_status_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	service_status_label.add_theme_font_size_override("font_size",10)
	service_status_label.add_theme_color_override("font_color",Color("9fb4c8"))
	service_status_label.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	header_row.add_child(service_status_label)
	setup_camera_controls(header_row)
	roster_button=Button.new()
	roster_button.text="MI EQUIPO · 3/3  ▾"
	roster_button.tooltip_text="Abrir el gestor del equipo FREE"
	roster_button.custom_minimum_size=Vector2(150,38)
	roster_button.pressed.connect(toggle_agent_manager)
	header_row.add_child(roster_button)
	var help_button:=Button.new()
	help_button.text="?"
	help_button.tooltip_text="Ayuda rápida"
	help_button.custom_minimum_size=Vector2(42,38)
	help_button.pressed.connect(show_welcome_tour)
	header_row.add_child(help_button)
	focus_mode_button=Button.new()
	focus_mode_button.text="⛶"
	focus_mode_button.tooltip_text="Ocultar paneles y centrar la oficina"
	focus_mode_button.custom_minimum_size=Vector2(42,38)
	focus_mode_button.pressed.connect(toggle_focus_mode)
	header_row.add_child(focus_mode_button)
	var settings_button:=Button.new()
	settings_button.text="⚙"
	settings_button.tooltip_text="Ajustes"
	settings_button.custom_minimum_size=Vector2(42,38)
	settings_button.add_theme_font_size_override("font_size",18)
	settings_button.pressed.connect(show_settings)
	header_row.add_child(settings_button)

	var work_panel := PanelContainer.new()
	work_panel.name = "Panel lateral · agente y tarea"
	work_panel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	work_panel.offset_left = -390
	work_panel.offset_top = 96
	work_panel.offset_right = -20
	work_panel.offset_bottom = -236
	var work_style := StyleBoxFlat.new()
	work_style.bg_color = Color(0.055,0.075,0.105,0.90)
	work_style.border_color = Color("b97947")
	work_style.border_width_left = 1
	work_style.border_width_top = 1
	work_style.border_width_right = 4
	work_style.border_width_bottom = 1
	work_style.set_corner_radius_all(10)
	work_style.content_margin_left = 12
	work_style.content_margin_right = 12
	work_style.content_margin_top = 10
	work_style.content_margin_bottom = 10
	work_panel.add_theme_stylebox_override("panel",work_style)
	hud_root.add_child(work_panel)
	work_panel_control=work_panel
	right_tabs=TabContainer.new()
	right_tabs.name="Espacio de trabajo del agente"
	right_tabs.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	right_tabs.size_flags_vertical=Control.SIZE_EXPAND_FILL
	right_tabs.clip_contents=true
	work_panel.add_child(right_tabs)
	profile_stack=create_right_tab(right_tabs,"Perfil")
	profile_stack.add_theme_constant_override("separation",6)
	workflow_stack=create_right_tab(right_tabs,"Producción")
	advanced_stack=create_right_tab(right_tabs,"Avanzado")
	var work_stack: VBoxContainer=workflow_stack
	var profile_top_gap:=Control.new()
	profile_top_gap.custom_minimum_size=Vector2(0,10)
	profile_stack.add_child(profile_top_gap)
	var work_title := Label.new()
	work_title.text = "TU COMPAÑERO DE EQUIPO"
	work_title.add_theme_font_size_override("font_size",11)
	work_title.add_theme_color_override("font_color",Color("9fb4c8"))
	profile_stack.add_child(work_title)
	var quest_title:=Label.new()
	quest_title.text="TAREAS DE LOS AGENTES"
	quest_title.add_theme_font_size_override("font_size",11)
	quest_title.add_theme_color_override("font_color",Color("e7c879"))
	workflow_stack.add_child(quest_title)
	for spec in runtime_agent_specs:
		var activity:=Label.new()
		activity.text=str(spec["name"]).to_upper()+" · DISPONIBLE\nSin tarea activa"
		activity.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		activity.custom_minimum_size=Vector2(0,30)
		activity.add_theme_font_size_override("font_size",10)
		activity.add_theme_color_override("font_color",Color("b5bfc2"))
		activity.visible=["bitcoin","news","presenter","publisher"].has(str(spec["id"]))
		workflow_stack.add_child(activity)
		agent_activity_labels[str(spec["id"])]=activity
	var history_toggle:=Button.new()
	history_toggle.text="HISTORIAL DE TAREAS  ▸"
	workflow_stack.add_child(history_toggle)
	task_history_label=Label.new()
	task_history_label.name="Historial persistente de tareas"
	task_history_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	task_history_label.add_theme_font_size_override("font_size",10)
	task_history_label.add_theme_color_override("font_color",Color("b5bfc2"))
	task_history_label.visible=false
	workflow_stack.add_child(task_history_label)
	history_toggle.pressed.connect(func()->void:
		task_history_label.visible=not task_history_label.visible
		history_toggle.text="HISTORIAL DE TAREAS  ▾" if task_history_label.visible else "HISTORIAL DE TAREAS  ▸"
	)
	selection_label=Label.new()
	selection_label.text="Agente"
	selection_label.add_theme_font_size_override("font_size",22)
	selection_label.add_theme_color_override("font_color",Color("f0d4aa"))
	profile_stack.add_child(selection_label)
	status_label=Label.new()
	status_label.text="Disponible"
	status_label.add_theme_font_size_override("font_size",13)
	status_label.add_theme_color_override("font_color",Color("8ddd91"))
	profile_stack.add_child(status_label)
	agent_summary_label=Label.new()
	agent_summary_label.text="Especialidad del agente seleccionado."
	agent_summary_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	agent_summary_label.custom_minimum_size=Vector2(0,40)
	agent_summary_label.add_theme_font_size_override("font_size",12)
	agent_summary_label.add_theme_color_override("font_color",Color("c2ccd5"))
	profile_stack.add_child(agent_summary_label)
	current_task_label=Label.new()
	current_task_label.text="Elige una acción o habla con tu agente desde el chat."
	current_task_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	current_task_label.custom_minimum_size=Vector2(0,32)
	current_task_label.add_theme_font_size_override("font_size",11)
	current_task_label.add_theme_color_override("font_color",Color("b5bfc2"))
	profile_stack.add_child(current_task_label)
	clipper_progress_section=VBoxContainer.new()
	clipper_progress_section.name="Progreso de Clipper"
	clipper_progress_section.visible=false
	clipper_progress_section.add_theme_constant_override("separation",4)
	clipper_progress_bar=ProgressBar.new()
	clipper_progress_bar.min_value=0
	clipper_progress_bar.max_value=100
	clipper_progress_bar.show_percentage=true
	clipper_progress_bar.custom_minimum_size=Vector2(0,18)
	clipper_progress_section.add_child(clipper_progress_bar)
	clipper_progress_label=Label.new()
	clipper_progress_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	clipper_progress_label.add_theme_font_size_override("font_size",10)
	clipper_progress_label.add_theme_color_override("font_color",Color("b5bfc2"))
	clipper_progress_section.add_child(clipper_progress_label)
	profile_stack.add_child(clipper_progress_section)
	clip_preview_section=VBoxContainer.new()
	clip_preview_section.name="Vista previa de clips"
	clip_preview_section.visible=false
	clip_preview_section.add_theme_constant_override("separation",5)
	var preview_heading:=Label.new()
	preview_heading.text="CLIPS GENERADOS"
	preview_heading.add_theme_color_override("font_color",Color("e7c879"))
	preview_heading.add_theme_font_size_override("font_size",10)
	clip_preview_section.add_child(preview_heading)
	clip_preview_row=HBoxContainer.new()
	clip_preview_row.alignment=BoxContainer.ALIGNMENT_CENTER
	clip_preview_row.add_theme_constant_override("separation",7)
	clip_preview_section.add_child(clip_preview_row)
	profile_stack.add_child(clip_preview_section)
	profile_stack.move_child(selection_label,2)
	profile_stack.move_child(status_label,3)
	profile_stack.move_child(agent_summary_label,4)
	profile_stack.move_child(current_task_label,5)
	profile_stack.move_child(clipper_progress_section,6)
	profile_stack.move_child(clip_preview_section,7)
	task_heading_label = Label.new()
	task_heading_label.text="NUEVA TAREA"
	task_heading_label.add_theme_font_size_override("font_size",11)
	task_heading_label.add_theme_color_override("font_color",Color("e7c879"))
	advanced_stack.add_child(task_heading_label)
	var code_file_heading:=Label.new()
	code_file_heading.text="ARCHIVO DEL PROYECTO"
	code_file_heading.add_theme_font_size_override("font_size",11)
	code_file_heading.add_theme_color_override("font_color",Color("e7c879"))
	advanced_stack.add_child(code_file_heading)
	code_file_picker=OptionButton.new()
	code_file_picker.name="Archivo para el programador"
	code_file_picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	advanced_stack.add_child(code_file_picker)
	code_file_status=Label.new()
	code_file_status.text="El programador solo propondrá cambios en el archivo elegido."
	code_file_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	code_file_status.add_theme_font_size_override("font_size",10)
	code_file_status.add_theme_color_override("font_color",Color("9db2c5"))
	advanced_stack.add_child(code_file_status)
	task_input = TextEdit.new()
	task_input.name = "Instrucción"
	task_input.placeholder_text = "Escribe una tarea para Milo…"
	task_input.custom_minimum_size = Vector2(0,82)
	task_input.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	advanced_stack.add_child(task_input)
	manual_button = Button.new()
	manual_button.text = "Asignar tarea a Milo"
	manual_button.pressed.connect(submit_selected_task)
	advanced_stack.add_child(manual_button)
	apply_code_button=Button.new()
	apply_code_button.text="Revisar y aplicar propuesta"
	apply_code_button.visible=false
	apply_code_button.pressed.connect(ask_apply_code_proposal)
	advanced_stack.add_child(apply_code_button)
	apply_code_confirmation=ConfirmationDialog.new()
	apply_code_confirmation.title="Aplicar cambio propuesto"
	apply_code_confirmation.confirmed.connect(apply_code_proposal)
	hud_root.add_child(apply_code_confirmation)
	var divider:=HSeparator.new()
	advanced_stack.add_child(divider)
	var quick_title:=Label.new()
	quick_title.text="FLUJO RÁPIDO"
	quick_title.add_theme_font_size_override("font_size",11)
	quick_title.add_theme_color_override("font_color",Color("e7c879"))
	work_stack.add_child(quick_title)
	var scout_title:=Label.new()
	scout_title.text="SCOUT · CATÁLOGO DE VÍDEOS ABIERTOS"
	scout_title.add_theme_font_size_override("font_size",11)
	scout_title.add_theme_color_override("font_color",Color("e7c879"))
	work_stack.add_child(scout_title)
	var scout_info:=Label.new()
	scout_info.text="Busca metadatos de vídeos en Wikimedia Commons. No descarga archivos. Revisa la licencia y el original antes de producir."
	scout_info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	scout_info.add_theme_font_size_override("font_size",10)
	scout_info.add_theme_color_override("font_color",Color("b5bfc2"))
	work_stack.add_child(scout_info)
	scout_topic_input=LineEdit.new()
	scout_topic_input.placeholder_text="Tema · videojuegos, naturaleza…"
	scout_topic_input.text_submitted.connect(func(_text: String)->void: start_scout_search())
	work_stack.add_child(scout_topic_input)
	var scout_presets:=GridContainer.new()
	scout_presets.columns=2
	scout_presets.add_theme_constant_override("h_separation",5)
	scout_presets.add_theme_constant_override("v_separation",5)
	work_stack.add_child(scout_presets)
	for topic in ["Videojuegos","Naturaleza","Educación","Ciencia"]:
		var preset_button:=Button.new()
		preset_button.text=str(topic)
		preset_button.pressed.connect(start_scout_with_topic.bind(str(topic)))
		scout_presets.add_child(preset_button)
	var scout_button:=Button.new()
	scout_button.text="Buscar vídeos con licencia abierta"
	scout_button.pressed.connect(start_scout_search)
	work_stack.add_child(scout_button)
	var research_info:=Label.new()
	research_info.text="Noticias + Presentador crean un guion a partir del feed Bitcoin Optech. No depende del agente seleccionado."
	research_info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	research_info.add_theme_font_size_override("font_size",10)
	research_info.add_theme_color_override("font_color",Color("b5bfc2"))
	advanced_stack.add_child(research_info)
	research_focus_input=LineEdit.new()
	research_focus_input.placeholder_text="Enfoque del guion (opcional)"
	advanced_stack.add_child(research_focus_input)
	var research_button := Button.new()
	research_button.text = "Investigar y crear guion Bitcoin"
	research_button.pressed.connect(start_research)
	advanced_stack.add_child(research_button)
	var clipper_title:=Label.new()
	clipper_title.text="CLIPPER · PRODUCCIÓN LOCAL"
	clipper_title.add_theme_font_size_override("font_size",11)
	clipper_title.add_theme_color_override("font_color",Color("e7c879"))
	work_stack.add_child(clipper_title)
	var clipper_info:=Label.new()
	clipper_info.text="Procesa vídeos que tú hayas autorizado. Genera MP4 vertical 1080×1920, transcripción y subtítulos quemados."
	clipper_info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	clipper_info.add_theme_font_size_override("font_size",10)
	clipper_info.add_theme_color_override("font_color",Color("b5bfc2"))
	work_stack.add_child(clipper_info)
	var configure_clips:=Button.new()
	configure_clips.text="Configurar y crear clips…"
	configure_clips.pressed.connect(open_clipper_settings)
	work_stack.add_child(configure_clips)
	clip_folder_label=Label.new()
	clip_folder_label.text="La carpeta de salida se mostrará aquí al terminar."
	clip_folder_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	clip_folder_label.add_theme_font_size_override("font_size",9)
	clip_folder_label.add_theme_color_override("font_color",Color("9db2c5"))
	work_stack.add_child(clip_folder_label)
	clipper_open_results_button=Button.new()
	clipper_open_results_button.text="Abrir última carpeta de clips"
	clipper_open_results_button.disabled=true
	clipper_open_results_button.pressed.connect(open_clipper_results)
	work_stack.add_child(clipper_open_results_button)
	var publisher_title:=Label.new()
	publisher_title.text="PUBLISHER · BORRADORES Y APROBACIÓN"
	publisher_title.add_theme_font_size_override("font_size",11)
	publisher_title.add_theme_color_override("font_color",Color("e7c879"))
	work_stack.add_child(publisher_title)
	var publisher_info:=Label.new()
	publisher_info.text="Genera metadatos con Ollama y guarda el borrador en una cola local. Aprobar no sube el vídeo; requiere OAuth oficial configurado."
	publisher_info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	publisher_info.add_theme_font_size_override("font_size",10)
	publisher_info.add_theme_color_override("font_color",Color("b5bfc2"))
	work_stack.add_child(publisher_info)
	publisher_clip_picker=OptionButton.new()
	publisher_clip_picker.name="Vídeos preparados para Publisher"
	work_stack.add_child(publisher_clip_picker)
	var refresh_publisher_clips:=Button.new()
	refresh_publisher_clips.text="Actualizar biblioteca de clips"
	refresh_publisher_clips.pressed.connect(request_publisher_clips)
	work_stack.add_child(refresh_publisher_clips)
	publisher_language_input=LineEdit.new()
	publisher_language_input.text="es"
	publisher_language_input.placeholder_text="Idioma del borrador · es/en"
	work_stack.add_child(publisher_language_input)
	var prepare_youtube:=Button.new()
	prepare_youtube.text="Preparar para YouTube Shorts"
	prepare_youtube.pressed.connect(prepare_publisher_draft.bind("youtube_shorts"))
	work_stack.add_child(prepare_youtube)
	var prepare_tiktok:=Button.new()
	prepare_tiktok.text="Preparar para TikTok"
	prepare_tiktok.pressed.connect(prepare_publisher_draft.bind("tiktok"))
	work_stack.add_child(prepare_tiktok)
	publisher_queue_picker=OptionButton.new()
	publisher_queue_picker.name="Borradores de Publisher"
	work_stack.add_child(publisher_queue_picker)
	var refresh_publisher_queue:=Button.new()
	refresh_publisher_queue.text="Actualizar borradores"
	refresh_publisher_queue.pressed.connect(request_publisher_queue)
	work_stack.add_child(refresh_publisher_queue)
	var publisher_decisions:=HBoxContainer.new()
	work_stack.add_child(publisher_decisions)
	var approve_publisher:=Button.new()
	approve_publisher.text="Aprobar para publicación manual"
	approve_publisher.pressed.connect(decide_publisher_draft.bind("approve"))
	publisher_decisions.add_child(approve_publisher)
	var reject_publisher:=Button.new()
	reject_publisher.text="Rechazar"
	reject_publisher.pressed.connect(decide_publisher_draft.bind("reject"))
	publisher_decisions.add_child(reject_publisher)
	publisher_queue_label=Label.new()
	publisher_queue_label.text="La cola local aún no se ha consultado."
	publisher_queue_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	publisher_queue_label.add_theme_font_size_override("font_size",10)
	publisher_queue_label.add_theme_color_override("font_color",Color("b5bfc2"))
	work_stack.add_child(publisher_queue_label)
	phase_label = Label.new()
	phase_label.text = "Listo · Ollama local"
	phase_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	phase_label.add_theme_font_size_override("font_size",11)
	phase_label.add_theme_color_override("font_color",Color("9db2c5"))
	work_stack.add_child(phase_label)
	var result_divider:=HSeparator.new()
	work_stack.add_child(result_divider)
	result_meta_label=Label.new()
	result_meta_label.text="ÚLTIMO RESULTADO"
	result_meta_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	result_meta_label.add_theme_font_size_override("font_size",11)
	result_meta_label.add_theme_color_override("font_color",Color("e7c879"))
	work_stack.add_child(result_meta_label)
	result_output = TextEdit.new()
	result_output.name = "Resultado del agente"
	result_output.editable = false
	result_output.placeholder_text = "El resultado más reciente aparecerá aquí, con el agente que lo produjo."
	result_output.custom_minimum_size = Vector2(0,180)
	result_output.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	work_stack.add_child(result_output)
	var hint := Label.new()
	hint.text = "Guiones guardados en outputs/scripts · Clic en un personaje para seleccionarlo"
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size",10)
	hint.add_theme_color_override("font_color",Color("8c9b9d"))
	work_stack.add_child(hint)

	build_chat_hud(hud_root)
	build_agent_manager(hud_root)
	context_panel=PanelContainer.new()
	context_panel.name="Menú del agente"
	context_panel.custom_minimum_size=Vector2(245,148)
	context_panel.visible=false
	var context_style:=StyleBoxFlat.new()
	context_style.bg_color=Color(0.07,0.08,0.11,0.98)
	context_style.border_color=Color("d2a85f")
	context_style.set_border_width_all(2)
	context_style.set_corner_radius_all(4)
	context_style.content_margin_left=8
	context_style.content_margin_right=8
	context_style.content_margin_top=7
	context_style.content_margin_bottom=7
	context_panel.add_theme_stylebox_override("panel",context_style)
	hud_root.add_child(context_panel)
	var context_stack:=VBoxContainer.new()
	context_stack.add_theme_constant_override("separation",4)
	context_panel.add_child(context_stack)
	var context_title:=Label.new()
	context_title.name="Agente del menú"
	context_title.text="ACCIONES DEL AGENTE"
	context_title.add_theme_font_size_override("font_size",11)
	context_title.add_theme_color_override("font_color",Color("e7c879"))
	context_stack.add_child(context_title)
	var assign_button:=Button.new()
	assign_button.text="Asignar tarea…"
	assign_button.pressed.connect(_on_context_assign)
	context_stack.add_child(assign_button)
	var cafe_button:=Button.new()
	cafe_button.text="Mandar a por café"
	cafe_button.pressed.connect(_on_context_cafe)
	context_stack.add_child(cafe_button)
	var rest_button:=Button.new()
	rest_button.text="Mandar a descansar"
	rest_button.pressed.connect(_on_context_lounge)
	context_stack.add_child(rest_button)
	build_settings_overlay(hud_root)
	build_welcome_overlay(hud_root)
	get_viewport().size_changed.connect(update_hud_layout)
	update_hud_layout()
	update_selected_agent_card()
	if not welcome_seen:
		call_deferred("show_welcome_tour")

func apply_hud_theme(hud: Control) -> void:
	var theme:=Theme.new()
	theme.default_font_size=13
	theme.set_color("font_color","Label",Color("d7e0e9"))
	theme.set_color("font_hover_color","Button",Color("fff2d3"))
	theme.set_color("font_color","Button",Color("e5edf5"))
	var normal:=StyleBoxFlat.new()
	normal.bg_color=Color("172536",0.96)
	normal.border_color=Color("334a61")
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(6)
	normal.content_margin_left=10
	normal.content_margin_right=10
	normal.content_margin_top=5
	normal.content_margin_bottom=5
	var hovered:=normal.duplicate() as StyleBoxFlat
	hovered.bg_color=Color("22364a",0.98)
	hovered.border_color=Color("c28d52")
	var pressed:=normal.duplicate() as StyleBoxFlat
	pressed.bg_color=Color("304052",1.0)
	var disabled:=normal.duplicate() as StyleBoxFlat
	disabled.bg_color=Color("111a26",0.7)
	var focus:=normal.duplicate() as StyleBoxFlat
	focus.border_color=Color("e1b66c")
	theme.set_stylebox("normal","Button",normal)
	theme.set_stylebox("hover","Button",hovered)
	theme.set_stylebox("pressed","Button",pressed)
	theme.set_stylebox("disabled","Button",disabled)
	theme.set_stylebox("focus","Button",focus)
	hud.theme=theme

func create_right_tab(tabs: TabContainer, title: String) -> VBoxContainer:
	var scroll:=ScrollContainer.new()
	scroll.name=title
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	tabs.add_child(scroll)
	var stack:=VBoxContainer.new()
	stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation",9)
	scroll.add_child(stack)
	return stack

func show_workflow_section(section: String) -> void:
	if right_tabs==null:
		return
	right_tabs.current_tab=1
	match section:
		"scout":
			scout_topic_input.grab_focus()
		"clipper":
			request_local_videos()
			open_clipper_settings()
		"publisher":
			request_publisher_clips()
			request_publisher_queue()
			publisher_clip_picker.grab_focus()

func show_advanced_task() -> void:
	if right_tabs==null:
		return
	right_tabs.current_tab=2
	task_input.grab_focus()

func toggle_focus_mode() -> void:
	if not focus_mode_active:
		camera_fullscreen_before=get_window().mode==Window.MODE_FULLSCREEN
		if not camera_fullscreen_before: get_window().set_meta("previous_window_size",get_window().size)
		focus_mode_active=true
		get_window().mode=Window.MODE_FULLSCREEN
		work_panel_control.visible=false
		chat_panel.visible=false
		roster_panel.hide()
		settings_overlay.hide()
		welcome_overlay.hide()
	else:
		focus_mode_active=false
		work_panel_control.visible=true
		chat_panel.visible=true
		if not camera_fullscreen_before:
			get_window().mode=Window.MODE_WINDOWED
			get_window().size=get_window().get_meta("previous_window_size",Vector2i(1280,800))
	focus_mode_button.text="▣" if focus_mode_active else "⛶"
	focus_mode_button.tooltip_text="Salir de pantalla completa" if focus_mode_active else "Pantalla completa"
	update_hud_layout()

func setup_camera_controls(parent: HBoxContainer) -> void:
	for action in [["−","Alejar",Callable(self,"zoom_camera").bind(0.14)],["+","Acercar",Callable(self,"zoom_camera").bind(-0.14)],["⌖","Centrar vista",Callable(self,"center_camera")],["◎","Enfocar agente seleccionado",Callable(self,"focus_selected_agent")]]:
		var button:=Button.new()
		button.text=action[0]
		button.tooltip_text=action[1]
		button.custom_minimum_size=Vector2(32,34)
		button.pressed.connect(action[2])
		parent.add_child(button)

func zoom_camera(amount: float) -> void:
	camera_zoom=clampf(camera_zoom+amount,0.72,1.48)
	update_camera_transform()

func center_camera() -> void:
	camera_focus_point=Vector3(0,1.0,-0.2)
	camera_zoom=1.0
	update_camera_transform()

func focus_selected_agent() -> void:
	for agent in agents:
		if str(agent["id"])==selected_agent_id and bool(agent.get("active",true)):
			camera_focus_point=agent["actor"].global_position+Vector3(0,1.0,0)
			update_camera_transform()
			return

func update_camera_transform() -> void:
	if camera==null: return
	camera.global_position=camera_focus_point+camera_home_offset*camera_zoom
	camera.look_at(camera_focus_point,Vector3.UP)
	update_hud_layout()

func load_ui_preferences() -> void:
	if not FileAccess.file_exists("user://ui_preferences.json"):
		return
	var file:=FileAccess.open("user://ui_preferences.json",FileAccess.READ)
	if file==null:
		return
	var parsed: Variant=JSON.parse_string(file.get_as_text())
	if typeof(parsed)!=TYPE_DICTIONARY:
		return
	ui_scale_factor=clampf(float(parsed.get("ui_scale",1.0)),0.85,1.25)
	welcome_seen=bool(parsed.get("welcome_seen",false))
	var size_value: Variant=parsed.get("window_size",[])
	if typeof(size_value)==TYPE_ARRAY and size_value.size()==2:
		var saved_size:=Vector2i(int(size_value[0]),int(size_value[1]))
		if saved_size.x>=1120 and saved_size.y>=700:
			get_window().size=saved_size

func save_ui_preferences() -> void:
	var window_size:=get_window().size
	var data={"ui_scale":ui_scale_factor,"welcome_seen":welcome_seen,"window_size":[window_size.x,window_size.y]}
	var file:=FileAccess.open("user://ui_preferences.json",FileAccess.WRITE)
	if file==null:
		return
	file.store_string(JSON.stringify(data))
	file.flush()

func _on_ui_scale_changed(value: float) -> void:
	ui_scale_factor=snappedf(value,0.05)
	get_tree().root.content_scale_factor=ui_scale_factor
	resize_modal_panels()
	save_ui_preferences()

func resize_modal_panels() -> void:
	if settings_overlay!=null:
		var settings_panel:=settings_overlay.get_node_or_null("Ventana de ajustes") as Control
		if settings_panel!=null:
			var settings_size:=Vector2(860,580)/ui_scale_factor
			settings_panel.offset_left=-settings_size.x*0.5
			settings_panel.offset_top=-settings_size.y*0.5
			settings_panel.offset_right=settings_size.x*0.5
			settings_panel.offset_bottom=settings_size.y*0.5
			settings_panel.custom_minimum_size=settings_size
	if welcome_overlay!=null:
		var welcome_panel:=welcome_overlay.get_node_or_null("Guía de inicio") as Control
		if welcome_panel!=null:
			var welcome_size:=Vector2(660,450)/ui_scale_factor
			welcome_panel.offset_left=-welcome_size.x*0.5
			welcome_panel.offset_top=-welcome_size.y*0.5
			welcome_panel.offset_right=welcome_size.x*0.5
			welcome_panel.offset_bottom=welcome_size.y*0.5
			welcome_panel.custom_minimum_size=welcome_size

func _on_resolution_selected(index: int) -> void:
	var sizes: Array[Vector2i]=[Vector2i(1280,800),Vector2i(1600,900),Vector2i(1920,1080)]
	if index<0 or index>=sizes.size():
		return
	get_window().size=sizes[index]
	update_hud_layout()
	save_ui_preferences()

func build_settings_overlay(hud: Control) -> void:
	settings_overlay=Control.new()
	settings_overlay.name="Ajustes · modal"
	settings_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	settings_overlay.mouse_filter=Control.MOUSE_FILTER_STOP
	settings_overlay.visible=false
	hud.add_child(settings_overlay)
	var shade:=ColorRect.new()
	shade.color=Color(0.008,0.015,0.025,0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	settings_overlay.add_child(shade)
	var panel:=PanelContainer.new()
	panel.name="Ventana de ajustes"
	panel.set_anchors_preset(Control.PRESET_CENTER)
	var settings_size:=Vector2(860,580)/ui_scale_factor
	panel.offset_left=-settings_size.x*0.5
	panel.offset_top=-settings_size.y*0.5
	panel.offset_right=settings_size.x*0.5
	panel.offset_bottom=settings_size.y*0.5
	panel.custom_minimum_size=settings_size
	panel.add_theme_stylebox_override("panel",make_panel_style(Color("111c2a",0.98),Color("bc8955")))
	settings_overlay.add_child(panel)
	var main_stack:=VBoxContainer.new()
	main_stack.add_theme_constant_override("separation",10)
	panel.add_child(main_stack)
	var header:=HBoxContainer.new()
	main_stack.add_child(header)
	var heading_stack:=VBoxContainer.new()
	heading_stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	header.add_child(heading_stack)
	var title:=Label.new()
	title.text="Ajustes"
	title.add_theme_font_size_override("font_size",21)
	title.add_theme_color_override("font_color",Color("f0d4aa"))
	heading_stack.add_child(title)
	var subtitle:=Label.new()
	subtitle.text="Preferencias del espacio de trabajo"
	subtitle.add_theme_font_size_override("font_size",10)
	subtitle.add_theme_color_override("font_color",Color("9fb4c8"))
	heading_stack.add_child(subtitle)
	var close_button:=Button.new()
	close_button.text="Cerrar  ×"
	close_button.pressed.connect(func()->void: settings_overlay.hide())
	header.add_child(close_button)
	var divider:=HSeparator.new()
	main_stack.add_child(divider)
	var body:=HBoxContainer.new()
	body.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation",12)
	main_stack.add_child(body)
	var category_panel:=PanelContainer.new()
	category_panel.custom_minimum_size=Vector2(196,0)
	category_panel.add_theme_stylebox_override("panel",make_panel_style(Color("0b1420",0.82),Color("263b51")))
	body.add_child(category_panel)
	var categories:=VBoxContainer.new()
	categories.add_theme_constant_override("separation",5)
	category_panel.add_child(categories)
	settings_category_buttons.clear()
	for category in ["General","Apariencia","Oficina","Agentes","Inteligencia artificial","Integraciones","Almacenamiento","Cuenta","Avanzado"]:
		var button:=Button.new()
		button.text=str(category)
		button.alignment=HORIZONTAL_ALIGNMENT_LEFT
		button.toggle_mode=true
		button.pressed.connect(show_settings_category.bind(str(category)))
		categories.add_child(button)
		settings_category_buttons[str(category)]=button
	var content_panel:=PanelContainer.new()
	content_panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	content_panel.size_flags_vertical=Control.SIZE_EXPAND_FILL
	content_panel.add_theme_stylebox_override("panel",make_panel_style(Color("0b1420",0.55),Color("263b51")))
	body.add_child(content_panel)
	var content_scroll:=ScrollContainer.new()
	content_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	content_panel.add_child(content_scroll)
	settings_content=VBoxContainer.new()
	settings_content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	settings_content.add_theme_constant_override("separation",10)
	content_scroll.add_child(settings_content)
	show_settings_category("General")

func make_panel_style(background: Color,border: Color) -> StyleBoxFlat:
	var style:=StyleBoxFlat.new()
	style.bg_color=background
	style.border_color=border
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	style.content_margin_left=12
	style.content_margin_right=12
	style.content_margin_top=10
	style.content_margin_bottom=10
	return style

func add_settings_heading(text: String) -> void:
	var heading:=Label.new()
	heading.text=text
	heading.add_theme_font_size_override("font_size",18)
	heading.add_theme_color_override("font_color",Color("f0d4aa"))
	settings_content.add_child(heading)

func add_settings_text(text: String,muted := true) -> void:
	var label:=Label.new()
	label.text=text
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size",12)
	label.add_theme_color_override("font_color",Color("aebdca") if muted else Color("e2c17e"))
	settings_content.add_child(label)

func add_coming_soon(text: String) -> void:
	var button:=Button.new()
	button.text=text+"  ·  Próximamente"
	button.disabled=true
	button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	settings_content.add_child(button)

func show_settings() -> void:
	if focus_mode_active:
		toggle_focus_mode()
	settings_overlay.show()
	settings_overlay.move_to_front()
	show_settings_category(settings_category)

func show_settings_category(category: String) -> void:
	settings_category=category
	for child in settings_content.get_children():
		settings_content.remove_child(child)
		child.queue_free()
	for key in settings_category_buttons:
		var button: Button=settings_category_buttons[key]
		button.button_pressed=str(key)==category
	match category:
		"General":
			add_settings_heading("General")
			add_settings_text("La interfaz está disponible en español en esta versión. La selección de idioma y las notificaciones de escritorio aún no están implementadas.")
			add_coming_soon("Idioma")
			add_coming_soon("Inicio automático")
			add_coming_soon("Notificaciones")
			add_settings_text("Las propuestas de código solicitan confirmación y Publisher mantiene los borradores en espera de tu decisión.",false)
		"Apariencia":
			add_settings_heading("Apariencia")
			add_settings_text("Los cambios de resolución y escala se guardan localmente en este perfil.")
			var resolution_label:=Label.new()
			resolution_label.text="Resolución de ventana"
			settings_content.add_child(resolution_label)
			resolution_picker=OptionButton.new()
			for size in ["1280 × 800","1600 × 900","1920 × 1080"]:
				resolution_picker.add_item(size)
			var current_size:=get_window().size
			var sizes: Array[Vector2i]=[Vector2i(1280,800),Vector2i(1600,900),Vector2i(1920,1080)]
			for i in range(sizes.size()):
				if sizes[i]==current_size:
					resolution_picker.select(i)
			resolution_picker.item_selected.connect(_on_resolution_selected)
			settings_content.add_child(resolution_picker)
			var scale_row:=HBoxContainer.new()
			settings_content.add_child(scale_row)
			var scale_label:=Label.new()
			scale_label.text="Escala de interfaz"
			scale_label.custom_minimum_size=Vector2(130,0)
			scale_row.add_child(scale_label)
			var scale_slider:=HSlider.new()
			scale_slider.min_value=0.85
			scale_slider.max_value=1.25
			scale_slider.step=0.05
			scale_slider.value=ui_scale_factor
			scale_slider.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			scale_slider.value_changed.connect(_on_ui_scale_changed)
			scale_row.add_child(scale_slider)
			add_settings_text("Tema oscuro activo. El tema claro y otros ajustes visuales estarán disponibles cuando se completen sus estilos.")
			add_coming_soon("Tema claro")
		"Oficina":
			add_settings_heading("Personalización de oficina")
			add_settings_text("La oficina actual conserva sus muebles, materiales e iluminación. El catálogo modular de paredes, suelo y decoración se prepara como fase posterior.")
			for preset in ["Japonesa","Cyberpunk","Futurista","Gaming","Minimalista","Retro","Lujo"]:
				add_coming_soon("Estilo "+preset)
		"Agentes":
			add_settings_heading("Agentes")
			add_settings_text("Gestiona los perfiles locales y sus instrucciones. Los seis puestos de la oficina se reutilizan; las capacidades siguen separadas de los perfiles visuales.")
			var manage_agents:=Button.new()
			manage_agents.text="Abrir gestor de agentes"
			manage_agents.pressed.connect(close_settings_and_open_roster)
			settings_content.add_child(manage_agents)
			add_coming_soon("Cambiar skins y vestuario")
		"Inteligencia artificial":
			add_settings_heading("Inteligencia artificial")
			add_settings_text("Proveedor local configurado: Ollama\nModelo usado por esta versión: qwen3:4b-instruct\nLas tareas de vídeo usan Faster-Whisper small local.",false)
			add_coming_soon("Selector de modelos por tarea")
			add_coming_soon("Proveedor externo opcional")
		"Integraciones":
			add_settings_heading("Integraciones")
			add_settings_text("Publisher prepara borradores de YouTube Shorts y TikTok. OAuth, subida y métricas aún no están conectados.")
			var drafts_button:=Button.new()
			drafts_button.text="Abrir borradores de Publisher"
			drafts_button.pressed.connect(close_settings_and_open_publisher)
			settings_content.add_child(drafts_button)
			add_coming_soon("Discord")
		"Almacenamiento":
			add_settings_heading("Almacenamiento")
			var root:=find_workspace_path()
			add_settings_text("Proyecto\n"+root)
			add_settings_text("Vídeos locales\n"+root.path_join("inputs/authorized_videos"))
			add_settings_text("Clips y proyectos\n"+root.path_join("outputs/projects"))
			add_settings_text("Datos de la aplicación\n"+OS.get_user_data_dir())
		"Cuenta":
			add_settings_heading("Cuenta")
			add_settings_text("PIXEL AGENTS funciona de forma local y no usa una cuenta sincronizada en esta versión.")
			add_coming_soon("Perfil y preferencias en la nube")
			add_coming_soon("Planes y contenido premium")
		"Avanzado":
			add_settings_heading("Diagnóstico")
			add_settings_text("Servicio local\n"+connection_label.text+"\nAPI: 127.0.0.1:8766\nModelo: qwen3:4b-instruct")
			var diagnose:=Button.new()
			diagnose.text="Comprobar conexión local"
			diagnose.pressed.connect(request_status)
			settings_content.add_child(diagnose)
			add_settings_text("Los registros detallados están en el historial de tareas. Los agentes no ejecutan comandos arbitrarios.")

func close_settings_and_open_roster() -> void:
	settings_overlay.hide()
	roster_panel.show()
	request_agent_roster()

func close_settings_and_open_publisher() -> void:
	settings_overlay.hide()
	if right_tabs!=null:
		right_tabs.current_tab=1
	request_publisher_clips()
	request_publisher_queue()

func build_welcome_overlay(hud: Control) -> void:
	welcome_overlay=Control.new()
	welcome_overlay.name="Bienvenida y guía"
	welcome_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	welcome_overlay.mouse_filter=Control.MOUSE_FILTER_STOP
	welcome_overlay.visible=false
	hud.add_child(welcome_overlay)
	var shade:=ColorRect.new()
	shade.color=Color(0.008,0.015,0.025,0.76)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	welcome_overlay.add_child(shade)
	var panel:=PanelContainer.new()
	panel.name="Guía de inicio"
	panel.set_anchors_preset(Control.PRESET_CENTER)
	var welcome_size:=Vector2(660,450)/ui_scale_factor
	panel.offset_left=-welcome_size.x*0.5
	panel.offset_top=-welcome_size.y*0.5
	panel.offset_right=welcome_size.x*0.5
	panel.offset_bottom=welcome_size.y*0.5
	panel.custom_minimum_size=welcome_size
	panel.add_theme_stylebox_override("panel",make_panel_style(Color("111c2a",0.98),Color("bc8955")))
	welcome_overlay.add_child(panel)
	var stack:=VBoxContainer.new()
	stack.add_theme_constant_override("separation",12)
	panel.add_child(stack)
	var brand:=Label.new()
	brand.text="PIXEL AGENTS · PRIMEROS PASOS"
	brand.add_theme_font_size_override("font_size",11)
	brand.add_theme_color_override("font_color",Color("e1b66c"))
	stack.add_child(brand)
	welcome_title_label=Label.new()
	welcome_title_label.add_theme_font_size_override("font_size",22)
	welcome_title_label.add_theme_color_override("font_color",Color("f0d4aa"))
	stack.add_child(welcome_title_label)
	welcome_body_label=Label.new()
	welcome_body_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	welcome_body_label.size_flags_vertical=Control.SIZE_EXPAND_FILL
	welcome_body_label.add_theme_font_size_override("font_size",14)
	welcome_body_label.add_theme_color_override("font_color",Color("c2ccd5"))
	stack.add_child(welcome_body_label)
	var footer:=HBoxContainer.new()
	stack.add_child(footer)
	var skip:=Button.new()
	skip.text="Omitir guía"
	skip.pressed.connect(close_welcome_tour)
	footer.add_child(skip)
	var spacer:=Control.new()
	spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)
	welcome_next_button=Button.new()
	welcome_next_button.text="Siguiente"
	welcome_next_button.pressed.connect(next_welcome_page)
	footer.add_child(welcome_next_button)

func show_welcome_tour() -> void:
	if welcome_overlay==null:
		return
	welcome_page_index=0
	update_welcome_page()
	welcome_overlay.show()
	welcome_overlay.move_to_front()

func update_welcome_page() -> void:
	var pages: Array[Dictionary]=[
		{"title":"Tu oficina, tu equipo","body":"PIXEL AGENTS conecta una oficina 3D con agentes locales. Selecciona un personaje para ver su especialidad y actividad."},
		{"title":"Conoce a los agentes","body":"Scout busca fuentes abiertas. Clipper procesa vídeos locales que tienes autorización para usar. Publisher crea borradores y los deja pendientes de aprobación."},
		{"title":"Asigna y revisa tareas","body":"Usa los botones del perfil, las pestañas de Producción y el chat inferior. Los resultados y estados se registran en el historial de tareas."},
		{"title":"Modelo local","body":"La oficina necesita el servicio Ollama con qwen3:4b-instruct. Los ajustes muestran el estado y las dependencias activas; las opciones aún no conectadas están marcadas como próximamente."}
	]
	var page: Dictionary=pages[clampi(welcome_page_index,0,pages.size()-1)]
	welcome_title_label.text=str(page["title"])
	welcome_body_label.text=str(page["body"])
	welcome_next_button.text="Empezar" if welcome_page_index>=pages.size()-1 else "Siguiente"

func next_welcome_page() -> void:
	if welcome_page_index>=3:
		close_welcome_tour()
		return
	welcome_page_index+=1
	update_welcome_page()

func close_welcome_tour() -> void:
	welcome_seen=true
	welcome_overlay.hide()
	save_ui_preferences()

func build_chat_hud(hud: Control) -> void:
	chat_panel=PanelContainer.new()
	chat_panel.name="Chat de agentes"
	chat_panel.anchor_left=0.08
	chat_panel.anchor_top=1.0
	chat_panel.anchor_right=0.65
	chat_panel.anchor_bottom=1.0
	chat_panel.offset_top=-222
	chat_panel.offset_bottom=-18
	chat_panel.custom_minimum_size=Vector2(0,204)
	var style:=StyleBoxFlat.new()
	style.bg_color=Color(0.035,0.05,0.075,0.94)
	style.border_color=Color("334a61")
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left=10
	style.content_margin_right=10
	style.content_margin_top=7
	style.content_margin_bottom=7
	chat_panel.add_theme_stylebox_override("panel",style)
	hud.add_child(chat_panel)
	var stack:=VBoxContainer.new()
	stack.add_theme_constant_override("separation",4)
	chat_panel.add_child(stack)
	var title:=Label.new()
	title.text="HABLA CON TU AGENTE · "+agent_display_name(selected_agent_id)
	title.add_theme_font_size_override("font_size",11)
	title.add_theme_color_override("font_color",Color("e7c879"))
	stack.add_child(title)
	chat_transcript=RichTextLabel.new()
	chat_transcript.name="Conversación con el agente"
	chat_transcript.bbcode_enabled=false
	chat_transcript.scroll_following=true
	chat_transcript.size_flags_vertical=Control.SIZE_EXPAND_FILL
	chat_transcript.custom_minimum_size=Vector2(0,72)
	chat_transcript.add_theme_font_size_override("normal_font_size",11)
	chat_transcript.add_theme_color_override("default_color",Color("d6dfdf"))
	stack.add_child(chat_transcript)
	chat_quick_actions=HBoxContainer.new()
	chat_quick_actions.add_theme_constant_override("separation",5)
	stack.add_child(chat_quick_actions)
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",6)
	stack.add_child(row)
	var attach_button:=Button.new()
	attach_button.text="＋"
	attach_button.tooltip_text="Adjuntar archivos · Próximamente"
	attach_button.disabled=true
	attach_button.custom_minimum_size=Vector2(38,36)
	row.add_child(attach_button)
	chat_input=LineEdit.new()
	chat_input.placeholder_text="Escribe a "+str(get_agent_spec(selected_agent_id).get("name","Milo"))+"…"
	chat_input.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	chat_input.custom_minimum_size=Vector2(0,36)
	chat_input.text_submitted.connect(func(_text: String)->void: submit_chat_message())
	row.add_child(chat_input)
	var send:=Button.new()
	send.text="Enviar"
	send.custom_minimum_size=Vector2(90,36)
	send.pressed.connect(submit_chat_message)
	row.add_child(send)
	chat_hint=Label.new()
	chat_hint.text="Conversación local con el agente seleccionado"
	chat_hint.add_theme_font_size_override("font_size",9)
	chat_hint.add_theme_color_override("font_color",Color("9db2c5"))
	stack.add_child(chat_hint)
	build_clipper_dialog()
	update_contextual_actions()

func build_clipper_dialog() -> void:
	clipper_dialog=ConfirmationDialog.new()
	clipper_dialog.title="Clipper · crear clips"
	style_clipper_window(clipper_dialog)
	clipper_dialog.dialog_text=""
	clipper_dialog.ok_button_text="Generar clips"
	clipper_dialog.confirmed.connect(start_clipper)
	var form:=VBoxContainer.new()
	form.custom_minimum_size=Vector2(630,0)
	form.add_theme_constant_override("separation",10)
	var source_heading:=Label.new()
	source_heading.text="1 · VÍDEO DE ENTRADA"
	source_heading.add_theme_color_override("font_color",Color("e7c879"))
	source_heading.add_theme_font_size_override("font_size",13)
	form.add_child(source_heading)
	var choose_source:=Button.new()
	choose_source.text="Seleccionar vídeo…"
	choose_source.pressed.connect(open_clipper_source)
	form.add_child(choose_source)
	var source_card:=PanelContainer.new()
	var source_style:=StyleBoxFlat.new()
	source_style.bg_color=Color("171d27")
	source_style.border_color=Color("b97947")
	source_style.set_border_width_all(1)
	source_style.set_corner_radius_all(6)
	source_style.content_margin_left=12
	source_style.content_margin_right=12
	source_style.content_margin_top=10
	source_style.content_margin_bottom=10
	source_card.add_theme_stylebox_override("panel",source_style)
	clip_source_label=Label.new()
	clip_source_label.text="Todavía no has seleccionado ningún vídeo."
	clip_source_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	clip_source_label.add_theme_font_size_override("font_size",14)
	clip_source_label.add_theme_color_override("font_color",Color("f2eee4"))
	source_card.add_child(clip_source_label)
	form.add_child(source_card)
	var source_hint:=Label.new()
	source_hint.text="Vídeo autorizado · MP4, MOV, MKV, WEBM, AVI o M4V · máximo 1,5 GB. Si eliges uno externo se copia al proyecto; si ya está allí, no se duplica."
	source_hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	source_hint.add_theme_color_override("font_color",Color("b5bfc2"))
	source_hint.add_theme_font_size_override("font_size",11)
	form.add_child(source_hint)
	form.add_child(HSeparator.new())
	var settings_heading:=Label.new()
	settings_heading.text="2 · CANTIDAD Y DURACIÓN"
	settings_heading.add_theme_color_override("font_color",Color("e7c879"))
	settings_heading.add_theme_font_size_override("font_size",13)
	form.add_child(settings_heading)
	var settings_row:=HBoxContainer.new()
	settings_row.add_theme_constant_override("separation",20)
	var count_column:=VBoxContainer.new()
	var count_label:=Label.new()
	count_label.text="Número de clips (1–3)"
	count_column.add_child(count_label)
	clip_count_picker=OptionButton.new()
	for count in range(1,4): clip_count_picker.add_item(str(count),count)
	clip_count_picker.select(2)
	clip_count_picker.item_selected.connect(func(_index:int)->void: update_clipper_summary())
	count_column.add_child(clip_count_picker)
	settings_row.add_child(count_column)
	var duration_column:=VBoxContainer.new()
	var duration_label:=Label.new()
	duration_label.text="Duración de cada clip"
	duration_column.add_child(duration_label)
	clip_duration_picker=OptionButton.new()
	for duration in [15,20,30]: clip_duration_picker.add_item("%d segundos" % duration,duration)
	clip_duration_picker.select(2)
	clip_duration_picker.item_selected.connect(func(_index:int)->void: update_clipper_summary())
	duration_column.add_child(clip_duration_picker)
	settings_row.add_child(duration_column)
	form.add_child(settings_row)
	var settings_hint:=Label.new()
	settings_hint.text="Elige cuántos clips quieres. Cada uno mostrará un momento distinto; la duración se aplica a cada clip."
	settings_hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	settings_hint.add_theme_color_override("font_color",Color("b5bfc2"))
	settings_hint.add_theme_font_size_override("font_size",11)
	form.add_child(settings_hint)
	form.add_child(HSeparator.new())
	var language_heading:=Label.new()
	language_heading.text="3 · IDIOMA DE LOS SUBTÍTULOS"
	language_heading.add_theme_color_override("font_color",Color("e7c879"))
	language_heading.add_theme_font_size_override("font_size",13)
	form.add_child(language_heading)
	var language_row:=HBoxContainer.new()
	clip_language_es=CheckBox.new()
	clip_language_es.text="Español"
	clip_language_es.button_pressed=true
	clip_language_es.toggled.connect(func(_pressed:bool)->void: update_clipper_summary())
	language_row.add_child(clip_language_es)
	clip_language_en=CheckBox.new()
	clip_language_en.text="Inglés"
	clip_language_en.toggled.connect(func(_pressed:bool)->void: update_clipper_summary())
	language_row.add_child(clip_language_en)
	form.add_child(language_row)
	form.add_child(HSeparator.new())
	var output_heading:=Label.new()
	output_heading.text="DESTINO DE LOS RESULTADOS"
	output_heading.add_theme_color_override("font_color",Color("e7c879"))
	output_heading.add_theme_font_size_override("font_size",13)
	form.add_child(output_heading)
	var output_row:=HBoxContainer.new()
	var choose_output:=Button.new()
	choose_output.text="Elegir carpeta…"
	choose_output.pressed.connect(open_clipper_output)
	output_row.add_child(choose_output)
	var default_output:=Button.new()
	default_output.text="Usar carpeta del proyecto"
	default_output.pressed.connect(reset_clipper_output)
	output_row.add_child(default_output)
	form.add_child(output_row)
	clipper_summary_label=Label.new()
	clipper_summary_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	clipper_summary_label.add_theme_font_size_override("font_size",11)
	form.add_child(clipper_summary_label)
	var scroll:=ScrollContainer.new()
	scroll.custom_minimum_size=Vector2(630,430)
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.add_child(form)
	var content_panel:=PanelContainer.new()
	var content_style:=StyleBoxFlat.new()
	content_style.bg_color=Color("111720")
	content_style.border_color=Color("76502f")
	content_style.set_border_width_all(1)
	content_style.set_corner_radius_all(6)
	content_style.content_margin_left=12
	content_style.content_margin_right=12
	content_style.content_margin_top=10
	content_style.content_margin_bottom=10
	content_panel.add_theme_stylebox_override("panel",content_style)
	content_panel.add_child(scroll)
	clipper_dialog.add_child(content_panel)
	add_child(clipper_dialog)
	clipper_generate_button=clipper_dialog.get_ok_button()
	clipper_generate_button.text="Generar clips"
	clipper_generate_button.disabled=true
	clipper_generate_button.pressed.connect(func()->void: clipper_dialog.hide())
	clipper_file_dialog=FileDialog.new()
	clipper_file_dialog.title="Seleccionar vídeo local"
	style_clipper_window(clipper_file_dialog)
	clipper_file_dialog.mode_overrides_title=false
	clipper_file_dialog.file_mode=FileDialog.FILE_MODE_OPEN_FILE
	clipper_file_dialog.access=FileDialog.ACCESS_FILESYSTEM
	clipper_file_dialog.dialog_hide_on_ok=true
	clipper_file_dialog.ok_button_text="Seleccionar vídeo"
	clipper_file_dialog.cancel_button_text="Cancelar"
	clipper_file_dialog.add_filter("*.mp4, *.mov, *.mkv, *.webm, *.avi, *.m4v ; Vídeos")
	clipper_file_dialog.file_selected.connect(import_clipper_source)
	add_child(clipper_file_dialog)
	clipper_output_dialog=FileDialog.new()
	clipper_output_dialog.title="Seleccionar carpeta para guardar los clips"
	style_clipper_window(clipper_output_dialog)
	clipper_output_dialog.mode_overrides_title=false
	clipper_output_dialog.file_mode=FileDialog.FILE_MODE_OPEN_DIR
	clipper_output_dialog.access=FileDialog.ACCESS_FILESYSTEM
	clipper_output_dialog.dialog_hide_on_ok=true
	clipper_output_dialog.ok_button_text="Usar esta carpeta"
	clipper_output_dialog.cancel_button_text="Cancelar"
	clipper_output_dialog.dir_selected.connect(set_clipper_output)
	add_child(clipper_output_dialog)
	update_clipper_summary()

func style_clipper_window(window: Window) -> void:
	var window_style:=StyleBoxFlat.new()
	window_style.bg_color=Color("151a22")
	window_style.border_color=Color("b97947")
	window_style.set_border_width_all(2)
	window_style.set_corner_radius_all(7)
	window.add_theme_stylebox_override("embedded_border",window_style)
	window.add_theme_stylebox_override("embedded_focused",window_style)
	window.add_theme_stylebox_override("embedded_unfocused",window_style)

func update_clipper_summary() -> void:
	if clipper_summary_label==null:
		return
	var clip_count:=clip_count_picker.get_item_id(clip_count_picker.selected) if clip_count_picker!=null else 3
	var clip_duration:=clip_duration_picker.get_item_id(clip_duration_picker.selected) if clip_duration_picker!=null else 30
	var selected_languages:=PackedStringArray()
	if clip_language_es!=null and clip_language_es.button_pressed:
		selected_languages.append("español")
	if clip_language_en!=null and clip_language_en.button_pressed:
		selected_languages.append("inglés")
	var output_path:=clipper_selected_output_directory if not clipper_selected_output_directory.is_empty() else (clipper_output_directory if not clipper_output_directory.is_empty() else "outputs/projects dentro de Pixel Agents")
	var clip_quantity: String="1 clip" if clip_count==1 else "%d clips" % clip_count
	var clip_verb: String="Se generará" if clip_count==1 else "Se generarán"
	clipper_summary_label.text="%s %s de %d segundos · %s.\nCada clip tendrá subtítulos en el idioma elegido.\nSe guardarán en:\n%s" % [clip_verb,clip_quantity,clip_duration,", ".join(selected_languages) if not selected_languages.is_empty() else "elige al menos un idioma",output_path]
	if clipper_generate_button!=null:
		clipper_generate_button.disabled=clipper_source_path.is_empty() or selected_languages.is_empty()

func import_clipper_source(path: String) -> void:
	clipper_file_dialog.hide()
	var extension:=path.get_extension().to_lower()
	if not ["mp4","mov","mkv","webm","avi","m4v"].has(extension):
		show_clip_notice("Formato no admitido. Elige MP4, MOV, MKV, WEBM, AVI o M4V.")
		return
	if clipper_source_directory.is_empty():
		show_clip_notice("No se pudo obtener la carpeta de vídeos del proyecto. Actualiza la lista de Clipper.")
		return
	var source:=FileAccess.open(path,FileAccess.READ)
	if source==null or source.get_length()>1500000000:
		show_clip_notice("No se pudo leer el vídeo o supera el límite de 1,5 GB.")
		return
	var source_size:=source.get_length()
	var normalized_source:=path.replace("\\","/").to_lower()
	var authorized_path:=clipper_source_directory.path_join(path.get_file())
	var normalized_authorized:=authorized_path.replace("\\","/").to_lower()
	if normalized_source==normalized_authorized:
		source.close()
		clipper_source_path=path
		clip_source_label.text=path.get_file()+" · ya está en la carpeta del proyecto"
		clip_folder_label.text="Vídeo listo para procesar: "+path.get_file()
		show_clip_notice("Vídeo seleccionado. No hace falta copiarlo de nuevo.")
		update_clipper_summary()
		return
	var destination_name:=path.get_file()
	var destination_path:=clipper_source_directory.path_join(destination_name)
	var copy_index:=2
	while FileAccess.file_exists(destination_path):
		destination_name=path.get_basename().get_file()+"_"+str(copy_index)+"."+extension
		destination_path=clipper_source_directory.path_join(destination_name)
		copy_index+=1
	var destination:=FileAccess.open(destination_path,FileAccess.WRITE)
	if destination==null:
		show_clip_notice("No se pudo copiar a la carpeta autorizada: "+clipper_source_directory)
		return
	var copied_bytes:=0
	while source.get_position()<source_size:
		var chunk:=source.get_buffer(mini(1048576,source_size-source.get_position()))
		if chunk.is_empty(): break
		destination.store_buffer(chunk)
		copied_bytes+=chunk.size()
	var written_size:=destination.get_length()
	source.close()
	destination.close()
	if copied_bytes!=source_size or written_size!=source_size:
		DirAccess.remove_absolute(destination_path)
		show_clip_notice("La copia del vídeo quedó incompleta. Inténtalo de nuevo.")
		return
	clipper_source_path=destination_path
	clip_source_label.text=path.get_file()
	clip_folder_label.text="Vídeo listo para procesar: "+path.get_file()
	show_clip_notice("Vídeo copiado y listo para procesar.")
	update_clipper_summary()

func open_clipper_output() -> void:
	if not clipper_selected_output_directory.is_empty():
		clipper_output_dialog.current_dir=clipper_selected_output_directory
	clipper_output_dialog.popup_centered_ratio(0.62)

func set_clipper_output(path: String) -> void:
	clipper_selected_output_directory=path
	update_clipper_summary()
	show_clip_notice("Los clips se guardarán en: "+path)

func reset_clipper_output() -> void:
	clipper_selected_output_directory=clipper_output_directory
	update_clipper_summary()

func show_clip_notice(message: String) -> void:
	if phase_label!=null: phase_label.text=message

func update_contextual_actions() -> void:
	if chat_quick_actions==null: return
	for child in chat_quick_actions.get_children():
		chat_quick_actions.remove_child(child)
		child.queue_free()
	var actions: Array[Dictionary]=[]
	match selected_agent_id:
		"news": actions=[{"label":"⌕ Investigar", "call":Callable(self,"show_workflow_section").bind("scout")},{"label":"✎ Crear guion", "call":Callable(self,"show_advanced_task")}]
		"presenter": actions=[{"label":"✂ Configurar clips", "call":Callable(self,"open_clipper_settings")}]
		"publisher": actions=[{"label":"↗ Preparar publicación", "call":Callable(self,"show_workflow_section").bind("publisher")},{"label":"▣ Biblioteca", "call":Callable(self,"open_clip_library")}]
		"programmer": actions=[{"label":"⌘ Proponer cambio", "call":Callable(self,"show_advanced_task")},{"label":"✓ Revisar propuesta", "call":Callable(self,"review_programmer_proposal")}]
		_: actions=[{"label":"✎ Crear contenido", "call":Callable(self,"show_advanced_task")},{"label":"◌ Hablar", "call":Callable(self,"focus_chat_input")}]
	for action in actions:
		var button:=Button.new()
		button.text=str(action.label)
		button.pressed.connect(action.call)
		chat_quick_actions.add_child(button)

func open_clipper_source() -> void:
	if clipper_source_directory.is_empty():
		clipper_settings_pending=true
		request_local_videos()
		show_clip_notice("Preparando las carpetas de Clipper…")
		return
	clipper_file_dialog.popup_centered_ratio(0.62)

func open_clipper_settings() -> void:
	if clipper_source_directory.is_empty():
		clipper_settings_pending=true
		request_local_videos()
		show_clip_notice("Preparando Clipper…")
		return
	if not clipper_source_path.is_empty() and FileAccess.file_exists(clipper_source_path):
		clip_source_label.text=clipper_source_path.get_file()+" · listo para procesar"
	update_clipper_summary()
	clipper_dialog.popup_centered(Vector2i(800,620))

func open_clipper_results() -> void:
	if clipper_results_directory.is_empty():
		show_clip_notice("Todavía no hay resultados. Genera clips primero.")
		return
	if not DirAccess.dir_exists_absolute(clipper_results_directory):
		show_clip_notice("No encuentro la última carpeta de resultados: "+clipper_results_directory)
		return
	OS.shell_open(clipper_results_directory)

func open_clip_library() -> void:
	show_workflow_section("publisher")
	request_publisher_clips()

func review_programmer_proposal() -> void:
	if apply_code_button!=null and apply_code_button.visible: ask_apply_code_proposal()
	else: show_advanced_task()

func focus_chat_input() -> void:
	if chat_input!=null: chat_input.grab_focus()

func build_agent_manager(hud: Control) -> void:
	roster_panel=PanelContainer.new()
	roster_panel.name="Gestor de agentes"
	roster_panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	roster_panel.offset_left=22
	roster_panel.offset_top=160
	roster_panel.offset_right=312
	roster_panel.offset_bottom=616
	roster_panel.custom_minimum_size=Vector2(290,0)
	roster_panel.visible=false
	var style:=StyleBoxFlat.new()
	style.bg_color=Color(0.035,0.05,0.075,0.96)
	style.border_color=Color("b97947")
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left=10
	style.content_margin_right=10
	style.content_margin_top=8
	style.content_margin_bottom=8
	roster_panel.add_theme_stylebox_override("panel",style)
	hud.add_child(roster_panel)
	var stack:=VBoxContainer.new()
	stack.add_theme_constant_override("separation",6)
	roster_panel.add_child(stack)
	var header:=HBoxContainer.new()
	stack.add_child(header)
	var heading:=Label.new()
	heading.text="MI EQUIPO"
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	heading.add_theme_font_size_override("font_size",14)
	heading.add_theme_color_override("font_color",Color("e7c879"))
	header.add_child(heading)
	var close_button:=Button.new()
	close_button.text="×"
	close_button.tooltip_text="Cerrar gestor"
	close_button.pressed.connect(func()->void: roster_panel.hide())
	header.add_child(close_button)
	roster_status_label=Label.new()
	roster_status_label.text="Plan FREE · Scout, Clipper y Publisher están incluidos."
	roster_status_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	roster_status_label.add_theme_font_size_override("font_size",10)
	roster_status_label.add_theme_color_override("font_color",Color("9db2c5"))
	stack.add_child(roster_status_label)
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	stack.add_child(scroll)
	roster_list=VBoxContainer.new()
	roster_list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	roster_list.add_theme_constant_override("separation",5)
	scroll.add_child(roster_list)

func toggle_agent_manager() -> void:
	roster_panel.visible=not roster_panel.visible
	if roster_panel.visible:
		roster_status_label.text="Cargando roster…"
		request_agent_roster()

func request_agent_roster() -> void:
	if roster_request!=null:
		return
	roster_request=HTTPRequest.new()
	roster_request.timeout=8.0
	add_child(roster_request)
	roster_request.request_completed.connect(_on_roster_response.bind(roster_request,"",false))
	var error_code:=roster_request.request(API_URL.replace("/api/status","/api/agents"))
	if error_code!=OK:
		roster_request.queue_free()
		roster_request=null
		roster_status_label.text="No se pudo conectar con el gestor local."

func change_agent_roster(agent_id: String, active: bool) -> void:
	if roster_request!=null:
		return
	roster_status_label.text="Guardando cambios…"
	roster_request=HTTPRequest.new()
	roster_request.timeout=8.0
	add_child(roster_request)
	roster_request.request_completed.connect(_on_roster_response.bind(roster_request,agent_id,active))
	var headers:=PackedStringArray(["Content-Type: application/json"])
	var payload:=JSON.stringify({"agent":agent_id,"active":active})
	var error_code:=roster_request.request(API_URL.replace("/api/status","/api/agents"),headers,HTTPClient.METHOD_POST,payload)
	if error_code!=OK:
		roster_request.queue_free()
		roster_request=null
		roster_status_label.text="No se pudo guardar el cambio."

func _on_roster_response(result: int,response_code: int,_headers: PackedStringArray,body: PackedByteArray,request_node: HTTPRequest,requested_agent: String,requested_active: bool) -> void:
	if request_node!=null:
		request_node.queue_free()
	if roster_request==request_node:
		roster_request=null
	var parsed: Variant=JSON.parse_string(body.get_string_from_utf8())
	if result!=HTTPRequest.RESULT_SUCCESS or response_code<200 or response_code>=300 or typeof(parsed)!=TYPE_DICTIONARY:
		var detail:=str(parsed.get("error","La oficina usa una versión anterior. Cierra y vuelve a abrir Pixel Agents.")) if typeof(parsed)==TYPE_DICTIONARY else "La oficina usa una versión anterior. Cierra y vuelve a abrir Pixel Agents."
		roster_status_label.text=detail
		return
	roster_loaded=true
	apply_agent_roster(parsed.get("agents",[]))
	if requested_agent=="__create__":
		var created_id:=str(parsed.get("created",""))
		if created_id!="": set_selected_agent(created_id,false)
		roster_status_label.text="Agente creado y añadido al equipo."
	elif requested_agent=="__delete__":
		roster_status_label.text="Perfil personalizado eliminado."
	elif requested_agent!="":
		roster_status_label.text="Agente añadido al equipo." if requested_active else "Agente retirado del equipo."
	else:
		roster_status_label.text="Equipo FREE · Scout, Clipper y Publisher están incluidos."

func set_agent_active(agent: Dictionary, active: bool) -> void:
	if bool(agent.get("active",true))==active:
		return
	agent["active"]=active
	var station: Dictionary=agent["station"]
	var actor: Node3D=agent["actor"]
	var agent_id:=str(agent["id"])
	if not active:
		cancel_motion(agent)
		set_agent_pose(agent,false)
		agent["mode"]="inactive"
		set_activity(agent,"inactive")
		agent["cup"].visible=false
		agent["ring"].visible=false
		station["root"].visible=false
		station["chair"].visible=false
		actor.visible=false
		agent["picker"].input_ray_pickable=false
		agent["picker"].collision_layer=0
		requested_breaks.erase(agent_id)
	else:
		var spec: Dictionary=agent["spec"]
		var start_node:=str(spec["start"])
		station["root"].visible=true
		station["chair"].visible=true
		actor.position=station["seat"]
		actor.visible=true
		agent["picker"].input_ray_pickable=true
		agent["picker"].collision_layer=1
		agent["node"]=start_node
		agent["previous"]=""
		agent["steps"]=0
		agent["mode"]="available"
		set_agent_pose(agent,true)
		update_station(agent,"idle")
		set_activity(agent,"Disponible")
	if agent_activity_labels.has(agent_id):
		agent_activity_labels[agent_id].visible=active

func configure_agent_profile(agent: Dictionary, profile: Dictionary) -> void:
	var old_id:=str(agent["id"])
	var agent_id:=str(profile.get("id",""))
	var agent_name:=str(profile.get("name","Agente"))
	var agent_role:=str(profile.get("role","Agente"))
	var profile_spec: Dictionary=agent["slot_spec"].duplicate(true)
	profile_spec["id"]=agent_id
	profile_spec["name"]=agent_name
	profile_spec["role"]=agent_role.to_upper()
	agent["id"]=agent_id
	agent["name"]=agent_name
	agent["spec"]=profile_spec
	agent["actor"].name="Agente · "+agent_name
	agent["station"]["root"].name="Puesto · "+agent_role
	set_activity(agent,str(agent.get("last_status","idle")))
	agent["picker"].set_meta("agent_id",agent_id)
	if agent_activity_labels.has(old_id):
		var activity_label: Label=agent_activity_labels[old_id]
		agent_activity_labels.erase(old_id)
		agent_activity_labels[agent_id]=activity_label
		activity_label.text=agent_name.to_upper()+" · DISPONIBLE\nSin tarea activa"

func apply_agent_roster(roster: Array) -> void:
	roster_entries=[]
	for profile in roster:
		if typeof(profile)!=TYPE_DICTIONARY:
			continue
		var entry: Dictionary=profile.duplicate(true)
		var profile_id:=str(entry.get("id",""))
		if FREE_TEAM_AGENT_DEFAULTS.has(profile_id):
			entry["name"]=FREE_TEAM_AGENT_DEFAULTS[profile_id]["name"]
			entry["role"]=FREE_TEAM_AGENT_DEFAULTS[profile_id]["role"]
		roster_entries.append(entry)
	var active_lookup: Dictionary={}
	for item in roster_entries:
		if typeof(item)==TYPE_DICTIONARY:
			active_lookup[str(item.get("id",""))]=bool(item.get("active",false))
	var first_active: String=""
	for item in roster_entries:
		if typeof(item)!=TYPE_DICTIONARY or not bool(item.get("active",false)):
			continue
		if first_active=="": first_active=str(item.get("id",""))
	for agent in agents:
		if not bool(active_lookup.get(str(agent["id"]),false)):
			set_agent_active(agent,false)
	for item in roster_entries:
		if typeof(item)!=TYPE_DICTIONARY or not bool(item.get("active",false)):
			continue
		var profile_id:=str(item.get("id",""))
		var assigned:=false
		for agent in agents:
			if str(agent["id"])==profile_id:
				set_agent_active(agent,true)
				assigned=true
				break
		if assigned:
			continue
		for agent in agents:
			if not bool(agent.get("active",true)):
				configure_agent_profile(agent,item)
				set_agent_active(agent,true)
				assigned=true
				break
	if not bool(active_lookup.get(selected_agent_id,false)) and first_active!="":
		set_selected_agent(first_active,false)
	rebuild_agent_manager()

func delete_custom_agent(agent_id: String) -> void:
	if roster_request!=null:
		return
	roster_status_label.text="Eliminando perfil…"
	roster_request=HTTPRequest.new()
	roster_request.timeout=8.0
	add_child(roster_request)
	roster_request.request_completed.connect(_on_roster_response.bind(roster_request,"__delete__",false))
	var headers:=PackedStringArray(["Content-Type: application/json"])
	var payload:=JSON.stringify({"agent":agent_id,"delete":true})
	var error_code:=roster_request.request(API_URL.replace("/api/status","/api/agents"),headers,HTTPClient.METHOD_POST,payload)
	if error_code!=OK:
		roster_request.queue_free()
		roster_request=null
		roster_status_label.text="No se pudo eliminar el perfil."

func create_custom_agent() -> void:
	if roster_request!=null:
		return
	var name:=custom_name_input.text.strip_edges()
	var role:=custom_role_input.text.strip_edges()
	var instructions:=custom_instructions_input.text.strip_edges()
	if name.is_empty() or role.is_empty() or instructions.is_empty():
		roster_status_label.text="Completa nombre, especialidad e instrucciones."
		return
	roster_status_label.text="Creando agente local…"
	roster_request=HTTPRequest.new()
	roster_request.timeout=8.0
	add_child(roster_request)
	roster_request.request_completed.connect(_on_roster_response.bind(roster_request,"__create__",true))
	var headers:=PackedStringArray(["Content-Type: application/json"])
	var payload:=JSON.stringify({"name":name,"role":role,"instructions":instructions})
	var error_code:=roster_request.request(API_URL.replace("/api/status","/api/agents"),headers,HTTPClient.METHOD_POST,payload)
	if error_code!=OK:
		roster_request.queue_free()
		roster_request=null
		roster_status_label.text="No se pudo crear el agente."

func toggle_custom_agent_form() -> void:
	custom_agent_form_open=not custom_agent_form_open
	rebuild_agent_manager()

func rebuild_agent_manager() -> void:
	if roster_list==null:
		return
	for child in roster_list.get_children():
		child.queue_free()
	var active_count:=0
	var free_entries: Dictionary={}
	for item in roster_entries:
		if typeof(item)==TYPE_DICTIONARY and FREE_TEAM_AGENT_IDS.has(str(item.get("id",""))):
			free_entries[str(item.get("id",""))]=item
			if bool(item.get("active",false)):
				active_count+=1
	var subheading:=Label.new()
	subheading.text="PLAN FREE · %d AGENTES · ACTIVOS %d/3" % [FREE_TEAM_AGENT_IDS.size(),active_count]
	subheading.add_theme_font_size_override("font_size",10)
	subheading.add_theme_color_override("font_color",Color("b5bfc2"))
	roster_list.add_child(subheading)
	for agent_id in FREE_TEAM_AGENT_IDS:
		var fallback: Dictionary=FREE_TEAM_AGENT_DEFAULTS[agent_id]
		var item: Dictionary=free_entries.get(agent_id,{"id":agent_id,"name":fallback["name"],"role":fallback["role"],"active":false})
		var spec:=get_agent_spec(agent_id)
		var active:=bool(item.get("active",false))
		var row:=HBoxContainer.new()
		row.add_theme_constant_override("separation",4)
		var name_label:=Label.new()
		var display_name:=str(item.get("name",spec.get("name",fallback["name"])))
		var display_role:=str(item.get("role",spec.get("role",fallback["role"])))
		name_label.text=display_name+" · "+display_role
		name_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		name_label.add_theme_font_size_override("font_size",11)
		row.add_child(name_label)
		var select_button:=Button.new()
		select_button.text="Ver"
		select_button.tooltip_text="Seleccionar "+display_name+" · "+display_role
		select_button.disabled=not active
		select_button.pressed.connect(select_team_agent.bind(agent_id))
		row.add_child(select_button)
		var toggle:=Button.new()
		toggle.text="Quitar" if active else "Activar"
		toggle.disabled=not free_entries.has(agent_id) or (active and active_count<=1) or (not active and active_count>=FREE_TEAM_AGENT_IDS.size())
		toggle.pressed.connect(change_agent_roster.bind(agent_id,not active))
		row.add_child(toggle)
		roster_list.add_child(row)
	var locked_card:=PanelContainer.new()
	var locked_style:=StyleBoxFlat.new()
	locked_style.bg_color=Color("182331",0.8)
	locked_style.border_color=Color("526170")
	locked_style.set_border_width_all(1)
	locked_style.set_corner_radius_all(5)
	locked_style.content_margin_left=8
	locked_style.content_margin_right=8
	locked_style.content_margin_top=7
	locked_style.content_margin_bottom=7
	locked_card.add_theme_stylebox_override("panel",locked_style)
	roster_list.add_child(locked_card)
	var locked_label:=Label.new()
	locked_label.text="🔒 MÁS AGENTES · PRO\nMás plazas y agentes personalizados estarán disponibles próximamente."
	locked_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	locked_label.add_theme_font_size_override("font_size",10)
	locked_label.add_theme_color_override("font_color",Color("aab6c1"))
	locked_card.add_child(locked_label)

func select_team_agent(agent_id: String) -> void:
	set_selected_agent(agent_id)
	roster_panel.hide()

func render_chat_history() -> void:
	if chat_transcript==null:
		return
	var conversations: Dictionary=latest_api_data.get("chat_history",{})
	var messages: Array=conversations.get(selected_agent_id,[])
	var signature:=selected_agent_id+":"+JSON.stringify(messages)
	if signature==chat_rendered_signature:
		return
	chat_rendered_signature=signature
	chat_transcript.clear()
	if messages.is_empty():
		chat_transcript.append_text("Empieza una conversación con "+str(get_agent_spec(selected_agent_id).get("name","el agente"))+".")
	else:
		for item in messages:
			var role:=str(item.get("role","assistant"))
			var speaker: String="TÚ" if role=="user" else str(get_agent_spec(selected_agent_id).get("name","AGENTE")).to_upper()
			chat_transcript.append_text(speaker+"\n"+str(item.get("content",""))+"\n\n")

func submit_chat_message() -> void:
	if chat_request!=null:
		return
	var message:=chat_input.text.strip_edges()
	if message.is_empty():
		return
	chat_request=HTTPRequest.new()
	chat_request.name="Mensaje del chat local"
	chat_request.timeout=300.0
	add_child(chat_request)
	chat_request.request_completed.connect(_on_chat_response.bind(chat_request))
	var headers:=PackedStringArray(["Content-Type: application/json"])
	var error_code:=chat_request.request(API_URL.replace("/api/status","/api/chat"),headers,HTTPClient.METHOD_POST,JSON.stringify({"agent":selected_agent_id,"message":message}))
	if error_code!=OK:
		chat_hint.text="No se pudo contactar con el servicio local."
		chat_request.queue_free()
		chat_request=null
	else:
		chat_input.clear()
		chat_hint.text="Enviando a "+str(get_agent_spec(selected_agent_id).get("name","el agente"))+"…"

func _on_chat_response(result: int,response_code: int,_headers: PackedStringArray,body: PackedByteArray,request_node: HTTPRequest) -> void:
	var parsed: Variant=JSON.parse_string(body.get_string_from_utf8())
	if request_node!=null:
		request_node.queue_free()
	if chat_request==request_node:
		chat_request=null
	if result!=HTTPRequest.RESULT_SUCCESS or response_code<200 or response_code>=300:
		chat_hint.text=str(parsed.get("error","No se pudo enviar el mensaje.")) if typeof(parsed)==TYPE_DICTIONARY else "No se pudo contactar con el servicio local."
		return
	chat_hint.text="El agente está respondiendo…"
	request_status()

func update_hud_layout() -> void:
	if work_panel_control == null:
		return
	var viewport_size:=get_viewport().get_visible_rect().size
	var sidebar_visible:=work_panel_control.visible and not focus_mode_active
	var sidebar_width:=clampf(viewport_size.x*0.31,340.0,430.0) if sidebar_visible else 0.0
	work_panel_control.offset_left=-sidebar_width-20.0
	work_panel_control.offset_right=-20.0
	if roster_panel!=null:
		roster_panel.offset_bottom=maxf(310.0,viewport_size.y-184.0)
	if camera==null:
		return
	var scene_left:=22.0
	var scene_right:=viewport_size.x-sidebar_width-20.0
	var scene_center_x: float=(scene_left+scene_right)*0.5
	var shift_pixels: float=viewport_size.x*0.5-scene_center_x
	var view_distance: float=camera.global_position.distance_to(Vector3(0,1.0,-0.2))
	var pixels_per_unit: float=viewport_size.y/(2.0*tan(deg_to_rad(camera.fov*0.5))*view_distance)
	camera.h_offset=clampf(shift_pixels/maxf(pixels_per_unit,1.0),0.0,6.0)

func get_agent_spec(agent_id: String) -> Dictionary:
	for agent in agents:
		if str(agent["id"])==agent_id:
			return agent["spec"]
	for spec in runtime_agent_specs:
		if str(spec["id"])==agent_id:
			return spec
	return {}

func agent_display_name(agent_id: String) -> String:
	var spec:=get_agent_spec(agent_id)
	if spec.is_empty():
		return agent_id.to_upper()
	return str(spec["name"])+" · "+str(spec["role"])

func update_selected_agent_card() -> void:
	if selection_label==null:
		return
	var spec:=get_agent_spec(selected_agent_id)
	var agent_name:=str(spec.get("name",selected_agent_id))
	selection_label.text=agent_name+" · "+str(spec.get("role","AGENTE"))
	var is_programmer:=selected_agent_id=="programmer"
	if task_heading_label!=null:
		task_heading_label.text="CAMBIO A PROPONER" if is_programmer else "NUEVA TAREA"
	if code_file_picker!=null:
		code_file_picker.visible=is_programmer
		if is_programmer and code_file_picker.item_count==0:
			request_code_files()
	if code_file_status!=null:
		code_file_status.visible=is_programmer
	if manual_button!=null:
		manual_button.text="Proponer cambio local" if is_programmer else "Asignar tarea a "+agent_name
	if apply_code_button!=null:
		var pending: Dictionary=latest_api_data.get("pending_code_draft",{})
		apply_code_button.visible=is_programmer and not pending.is_empty()
		if not pending.is_empty():
			apply_code_button.text="Revisar y aplicar: "+str(pending.get("path","archivo"))
	if task_input!=null:
		task_input.placeholder_text="Describe una mejora pequeña para el archivo elegido…" if is_programmer else "Escribe una tarea para "+agent_name+"…"
	var selected_mode: String="walking"
	for agent in agents:
		if str(agent["id"])==selected_agent_id:
			selected_mode=str(agent.get("mode","walking"))
			break
	var mode_names: Dictionary={
		"working":"TRABAJANDO",
		"to-desk":"CAMINANDO AL PUESTO",
		"available":"DISPONIBLE",
		"on-break":"EN DESCANSO",
		"break-travel":"YENDO A DESCANSAR",
		"returning":"VOLVIENDO AL PUESTO",
		"error":"ERROR",
		"inactive":"INACTIVO"
	}
	var selected_status: String=str(mode_names.get(selected_mode,"DISPONIBLE"))
	if selected_mode=="working" and current_agent_id==selected_agent_id:
		selected_status="TRABAJANDO"
	status_label.text="●  "+selected_status
	var summaries: Dictionary={
		"news":"Investiga temas, consulta catálogos abiertos y presenta candidatos con su fuente y licencia.",
		"presenter":"Transcribe vídeos autorizados, prepara subtítulos y exporta clips verticales.",
		"publisher":"Crea títulos, descripciones y hashtags; mantiene los borradores pendientes de tu aprobación.",
		"bitcoin":"Analiza investigación y fuentes sobre Bitcoin con el modelo local.",
		"altcoins":"Resume información y riesgos de protocolos a partir de las fuentes proporcionadas.",
		"opportunities":"Propone temas editoriales basados en la información de la tarea.",
		"programmer":"Prepara propuestas revisables de cambios de código; no las aplica sin confirmación."
	}
	if agent_summary_label!=null:
		agent_summary_label.text=str(summaries.get(selected_agent_id,"Agente personalizado. Consulta su especialidad en el gestor de agentes."))
	if chat_panel!=null:
		var chat_title: Label=chat_panel.get_child(0).get_child(0)
		chat_title.text="HABLA CON "+agent_name.to_upper()+" · "+str(spec.get("role","AGENTE"))
		chat_input.placeholder_text="Escribe a "+agent_name+"…"
	update_contextual_actions()
	render_chat_history()
	status_label.add_theme_color_override("font_color",Color("66b7ff") if selected_mode in ["working","to-desk"] else Color("ff716b") if selected_mode=="error" else Color("f2cf78") if selected_mode in ["on-break","break-travel"] else Color("8ddd91"))
	var api_task:=str(latest_api_data.get("task",""))
	if current_agent_id==selected_agent_id and api_task!="" and api_task!="Esperando una tarea":
		var task_prefix: String="TAREA EN CURSO" if current_status=="working" else "ÚLTIMA TAREA"
		current_task_label.text=task_prefix+"\n"+api_task
	else:
		current_task_label.text="Sin tarea activa. Escribe una instrucción abajo para empezar."

func update_agent_activity(activity_list: Array) -> void:
	for activity_label in agent_activity_labels.values():
		(activity_label as Label).hide()
	for item in activity_list:
		if typeof(item)!=TYPE_DICTIONARY:
			continue
		var agent_id:=str(item.get("id",""))
		if not agent_activity_labels.has(agent_id):
			continue
		var activity_label: Label=agent_activity_labels[agent_id]
		activity_label.visible=true
		var activity_status:=str(item.get("status","idle"))
		var actor: Dictionary={}
		for candidate in agents:
			if str(candidate["id"])==agent_id:
				actor=candidate
				break
		if not actor.is_empty():
			var task_id:=str(latest_api_data.get("task_id","")) if str(latest_api_data.get("agent_id",""))==agent_id else ""
			var previous_status:=str(actor.get("last_status","idle"))
			var previous_task:=str(actor.get("last_task_id",""))
			if activity_status=="working":
				update_station(actor,"working")
				if str(actor["mode"])!="working" and str(actor["mode"])!="to-desk": send_to_work(actor)
			elif activity_status=="done":
				update_station(actor,"done")
				if str(actor["mode"]) in ["working","to-desk"]: leave_work(actor,false)
				if task_id!="" and task_id!=str(actor.get("last_notification_task_id","")):
					var notice: String="ha terminado. El resultado está en Avanzado."
					if agent_id=="publisher": notice="ha preparado un borrador para revisión en Producción."
					if agent_id=="presenter": notice="Clips listos. Pulsa Ver clips para revisarlos."
					show_agent_notification(actor,notice)
					actor["last_notification_task_id"]=task_id
			elif activity_status=="error":
				update_station(actor,"error")
				if str(actor["mode"]) in ["working","to-desk"]: leave_work(actor,true)
				if task_id!="" and task_id!=str(actor.get("last_notification_task_id","")):
					show_agent_notification(actor,"ha encontrado un error. Abre Avanzado para ver el detalle.",true)
					actor["last_notification_task_id"]=task_id
			elif activity_status=="idle":
				if str(actor["mode"]) in ["working","to-desk"]: leave_work(actor,false)
				elif str(actor["mode"])=="error":
					actor["mode"]="available"
					set_activity(actor,"idle")
				if str(actor["mode"]) not in ["on-break","break-travel"]: update_station(actor,"idle")
			actor["last_status"]=activity_status
			if task_id!="": actor["last_task_id"]=task_id
		var state_text: String="TRABAJANDO" if activity_status=="working" else "COMPLETADO" if activity_status=="done" else "ERROR" if activity_status=="error" else "DISPONIBLE"
		var task_text:=str(item.get("task",""))
		if task_text.length()>82:
			task_text=task_text.substr(0,79)+"…"
		if task_text.is_empty():
			task_text="Sin tarea activa"
		var activity_name:=agent_display_name(agent_id)
		activity_label.text=activity_name.to_upper()+" · "+state_text+"\n"+task_text
		activity_label.add_theme_color_override("font_color",Color("66b7ff") if activity_status=="working" else Color("8ddd91") if activity_status=="done" else Color("ff8171") if activity_status=="error" else Color("b5bfc2"))

func show_connection_error() -> void:
	connection_label.text="API LOCAL · DESCONECTADA"
	connection_label.add_theme_color_override("font_color",Color("ff8171"))
	service_status_label.text="Comprueba Python y Ollama"
	current_agent_id=""
	current_status="disconnected"
	phase_label.text="No se pudo iniciar el servicio local."
	for agent in agents:
		if bool(agent.get("active",true)):
			agent["last_status"]="disconnected"
			set_activity(agent,"disconnected")

func find_python_executable() -> String:
	var profile_dir:=OS.get_environment("USERPROFILE")
	var python_dir:=profile_dir.path_join("AppData/Local/Programs/Python")
	var installs:=DirAccess.get_directories_at(python_dir)
	installs.sort()
	for i in range(installs.size()-1,-1,-1):
		if not str(installs[i]).begins_with("Python"):
			continue
		var candidate:=python_dir.path_join(str(installs[i])).path_join("python.exe")
		if FileAccess.file_exists(candidate):
			return candidate
	return ""

func start_backend() -> void:
	if backend_start_attempted:
		return
	backend_start_attempted=true
	backend_retry_deadline=Time.get_ticks_msec()+15000
	OS.set_environment("PIXEL_AGENTS_PORT","8768")
	var bundled_script:=FileAccess.open("res://backend/office.py",FileAccess.READ)
	if bundled_script==null:
		show_connection_error()
		return
	var backend_dir:=OS.get_user_data_dir().path_join("backend")
	var directory_error:=DirAccess.make_dir_recursive_absolute(backend_dir)
	if directory_error!=OK and directory_error!=ERR_ALREADY_EXISTS:
		show_connection_error()
		return
	var backend_file:=FileAccess.open(backend_dir.path_join("office.py"),FileAccess.WRITE)
	if backend_file==null:
		show_connection_error()
		return
	backend_file.store_buffer(bundled_script.get_buffer(bundled_script.get_length()))
	backend_file.flush()
	backend_file.close()
	var script_path:=backend_dir.path_join("office.py")
	var python_executable:=find_python_executable()
	if python_executable.is_empty():
		show_connection_error()
		return
	OS.set_environment("PIXEL_AGENTS_HOME",OS.get_executable_path().get_base_dir())
	var workspace_path:=find_workspace_path()
	if workspace_path!="":
		OS.set_environment("PIXEL_AGENTS_WORKSPACE",workspace_path)
	backend_pid=OS.create_process(python_executable,PackedStringArray(["-X","utf8",script_path]),false)
	if backend_pid<0:
		show_connection_error()
		return
	phase_label.text="Arrancando el servicio local…"
	connection_label.text="API LOCAL · INICIANDO"
	connection_label.add_theme_color_override("font_color",Color("f2cf78"))
	service_status_label.text="Conectando con el servicio de agentes"

func find_workspace_path() -> String:
	var candidate:=OS.get_executable_path().get_base_dir().simplify_path()
	for _level in range(8):
		if FileAccess.file_exists(candidate.path_join("godot_office").path_join("project.godot")) and FileAccess.file_exists(candidate.path_join("office.py")):
			return candidate
		var parent:=candidate.get_base_dir()
		if parent==candidate:
			break
		candidate=parent
	return ""

func setup_api() -> void:
	http = HTTPRequest.new()
	http.name = "Consulta de estado API local"
	http.timeout = 3.0
	add_child(http)
	http.request_completed.connect(_on_status_response)
	poll_timer = Timer.new()
	poll_timer.wait_time = 2.0
	poll_timer.timeout.connect(request_status)
	add_child(poll_timer)
	poll_timer.start()

func request_status() -> void:
	if http.get_http_client_status() == HTTPClient.STATUS_DISCONNECTED:
		var err := http.request(API_URL)
		if err != OK:
			show_connection_error()

func _on_status_response(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		if not backend_start_attempted:
			start_backend()
		elif Time.get_ticks_msec()>=backend_retry_deadline:
			show_connection_error()
		else:
			phase_label.text="Arrancando el servicio local…"
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		show_connection_error()
		return
	if not startup_chat_clear_complete:
		if not startup_chat_clear_requested:
			request_startup_chat_clear()
		return
	connection_label.text="API LOCAL · CONECTADA"
	connection_label.add_theme_color_override("font_color",Color("8ddd91"))
	apply_real_status(parsed)
	if not media_bootstrap_requested:
		media_bootstrap_requested=true
		request_local_videos()
		request_publisher_clips()
		request_publisher_queue()
	if not roster_bootstrap_requested:
		roster_bootstrap_requested=true
		request_agent_roster()

func request_startup_chat_clear() -> void:
	startup_chat_clear_requested=true
	var clear_request:=HTTPRequest.new()
	clear_request.timeout=8.0
	add_child(clear_request)
	clear_request.request_completed.connect(_on_startup_chat_clear_completed.bind(clear_request))
	var headers:=PackedStringArray(["Content-Type: application/json"])
	var err:=clear_request.request(API_URL.replace("/api/status","/api/chat/clear"),headers,HTTPClient.METHOD_POST,"{}")
	if err!=OK:
		clear_request.queue_free()
		startup_chat_clear_requested=false

func _on_startup_chat_clear_completed(result: int,response_code: int,_headers: PackedStringArray,_body: PackedByteArray,request_node: HTTPRequest) -> void:
	if is_instance_valid(request_node): request_node.queue_free()
	startup_chat_clear_complete=true
	latest_api_data["chat_history"]={}
	chat_rendered_signature=""
	if chat_transcript!=null: chat_transcript.clear()
	if result!=HTTPRequest.RESULT_SUCCESS or response_code<200 or response_code>=300:
		chat_hint.text="Chat nuevo. El servidor no pudo borrar el historial anterior."
	request_status()

func apply_real_status(data: Dictionary) -> void:
	latest_api_data=data.duplicate(true)
	update_agent_activity(data.get("agent_activity",[]))
	render_task_history(data.get("task_history",[]))
	var phase := str(data.get("phase",""))
	var api_status := str(data.get("status","idle"))
	update_clipper_progress(data)
	if str(data.get("agent_id",""))=="presenter" and phase.begins_with("Clipper ·") and api_status=="done":
		var completed_clip_task:=str(data.get("task_id",""))
		if not completed_clip_task.is_empty() and completed_clip_task!=publisher_clips_loaded_for_task:
			publisher_clips_loaded_for_task=completed_clip_task
			request_publisher_clips()
		clipper_results_directory=str(data.get("script_path",""))
		clip_folder_label.text="Clips listos. Carpeta:\n"+clipper_results_directory
		if completed_clip_task!="" and completed_clip_task!=clipper_preview_task_id:
			clipper_preview_task_id=completed_clip_task
			load_clipper_previews(clipper_results_directory)
			if right_tabs!=null: right_tabs.current_tab=0
		if clipper_open_results_button!=null:
			clipper_open_results_button.disabled=clipper_results_directory.is_empty()
	elif str(data.get("agent_id",""))=="presenter" and phase.begins_with("Clipper ·") and api_status=="error":
		var failed_directory:=str(data.get("script_path",""))
		clipper_results_directory=failed_directory
		clip_folder_label.text="Clipper no pudo terminar: "+str(data.get("error","revisa el detalle de la tarea"))
		if not failed_directory.is_empty():
			clip_folder_label.text+="\nRevisa los archivos parciales en: "+failed_directory
			load_clipper_previews(failed_directory)
		if clipper_open_results_button!=null:
			clipper_open_results_button.disabled=failed_directory.is_empty() or not DirAccess.dir_exists_absolute(failed_directory)
	phase_label.text = phase if phase!="" else "Listo · Ollama local"
	service_status_label.text="Producción activa · "+agent_display_name(str(data.get("agent_id","bitcoin"))) if api_status=="working" else "Selecciona un agente"
	var scout_phase:=str(data.get("agent_id",""))=="news" and phase.begins_with("Scout ·")
	if scout_phase and api_status=="done":
		render_scout_candidates({"candidates":data.get("scout_results",[]),"source":"Wikimedia Commons Action API","notice":"Solo se consultaron metadatos. No se descargó ningún archivo."})
	elif scout_phase and api_status=="working":
		result_meta_label.text="SCOUT · BUSCANDO FUENTE ABIERTA"
	elif api_status == "error":
		result_output.text = str(data.get("error","Error sin detalle"))
		result_meta_label.text="ÚLTIMO INTENTO · "+agent_display_name(str(data.get("agent_id","bitcoin")))
	elif str(data.get("result","")) != "":
		var output := str(data.get("result",""))
		var script_path := str(data.get("script_path",""))
		if str(data.get("agent_id",""))=="programmer":
			var draft: Dictionary=data.get("pending_code_draft",{})
			if not draft.is_empty():
				output+="\n\nARCHIVO · "+str(draft.get("path",""))
				for edit in draft.get("edits",[]):
					output+="\n\nANTES:\n"+str(edit.get("find",""))+"\n\nPROPUESTA:\n"+str(edit.get("replace",""))
		if script_path!="": output += "\n\nGUARDADO EN\n"+script_path
		result_output.text = output
		result_meta_label.text="ÚLTIMO RESULTADO · "+agent_display_name(str(data.get("agent_id","bitcoin")))
	else:
		result_output.text = ""
		result_meta_label.text="RESULTADO · EN ESPERA" if api_status!="working" else "RESULTADO · EN PREPARACIÓN · "+agent_display_name(str(data.get("agent_id","bitcoin")))
	var agent_id: String = str(data.get("agent_id","bitcoin"))
	var status: String = str(data.get("status","idle"))
	current_agent_id=agent_id
	current_status=status
	update_selected_agent_card()

func update_clipper_progress(data: Dictionary) -> void:
	if clipper_progress_section==null or clipper_progress_bar==null:
		return
	var active_clipper:=str(data.get("agent_id",""))=="presenter" and str(data.get("phase","" )).begins_with("Clipper ·") and str(data.get("status",""))=="working"
	if not active_clipper:
		clipper_progress_section.hide()
		if str(data.get("status",""))!="working":
			clipper_progress_task_id=""
		return
	var task_id:=str(data.get("task_id",""))
	if task_id!=clipper_progress_task_id:
		clipper_progress_task_id=task_id
		clipper_progress_started_msec=Time.get_ticks_msec()
		if right_tabs!=null:
			right_tabs.current_tab=0
	var elapsed:=maxi(0,int((Time.get_ticks_msec()-clipper_progress_started_msec)/1000))
	var estimate:=maxi(60,int(data.get("estimated_duration_seconds",300)))
	var server_progress:=clampi(int(data.get("progress_percent",0)),0,99)
	var elapsed_progress:=mini(95,int(float(elapsed)*95.0/float(estimate)))
	clipper_progress_bar.value=maxi(server_progress,elapsed_progress)
	var phase_text:=str(data.get("phase","Clipper en curso")).replace("Clipper · ","")
	var remaining:=estimate-elapsed
	var remaining_text:="estimación superada" if remaining<=0 else "~%s restantes" % _format_elapsed_time(remaining)
	clipper_progress_label.text="%s\n%s transcurridos · %s" % [phase_text,_format_elapsed_time(elapsed),remaining_text]
	clipper_progress_section.show()

func _format_elapsed_time(seconds: int) -> String:
	var hours:=int(seconds/3600)
	var minutes:=int((seconds%3600)/60)
	var remaining_seconds:=seconds%60
	return "%d:%02d:%02d" % [hours,minutes,remaining_seconds] if hours>0 else "%02d:%02d" % [minutes,remaining_seconds]

func load_clipper_previews(run_directory: String) -> void:
	if clip_preview_section==null or clip_preview_row==null:
		return
	for child in clip_preview_row.get_children():
		clip_preview_row.remove_child(child)
		child.queue_free()
	var languages: Array=[]
	var manifest_path:=run_directory.path_join("manifest.json")
	if FileAccess.file_exists(manifest_path):
		var manifest_file:=FileAccess.open(manifest_path,FileAccess.READ)
		if manifest_file!=null:
			var manifest: Variant=JSON.parse_string(manifest_file.get_as_text())
			if typeof(manifest)==TYPE_DICTIONARY and typeof(manifest.get("target_languages",[]))==TYPE_ARRAY:
				languages=manifest.get("target_languages",[])
	if languages.is_empty():
		languages=["es","en"]
	var language:=str(languages[0])
	var loaded_count:=0
	for index in range(1,4):
		var preview_path:=run_directory.path_join("preview_%02d.jpg" % index)
		if not FileAccess.file_exists(preview_path):
			continue
		var preview_image:=Image.new()
		if preview_image.load(preview_path)!=OK:
			continue
		var preview_texture:=ImageTexture.create_from_image(preview_image)
		var clip_path:=run_directory.path_join("clip_%02d_%s.mp4" % [index,language])
		if not FileAccess.file_exists(clip_path):
			continue
		var card:=PanelContainer.new()
		card.custom_minimum_size=Vector2(128,0)
		card.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
		var card_style:=StyleBoxFlat.new()
		card_style.bg_color=Color("151c26")
		card_style.border_color=Color("34495d")
		card_style.set_border_width_all(1)
		card_style.set_corner_radius_all(7)
		card_style.content_margin_left=5
		card_style.content_margin_right=5
		card_style.content_margin_top=5
		card_style.content_margin_bottom=5
		card.add_theme_stylebox_override("panel",card_style)
		var card_content:=VBoxContainer.new()
		card_content.alignment=BoxContainer.ALIGNMENT_CENTER
		card_content.add_theme_constant_override("separation",4)
		card.add_child(card_content)
		var preview_button:=TextureButton.new()
		preview_button.custom_minimum_size=Vector2(94,132)
		preview_button.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
		preview_button.ignore_texture_size=true
		preview_button.stretch_mode=TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		preview_button.tooltip_text="Abrir clip %d" % index
		preview_button.texture_normal=preview_texture
		preview_button.texture_hover=preview_texture
		preview_button.pressed.connect(_open_clipper_preview.bind(clip_path))
		card_content.add_child(preview_button)
		var clip_label:=Label.new()
		clip_label.text="CLIP %d · %s" % [index,language.to_upper()]
		clip_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		clip_label.add_theme_font_size_override("font_size",9)
		clip_label.add_theme_color_override("font_color",Color("b5bfc2"))
		card_content.add_child(clip_label)
		var open_button:=Button.new()
		open_button.text="Abrir clip"
		open_button.custom_minimum_size=Vector2(0,27)
		open_button.add_theme_font_size_override("font_size",10)
		open_button.pressed.connect(_open_clipper_preview.bind(clip_path))
		card_content.add_child(open_button)
		clip_preview_row.add_child(card)
		loaded_count+=1
	clip_preview_section.visible=loaded_count>0

func _open_clipper_preview(path: String) -> void:
	if FileAccess.file_exists(path):
		OS.shell_open(path)

func render_task_history(history: Array) -> void:
	if task_history_label==null:
		return
	if history.is_empty():
		task_history_label.text="Todavía no hay tareas registradas."
		return
	var lines: Array[String]=[]
	for item in history.slice(0,6):
		if typeof(item)!=TYPE_DICTIONARY:
			continue
		var task_text:=str(item.get("task",""))
		if task_text.length()>72:
			task_text=task_text.substr(0,69)+"…"
		lines.append("%s · %s\n%s" % [str(item.get("responsible_agent","Agente")),str(item.get("state","Pendiente")).to_upper(),task_text])
	task_history_label.text="\n\n".join(lines) if not lines.is_empty() else "Todavía no hay tareas registradas."

func submit_selected_task() -> void:
	var task := task_input.text.strip_edges()
	if task.is_empty():
		phase_label.text = "Escribe primero una tarea."
		return
	if selected_agent_id=="programmer":
		if code_file_picker.item_count==0 or code_file_picker.selected<0:
			phase_label.text="No hay archivos del proyecto disponibles para el agente."
			return
		post_action("/api/code/propose",{"file":code_file_picker.get_item_text(code_file_picker.selected),"task":task})
	else:
		post_action("/api/run",{"agent":selected_agent_id,"task":task})

func request_code_files() -> void:
	if code_files_loaded or code_files_request_in_flight or code_file_picker==null:
		return
	code_files_request_in_flight=true
	code_files_request=HTTPRequest.new()
	code_files_request.timeout=5.0
	add_child(code_files_request)
	code_files_request.request_completed.connect(_on_code_files_response.bind(code_files_request))
	var error_code:=code_files_request.request(API_URL.replace("/api/status","/api/code/files"))
	if error_code!=OK:
		code_files_request_in_flight=false
		code_files_request.queue_free()
		code_files_request=null

func _on_code_files_response(result: int,response_code: int,_headers: PackedStringArray,body: PackedByteArray,request_node: HTTPRequest) -> void:
	code_files_request_in_flight=false
	if request_node!=null:
		request_node.queue_free()
	if code_files_request==request_node:
		code_files_request=null
	if result!=HTTPRequest.RESULT_SUCCESS or response_code!=200:
		if code_file_status!=null and selected_agent_id=="programmer":
			if response_code==404:
				code_file_status.text="El servidor es antiguo. Cierra Pixel Agents y abre Pixel Agents Programador.exe."
			else:
				var failure: Variant=JSON.parse_string(body.get_string_from_utf8())
				code_file_status.text=str(failure.get("error","No se pudo cargar la carpeta del proyecto.")) if typeof(failure)==TYPE_DICTIONARY else "No se pudo cargar la carpeta del proyecto."
		return
	var parsed: Variant=JSON.parse_string(body.get_string_from_utf8())
	if typeof(parsed)!=TYPE_DICTIONARY:
		return
	code_file_picker.clear()
	for path in parsed.get("files",[]):
		code_file_picker.add_item(str(path))
	code_files_loaded=code_file_picker.item_count>0
	if code_file_status!=null:
		code_file_status.text="El original no cambia hasta que revises y confirmes una propuesta." if code_files_loaded else "No se encontraron archivos de código seguros."

func ask_apply_code_proposal() -> void:
	var draft: Dictionary=latest_api_data.get("pending_code_draft",{})
	if draft.is_empty():
		phase_label.text="No hay una propuesta pendiente para aplicar."
		return
	apply_code_confirmation.dialog_text="Se aplicará en " + str(draft.get("path","")) + ". Revisa el antes/después en el panel de resultados. Se guardará una copia de seguridad. ¿Continuar?"
	apply_code_confirmation.popup_centered(Vector2i(620,480))

func apply_code_proposal() -> void:
	var draft: Dictionary=latest_api_data.get("pending_code_draft",{})
	if draft.is_empty():
		phase_label.text="No hay una propuesta pendiente para aplicar."
		return
	post_action("/api/code/apply",{"draft_id":str(draft.get("id","")),"confirm":true})

func start_research() -> void:
	post_action("/api/research",{"focus":research_focus_input.text.strip_edges()})

func start_scout_search() -> void:
	var topic:=scout_topic_input.text.strip_edges()
	if topic.length()<2:
		phase_label.text="Escribe una temática para Scout."
		return
	post_action("/api/scout/search",{"topic":topic,"limit":8})

func start_scout_with_topic(topic: String) -> void:
	scout_topic_input.text=topic
	start_scout_search()

func request_local_videos() -> void:
	if local_videos_request!=null:
		return
	local_videos_request=HTTPRequest.new()
	local_videos_request.timeout=8.0
	add_child(local_videos_request)
	local_videos_request.request_completed.connect(_on_local_videos_response.bind(local_videos_request))
	var request_error:=local_videos_request.request(API_URL.replace("/api/status","/api/media/videos"))
	if request_error!=OK:
		local_videos_request.queue_free()
		local_videos_request=null
		clipper_settings_pending=false
		if clip_folder_label!=null:
			clip_folder_label.text="No se pudo consultar la carpeta local."
		show_clip_notice("No se pudo conectar con la carpeta de vídeos de Clipper.")

func _on_local_videos_response(result: int,response_code: int,_headers: PackedStringArray,body: PackedByteArray,request_node: HTTPRequest) -> void:
	if local_videos_request==request_node:
		local_videos_request=null
	if is_instance_valid(request_node):
		request_node.queue_free()
	var parsed: Variant=JSON.parse_string(body.get_string_from_utf8())
	if result!=HTTPRequest.RESULT_SUCCESS or response_code!=200 or typeof(parsed)!=TYPE_DICTIONARY:
		if clip_folder_label!=null:
			clip_folder_label.text=str(parsed.get("error","No se pudo listar la carpeta local.")) if typeof(parsed)==TYPE_DICTIONARY else "No se pudo listar la carpeta local."
		clipper_settings_pending=false
		show_clip_notice(str(parsed.get("error","No se pudieron preparar las carpetas de Clipper.")) if typeof(parsed)==TYPE_DICTIONARY else "No se pudieron preparar las carpetas de Clipper.")
		return
	clipper_source_directory=str(parsed.get("directory",""))
	clipper_output_directory=clipper_source_directory.get_base_dir().get_base_dir().path_join("outputs").path_join("projects")
	if clipper_selected_output_directory.is_empty():
		clipper_selected_output_directory=clipper_output_directory
	var videos: Array=[]
	var videos_value: Variant=parsed.get("videos",[])
	if typeof(videos_value)==TYPE_ARRAY:
		videos=videos_value
	var video_count: int=videos.size()
	clip_folder_label.text="%d vídeo(s) local(es)\nEntrada: %s\nSalida: %s" % [video_count,clipper_source_directory,clipper_output_directory]
	if not bool(parsed.get("tools_available",false)):
		clip_folder_label.text+="\nFaltan herramientas: ejecuta scripts/install-media-tools.ps1"
	update_clipper_summary()
	if clipper_settings_pending:
		clipper_settings_pending=false
		clipper_dialog.popup_centered(Vector2i(800,620))

func start_clipper() -> void:
	if clipper_source_path.is_empty():
		show_clip_notice("Elige primero un vídeo del PC.")
		return
	var languages: Array[String]=[]
	if clip_language_es!=null and clip_language_es.button_pressed:
		languages.append("es")
	if clip_language_en!=null and clip_language_en.button_pressed:
		languages.append("en")
	if languages.is_empty():
		show_clip_notice("Selecciona al menos un idioma para los subtítulos.")
		return
	var clip_count:=clip_count_picker.get_item_id(clip_count_picker.selected) if clip_count_picker!=null else 1
	var clip_duration:=clip_duration_picker.get_item_id(clip_duration_picker.selected) if clip_duration_picker!=null else 30
	clipper_dialog.hide()
	clipper_results_directory=""
	clipper_preview_task_id=""
	clip_preview_section.hide()
	for child in clip_preview_row.get_children():
		clip_preview_row.remove_child(child)
		child.queue_free()
	if clipper_open_results_button!=null:
		clipper_open_results_button.disabled=true
	clip_folder_label.text="Procesando %d %s de %d segundos…" % [clip_count,"clip" if clip_count==1 else "clips",clip_duration]
	show_clip_notice("Clipper está creando %d %s de %d segundos. La salida será: %s" % [clip_count,"clip" if clip_count==1 else "clips",clip_duration,clipper_output_directory])
	post_action("/api/clipper/process",{"filename":clipper_source_path.get_file(),"languages":languages,"clip_count":clip_count,"clip_duration_seconds":clip_duration,"output_directory":clipper_selected_output_directory if not clipper_selected_output_directory.is_empty() else clipper_output_directory})

func request_publisher_clips() -> void:
	if publisher_clips_request!=null:
		return
	publisher_clips_request=HTTPRequest.new()
	publisher_clips_request.timeout=8.0
	add_child(publisher_clips_request)
	publisher_clips_request.request_completed.connect(_on_publisher_clips_response.bind(publisher_clips_request))
	if publisher_clips_request.request(API_URL.replace("/api/status","/api/publisher/clips"))!=OK:
		publisher_clips_request.queue_free()
		publisher_clips_request=null
		phase_label.text="No se pudo actualizar la biblioteca de clips."

func _on_publisher_clips_response(result: int,response_code: int,_headers: PackedStringArray,body: PackedByteArray,request_node: HTTPRequest) -> void:
	if publisher_clips_request==request_node:
		publisher_clips_request=null
	if is_instance_valid(request_node):
		request_node.queue_free()
	var parsed: Variant=JSON.parse_string(body.get_string_from_utf8())
	if result!=HTTPRequest.RESULT_SUCCESS or response_code!=200 or typeof(parsed)!=TYPE_DICTIONARY:
		if publisher_queue_label!=null:
			publisher_queue_label.text="No se pudo leer la biblioteca de clips."
		return
	publisher_clip_picker.clear()
	publisher_clip_paths.clear()
	for item in parsed.get("clips",[]):
		if typeof(item)!=TYPE_DICTIONARY:
			continue
		var relative_path:=str(item.get("clip",""))
		if relative_path.is_empty():
			continue
		publisher_clip_paths.append(relative_path)
		publisher_clip_picker.add_item(str(item.get("name",relative_path)))
	if publisher_queue_label!=null and publisher_clip_paths.is_empty():
		publisher_queue_label.text="Aún no hay clips en outputs/projects. Procesa un vídeo con Clipper primero."

func request_publisher_queue() -> void:
	if publisher_queue_request!=null:
		return
	publisher_queue_request=HTTPRequest.new()
	publisher_queue_request.timeout=8.0
	add_child(publisher_queue_request)
	publisher_queue_request.request_completed.connect(_on_publisher_queue_response.bind(publisher_queue_request))
	if publisher_queue_request.request(API_URL.replace("/api/status","/api/publisher/queue"))!=OK:
		publisher_queue_request.queue_free()
		publisher_queue_request=null
		phase_label.text="No se pudo actualizar la cola de Publisher."

func _on_publisher_queue_response(result: int,response_code: int,_headers: PackedStringArray,body: PackedByteArray,request_node: HTTPRequest) -> void:
	if publisher_queue_request==request_node:
		publisher_queue_request=null
	if is_instance_valid(request_node):
		request_node.queue_free()
	var parsed: Variant=JSON.parse_string(body.get_string_from_utf8())
	if result!=HTTPRequest.RESULT_SUCCESS or response_code!=200 or typeof(parsed)!=TYPE_DICTIONARY:
		if publisher_queue_label!=null:
			publisher_queue_label.text="No se pudo leer la cola local de Publisher."
		return
	publisher_queue_picker.clear()
	publisher_queue_ids.clear()
	var items: Array=parsed.get("queue",[])
	for item in items:
		if typeof(item)!=TYPE_DICTIONARY:
			continue
		var item_id:=str(item.get("id",""))
		if item_id.is_empty():
			continue
		publisher_queue_ids.append(item_id)
		var status_text: String="PENDIENTE DE REVISIÓN" if str(item.get("status",""))=="pending_approval" else "APROBADO PARA PUBLICACIÓN MANUAL" if str(item.get("status",""))=="approved_for_manual_publish" else "RECHAZADO"
		publisher_queue_picker.add_item("%s · %s · %s" % [str(item.get("platform","")),status_text,str(item.get("title","Borrador"))])
	if items.is_empty():
		publisher_queue_label.text="Cola vacía. Selecciona un clip y prepara un borrador."
		return
	var selected_index:=clampi(publisher_queue_picker.selected,0,items.size()-1)
	var selected_item: Dictionary=items[selected_index] if typeof(items[selected_index])==TYPE_DICTIONARY else {}
	var tags:=PackedStringArray()
	for tag in selected_item.get("hashtags",[]):
		tags.append(str(tag))
	publisher_queue_label.text="%s\n%s\n\n%s\n\n%s\n\n%s" % [str(selected_item.get("title","")),str(selected_item.get("description",""))," ".join(tags),str(selected_item.get("suggested_schedule","")),str(selected_item.get("publication_note",""))]

func prepare_publisher_draft(platform: String) -> void:
	if publisher_clip_paths.is_empty() or publisher_clip_picker.selected<0:
		phase_label.text="Actualiza la biblioteca y selecciona un clip terminado."
		return
	var language:=publisher_language_input.text.strip_edges().to_lower()
	if not ["es","en"].has(language):
		phase_label.text="Publisher admite es o en en esta fase."
		return
	post_action("/api/publisher/prepare",{"clip":publisher_clip_paths[publisher_clip_picker.selected],"platform":platform,"language":language})

func decide_publisher_draft(decision: String) -> void:
	if publisher_queue_ids.is_empty() or publisher_queue_picker.selected<0:
		phase_label.text="La cola no contiene borradores para revisar."
		return
	post_action("/api/publisher/decision",{"item_id":publisher_queue_ids[publisher_queue_picker.selected],"decision":decision})

func post_action(path: String, payload: Dictionary) -> void:
	if action_request != null:
		phase_label.text = "Espera a que termine la solicitud actual."
		return
	action_request = HTTPRequest.new()
	action_request.name = "Solicitud de tarea"
	action_request.timeout = 300.0 if path in ["/api/code/propose","/api/publisher/prepare"] else 35.0 if path=="/api/scout/search" else 20.0
	last_action_path=path
	add_child(action_request)
	action_request.request_completed.connect(_on_action_response)
	var headers := PackedStringArray(["Content-Type: application/json"])
	var body := JSON.stringify(payload)
	var code := action_request.request(API_URL.replace("/api/status",path),headers,HTTPClient.METHOD_POST,body)
	if code != OK:
		phase_label.text = "No se pudo conectar con la oficina local."
		action_request.queue_free()
		action_request = null
	else:
		phase_label.text = "Proponiendo un cambio local con Ollama…" if path=="/api/code/propose" else "Enviando solicitud local…"

func _on_action_response(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if result != HTTPRequest.RESULT_SUCCESS or parsed == null or response_code < 200 or response_code >= 300:
		var detail := str(parsed.get("error","No se pudo iniciar la tarea.")) if typeof(parsed)==TYPE_DICTIONARY else "No se pudo contactar con la oficina local."
		phase_label.text = detail
	elif last_action_path=="/api/scout/search" and typeof(parsed)==TYPE_DICTIONARY:
		render_scout_candidates(parsed)
	elif last_action_path=="/api/publisher/prepare" and typeof(parsed)==TYPE_DICTIONARY:
		var item: Dictionary=parsed.get("item",{})
		var prepared_tags:=PackedStringArray()
		for tag in item.get("hashtags",[]):
			prepared_tags.append(str(tag))
		result_meta_label.text="PUBLISHER · BORRADOR EN COLA · %s" % str(item.get("platform",""))
		result_output.text="%s\n\n%s\n\n%s\n\n%s" % [str(item.get("title","")),str(item.get("description",""))," ".join(prepared_tags),str(parsed.get("notice",""))]
		phase_label.text="Publisher preparó un borrador. Revísalo en la cola antes de aprobarlo."
	elif last_action_path=="/api/publisher/decision" and typeof(parsed)==TYPE_DICTIONARY:
		phase_label.text=str(parsed.get("notice","Decisión registrada."))
		result_meta_label.text="PUBLISHER · REVISIÓN HUMANA REGISTRADA"
	if last_action_path.begins_with("/api/publisher/"):
		request_publisher_queue()
	if action_request != null:
		action_request.queue_free()
		action_request = null
	request_status()

func render_scout_candidates(data: Dictionary) -> void:
	var candidates: Array=data.get("candidates",[])
	result_meta_label.text="SCOUT · %d VÍDEOS · %s" % [candidates.size(),str(data.get("source","Catálogo abierto"))]
	var output:=str(data.get("notice",""))+"\n\n"
	for index in range(candidates.size()):
		var item: Dictionary=candidates[index]
		output+="%d. %s · POTENCIAL %s/100\n" % [index+1,str(item.get("title","Sin título")),str(item.get("viral_potential_score","—"))]
		output+="Fuente: %s\nURL: %s\nDuración: %s\nLicencia: %s · %s\n" % [str(item.get("source","")),str(item.get("url","")),str(item.get("duration","No indicada")),str(item.get("license","No indicada")),str(item.get("creator","No indicado"))]
		output+="Momento: %s\nMotivo: %s\n\n" % [str(item.get("interesting_moment","Pendiente de análisis")),str(item.get("reason",""))]
	result_output.text=output if not candidates.is_empty() else "Scout no encontró vídeos que coincidan. Prueba otra temática.\n\n"+str(data.get("notice",""))
	phase_label.text="Scout encontró %d resultados. No se descargó contenido." % candidates.size()

func update_station(agent: Dictionary, state: String) -> void:
	var station: Dictionary = agent["station"]
	var monitor: MeshInstance3D = station["monitor"]
	var screen: MeshInstance3D = station["screen"]
	if state=="working":
		monitor.material_override=material(Color("182431"),Color("5bd8f0"),2.4)
		screen.material_override=material(Color("244c61"),Color("51cbeb"),2.4)
	elif state=="done":
		monitor.material_override=material(Color("182431"),Color("8de08b"),1.5)
		screen.material_override=material(Color("244c61"),Color("8de08b"),1.5)
	elif state=="error":
		monitor.material_override=material(Color("311f28"),Color("ff725d"),1.4)
		screen.material_override=material(Color("422831"),Color("ff725d"),1.4)
	else:
		monitor.material_override=material(Color("182431"),Color("41677b"),0.65)
		screen.material_override=material(Color("244c61"),Color("397e96"),0.7)

func send_to_work(agent: Dictionary) -> void:
	if agent["mode"]=="working" or agent["mode"]=="to-desk":
		return
	cancel_motion(agent)
	agent["cup"].visible=false
	set_agent_pose(agent,false)
	agent["mode"]="to-desk"
	set_activity(agent,"YENDO A SU PUESTO")
	walk_to_position(agent,agent["station"]["seat"],int(agent["generation"]),func():
		if agent["mode"]!="to-desk": return
		agent["mode"]="working"
		set_agent_pose(agent,true)
		set_activity(agent,"TRABAJANDO")
	)

func leave_work(agent: Dictionary, failed: bool=false) -> void:
	cancel_motion(agent)
	agent["cup"].visible=false
	set_agent_pose(agent,true)
	if failed:
		agent["mode"]="error"
		set_activity(agent,"ERROR")
	else:
		agent["mode"]="available"
		set_activity(agent,"Disponible")
	var break_kind:=str(requested_breaks.get(str(agent["id"]),""))
	requested_breaks.erase(str(agent["id"]))
	if break_kind!="": begin_break(agent,break_kind)

func set_agent_pose(agent: Dictionary, seated: bool) -> void:
	for i in range(agent["legs"].size()):
		var side: float = -0.13 if i==0 else 0.13
		if seated:
			agent["legs"][i].position=Vector3(side,0.67,-0.02)
			agent["legs"][i].rotation.x=PI/2.0
			agent["shoes"][i].position=Vector3(side,0.36,-0.34)
		else:
			agent["legs"][i].position=Vector3(side,0.48,0.02)
			agent["legs"][i].rotation.x=0.0
			agent["shoes"][i].position=Vector3(side,0.25,-0.02)
	for arm in agent["arms"]:
		arm.position.z=-0.1 if seated else -0.02
		arm.rotation.x=0.55 if seated else 0.0

func set_activity(agent: Dictionary, activity: String) -> void:
	agent["visual_status"]=activity
	var activity_upper:=activity.to_upper()
	if activity_upper in ["WORKING","TRABAJANDO"] or activity_upper.contains("YENDO A SU PUESTO"):
		agent["tag"].modulate=Color("66b7ff")
	elif activity_upper in ["ERROR","DISCONNECTED"] or activity_upper.contains("ERROR") or activity_upper.contains("DESCONECT"):
		agent["tag"].modulate=Color("ff716b")
	elif activity_upper.contains("CAFÉ") or activity_upper.contains("DESCANS") or activity_upper.contains("VOLVIENDO"):
		agent["tag"].modulate=Color("f2cf78")
	elif activity_upper.contains("INACTIVO"):
		agent["tag"].modulate=Color("89939e")
	else:
		agent["tag"].modulate=Color("8ddd91")
	agent["tag"].text="●  "+str(agent["spec"].get("name","Agente")).to_upper()+" · "+str(agent["spec"].get("role","AGENTE"))

func schedule_idle(agent: Dictionary, delay: float) -> void:
	# Un agente disponible espera instrucciones en su puesto; no pasea sin motivo.
	agent["timer"].stop()

func _on_idle_timeout(agent: Dictionary) -> void:
	if agent["mode"]=="on-break":
		end_break(agent)
	elif agent["mode"]=="walking":
		idle_move(agent)

func idle_move(agent: Dictionary) -> void:
	return

func begin_break(agent: Dictionary, kind: String) -> void:
	cancel_motion(agent)
	agent["mode"]="break-travel"
	set_activity(agent,"YENDO POR CAFÉ" if kind=="cafe" else "YENDO A DESCANSAR")
	var destination: String="cafe_stop" if kind=="cafe" else ("lounge_left" if randf()<0.5 else "lounge_stop")
	walk_to_position(agent,route_points[destination],int(agent["generation"]),func():
		if agent["mode"]!="break-travel": return
		agent["node"]=destination
		agent["mode"]="on-break"
		agent["steps"]=0
		if kind=="lounge": set_agent_pose(agent,true)
		agent["cup"].visible=kind=="cafe"
		set_activity(agent,"TOMANDO CAFÉ" if kind=="cafe" else "DESCANSANDO")
		var timer: Timer=agent["timer"]
		timer.wait_time=4.0+randf()*4.0
		timer.start()
	)

func end_break(agent: Dictionary) -> void:
	agent["cup"].visible=false
	set_agent_pose(agent,false)
	agent["mode"]="break-travel"
	set_activity(agent,"VOLVIENDO")
	var home_node: String=str(agent["station"]["access"])
	walk_to_position(agent,agent["station"]["seat"],int(agent["generation"]),func():
		agent["node"]=home_node
		agent["mode"]="available"
		agent["steps"]=0
		set_agent_pose(agent,true)
		set_activity(agent,"Disponible")
	)

func shortest_route(start: String, goal: String) -> Array[String]:
	if start==goal: return [start]
	var queue: Array[String]=[start]
	var previous: Dictionary={start:""}
	var cursor:=0
	while cursor<queue.size():
		var current: String=queue[cursor]
		cursor+=1
		for neighbor_value in route_graph.get(current,[]):
			var neighbor: String=str(neighbor_value)
			if previous.has(neighbor): continue
			previous[neighbor]=current
			if neighbor==goal:
				var path: Array[String]=[goal]
				var parent: String=current
				while parent!="":
					path.push_front(parent)
					if parent==start: break
					parent=str(previous.get(parent,""))
				return path
			queue.append(neighbor)
	return []

func walk_path(agent: Dictionary, path: Array[String], callback: Callable=Callable()) -> void:
	var generation: int=int(agent["generation"])
	for i in range(1,path.size()):
		if generation!=int(agent["generation"]): return
		var node_name: String=path[i]
		var destination: Vector3=route_points[node_name]
		var moved: bool=await walk_to_position(agent,destination,generation)
		if not moved: return
		agent["node"]=node_name
	if callback.is_valid() and generation==int(agent["generation"]):
		callback.call()

func walk_path_to(agent: Dictionary, path: Array[String], destination: Vector3, callback: Callable) -> void:
	var generation: int=int(agent["generation"])
	for i in range(1,path.size()):
		if generation!=int(agent["generation"]): return
		var node_name: String=path[i]
		var point: Vector3=route_points[node_name]
		var moved: bool=await walk_to_position(agent,point,generation)
		if not moved: return
		agent["node"]=node_name
	if generation!=int(agent["generation"]): return
	var arrived: bool=await walk_to_position(agent,destination,generation)
	if arrived and generation==int(agent["generation"]) and callback.is_valid():
		callback.call()

func walk_to_position(agent: Dictionary, destination: Vector3, generation: int, callback: Callable=Callable()) -> bool:
	if generation!=int(agent["generation"]): return false
	if not navigation_ready:
		for _frame in range(240):
			if generation!=int(agent["generation"]): return false
			if navigation_ready: break
			await get_tree().physics_frame
		if not navigation_ready:
			agent["mode"]="error"
			set_activity(agent,"ERROR")
			show_agent_notification(agent,"La navegación de la oficina no se ha podido preparar.",true)
			return false
	var actor: Node3D=agent["actor"]
	var nav: NavigationAgent3D=agent["navigation"]
	nav.avoidance_enabled=true
	var world_destination:=destination
	world_destination.y=actor.global_position.y
	nav.target_position=world_destination
	await get_tree().physics_frame
	# NavigationAgent3D no calcula la primera ruta hasta esta llamada.
	var initial_next_position:=nav.get_next_path_position()
	var stuck_time:=0.0
	var previous_position:=actor.global_position
	var physics_delta:=1.0/60.0
	var frame_count:=0
	while generation==int(agent["generation"]) and not nav.is_navigation_finished() and frame_count<1800:
		frame_count+=1
		await get_tree().physics_frame
		if generation!=int(agent["generation"]):
			nav.avoidance_enabled=false
			return false
		var next_position:=nav.get_next_path_position()
		var direction:=next_position-actor.global_position
		direction.y=0.0
		if direction.length()<0.03:
			nav.set_velocity(Vector3.ZERO)
			continue
		direction=direction.normalized()
		var requested_velocity:=direction*1.25
		nav.set_velocity(requested_velocity)
		var safe_velocity: Vector3=await nav.velocity_computed
		if generation!=int(agent["generation"]):
			nav.avoidance_enabled=false
			return false
		physics_delta=1.0/maxf(Engine.physics_ticks_per_second,1)
		var before:=actor.global_position
		var proposed:=before+Vector3(safe_velocity.x,0.0,safe_velocity.z)*physics_delta
		var nearest_walkable:=NavigationServer3D.map_get_closest_point(nav.get_navigation_map(),proposed)
		var correction:=Vector2(nearest_walkable.x-proposed.x,nearest_walkable.z-proposed.z)
		if correction.length()>0.16:
			nav.set_velocity(Vector3.ZERO)
			stuck_time+=physics_delta
			if stuck_time>2.5:
				nav.target_position=world_destination
				stuck_time=0.0
			continue
		actor.global_position=Vector3(nearest_walkable.x,before.y,nearest_walkable.z)
		if Vector2(actor.global_position.x-before.x,actor.global_position.z-before.z).length()<0.004:
			stuck_time+=physics_delta
		else:
			stuck_time=0.0
			if Vector2(actor.global_position.x-previous_position.x,actor.global_position.z-previous_position.z).length()>0.08:
				var horizontal:=Vector3(actor.global_position.x-before.x,0.0,actor.global_position.z-before.z)
				if horizontal.length()>0.01: actor.look_at(actor.global_position+horizontal,Vector3.UP)
			previous_position=actor.global_position
		if stuck_time>2.5:
			nav.target_position=world_destination
			stuck_time=0.0
	if generation!=int(agent["generation"]): return false
	if frame_count>=1800 or nav.is_target_reachable()==false:
		nav.avoidance_enabled=false
		agent["mode"]="error"
		set_activity(agent,"ERROR")
		show_agent_notification(agent,"No encuentro una ruta libre hasta su destino.",true)
		return false
	nav.avoidance_enabled=false
	if callback.is_valid(): callback.call()
	return true

func cancel_motion(agent: Dictionary) -> void:
	var timer: Timer=agent["timer"]
	timer.stop()
	var nav: NavigationAgent3D=agent.get("navigation")
	if nav!=null:
		nav.avoidance_enabled=false
	agent["generation"]=int(agent["generation"])+1
	var tween: Variant=agent["tween"]
	if tween is Tween and tween.is_running():
		tween.kill()


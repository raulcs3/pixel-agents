extends Node3D

const API_URL := "http://127.0.0.1:8774/api/status"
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
var clipper_aspect_picker: OptionButton
var clipper_resolution_picker: OptionButton
var clipper_subtitles_enabled: CheckBox
var clipper_subtitle_style_picker: OptionButton
var clipper_subtitle_size_picker: OptionButton
var clipper_subtitle_position_picker: OptionButton
var clipper_edit_style_picker: OptionButton
var clipper_edit_pace_picker: OptionButton
var clipper_export_format_picker: OptionButton
var clipper_music_volume_slider: HSlider
var clipper_music_file := ""
var clipper_music_label: Label
var clipper_music_dialog: FileDialog
var clipper_profile_picker: OptionButton
var clipper_profiles_status: Label
var clipper_profiles_request: HTTPRequest
var clipper_profiles_data: Array[Dictionary]=[]
var clipper_default_profile_id := "tiktok"
var clipper_selected_profile_id := ""
var clipper_profile_name_dialog: ConfirmationDialog
var clipper_profile_name_input: LineEdit
var clipper_profile_name_action := "create"
var clipper_profile_delete_dialog: ConfirmationDialog
var clipper_reference_picker: OptionButton
var clipper_reference_style_picker: OptionButton
var clipper_reference_file_dialog: FileDialog
var clipper_reference_name_input: LineEdit
var clipper_reference_instructions_input: TextEdit
var clipper_reference_file_label: Label
var clipper_reference_status: Label
var clipper_reference_request: HTTPRequest
var clipper_references_data: Array[Dictionary]=[]
var clipper_reference_filename := ""
var clipper_selected_reference_id := ""
var clipper_reference_style_id := ""
var clipper_preferences_status: Label
var clipper_preferences_save_button: Button
var clipper_profile_request: HTTPRequest
var clipper_profile_retry_after_msec := 0
var clipper_profile_data: Dictionary = {}
var clipper_profile_error := ""
var clipper_profile_loading := false
var clipper_profile_save_after_load := false
var clipper_settings_dirty := false
var clipper_personal_card: VBoxContainer
var clipper_experience_label: Label
var clipper_experience_bar: ProgressBar
var clipper_task_stats_label: Label
var clipper_personality_label: Label
var clipper_skills_label: Label
var clipper_preferences_pending_run := false
var clipper_talent_window: Window
var clipper_talent_list: VBoxContainer
var clipper_talent_summary: Label
var clipper_automation_window: Window
var clipper_automation_request: HTTPRequest
var clipper_automation_list: VBoxContainer
var clipper_automation_status: Label
var clipper_automation_name: LineEdit
var clipper_automation_source: LineEdit
var clipper_automation_destination: LineEdit
var clipper_automation_profile: OptionButton
var clipper_automation_interval: OptionButton
var clipper_automation_count: OptionButton
var clipper_automation_age: SpinBox
var clipper_automation_mode: OptionButton
var clipper_automation_directory_dialog: FileDialog
var clipper_automation_directory_target := "source"
var clipper_automation_edit_id := ""
var clipper_automation_data: Array[Dictionary] = []
var clipper_automation_pending: Array[Dictionary] = []
var clipper_pending_job_settings: Dictionary = {}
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
var workspace_panel: PanelContainer
var workspace_tabs: TabContainer
var workspace_agent_list: VBoxContainer
var workspace_agent_detail: VBoxContainer
var workspace_chat_transcript: RichTextLabel
var workspace_chat_input: LineEdit
var workspace_chat_hint: Label
var workspace_chat_session_picker: OptionButton
var workspace_tasks_panel: HBoxContainer
var workspace_task_columns: Dictionary = {}
var workspace_task_summary: Label
var workspace_ops_summary: Label
var workspace_kanban_summary: Label
var workspace_ops_events_list: VBoxContainer
var workspace_events_list: VBoxContainer
var workspace_marketplace_list: VBoxContainer
var workspace_analytics_label: Label
var workspace_status_label: Label
var workspace_chat_signature := ""
var workspace_chat_sessions_request: HTTPRequest
var workspace_button: MenuButton
var hud_root_control: Control
var workspace_transition_tween: Tween
var workspace_saved_rect := Rect2()
var workspace_dragging := false
var workspace_resizing := false
var workspace_drag_offset := Vector2.ZERO
var workspace_resize_start_mouse := Vector2.ZERO
var workspace_resize_start_size := Vector2.ZERO
var floating_window_rects: Dictionary = {}
var floating_drag_panel: Control
var floating_drag_key := ""
var floating_drag_offset := Vector2.ZERO
var floating_resize_panel: Control
var floating_resize_key := ""
var floating_resize_start_mouse := Vector2.ZERO
var floating_resize_start_size := Vector2.ZERO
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
var agent_selector_panel: PanelContainer
var agent_selector_row: HBoxContainer
var agent_selector_buttons: Dictionary = {}
var camera_zoom := 1.0
var camera_home_offset := Vector3(12.0,11.8,14.0)
var camera_focus_point := Vector3(0,1.0,-0.2)
var camera_previous_window_mode := Window.MODE_MAXIMIZED
var window_start_mode := "maximized"
var preferred_window_size := Vector2i(1280,800)
var window_start_mode_picker: OptionButton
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
var motion_owner_id := ""
var break_reservation_agent_id := ""
var welcome_panel: PanelContainer
var welcome_label: Label
var welcome_complete := false

func _ready() -> void:
	randomize()
	load_agent_appearance_catalog()
	load_ui_preferences()
	get_window().min_size=Vector2i(1120,700)
	get_window().size=preferred_window_size
	get_window().mode=Window.MODE_MAXIMIZED if window_start_mode=="maximized" else Window.MODE_WINDOWED
	get_tree().root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_EXPAND
	get_tree().root.content_scale_factor=ui_scale_factor
	get_window().size_changed.connect(save_ui_preferences)
	build_scene()
	apply_default_agent_roster()
	start_welcome_sequence()
	build_room_signs()
	setup_api()
	request_status()
	request_clipper_profile(false)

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

func _update_agent_tag_layout() -> void:
	if camera==null or not is_instance_valid(camera):
		return
	var viewport_size:=get_viewport().get_visible_rect().size
	if viewport_size.y<=0.0:
		return
	var pixels_per_unit_base:=viewport_size.y/(2.0*tan(deg_to_rad(camera.fov*0.5)))
	var placed: Array[Vector2]=[]
	for agent in agents:
		if not bool(agent.get("active",true)) or not is_instance_valid(agent.get("actor")) or not is_instance_valid(agent.get("tag")):
			continue
		var actor: Node3D=agent["actor"]
		var tag: Label3D=agent["tag"]
		var anchor:=actor.global_position+Vector3(0,2.72,0)
		var distance:=maxf(camera.global_position.distance_to(anchor),0.1)
		var pixels_per_unit:=pixels_per_unit_base/distance
		var vertical_offset_px:=0.0
		var screen_point:=camera.unproject_position(anchor)
		var candidate:=screen_point
		var attempts:=0
		while attempts<placed.size()+1:
			var overlaps:=false
			for occupied in placed:
				if absf(candidate.x-occupied.x)<190.0 and absf(candidate.y-occupied.y)<30.0:
					overlaps=true
					break
			if not overlaps:
				break
			vertical_offset_px+=32.0
			candidate=screen_point-Vector2(0,vertical_offset_px)
			attempts+=1
		placed.append(candidate)
		tag.global_position=anchor+camera.global_basis.y*(vertical_offset_px/maxf(pixels_per_unit,1.0))
func _process(delta: float) -> void:
	animation_time += delta
	_update_agent_tag_layout()
	for agent in agents:
		if not bool(agent.get("active",true)):
			continue
		var moving: bool = ["walking", "roaming", "to-desk", "break-travel", "returning"].has(agent["mode"])
		var actor: Node3D=agent["actor"]
		for i in range(agent["legs"].size()):
			var leg: MeshInstance3D = agent["legs"][i]
			leg.rotation.x = sin(animation_time * 8.0 + float(i) * PI) * 0.17 if moving else (PI/2.0 if bool(agent.get("seated",false)) else 0.0)
			leg.rotation.z = sin(animation_time * 8.0 + float(i) * PI) * 0.025 if moving else 0.0
		for i in range(agent["arms"].size()):
			var arm: MeshInstance3D = agent["arms"][i]
			if agent["mode"]=="greeting":
				arm.rotation.x=0.15
				arm.rotation.z=(0.9 if i==1 else -0.55)+sin(animation_time*8.0+float(i)*PI)*0.24
			elif moving:
				arm.rotation.x = sin(animation_time * 8.0 + float(i + 1) * PI) * 0.13
				arm.rotation.z = sin(animation_time * 8.0 + float(i + 1) * PI) * 0.035
			elif agent["mode"]=="working":
				arm.rotation.x=0.55+sin(animation_time*2.0+float(i)*PI)*0.025
			elif agent["mode"] in ["available","on-break"]:
				arm.rotation.x=0.55+sin(animation_time*1.8+float(i)*PI)*0.025
		if moving:
			var facing: Vector3=agent.get("facing_direction",Vector3.ZERO)
			if facing.length()>0.01:
				var target_yaw:=atan2(-facing.x,-facing.z)
				actor.rotation.y=lerp_angle(actor.rotation.y,target_yaw,minf(1.0,delta*6.5))
		if agent["cup"].visible:
			agent["cup"].position.y=0.92+sin(animation_time*2.0)*0.018

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		if floating_drag_panel!=null and is_instance_valid(floating_drag_panel):
			floating_drag_panel.global_position=event.global_position-floating_drag_offset
			_clamp_floating_window(floating_drag_panel,Vector2(260,180))
			get_viewport().set_input_as_handled()
			return
		if floating_resize_panel!=null and is_instance_valid(floating_resize_panel):
			floating_resize_panel.size=floating_resize_start_size+(event.global_position-floating_resize_start_mouse)
			_clamp_floating_window(floating_resize_panel,_floating_window_min_size(floating_resize_key))
			get_viewport().set_input_as_handled()
			return
		if workspace_dragging and workspace_panel!=null:
			workspace_panel.position=event.global_position-workspace_drag_offset
			_clamp_workspace_rect()
			get_viewport().set_input_as_handled()
			return
		if workspace_resizing and workspace_panel!=null:
			workspace_panel.size=workspace_resize_start_size+(event.global_position-workspace_resize_start_mouse)
			_clamp_workspace_rect()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventMouseButton and not event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		if floating_drag_panel!=null or floating_resize_panel!=null:
			_finish_floating_window_interaction()
			get_viewport().set_input_as_handled()
			return
		if workspace_dragging or workspace_resizing:
			workspace_dragging=false
			workspace_resizing=false
			_clamp_workspace_rect()
			save_ui_preferences()
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
		if settings_overlay!=null and settings_overlay.visible:
			settings_overlay.hide()
			get_viewport().set_input_as_handled()
			return
		if workspace_panel!=null and workspace_panel.visible:
			toggle_agent_workspace()
			get_viewport().set_input_as_handled()
			return
		if roster_panel!=null and roster_panel.visible:
			roster_panel.hide()
			get_viewport().set_input_as_handled()
			return
		if context_panel!=null and context_panel.visible:
			context_panel.hide()
			get_viewport().set_input_as_handled()
			return
	if not (event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]):
		return
	for ui_control in [work_panel_control,top_bar_panel,roster_panel,context_panel,agent_selector_panel,workspace_panel,notification_panel,welcome_panel,chat_panel,settings_overlay]:
		if ui_control!=null and is_instance_valid(ui_control) and ui_control.visible and ui_control.get_global_rect().has_point(event.position):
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
			var recent: String="Sin actividad registrada todavía."
			for task in latest_api_data.get("task_history",[]):
				if str(task.get("agent_id",""))==agent_id:
					recent=str(task.get("task","Actividad reciente"))
					if recent.length()>72: recent=recent.substr(0,69)+"…"
					break
			child.text=str(spec.get("name",agent_id)).to_upper()+" · "+str(spec.get("role","AGENTE"))+"\n●  "+_workspace_status_for(agent_id)+"\nÚltima actividad: "+recent
	var panel_size:=Vector2(245,205)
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
		if break_reservation_agent_id!="" and break_reservation_agent_id!=agent_id:
			requested_breaks[agent_id]=kind
			phase_label.text="La pausa se pondrá en cola; solo un agente usa las zonas de descanso a la vez."
			return
		begin_break(agent,kind,false)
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
	# El hueco central del tabique queda despejado; los antiguos topes atravesaban la ruta del enlace.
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
		var actor: Node3D = avatar["root"]
		actor.position = station["standby"]
		add_child(actor)
		var timer := Timer.new()
		timer.one_shot = true
		add_child(timer)
		var agent: Dictionary = {
			"id":str(spec["id"]), "name":str(spec["name"]), "spec":spec, "slot_spec":spec.duplicate(true), "active":true,
			"actor":actor, "station":station, "legs":avatar["legs"], "shoes":avatar["shoes"],
			"arms":avatar["arms"], "tag":avatar["tag"], "cup":avatar["cup"], "ring":avatar["ring"],
		"node":str(station["standby_node"]), "previous":"", "mode":"available", "steps":0,
			"generation":0, "timer":timer, "tween":null, "navigation":null,
		"last_status":"idle", "last_task_id":"", "last_notification_task_id":"",
		"ambient_break":false, "ambient_trips":0, "facing_direction":Vector3.ZERO, "seated":false
		}
		var nav_agent:=NavigationAgent3D.new()
		nav_agent.name="Navegación · "+str(spec["name"])
		nav_agent.radius=0.28
		nav_agent.height=1.85
		nav_agent.path_desired_distance=0.20
		nav_agent.target_desired_distance=0.24
		nav_agent.path_height_offset=0.225
		nav_agent.avoidance_enabled=false
		nav_agent.neighbor_distance=2.2
		nav_agent.max_neighbors=8
		nav_agent.time_horizon_agents=1.6
		nav_agent.max_speed=1.05
		actor.add_child(nav_agent)
		agent["navigation"]=nav_agent
		set_agent_pose(agent,false)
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
	create_agent_selector_hud()
	create_welcome_hud()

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
		"north_west":Vector3(-4.6,0,-4.25), "north_east":Vector3(1.65,0,-4.25),
		"east_mid":Vector3(1.65,0,-0.72), "east_south":Vector3(1.65,0,3.65),
		"south_west":Vector3(-4.6,0,3.65), "west_mid":Vector3(-4.6,0,-0.72),
		"door_office":Vector3(2.02,0,0.0), "door_cafe":Vector3(2.75,0,0.28),
		"door_lounge":Vector3(2.75,0,-0.28),
		"cafe_lane":Vector3(2.82,0,3.35), "cafe_stop":Vector3(2.85,0,3.42),
		"lounge_lane":Vector3(2.82,0,-1.0), "lounge_approach":Vector3(3.12,0,-1.0),
		"lounge_left":Vector3(3.12,0,-2.78), "lounge_stop_lane":Vector3(3.12,0,-3.05),
		"lounge_right":Vector3(5.55,0,-1.0), "lounge_stop":Vector3(4.9,0,-3.05)
	}
	route_graph.clear()
	for point_name in route_points.keys():
		route_graph[point_name] = []
	for edge in [
		["north_east","east_mid"], ["west_mid","south_west"],
		["east_mid","door_office"], ["door_office","door_cafe"], ["door_office","door_lounge"],
		["door_cafe","cafe_lane"], ["cafe_lane","cafe_stop"],
		["door_lounge","lounge_lane"], ["lounge_lane","lounge_left"],
		["lounge_lane","lounge_approach"], ["lounge_approach","lounge_stop_lane"],
		["lounge_stop_lane","lounge_stop"], ["lounge_stop_lane","lounge_left"]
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
	var standby_position := seat_position+Vector3(0.72,0,0)
	var chair := make_chair(self,seat_position,Color("3d5661"))
	var access_node := "lane_"+str(spec["id"])
	var standby_node := "standby_"+str(spec["id"])
	var access_point: Vector3=route_points[access_node]
	route_points[standby_node]=Vector3(standby_position.x,0,access_point.z)
	route_graph[standby_node]=[]
	connect_route(access_node,standby_node)
	return {"root":root,"monitor":monitor,"screen":screen,"screen_ui":screen_ui,"chair":chair,
		"seat":seat_position,"standby":standby_position,"standby_node":standby_node,"access":access_node,"screen_home":Color("244c61")}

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
	# La parte superior del asiento queda alineada con la base del torso del avatar;
	# así el asiento sostiene la postura sin atravesar el cuerpo.
	box(chair,"Asiento",Vector3(0.59,0.14,0.54),Vector3(0,0.64,0.05),color)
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
		var agent_id:=str(agent["id"])
		set_selected_agent(agent_id)
		var screen_point:=camera.unproject_position(agent["actor"].global_position+Vector3(0,2.0,0))
		show_agent_context(agent_id,screen_point)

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
	update_agent_selector_selection()
	if workspace_panel!=null and workspace_panel.visible:
		render_agent_workspace()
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
	notification_panel.z_index=55
	notification_panel.anchor_left=0.29
	notification_panel.anchor_right=0.70
	notification_panel.anchor_top=0.225
	notification_panel.anchor_bottom=0.295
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

func create_agent_selector_hud() -> void:
	var hud_root:=get_node_or_null("HUD · API real/Superficie de interfaz") as Control
	if hud_root==null: return
	agent_selector_panel=PanelContainer.new()
	agent_selector_panel.name="Selector rápido de agentes"
	agent_selector_panel.anchor_left=0.275
	agent_selector_panel.anchor_right=0.485
	agent_selector_panel.anchor_top=0.125
	agent_selector_panel.anchor_bottom=0.205
	agent_selector_panel.custom_minimum_size=Vector2(0,66)
	agent_selector_panel.add_theme_stylebox_override("panel",make_panel_style(Color("111923",0.96),Color("b9824b")))
	hud_root.add_child(agent_selector_panel)
	agent_selector_row=HBoxContainer.new()
	agent_selector_row.add_theme_constant_override("separation",4)
	agent_selector_panel.add_child(agent_selector_row)
	refresh_agent_selector()

func make_agent_portrait(spec: Dictionary) -> Texture2D:
	var image:=Image.create_empty(48,48,false,Image.FORMAT_RGBA8)
	image.fill(Color("213544"))
	var skin:=Color(str(spec.get("skin","c98461")))
	var hair:=Color(str(spec.get("hair","25252c")))
	var shirt:=Color(str(spec.get("shirt","287b9d")))
	image.fill_rect(Rect2i(10,7,28,26),hair)
	image.fill_rect(Rect2i(13,13,22,21),skin)
	image.fill_rect(Rect2i(10,13,4,8),skin)
	image.fill_rect(Rect2i(34,13,4,8),skin)
	image.fill_rect(Rect2i(13,12,22,4),hair)
	image.fill_rect(Rect2i(18,21,3,3),Color("201e25"))
	image.fill_rect(Rect2i(27,21,3,3),Color("201e25"))
	if bool(spec.get("glasses",false)):
		image.fill_rect(Rect2i(16,20,8,2),Color("202a31"))
		image.fill_rect(Rect2i(25,20,8,2),Color("202a31"))
	image.fill_rect(Rect2i(20,33,8,5),skin)
	image.fill_rect(Rect2i(8,38,32,10),shirt)
	return ImageTexture.create_from_image(image)

func refresh_agent_selector() -> void:
	if agent_selector_row==null: return
	for child in agent_selector_row.get_children():
		agent_selector_row.remove_child(child)
		child.queue_free()
	agent_selector_buttons.clear()
	for agent in agents:
		if not bool(agent.get("active",false)): continue
		var agent_id:=str(agent["id"])
		var spec: Dictionary=agent["spec"]
		var button:=Button.new()
		button.custom_minimum_size=Vector2(108,54)
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button.tooltip_text="Seleccionar a "+str(spec.get("name","Agente"))+" · "+str(spec.get("role",""))
		button.add_theme_stylebox_override("normal",make_panel_style(Color("17212c"),Color("35495b")))
		button.add_theme_stylebox_override("hover",make_panel_style(Color("243445"),Color("8b9dad")))
		button.add_theme_stylebox_override("pressed",make_panel_style(Color("263b42"),Color("8ddd91")))
		var content:=HBoxContainer.new()
		content.add_theme_constant_override("separation",5)
		button.add_child(content)
		var portrait:=TextureRect.new()
		portrait.custom_minimum_size=Vector2(35,35)
		portrait.texture=make_agent_portrait(spec)
		portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		content.add_child(portrait)
		var name_stack:=VBoxContainer.new()
		name_stack.alignment=BoxContainer.ALIGNMENT_CENTER
		name_stack.add_theme_constant_override("separation",0)
		content.add_child(name_stack)
		var name_label:=Label.new()
		name_label.text=str(spec.get("name","Agente"))
		name_label.add_theme_font_size_override("font_size",11)
		name_stack.add_child(name_label)
		var role_label:=Label.new()
		role_label.text=str(spec.get("role","" )).to_upper()
		role_label.add_theme_font_size_override("font_size",8)
		role_label.add_theme_color_override("font_color",Color("9fb4c8"))
		name_stack.add_child(role_label)
		button.pressed.connect(set_selected_agent.bind(agent_id))
		agent_selector_row.add_child(button)
		agent_selector_buttons[agent_id]=button
	update_agent_selector_selection()

func update_agent_selector_selection() -> void:
	for agent_id_value in agent_selector_buttons:
		var agent_id:=str(agent_id_value)
		var button:=agent_selector_buttons[agent_id] as Button
		if button==null: continue
		var selected:=agent_id==selected_agent_id
		button.add_theme_stylebox_override("normal",make_panel_style(Color("263b42") if selected else Color("17212c"),Color("e3bd63") if selected else Color("35495b")))
		button.add_theme_color_override("font_color",Color("f3d78d") if selected else Color("d5e5ee"))

func create_welcome_hud() -> void:
	var hud_root:=get_node_or_null("HUD · API real/Superficie de interfaz") as Control
	if hud_root==null: return
	welcome_panel=PanelContainer.new()
	welcome_panel.name="Bienvenida de la oficina"
	welcome_panel.anchor_left=0.28
	welcome_panel.anchor_right=0.72
	welcome_panel.anchor_top=0.075
	welcome_panel.anchor_bottom=0.16
	welcome_panel.custom_minimum_size=Vector2(0,72)
	welcome_panel.add_theme_stylebox_override("panel",make_panel_style(Color("17212c",0.96),Color("d8b778")))
	welcome_panel.visible=false
	hud_root.add_child(welcome_panel)
	var content:=VBoxContainer.new()
	content.add_theme_constant_override("separation",3)
	welcome_panel.add_child(content)
	var title:=Label.new()
	title.text="¡Bienvenido a Pixel Agents!"
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size",17)
	title.add_theme_color_override("font_color",Color("f1d69b"))
	content.add_child(title)
	welcome_label=Label.new()
	welcome_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	welcome_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	welcome_label.add_theme_font_size_override("font_size",12)
	welcome_label.add_theme_color_override("font_color",Color("d5e5ee"))
	content.add_child(welcome_label)

func start_welcome_sequence() -> void:
	var active_agents: Array[Dictionary]=[]
	for agent in agents:
		if bool(agent.get("active",false)):
			active_agents.append(agent)
	if active_agents.is_empty():
		welcome_complete=true
		return
	active_agents.sort_custom(func(a: Dictionary,b: Dictionary)->bool:
		var priority: Dictionary={"news":0,"presenter":1,"publisher":2}
		return int(priority.get(str(a.get("id","")),10))<int(priority.get(str(b.get("id","")),10))
	)
	var formation: Array[Vector3]=[
		Vector3(-2.25,0,-0.20), Vector3(-1.40,0,-0.20), Vector3(-0.55,0,-0.20)
	]
	var names: PackedStringArray=[]
	for index in range(active_agents.size()):
		var agent:=active_agents[index]
		cancel_motion(agent)
		(agent["timer"] as Timer).stop()
		var position: Vector3=formation[index] if index<formation.size() else Vector3(-1.4,0,-0.2)+Vector3(cos(TAU*float(index)/float(active_agents.size()))*1.3,0,sin(TAU*float(index)/float(active_agents.size()))*1.0)
		(agent["actor"] as Node3D).global_position=position
		agent["node"]=nearest_route_node(position)
		agent["mode"]="greeting"
		agent["ambient_break"]=false
		set_agent_pose(agent,false)
		var toward_visitor:=Vector3(0.7,0,1.0)
		(agent["actor"] as Node3D).rotation.y=atan2(-toward_visitor.x,-toward_visitor.z)
		set_activity(agent,"DÁNDOTE LA BIENVENIDA")
		names.append(str(agent["spec"].get("name","Agente")))
	if welcome_label!=null:
		var team_names:=format_agent_names(names)
		welcome_label.text="%s te da la bienvenida. Estamos listos para ayudarte." % team_names
		welcome_panel.show()
	await get_tree().create_timer(3.8).timeout
	if welcome_panel!=null: welcome_panel.hide()
	var staged_agents: Array[Dictionary]=[]
	var staging_order: Array[int]=[]
	if active_agents.size()>=3:
		staging_order=[1,2,0]
		for index in range(3,active_agents.size()): staging_order.append(index)
	else:
		for index in range(active_agents.size()): staging_order.append(index)
	for index in staging_order:
		var agent:=active_agents[index]
		if not bool(agent.get("active",false)) or str(agent.get("mode",""))!="greeting":
			continue
		agent["mode"]="roaming"
		set_agent_pose(agent,false)
		set_activity(agent,"PREPARANDO SU PASEO")
		var home_node:=str(agent["station"]["standby_node"])
		var home_point: Vector3=agent["station"]["standby"]
		var moved: bool=await walk_via_route(agent,home_node,home_point,int(agent["generation"]))
		if moved and str(agent.get("mode",""))=="roaming":
			staged_agents.append(agent)
	for index in range(staged_agents.size()):
		var agent:=staged_agents[index]
		if not bool(agent.get("active",false)) or str(agent.get("mode",""))!="roaming":
			continue
		agent["mode"]="available"
		set_activity(agent,"Disponible")
		schedule_idle(agent,randf_range(3.0,6.0)+float(index)*0.6)
	welcome_complete=true

func format_agent_names(names: PackedStringArray) -> String:
	if names.is_empty(): return "Tu equipo"
	if names.size()==1: return names[0]
	if names.size()==2: return names[0]+" y "+names[1]
	var leading: PackedStringArray=[]
	for index in range(names.size()-1):
		leading.append(names[index])
	return ", ".join(leading)+" y "+names[names.size()-1]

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
	hud_root_control=hud_root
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
	workspace_button=MenuButton.new()
	workspace_button.text="HERRAMIENTAS  ▾"
	workspace_button.tooltip_text="Abrir la oficina o navegar por los espacios de trabajo"
	workspace_button.custom_minimum_size=Vector2(148,38)
	var workspace_popup:=workspace_button.get_popup()
	workspace_popup.add_item("Oficina 3D",0)
	workspace_popup.add_separator()
	workspace_popup.add_item("Centro de agentes",1)
	workspace_popup.add_item("Centro de operaciones",2)
	workspace_popup.add_item("Kanban de tareas",3)
	workspace_popup.add_item("Consola de eventos",4)
	workspace_popup.add_item("Analítica",5)
	workspace_popup.add_item("Agentes disponibles",6)
	workspace_popup.id_pressed.connect(_on_workspace_menu_item)
	header_row.add_child(workspace_button)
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
	clipper_personal_card=VBoxContainer.new()
	clipper_personal_card.name="Ficha personal de Clipper"
	clipper_personal_card.add_theme_constant_override("separation",5)
	var clipper_card_title:=Label.new()
	clipper_card_title.text="FICHA DE CLIPPER"
	clipper_card_title.add_theme_font_size_override("font_size",11)
	clipper_card_title.add_theme_color_override("font_color",Color("e7c879"))
	clipper_personal_card.add_child(clipper_card_title)
	clipper_personality_label=Label.new()
	clipper_personality_label.text="Editor audiovisual cercano y meticuloso."
	clipper_personality_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	clipper_personality_label.add_theme_font_size_override("font_size",10)
	clipper_personality_label.add_theme_color_override("font_color",Color("c2ccd5"))
	clipper_personal_card.add_child(clipper_personality_label)
	clipper_experience_label=Label.new()
	clipper_experience_label.text="Nivel 1 · 0 XP"
	clipper_experience_label.add_theme_font_size_override("font_size",10)
	clipper_experience_label.add_theme_color_override("font_color",Color("b5bfc2"))
	clipper_personal_card.add_child(clipper_experience_label)
	clipper_experience_bar=ProgressBar.new()
	clipper_experience_bar.min_value=0
	clipper_experience_bar.max_value=100
	clipper_experience_bar.value=0
	clipper_experience_bar.show_percentage=true
	clipper_experience_bar.custom_minimum_size=Vector2(0,15)
	clipper_personal_card.add_child(clipper_experience_bar)
	clipper_task_stats_label=Label.new()
	clipper_task_stats_label.text="Ediciones: 0 completadas · 0 con error"
	clipper_task_stats_label.add_theme_font_size_override("font_size",9)
	clipper_task_stats_label.add_theme_color_override("font_color",Color("9db2c5"))
	clipper_personal_card.add_child(clipper_task_stats_label)
	var experience_hint:=Label.new()
	experience_hint.text="Cada trabajo de edición completado suma 20 XP. Las herramientas básicas nunca se bloquean."
	experience_hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	experience_hint.add_theme_font_size_override("font_size",9)
	experience_hint.add_theme_color_override("font_color",Color("9db2c5"))
	clipper_personal_card.add_child(experience_hint)
	clipper_skills_label=Label.new()
	clipper_skills_label.text="Habilidades activas: importar · transcribir · seleccionar · subtitular · previsualizar"
	clipper_skills_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	clipper_skills_label.add_theme_font_size_override("font_size",10)
	clipper_skills_label.add_theme_color_override("font_color",Color("b5bfc2"))
	clipper_personal_card.add_child(clipper_skills_label)
	var clipper_talent_button:=Button.new()
	clipper_talent_button.text="Ver evolución y habilidades"
	clipper_talent_button.pressed.connect(open_clipper_talent_tree)
	clipper_personal_card.add_child(clipper_talent_button)
	var clipper_profile_button:=Button.new()
	clipper_profile_button.text="Configurar como editor"
	clipper_profile_button.pressed.connect(open_clipper_settings)
	clipper_personal_card.add_child(clipper_profile_button)
	var clipper_automations_button:=Button.new()
	clipper_automations_button.text="Automatizaciones locales"
	clipper_automations_button.pressed.connect(open_clipper_automations)
	clipper_personal_card.add_child(clipper_automations_button)
	var clipper_history_button:=Button.new()
	clipper_history_button.text="Ver historial de trabajos"
	clipper_history_button.pressed.connect(open_clipper_history)
	clipper_personal_card.add_child(clipper_history_button)
	var clipper_chat_button:=Button.new()
	clipper_chat_button.text="Hablar con Clipper"
	clipper_chat_button.pressed.connect(focus_chat_input)
	clipper_personal_card.add_child(clipper_chat_button)
	profile_stack.add_child(clipper_personal_card)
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
	profile_stack.move_child(clipper_personal_card,5)
	profile_stack.move_child(current_task_label,6)
	profile_stack.move_child(clipper_progress_section,7)
	profile_stack.move_child(clip_preview_section,8)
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
	clipper_info.text="Procesa vídeos locales autorizados y genera MP4 en 9:16, 16:9 o 1:1, con subtítulos opcionales y previsualizaciones."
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
	build_agent_workspace(hud_root)
	build_agent_manager(hud_root)
	context_panel=PanelContainer.new()
	context_panel.name="Menú del agente"
	context_panel.z_index=60
	context_panel.custom_minimum_size=Vector2(245,205)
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
	var conversation_button:=Button.new()
	conversation_button.text="Abrir ficha y conversación"
	conversation_button.pressed.connect(func()->void:
		var selected:=context_agent_id
		context_panel.hide()
		set_selected_agent(selected)
		if not workspace_panel.visible: toggle_agent_workspace()
		else: render_agent_workspace()
	)
	context_stack.add_child(conversation_button)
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
		camera_previous_window_mode=get_window().mode
		if camera_previous_window_mode==Window.MODE_WINDOWED:
			preferred_window_size=get_window().size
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
		if camera_previous_window_mode!=Window.MODE_FULLSCREEN:
			get_window().mode=camera_previous_window_mode
			if camera_previous_window_mode==Window.MODE_WINDOWED:
				get_window().size=preferred_window_size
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
	var saved_rect: Variant=parsed.get("workspace_rect",[])
	if typeof(saved_rect)==TYPE_ARRAY and saved_rect.size()==4:
		workspace_saved_rect=Rect2(Vector2(float(saved_rect[0]),float(saved_rect[1])),Vector2(float(saved_rect[2]),float(saved_rect[3])))
	var saved_windows: Variant=parsed.get("floating_window_rects",{})
	if typeof(saved_windows)==TYPE_DICTIONARY:
		floating_window_rects=saved_windows
	window_start_mode=str(parsed.get("window_start_mode","maximized"))
	if window_start_mode not in ["maximized","windowed"]:
		window_start_mode="maximized"
	var size_value: Variant=parsed.get("window_size",[])
	if typeof(size_value)==TYPE_ARRAY and size_value.size()==2:
		var saved_size:=Vector2i(int(size_value[0]),int(size_value[1]))
		if saved_size.x>=1120 and saved_size.y>=700:
			preferred_window_size=saved_size
			get_window().size=saved_size

func save_ui_preferences() -> void:
	if get_window().mode==Window.MODE_WINDOWED:
		preferred_window_size=get_window().size
	var data={"ui_scale":ui_scale_factor,"welcome_seen":welcome_seen,"window_size":[preferred_window_size.x,preferred_window_size.y],"window_start_mode":window_start_mode}
	data["floating_window_rects"]=floating_window_rects.duplicate(true)
	if workspace_panel!=null:
		data["workspace_rect"]=[workspace_panel.position.x,workspace_panel.position.y,workspace_panel.size.x,workspace_panel.size.y]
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
		if settings_panel!=null and not floating_window_rects.has("settings"):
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
	window_start_mode="windowed"
	if window_start_mode_picker!=null:
		window_start_mode_picker.select(1)
	get_window().mode=Window.MODE_WINDOWED
	preferred_window_size=sizes[index]
	get_window().size=preferred_window_size
	update_hud_layout()
	save_ui_preferences()

func _on_window_start_mode_selected(index: int) -> void:
	if window_start_mode_picker==null or index<0 or index>=window_start_mode_picker.item_count:
		return
	var selected_mode:=str(window_start_mode_picker.get_item_metadata(index))
	if selected_mode not in ["maximized","windowed"]:
		return
	window_start_mode=selected_mode
	if selected_mode=="maximized":
		get_window().size=preferred_window_size
		get_window().mode=Window.MODE_MAXIMIZED
	else:
		get_window().mode=Window.MODE_WINDOWED
		get_window().size=preferred_window_size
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
	header.mouse_filter=Control.MOUSE_FILTER_STOP
	main_stack.add_child(header)
	var heading_stack:=VBoxContainer.new()
	heading_stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	heading_stack.mouse_filter=Control.MOUSE_FILTER_IGNORE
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
	var footer:=HBoxContainer.new()
	var footer_spacer:=Control.new()
	footer_spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	footer.add_child(footer_spacer)
	var resize_grip:=Button.new()
	resize_grip.text="↘"
	resize_grip.custom_minimum_size=Vector2(28,20)
	footer.add_child(resize_grip)
	main_stack.add_child(footer)
	register_floating_window(panel,header,resize_grip,"settings")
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
			add_settings_text("El modo de ventana y la resolución se guardan localmente en este perfil.")
			var window_mode_label:=Label.new()
			window_mode_label.text="Modo de ventana al iniciar"
			settings_content.add_child(window_mode_label)
			window_start_mode_picker=OptionButton.new()
			window_start_mode_picker.add_item("Ventana maximizada")
			window_start_mode_picker.set_item_metadata(0,"maximized")
			window_start_mode_picker.add_item("Ventana normal")
			window_start_mode_picker.set_item_metadata(1,"windowed")
			window_start_mode_picker.select(0 if window_start_mode=="maximized" else 1)
			window_start_mode_picker.item_selected.connect(_on_window_start_mode_selected)
			settings_content.add_child(window_start_mode_picker)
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

func build_agent_workspace(hud: Control) -> void:
	workspace_panel=PanelContainer.new()
	workspace_panel.name="Centro de agentes y operaciones"
	workspace_panel.anchor_left=0.055
	workspace_panel.anchor_top=0.115
	workspace_panel.anchor_right=0.945
	workspace_panel.anchor_bottom=0.91
	workspace_panel.add_theme_stylebox_override("panel",make_panel_style(Color("0b111b",0.985),Color("b9824b")))
	workspace_panel.visible=false
	workspace_panel.z_index=40
	hud.add_child(workspace_panel)
	var shell:=VBoxContainer.new()
	shell.add_theme_constant_override("separation",8)
	workspace_panel.add_child(shell)
	var heading:=HBoxContainer.new()
	heading.mouse_filter=Control.MOUSE_FILTER_STOP
	heading.gui_input.connect(_on_workspace_header_gui_input)
	shell.add_child(heading)
	var title_stack:=VBoxContainer.new()
	title_stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	title_stack.mouse_filter=Control.MOUSE_FILTER_IGNORE
	title_stack.add_theme_constant_override("separation",1)
	heading.add_child(title_stack)
	var title:=Label.new()
	title.text="PIXEL AGENTS  /  CENTRO DE EQUIPO"
	title.add_theme_font_size_override("font_size",16)
	title.add_theme_color_override("font_color",Color("f0d4aa"))
	title.mouse_filter=Control.MOUSE_FILTER_IGNORE
	title_stack.add_child(title)
	workspace_status_label=Label.new()
	workspace_status_label.text="Chat persistente · roster y actividad conectados a la oficina"
	workspace_status_label.add_theme_font_size_override("font_size",10)
	workspace_status_label.add_theme_color_override("font_color",Color("9fb4c8"))
	workspace_status_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	title_stack.add_child(workspace_status_label)
	var close_button:=Button.new()
	close_button.text="Cerrar  ×"
	close_button.pressed.connect(toggle_agent_workspace)
	heading.add_child(close_button)
	workspace_tabs=TabContainer.new()
	workspace_tabs.size_flags_vertical=Control.SIZE_EXPAND_FILL
	shell.add_child(workspace_tabs)
	var footer:=HBoxContainer.new()
	var spacer:=Control.new()
	spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)
	var resize_grip:=Button.new()
	resize_grip.text="↘"
	resize_grip.tooltip_text="Arrastra para cambiar el tamaño"
	resize_grip.custom_minimum_size=Vector2(28,20)
	resize_grip.gui_input.connect(_on_workspace_resize_gui_input)
	footer.add_child(resize_grip)
	shell.add_child(footer)
	_build_workspace_agent_tab()
	_build_workspace_operations_tab()
	_build_workspace_tasks_tab()
	_build_workspace_events_tab()
	_build_workspace_analytics_tab()
	_build_workspace_marketplace_tab()
	if workspace_saved_rect.size.x>=700.0 and workspace_saved_rect.size.y>=500.0:
		workspace_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		workspace_panel.position=workspace_saved_rect.position
		workspace_panel.size=workspace_saved_rect.size
		call_deferred("_clamp_workspace_rect")

func _clamp_workspace_rect() -> void:
	if workspace_panel==null or hud_root_control==null: return
	var bounds:=hud_root_control.size
	workspace_panel.size.x=clampf(workspace_panel.size.x,700.0,minf(1500.0,bounds.x-24.0))
	workspace_panel.size.y=clampf(workspace_panel.size.y,500.0,minf(1050.0,bounds.y-24.0))
	workspace_panel.position.x=clampf(workspace_panel.position.x,8.0,maxf(8.0,bounds.x-workspace_panel.size.x-8.0))
	workspace_panel.position.y=clampf(workspace_panel.position.y,8.0,maxf(8.0,bounds.y-workspace_panel.size.y-8.0))

func _on_workspace_header_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		workspace_dragging=event.pressed
		if event.pressed:
			workspace_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
			workspace_drag_offset=event.global_position-workspace_panel.global_position
		else:
			_clamp_workspace_rect()
			save_ui_preferences()
		workspace_panel.accept_event()

func _on_workspace_resize_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		workspace_resizing=event.pressed
		if event.pressed:
			workspace_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
			workspace_resize_start_mouse=event.global_position
			workspace_resize_start_size=workspace_panel.size
		else:
			_clamp_workspace_rect()
			save_ui_preferences()
		workspace_panel.accept_event()
	elif event is InputEventMouseMotion and workspace_resizing:
		workspace_panel.size=workspace_resize_start_size+(event.global_position-workspace_resize_start_mouse)
		_clamp_workspace_rect()
		workspace_panel.accept_event()

func register_floating_window(panel: Control,header: Control,resize_grip: Control,window_key: String) -> void:
	header.mouse_filter=Control.MOUSE_FILTER_STOP
	header.gui_input.connect(_on_floating_window_header_input.bind(panel,window_key))
	resize_grip.tooltip_text="Arrastra para cambiar el tamaño"
	resize_grip.gui_input.connect(_on_floating_window_resize_input.bind(panel,window_key))
	var saved: Variant=floating_window_rects.get(window_key,[])
	if typeof(saved)==TYPE_ARRAY and saved.size()==4:
		panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		panel.position=Vector2(float(saved[0]),float(saved[1]))
		panel.size=Vector2(float(saved[2]),float(saved[3]))
		_clamp_floating_window(panel,_floating_window_min_size(window_key))

func _floating_window_min_size(window_key: String) -> Vector2:
	return Vector2(700,480) if window_key=="settings" else Vector2(280,320)

func _on_floating_window_header_input(event: InputEvent,panel: Control,window_key: String) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		var original_global_position:=panel.global_position
		panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		panel.global_position=original_global_position
		floating_drag_panel=panel
		floating_drag_key=window_key
		floating_drag_offset=event.global_position-original_global_position
		panel.z_index=48
		panel.accept_event()

func _on_floating_window_resize_input(event: InputEvent,panel: Control,window_key: String) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		var original_global_position:=panel.global_position
		panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		panel.global_position=original_global_position
		floating_resize_panel=panel
		floating_resize_key=window_key
		floating_resize_start_mouse=event.global_position
		floating_resize_start_size=panel.size
		panel.z_index=48
		panel.accept_event()

func _clamp_floating_window(panel: Control,min_size: Vector2) -> void:
	var bounds:=get_viewport().get_visible_rect().size
	panel.size.x=clampf(panel.size.x,min_size.x,maxf(min_size.x,bounds.x-16.0))
	panel.size.y=clampf(panel.size.y,min_size.y,maxf(min_size.y,bounds.y-16.0))
	panel.position.x=clampf(panel.position.x,8.0,maxf(8.0,bounds.x-panel.size.x-8.0))
	panel.position.y=clampf(panel.position.y,8.0,maxf(8.0,bounds.y-panel.size.y-8.0))

func _finish_floating_window_interaction() -> void:
	var panel:=floating_drag_panel if floating_drag_panel!=null else floating_resize_panel
	var window_key:=floating_drag_key if floating_drag_panel!=null else floating_resize_key
	if panel!=null and is_instance_valid(panel) and not window_key.is_empty():
		_clamp_floating_window(panel,_floating_window_min_size(window_key))
		floating_window_rects[window_key]=[panel.position.x,panel.position.y,panel.size.x,panel.size.y]
		panel.z_index=45
		save_ui_preferences()
	floating_drag_panel=null
	floating_drag_key=""
	floating_resize_panel=null
	floating_resize_key=""

func _build_workspace_agent_tab() -> void:
	var page:=HBoxContainer.new()
	page.name="Agentes y conversaciones"
	page.add_theme_constant_override("separation",12)
	workspace_tabs.add_child(page)
	var left:=PanelContainer.new()
	left.custom_minimum_size=Vector2(250,0)
	left.add_theme_stylebox_override("panel",make_panel_style(Color("111a25"),Color("28384a")))
	page.add_child(left)
	var left_stack:=VBoxContainer.new()
	left.add_child(left_stack)
	var agents_title:=Label.new()
	agents_title.text="TU EQUIPO ACTIVO"
	agents_title.add_theme_color_override("font_color",Color("e3bd63"))
	left_stack.add_child(agents_title)
	var agent_scroll:=ScrollContainer.new()
	agent_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	agent_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	left_stack.add_child(agent_scroll)
	workspace_agent_list=VBoxContainer.new()
	workspace_agent_list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	workspace_agent_list.add_theme_constant_override("separation",5)
	agent_scroll.add_child(workspace_agent_list)
	var right:=PanelContainer.new()
	right.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	right.add_theme_stylebox_override("panel",make_panel_style(Color("101720"),Color("28384a")))
	page.add_child(right)
	var right_stack:=VBoxContainer.new()
	right_stack.add_theme_constant_override("separation",7)
	right.add_child(right_stack)
	workspace_agent_detail=VBoxContainer.new()
	workspace_agent_detail.add_theme_constant_override("separation",2)
	right_stack.add_child(workspace_agent_detail)
	var session_row:=HBoxContainer.new()
	var session_label:=Label.new()
	session_label.text="SESIÓN"
	session_label.add_theme_color_override("font_color",Color("9fb4c8"))
	session_row.add_child(session_label)
	workspace_chat_session_picker=OptionButton.new()
	workspace_chat_session_picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	workspace_chat_session_picker.item_selected.connect(_on_workspace_session_selected)
	session_row.add_child(workspace_chat_session_picker)
	var new_session:=Button.new()
	new_session.text="＋ Nueva sesión"
	new_session.pressed.connect(_create_workspace_chat_session)
	session_row.add_child(new_session)
	right_stack.add_child(session_row)
	workspace_chat_transcript=RichTextLabel.new()
	workspace_chat_transcript.name="Historial persistente del agente"
	workspace_chat_transcript.bbcode_enabled=false
	workspace_chat_transcript.scroll_following=true
	workspace_chat_transcript.size_flags_vertical=Control.SIZE_EXPAND_FILL
	workspace_chat_transcript.custom_minimum_size=Vector2(0,160)
	workspace_chat_transcript.add_theme_font_size_override("normal_font_size",12)
	right_stack.add_child(workspace_chat_transcript)
	var input_row:=HBoxContainer.new()
	input_row.add_theme_constant_override("separation",6)
	workspace_chat_input=LineEdit.new()
	workspace_chat_input.placeholder_text="Escribe a tu agente…"
	workspace_chat_input.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	workspace_chat_input.custom_minimum_size=Vector2(0,38)
	workspace_chat_input.text_submitted.connect(func(_text: String)->void: submit_chat_message(true))
	input_row.add_child(workspace_chat_input)
	var send:=Button.new()
	send.text="Enviar"
	send.custom_minimum_size=Vector2(90,38)
	send.pressed.connect(func()->void: submit_chat_message(true))
	input_row.add_child(send)
	right_stack.add_child(input_row)
	workspace_chat_hint=Label.new()
	workspace_chat_hint.text="Respuesta del agente local · proveedor y modelo según configuración existente"
	workspace_chat_hint.add_theme_font_size_override("font_size",9)
	workspace_chat_hint.add_theme_color_override("font_color",Color("9db2c5"))
	right_stack.add_child(workspace_chat_hint)

func _build_workspace_operations_tab() -> void:
	var page:=VBoxContainer.new()
	page.name="Centro de operaciones"
	page.add_theme_constant_override("separation",8)
	workspace_tabs.add_child(page)
	var description:=Label.new()
	description.text="Supervisión en tiempo real · los indicadores se calculan desde el historial guardado por los agentes."
	description.add_theme_color_override("font_color",Color("9fb4c8"))
	page.add_child(description)
	workspace_ops_summary=Label.new()
	workspace_ops_summary.add_theme_font_size_override("font_size",15)
	workspace_ops_summary.add_theme_color_override("font_color",Color("e3bd63"))
	page.add_child(workspace_ops_summary)
	var recent_title:=Label.new()
	recent_title.text="ACTIVIDAD RECIENTE"
	recent_title.add_theme_color_override("font_color",Color("e7c879"))
	page.add_child(recent_title)
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	page.add_child(scroll)
	workspace_ops_events_list=VBoxContainer.new()
	workspace_ops_events_list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	workspace_ops_events_list.add_theme_constant_override("separation",5)
	scroll.add_child(workspace_ops_events_list)

func _build_workspace_tasks_tab() -> void:
	var page:=VBoxContainer.new()
	page.name="Kanban de tareas"
	page.add_theme_constant_override("separation",7)
	workspace_tabs.add_child(page)
	var caption:=Label.new()
	caption.text="Tareas procedentes del mismo historial persistente que usa el flujo de trabajo."
	caption.add_theme_color_override("font_color",Color("9fb4c8"))
	page.add_child(caption)
	workspace_kanban_summary=Label.new()
	workspace_kanban_summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	workspace_kanban_summary.add_theme_font_size_override("font_size",10)
	workspace_kanban_summary.add_theme_color_override("font_color",Color("d2dbe2"))
	page.add_child(workspace_kanban_summary)
	workspace_tasks_panel=HBoxContainer.new()
	workspace_tasks_panel.size_flags_vertical=Control.SIZE_EXPAND_FILL
	workspace_tasks_panel.add_theme_constant_override("separation",7)
	page.add_child(workspace_tasks_panel)
	workspace_task_columns.clear()
	for column_name in ["Pendiente","En proceso","En revisión","Completado"]:
		var column_panel:=PanelContainer.new()
		column_panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		column_panel.add_theme_stylebox_override("panel",make_panel_style(Color("111a25"),Color("28384a")))
		workspace_tasks_panel.add_child(column_panel)
		var column_stack:=VBoxContainer.new()
		column_panel.add_child(column_stack)
		var column_title:=Label.new()
		column_title.text=column_name.to_upper()
		column_title.add_theme_color_override("font_color",Color("e3bd63"))
		column_stack.add_child(column_title)
		var scroll:=ScrollContainer.new()
		scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
		column_stack.add_child(scroll)
		var cards:=VBoxContainer.new()
		cards.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		cards.add_theme_constant_override("separation",5)
		scroll.add_child(cards)
		workspace_task_columns[column_name]=cards

func _build_workspace_events_tab() -> void:
	var page:=VBoxContainer.new()
	page.name="Consola de eventos"
	page.add_theme_constant_override("separation",7)
	workspace_tabs.add_child(page)
	var caption:=Label.new()
	caption.text="Eventos reconstruidos de los mensajes y estados guardados en el historial real de tareas."
	caption.add_theme_color_override("font_color",Color("9fb4c8"))
	page.add_child(caption)
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	page.add_child(scroll)
	workspace_events_list=VBoxContainer.new()
	workspace_events_list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	workspace_events_list.add_theme_constant_override("separation",6)
	scroll.add_child(workspace_events_list)

func _build_workspace_analytics_tab() -> void:
	var page:=VBoxContainer.new()
	page.name="Analítica"
	page.add_theme_constant_override("separation",10)
	workspace_tabs.add_child(page)
	var caption:=Label.new()
	caption.text="Métricas locales verificables · no se estiman costes ni tiempos si el backend no los registra."
	caption.add_theme_color_override("font_color",Color("9fb4c8"))
	page.add_child(caption)
	workspace_analytics_label=Label.new()
	workspace_analytics_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	workspace_analytics_label.add_theme_font_size_override("font_size",15)
	workspace_analytics_label.add_theme_color_override("font_color",Color("d6e0e8"))
	page.add_child(workspace_analytics_label)

func _build_workspace_marketplace_tab() -> void:
	var page:=VBoxContainer.new()
	page.name="Agentes disponibles"
	page.add_theme_constant_override("separation",8)
	workspace_tabs.add_child(page)
	var caption:=Label.new()
	caption.text="Catálogo conectado al roster local. No hay tienda externa integrada; aquí solo aparecen perfiles que el backend conoce."
	caption.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	caption.add_theme_color_override("font_color",Color("9fb4c8"))
	page.add_child(caption)
	var manage:=Button.new()
	manage.text="Gestionar equipo y perfiles locales"
	manage.pressed.connect(func()->void: roster_panel.show(); request_agent_roster())
	page.add_child(manage)
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	page.add_child(scroll)
	workspace_marketplace_list=VBoxContainer.new()
	workspace_marketplace_list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	workspace_marketplace_list.add_theme_constant_override("separation",5)
	scroll.add_child(workspace_marketplace_list)

func _on_workspace_menu_item(menu_id: int) -> void:
	if menu_id==0:
		if workspace_panel!=null and workspace_panel.visible:
			toggle_agent_workspace()
		return
	if workspace_panel==null or workspace_tabs==null:
		return
	if not workspace_panel.visible:
		toggle_agent_workspace()
	workspace_tabs.current_tab=clampi(menu_id-1,0,workspace_tabs.get_tab_count()-1)

func toggle_agent_workspace() -> void:
	if workspace_panel==null: return
	if workspace_transition_tween!=null and workspace_transition_tween.is_running():
		workspace_transition_tween.kill()
	var opening:=not workspace_panel.visible
	if opening:
		workspace_panel.modulate.a=0.0
		workspace_panel.show()
		context_panel.hide()
		roster_panel.hide()
		if chat_panel!=null: chat_panel.hide()
		render_agent_workspace()
		workspace_transition_tween=create_tween()
		workspace_transition_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		workspace_transition_tween.tween_property(workspace_panel,"modulate:a",1.0,0.18)
	else:
		if chat_panel!=null: chat_panel.show()
		if not workspace_chat_input.text.is_empty() and chat_input!=null and chat_input.text.is_empty():
			chat_input.text=workspace_chat_input.text
		workspace_chat_input.clear()
		workspace_transition_tween=create_tween()
		workspace_transition_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		workspace_transition_tween.tween_property(workspace_panel,"modulate:a",0.0,0.13)
		workspace_transition_tween.finished.connect(func()->void:
			if is_instance_valid(workspace_panel):
				workspace_panel.hide()
				workspace_panel.modulate.a=1.0
		)
		save_ui_preferences()

func _clear_container(container: Node) -> void:
	if container==null: return
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()

func _workspace_status_for(agent_id: String) -> String:
	for agent in agents:
		if str(agent.get("id",""))==agent_id and bool(agent.get("active",false)):
			match str(agent.get("mode","available")):
				"working": return "TRABAJANDO"
				"to-desk": return "YENDO AL PUESTO"
				"on-break": return "EN DESCANSO"
				"break-travel", "returning": return "EN MOVIMIENTO"
				"error": return "ERROR"
				_: return "DISPONIBLE"
	return "INACTIVO"

func render_agent_workspace() -> void:
	if workspace_panel==null or not workspace_panel.visible: return
	var active_count:=0
	var working_count:=0
	var error_count:=0
	for agent in agents:
		if bool(agent.get("active",false)):
			active_count+=1
			if agent.get("mode","")=="working": working_count+=1
			if agent.get("mode","")=="error": error_count+=1
	var tasks: Array=latest_api_data.get("task_history",[])
	workspace_status_label.text="%d agentes activos · %d trabajando · %d tareas en historial" % [active_count,working_count,tasks.size()]
	_render_workspace_agents()
	_render_workspace_chat()
	_render_workspace_operations(tasks,working_count,error_count)
	_render_workspace_tasks(tasks)
	_render_workspace_events(tasks)
	_render_workspace_analytics(tasks,working_count,error_count)
	_render_workspace_marketplace()

func _render_workspace_agents() -> void:
	_clear_container(workspace_agent_list)
	for agent in agents:
		if not bool(agent.get("active",false)): continue
		var agent_id:=str(agent.get("id",""))
		var spec: Dictionary=agent.get("spec",{})
		var button:=Button.new()
		button.custom_minimum_size=Vector2(0,62)
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		button.add_theme_stylebox_override("normal",make_panel_style(Color("263b42") if agent_id==selected_agent_id else Color("17212c"),Color("e3bd63") if agent_id==selected_agent_id else Color("35495b")))
		var row:=HBoxContainer.new()
		row.add_theme_constant_override("separation",8)
		button.add_child(row)
		var portrait:=TextureRect.new()
		portrait.custom_minimum_size=Vector2(42,42)
		portrait.texture=make_agent_portrait(spec)
		portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(portrait)
		var labels:=VBoxContainer.new()
		labels.alignment=BoxContainer.ALIGNMENT_CENTER
		labels.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		row.add_child(labels)
		var name:=Label.new()
		name.text=str(spec.get("name","Agente"))+" · "+str(spec.get("role",""))
		name.add_theme_font_size_override("font_size",12)
		labels.add_child(name)
		var status:=Label.new()
		status.text="●  "+_workspace_status_for(agent_id)
		status.add_theme_font_size_override("font_size",9)
		status.add_theme_color_override("font_color",Color("8ddd91") if _workspace_status_for(agent_id)!="ERROR" else Color("ff8171"))
		labels.add_child(status)
		button.pressed.connect(func()->void: set_selected_agent(agent_id); render_agent_workspace())
		workspace_agent_list.add_child(button)
	_clear_container(workspace_agent_detail)
	var selected_spec:=get_agent_spec(selected_agent_id)
	var selected_status:=_workspace_status_for(selected_agent_id)
	var title:=Label.new()
	title.text=str(selected_spec.get("name",selected_agent_id))+"  ·  "+str(selected_spec.get("role","AGENTE"))
	title.add_theme_font_size_override("font_size",17)
	title.add_theme_color_override("font_color",Color("f0d4aa"))
	workspace_agent_detail.add_child(title)
	var status_label:=Label.new()
	status_label.text="●  "+selected_status+"     ·     Selección sincronizada con el personaje de la oficina"
	status_label.add_theme_color_override("font_color",Color("8ddd91") if selected_status!="ERROR" else Color("ff8171"))
	workspace_agent_detail.add_child(status_label)

func _render_workspace_chat() -> void:
	if workspace_chat_transcript==null: return
	var conversations: Dictionary=latest_api_data.get("chat_history",{})
	var messages: Array=conversations.get(selected_agent_id,[])
	var signature:=selected_agent_id+":"+JSON.stringify(messages)
	var sessions: Dictionary=latest_api_data.get("chat_sessions",{})
	var agent_sessions: Array=sessions.get(selected_agent_id,[])
	var active_sessions: Dictionary=latest_api_data.get("active_chat_sessions",{})
	var active_id:=str(active_sessions.get(selected_agent_id,""))
	if signature!=workspace_chat_signature:
		workspace_chat_signature=signature
		workspace_chat_transcript.clear()
		if messages.is_empty():
			workspace_chat_transcript.append_text("Conversación nueva con "+str(get_agent_spec(selected_agent_id).get("name","el agente"))+".")
		else:
			for item in messages:
				var role:=str(item.get("role","assistant"))
				var speaker: String="TÚ" if role=="user" else str(get_agent_spec(selected_agent_id).get("name","AGENTE")).to_upper()
				workspace_chat_transcript.append_text(speaker+"\n"+str(item.get("content",""))+"\n\n")
		if chat_transcript!=null:
			chat_transcript.clear()
			for item in messages:
				var role:=str(item.get("role","assistant"))
				var speaker: String="TÚ" if role=="user" else str(get_agent_spec(selected_agent_id).get("name","AGENTE")).to_upper()
				chat_transcript.append_text(speaker+"\n"+str(item.get("content",""))+"\n\n")
	workspace_chat_session_picker.clear()
	for index in range(agent_sessions.size()):
		var item: Dictionary=agent_sessions[index]
		workspace_chat_session_picker.add_item(str(item.get("title","Sesión "+str(index+1))))
		workspace_chat_session_picker.set_item_metadata(index,str(item.get("id","")))
		if str(item.get("id",""))==active_id:
			workspace_chat_session_picker.select(index)
	if workspace_chat_session_picker.item_count==0:
		workspace_chat_session_picker.add_item("Conversación principal")
	workspace_chat_input.placeholder_text="Escribe a "+str(get_agent_spec(selected_agent_id).get("name","tu agente"))+"…"

func _render_workspace_operations(tasks: Array,working_count: int,error_count: int) -> void:
	if workspace_ops_summary!=null:
		var completed:=0
		var pending:=0
		for task in tasks:
			var state_text:=str(task.get("state","" )).to_lower()
			if state_text in ["completado","completed","done"]: completed+=1
			if state_text in ["pendiente","pending","programada","scheduled"]: pending+=1
		workspace_ops_summary.text="%d trabajando    ·    %d pendientes    ·    %d completadas    ·    %d con error    ·    %d registradas" % [working_count,pending,completed,error_count,tasks.size()]
	if workspace_ops_events_list!=null:
		_clear_container(workspace_ops_events_list)
		_append_workspace_events(workspace_ops_events_list,tasks,8)

func _render_workspace_tasks(tasks: Array) -> void:
	if workspace_tasks_panel==null: return
	for column in workspace_task_columns.values(): _clear_container(column)
	var grouped: Dictionary={"Pendiente":[],"En proceso":[],"En revisión":[],"Completado":[]}
	var errors:=0
	for task in tasks:
		var state_text:=str(task.get("state","" )).to_lower()
		var column_name: String="En proceso"
		if state_text in ["completado","completed","done"]: column_name="Completado"
		elif state_text in ["pendiente","pending","programada","scheduled"]: column_name="Pendiente"
		elif state_text.contains("aprobación") or state_text.contains("revision") or state_text.contains("revisión"): column_name="En revisión"
		elif state_text in ["error","failed"]: errors+=1; column_name="En revisión"
		elif state_text in ["omitida","cancelada","cancelled","rejected"]: column_name="Completado"
		(grouped[column_name] as Array).append(task)
	for column_name in grouped.keys():
		var cards: VBoxContainer=workspace_task_columns[column_name]
		for task in grouped[column_name]:
			var card:=PanelContainer.new()
			card.add_theme_stylebox_override("panel",make_panel_style(Color("1a2734"),Color("35495b")))
			var body:=VBoxContainer.new()
			body.add_theme_constant_override("separation",3)
			card.add_child(body)
			var task_title:=Label.new()
			task_title.text=str(task.get("task","Tarea"))
			task_title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			task_title.add_theme_font_size_override("font_size",10)
			body.add_child(task_title)
			var owner:=Label.new()
			owner.text=str(task.get("responsible_agent",get_agent_spec(str(task.get("agent_id",""))).get("name","Agente")))+" · "+str(task.get("state",""))
			owner.add_theme_font_size_override("font_size",9)
			owner.add_theme_color_override("font_color",Color("9fb4c8"))
			body.add_child(owner)
			cards.add_child(card)
	if workspace_kanban_summary!=null:
		workspace_kanban_summary.text="%d tareas · %d errores (marcados como ERROR dentro de revisión; los cierres omitidos aparecen en completado)." % [tasks.size(),errors]

func _render_workspace_events(tasks: Array) -> void:
	if workspace_events_list==null: return
	_clear_container(workspace_events_list)
	_append_workspace_events(workspace_events_list,tasks,100)

func _append_workspace_events(container: VBoxContainer,tasks: Array,limit: int) -> void:
	var count:=0
	for task in tasks:
		var task_name:=str(task.get("task","Tarea"))
		var owner:=str(task.get("responsible_agent",get_agent_spec(str(task.get("agent_id",""))).get("name","Agente")))
		var messages: Array=task.get("messages",[])
		if messages.is_empty():
			_add_workspace_event(container,owner,"Tarea · "+str(task.get("state","estado desconocido")),task_name)
			count+=1
		else:
			for index in range(messages.size()-1,-1,-1):
				var event: Dictionary=messages[index]
				var event_agent:=str(event.get("agent_id",task.get("agent_id","")))
				var event_name:=str(get_agent_spec(event_agent).get("name",owner))
				_add_workspace_event(container,event_name,str(event.get("type","Actividad")),task_name+"  ·  "+str(event.get("at","")))
				count+=1
				if count>=limit: return
		if count>=limit: return
	if count==0:
		_add_workspace_event(container,"Sistema","Sin eventos registrados","El historial todavía no contiene actividades.")

func _add_workspace_event(container: VBoxContainer,agent_name: String,event_name: String,detail: String) -> void:
	var label:=Label.new()
	label.text="●  %s  ·  %s\n%s" % [agent_name,event_name.replace("task.","tarea · ").replace("agent.","agente · ").replace("_"," "),detail]
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size",10)
	label.add_theme_color_override("font_color",Color("d6e0e8"))
	container.add_child(label)

func _render_workspace_analytics(tasks: Array,working_count: int,error_count: int) -> void:
	if workspace_analytics_label==null: return
	var completed:=0
	var pending:=0
	for task in tasks:
		var state_text:=str(task.get("state","" )).to_lower()
		if state_text in ["completado","completed","done"]: completed+=1
		if state_text in ["pendiente","pending","programada","scheduled"]: pending+=1
	var progression: Dictionary=latest_api_data.get("agent_progression",{})
	var xp_lines: Array[String]=[]
	for agent in agents:
		if not bool(agent.get("active",false)): continue
		var agent_id:=str(agent.get("id",""))
		var points: Variant=progression.get(agent_id,{})
		var xp:=int(points.get("experience_points",0)) if typeof(points)==TYPE_DICTIONARY else 0
		xp_lines.append("• %s: %d XP" % [str(agent["spec"].get("name","Agente")),xp])
	workspace_analytics_label.text="TAREAS OBSERVADAS\n%d registradas · %d completadas · %d pendientes · %d con error · %d trabajando\n\nPROGRESO DISPONIBLE\n%s\n\nEl backend todavía no registra coste, latencia ni rendimiento comparativo; esos gráficos aparecerán cuando exista telemetría real." % [tasks.size(),completed,pending,error_count,working_count,"\n".join(xp_lines) if not xp_lines.is_empty() else "Sin agentes activos."]

func _render_workspace_marketplace() -> void:
	if workspace_marketplace_list==null: return
	_clear_container(workspace_marketplace_list)
	for entry in roster_entries:
		if typeof(entry)!=TYPE_DICTIONARY: continue
		var row:=HBoxContainer.new()
		var active:=bool(entry.get("active",false))
		var label:=Label.new()
		label.text=("●  " if active else "○  ")+str(entry.get("name","Agente"))+" · "+str(entry.get("role",""))+("  ·  En oficina" if active else "  ·  Perfil local inactivo")
		label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		label.add_theme_color_override("font_color",Color("d6e0e8") if active else Color("9fb4c8"))
		row.add_child(label)
		var manage:=Button.new()
		manage.text="Gestionar perfil"
		manage.pressed.connect(func()->void: roster_panel.show(); request_agent_roster())
		row.add_child(manage)
		workspace_marketplace_list.add_child(row)
	if roster_entries.is_empty():
		var empty:=Label.new()
		empty.text="El roster local aún no está cargado."
		workspace_marketplace_list.add_child(empty)

func submit_workspace_chat_message() -> void:
	submit_chat_message(true)

func _create_workspace_chat_session() -> void:
	_send_workspace_session_request({"action":"create","agent":selected_agent_id})

func _on_workspace_session_selected(index: int) -> void:
	if index<0 or workspace_chat_session_picker==null: return
	var session_id:=str(workspace_chat_session_picker.get_item_metadata(index))
	if session_id.is_empty(): return
	_send_workspace_session_request({"action":"activate","agent":selected_agent_id,"session_id":session_id})

func _send_workspace_session_request(payload: Dictionary) -> void:
	if workspace_chat_sessions_request!=null: return
	workspace_chat_sessions_request=HTTPRequest.new()
	workspace_chat_sessions_request.timeout=8.0
	add_child(workspace_chat_sessions_request)
	workspace_chat_sessions_request.request_completed.connect(func(result:int,response_code:int,_headers:PackedStringArray,body:PackedByteArray)->void:
		var parsed: Variant=JSON.parse_string(body.get_string_from_utf8())
		if result!=HTTPRequest.RESULT_SUCCESS or response_code<200 or response_code>=300:
			workspace_chat_hint.text=str(parsed.get("error","No se pudo actualizar la sesión.")) if typeof(parsed)==TYPE_DICTIONARY else "No se pudo actualizar la sesión."
		if is_instance_valid(workspace_chat_sessions_request): workspace_chat_sessions_request.queue_free()
		workspace_chat_sessions_request=null
		request_status()
	)
	var error_code:=workspace_chat_sessions_request.request(API_URL.replace("/api/status","/api/chat/sessions"),PackedStringArray(["Content-Type: application/json"]),HTTPClient.METHOD_POST,JSON.stringify(payload))
	if error_code!=OK:
		workspace_chat_sessions_request.queue_free()
		workspace_chat_sessions_request=null
		workspace_chat_hint.text="No se pudo actualizar la sesión del chat."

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
	var profiles_heading:=Label.new()
	profiles_heading.text="PERFILES DE TRABAJO"
	profiles_heading.add_theme_color_override("font_color",Color("e7c879"))
	profiles_heading.add_theme_font_size_override("font_size",13)
	form.add_child(profiles_heading)
	var profile_picker_row:=HBoxContainer.new()
	profile_picker_row.add_theme_constant_override("separation",8)
	clipper_profile_picker=OptionButton.new()
	clipper_profile_picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	clipper_profile_picker.item_selected.connect(_on_clipper_profile_selected)
	profile_picker_row.add_child(clipper_profile_picker)
	var set_default_profile:=Button.new()
	set_default_profile.text="Predeterminado"
	set_default_profile.tooltip_text="Usar este perfil como predeterminado"
	set_default_profile.pressed.connect(func()->void: _request_clipper_profile_action("set_default",clipper_selected_profile_id,{}))
	profile_picker_row.add_child(set_default_profile)
	form.add_child(profile_picker_row)
	var profile_reference_row:=HBoxContainer.new()
	var profile_reference_label:=Label.new()
	profile_reference_label.text="Estilo de referencia"
	profile_reference_row.add_child(profile_reference_label)
	clipper_reference_style_picker=OptionButton.new()
	clipper_reference_style_picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	clipper_reference_style_picker.add_item("Sin referencia")
	clipper_reference_style_picker.set_item_metadata(0,"")
	clipper_reference_style_picker.item_selected.connect(_on_clipper_reference_style_profile_selected)
	profile_reference_row.add_child(clipper_reference_style_picker)
	form.add_child(profile_reference_row)
	var profile_actions_row:=HBoxContainer.new()
	profile_actions_row.add_theme_constant_override("separation",6)
	var save_profile_button:=Button.new()
	save_profile_button.text="Guardar perfil actual"
	save_profile_button.pressed.connect(save_current_clipper_profile)
	profile_actions_row.add_child(save_profile_button)
	var duplicate_profile_button:=Button.new()
	duplicate_profile_button.text="Duplicar"
	duplicate_profile_button.pressed.connect(func()->void: _open_clipper_profile_name_dialog("duplicate"))
	profile_actions_row.add_child(duplicate_profile_button)
	var create_profile_button:=Button.new()
	create_profile_button.text="Nuevo perfil"
	create_profile_button.pressed.connect(func()->void: _open_clipper_profile_name_dialog("create"))
	profile_actions_row.add_child(create_profile_button)
	var delete_profile_button:=Button.new()
	delete_profile_button.text="Eliminar"
	delete_profile_button.pressed.connect(_confirm_delete_clipper_profile)
	profile_actions_row.add_child(delete_profile_button)
	form.add_child(profile_actions_row)
	clipper_profiles_status=Label.new()
	clipper_profiles_status.text="TikTok, YouTube Shorts e Instagram Reels"
	clipper_profiles_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	clipper_profiles_status.add_theme_font_size_override("font_size",10)
	clipper_profiles_status.add_theme_color_override("font_color",Color("9db2c5"))
	form.add_child(clipper_profiles_status)
	clipper_profile_name_dialog=ConfirmationDialog.new()
	clipper_profile_name_dialog.title="Nombre del perfil"
	style_clipper_window(clipper_profile_name_dialog)
	clipper_profile_name_input=LineEdit.new()
	clipper_profile_name_input.placeholder_text="Ej.: Podcast dinámico"
	clipper_profile_name_input.max_length=40
	clipper_profile_name_dialog.add_child(clipper_profile_name_input)
	clipper_profile_name_dialog.confirmed.connect(_on_clipper_profile_name_confirmed)
	add_child(clipper_profile_name_dialog)
	clipper_profile_delete_dialog=ConfirmationDialog.new()
	clipper_profile_delete_dialog.title="Eliminar perfil personalizado"
	clipper_profile_delete_dialog.dialog_text="¿Quieres eliminar este perfil? Esta acción no se puede deshacer."
	style_clipper_window(clipper_profile_delete_dialog)
	clipper_profile_delete_dialog.confirmed.connect(func()->void: _request_clipper_profile_action("delete",clipper_selected_profile_id,{}))
	add_child(clipper_profile_delete_dialog)
	var profile_divider:=HSeparator.new()
	form.add_child(profile_divider)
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
	clip_count_picker.item_selected.connect(func(_index:int)->void: _mark_clipper_settings_changed())
	count_column.add_child(clip_count_picker)
	settings_row.add_child(count_column)
	var duration_column:=VBoxContainer.new()
	var duration_label:=Label.new()
	duration_label.text="Duración de cada clip"
	duration_column.add_child(duration_label)
	clip_duration_picker=OptionButton.new()
	for duration in [15,20,30]: clip_duration_picker.add_item("%d segundos" % duration,duration)
	clip_duration_picker.select(2)
	clip_duration_picker.item_selected.connect(func(_index:int)->void: _mark_clipper_settings_changed())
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
	var output_settings_heading:=Label.new()
	output_settings_heading.text="3 · FORMATO DE VÍDEO"
	output_settings_heading.add_theme_color_override("font_color",Color("e7c879"))
	output_settings_heading.add_theme_font_size_override("font_size",13)
	form.add_child(output_settings_heading)
	var output_settings_row:=HBoxContainer.new()
	output_settings_row.add_theme_constant_override("separation",16)
	var aspect_column:=VBoxContainer.new()
	var aspect_label:=Label.new()
	aspect_label.text="Formato"
	aspect_column.add_child(aspect_label)
	clipper_aspect_picker=OptionButton.new()
	for aspect in ["9:16","16:9","1:1"]: clipper_aspect_picker.add_item(str(aspect))
	clipper_aspect_picker.select(0)
	clipper_aspect_picker.item_selected.connect(func(_index:int)->void: _mark_clipper_settings_changed())
	aspect_column.add_child(clipper_aspect_picker)
	output_settings_row.add_child(aspect_column)
	var resolution_column:=VBoxContainer.new()
	var resolution_label:=Label.new()
	resolution_label.text="Resolución"
	resolution_column.add_child(resolution_label)
	clipper_resolution_picker=OptionButton.new()
	for resolution in ["720p","1080p"]: clipper_resolution_picker.add_item(str(resolution))
	clipper_resolution_picker.select(1)
	clipper_resolution_picker.item_selected.connect(func(_index:int)->void: _mark_clipper_settings_changed())
	resolution_column.add_child(clipper_resolution_picker)
	output_settings_row.add_child(resolution_column)
	form.add_child(output_settings_row)
	var language_heading:=Label.new()
	language_heading.text="4 · SUBTÍTULOS"
	language_heading.add_theme_color_override("font_color",Color("e7c879"))
	language_heading.add_theme_font_size_override("font_size",13)
	form.add_child(language_heading)
	clipper_subtitles_enabled=CheckBox.new()
	clipper_subtitles_enabled.text="Incluir subtítulos quemados en el vídeo"
	clipper_subtitles_enabled.button_pressed=true
	clipper_subtitles_enabled.toggled.connect(_on_clipper_subtitles_toggled)
	form.add_child(clipper_subtitles_enabled)
	var language_row:=HBoxContainer.new()
	clip_language_es=CheckBox.new()
	clip_language_es.text="Español"
	clip_language_es.button_pressed=true
	clip_language_es.toggled.connect(func(_pressed:bool)->void: _mark_clipper_settings_changed())
	language_row.add_child(clip_language_es)
	clip_language_en=CheckBox.new()
	clip_language_en.text="Inglés"
	clip_language_en.toggled.connect(func(_pressed:bool)->void: _mark_clipper_settings_changed())
	language_row.add_child(clip_language_en)
	form.add_child(language_row)
	var subtitle_style_row:=HBoxContainer.new()
	subtitle_style_row.add_theme_constant_override("separation",10)
	clipper_subtitle_style_picker=OptionButton.new()
	for style_name in ["Clásico","Negrita","Recuadro"]: clipper_subtitle_style_picker.add_item(str(style_name))
	clipper_subtitle_style_picker.item_selected.connect(func(_index:int)->void: _mark_clipper_settings_changed())
	subtitle_style_row.add_child(clipper_subtitle_style_picker)
	clipper_subtitle_size_picker=OptionButton.new()
	for size_name in ["Pequeño","Mediano","Grande"]: clipper_subtitle_size_picker.add_item(str(size_name))
	clipper_subtitle_size_picker.select(1)
	clipper_subtitle_size_picker.item_selected.connect(func(_index:int)->void: _mark_clipper_settings_changed())
	subtitle_style_row.add_child(clipper_subtitle_size_picker)
	clipper_subtitle_position_picker=OptionButton.new()
	for position_name in ["Abajo","Arriba","Centro"]: clipper_subtitle_position_picker.add_item(str(position_name))
	clipper_subtitle_position_picker.item_selected.connect(func(_index:int)->void: _mark_clipper_settings_changed())
	subtitle_style_row.add_child(clipper_subtitle_position_picker)
	form.add_child(subtitle_style_row)
	var edit_heading:=Label.new()
	edit_heading.text="5 · ESTILO Y AUDIO"
	edit_heading.add_theme_color_override("font_color",Color("e7c879"))
	edit_heading.add_theme_font_size_override("font_size",13)
	form.add_child(edit_heading)
	var edit_row:=HBoxContainer.new()
	edit_row.add_theme_constant_override("separation",10)
	clipper_edit_style_picker=OptionButton.new()
	for item in ["Equilibrado","Gancho al inicio","Momentos variados"]: clipper_edit_style_picker.add_item(item)
	clipper_edit_style_picker.item_selected.connect(func(_index:int)->void: _mark_clipper_settings_changed())
	edit_row.add_child(clipper_edit_style_picker)
	clipper_edit_pace_picker=OptionButton.new()
	for item in ["Pausado","Natural","Rápido","Según referencia"]: clipper_edit_pace_picker.add_item(item)
	clipper_edit_pace_picker.select(1)
	clipper_edit_pace_picker.item_selected.connect(func(_index:int)->void: _mark_clipper_settings_changed())
	edit_row.add_child(clipper_edit_pace_picker)
	form.add_child(edit_row)
	var reference_heading:=Label.new()
	reference_heading.text="6 · REFERENCIAS Y APRENDIZAJE DE ESTILO"
	reference_heading.add_theme_color_override("font_color",Color("e7c879"))
	reference_heading.add_theme_font_size_override("font_size",13)
	form.add_child(reference_heading)
	clipper_reference_picker=OptionButton.new()
	clipper_reference_picker.add_item("Selecciona un estilo guardado")
	clipper_reference_picker.item_selected.connect(_on_clipper_reference_selected)
	form.add_child(clipper_reference_picker)
	var reference_name_heading:=Label.new()
	reference_name_heading.text="Nombre del estilo"
	form.add_child(reference_name_heading)
	clipper_reference_name_input=LineEdit.new()
	clipper_reference_name_input.placeholder_text="Ej.: Podcast con cortes ágiles"
	clipper_reference_name_input.max_length=60
	form.add_child(clipper_reference_name_input)
	var choose_reference:=Button.new()
	choose_reference.text="Añadir vídeo de referencia…"
	choose_reference.pressed.connect(func()->void: if clipper_reference_file_dialog!=null: clipper_reference_file_dialog.popup_centered(Vector2i(700,500)))
	form.add_child(choose_reference)
	clipper_reference_file_label=Label.new()
	clipper_reference_file_label.text="No hay vídeo seleccionado."
	clipper_reference_file_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	form.add_child(clipper_reference_file_label)
	var instructions_heading:=Label.new()
	instructions_heading.text="Instrucciones de estilo (también puedes describir lo que el análisis no detecta)"
	form.add_child(instructions_heading)
	clipper_reference_instructions_input=TextEdit.new()
	clipper_reference_instructions_input.placeholder_text="Describe tipografía, transiciones, zoom, efectos, música o estructura que quieres conservar."
	clipper_reference_instructions_input.custom_minimum_size=Vector2(0,70)
	clipper_reference_instructions_input.wrap_mode=TextEdit.LINE_WRAPPING_BOUNDARY
	form.add_child(clipper_reference_instructions_input)
	var reference_actions:=HBoxContainer.new()
	var analyze_reference_button:=Button.new()
	analyze_reference_button.text="Analizar y guardar"
	analyze_reference_button.pressed.connect(analyze_clipper_reference_from_ui)
	reference_actions.add_child(analyze_reference_button)
	var update_reference_button:=Button.new()
	update_reference_button.text="Guardar instrucciones"
	update_reference_button.pressed.connect(update_clipper_reference_from_ui)
	reference_actions.add_child(update_reference_button)
	var delete_reference_button:=Button.new()
	delete_reference_button.text="Eliminar estilo"
	delete_reference_button.pressed.connect(delete_clipper_reference_from_ui)
	reference_actions.add_child(delete_reference_button)
	form.add_child(reference_actions)
	clipper_reference_status=Label.new()
	clipper_reference_status.text="Se medirán cortes, silencios, resolución y ritmo de voz."
	clipper_reference_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	clipper_reference_status.add_theme_font_size_override("font_size",10)
	clipper_reference_status.add_theme_color_override("font_color",Color("9db2c5"))
	form.add_child(clipper_reference_status)
	clipper_reference_file_dialog=FileDialog.new()
	clipper_reference_file_dialog.title="Seleccionar vídeo de referencia local"
	style_clipper_window(clipper_reference_file_dialog)
	clipper_reference_file_dialog.file_mode=FileDialog.FILE_MODE_OPEN_FILE
	clipper_reference_file_dialog.access=FileDialog.ACCESS_FILESYSTEM
	clipper_reference_file_dialog.add_filter("*.mp4, *.mov, *.mkv, *.webm, *.avi, *.m4v ; Vídeos")
	clipper_reference_file_dialog.file_selected.connect(import_clipper_reference_source)
	add_child(clipper_reference_file_dialog)
	var music_row:=HBoxContainer.new()
	var choose_music:=Button.new()
	choose_music.text="Elegir música local…"
	choose_music.pressed.connect(func()->void: if clipper_music_dialog!=null: clipper_music_dialog.popup_centered(Vector2i(700,500)))
	music_row.add_child(choose_music)
	var clear_music:=Button.new()
	clear_music.text="Quitar música"
	clear_music.pressed.connect(func()->void: clipper_music_file=""; if clipper_music_label!=null: clipper_music_label.text="Sin música"; _mark_clipper_settings_changed())
	music_row.add_child(clear_music)
	form.add_child(music_row)
	clipper_music_label=Label.new()
	clipper_music_label.text="Sin música"
	clipper_music_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	form.add_child(clipper_music_label)
	var volume_row:=HBoxContainer.new()
	var volume_label:=Label.new()
	volume_label.text="Volumen de fondo"
	volume_row.add_child(volume_label)
	clipper_music_volume_slider=HSlider.new()
	clipper_music_volume_slider.min_value=0.0
	clipper_music_volume_slider.max_value=0.5
	clipper_music_volume_slider.step=0.01
	clipper_music_volume_slider.value=0.12
	clipper_music_volume_slider.custom_minimum_size=Vector2(160,24)
	clipper_music_volume_slider.value_changed.connect(func(_value:float)->void: _mark_clipper_settings_changed())
	volume_row.add_child(clipper_music_volume_slider)
	form.add_child(volume_row)
	clipper_music_dialog=FileDialog.new()
	clipper_music_dialog.title="Seleccionar pista de música local"
	style_clipper_window(clipper_music_dialog)
	clipper_music_dialog.file_mode=FileDialog.FILE_MODE_OPEN_FILE
	clipper_music_dialog.access=FileDialog.ACCESS_FILESYSTEM
	clipper_music_dialog.add_filter("*.mp3, *.wav, *.m4a, *.aac, *.flac, *.ogg ; Audio")
	clipper_music_dialog.file_selected.connect(import_clipper_music)
	add_child(clipper_music_dialog)
	var export_row:=HBoxContainer.new()
	var export_label:=Label.new()
	export_label.text="Exportación"
	export_row.add_child(export_label)
	clipper_export_format_picker=OptionButton.new()
	for item in ["MP4","MOV","MKV"]: clipper_export_format_picker.add_item(item)
	clipper_export_format_picker.item_selected.connect(func(_index:int)->void: _mark_clipper_settings_changed())
	export_row.add_child(clipper_export_format_picker)
	form.add_child(export_row)
	var subtitle_hint:=Label.new()
	subtitle_hint.text="El ritmo puede seguir las medidas de una referencia. Tipografía, efectos y zoom quedan como instrucciones; no se simula un entrenamiento."
	subtitle_hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	subtitle_hint.add_theme_font_size_override("font_size",10)
	subtitle_hint.add_theme_color_override("font_color",Color("b5bfc2"))
	form.add_child(subtitle_hint)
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
	clipper_preferences_status=Label.new()
	clipper_preferences_status.text="Las preferencias se guardan en este equipo."
	clipper_preferences_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	clipper_preferences_status.add_theme_font_size_override("font_size",10)
	clipper_preferences_status.add_theme_color_override("font_color",Color("9db2c5"))
	form.add_child(clipper_preferences_status)
	clipper_preferences_save_button=Button.new()
	clipper_preferences_save_button.text="Guardar perfil actual"
	clipper_preferences_save_button.pressed.connect(save_current_clipper_profile)
	form.add_child(clipper_preferences_save_button)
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
	build_clipper_automation_ui()
	build_clipper_talent_ui()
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

func build_clipper_automation_ui() -> void:
	clipper_automation_window=Window.new()
	clipper_automation_window.title="Clipper · automatizaciones locales"
	clipper_automation_window.size=Vector2i(760,760)
	clipper_automation_window.initial_position=Window.WINDOW_INITIAL_POSITION_CENTER_MAIN_WINDOW_SCREEN
	clipper_automation_window.visible=false
	style_clipper_window(clipper_automation_window)
	var root:=VBoxContainer.new()
	root.add_theme_constant_override("separation",8)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("margin_left",14)
	root.add_theme_constant_override("margin_right",14)
	root.add_theme_constant_override("margin_top",12)
	root.add_theme_constant_override("margin_bottom",12)
	var intro:=Label.new()
	intro.text="La aplicación debe estar abierta. El modo supervisado solo prepara tareas para que las apruebes."
	intro.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	root.add_child(intro)
	clipper_automation_status=Label.new()
	clipper_automation_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	root.add_child(clipper_automation_status)
	var form:=GridContainer.new()
	form.columns=2
	form.add_theme_constant_override("h_separation",8)
	form.add_theme_constant_override("v_separation",6)
	root.add_child(form)
	clipper_automation_name=LineEdit.new()
	clipper_automation_name.placeholder_text="Ej.: TikTok diario"
	clipper_automation_name.max_length=60
	_add_automation_field(form,"Nombre",clipper_automation_name)
	clipper_automation_source=LineEdit.new()
	clipper_automation_source.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_add_automation_path_field(form,"Carpeta de origen",clipper_automation_source,"source")
	clipper_automation_destination=LineEdit.new()
	clipper_automation_destination.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_add_automation_path_field(form,"Carpeta de destino",clipper_automation_destination,"destination")
	clipper_automation_profile=OptionButton.new()
	for profile in clipper_profiles_data:
		clipper_automation_profile.add_item(str(profile.get("name","Perfil")))
		clipper_automation_profile.set_item_metadata(clipper_automation_profile.item_count-1,str(profile.get("id","")))
	_add_automation_field(form,"Perfil",clipper_automation_profile)
	clipper_automation_interval=OptionButton.new()
	for entry in [[15,"Cada 15 minutos"],[60,"Cada hora"],[360,"Cada 6 horas"],[1440,"Cada 24 horas"]]:
		clipper_automation_interval.add_item(entry[1])
		clipper_automation_interval.set_item_id(clipper_automation_interval.item_count-1,entry[0])
	_add_automation_field(form,"Frecuencia",clipper_automation_interval)
	clipper_automation_count=OptionButton.new()
	for amount in [1,2,3]:
		clipper_automation_count.add_item(str(amount))
		clipper_automation_count.set_item_id(clipper_automation_count.item_count-1,amount)
	_add_automation_field(form,"Clips por vídeo",clipper_automation_count)
	clipper_automation_age=SpinBox.new()
	clipper_automation_age.min_value=0
	clipper_automation_age.max_value=120
	clipper_automation_age.value=2
	clipper_automation_age.suffix=" min de estabilidad"
	_add_automation_field(form,"Condición",clipper_automation_age)
	clipper_automation_mode=OptionButton.new()
	clipper_automation_mode.add_item("Supervisado · requiere aprobación")
	clipper_automation_mode.set_item_metadata(0,"supervised")
	clipper_automation_mode.add_item("Autónomo local · procesa al detectar")
	clipper_automation_mode.set_item_metadata(1,"autonomous")
	_add_automation_field(form,"Permiso",clipper_automation_mode)
	var actions:=HBoxContainer.new()
	var save:=Button.new()
	save.text="Guardar automatización"
	save.pressed.connect(_save_clipper_automation)
	actions.add_child(save)
	var clear:=Button.new()
	clear.text="Nueva / limpiar"
	clear.pressed.connect(_clear_clipper_automation_form)
	actions.add_child(clear)
	var refresh:=Button.new()
	refresh.text="Actualizar lista"
	refresh.pressed.connect(_request_clipper_automations)
	actions.add_child(refresh)
	root.add_child(actions)
	var pending_title:=Label.new()
	pending_title.text="PENDIENTES DE APROBACIÓN"
	pending_title.add_theme_color_override("font_color",Color("e7c879"))
	root.add_child(pending_title)
	clipper_automation_list=VBoxContainer.new()
	clipper_automation_list.add_theme_constant_override("separation",5)
	var list_scroll:=ScrollContainer.new()
	list_scroll.custom_minimum_size=Vector2(0,300)
	list_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	list_scroll.add_child(clipper_automation_list)
	root.add_child(list_scroll)
	clipper_automation_window.add_child(root)
	add_child(clipper_automation_window)
	clipper_automation_directory_dialog=FileDialog.new()
	clipper_automation_directory_dialog.title="Seleccionar carpeta local"
	clipper_automation_directory_dialog.file_mode=FileDialog.FILE_MODE_OPEN_DIR
	clipper_automation_directory_dialog.access=FileDialog.ACCESS_FILESYSTEM
	clipper_automation_directory_dialog.dir_selected.connect(_on_automation_directory_selected)
	style_clipper_window(clipper_automation_directory_dialog)
	add_child(clipper_automation_directory_dialog)

func _add_automation_field(grid: GridContainer, title: String, control: Control) -> void:
	var label:=Label.new()
	label.text=title
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	grid.add_child(label)
	grid.add_child(control)

func _add_automation_path_field(grid: GridContainer, title: String, input: LineEdit, target: String) -> void:
	var label:=Label.new()
	label.text=title
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	grid.add_child(label)
	var row:=HBoxContainer.new()
	row.add_child(input)
	var choose:=Button.new()
	choose.text="Elegir…"
	choose.pressed.connect(func()->void:
		clipper_automation_directory_target=target
		clipper_automation_directory_dialog.popup_centered(Vector2i(700,500)))
	row.add_child(choose)
	grid.add_child(row)

func open_clipper_automations() -> void:
	if clipper_profiles_data.is_empty():
		request_clipper_profiles()
	clipper_automation_window.popup_centered()
	_request_clipper_automations()

func _on_automation_directory_selected(path: String) -> void:
	if clipper_automation_directory_target=="source":
		clipper_automation_source.text=path
	else:
		clipper_automation_destination.text=path

func _clear_clipper_automation_form() -> void:
	clipper_automation_edit_id=""
	clipper_automation_name.clear()
	clipper_automation_source.clear()
	clipper_automation_destination.clear()
	clipper_automation_interval.select(3)
	clipper_automation_count.select(0)
	clipper_automation_age.value=2
	clipper_automation_mode.select(0)
	if clipper_automation_profile.item_count>0:
		clipper_automation_profile.select(0)

func _save_clipper_automation() -> void:
	if clipper_automation_profile.selected<0:
		clipper_automation_status.text="No hay perfiles cargados; espera un momento y vuelve a abrir esta ventana."
		return
	var body: Dictionary={
		"action":"update" if not clipper_automation_edit_id.is_empty() else "create",
		"id":clipper_automation_edit_id,
		"name":clipper_automation_name.text.strip_edges(),
		"source_directory":clipper_automation_source.text.strip_edges(),
		"destination_directory":clipper_automation_destination.text.strip_edges(),
		"profile_id":str(clipper_automation_profile.get_item_metadata(clipper_automation_profile.selected)),
		"interval_minutes":clipper_automation_interval.get_item_id(clipper_automation_interval.selected),
		"clip_count":clipper_automation_count.get_item_id(clipper_automation_count.selected),
		"minimum_age_minutes":int(clipper_automation_age.value),
		"mode":str(clipper_automation_mode.get_item_metadata(clipper_automation_mode.selected)),
		"enabled":true
	}
	_send_clipper_automation_request("/api/clipper/automations",body)

func _send_clipper_automation_request(path: String, body: Dictionary) -> void:
	if clipper_automation_request!=null:
		return
	clipper_automation_request=HTTPRequest.new()
	clipper_automation_request.timeout=15.0
	add_child(clipper_automation_request)
	clipper_automation_request.request_completed.connect(_on_clipper_automation_response.bind(clipper_automation_request))
	var headers:=PackedStringArray(["Content-Type: application/json"])
	if clipper_automation_request.request(API_URL.replace("/api/status",path),headers,HTTPClient.METHOD_POST,JSON.stringify(body))!=OK:
		clipper_automation_request.queue_free()
		clipper_automation_request=null
		clipper_automation_status.text="No se pudo conectar con el planificador local."

func _request_clipper_automations() -> void:
	if clipper_automation_request!=null:
		return
	clipper_automation_request=HTTPRequest.new()
	clipper_automation_request.timeout=10.0
	add_child(clipper_automation_request)
	clipper_automation_request.request_completed.connect(_on_clipper_automation_response.bind(clipper_automation_request))
	if clipper_automation_request.request(API_URL.replace("/api/status","/api/clipper/automations"))!=OK:
		clipper_automation_request.queue_free()
		clipper_automation_request=null
		clipper_automation_status.text="No se pudo consultar el planificador local."

func _on_clipper_automation_response(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray, request_node: HTTPRequest) -> void:
	if clipper_automation_request==request_node:
		clipper_automation_request=null
	if is_instance_valid(request_node):
		request_node.queue_free()
	var parsed: Variant=JSON.parse_string(body.get_string_from_utf8())
	if result!=HTTPRequest.RESULT_SUCCESS or response_code<200 or response_code>=300 or typeof(parsed)!=TYPE_DICTIONARY:
		clipper_automation_status.text=str(parsed.get("error","Error al consultar/guardar automatizaciones.")) if typeof(parsed)==TYPE_DICTIONARY else "Error al consultar/guardar automatizaciones."
		return
	clipper_automation_status.text=str(parsed.get("error",""))
	if parsed.has("automations"):
		clipper_automation_data.clear()
		for item in parsed.get("automations",[]):
			if typeof(item)==TYPE_DICTIONARY:
				clipper_automation_data.append(item)
		clipper_automation_pending.clear()
		for task in parsed.get("pending_tasks",[]):
			if typeof(task)==TYPE_DICTIONARY:
				clipper_automation_pending.append(task)
	_render_clipper_automations()
	if parsed.get("saved",false):
		clipper_automation_status.text="Automatización guardada."
		_clear_clipper_automation_form()
		_request_clipper_automations()

func _render_clipper_automations() -> void:
	for child in clipper_automation_list.get_children():
		child.queue_free()
	for task in clipper_automation_pending:
		var row:=HBoxContainer.new()
		var info:=Label.new()
		info.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		info.text=str(task.get("task","Tarea automática pendiente"))
		row.add_child(info)
		var approve:=Button.new()
		approve.text="Aprobar"
		approve.pressed.connect(func()->void: _send_clipper_automation_request("/api/clipper/automations/approve",{"task_id":task.get("id",""),"decision":"approve"}))
		row.add_child(approve)
		var reject:=Button.new()
		reject.text="Omitir"
		reject.pressed.connect(func()->void: _send_clipper_automation_request("/api/clipper/automations/approve",{"task_id":task.get("id",""),"decision":"reject"}))
		row.add_child(reject)
		clipper_automation_list.add_child(row)
	for automation in clipper_automation_data:
		var row:=HBoxContainer.new()
		row.add_theme_constant_override("separation",5)
		var info:=Label.new()
		info.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		var status: String="Activa" if automation.get("enabled",false) else "Pausada"
		var mode: String="Supervisado" if automation.get("mode","supervised")=="supervised" else "Autónomo"
		info.text="%s · %s · %s · cada %s min%s" % [automation.get("name","Automatización"),status,mode,str(automation.get("interval_minutes",1440)),(" · error: "+str(automation.get("last_error"))) if not str(automation.get("last_error","")).is_empty() else ""]
		row.add_child(info)
		var edit:=Button.new()
		edit.text="Editar"
		edit.pressed.connect(_load_clipper_automation_into_form.bind(automation))
		row.add_child(edit)
		var toggle:=Button.new()
		toggle.text="Pausar" if automation.get("enabled",false) else "Reanudar"
		toggle.pressed.connect(func()->void: _send_clipper_automation_request("/api/clipper/automations",{"action":"pause" if automation.get("enabled",false) else "resume","id":automation.get("id","")}))
		row.add_child(toggle)
		var delete:=Button.new()
		delete.text="Eliminar"
		delete.pressed.connect(func()->void: _send_clipper_automation_request("/api/clipper/automations",{"action":"delete","id":automation.get("id","")}))
		row.add_child(delete)
		clipper_automation_list.add_child(row)
	if clipper_automation_pending.is_empty() and clipper_automation_data.is_empty():
		var empty:=Label.new()
		empty.text="Aún no hay automatizaciones ni aprobaciones pendientes."
		clipper_automation_list.add_child(empty)

func _load_clipper_automation_into_form(automation: Dictionary) -> void:
	clipper_automation_edit_id=str(automation.get("id",""))
	clipper_automation_name.text=str(automation.get("name",""))
	clipper_automation_source.text=str(automation.get("source_directory",""))
	clipper_automation_destination.text=str(automation.get("destination_directory",""))
	_select_option_id(clipper_automation_profile,str(automation.get("profile_id","")))
	_select_option_id(clipper_automation_interval,str(automation.get("interval_minutes",1440)))
	_select_option_id(clipper_automation_count,str(automation.get("clip_count",1)))
	clipper_automation_age.value=int(automation.get("minimum_age_minutes",2))
	_select_option_metadata(clipper_automation_mode,str(automation.get("mode","supervised")))
	clipper_automation_status.text="Editando «%s». Guarda para aplicar cambios." % automation.get("name","")

func _select_option_id(option: OptionButton, value: String) -> void:
	for index in range(option.item_count):
		if str(option.get_item_id(index))==value:
			option.select(index)
			return

func _select_option_metadata(option: OptionButton, value: String) -> void:
	for index in range(option.item_count):
		if str(option.get_item_metadata(index))==value:
			option.select(index)
			return

func build_clipper_talent_ui() -> void:
	clipper_talent_window=Window.new()
	clipper_talent_window.title="Milo · evolución y habilidades"
	clipper_talent_window.size=Vector2i(680,650)
	clipper_talent_window.initial_position=Window.WINDOW_INITIAL_POSITION_CENTER_MAIN_WINDOW_SCREEN
	clipper_talent_window.visible=false
	style_clipper_window(clipper_talent_window)
	var root:=VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation",10)
	root.add_theme_constant_override("margin_left",16)
	root.add_theme_constant_override("margin_right",16)
	root.add_theme_constant_override("margin_top",14)
	root.add_theme_constant_override("margin_bottom",14)
	clipper_talent_summary=Label.new()
	clipper_talent_summary.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	root.add_child(clipper_talent_summary)
	var tree_note:=Label.new()
	tree_note.text="Los hitos reflejan experiencia real. Ninguna herramienta básica ni perfil se bloquea por nivel."
	tree_note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	tree_note.add_theme_color_override("font_color",Color("9db2c5"))
	root.add_child(tree_note)
	clipper_talent_list=VBoxContainer.new()
	clipper_talent_list.add_theme_constant_override("separation",8)
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.add_child(clipper_talent_list)
	root.add_child(scroll)
	var close:=Button.new()
	close.text="Cerrar"
	close.pressed.connect(func()->void: clipper_talent_window.hide())
	root.add_child(close)
	clipper_talent_window.add_child(root)
	add_child(clipper_talent_window)

func open_clipper_talent_tree() -> void:
	_render_clipper_talent_tree()
	clipper_talent_window.popup_centered()

func _render_clipper_talent_tree() -> void:
	if clipper_talent_list==null:
		return
	for child in clipper_talent_list.get_children():
		child.queue_free()
	var progression: Dictionary=latest_api_data.get("agent_progression",{}).get("presenter",{})
	var stats: Dictionary=clipper_profile_data.get("stats",{})
	var total_xp:=maxi(0,int(progression.get("experience_points",stats.get("experience_points",0))))
	var per_level:=maxi(1,int(stats.get("experience_per_level",100)))
	var level:=int(total_xp/per_level)+1
	var xp_in_level:=total_xp%per_level
	clipper_talent_summary.text="Nivel %d · %d XP totales · %d/%d para el siguiente nivel" % [level,total_xp,xp_in_level,per_level]
	var talent_tree: Array=clipper_profile_data.get("capabilities",{}).get("talent_tree",[])
	if talent_tree.is_empty():
		var unavailable:=Label.new()
		unavailable.text="No se pudo cargar el árbol de habilidades. Actualiza la ficha de Milo cuando la oficina esté conectada."
		unavailable.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		clipper_talent_list.add_child(unavailable)
		return
	for node in talent_tree:
		if typeof(node)!=TYPE_DICTIONARY:
			continue
		var card:=PanelContainer.new()
		var content:=VBoxContainer.new()
		content.add_theme_constant_override("separation",3)
		var heading:=Label.new()
		var status:=str(node.get("status","planned"))
		var state_text: String="Hito alcanzado" if status=="mastered" else "Próximamente" if status=="planned" else "En evolución · %d/%d XP" % [mini(total_xp,int(node.get("xp_required",0))),int(node.get("xp_required",0))]
		heading.text="%s  ·  %s" % [node.get("name","Habilidad"),state_text]
		heading.add_theme_color_override("font_color",Color("e7c879") if status=="mastered" else Color("9db2c5"))
		content.add_child(heading)
		var description:=Label.new()
		description.text=str(node.get("description",""))
		description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		description.add_theme_font_size_override("font_size",11)
		content.add_child(description)
		card.add_child(content)
		clipper_talent_list.add_child(card)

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
	var subtitles_enabled:=clipper_subtitles_enabled==null or clipper_subtitles_enabled.button_pressed
	var aspect:=clipper_aspect_picker.get_item_text(clipper_aspect_picker.selected) if clipper_aspect_picker!=null else "9:16"
	var resolution:=clipper_resolution_picker.get_item_text(clipper_resolution_picker.selected) if clipper_resolution_picker!=null else "1080p"
	var output_path:=clipper_selected_output_directory if not clipper_selected_output_directory.is_empty() else (clipper_output_directory if not clipper_output_directory.is_empty() else "outputs/projects dentro de Pixel Agents")
	var clip_quantity: String="1 clip" if clip_count==1 else "%d clips" % clip_count
	var clip_verb: String="Se generará" if clip_count==1 else "Se generarán"
	var language_summary:=", ".join(selected_languages) if not selected_languages.is_empty() else "elige al menos un idioma"
	var subtitle_summary: String="subtítulos %s" % language_summary if subtitles_enabled else "sin subtítulos"
	if subtitles_enabled and clipper_subtitle_style_picker!=null:
		subtitle_summary+=" · "+clipper_subtitle_style_picker.get_item_text(clipper_subtitle_style_picker.selected).to_lower()
	var export_format: String=clipper_export_format_picker.get_item_text(clipper_export_format_picker.selected) if clipper_export_format_picker!=null else "MP4"
	var selected_reference_id:=str(clipper_reference_style_picker.get_item_metadata(clipper_reference_style_picker.selected)) if clipper_reference_style_picker!=null and clipper_reference_style_picker.selected>=0 else ""
	var reference_summary: String=""
	for reference in clipper_references_data:
		if str(reference.get("id",""))==selected_reference_id:
			reference_summary=" · estilo: "+str(reference.get("name","referencia"))
			break
	clipper_summary_label.text="%s %s de %d segundos · %s · %s (%s) · %s%s.\nSe guardarán en:\n%s" % [clip_verb,clip_quantity,clip_duration,aspect,resolution,subtitle_summary,export_format,reference_summary,output_path]
	var language_selection_invalid:=subtitles_enabled and selected_languages.is_empty()
	var reference_selection_invalid:=clipper_edit_pace_picker!=null and clipper_edit_pace_picker.selected==3 and selected_reference_id.is_empty()
	if clipper_generate_button!=null:
		clipper_generate_button.disabled=clipper_source_path.is_empty() or language_selection_invalid or reference_selection_invalid
	if clipper_preferences_save_button!=null:
		clipper_preferences_save_button.disabled=language_selection_invalid or reference_selection_invalid or clipper_profile_loading


func _on_clipper_subtitles_toggled(enabled: bool, mark_dirty: bool=true) -> void:
	clip_language_es.disabled=not enabled
	clip_language_en.disabled=not enabled
	clipper_subtitle_style_picker.disabled=not enabled
	clipper_subtitle_size_picker.disabled=not enabled
	clipper_subtitle_position_picker.disabled=not enabled
	if mark_dirty: _mark_clipper_settings_changed()
	else: update_clipper_summary()


func _mark_clipper_settings_changed() -> void:
	clipper_settings_dirty=true
	if clipper_profiles_status!=null and not clipper_selected_profile_id.is_empty():
		clipper_profiles_status.text="Cambios sin guardar en «%s»." % _clipper_profile_name(clipper_selected_profile_id)
	update_clipper_summary()


func collect_clipper_settings() -> Dictionary:
	var languages: Array[String]=[]
	if clip_language_es!=null and clip_language_es.button_pressed: languages.append("es")
	if clip_language_en!=null and clip_language_en.button_pressed: languages.append("en")
	var output_path:=clipper_selected_output_directory
	if output_path==clipper_output_directory: output_path=""
	return {
		"aspect_ratio":clipper_aspect_picker.get_item_text(clipper_aspect_picker.selected) if clipper_aspect_picker!=null else "9:16",
		"resolution":clipper_resolution_picker.get_item_text(clipper_resolution_picker.selected) if clipper_resolution_picker!=null else "1080p",
		"clip_count":clip_count_picker.get_item_id(clip_count_picker.selected) if clip_count_picker!=null else 3,
		"clip_duration_seconds":clip_duration_picker.get_item_id(clip_duration_picker.selected) if clip_duration_picker!=null else 30,
		"languages":languages,
		"subtitles_enabled":clipper_subtitles_enabled==null or clipper_subtitles_enabled.button_pressed,
		"subtitle_style":["classic","bold","boxed"][clipper_subtitle_style_picker.selected] if clipper_subtitle_style_picker!=null else "classic",
		"subtitle_size":["small","medium","large"][clipper_subtitle_size_picker.selected] if clipper_subtitle_size_picker!=null else "medium",
		"subtitle_position":["bottom","top","center"][clipper_subtitle_position_picker.selected] if clipper_subtitle_position_picker!=null else "bottom",
		"edit_style":["balanced","hook_first","spread"][clipper_edit_style_picker.selected] if clipper_edit_style_picker!=null else "balanced",
		"edit_pace":["calm","balanced","fast","reference"][clipper_edit_pace_picker.selected] if clipper_edit_pace_picker!=null else "balanced",
		"reference_style_id":str(clipper_reference_style_picker.get_item_metadata(clipper_reference_style_picker.selected)) if clipper_reference_style_picker!=null and clipper_reference_style_picker.selected>=0 else "",
		"music_file":clipper_music_file,
		"music_volume":clipper_music_volume_slider.value if clipper_music_volume_slider!=null else 0.12,
		"export_format":["mp4","mov","mkv"][clipper_export_format_picker.selected] if clipper_export_format_picker!=null else "mp4",
		"output_directory":output_path,
	}

func request_clipper_references() -> void:
	if clipper_reference_request!=null: return
	clipper_reference_request=HTTPRequest.new()
	clipper_reference_request.timeout=20.0
	add_child(clipper_reference_request)
	clipper_reference_request.request_completed.connect(_on_clipper_references_response.bind(clipper_reference_request,false,""))
	var url:=API_URL.replace("/api/status","/api/clipper/references")
	if clipper_reference_request.request(url)!=OK:
		clipper_reference_request.queue_free()
		clipper_reference_request=null
		if clipper_reference_status!=null: clipper_reference_status.text="No se pudieron consultar los estilos locales."

func _request_clipper_reference_action(action: String, payload: Dictionary) -> void:
	if clipper_reference_request!=null: return
	clipper_reference_request=HTTPRequest.new()
	clipper_reference_request.timeout=1800.0 if action=="analyze" else 20.0
	add_child(clipper_reference_request)
	clipper_reference_request.request_completed.connect(_on_clipper_references_response.bind(clipper_reference_request,true,action))
	var body:=payload.duplicate(true)
	body["action"]=action
	var headers:=PackedStringArray(["Content-Type: application/json"])
	var url:=API_URL.replace("/api/status","/api/clipper/references")
	if clipper_reference_request.request(url,headers,HTTPClient.METHOD_POST,JSON.stringify(body))!=OK:
		clipper_reference_request.queue_free()
		clipper_reference_request=null
		if clipper_reference_status!=null: clipper_reference_status.text="No se pudo enviar la acción de referencia."

func _on_clipper_references_response(result: int,response_code: int,_headers: PackedStringArray,body: PackedByteArray,request_node: HTTPRequest,was_action: bool,action: String) -> void:
	if clipper_reference_request==request_node: clipper_reference_request=null
	if is_instance_valid(request_node): request_node.queue_free()
	var response_text:=body.get_string_from_utf8().strip_edges()
	var parsed: Variant=JSON.parse_string(response_text) if response_text.begins_with("{") else null
	if result!=HTTPRequest.RESULT_SUCCESS or response_code<200 or response_code>=300 or typeof(parsed)!=TYPE_DICTIONARY:
		var detail:=str(parsed.get("error","")) if typeof(parsed)==TYPE_DICTIONARY else ""
		if clipper_reference_status!=null: clipper_reference_status.text="No se pudo completar la referencia. "+detail
		return
	var items: Variant=parsed.get("references",[])
	if typeof(items)!=TYPE_ARRAY: return
	clipper_references_data.clear()
	for item in items:
		if typeof(item)==TYPE_DICTIONARY: clipper_references_data.append(item)
	if was_action:
		clipper_selected_reference_id=str(parsed.get("selected_reference_id",""))
		if action=="analyze":
			clipper_reference_filename=""
			clipper_reference_file_label.text="Referencia analizada: "+str(clipper_selected_reference_id)
		elif action=="delete":
			clipper_reference_name_input.text=""
			clipper_reference_instructions_input.text=""
			clipper_reference_file_label.text="No hay vídeo seleccionado."
	var load_error:=str(parsed.get("error",""))
	if clipper_reference_picker!=null:
		clipper_reference_picker.clear()
		clipper_reference_picker.add_item("Añadir una referencia nueva")
		clipper_reference_picker.set_item_metadata(0,"")
	for index in range(clipper_reference_style_picker.item_count):
		clipper_reference_style_picker.remove_item(0)
	clipper_reference_style_picker.add_item("Sin referencia")
	clipper_reference_style_picker.set_item_metadata(0,"")
	for reference in clipper_references_data:
		var reference_id:=str(reference.get("id",""))
		var reference_name:=str(reference.get("name","Estilo"))
		clipper_reference_picker.add_item(reference_name)
		clipper_reference_picker.set_item_metadata(clipper_reference_picker.item_count-1,reference_id)
		clipper_reference_style_picker.add_item(reference_name)
		clipper_reference_style_picker.set_item_metadata(clipper_reference_style_picker.item_count-1,reference_id)
		if reference_id==clipper_reference_style_id:
			clipper_reference_style_picker.select(clipper_reference_style_picker.item_count-1)
	if clipper_reference_picker!=null:
		for index in range(clipper_reference_picker.item_count):
			if str(clipper_reference_picker.get_item_metadata(index))==clipper_selected_reference_id:
				clipper_reference_picker.select(index)
				break
	if not was_action and not load_error.is_empty():
		clipper_reference_status.text=load_error
	elif was_action:
		clipper_reference_status.text="Análisis guardado. Los rasgos visuales no inferidos quedan como instrucciones." if action=="analyze" else "Cambios guardados localmente."
	elif clipper_reference_status!=null:
		clipper_reference_status.text="%d estilo(s) de referencia local(es)." % clipper_references_data.size()
	if not was_action and not clipper_settings_dirty and not clipper_profiles_data.is_empty():
		_apply_selected_clipper_profile()
	if was_action and action=="analyze" and not clipper_selected_reference_id.is_empty():
		_show_selected_clipper_reference()

func _on_clipper_reference_selected(index: int) -> void:
	if clipper_reference_picker==null or index<0: return
	clipper_selected_reference_id=str(clipper_reference_picker.get_item_metadata(index))
	_show_selected_clipper_reference()

func _on_clipper_reference_style_profile_selected(index: int) -> void:
	if clipper_reference_style_picker==null or index<0: return
	clipper_reference_style_id=str(clipper_reference_style_picker.get_item_metadata(index))
	if clipper_edit_pace_picker!=null:
		if not clipper_reference_style_id.is_empty():
			clipper_edit_pace_picker.select(3)
		elif clipper_edit_pace_picker.selected==3:
			clipper_edit_pace_picker.select(1)
	_mark_clipper_settings_changed()

func _show_selected_clipper_reference() -> void:
	var reference: Dictionary={}
	for item in clipper_references_data:
		if str(item.get("id",""))==clipper_selected_reference_id:
			reference=item
			break
	if reference.is_empty():
		clipper_reference_name_input.text=""
		clipper_reference_instructions_input.text=""
		clipper_reference_file_label.text="No hay vídeo seleccionado." if clipper_reference_filename.is_empty() else "Vídeo: "+clipper_reference_filename
		return
	clipper_reference_name_input.text=str(reference.get("name",""))
	clipper_reference_instructions_input.text=str(reference.get("instructions",""))
	clipper_reference_file_label.text="Vídeo local: "+str(reference.get("filename",""))
	var analysis: Dictionary=reference.get("analysis",{})
	var cuts_per_minute:=float(analysis.get("cuts_per_minute",0.0))
	var pace_name: String={"calm":"pausado","balanced":"natural","fast":"rápido"}.get(str(analysis.get("recommendations",{}).get("edit_pace","balanced")),"natural")
	var story:=str(analysis.get("narrative_summary",""))
	var not_analyzed: Array=analysis.get("not_analyzed",[])
	clipper_reference_status.text="%.1f min · %dx%d · %.1f cambios de plano/min · ritmo recomendado: %s." % [float(analysis.get("duration_seconds",0.0))/60.0,int(analysis.get("width",0)),int(analysis.get("height",0)),cuts_per_minute,pace_name]
	if not story.is_empty(): clipper_reference_status.text+="\nEstructura narrativa (inferida del texto): "+story
	if not not_analyzed.is_empty(): clipper_reference_status.text+="\nNo medido: "+", ".join(not_analyzed)

func import_clipper_reference_source(path: String) -> void:
	var extension:=path.get_extension().to_lower()
	if not ["mp4","mov","mkv","webm","avi","m4v"].has(extension):
		clipper_reference_status.text="Formato no admitido. Elige MP4, MOV, MKV, WEBM, AVI o M4V."
		return
	var source:=FileAccess.open(path,FileAccess.READ)
	if source==null or source.get_length()>1000000000:
		clipper_reference_status.text="No se pudo leer la referencia o supera 1 GB."
		return
	if clipper_source_directory.is_empty():
		clipper_reference_status.text="Actualiza primero la lista local de Clipper."
		return
	var reference_dir:=clipper_source_directory.get_base_dir().path_join("authorized_references")
	DirAccess.make_dir_recursive_absolute(reference_dir)
	var filename:=path.get_file()
	var normalized_source:=path.replace("\\","/").to_lower()
	var destination_path:=reference_dir.path_join(filename)
	if normalized_source==destination_path.replace("\\","/").to_lower():
		clipper_reference_filename=filename
		source.close()
	else:
		var source_size:=source.get_length()
		var index:=2
		while FileAccess.file_exists(destination_path):
			filename=path.get_basename().get_file()+"_"+str(index)+"."+extension
			destination_path=reference_dir.path_join(filename)
			index+=1
		var destination:=FileAccess.open(destination_path,FileAccess.WRITE)
		if destination==null:
			source.close()
			clipper_reference_status.text="No se pudo copiar el vídeo a inputs/authorized_references."
			return
		var copied:=0
		while source.get_position()<source_size:
			var chunk:=source.get_buffer(mini(1048576,source_size-source.get_position()))
			if chunk.is_empty(): break
			destination.store_buffer(chunk)
			copied+=chunk.size()
		source.close()
		destination.close()
		if copied!=source_size:
			DirAccess.remove_absolute(destination_path)
			clipper_reference_status.text="La copia de la referencia quedó incompleta."
			return
		clipper_reference_filename=filename
	clipper_selected_reference_id=""
	if clipper_reference_picker!=null: clipper_reference_picker.select(0)
	clipper_reference_name_input.text=""
	clipper_reference_instructions_input.text=""
	clipper_reference_file_label.text="Vídeo listo: "+clipper_reference_filename
	clipper_reference_status.text="Escribe un nombre e instrucciones y pulsa Analizar y guardar."

func analyze_clipper_reference_from_ui() -> void:
	var name:=clipper_reference_name_input.text.strip_edges()
	if clipper_reference_filename.is_empty() or name.is_empty():
		clipper_reference_status.text="Elige un vídeo y escribe un nombre antes de analizar."
		return
	clipper_reference_status.text="Analizando el vídeo local con FFmpeg y Faster-Whisper; puede tardar unos minutos…"
	_request_clipper_reference_action("analyze",{"filename":clipper_reference_filename,"name":name,"instructions":clipper_reference_instructions_input.text.strip_edges()})

func update_clipper_reference_from_ui() -> void:
	if clipper_selected_reference_id.is_empty():
		clipper_reference_status.text="Selecciona un estilo guardado para actualizar sus instrucciones."
		return
	_request_clipper_reference_action("update",{"id":clipper_selected_reference_id,"name":clipper_reference_name_input.text.strip_edges(),"instructions":clipper_reference_instructions_input.text.strip_edges()})

func delete_clipper_reference_from_ui() -> void:
	if clipper_selected_reference_id.is_empty():
		clipper_reference_status.text="Selecciona un estilo guardado para eliminarlo."
		return
	_request_clipper_reference_action("delete",{"id":clipper_selected_reference_id})

func request_clipper_profiles() -> void:
	if clipper_profiles_request!=null:
		return
	clipper_profiles_request=HTTPRequest.new()
	clipper_profiles_request.timeout=8.0
	add_child(clipper_profiles_request)
	clipper_profiles_request.request_completed.connect(_on_clipper_profiles_response.bind(clipper_profiles_request,false,""))
	var url:=API_URL.replace("/api/status","/api/agents/presenter/profiles")
	if clipper_profiles_request.request(url)!=OK:
		clipper_profiles_request.queue_free()
		clipper_profiles_request=null
		if clipper_profiles_status!=null: clipper_profiles_status.text="No se pudieron consultar los perfiles locales."

func _request_clipper_profile_action(action: String, profile_id: String, extra: Dictionary) -> void:
	if clipper_profiles_request!=null:
		return
	if clipper_settings_dirty and action in ["set_default","duplicate","delete"]:
		if clipper_profiles_status!=null: clipper_profiles_status.text="Guarda los cambios del perfil actual antes de realizar esa acción."
		return
	clipper_profiles_request=HTTPRequest.new()
	clipper_profiles_request.timeout=8.0
	add_child(clipper_profiles_request)
	clipper_profiles_request.request_completed.connect(_on_clipper_profiles_response.bind(clipper_profiles_request,true,action))
	var body:=extra.duplicate(true)
	body["action"]=action
	body["id"]=profile_id
	if action in ["create","duplicate"]: body["name"]=clipper_profile_name_input.text.strip_edges()
	if action=="duplicate": body.erase("settings")
	if action=="create": body["settings"]=collect_clipper_settings()
	var headers:=PackedStringArray(["Content-Type: application/json"])
	var url:=API_URL.replace("/api/status","/api/agents/presenter/profiles")
	var error_code:=clipper_profiles_request.request(url,headers,HTTPClient.METHOD_POST,JSON.stringify(body))
	if error_code!=OK:
		clipper_profiles_request.queue_free()
		clipper_profiles_request=null
		if clipper_profiles_status!=null: clipper_profiles_status.text="No se pudo guardar el perfil."
		if clipper_preferences_pending_run:
			clipper_preferences_pending_run=false
			show_clip_notice("No se pudo guardar el perfil; no inicié el procesamiento.")

func save_current_clipper_profile() -> void:
	if clipper_profiles_data.is_empty() or clipper_selected_profile_id.is_empty():
		if clipper_profiles_status!=null: clipper_profiles_status.text="Cargando perfiles…"
		request_clipper_profiles()
		return
	_request_clipper_profile_action("save",clipper_selected_profile_id,collect_clipper_settings())

func _on_clipper_profiles_response(result: int,response_code: int,_headers: PackedStringArray,body: PackedByteArray,request_node: HTTPRequest,was_action: bool,action: String) -> void:
	if clipper_profiles_request==request_node: clipper_profiles_request=null
	if is_instance_valid(request_node): request_node.queue_free()
	var response_text:=body.get_string_from_utf8().strip_edges()
	var parsed: Variant=JSON.parse_string(response_text) if response_text.begins_with("{") else null
	if result!=HTTPRequest.RESULT_SUCCESS or response_code<200 or response_code>=300 or typeof(parsed)!=TYPE_DICTIONARY:
		var detail:=str(parsed.get("error","")) if typeof(parsed)==TYPE_DICTIONARY else ""
		if clipper_profiles_status!=null: clipper_profiles_status.text="No se pudo actualizar el perfil. "+detail
		if clipper_preferences_pending_run:
			clipper_preferences_pending_run=false
			show_clip_notice("No se pudo guardar el perfil; no inicié el procesamiento.")
		return
	if was_action:
		clipper_selected_profile_id=str(parsed.get("selected_profile_id",clipper_selected_profile_id))
		if action in ["save","create","duplicate"]: clipper_settings_dirty=false
		if clipper_profiles_status!=null:
			clipper_profiles_status.text="Perfil guardado." if action in ["save","create","duplicate"] else "Perfil predeterminado actualizado." if action=="set_default" else "Perfil eliminado."
	var items: Variant=parsed.get("profiles",[])
	if typeof(items)!=TYPE_ARRAY:
		if clipper_profiles_status!=null: clipper_profiles_status.text=str(parsed.get("error","La lista de perfiles no es válida."))
		return
	clipper_profiles_data.clear()
	for item in items:
		if typeof(item)==TYPE_DICTIONARY: clipper_profiles_data.append(item)
	clipper_default_profile_id=str(parsed.get("default_profile_id",clipper_default_profile_id))
	if clipper_automation_profile!=null:
		var previous_profile_id:=str(clipper_automation_profile.get_item_metadata(clipper_automation_profile.selected)) if clipper_automation_profile.selected>=0 else ""
		clipper_automation_profile.clear()
		for profile in clipper_profiles_data:
			clipper_automation_profile.add_item(str(profile.get("name","Perfil")))
			clipper_automation_profile.set_item_metadata(clipper_automation_profile.item_count-1,str(profile.get("id","")))
		_select_option_metadata(clipper_automation_profile,previous_profile_id if not previous_profile_id.is_empty() else clipper_default_profile_id)
	if not was_action and clipper_selected_profile_id.is_empty(): clipper_selected_profile_id=clipper_default_profile_id
	if was_action and clipper_selected_profile_id.is_empty(): clipper_selected_profile_id=str(parsed.get("selected_profile_id",clipper_default_profile_id))
	if clipper_profile_picker!=null:
		clipper_profile_picker.clear()
		for profile in clipper_profiles_data:
			var item_name:=str(profile.get("name","Perfil"))
			if str(profile.get("id",""))==clipper_default_profile_id: item_name+=" · predeterminado"
			clipper_profile_picker.add_item(item_name)
			clipper_profile_picker.set_item_metadata(clipper_profile_picker.item_count-1,str(profile.get("id","")))
			if str(profile.get("id",""))==clipper_selected_profile_id: clipper_profile_picker.select(clipper_profile_picker.item_count-1)
		if clipper_profile_picker.selected<0 and clipper_profile_picker.item_count>0:
			clipper_profile_picker.select(0)
			clipper_selected_profile_id=str(clipper_profile_picker.get_item_metadata(0))
	if not was_action and clipper_profiles_status!=null:
		var load_error:=str(parsed.get("error",""))
		clipper_profiles_status.text=load_error if not load_error.is_empty() else "Perfil predeterminado: "+_clipper_profile_name(clipper_default_profile_id)
	if not clipper_settings_dirty:
		_apply_selected_clipper_profile()
	if not was_action and clipper_preferences_pending_run:
		clipper_pending_job_settings=collect_clipper_settings()
		_request_clipper_profile_action("save",clipper_selected_profile_id,clipper_pending_job_settings)
	elif was_action and action=="save" and clipper_preferences_pending_run:
		clipper_preferences_pending_run=false
		var pending:=clipper_pending_job_settings.duplicate(true)
		clipper_pending_job_settings.clear()
		if clipper_preferences_status!=null: clipper_preferences_status.text="Perfil guardado; iniciando el trabajo."
		submit_clipper_job(pending)

func _clipper_profile_name(profile_id: String) -> String:
	for profile in clipper_profiles_data:
		if str(profile.get("id",""))==profile_id: return str(profile.get("name","Perfil"))
	return profile_id

func _apply_selected_clipper_profile() -> void:
	for profile in clipper_profiles_data:
		if str(profile.get("id",""))==clipper_selected_profile_id:
			var settings: Variant=profile.get("settings",{})
			if typeof(settings)==TYPE_DICTIONARY: apply_clipper_settings(settings)
			clipper_settings_dirty=false
			return

func _on_clipper_profile_selected(index: int) -> void:
	if index<0 or clipper_profile_picker==null: return
	var profile_id:=str(clipper_profile_picker.get_item_metadata(index))
	if clipper_settings_dirty:
		if clipper_profiles_status!=null: clipper_profiles_status.text="Guarda los cambios del perfil actual antes de cambiar."
		for i in range(clipper_profile_picker.item_count):
			if str(clipper_profile_picker.get_item_metadata(i))==clipper_selected_profile_id: clipper_profile_picker.select(i)
		return
	clipper_selected_profile_id=profile_id
	_apply_selected_clipper_profile()
	if clipper_profiles_status!=null: clipper_profiles_status.text="Editando: "+_clipper_profile_name(profile_id)

func _open_clipper_profile_name_dialog(action: String) -> void:
	clipper_profile_name_action=action
	clipper_profile_name_input.text=""
	clipper_profile_name_dialog.title="Duplicar perfil" if action=="duplicate" else "Crear perfil personalizado"
	clipper_profile_name_dialog.popup_centered(Vector2i(400,150))
	clipper_profile_name_input.grab_focus()

func _on_clipper_profile_name_confirmed() -> void:
	var action:=clipper_profile_name_action
	_request_clipper_profile_action(action,clipper_selected_profile_id,{})

func _confirm_delete_clipper_profile() -> void:
	var current:=_clipper_profile_name(clipper_selected_profile_id)
	var is_builtin:=clipper_selected_profile_id in ["tiktok","youtube_shorts","instagram_reels"]
	if is_builtin:
		if clipper_profiles_status!=null: clipper_profiles_status.text="Los tres perfiles iniciales se conservan; puedes editarlos o duplicarlos."
		return
	clipper_profile_delete_dialog.dialog_text="¿Eliminar el perfil «%s»? Esta acción no se puede deshacer." % current
	clipper_profile_delete_dialog.popup_centered(Vector2i(430,150))


func request_clipper_profile(save: bool) -> void:
	if clipper_profile_request!=null:
		if save: clipper_profile_save_after_load=true
		return
	if save and clipper_profile_data.is_empty():
		clipper_profile_save_after_load=true
		request_clipper_profile(false)
		return
	clipper_profile_request=HTTPRequest.new()
	clipper_profile_request.timeout=8.0
	add_child(clipper_profile_request)
	clipper_profile_request.request_completed.connect(_on_clipper_profile_response.bind(clipper_profile_request,save))
	var url:=API_URL.replace("/api/status","/api/agents/presenter/profile")
	var error_code:=OK
	if save:
		clipper_profile_loading=true
		clipper_preferences_status.text="Guardando las preferencias de Milo…"
		clipper_preferences_save_button.disabled=true
		var headers:=PackedStringArray(["Content-Type: application/json"])
		var payload:=JSON.stringify({"settings":collect_clipper_settings()})
		error_code=clipper_profile_request.request(url,headers,HTTPClient.METHOD_POST,payload)
	else:
		error_code=clipper_profile_request.request(url)
	if error_code!=OK:
		clipper_profile_request.queue_free()
		clipper_profile_request=null
		clipper_profile_loading=false
		if clipper_preferences_status!=null: clipper_preferences_status.text="No se pudieron consultar las preferencias locales."
		if clipper_preferences_save_button!=null: clipper_preferences_save_button.disabled=false
		clipper_preferences_pending_run=false
		clipper_profile_save_after_load=false


func _on_clipper_profile_response(result: int,response_code: int,_headers: PackedStringArray,body: PackedByteArray,request_node: HTTPRequest,was_save: bool) -> void:
	if clipper_profile_request==request_node:
		clipper_profile_request=null
	if is_instance_valid(request_node): request_node.queue_free()
	clipper_profile_loading=false
	var parsed: Variant=null
	var response_text:=body.get_string_from_utf8().strip_edges()
	if result==HTTPRequest.RESULT_SUCCESS and response_text.begins_with("{"):
		parsed=JSON.parse_string(response_text)
	if result!=HTTPRequest.RESULT_SUCCESS or response_code<200 or response_code>=300 or typeof(parsed)!=TYPE_DICTIONARY:
		var detail:=str(parsed.get("error","")) if typeof(parsed)==TYPE_DICTIONARY else ""
		clipper_profile_error="no disponibles (se reintentará)"
		if clipper_preferences_status!=null:
			clipper_preferences_status.text=("No se pudieron guardar las preferencias. " if was_save else "No se pudieron cargar las preferencias. ")+detail
		if clipper_preferences_save_button!=null: clipper_preferences_save_button.disabled=false
		if clipper_preferences_pending_run:
			clipper_preferences_pending_run=false
			show_clip_notice("No se pudo guardar la configuración; no inicié el procesamiento.")
		clipper_profile_save_after_load=false
		return
	if was_save:
		clipper_settings_dirty=false
		if clipper_preferences_status!=null: clipper_preferences_status.text="Preferencias guardadas en este equipo. Se aplicarán a los próximos trabajos."
		if clipper_preferences_save_button!=null: clipper_preferences_save_button.disabled=false
		if clipper_preferences_pending_run:
			clipper_preferences_pending_run=false
			var pending:=clipper_pending_job_settings.duplicate(true)
			clipper_pending_job_settings.clear()
			submit_clipper_job(pending)
		return
	clipper_profile_data=parsed.get("profile",{}) if typeof(parsed.get("profile",{}))==TYPE_DICTIONARY else {}
	clipper_profile_error=""
	if not clipper_settings_dirty:
		if clipper_profiles_data.is_empty():
			apply_clipper_settings(clipper_profile_data.get("settings",{}))
		else:
			_apply_selected_clipper_profile()
	update_clipper_personal_card()
	if clipper_preferences_status!=null:
		var settings_error:=str(clipper_profile_data.get("settings_error",""))
		clipper_preferences_status.text=settings_error if not settings_error.is_empty() else ("Hay cambios sin guardar." if clipper_settings_dirty else "Preferencias locales cargadas.")
	if clipper_profile_save_after_load:
		clipper_profile_save_after_load=false
		request_clipper_profile(true)


func apply_clipper_settings(settings: Dictionary) -> void:
	clipper_profile_loading=true
	for picker_setting in [
		[clipper_aspect_picker,str(settings.get("aspect_ratio","9:16"))],
		[clipper_resolution_picker,str(settings.get("resolution","1080p"))],
		[clipper_subtitle_style_picker,{"classic":"Clásico","bold":"Negrita","boxed":"Recuadro"}.get(str(settings.get("subtitle_style","classic")),"Clásico")],
		[clipper_subtitle_size_picker,{"small":"Pequeño","medium":"Mediano","large":"Grande"}.get(str(settings.get("subtitle_size","medium")),"Mediano")],
		[clipper_subtitle_position_picker,{"bottom":"Abajo","top":"Arriba","center":"Centro"}.get(str(settings.get("subtitle_position","bottom")),"Abajo")],
		[clipper_edit_style_picker,{"balanced":"Equilibrado","hook_first":"Gancho al inicio","spread":"Momentos variados"}.get(str(settings.get("edit_style","balanced")),"Equilibrado")],
		[clipper_edit_pace_picker,{"calm":"Pausado","balanced":"Natural","fast":"Rápido","reference":"Según referencia"}.get(str(settings.get("edit_pace","balanced")),"Natural")],
		[clipper_export_format_picker,str(settings.get("export_format","mp4")).to_upper()],
	]:
		var picker:=picker_setting[0] as OptionButton
		var wanted:=str(picker_setting[1])
		for index in range(picker.item_count):
			if picker.get_item_text(index)==wanted:
				picker.select(index)
				break
	var clip_count:=int(settings.get("clip_count",3))
	for index in range(clip_count_picker.item_count):
		if clip_count_picker.get_item_id(index)==clip_count:
			clip_count_picker.select(index)
			break
	var duration:=int(settings.get("clip_duration_seconds",30))
	for index in range(clip_duration_picker.item_count):
		if clip_duration_picker.get_item_id(index)==duration:
			clip_duration_picker.select(index)
			break
	var languages: Array=settings.get("languages",["es"])
	clip_language_es.set_pressed_no_signal(languages.has("es"))
	clip_language_en.set_pressed_no_signal(languages.has("en"))
	clipper_subtitles_enabled.set_pressed_no_signal(bool(settings.get("subtitles_enabled",true)))
	clipper_music_file=str(settings.get("music_file",""))
	if clipper_music_label!=null: clipper_music_label.text="Música: "+clipper_music_file if not clipper_music_file.is_empty() else "Sin música"
	if clipper_music_volume_slider!=null: clipper_music_volume_slider.value=float(settings.get("music_volume",0.12))
	clipper_reference_style_id=str(settings.get("reference_style_id",""))
	if clipper_reference_style_picker!=null:
		clipper_reference_style_picker.select(0)
		for index in range(clipper_reference_style_picker.item_count):
			if str(clipper_reference_style_picker.get_item_metadata(index))==clipper_reference_style_id:
				clipper_reference_style_picker.select(index)
				break
	_on_clipper_subtitles_toggled(clipper_subtitles_enabled.button_pressed,false)
	var saved_output:=str(settings.get("output_directory",""))
	if not saved_output.is_empty():
		clipper_selected_output_directory=saved_output
	elif not clipper_output_directory.is_empty():
		clipper_selected_output_directory=clipper_output_directory
	clipper_profile_loading=false
	update_clipper_summary()


func update_clipper_personal_card() -> void:
	if clipper_personal_card==null:
		return
	clipper_personal_card.visible=selected_agent_id=="presenter"
	var stats: Dictionary=clipper_profile_data.get("stats",{})
	var progression: Dictionary=latest_api_data.get("agent_progression",{}).get("presenter",{})
	if not progression.is_empty():
		var total_xp:=maxi(0,int(progression.get("experience_points",0)))
		var per_level:=100
		var current_level:=int(total_xp/per_level)+1
		var xp_in_level:=total_xp%per_level
		if clipper_experience_label!=null:
			clipper_experience_label.text="Nivel %d · %d/%d XP" % [current_level,xp_in_level,per_level]
		if clipper_experience_bar!=null:
			clipper_experience_bar.value=xp_in_level
	else:
		var profile_level:=int(stats.get("level",1))
		if clipper_experience_label!=null: clipper_experience_label.text="Nivel %d · %d/%d XP" % [profile_level,int(stats.get("level_progress",0)),int(stats.get("experience_per_level",100))]
		if clipper_experience_bar!=null: clipper_experience_bar.value=int(stats.get("level_progress",0))
	var recent_tasks: Array=latest_api_data.get("task_history",[])
	if not recent_tasks.is_empty():
		var completed:=0
		var failed:=0
		var has_clipper_task:=false
		for task in recent_tasks:
			if typeof(task)!=TYPE_DICTIONARY or str(task.get("agent_id",""))!="presenter" or not str(task.get("task","" )).begins_with("Clipper:"): continue
			has_clipper_task=true
			if str(task.get("state",""))=="Completado": completed+=1
			elif str(task.get("state",""))=="Error": failed+=1
		if has_clipper_task: stats={"completed_tasks":completed,"failed_tasks":failed}
	var completion_summary: String="Ediciones: %d completadas · %d con error" % [int(stats.get("completed_tasks",0)),int(stats.get("failed_tasks",0))]
	if clipper_task_stats_label!=null: clipper_task_stats_label.text=completion_summary
	if clipper_personality_label!=null:
		clipper_personality_label.text=str(clipper_profile_data.get("personality","Editor audiovisual cercano y meticuloso."))
	if clipper_skills_label!=null:
		var skills: Array=clipper_profile_data.get("capabilities",{}).get("skills",[])
		var available_skills: Array[String]=[]
		for skill in skills:
			if typeof(skill)==TYPE_DICTIONARY and str(skill.get("status",""))=="available":
				available_skills.append(str(skill.get("name","")))
		clipper_skills_label.text="Habilidades: "+(" · ".join(available_skills) if not available_skills.is_empty() else (clipper_profile_error if not clipper_profile_error.is_empty() else "consultando capacidades"))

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

func import_clipper_music(path: String) -> void:
	var extension:=path.get_extension().to_lower()
	if not ["mp3","wav","m4a","aac","flac","ogg"].has(extension):
		show_clip_notice("Formato de audio no admitido.")
		return
	if clipper_source_directory.is_empty():
		show_clip_notice("Actualiza primero la lista local de Clipper.")
		return
	var source:=FileAccess.open(path,FileAccess.READ)
	if source==null or source.get_length()>250000000:
		show_clip_notice("No se pudo leer la pista o supera 250 MB.")
		return
	var music_dir:=clipper_source_directory.get_base_dir().path_join("authorized_music")
	DirAccess.make_dir_recursive_absolute(music_dir)
	var destination_name:=path.get_file()
	var destination_path:=music_dir.path_join(destination_name)
	var suffix:=2
	while FileAccess.file_exists(destination_path):
		destination_name=path.get_basename().get_file()+"_"+str(suffix)+"."+extension
		destination_path=music_dir.path_join(destination_name)
		suffix+=1
	var destination:=FileAccess.open(destination_path,FileAccess.WRITE)
	if destination==null:
		source.close()
		show_clip_notice("No se pudo copiar la música a inputs/authorized_music.")
		return
	destination.store_buffer(source.get_buffer(source.get_length()))
	source.close()
	destination.close()
	clipper_music_file=destination_name
	if clipper_music_label!=null: clipper_music_label.text="Música: "+destination_name
	_mark_clipper_settings_changed()

func open_clipper_output() -> void:
	if not clipper_selected_output_directory.is_empty():
		clipper_output_dialog.current_dir=clipper_selected_output_directory
	clipper_output_dialog.popup_centered_ratio(0.62)

func set_clipper_output(path: String) -> void:
	clipper_selected_output_directory=path
	_mark_clipper_settings_changed()
	show_clip_notice("Los clips se guardarán en: "+path)

func reset_clipper_output() -> void:
	clipper_selected_output_directory=clipper_output_directory
	_mark_clipper_settings_changed()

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
	if clipper_profile_data.is_empty() and clipper_profile_request==null:
		request_clipper_profile(false)
	if clipper_profiles_data.is_empty() and clipper_profiles_request==null:
		request_clipper_profiles()
	if clipper_references_data.is_empty() and clipper_reference_request==null:
		request_clipper_references()
	if not clipper_source_path.is_empty() and FileAccess.file_exists(clipper_source_path):
		clip_source_label.text=clipper_source_path.get_file()+" · listo para procesar"
	update_clipper_summary()
	clipper_dialog.popup_centered(Vector2i(800,760))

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


func open_clipper_history() -> void:
	if right_tabs!=null: right_tabs.current_tab=1
	if task_history_label!=null: task_history_label.show()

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
	header.mouse_filter=Control.MOUSE_FILTER_STOP
	stack.add_child(header)
	var heading:=Label.new()
	heading.text="MI EQUIPO"
	heading.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	heading.mouse_filter=Control.MOUSE_FILTER_IGNORE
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
	var footer:=HBoxContainer.new()
	var footer_spacer:=Control.new()
	footer_spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	footer.add_child(footer_spacer)
	var resize_grip:=Button.new()
	resize_grip.text="↘"
	resize_grip.custom_minimum_size=Vector2(28,20)
	footer.add_child(resize_grip)
	stack.add_child(footer)
	register_floating_window(roster_panel,header,resize_grip,"team")

func toggle_agent_manager() -> void:
	roster_panel.visible=not roster_panel.visible
	if roster_panel.visible:
		context_panel.hide()
		if workspace_panel!=null and workspace_panel.visible:
			toggle_agent_workspace()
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
		if break_reservation_agent_id==agent_id:
			break_reservation_agent_id=""
		set_agent_pose(agent,false)
		agent["mode"]="inactive"
		set_activity(agent,"inactive")
		agent["cup"].visible=false
		agent["ring"].visible=false
		station["root"].visible=false
		station["chair"].visible=false
		actor.visible=false
		(agent["navigation"] as NavigationAgent3D).avoidance_enabled=false
		agent["picker"].input_ray_pickable=false
		agent["picker"].collision_layer=0
		requested_breaks.erase(agent_id)
	else:
		station["root"].visible=true
		station["chair"].visible=true
		actor.position=station["standby"]
		actor.visible=true
		agent["picker"].input_ray_pickable=true
		agent["picker"].collision_layer=1
		agent["node"]=str(station["standby_node"])
		agent["previous"]=""
		agent["steps"]=0
		agent["mode"]="available"
		set_agent_pose(agent,false)
		(agent["navigation"] as NavigationAgent3D).avoidance_enabled=true
		update_station(agent,"idle")
		set_activity(agent,"Disponible")
		schedule_idle(agent,randf_range(24.0,40.0))
	if agent_activity_labels.has(agent_id):
		agent_activity_labels[agent_id].visible=active
	refresh_agent_selector()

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
	for agent in agents:
		if not bool(agent.get("active",false)):
			continue
		(agent["navigation"] as NavigationAgent3D).avoidance_enabled=true
		if agent["mode"]=="available" and not (agent["timer"] as Timer).is_stopped():
			continue
		if agent["mode"]=="available":
			schedule_idle(agent,randf_range(24.0,40.0))
	rebuild_agent_manager()

func apply_default_agent_roster() -> void:
	var defaults: Array=[]
	for agent_id in FREE_TEAM_AGENT_IDS:
		var identity: Dictionary=FREE_TEAM_AGENT_DEFAULTS.get(agent_id,{})
		defaults.append({
			"id":agent_id,
			"name":str(identity.get("name",agent_id)),
			"role":str(identity.get("role",agent_id)),
			"custom":agent_id=="publisher",
			"active":true,
		})
	apply_agent_roster(defaults)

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
	var conversations: Dictionary=latest_api_data.get("chat_history",{})
	var messages: Array=conversations.get(selected_agent_id,[])
	var signature:=selected_agent_id+":"+JSON.stringify(messages)
	if signature==chat_rendered_signature: return
	chat_rendered_signature=signature
	if chat_transcript!=null:
		chat_transcript.clear()
		if messages.is_empty():
			chat_transcript.append_text("Empieza una conversación con "+str(get_agent_spec(selected_agent_id).get("name","el agente"))+".")
		else:
			for item in messages:
				var role:=str(item.get("role","assistant"))
				var speaker: String="TÚ" if role=="user" else str(get_agent_spec(selected_agent_id).get("name","AGENTE")).to_upper()
				chat_transcript.append_text(speaker+"\n"+str(item.get("content",""))+"\n\n")
	if workspace_chat_transcript!=null:
		workspace_chat_signature=""
		if workspace_panel!=null and workspace_panel.visible: _render_workspace_chat()

func submit_chat_message(from_workspace: bool=false) -> void:
	if chat_request!=null:
		return
	var source_input:=workspace_chat_input if from_workspace else chat_input
	var source_hint:=workspace_chat_hint if from_workspace else chat_hint
	var message:=source_input.text.strip_edges()
	if message.is_empty():
		return
	chat_request=HTTPRequest.new()
	chat_request.name="Mensaje del chat local"
	chat_request.timeout=300.0
	add_child(chat_request)
	chat_request.request_completed.connect(_on_chat_response.bind(chat_request))
	var headers:=PackedStringArray(["Content-Type: application/json"])
	var active_sessions: Dictionary=latest_api_data.get("active_chat_sessions",{})
	var payload: Dictionary={"agent":selected_agent_id,"message":message}
	var session_id:=str(active_sessions.get(selected_agent_id,""))
	if not session_id.is_empty(): payload["session_id"]=session_id
	var error_code:=chat_request.request(API_URL.replace("/api/status","/api/chat"),headers,HTTPClient.METHOD_POST,JSON.stringify(payload))
	if error_code!=OK:
		source_hint.text="No se pudo contactar con el servicio local."
		chat_request.queue_free()
		chat_request=null
	else:
		source_input.clear()
		source_hint.text="Enviando a "+str(get_agent_spec(selected_agent_id).get("name","el agente"))+"…"

func _on_chat_response(result: int,response_code: int,_headers: PackedStringArray,body: PackedByteArray,request_node: HTTPRequest) -> void:
	var parsed: Variant=JSON.parse_string(body.get_string_from_utf8())
	if request_node!=null:
		request_node.queue_free()
	if chat_request==request_node:
		chat_request=null
	if result!=HTTPRequest.RESULT_SUCCESS or response_code<200 or response_code>=300:
		var detail:=str(parsed.get("error","No se pudo enviar el mensaje.")) if typeof(parsed)==TYPE_DICTIONARY else "No se pudo contactar con el servicio local."
		chat_hint.text=detail
		if workspace_chat_hint!=null: workspace_chat_hint.text=detail
		return
	chat_hint.text="El agente está respondiendo…"
	if workspace_chat_hint!=null: workspace_chat_hint.text="El agente está respondiendo…"
	request_status()

func update_hud_layout() -> void:
	if work_panel_control == null:
		return
	var viewport_size:=get_viewport().get_visible_rect().size
	var sidebar_visible:=work_panel_control.visible and not focus_mode_active
	var sidebar_width:=clampf(viewport_size.x*0.31,340.0,430.0) if sidebar_visible else 0.0
	work_panel_control.offset_left=-sidebar_width-20.0
	work_panel_control.offset_right=-20.0
	if roster_panel!=null and not floating_window_rects.has("team"):
		roster_panel.offset_bottom=maxf(310.0,viewport_size.y-184.0)
	elif roster_panel!=null:
		_clamp_floating_window(roster_panel,_floating_window_min_size("team"))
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
	if clip_preview_section!=null:
		clip_preview_section.visible=selected_agent_id=="presenter" and clip_preview_row!=null and clip_preview_row.get_child_count()>0
	if clipper_progress_section!=null and selected_agent_id!="presenter":
		clipper_progress_section.hide()
	elif selected_agent_id=="presenter" and not latest_api_data.is_empty():
		update_clipper_progress(latest_api_data)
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
		"presenter":"Edita vídeos locales autorizados, aplica tus preferencias y exporta clips listos para revisar.",
		"publisher":"Crea títulos, descripciones y hashtags; mantiene los borradores pendientes de tu aprobación.",
		"bitcoin":"Analiza investigación y fuentes sobre Bitcoin con el modelo local.",
		"altcoins":"Resume información y riesgos de protocolos a partir de las fuentes proporcionadas.",
		"opportunities":"Propone temas editoriales basados en la información de la tarea.",
		"programmer":"Prepara propuestas revisables de cambios de código; no las aplica sin confirmación."
	}
	if agent_summary_label!=null:
		agent_summary_label.text=str(summaries.get(selected_agent_id,"Agente personalizado. Consulta su especialidad en el gestor de agentes."))
	update_clipper_personal_card()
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
	OS.set_environment("PIXEL_AGENTS_PORT","8774")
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

func apply_real_status(data: Dictionary) -> void:
	latest_api_data=data.duplicate(true)
	if clipper_profile_data.is_empty() and clipper_profile_request==null and Time.get_ticks_msec()>=clipper_profile_retry_after_msec:
		clipper_profile_retry_after_msec=Time.get_ticks_msec()+5000
		request_clipper_profile(false)
	update_agent_activity(data.get("agent_activity",[]))
	render_task_history(data.get("task_history",[]))
	if workspace_panel!=null and workspace_panel.visible:
		render_agent_workspace()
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
	var active_clipper:=selected_agent_id=="presenter" and str(data.get("agent_id",""))=="presenter" and str(data.get("phase","" )).begins_with("Clipper ·") and str(data.get("status",""))=="working"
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
	var export_format: String="mp4"
	var manifest_path:=run_directory.path_join("manifest.json")
	if FileAccess.file_exists(manifest_path):
		var manifest_file:=FileAccess.open(manifest_path,FileAccess.READ)
		if manifest_file!=null:
			var manifest: Variant=JSON.parse_string(manifest_file.get_as_text())
			if typeof(manifest)==TYPE_DICTIONARY:
				if typeof(manifest.get("target_languages",[]))==TYPE_ARRAY:
					languages=manifest.get("target_languages",[])
				export_format=str(manifest.get("export_format","mp4"))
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
		var clip_path:=run_directory.path_join("clip_%02d_%s.%s" % [index,language,export_format])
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
	clip_preview_section.visible=selected_agent_id=="presenter" and loaded_count>0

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
		if clipper_profile_data.is_empty() and clipper_profile_request==null:
			request_clipper_profile(false)
		clipper_dialog.popup_centered(Vector2i(800,760))

func start_clipper() -> void:
	if clipper_source_path.is_empty():
		show_clip_notice("Elige primero un vídeo del PC.")
		return
	var settings:=collect_clipper_settings()
	var selected_languages: Array=settings.get("languages",[])
	if bool(settings.get("subtitles_enabled",true)) and selected_languages.is_empty():
		show_clip_notice("Selecciona al menos un idioma para los subtítulos.")
		return
	if str(settings.get("edit_pace","balanced"))=="reference" and str(settings.get("reference_style_id","")).is_empty():
		show_clip_notice("Elige un estilo de referencia o cambia el ritmo antes de continuar.")
		return
	clipper_pending_job_settings=settings
	clipper_preferences_pending_run=true
	if clipper_profiles_data.is_empty() or clipper_selected_profile_id.is_empty():
		if clipper_profiles_status!=null: clipper_profiles_status.text="Cargando perfiles antes de iniciar…"
		request_clipper_profiles()
		return
	if clipper_preferences_status!=null: clipper_preferences_status.text="Guardando el perfil antes de iniciar…"
	_request_clipper_profile_action("save",clipper_selected_profile_id,settings)


func submit_clipper_job(settings: Dictionary) -> void:
	var languages: Array=settings.get("languages",[])
	var clip_count:=int(settings.get("clip_count",3))
	var clip_duration:=int(settings.get("clip_duration_seconds",30))
	var output_directory:=str(settings.get("output_directory",""))
	if output_directory.is_empty(): output_directory=clipper_output_directory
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
	show_clip_notice("Clipper está creando %d %s de %d segundos en %s." % [clip_count,"clip" if clip_count==1 else "clips",clip_duration,output_directory])
	post_action("/api/clipper/process",{"filename":clipper_source_path.get_file(),"languages":languages,"clip_count":clip_count,"clip_duration_seconds":clip_duration,"subtitles_enabled":bool(settings.get("subtitles_enabled",true)),"output_directory":output_directory,"profile_id":clipper_selected_profile_id,"settings":settings})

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
	var agent_id:=str(agent["id"])
	if break_reservation_agent_id==agent_id:
		break_reservation_agent_id=""
	requested_breaks.erase(agent_id)
	(agent["timer"] as Timer).stop()
	cancel_motion(agent)
	agent["cup"].visible=false
	set_agent_pose(agent,false)
	agent["mode"]="to-desk"
	set_activity(agent,"YENDO A SU PUESTO")
	var home_node:=str(agent["station"]["standby_node"])
	var generation:=int(agent["generation"])
	var arrived: bool=await walk_via_route(agent,home_node,agent["station"]["seat"],generation)
	if not arrived or generation!=int(agent["generation"]) or agent["mode"]!="to-desk":
		return
	agent["mode"]="working"
	set_agent_pose(agent,true)
	set_activity(agent,"TRABAJANDO")
	start_next_requested_break()

func leave_work(agent: Dictionary, failed: bool=false) -> void:
	cancel_motion(agent)
	agent["cup"].visible=false
	if failed:
		set_agent_pose(agent,true)
		agent["mode"]="error"
		set_activity(agent,"ERROR")
	else:
		set_agent_pose(agent,false)
		agent["mode"]="returning"
		set_activity(agent,"APARTÁNDOSE DE SU SILLA")
	var break_kind:=str(requested_breaks.get(str(agent["id"]),""))
	requested_breaks.erase(str(agent["id"]))
	if failed:
		if break_kind!="": begin_break(agent,break_kind,false)
		return
	var generation:=int(agent["generation"])
	var home_node:=str(agent["station"]["standby_node"])
	var home_point: Vector3=agent["station"]["standby"]
	var cleared_chair: bool=await walk_via_route(agent,home_node,home_point,generation)
	if not cleared_chair or generation!=int(agent["generation"]) or str(agent.get("mode",""))!="returning":
		return
	agent["node"]=home_node
	agent["mode"]="available"
	set_activity(agent,"Disponible")
	if break_kind!="":
		begin_break(agent,break_kind,false)
	else:
		schedule_idle(agent,randf_range(2.0,5.0))

func set_agent_pose(agent: Dictionary, seated: bool) -> void:
	agent["seated"]=seated
	for i in range(agent["legs"].size()):
		var side: float = -0.13 if i==0 else 0.13
		if seated:
			agent["legs"][i].position=Vector3(side,0.79,-0.29)
			agent["legs"][i].rotation.x=PI/2.0
			agent["shoes"][i].position=Vector3(side,0.30,-0.50)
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
	var timer: Timer=agent["timer"]
	timer.stop()
	if not bool(agent.get("active",false)) or str(agent.get("mode",""))!="available":
		return
	timer.wait_time=maxf(0.1,delay)
	timer.start()

func _on_idle_timeout(agent: Dictionary) -> void:
	if agent["mode"]=="on-break":
		end_break(agent)
	elif agent["mode"]=="available":
		idle_move(agent)

func idle_move(agent: Dictionary) -> void:
	if not bool(agent.get("active",false)) or str(agent.get("mode",""))!="available":
		return
	if break_reservation_agent_id!="":
		schedule_idle(agent,randf_range(8.0,14.0))
		return
	var kind:= "cafe" if randf()<0.52 else "lounge"
	begin_break(agent,kind,true)

func begin_break(agent: Dictionary, kind: String, ambient: bool=false) -> void:
	var agent_id:=str(agent["id"])
	if break_reservation_agent_id!="" and break_reservation_agent_id!=agent_id:
		if ambient:
			schedule_idle(agent,randf_range(8.0,14.0))
		else:
			requested_breaks[agent_id]=kind
		return
	break_reservation_agent_id=agent_id
	agent["ambient_break"]=ambient
	cancel_motion(agent)
	(agent["timer"] as Timer).stop()
	agent["mode"]="break-travel"
	set_activity(agent,"CAMINANDO A POR CAFÉ" if kind=="cafe" else "CAMINANDO A DESCANSAR")
	var destination: String="cafe_stop" if kind=="cafe" else ("lounge_left" if randf()<0.5 else "lounge_stop")
	var moved: bool=await walk_via_route(agent,destination,route_points[destination],int(agent["generation"]))
	if not moved:
		if agent["mode"]=="break-travel":
			agent["mode"]="available"
			set_activity(agent,"Disponible")
		_schedule_after_break_failure(agent)
		agent["ambient_break"]=false
		return
	if agent["mode"]!="break-travel":
		return
	agent["node"]=destination
	agent["mode"]="on-break"
	agent["steps"]=0
	if destination=="lounge_left" or destination=="lounge_right": set_agent_pose(agent,true)
	agent["cup"].visible=kind=="cafe"
	set_activity(agent,"TOMANDO CAFÉ" if kind=="cafe" else "DESCANSANDO")
	var timer: Timer=agent["timer"]
	timer.wait_time=randf_range(5.0,8.5) if ambient else randf_range(4.0,7.0)
	timer.start()

func end_break(agent: Dictionary) -> void:
	agent["cup"].visible=false
	set_agent_pose(agent,false)
	agent["mode"]="returning"
	set_activity(agent,"VOLVIENDO A SU PUESTO")
	var home_node: String=str(agent["station"]["standby_node"])
	var home_position: Vector3=agent["station"]["standby"]
	var moved: bool=await walk_via_route(agent,home_node,home_position,int(agent["generation"]))
	if moved:
		agent["node"]=home_node
		agent["mode"]="available"
		agent["steps"]=0
		set_agent_pose(agent,false)
		set_activity(agent,"Disponible")
		if bool(agent.get("ambient_break",false)):
			agent["ambient_trips"]=int(agent.get("ambient_trips",0))+1
		agent["ambient_break"]=false
		schedule_idle(agent,randf_range(10.0,18.0))
	else:
		if agent["mode"]=="returning":
			agent["mode"]="error"
			set_activity(agent,"ERROR")
	_release_break_reservation(str(agent["id"]))
	start_next_requested_break()

func _schedule_after_break_failure(agent: Dictionary) -> void:
	_release_break_reservation(str(agent["id"]))
	schedule_idle(agent,randf_range(12.0,20.0))
	start_next_requested_break()

func _release_break_reservation(agent_id: String) -> void:
	if break_reservation_agent_id==agent_id:
		break_reservation_agent_id=""

func start_next_requested_break() -> void:
	if break_reservation_agent_id!="":
		return
	for agent in agents:
		var agent_id:=str(agent["id"])
		var kind:=str(requested_breaks.get(agent_id,""))
		if kind.is_empty() or not bool(agent.get("active",false)) or str(agent.get("mode",""))!="available":
			continue
		requested_breaks.erase(agent_id)
		begin_break(agent,kind,false)
		return

func shortest_route(start: String, goal: String) -> Array[String]:
	if start==goal: return [start]
	if not route_graph.has(start) or not route_graph.has(goal): return []
	var pending: Array[String]=[start]
	var previous: Dictionary={start:""}
	var costs: Dictionary={start:0.0}
	while not pending.is_empty():
		var current: String=""
		var lowest_cost:=INF
		for candidate in pending:
			var candidate_cost:=float(costs.get(candidate,INF))
			if candidate_cost<lowest_cost:
				lowest_cost=candidate_cost
				current=candidate
		pending.erase(current)
		if current==goal: break
		for neighbor_value in route_graph.get(current,[]):
			var neighbor: String=str(neighbor_value)
			var a: Vector3=route_points[current]
			var b: Vector3=route_points[neighbor]
			var edge_cost:=Vector2(a.x-b.x,a.z-b.z).length()
			if neighbor in ["north_west","west_mid","south_west"]:
				edge_cost+=5.0
			var proposed_cost:=lowest_cost+edge_cost
			if proposed_cost>=float(costs.get(neighbor,INF)): continue
			costs[neighbor]=proposed_cost
			previous[neighbor]=current
			if not pending.has(neighbor): pending.append(neighbor)
	if not previous.has(goal): return []
	var path: Array[String]=[goal]
	var parent:=str(previous.get(goal,""))
	while parent!="":
		path.push_front(parent)
		if parent==start: break
		parent=str(previous.get(parent,""))
	return path if path[0]==start else []

func nearest_route_node(position: Vector3) -> String:
	var best_node: String=""
	var best_distance:=INF
	for node_value in route_points.keys():
		var node_name:=str(node_value)
		if node_name in ["cafe_stop","lounge_left","lounge_stop"]:
			continue
		var point: Vector3=route_points[node_name]
		var distance:=Vector2(point.x-position.x,point.z-position.z).length()
		if distance<best_distance:
			best_distance=distance
			best_node=node_name
	return best_node

func walk_via_route(agent: Dictionary, destination_node: String, destination: Vector3, generation: int) -> bool:
	if not route_points.has(destination_node):
		return await walk_to_position(agent,destination,generation)
	var actor:=agent["actor"] as Node3D
	if actor.global_position.distance_to(destination)<0.28:
		agent["node"]=destination_node
		return true
	var start_node:=str(agent.get("node",""))
	if not route_points.has(start_node):
		start_node=nearest_route_node(actor.global_position)
		agent["node"]=start_node
	if start_node.is_empty():
		return false
	var start_point: Vector3=route_points[start_node]
	if actor.global_position.distance_to(start_point)>0.32:
		if not await walk_to_position(agent,start_point,generation):
			return false
	var path:=shortest_route(start_node,destination_node)
	if path.is_empty():
		push_error("No hay una ruta por pasillos desde %s hasta %s." % [start_node,destination_node])
		return false
	for index in range(1,path.size()):
		var next_node:=path[index]
		var segment_target: Vector3=route_points[next_node]
		var segment_ok: bool=await walk_to_position(agent,segment_target,generation)
		if not segment_ok:
			print("ROUTE_SEGMENT_BLOCKED · %s · %s→%s · pos=%s" % [str(agent["spec"].get("name","Agente")),str(agent.get("node","")),next_node,str(actor.global_position)])
			return false
		agent["node"]=next_node
	if actor.global_position.distance_to(destination)>0.28:
		if not await walk_to_position(agent,destination,generation):
			return false
	return true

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
	if generation!=int(agent["generation"]):
		return false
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
	var acquired: bool=await acquire_motion_slot(agent,generation)
	if not acquired:
		return false
	var actor: Node3D=agent["actor"]
	var nav: NavigationAgent3D=agent["navigation"]
	nav.avoidance_enabled=true
	var world_destination:=destination
	world_destination.y=actor.global_position.y
	nav.target_position=world_destination
	await get_tree().physics_frame
	if generation!=int(agent["generation"]):
		release_motion_slot(agent)
		return false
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
			release_motion_slot(agent)
			return false
		var next_position:=nav.get_next_path_position()
		var direction:=next_position-actor.global_position
		direction.y=0.0
		if direction.length()<0.03:
			nav.set_velocity(Vector3.ZERO)
			continue
		direction=direction.normalized()
		var requested_velocity:=direction*1.05
		nav.set_velocity(requested_velocity)
		var safe_velocity: Vector3=await nav.velocity_computed
		if generation!=int(agent["generation"]):
			release_motion_slot(agent)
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
		if not movement_segment_is_clear(before,nearest_walkable):
			nav.set_velocity(Vector3.ZERO)
			stuck_time+=physics_delta
			if stuck_time>1.5:
				release_motion_slot(agent)
				agent["mode"]="error"
				set_activity(agent,"ERROR")
				show_agent_notification(agent,"He detenido el paseo porque el paso está bloqueado.",true)
				return false
			continue
		if not position_clear_of_other_agents(agent,nearest_walkable,0.52):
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
				if horizontal.length()>0.01: agent["facing_direction"]=horizontal.normalized()
			previous_position=actor.global_position
		if stuck_time>2.5:
			nav.target_position=world_destination
			stuck_time=0.0
	if generation!=int(agent["generation"]):
		release_motion_slot(agent)
		return false
	if frame_count>=1800 or nav.is_target_reachable()==false:
		release_motion_slot(agent)
		agent["mode"]="error"
		set_activity(agent,"ERROR")
		show_agent_notification(agent,"No encuentro una ruta libre hasta su destino.",true)
		return false
	var remaining_distance:=Vector2(actor.global_position.x-world_destination.x,actor.global_position.z-world_destination.z).length()
	if remaining_distance>0.38:
		print("NAV_SEGMENT_SHORT · %s · target=%s · pos=%s · restante=%.2f · frames=%d" % [str(agent["spec"].get("name","Agente")),str(world_destination),str(actor.global_position),remaining_distance,frame_count])
		release_motion_slot(agent)
		agent["mode"]="error"
		set_activity(agent,"ERROR")
		show_agent_notification(agent,"La ruta no llega al punto de paso; he detenido el paseo.",true)
		return false
	release_motion_slot(agent)
	if callback.is_valid(): callback.call()
	return true

func acquire_motion_slot(agent: Dictionary, generation: int) -> bool:
	while motion_owner_id!="":
		await get_tree().physics_frame
		if generation!=int(agent["generation"]) or not bool(agent.get("active",false)):
			return false
	motion_owner_id=str(agent["id"])
	return true

func release_motion_slot(agent: Dictionary) -> void:
	var agent_id:=str(agent["id"])
	if motion_owner_id!=agent_id:
		return
	(agent["navigation"] as NavigationAgent3D).set_velocity(Vector3.ZERO)
	motion_owner_id=""

func position_clear_of_other_agents(agent: Dictionary, position: Vector3, minimum_distance: float) -> bool:
	for other in agents:
		if other==agent or not bool(other.get("active",false)):
			continue
		var other_position: Vector3=other["actor"].global_position
		if Vector2(position.x-other_position.x,position.z-other_position.z).length()<minimum_distance:
			return false
	return true

func movement_segment_is_clear(from_position: Vector3, to_position: Vector3) -> bool:
	var motion:=Vector2(to_position.x-from_position.x,to_position.z-from_position.z)
	if motion.length()<0.002: return true
	var side: Vector3=Vector3(-motion.y,0.0,motion.x).normalized()*0.23
	var space:=get_world_3d().direct_space_state
	for side_multiplier in [-1.0,0.0,1.0]:
		var lateral: Vector3=side*float(side_multiplier)
		var origin: Vector3=from_position+Vector3(0,0.72,0)+lateral
		var endpoint: Vector3=to_position+Vector3(0,0.72,0)+lateral
		var query:=PhysicsRayQueryParameters3D.create(origin,endpoint,2)
		var hit:=space.intersect_ray(query)
		if not hit.is_empty(): return false
	return true

func cancel_motion(agent: Dictionary) -> void:
	var timer: Timer=agent["timer"]
	timer.stop()
	var nav: NavigationAgent3D=agent.get("navigation")
	if nav!=null:
		nav.set_velocity(Vector3.ZERO)
		nav.avoidance_enabled=bool(agent.get("active",false))
	agent["generation"]=int(agent["generation"])+1
	var tween: Variant=agent["tween"]
	if tween is Tween and tween.is_running():
		tween.kill()


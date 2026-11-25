extends Node3D

const API_URL := "http://127.0.0.1:8765/api/status"
const AGENT_SPECS: Array[Dictionary] = [
	{"id":"bitcoin", "name":"Milo", "role":"BITCOIN", "skin":"c98461", "hair":"25252c", "shirt":"287b9d", "pants":"354253", "accent":"e4c95e", "glasses":true, "style":"short", "desk":Vector2(-4.25,-2.55), "row":"north", "start":"west_mid"},
	{"id":"altcoins", "name":"Mika", "role":"ALTCOINS", "skin":"f0c7a0", "hair":"ddbd75", "shirt":"548b64", "pants":"435c72", "accent":"d7e5cb", "glasses":false, "style":"long", "desk":Vector2(-1.95,-2.55), "row":"north", "start":"north_west"},
	{"id":"news", "name":"Nia", "role":"NOTICIAS", "skin":"a86d54", "hair":"30252d", "shirt":"b96560", "pants":"46394d", "accent":"e8d6b7", "glasses":true, "style":"bob", "desk":Vector2(0.35,-2.55), "row":"north", "start":"north_east"},
	{"id":"opportunities", "name":"Teo", "role":"OPORTUNIDADES", "skin":"e4b181", "hair":"a64f35", "shirt":"8972ac", "pants":"424459", "accent":"e1c65e", "glasses":false, "style":"curly", "desk":Vector2(-3.15,0.72), "row":"south", "start":"south_west"},
	{"id":"presenter", "name":"Luz", "role":"PRESENTADOR", "skin":"cc8b70", "hair":"53382c", "shirt":"d3a947", "pants":"394b55", "accent":"cde1dd", "glasses":false, "style":"headset", "desk":Vector2(-0.65,0.72), "row":"south", "start":"east_south"},
	{"id":"programmer", "name":"Ada", "role":"PROGRAMADOR", "skin":"dfaa8a", "hair":"332b42", "shirt":"3c9a9a", "pants":"354253", "accent":"72d7d3", "glasses":true, "style":"short", "desk":Vector2(1.15,0.72), "row":"south", "start":"lane_programmer"}
]

var http: HTTPRequest
var poll_timer: Timer
var status_label: Label
var selection_label: Label
var connection_label: Label
var service_status_label: Label
var current_task_label: Label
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
var result_output: TextEdit
var manual_button: Button
var action_request: HTTPRequest
var work_panel_control: Control
var camera: Camera3D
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

func _ready() -> void:
	randomize()
	build_scene()
	build_room_signs()
	setup_api()
	request_status()

func _process(delta: float) -> void:
	animation_time += delta
	for agent in agents:
		var moving: bool = ["walking", "to-desk", "break-travel", "returning"].has(agent["mode"])
		for i in range(agent["legs"].size()):
			var leg: MeshInstance3D = agent["legs"][i]
			leg.rotation.z = sin(animation_time * 8.0 + float(i) * PI) * 0.12 if moving else 0.0
		for i in range(agent["arms"].size()):
			var arm: MeshInstance3D = agent["arms"][i]
			if moving:
				arm.rotation.z = sin(animation_time * 8.0 + float(i + 1) * PI) * 0.10

func _input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]):
		return
	if work_panel_control != null and work_panel_control.get_global_rect().has_point(event.position):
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
			return str(collider.get_meta("agent_id"))
	# Respaldo por distancia en pantalla: los avatares siguen paseando mientras se hace clic.
	var nearest_id := ""
	var nearest_distance := 105.0
	for agent in agents:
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
	for candidate in AGENT_SPECS:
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
	return item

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
	box(self, "Tabique café", Vector3(1.0,2.3,0.14), Vector3(2.86,1.15,0.12), Color("222d39"))
	box(self, "Tabique descanso", Vector3(1.0,2.3,0.14), Vector3(5.55,1.15,0.12), Color("222d39"))
	build_routes()
	build_office_decor()
	build_lounge()
	build_cafe()
	for i in range(AGENT_SPECS.size()):
		var spec: Dictionary = AGENT_SPECS[i]
		var station: Dictionary = make_station(spec)
		var avatar: Dictionary = make_character(spec)
		var start_node: String = str(spec["start"])
		var actor: Node3D = avatar["root"]
		actor.position = route_points[start_node]
		add_child(actor)
		var timer := Timer.new()
		timer.one_shot = true
		add_child(timer)
		var agent: Dictionary = {
			"id":str(spec["id"]), "name":str(spec["name"]), "spec":spec,
			"actor":actor, "station":station, "legs":avatar["legs"], "shoes":avatar["shoes"],
			"arms":avatar["arms"], "tag":avatar["tag"], "cup":avatar["cup"], "ring":avatar["ring"],
			"node":start_node, "previous":"", "mode":"walking", "steps":0,
			"generation":0, "timer":timer, "tween":null
		}
		add_agent_picker(agent)
		timer.timeout.connect(_on_idle_timeout.bind(agent))
		agents.append(agent)
		agent["ring"].visible = agent["id"] == selected_agent_id
		set_activity(agent, "Paseando")
		schedule_idle(agent, 0.4 + float(i)*0.35)

	# Cafetería separada de descanso por una abertura central.
	camera = Camera3D.new()
	camera.name = "Cámara isométrica"
	camera.position = Vector3(12.0,11.8,14.0)
	camera.fov = 42
	camera.current = true
	add_child(camera)
	camera.look_at(Vector3(0,1.0,-0.2), Vector3.UP)
	get_viewport().physics_object_picking=true
	build_hud()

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
		"cafe_lane":Vector3(2.82,0,3.35), "cafe_stop":Vector3(4.55,0,3.42),
		"lounge_lane":Vector3(2.82,0,-1.0), "lounge_left":Vector3(3.12,0,-2.78),
		"lounge_right":Vector3(5.55,0,-1.0), "lounge_stop":Vector3(5.55,0,-2.78)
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
	for spec in AGENT_SPECS:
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
	var monitor_text := label_3d(root,"EN ESPERA",Vector3(0,1.62,-0.205),12,Color("d5f5ff"),false,true)
	box(root,"Teclado",Vector3(0.58,0.05,0.19),Vector3(0,1.10,0.12),Color("292e35"))
	box(root,"Taza",Vector3(0.14,0.15,0.14),Vector3(0.58,1.16,0.08),Color(str(spec["accent"])))
	label_3d(root,str(spec["role"]),Vector3(0,0.67,0.405),14,Color("f0d4aa"),true,true)
	var seat_position := Vector3(desk_position.x,0,desk_position.y+1.08)
	var chair := make_chair(self,seat_position,Color("3d5661"))
	var access_node := "lane_"+str(spec["id"])
	return {"root":root,"monitor":monitor,"screen":screen,"text":monitor_text,"chair":chair,
		"seat":Vector3(desk_position.x,0,desk_position.y+1.08),"access":access_node,"screen_home":Color("244c61")}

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
	for table_data in [[3.65,1.55],[5.1,1.45]]:
		var tx: float = table_data[0]
		var tz: float = table_data[1]
		box(self,"Mesa cafetería",Vector3(1.05,0.13,0.75),Vector3(tx,0.78,tz),Color("805036"))
		for xoff in [-0.38,0.38]:
			for zoff in [-0.25,0.25]:
				box(self,"Pata café",Vector3(0.07,0.75,0.07),Vector3(tx+xoff,0.38,tz+zoff),Color("332a2a"))
		box(self,"Taza sobre mesa",Vector3(0.14,0.16,0.14),Vector3(tx+0.23,0.92,tz-0.1),Color("e3cba3"))
	for x in [3.15,4.25,5.35]:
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
	var name_tag := label_3d(root,str(spec["name"]),Vector3(0,3.12,0),20,Color("f2cf78"),true,true)
	var tag := label_3d(root,"PASEANDO",Vector3(0,2.55,0),15,Color("c6d8df"),true,true)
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
	return {"root":root,"legs":legs,"shoes":shoes,"arms":arms,"name_tag":name_tag,"tag":tag,"cup":cup,"ring":ring}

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
	area.input_event.connect(_on_agent_input_event.bind(agent))

func _on_agent_input_event(_camera: Camera3D, event: InputEvent, _position: Vector3, _normal: Vector3, _shape_index: int, agent: Dictionary) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		set_selected_agent(str(agent["id"]))

func set_selected_agent(agent_id: String, sync_api: bool=true) -> void:
	var is_valid:=false
	for spec in AGENT_SPECS:
		if str(spec["id"])==agent_id:
			is_valid=true
			break
	if not is_valid:
		return
	selected_agent_id=agent_id
	for agent in agents:
		agent["ring"].visible=agent["id"]==selected_agent_id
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

func build_hud() -> void:
	var hud := CanvasLayer.new()
	hud.name = "HUD · API real"
	add_child(hud)
	var panel := PanelContainer.new()
	panel.position = Vector2(22,20)
	panel.custom_minimum_size = Vector2(270,58)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.045,0.055,0.075,0.98)
	style.border_color = Color("b97947")
	style.border_width_left = 4
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	style.content_margin_left=12
	style.content_margin_right=12
	style.content_margin_top=7
	style.content_margin_bottom=7
	panel.add_theme_stylebox_override("panel",style)
	hud.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",3)
	panel.add_child(stack)
	var title := Label.new()
	title.text="PIXEL AGENTS  ·  OFICINA LOCAL"
	title.add_theme_font_size_override("font_size",11)
	title.add_theme_color_override("font_color",Color("b5bfc2"))
	stack.add_child(title)
	connection_label=Label.new()
	connection_label.text="API LOCAL · CONECTANDO…"
	connection_label.add_theme_font_size_override("font_size",12)
	connection_label.add_theme_color_override("font_color",Color("f2cf78"))
	stack.add_child(connection_label)
	service_status_label=Label.new()
	service_status_label.text="Clic en un personaje para seleccionarlo"
	service_status_label.add_theme_font_size_override("font_size",10)
	service_status_label.add_theme_color_override("font_color",Color("8c9b9d"))
	stack.add_child(service_status_label)

	var work_panel := PanelContainer.new()
	work_panel.name = "Panel lateral · agente y tarea"
	work_panel.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	work_panel.offset_left = -390
	work_panel.offset_top = 20
	work_panel.offset_right = -20
	work_panel.offset_bottom = -20
	var work_style := StyleBoxFlat.new()
	work_style.bg_color = Color("101722")
	work_style.border_color = Color("b97947")
	work_style.border_width_left = 1
	work_style.border_width_top = 1
	work_style.border_width_right = 4
	work_style.border_width_bottom = 1
	work_style.content_margin_left = 12
	work_style.content_margin_right = 12
	work_style.content_margin_top = 10
	work_style.content_margin_bottom = 10
	work_panel.add_theme_stylebox_override("panel",work_style)
	hud.add_child(work_panel)
	work_panel_control=work_panel
	var scroll := ScrollContainer.new()
	scroll.name="Contenido desplazable"
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	work_panel.add_child(scroll)
	var work_stack := VBoxContainer.new()
	work_stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	work_stack.add_theme_constant_override("separation",6)
	scroll.add_child(work_stack)
	var work_title := Label.new()
	work_title.text = "AGENTE SELECCIONADO"
	work_title.add_theme_font_size_override("font_size",11)
	work_title.add_theme_color_override("font_color",Color("e7c879"))
	work_stack.add_child(work_title)
	selection_label=Label.new()
	selection_label.text="MILO · BITCOIN"
	selection_label.add_theme_font_size_override("font_size",20)
	selection_label.add_theme_color_override("font_color",Color("f0d4aa"))
	work_stack.add_child(selection_label)
	status_label=Label.new()
	status_label.text="ESTADO · PASEANDO"
	status_label.add_theme_font_size_override("font_size",12)
	status_label.add_theme_color_override("font_color",Color("8ddd91"))
	work_stack.add_child(status_label)
	current_task_label=Label.new()
	current_task_label.text="Sin tarea activa. Escribe una instrucción abajo para empezar."
	current_task_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	current_task_label.custom_minimum_size=Vector2(0,40)
	current_task_label.add_theme_font_size_override("font_size",11)
	current_task_label.add_theme_color_override("font_color",Color("b5bfc2"))
	work_stack.add_child(current_task_label)
	task_heading_label = Label.new()
	task_heading_label.text="NUEVA TAREA"
	task_heading_label.add_theme_font_size_override("font_size",11)
	task_heading_label.add_theme_color_override("font_color",Color("e7c879"))
	work_stack.add_child(task_heading_label)
	var code_file_heading:=Label.new()
	code_file_heading.text="ARCHIVO DEL PROYECTO"
	code_file_heading.add_theme_font_size_override("font_size",11)
	code_file_heading.add_theme_color_override("font_color",Color("e7c879"))
	work_stack.add_child(code_file_heading)
	code_file_picker=OptionButton.new()
	code_file_picker.name="Archivo para el programador"
	code_file_picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	work_stack.add_child(code_file_picker)
	code_file_status=Label.new()
	code_file_status.text="El programador solo propondrá cambios en el archivo elegido."
	code_file_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	code_file_status.add_theme_font_size_override("font_size",10)
	code_file_status.add_theme_color_override("font_color",Color("9db2c5"))
	work_stack.add_child(code_file_status)
	task_input = TextEdit.new()
	task_input.name = "Instrucción"
	task_input.placeholder_text = "Escribe una tarea para Milo…"
	task_input.custom_minimum_size = Vector2(0,82)
	task_input.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	work_stack.add_child(task_input)
	manual_button = Button.new()
	manual_button.text = "Asignar tarea a Milo"
	manual_button.pressed.connect(submit_selected_task)
	work_stack.add_child(manual_button)
	apply_code_button=Button.new()
	apply_code_button.text="Revisar y aplicar propuesta"
	apply_code_button.visible=false
	apply_code_button.pressed.connect(ask_apply_code_proposal)
	work_stack.add_child(apply_code_button)
	apply_code_confirmation=ConfirmationDialog.new()
	apply_code_confirmation.title="Aplicar cambio propuesto"
	apply_code_confirmation.confirmed.connect(apply_code_proposal)
	add_child(apply_code_confirmation)
	var divider:=HSeparator.new()
	work_stack.add_child(divider)
	var quick_title:=Label.new()
	quick_title.text="FLUJO RÁPIDO"
	quick_title.add_theme_font_size_override("font_size",11)
	quick_title.add_theme_color_override("font_color",Color("e7c879"))
	work_stack.add_child(quick_title)
	var research_info:=Label.new()
	research_info.text="Noticias + Presentador crean un guion a partir del feed Bitcoin Optech. No depende del agente seleccionado."
	research_info.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	research_info.add_theme_font_size_override("font_size",10)
	research_info.add_theme_color_override("font_color",Color("b5bfc2"))
	work_stack.add_child(research_info)
	research_focus_input=LineEdit.new()
	research_focus_input.placeholder_text="Enfoque del guion (opcional)"
	work_stack.add_child(research_focus_input)
	var research_button := Button.new()
	research_button.text = "Investigar y crear guion Bitcoin"
	research_button.pressed.connect(start_research)
	work_stack.add_child(research_button)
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
	hud.add_child(context_panel)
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
	get_viewport().size_changed.connect(update_hud_layout)
	update_hud_layout()
	update_selected_agent_card()

func update_hud_layout() -> void:
	if work_panel_control == null:
		return
	var viewport_size:=get_viewport().get_visible_rect().size
	var sidebar_width:=clampf(viewport_size.x*0.30,350.0,410.0)
	work_panel_control.offset_left=-sidebar_width-20.0
	work_panel_control.offset_right=-20.0
	if camera==null:
		return
	var scene_center_x: float=(viewport_size.x-sidebar_width-20.0)*0.5
	var shift_pixels: float=viewport_size.x*0.5-scene_center_x
	var view_distance: float=camera.global_position.distance_to(Vector3(0,1.0,-0.2))
	var pixels_per_unit: float=viewport_size.y/(2.0*tan(deg_to_rad(camera.fov*0.5))*view_distance)
	camera.h_offset=clampf(shift_pixels/maxf(pixels_per_unit,1.0),0.0,6.0)

func get_agent_spec(agent_id: String) -> Dictionary:
	for spec in AGENT_SPECS:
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
		"walking":"PASEANDO",
		"on-break":"EN DESCANSO",
		"break-travel":"YENDO A DESCANSAR",
		"returning":"VOLVIENDO AL PUESTO"
	}
	var selected_status: String=str(mode_names.get(selected_mode,"DISPONIBLE"))
	if selected_mode=="working" and current_agent_id==selected_agent_id:
		selected_status="TRABAJANDO"
	status_label.text="ESTADO · "+selected_status
	status_label.add_theme_color_override("font_color",Color("f2cf78") if selected_mode in ["working","to-desk"] else Color("8ddd91") if selected_mode=="walking" else Color("9bd3db"))
	var api_task:=str(latest_api_data.get("task",""))
	if current_agent_id==selected_agent_id and api_task!="" and api_task!="Esperando una tarea":
		var task_prefix: String="TAREA EN CURSO" if current_status=="working" else "ÚLTIMA TAREA"
		current_task_label.text=task_prefix+"\n"+api_task
	else:
		current_task_label.text="Sin tarea activa. Escribe una instrucción abajo para empezar."

func show_connection_error() -> void:
	connection_label.text="API LOCAL · DESCONECTADA"
	connection_label.add_theme_color_override("font_color",Color("ff8171"))
	service_status_label.text="Comprueba Python y Ollama"
	current_agent_id=""
	current_status="disconnected"
	phase_label.text="No se pudo iniciar el servicio local."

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

func apply_real_status(data: Dictionary) -> void:
	latest_api_data=data.duplicate(true)
	var phase := str(data.get("phase",""))
	var api_status := str(data.get("status","idle"))
	phase_label.text = phase if phase!="" else "Listo · Ollama local"
	service_status_label.text="Producción activa · "+agent_display_name(str(data.get("agent_id","bitcoin"))) if api_status=="working" else "Clic en un personaje para seleccionarlo"
	if api_status == "error":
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
	var state_changed: bool=agent_id!=current_agent_id or status!=current_status
	current_agent_id=agent_id
	current_status=status
	if state_changed:
		for agent in agents:
			var mine: bool = agent["id"] == agent_id
			if mine:
				update_station(agent,status)
				if status=="working":
					send_to_work(agent)
				elif status=="done" or status=="error":
					if agent["mode"]=="working" or agent["mode"]=="to-desk":
						leave_work(agent)
			else:
				update_station(agent,"idle")
				if agent["mode"]=="working" or agent["mode"]=="to-desk":
					leave_work(agent)
	update_selected_agent_card()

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

func post_action(path: String, payload: Dictionary) -> void:
	if action_request != null:
		phase_label.text = "Espera a que termine la solicitud actual."
		return
	action_request = HTTPRequest.new()
	action_request.name = "Solicitud de tarea"
	action_request.timeout = 300.0 if path=="/api/code/propose" else 20.0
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
	if action_request != null:
		action_request.queue_free()
		action_request = null
	request_status()

func update_station(agent: Dictionary, state: String) -> void:
	var station: Dictionary = agent["station"]
	var monitor: MeshInstance3D = station["monitor"]
	var screen: MeshInstance3D = station["screen"]
	var text: Label3D = station["text"]
	if state=="working":
		text.text="EN CURSO"
		monitor.material_override=material(Color("182431"),Color("5bd8f0"),2.4)
		screen.material_override=material(Color("244c61"),Color("51cbeb"),2.4)
	elif state=="done":
		text.text="LISTA"
		monitor.material_override=material(Color("182431"),Color("8de08b"),1.5)
		screen.material_override=material(Color("244c61"),Color("8de08b"),1.5)
	elif state=="error":
		text.text="ERROR"
		monitor.material_override=material(Color("311f28"),Color("ff725d"),1.4)
		screen.material_override=material(Color("422831"),Color("ff725d"),1.4)
	else:
		text.text="EN ESPERA"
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
	var access: String = str(agent["station"]["access"])
	var path: Array[String] = shortest_route(str(agent["node"]),access)
	walk_path_to(agent,path,agent["station"]["seat"],func():
		if agent["mode"]!="to-desk": return
		agent["node"]=access
		agent["mode"]="working"
		set_agent_pose(agent,true)
		set_activity(agent,"TRABAJANDO")
	)

func leave_work(agent: Dictionary) -> void:
	cancel_motion(agent)
	agent["cup"].visible=false
	set_agent_pose(agent,false)
	agent["mode"]="returning"
	set_activity(agent,"VOLVIENDO")
	var access: String = str(agent["station"]["access"])
	var target: Vector3 = route_points[access]
	var generation: int = int(agent["generation"])
	walk_to_position(agent,target,generation,func():
		agent["node"]=access
		agent["mode"]="walking"
		set_activity(agent,"PASEANDO")
		var break_kind:=str(requested_breaks.get(str(agent["id"]),""))
		requested_breaks.erase(str(agent["id"]))
		if break_kind!="":
			begin_break(agent,break_kind)
		else:
			schedule_idle(agent,0.7)
	)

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
	agent["tag"].text=activity.to_upper()
	var activity_upper:=activity.to_upper()
	if activity_upper.contains("TRABAJANDO"):
		agent["tag"].modulate=Color("8ddd91")
	elif activity_upper.contains("CAFÉ") or activity_upper.contains("DESCANS"):
		agent["tag"].modulate=Color("83d4e0")
	elif activity_upper.contains("PUESTO") or activity_upper.contains("VOLVIENDO"):
		agent["tag"].modulate=Color("f2cf78")
	else:
		agent["tag"].modulate=Color("c6d8df")

func schedule_idle(agent: Dictionary, delay: float) -> void:
	if agent["mode"]!="walking": return
	var timer: Timer=agent["timer"]
	timer.stop()
	timer.wait_time=delay
	timer.start()

func _on_idle_timeout(agent: Dictionary) -> void:
	if agent["mode"]=="on-break":
		end_break(agent)
	elif agent["mode"]=="walking":
		idle_move(agent)

func idle_move(agent: Dictionary) -> void:
	agent["steps"]=int(agent["steps"])+1
	if int(agent["steps"])>=4 and randf()<0.10:
		begin_break(agent,"cafe" if randf()<0.5 else "lounge")
		return
	var current: String=str(agent["node"])
	var neighbors: Array=route_graph.get(current,[])
	if neighbors.is_empty():
		schedule_idle(agent,1.5)
		return
	var choices: Array=[]
	for neighbor in neighbors:
		if str(neighbor)!=str(agent["previous"]):
			choices.append(neighbor)
	if choices.is_empty(): choices=neighbors
	var next_node: String=str(choices[randi_range(0,choices.size()-1)])
	var previous: String=current
	var path: Array[String]=[current,next_node]
	walk_path(agent,path,func():
		agent["previous"]=previous
		schedule_idle(agent,1.4+randf()*2.0)
	)

func begin_break(agent: Dictionary, kind: String) -> void:
	cancel_motion(agent)
	agent["mode"]="break-travel"
	set_activity(agent,"YENDO POR CAFÉ" if kind=="cafe" else "YENDO A DESCANSAR")
	var destination: String="cafe_stop" if kind=="cafe" else ("lounge_left" if randf()<0.5 else "lounge_stop")
	var path: Array[String]=shortest_route(str(agent["node"]),destination)
	walk_path(agent,path,func():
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
	var path: Array[String]=shortest_route(str(agent["node"]),"east_south")
	walk_path(agent,path,func():
		agent["node"]="east_south"
		agent["mode"]="walking"
		agent["steps"]=0
		set_activity(agent,"PASEANDO")
		schedule_idle(agent,0.5+randf())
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
	var actor: Node3D=agent["actor"]
	var direction: Vector3=destination-actor.position
	if Vector2(direction.x,direction.z).length()>0.04:
		actor.look_at(Vector3(destination.x,actor.position.y,destination.z),Vector3.UP)
	var tween: Tween=create_tween()
	var distance: float=actor.position.distance_to(destination)
	tween.tween_property(actor,"position",destination,clampf(distance/1.5,0.45,2.8)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	agent["tween"]=tween
	await tween.finished
	var still_valid: bool=generation==int(agent["generation"])
	if still_valid and callback.is_valid(): callback.call()
	return still_valid

func cancel_motion(agent: Dictionary) -> void:
	var timer: Timer=agent["timer"]
	timer.stop()
	agent["generation"]=int(agent["generation"])+1
	var tween: Variant=agent["tween"]
	if tween is Tween and tween.is_running():
		tween.kill()


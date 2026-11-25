extends SceneTree

const MAIN_SCENE: PackedScene = preload("res://Main.tscn")

func _initialize() -> void:
	call_deferred("run_navigation_smoke_test")

func run_navigation_smoke_test() -> void:
	var app: Node = MAIN_SCENE.instantiate()
	root.add_child(app)
	var poll_timer := app.get("poll_timer") as Timer
	if poll_timer != null:
		poll_timer.stop()
	var status_request := app.get("http") as HTTPRequest
	if status_request != null:
		status_request.cancel_request()
	var nav_ready:=false
	for _frame in range(600):
		await process_frame
		if app.get("navigation_ready")==true:
			nav_ready=true
			break
	if not nav_ready:
		fail("El navmesh real no terminó de generarse.")
		return
	for agent in app.get("agents"):
		agent["active"] = true
	var region:=app.get("navigation_region") as NavigationRegion3D
	var map:=region.get_navigation_map()
	var active_count:=0
	for agent in app.get("agents"):
		if not bool(agent.get("active",false)):
			continue
		active_count+=1
		var origin: Vector3=agent["actor"].global_position
		for destination_name in ["cafe_stop","lounge_left","lounge_stop"]:
			var destination: Vector3=app.get("route_points")[destination_name]
			var path: PackedVector3Array=NavigationServer3D.map_get_path(map,origin,destination,1)
			if path.size()<2 or path[-1].distance_to(destination)>0.45:
				fail("%s no encuentra una ruta física hasta %s." % [str(agent["spec"].get("name","agente")),destination_name])
				return
			var reverse_path: PackedVector3Array=NavigationServer3D.map_get_path(map,destination,origin,1)
			if reverse_path.size()<2 or reverse_path[-1].distance_to(origin)>0.45:
				fail("No hay ruta de vuelta desde %s hasta %s." % [destination_name,str(agent["spec"].get("name","agente"))])
				return
	var traveler: Dictionary={}
	for candidate in app.get("agents"):
		if bool(candidate.get("active",false)):
			traveler=candidate
			break
	if traveler.is_empty():
		fail("No hay ningún agente activo para probar el movimiento.")
		return
	var cafe: Vector3=app.get("route_points")["cafe_stop"]
	var went: bool=await app.call("walk_to_position",traveler,cafe,int(traveler["generation"]))
	if not went or traveler["actor"].global_position.distance_to(cafe)>0.5:
		fail("El agente no completó su desplazamiento físico a la cafetería.")
		return
	var seat: Vector3=traveler["station"]["seat"]
	var returned: bool=await app.call("walk_to_position",traveler,seat,int(traveler["generation"]))
	if not returned or traveler["actor"].global_position.distance_to(seat)>0.5:
		fail("El agente no encontró una ruta de vuelta a su puesto.")
		return
	print("NAVIGATION_SMOKE_OK · agentes activos=%d · rutas de ida/vuelta a dos zonas · movimiento NavigationAgent3D" % active_count)
	app.queue_free()
	await process_frame
	quit(0)

func fail(message: String) -> void:
	push_error(message)
	quit(1)

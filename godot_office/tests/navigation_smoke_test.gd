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
	var welcome_finished:=false
	for _frame in range(3600):
		await process_frame
		if app.get("welcome_complete")==true:
			welcome_finished=true
			break
	if not welcome_finished:
		var stages: PackedStringArray=[]
		for agent in app.get("agents"):
			if bool(agent.get("active",false)):
				stages.append("%s: %s en %s (nodo %s)" % [str(agent["spec"].get("name","Agente")),str(agent.get("mode","")),str(agent["actor"].global_position),str(agent.get("node",""))])
		fail("La bienvenida no terminó de dispersar al equipo: %s" % " · ".join(stages))
		return
	for agent in app.get("agents"):
		(agent["timer"] as Timer).stop()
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
	var travelers: Array[Dictionary]=[]
	for candidate in app.get("agents"):
		if bool(candidate.get("active",false)):
			travelers.append(candidate)
	if travelers.size()!=3:
		fail("No hay ningún agente activo para probar el movimiento.")
		return
	var destinations: Array[String]=["cafe_stop","lounge_left","lounge_stop"]
	for index in range(travelers.size()):
		var traveler:=travelers[index]
		var destination_name:=destinations[index]
		var destination: Vector3=app.get("route_points")[destination_name]
		traveler["mode"]="break-travel"
		var went: bool=await app.call("walk_via_route",traveler,destination_name,destination,int(traveler["generation"]))
		if not went or traveler["actor"].global_position.distance_to(destination)>0.35:
			fail("%s no completó el recorrido protegido hasta %s; quedó en %s." % [str(traveler["spec"].get("name","Agente")),destination_name,str(traveler["actor"].global_position)])
			return
		var home_node:=str(traveler["station"]["standby_node"])
		var home: Vector3=traveler["station"]["standby"]
		traveler["mode"]="returning"
		var returned: bool=await app.call("walk_via_route",traveler,home_node,home,int(traveler["generation"]))
		if not returned or traveler["actor"].global_position.distance_to(home)>0.35:
			fail("%s no regresó a su punto de espera junto al puesto." % str(traveler["spec"].get("name","Agente")))
			return
		if traveler["actor"].global_position.distance_to(traveler["station"]["seat"])<0.65:
			fail("%s terminó solapado con la silla de trabajo." % str(traveler["spec"].get("name","Agente")))
			return
		traveler["mode"]="available"
		if not app.call("position_clear_of_other_agents",traveler,traveler["actor"].global_position,0.52):
			fail("%s terminó demasiado cerca de otro agente." % str(traveler["spec"].get("name","Agente")))
			return
	var work_agent:=travelers[0]
	work_agent["mode"]="available"
	await app.call("send_to_work",work_agent)
	if str(work_agent.get("mode",""))!="working" or not bool(work_agent.get("seated",false)):
		fail("El agente no llegó a sentarse correctamente al iniciar el trabajo.")
		return
	await app.call("leave_work",work_agent,false)
	var standby: Vector3=work_agent["station"]["standby"]
	if str(work_agent.get("mode",""))!="available" or work_agent["actor"].global_position.distance_to(standby)>0.35:
		fail("Al terminar el trabajo, el agente no se apartó de la silla.")
		return
	if work_agent["actor"].global_position.distance_to(work_agent["station"]["seat"])<0.65:
		fail("Al terminar el trabajo, el agente quedó solapado con la silla.")
		return
	print("NAVIGATION_SMOKE_OK · tres agentes · cafetería y descanso · rutas protegidas de ida y vuelta")
	app.queue_free()
	await process_frame
	quit(0)

func fail(message: String) -> void:
	push_error(message)
	quit(1)

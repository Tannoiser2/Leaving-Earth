class_name Vista3D
extends SubViewportContainer
## Il tavolo in 3D: le carte luogo appoggiate sul legno e le pedine dei veicoli (piccoli razzi colorati,
## fermi sul tavolo con il loro orientamento). Si gira, si inclina e si avvicina con mouse e dita.

signal luogo_cliccato(l: String)
signal veicolo_cliccato(id: int)

var R: Regole
var vp: SubViewport
var radice: Node3D
var cam: Camera3D
var carte := {}       # luogo -> MeshInstance3D
var pedine := {}      # id veicolo -> Node3D
var tocco := ToccoMappa.new()
var bersaglio := Vector3(3.4, 0, 2.8)
var dist := 9.0
var yaw := 0.0
var pitch := deg_to_rad(58.0)
var trascina := false
var ruota_mouse := false
var mosso := false
var ultimo := Vector2.ZERO
var _tex := {}
var _sporco := true
var _anim := {}       # id -> {da: Vector3, a: Vector3, t: 0..1}

func _ready() -> void:
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	vp = SubViewport.new()
	vp.msaa_3d = Viewport.MSAA_4X
	vp.handle_input_locally = false
	add_child(vp)
	radice = Node3D.new()
	vp.add_child(radice)
	var amb := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.05, 0.06)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.6, 0.58)
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	amb.environment = env
	radice.add_child(amb)
	var luce := DirectionalLight3D.new()
	luce.rotation_degrees = Vector3(-58, 30, 0)
	luce.light_energy = 0.45
	luce.shadow_enabled = true
	luce.shadow_bias = 0.08
	radice.add_child(luce)
	cam = Camera3D.new()
	cam.fov = 45
	radice.add_child(cam)
	# tavolo
	var tavolo := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(14, 11)
	tavolo.mesh = pm
	var mt := StandardMaterial3D.new()
	mt.albedo_texture = load("res://assets/img/tavolo.webp")
	mt.albedo_color = Color(0.7, 0.65, 0.6)
	mt.roughness = 1.0
	mt.uv1_scale = Vector3(1.5, 1.5, 1)
	tavolo.material_override = mt
	tavolo.position = Vector3(3.4, -0.01, 2.8)
	_tavolo = tavolo
	radice.add_child(tavolo)
	_aggiorna_camera()

var _tavolo: MeshInstance3D

func inquadra() -> void:
	var d := Carte.dim()
	bersaglio = Vector3(d.x / 2.0, 0, d.y / 2.0 + 0.1)
	dist = 9.5 * maxf(1.0, maxf(d.x, d.y * 1.2) / 6.75 * 0.85)
	if _tavolo:
		(_tavolo.mesh as PlaneMesh).size = Vector2(d.x + 7.0, d.y + 5.5)
		_tavolo.position = Vector3(d.x / 2.0, -0.01, d.y / 2.0)
	yaw = 0.0
	pitch = deg_to_rad(58.0)
	_aggiorna_camera()
	ridisegna()

func ridisegna() -> void:
	_sporco = true

func _tx(p: String) -> Texture2D:
	if not _tex.has(p):
		_tex[p] = load(p) if ResourceLoader.exists(p) else null
	return _tex[p]

func _aggiorna_camera() -> void:
	pitch = clampf(pitch, deg_to_rad(18), deg_to_rad(88))
	dist = clampf(dist, 2.5, 20.0)
	var dir := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	cam.position = bersaglio + dir * dist
	cam.look_at(bersaglio, Vector3.UP)

func pos_luogo(l: String) -> Vector3:
	var p: Vector2 = Carte.pos().get(l, Vector2.ZERO)
	return Vector3(p.x + 0.48, 0, p.y + 0.48)

func _process(d: float) -> void:
	if not visible:
		return
	if _sporco and R != null:
		_sporco = false
		_ricostruisci()
	for id in _anim.keys():
		var a: Dictionary = _anim[id]
		a.t = minf(1.0, float(a.t) + d * 1.2)
		if pedine.has(id) and is_instance_valid(pedine[id]):
			var t: float = a.t
			var p: Vector3 = a.da.lerp(a.a, t)
			p.y += sin(t * PI) * 0.8
			pedine[id].position = p
		if float(a.t) >= 1.0:
			_anim.erase(id)

func anima_manovra(id: int, da: String, a: String) -> void:
	if not Carte.pos().has(da) or not Carte.pos().has(a):
		return
	_anim[id] = {"da": pos_luogo(da), "a": pos_luogo(a), "t": 0.0}

func _ricostruisci() -> void:
	# carte (quelle di un'altra configurazione di espansioni si nascondono)
	for l in carte:
		carte[l].visible = Carte.pos().has(l)
	for l in Carte.pos():
		var mi: MeshInstance3D = carte.get(l)
		if mi == null:
			mi = MeshInstance3D.new()
			# una superficie piana: tutta l'immagine sulla faccia superiore (il BoxMesh la divide in sei)
			var pm := PlaneMesh.new()
			pm.size = Vector2(0.96, 0.96)
			mi.mesh = pm
			radice.add_child(mi)
			carte[l] = mi
			mi.position = pos_luogo(l) + Vector3(0, 0.012, 0)
			var sotto := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.97, 0.012, 0.97)
			sotto.mesh = bm
			var ms := StandardMaterial3D.new()
			ms.albedo_color = Color(0.12, 0.1, 0.08)
			sotto.material_override = ms
			sotto.position = Vector3(0, -0.009, 0)
			mi.add_child(sotto)
		mi.position = pos_luogo(l) + Vector3(0, 0.012, 0)
		mi.rotation.y = -deg_to_rad(Carte.rot(l))
		var mt := StandardMaterial3D.new()
		mt.albedo_texture = _tx(Carte.luogo(R, l))
		mt.roughness = 0.95
		mt.albedo_color = Color(0.85, 0.85, 0.85)
		mi.material_override = mt
	# pedine
	var vivi := {}
	var per_luogo := {}
	for v in R.S.veicoli:
		if not Carte.pos().has(v.luogo):
			continue
		if not per_luogo.has(v.luogo):
			per_luogo[v.luogo] = []
		per_luogo[v.luogo].append(v)
	for l in per_luogo:
		var lista: Array = per_luogo[l]
		for i in lista.size():
			var v: Dictionary = lista[i]
			var id := int(v.id)
			vivi[id] = true
			var n: Node3D = pedine.get(id)
			if n == null or not is_instance_valid(n):
				n = _pedina(Carte.colore(R.S.giocatori[int(v.g)].agenzia))
				radice.add_child(n)
				pedine[id] = n
			var base := pos_luogo(l) + Vector3(-0.3 + (i % 4) * 0.2, 0.012, 0.28 - (i / 4) * 0.24)
			if not _anim.has(id):
				n.position = base
			else:
				_anim[id].a = base
	for id in pedine.keys():
		if not vivi.has(id):
			if is_instance_valid(pedine[id]):
				pedine[id].queue_free()
			pedine.erase(id)

func _pedina(col: Color) -> Node3D:
	var n := Node3D.new()
	n.scale = Vector3(1.7, 1.7, 1.7)
	var mt := StandardMaterial3D.new()
	mt.albedo_color = col
	mt.roughness = 0.6
	var corpo := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 0.045
	cy.bottom_radius = 0.05
	cy.height = 0.22
	corpo.mesh = cy
	corpo.material_override = mt
	corpo.position = Vector3(0, 0.14, 0)
	n.add_child(corpo)
	var punta := MeshInstance3D.new()
	var co := CylinderMesh.new()
	co.top_radius = 0.0
	co.bottom_radius = 0.045
	co.height = 0.1
	punta.mesh = co
	var mb := StandardMaterial3D.new()
	mb.albedo_color = Color(0.9, 0.9, 0.88)
	mb.roughness = 0.7
	punta.material_override = mb
	punta.position = Vector3(0, 0.3, 0)
	n.add_child(punta)
	for k in 3:
		var al := MeshInstance3D.new()
		var bx := BoxMesh.new()
		bx.size = Vector3(0.012, 0.07, 0.07)
		al.mesh = bx
		al.material_override = mt
		var ang := k * TAU / 3.0
		al.position = Vector3(cos(ang) * 0.06, 0.06, sin(ang) * 0.06)
		al.rotation = Vector3(0, -ang, 0)
		n.add_child(al)
	return n

# ------------------------------------------------------------------ input
func _punto_tavolo(p: Vector2) -> Vector3:
	var o := cam.project_ray_origin(p)
	var d := cam.project_ray_normal(p)
	if absf(d.y) < 0.0001:
		return Vector3.INF
	var t := -o.y / d.y
	return o + d * t

func _clic(p: Vector2) -> void:
	var w := _punto_tavolo(p)
	if w == Vector3.INF:
		return
	var vicino := -1
	var best := 0.2
	for id in pedine:
		if not is_instance_valid(pedine[id]):
			continue
		var q: Vector3 = pedine[id].position
		var dd := Vector2(q.x - w.x, q.z - w.z).length()
		if dd < best:
			best = dd
			vicino = id
	if vicino >= 0:
		veicolo_cliccato.emit(vicino)
		return
	for l in Carte.pos():
		var c := pos_luogo(l)
		if absf(w.x - c.x) < 0.48 and absf(w.z - c.z) < 0.48:
			luogo_cliccato.emit(l)
			return

func _sposta_schermo(dpx: Vector2) -> void:
	var k := dist * 0.0016
	var destra := Vector3(cos(yaw), 0, -sin(yaw))
	var avanti := Vector3(-sin(yaw), 0, -cos(yaw))
	bersaglio -= destra * dpx.x * k
	bersaglio -= avanti * dpx.y * k * -1.0
	bersaglio.x = clampf(bersaglio.x, -2, Carte.dim().x + 2)
	bersaglio.z = clampf(bersaglio.z, -2, Carte.dim().y + 2)

func _gui_input(e: InputEvent) -> void:
	var g := tocco.evento(e)
	if not g.is_empty():
		if g.dita >= 2:
			if g.zoom != 1.0:
				dist /= g.zoom
			if g.ruota != 0.0:
				# le dita girano in senso orario: il tavolo gira con loro
				yaw -= g.ruota
			if g.inclina != 0.0:
				pitch += g.inclina * 0.006
		elif g.sposta != Vector2.ZERO:
			_sposta_schermo(g.sposta)
		if g.clic:
			_clic(g.centro)
		_aggiorna_camera()
		accept_event()
		return
	if ToccoMappa.mouse_finto(e):
		return
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP and e.pressed:
			dist *= 0.9
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN and e.pressed:
			dist /= 0.9
		elif e.button_index == MOUSE_BUTTON_LEFT:
			trascina = e.pressed
			if e.pressed:
				mosso = false
				ultimo = e.position
			elif not mosso:
				_clic(e.position)
		elif e.button_index == MOUSE_BUTTON_RIGHT or e.button_index == MOUSE_BUTTON_MIDDLE:
			ruota_mouse = e.pressed
		_aggiorna_camera()
		accept_event()
	elif e is InputEventMouseMotion:
		if ruota_mouse:
			yaw -= e.relative.x * 0.008
			pitch += e.relative.y * 0.006
			_aggiorna_camera()
		elif trascina:
			if e.position.distance_to(ultimo) > 4.0:
				mosso = true
			if mosso:
				if e.shift_pressed:
					yaw -= e.relative.x * 0.008
					pitch += e.relative.y * 0.006
				else:
					_sposta_schermo(e.relative)
				_aggiorna_camera()
		accept_event()
	elif e is InputEventMagnifyGesture:
		dist /= e.factor
		_aggiorna_camera()
	elif e is InputEventPanGesture:
		_sposta_schermo(-e.delta * 8.0)
		_aggiorna_camera()

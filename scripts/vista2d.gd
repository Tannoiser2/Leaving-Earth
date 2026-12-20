class_name Vista2D
extends Control
## Il tavolo visto dall'alto: le carte luogo nella disposizione del regolamento, le rotte fra i luoghi
## e le pedine dei veicoli. Spostamento, zoom e rotazione con mouse, rotella e dita (iPad).

signal luogo_cliccato(l: String)
signal veicolo_cliccato(id: int)

const U := 300.0          # pixel del mondo per unità carta
const LATO := 288.0       # lato della carta disegnata

var R: Regole
var font: Font
var font_b: Font
var mondo: Control
var tocco := ToccoMappa.new()
var sel_veicolo := -1
var sel_luogo := ""
var evidenziati := {}     # luogo -> colore (destinazioni possibili)
var trascina := false
var mosso := false
var ultimo := Vector2.ZERO
var _tex := {}

class Mondo extends Control:
	var vista
	func _draw() -> void:
		vista._disegna(self)

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	mondo = Mondo.new()
	mondo.vista = self
	mondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mondo.size = Carte.dim() * U
	add_child(mondo)
	resized.connect(func(): if mondo.scale.x < 0.02 or not _inquadrato: inquadra())

var _inquadrato := false

func inquadra() -> void:
	if size.x < 20 or size.y < 20:
		return
	mondo.size = Carte.dim() * U
	var dim := Carte.dim() * U + Vector2(60, 60)
	var sc: float = minf(size.x / dim.x, size.y / dim.y)
	mondo.rotation = 0.0
	mondo.pivot_offset = Vector2.ZERO
	mondo.scale = Vector2(sc, sc)
	mondo.position = (size - Carte.dim() * U * sc) / 2.0
	_inquadrato = true
	ridisegna()

func ridisegna() -> void:
	if mondo:
		mondo.queue_redraw()

func _tx(p: String) -> Texture2D:
	if not _tex.has(p):
		_tex[p] = load(p) if ResourceLoader.exists(p) else null
	return _tex[p]

func centro(l: String) -> Vector2:
	return Carte.pos().get(l, Vector2.ZERO) * U + Vector2(LATO, LATO) / 2.0

# ------------------------------------------------------------------ disegno
func _disegna(c: Control) -> void:
	if R == null:
		return
	# rotte: una linea per coppia di luoghi collegati
	var fatte := {}
	for l in Carte.pos():
		for m in Dati.manovre_di(l):
			if not Carte.pos().has(m.a):
				continue
			var k := "%s|%s" % ([l, m.a] if l < m.a else [m.a, l])
			if fatte.has(k):
				continue
			fatte[k] = true
			var a := centro(l)
			var b := centro(m.a)
			var col := Color(0.75, 0.82, 0.95, 0.35)
			var spess := 5.0
			if evidenziati.has(m.a) and l == sel_luogo:
				col = evidenziati[m.a]
				spess = 10.0
			elif evidenziati.has(l) and m.a == sel_luogo:
				col = evidenziati[l]
				spess = 10.0
			c.draw_line(a, b, col, spess, true)
	# carte
	for l in Carte.pos():
		var p: Vector2 = Carte.pos()[l] * U
		var r := Rect2(p, Vector2(LATO, LATO))
		c.draw_rect(r.grow(6), Color(0, 0, 0, 0.45), true)
		var t := _tx(Carte.luogo(R, l))
		if t:
			# la carta ruotata attorno al suo centro, come sul tavolo del regolamento
			var cc := p + Vector2(LATO, LATO) / 2.0
			c.draw_set_transform(cc, deg_to_rad(Carte.rot(l)), Vector2.ONE)
			c.draw_texture_rect(t, Rect2(-Vector2(LATO, LATO) / 2.0, Vector2(LATO, LATO)), false)
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# Stations: caratteristiche scoperte, in piccolo sotto la carta del luogo
		if R.st() and R.S.caratt.has(l):
			var pres: Array = R.S.caratt[l].presenti
			for i in pres.size():
				var tf := _tx(Carte.caratteristica(l, int(pres[i])))
				if tf:
					var rr := Rect2(p + Vector2(8 + i * 70, LATO - 96), Vector2(64, 90))
					c.draw_rect(rr.grow(3), Color(0, 0, 0, 0.6), true)
					c.draw_texture_rect(tf, rr, false)
		if evidenziati.has(l):
			c.draw_rect(r.grow(5), evidenziati[l], false, 9.0)
		if l == sel_luogo:
			c.draw_rect(r.grow(10), Color(1, 0.85, 0.35), false, 6.0)
	# veicoli
	var per_luogo := {}
	for v in R.S.veicoli:
		if not Carte.pos().has(v.luogo):
			continue
		if not per_luogo.has(v.luogo):
			per_luogo[v.luogo] = []
		per_luogo[v.luogo].append(v)
	for l in per_luogo:
		var lista: Array = per_luogo[l]
		var p: Vector2 = Carte.pos()[l] * U
		var n := lista.size()
		var passo: float = minf(70.0, (LATO - 40.0) / maxf(1.0, n - 1)) if n > 1 else 0.0
		for i in n:
			var v: Dictionary = lista[i]
			var x := p.x + 44.0 + i * passo
			var y := p.y + LATO - 70.0
			_pedina(c, Vector2(x, y), v)

func _pedina(c: Control, pos: Vector2, v: Dictionary) -> void:
	var ag: String = R.S.giocatori[int(v.g)].agenzia
	var col := Carte.colore(ag)
	var s := 1.0
	var sel := int(v.id) == sel_veicolo
	if sel:
		c.draw_circle(pos, 46.0, Color(1, 0.85, 0.3, 0.55))
	# razzo stilizzato: corpo, punta, alette
	var corpo := PackedVector2Array([pos + Vector2(-12, 30) * s, pos + Vector2(-12, -18) * s, pos + Vector2(0, -40) * s, pos + Vector2(12, -18) * s, pos + Vector2(12, 30) * s])
	var ali := PackedVector2Array([pos + Vector2(-12, 8) * s, pos + Vector2(-26, 34) * s, pos + Vector2(26, 34) * s, pos + Vector2(12, 8) * s])
	c.draw_colored_polygon(ali, col.darkened(0.35))
	c.draw_colored_polygon(corpo, col)
	var bordo := corpo.duplicate()
	bordo.append(corpo[0])
	c.draw_polyline(bordo, Color(1, 1, 1, 0.9) if not sel else Color(1, 0.9, 0.4), 3.0, true)
	c.draw_circle(pos + Vector2(0, -10) * s, 5.0, Color(0.9, 0.95, 1.0))
	# astronauti a bordo: puntini
	var na := R.astronauti(v).size()
	for k in na:
		c.draw_circle(pos + Vector2(-14 + k * 9, 44), 4.0, Color(1, 1, 1))
	# clessidre: barrette arancioni
	for k in int(v.tempo):
		var q := pos + Vector2(20, -34 + k * 14)
		c.draw_rect(Rect2(q, Vector2(16, 9)), Color(1, 0.65, 0.2), true)
	if font_b:
		var t := str(R.massa(v))
		c.draw_string(font_b, pos + Vector2(-30, 62), t, HORIZONTAL_ALIGNMENT_CENTER, 60, 22, Color(1, 1, 1))

# ------------------------------------------------------------------ input
func _a_mondo(p: Vector2) -> Vector2:
	return mondo.get_transform().affine_inverse() * p

func _clic(p: Vector2) -> void:
	var w := _a_mondo(p)
	# prima i veicoli
	for v in R.S.veicoli:
		if not Carte.pos().has(v.luogo):
			continue
		var lista: Array = R.S.veicoli.filter(func(x): return x.luogo == v.luogo)
		var i := lista.find(v)
		var n := lista.size()
		var passo: float = minf(70.0, (LATO - 40.0) / maxf(1.0, n - 1)) if n > 1 else 0.0
		var pos: Vector2 = Carte.pos()[v.luogo] * U + Vector2(44.0 + i * passo, LATO - 70.0)
		if w.distance_to(pos) < 36.0:
			veicolo_cliccato.emit(int(v.id))
			return
	for l in Carte.pos():
		var r := Rect2(Carte.pos()[l] * U, Vector2(LATO, LATO))
		if r.has_point(w):
			luogo_cliccato.emit(l)
			return

func _zoom(f: float, centro_s: Vector2) -> void:
	var prima := _a_mondo(centro_s)
	var sc: float = clampf(mondo.scale.x * f, 0.08, 3.0)
	mondo.scale = Vector2(sc, sc)
	var dopo := mondo.get_transform() * prima
	mondo.position += centro_s - dopo

func _ruota(ang: float, centro_s: Vector2) -> void:
	var prima := _a_mondo(centro_s)
	mondo.rotation += ang
	var dopo := mondo.get_transform() * prima
	mondo.position += centro_s - dopo

func _gui_input(e: InputEvent) -> void:
	var g := tocco.evento(e)
	if not g.is_empty():
		if g.sposta != Vector2.ZERO:
			mondo.position += g.sposta
		if g.zoom != 1.0:
			_zoom(g.zoom, g.centro)
		if g.ruota != 0.0:
			_ruota(g.ruota, g.centro)
		if g.clic:
			_clic(g.centro)
		accept_event()
		return
	if ToccoMappa.mouse_finto(e):
		return
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP and e.pressed:
			_zoom(1.12, e.position)
			accept_event()
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN and e.pressed:
			_zoom(1.0 / 1.12, e.position)
			accept_event()
		elif e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed:
				trascina = true
				mosso = false
				ultimo = e.position
			else:
				if trascina and not mosso:
					_clic(e.position)
				trascina = false
			accept_event()
	elif e is InputEventMouseMotion and trascina:
		if e.position.distance_to(ultimo) > 4.0 or mosso:
			mosso = true
			mondo.position += e.relative
		accept_event()
	elif e is InputEventMagnifyGesture:
		_zoom(e.factor, e.position)
	elif e is InputEventPanGesture:
		mondo.position -= e.delta * 8.0

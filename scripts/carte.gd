class_name Carte
extends RefCounted
## Percorsi delle immagini delle carte (grafica originale, testi tradotti in italiano dove possibile)
## e posizioni dei luoghi sul tavolo.

const BASE := "res://assets/img/"

## disposizione del regolamento (Outer Planets + Stations), in caselle: colonna, riga e rotazione della carta
## (gradi in senso orario, come sul tavolo vero: ogni carta guarda verso i luoghi a cui porta)
const GRIGLIA := {
	"nettuno": [0.5, 0, 90], "sorvolo_nettuno": [1.5, 0, 90], "sorvolo_urano": [2.5, 0, 270], "urano": [3.5, 0, 270], "saturno": [5, 0.1, 270],
	"giove": [0, 1, 90], "europa": [1, 1, 180], "callisto": [2, 1, 180], "orbita_saturno": [4, 1, 270], "encelado": [5, 1, 270],
	"io": [0, 2, 90], "orbita_ganimede": [1, 2, 90], "orbita_giove": [2, 2, 90], "sorvolo_saturno": [3, 2, 270], "orbita_titano": [4, 2, 270], "titano": [5, 2, 270],
	"ganimede": [1, 3, 90], "sorvolo_giove": [2, 3, 90], "esterno": [3, 3, 0],
	"phobos": [1, 4, 90], "sorvolo_marte": [2, 4, 90], "cerere": [3, 4, 0], "orbita_venere": [4, 4, 270], "venere": [5, 4, 270],
	"marte": [1, 5, 90], "orbita_marte": [2, 5, 90], "interno": [3, 5, 0], "sorvolo_venere": [4, 5, 270],
	"ciclatore_marte": [2, 6, 90], "orbita_terrestre": [3, 6, 0], "orbita_lunare": [4, 6, 270], "luna": [5, 6, 270],
	"ciclatore_terra": [2, 7, 0], "suborbitale": [3, 7, 0], "sorvolo_lunare": [4, 7, 270],
	"radiazione": [1.75, 8, 0], "terra": [3, 8, 0], "sorvolo_mercurio": [4.2, 8, 0], "orbita_mercurio": [5.2, 8, 0],
	"mercurio": [5.2, 9, 0],
}
const PASSO := 1.1
## luoghi del sistema solare esterno (solo con Outer Planets)
const ESTERNI := ["nettuno", "sorvolo_nettuno", "sorvolo_urano", "urano", "saturno", "giove", "europa", "callisto", "orbita_saturno",
	"encelado", "io", "orbita_ganimede", "orbita_giove", "sorvolo_saturno", "orbita_titano", "titano", "ganimede", "sorvolo_giove", "esterno"]

static var _pos_cache := {}
static var _rot_cache := {}
static var _dim_cache := Vector2.ONE
static var _pos_chiave := "-"

static func _calcola() -> void:
	var k := ",".join(Dati.attive)
	if k == _pos_chiave:
		return
	_pos_chiave = k
	_pos_cache = {}
	_rot_cache = {}
	var op := Dati.attiva("op")
	var st := Dati.attiva("st")
	# senza Outer Planets resta la parte interna della disposizione, spostata in alto a sinistra
	var dx := 0.0 if op else 1.0
	var dy := 0.0 if op else 4.0
	var mx := 0.0
	var my := 0.0
	for l in GRIGLIA:
		if l in ESTERNI and not op:
			continue
		if l.begins_with("ciclatore") and not st:
			continue
		var g: Array = GRIGLIA[l]
		var p := Vector2((float(g[0]) - dx) * PASSO, (float(g[1]) - dy) * PASSO)
		_pos_cache[l] = p
		_rot_cache[l] = int(g[2])
		mx = maxf(mx, p.x)
		my = maxf(my, p.y)
	_dim_cache = Vector2(mx + 1.0, my + 1.0)

## posizioni dei luoghi con le espansioni in gioco
static func pos() -> Dictionary:
	_calcola()
	return _pos_cache

## rotazione della carta di un luogo sul tavolo (gradi, senso orario)
static func rot(l: String) -> int:
	_calcola()
	return int(_rot_cache.get(l, 0))

static func dim() -> Vector2:
	_calcola()
	return _dim_cache

static func esiste(p: String) -> bool:
	return ResourceLoader.exists(p)

static func luogo(R: Regole, l: String) -> String:
	var pre := "st_" if Dati.attiva("st") and esiste(BASE + "luoghi/st_%s_retro.webp" % l) else ""
	if Dati.e_esplorabile(l):
		if R != null and R.rivelato(l):
			return BASE + "luoghi/%s%s_%d.webp" % [pre, l, int(R.S.luoghi[l].carta)]
		return BASE + "luoghi/%s%s_retro.webp" % [pre, l]
	if Dati.attiva("st") and esiste(BASE + "luoghi/st_%s.webp" % l):
		return BASE + "luoghi/st_%s.webp" % l
	if Dati.attiva("op") and l in ["sorvolo_marte", "sorvolo_venere"]:
		return BASE + "luoghi/%s_op.webp" % l
	return BASE + "luoghi/%s.webp" % l

static func luogo_carta(l: String, k: int) -> String:
	if Dati.attiva("st") and esiste(BASE + "luoghi/st_%s_%d.webp" % [l, k]):
		return BASE + "luoghi/st_%s_%d.webp" % [l, k]
	return BASE + "luoghi/%s_%d.webp" % [l, k]

## Stations: carta caratteristica (k = indice in Dati.CARATTERISTICHE) o il suo retro (k < 0)
static func caratteristica(l: String, k: int) -> String:
	if k < 0:
		return BASE + "caratteristiche/%s_retro.webp" % l
	return BASE + "caratteristiche/%s_%d.webp" % [l, k]

static func componente(c: Dictionary) -> String:
	var n: String = c.get("t", "")
	if n == "astronauta":
		n = "astronauta_" + str(c.get("n", "Yuri Gagarin")).get_slice(" ", 1).to_lower().replace("ä", "a")
	elif n == "campione":
		n = "campione_" + str(c.get("c", "luna"))
	elif n == "reperto":
		return caratteristica(c.get("l", "luna"), int(c.get("k", 0)))
	elif n == "esperimento" and c.get("fatto", false):
		n = "esperimento_fatto"
	elif n == "habitat_suolo" and c.get("costruito", false):
		n = "habitat_suolo_montato"
	if c.get("d", false):
		var p := BASE + "componenti/%s_d.webp" % n
		if esiste(p):
			return p
	return BASE + "componenti/%s.webp" % n

static func tipo(t: String) -> String:
	if t == "astronauta":
		return BASE + "componenti/astronauta_gagarin.webp"
	return BASE + "componenti/%s.webp" % t

static func astronauta_abilita(ab: String) -> String:
	return BASE + "componenti/astronauta_%s.webp" % {"medico": "yegorov", "meccanico": "aldrin", "pilota": "gagarin", "scienziato": "ride"}.get(ab, "gagarin")

static func missione(id: String) -> String:
	if id.begins_with("st_"):
		return BASE + "missioni/st_%s.webp" % Dati.missione(id).get("img", "facile_0")
	return BASE + "missioni/%s.webp" % id

static func retro_missione(liv: String) -> String:
	return BASE + "missioni/retro_%s.webp" % liv

static func avanzamento(id: String) -> String:
	return BASE + "avanzamenti/%s.webp" % id

static func esito(e: String) -> String:
	return BASE + "esiti/%s.webp" % {"S": "successo", "m": "minore", "M": "maggiore"}.get(e, "retro")

static func agenzia(id: String) -> String:
	return BASE + "agenzie/%s.webp" % id

static func veicolo(ag: String, k: int) -> String:
	return BASE + "veicoli/%s_%d.webp" % [ag, k % 4]

static func colore(ag: String) -> Color:
	for a in Dati.AGENZIE + Dati.IMPRESE:
		if a.id == ag:
			return Color(a.colore)
	return Color.WHITE

static func nome_agenzia(ag: String) -> String:
	for a in Dati.AGENZIE + Dati.IMPRESE:
		if a.id == ag:
			return a.nome
	return ag

static func paese(ag: String) -> String:
	for a in Dati.AGENZIE + Dati.IMPRESE:
		if a.id == ag:
			return a.paese
	return ""

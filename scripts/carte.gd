class_name Carte
extends RefCounted
## Percorsi delle immagini delle carte (grafica originale, testi tradotti in italiano dove possibile)
## e posizioni dei luoghi sul tavolo.

const BASE := "res://assets/img/"

## posizione di ogni luogo sul tavolo (in unità carta: 1 = lato di una carta luogo)
const POS := {
	"orbita_mercurio": Vector2(1.15, 0.0), "mercurio": Vector2(0.0, 0.0), "sorvolo_mercurio": Vector2(2.3, 0.0),
	"radiazione": Vector2(0.0, 1.15), "sorvolo_venere": Vector2(2.3, 1.15), "orbita_venere": Vector2(3.45, 1.15), "venere": Vector2(4.6, 1.15),
	"suborbitale": Vector2(0.0, 2.3), "interno": Vector2(2.3, 2.3), "cerere": Vector2(3.45, 2.3), "phobos": Vector2(5.75, 2.3),
	"terra": Vector2(0.0, 3.45), "orbita_terrestre": Vector2(1.15, 3.45), "sorvolo_marte": Vector2(3.45, 3.45), "orbita_marte": Vector2(4.6, 3.45), "marte": Vector2(5.75, 3.45),
	"sorvolo_lunare": Vector2(1.15, 4.6), "orbita_lunare": Vector2(2.3, 4.6), "luna": Vector2(3.45, 4.6),
}
const DIM_TAVOLO := Vector2(6.75, 5.6)
## Outer Planets: il sistema solare esterno a destra di quello interno
const POS_OP := {
	"esterno": Vector2(4.6, 2.3),
	"giove": Vector2(5.75, 0.0), "sorvolo_giove": Vector2(5.75, 1.15), "orbita_giove": Vector2(6.9, 1.15), "callisto": Vector2(6.9, 0.0),
	"io": Vector2(8.05, 0.0), "europa": Vector2(8.05, 1.15), "orbita_ganimede": Vector2(8.05, 2.3), "ganimede": Vector2(6.9, 2.3),
	"sorvolo_saturno": Vector2(6.9, 3.45), "orbita_saturno": Vector2(8.05, 3.45), "saturno": Vector2(6.9, 4.6),
	"orbita_titano": Vector2(8.05, 4.6), "titano": Vector2(8.05, 5.75), "encelado": Vector2(6.9, 5.75),
	"sorvolo_urano": Vector2(5.75, 4.6), "urano": Vector2(4.6, 4.6), "sorvolo_nettuno": Vector2(5.75, 5.75), "nettuno": Vector2(4.6, 5.75),
}
const DIM_OP := Vector2(9.05, 6.75)

static var _pos_cache := {}
static var _pos_chiave := "-"

## posizioni dei luoghi con le espansioni in gioco
static func pos() -> Dictionary:
	var k := ",".join(Dati.attive)
	if k != _pos_chiave:
		_pos_chiave = k
		_pos_cache = POS.duplicate()
		if Dati.attiva("op"):
			_pos_cache.merge(POS_OP)
		if Dati.attiva("st"):
			# ciclatore Marte-Terra di Stations
			_pos_cache["ciclatore_terra"] = Vector2(1.15, 2.3)
			_pos_cache["ciclatore_marte"] = Vector2(4.6, 0.0) if Dati.attiva("op") else Vector2(4.6, 4.6)
	return _pos_cache

static func dim() -> Vector2:
	return DIM_OP if Dati.attiva("op") else DIM_TAVOLO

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

extends Control
## Leaving Earth: schermo principale (TV, computer, iPad). Menu, partita, stanza online, ospiti da casa.
## L'interfaccia si ridisegna da capo quando qualcosa cambia (sporco = true).

const NOTTE := Color("0d1016")
const PANNELLO := Color(0.09, 0.08, 0.07, 0.95)
const PANNELLO2 := Color("1d1a16")
const CREMA := Color("f3e7c9")
const ORO := Color("e8b44a")
const ROSSO := Color("d9563a")
const VERDE := Color("8fc35a")
const AZZURRO := Color("7fb3d9")
const GRIGIO := Color("a79f8f")
const TESTO := Color("f1ead8")
const BTN := Color("3a2f24")
const BTN_OK := Color("6b3c1a")
const BTN_VERDE := Color("2f4a22")

var font_t: Font   # titoli (Oswald)
var font_b: Font   # testo (Archivo Narrow)
var font_m: Font   # testo in grassetto
var font_c: Font   # macchina da scrivere (Courier Prime), come sulle carte
var radice: Control
var mappa: Vista2D
var mappa3d: Vista3D
var rete: Rete
var par := {}
var schermo := "menu"
var sporco := true

var R: Regole
var ias := []
var overlay := ""
var od := {}               # dati dell'overlay
var vista_g := 0           # agenzia mostrata nel pannello di destra
var sel_veicolo := -1
var sel_luogo := ""
var scelti := {}           # componenti selezionati (assembla, separa, carica...)
var modo := ""             # "", "separa", "carica", "scarica", "aggancia"
var banner := ""
var banner_t := 0.0
var esito_vis := {}        # ultimo esito pescato, mostrato per qualche istante
var esito_t := 0.0
var dado_vis := {}
var dado_t := 0.0
var ia_in_corso := false
var azione_in_corso := false
var richiesta := {}        # decisione che aspetta un giocatore umano: {g, r}
signal risposta(v)
var versione := 0
var salvato := ""
var vista3d := false
var veloce := false
var pagina_regole := 0
var tutorial := false
var tut_passo := 0

# sala e online
var posti_cfg: Array = []
var difficolta := "normale"
var espansioni: Array = []
var rapido := false
var ospite := false
var ospite_slot := -1
var ospite_stato := ""
var ospite_codice := ""
var ospite_nome := ""
var stanza_posti := {}
var inviato := false

func _ready() -> void:
	font_t = load("res://assets/font/Oswald-SemiBold.ttf")
	font_b = load("res://assets/font/ArchivoNarrow-Regular.ttf")
	font_m = load("res://assets/font/ArchivoNarrow-Bold.ttf")
	font_c = load("res://assets/font/CourierPrime-Regular.ttf")
	for f in [font_t, font_c]:
		(f as FontFile).fallbacks = [font_b]
	var th := Theme.new()
	th.default_font = font_b
	th.default_font_size = 19
	theme = th
	var sf := TextureRect.new()
	sf.texture = load("res://assets/img/tavolo.webp")
	sf.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	sf.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	sf.set_anchors_preset(Control.PRESET_FULL_RECT)
	sf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sf.modulate = Color(0.55, 0.5, 0.45)
	add_child(sf)
	mappa = Vista2D.new()
	mappa.font = font_t
	mappa.font_b = font_m
	mappa.visible = false
	add_child(mappa)
	mappa.luogo_cliccato.connect(_clic_luogo)
	mappa.veicolo_cliccato.connect(_clic_veicolo)
	mappa3d = Vista3D.new()
	mappa3d.visible = false
	add_child(mappa3d)
	mappa3d.luogo_cliccato.connect(_clic_luogo)
	mappa3d.veicolo_cliccato.connect(_clic_veicolo)
	radice = Control.new()
	radice.set_anchors_preset(Control.PRESET_FULL_RECT)
	radice.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(radice)
	rete = Rete.new()
	add_child(rete)
	rete.evento.connect(_evento_rete)
	par = rete.parametri()
	for a in OS.get_cmdline_user_args():
		if a.contains("="):
			par[a.get_slice("=", 0)] = a.get_slice("=", 1)
		else:
			par[a] = "1"
	veloce = par.has("veloce")
	salvato = rete.carica("le_salvato") if rete.web else _leggi_file("user://salvato.json")
	posti_cfg = [{"nome": "Stefano", "tipo": "umano", "agenzia": "nasa"}, {"nome": "", "tipo": "ia", "agenzia": "okb"}, {"nome": "", "tipo": "ia", "agenzia": "cnes"}]
	if par.has("s"):
		ospite_codice = str(par["s"]).to_upper().left(4)
		ospite_nome = rete.carica("le_nome")
		schermo = "entra"
	if rete.web:
		rete.inizia()
	get_viewport().size_changed.connect(_dimensioni)
	_dimensioni()
	if par.has("prova"):
		_prova.call_deferred(str(par["prova"]))

func _dimensioni() -> void:
	var fin := get_window()
	var dim := fin.size
	var voluta := Vector2i(1600, 1000)
	if dim.y > dim.x * 1.05:
		voluta = Vector2i(1000, int(1000.0 * dim.y / maxf(1.0, dim.x)))
	elif float(dim.x) / maxf(1.0, dim.y) > 1.6:
		voluta = Vector2i(int(1000.0 * dim.x / maxf(1.0, dim.y)), 1000)
	if fin.content_scale_size != voluta:
		fin.content_scale_size = voluta
	sporco = true

func _leggi_file(p: String) -> String:
	if not FileAccess.file_exists(p):
		return ""
	return FileAccess.get_file_as_string(p)

func _scrivi_file(p: String, t: String) -> void:
	var f := FileAccess.open(p, FileAccess.WRITE)
	if f:
		f.store_string(t)

# ============================================================================ ciclo
func _process(d: float) -> void:
	if banner_t > 0.0:
		banner_t -= d
		if banner_t <= 0.0:
			banner = ""
			sporco = true
	if esito_t > 0.0:
		esito_t -= d
		if esito_t <= 0.0:
			esito_vis = {}
			sporco = true
	if dado_t > 0.0:
		dado_t -= d
		if dado_t <= 0.0:
			dado_vis = {}
			sporco = true
	if schermo == "partita" and R != null and not ospite and not par.has("ferma"):
		_controllo_ia()
	if sporco:
		sporco = false
		_ridisegna()

func tipo_g(i: int) -> String:
	if R == null or i < 0 or i >= R.S.giocatori.size():
		return ""
	return str(R.S.giocatori[i].get("tipo", "umano"))

func _controllo_ia() -> void:
	if ia_in_corso or azione_in_corso or R.occupato or R.S.finita or not richiesta.is_empty():
		return
	if overlay in ["regole", "menu"]:
		return
	var chi := R.g_corrente()
	if tipo_g(chi) != "ia":
		return
	ia_in_corso = true
	if tutorial and tut_passo < Tutorial.PASSI.size():
		await R.fine_turno(chi)
	else:
		await ias[chi].gioca_turno()
	ia_in_corso = false
	_dopo_azione()

## chi deve agire adesso da questo schermo
func io_gioco() -> bool:
	if R == null or R.S.finita:
		return false
	var chi := R.g_corrente()
	if ospite:
		return int(R.S.giocatori[chi].get("slot", -1)) == ospite_slot and not inviato
	return tipo_g(chi) == "umano"

## ritmo per far vedere carte esito e dadi
func _ritmo(cosa: String) -> void:
	if veloce:
		return
	var chi := R.g_corrente()
	var t := 1.1 if tipo_g(chi) == "ia" else 0.9
	await get_tree().create_timer(t).timeout

## decisioni che il motore chiede ai giocatori
func _decidi(g: int, r: Dictionary):
	var tp := tipo_g(g)
	if tp == "ia":
		return ias[g].decidi(r)
	richiesta = {"g": g, "r": r}
	if tp == "umano":
		overlay = "decisione"
		vista_g = g
	_pubblica()
	sporco = true
	rete.suono("tocca")
	var v = await risposta
	richiesta = {}
	if overlay == "decisione":
		overlay = ""
	sporco = true
	return v

func _rispondi(v) -> void:
	if ospite:
		rete.atto(ospite_slot, "d", JSON.stringify({"v": v}))
		inviato = true
		sporco = true
		return
	risposta.emit(v)

func _evento_regole(e: Dictionary) -> void:
	match e.get("e"):
		"esito":
			esito_vis = e
			esito_t = 2.2 if not veloce else 0.05
			rete.suono({"S": "punto", "m": "errore", "M": "esplosione"}.get(e.esito, "gira"))
		"dado":
			dado_vis = e
			dado_t = 2.0 if not veloce else 0.05
		"missione":
			rete.suono("vittoria")
			var m := Dati.missione(e.m)
			_banner("%s completa «%s»: %s!" % [R.S.giocatori[int(e.g)].nome, m.nome, "1 punto" if int(m.punti) == 1 else "%d punti" % int(m.punti)], 5.0)
		"esplosione":
			rete.suono("esplosione")
		"rivelato":
			_banner("%s rivela %s: %s" % [R.S.giocatori[int(e.g)].nome, Dati.NOMI_ESPLORABILI[e.luogo], R.carta_luogo(e.luogo).testo], 5.0)
		"morto":
			_banner("%s è morto. Sarà ricordato come un eroe." % e.chi, 4.0)
		"nuova_missione":
			var mm := Dati.missione(e.m)
			_banner("Nuova missione in gioco: «%s» (%d punti)" % [mm.nome, int(mm.punti)], 5.0)
		"fine":
			overlay = "fine"
		"manovra":
			mappa3d.anima_manovra(int(e.v), e.da, e.a)
	sporco = true

func _cambiato() -> void:
	mappa.ridisegna()
	mappa3d.ridisegna()
	sporco = true

func _banner(t: String, durata := 4.0) -> void:
	banner = t
	banner_t = durata
	sporco = true

# ============================================================================ comandi
## esegue un comando del giocatore di turno (da questo schermo o dalla rete)
func comando(a: Dictionary, chi: int) -> void:
	if ospite:
		if inviato:
			return
		inviato = true
		rete.atto(ospite_slot, "a", JSON.stringify(a))
		sporco = true
		return
	if azione_in_corso or R.occupato or R.S.finita:
		return
	if a.get("t", "") != "alieno" and R.g_corrente() != chi and not (R.e_impresa(chi) and R.puo_agire(chi)):
		return
	R.S.attore = R.g_corrente()
	azione_in_corso = true
	var esito = null
	match a.get("t", ""):
		"ricerca":
			esito = await R.ricerca(chi, a.av)
		"compra":
			esito = R.compra(chi, a.c, int(a.get("n", 1)), a.get("ab", ""))
		"assembla":
			esito = R.assembla(chi, a.ids)
			if int(esito) >= 0:
				sel_veicolo = int(esito)
		"carica":
			esito = R.carica_su(chi, int(a.v), a.ids)
		"scarica":
			esito = R.scarica_da(chi, int(a.v), a.ids)
		"smonta":
			esito = R.smonta(chi, int(a.v))
			sel_veicolo = -1
		"manovra":
			esito = await R.manovra(chi, int(a.v), a.dest, int(a.anni), a.razzi)
		"aggancia":
			esito = await R.aggancia(chi, int(a.v), int(a.v2))
		"separa":
			esito = await R.separa(chi, int(a.v), a.ids)
		"rileva":
			esito = await R.rileva(chi, int(a.v), a.l)
		"campiona":
			esito = R.campiona(chi, int(a.v), str(a.get("q", "")))
		"esploratore":
			esito = R.scarta_esploratore(chi, int(a.v))
		"rifornisci":
			esito = R.rifornisci(chi, int(a.v), int(a.n))
		"rover":
			esito = await R.esplora_rover(chi, int(a.v))
		"esperimento":
			esito = R.esegui_esperimento(chi, int(a.v))
		"relitto":
			esito = R.usa_relitto(chi, int(a.v), str(a.cosa), int(a.get("a", -1)))
		"grotta":
			esito = R.usa_grotta(chi, int(a.v))
		"ripara":
			esito = R.ripara(chi, int(a.v))
		"cura":
			esito = R.cura(chi, int(a.v))
		"alieno":
			esito = R.usa_alieno(chi, a.scelta)
		"dona":
			esito = R.dona(chi, int(a.a), int(a.soldi), a.get("ids", []))
		"forma_impresa":
			esito = await R.forma_impresa(chi, str(a.j), int(a.socio), int(a.mie))
			if int(esito) >= 0:
				vista_g = int(esito)
		"vendi_quota":
			esito = R.vendi_quota(chi, int(a.j))
		"compra_quota":
			esito = R.compra_quota(chi, int(a.j))
		"cedi_quote":
			esito = R.cedi_quote(chi, int(a.a), int(a.j), int(a.n))
		"fine_turno":
			sel_veicolo = -1
			modo = ""
			scelti = {}
			await R.fine_turno(chi)
	azione_in_corso = false
	if tutorial:
		_tut_dopo(a)
	_dopo_azione()

func _dopo_azione() -> void:
	versione += 1
	if R.veicolo(sel_veicolo).is_empty():
		sel_veicolo = -1
	if not ospite:
		var chi := R.g_corrente()
		if tipo_g(chi) == "umano":
			vista_g = chi
	mappa.sel_veicolo = sel_veicolo
	_salva()
	_pubblica()
	_cambiato()

# ============================================================================ salvataggi e rete
func _salva() -> void:
	if ospite or R == null:
		return
	var j := "" if R.S.finita else JSON.stringify({"S": R.S, "tutorial": tutorial, "tut_passo": tut_passo})
	salvato = j
	if rete.web:
		rete.salva("le_salvato", j)
		if versione % 4 == 0 or j == "":
			rete.salva_remoto(j)
	else:
		_scrivi_file("user://salvato.json", j)

static func ripara(x):
	if x is Dictionary:
		var o := {}
		for k in x:
			o[k] = ripara(x[k])
		return o
	if x is Array:
		var l := []
		for v in x:
			l.append(ripara(v))
		return l
	if x is float and x == floor(x) and absf(x) < 1e12:
		return int(x)
	return x

func _nuovo_motore() -> void:
	R = Regole.new()
	R.decisore = _decidi
	R.ritmo = _ritmo
	R.evento.connect(_evento_regole)
	R.cambiato.connect(_cambiato)

func _crea_ia() -> void:
	ias = []
	for i in R.S.giocatori.size():
		var ia := IA.new(R, i)
		ias.append(ia)

func _riprendi() -> void:
	var d = JSON.parse_string(salvato)
	if not d is Dictionary or not d.has("S"):
		return
	_nuovo_motore()
	R.carica(ripara(d["S"]))
	_crea_ia()
	tutorial = bool(d.get("tutorial", false))
	tut_passo = int(d.get("tut_passo", 0))
	_inizia_partita()

func _pubblica() -> void:
	if ospite or not rete.web or rete.codice == "" or R == null:
		return
	var copia := R.S.duplicate()
	var dia: Array = R.S.diario
	copia.diario = dia.slice(maxi(0, dia.size() - 18))
	copia.mazzo = R.S.mazzo.size()
	copia.scarti = R.S.scarti.size()
	# il contenuto degli avanzamenti è segreto: si manda solo quanti esiti ci sono (e quello scoperto)
	var gioc := []
	for p in R.S.giocatori:
		var q: Dictionary = p.duplicate()
		var av := {}
		for a in p.av:
			var l: Array = p.av[a]
			av[a] = l.duplicate() if p.scoperto.get(a, false) else l.map(func(_x): return "?")
		q.av = av
		q.erase("visti")
		gioc.append(q)
	copia.giocatori = gioc
	var luoghi := {}
	for l in R.S.luoghi:
		luoghi[l] = {"rivelato": R.S.luoghi[l].rivelato, "carta": int(R.S.luoghi[l].carta) if R.S.luoghi[l].rivelato else -1}
	copia.luoghi = luoghi
	var rich := {}
	if not richiesta.is_empty():
		rich = {"slot": int(R.S.giocatori[int(richiesta.g)].get("slot", -1)), "g": int(richiesta.g), "r": richiesta.r}
	rete.stato({"fase": "gioco", "v": versione, "S": copia, "rich": rich, "banner": banner, "occupato": azione_in_corso or ia_in_corso})

func _evento_rete(e: Dictionary) -> void:
	match e.get("e"):
		"pronto":
			if salvato == "" and str(e.get("salvato", "")) != "":
				salvato = str(e["salvato"])
			sporco = true
		"stanza":
			sporco = true
			if R != null:
				_pubblica()
			else:
				rete.stato({"fase": "sala", "posti": _posti_sala()})
		"posto":
			stanza_posti[int(e["s"])] = {"uid": str(e["uid"]), "nome": str(e["nome"])}
			if R != null:
				for g in R.S.giocatori:
					if int(g.get("slot", -1)) == int(e["s"]) and str(g.get("tipo", "")) in ["casa", "telefono"]:
						g.nome = str(e["nome"]).left(14)
				_pubblica()
			else:
				if int(e["s"]) < posti_cfg.size():
					posti_cfg[int(e["s"])]["nome"] = str(e["nome"]).left(14)
				rete.stato({"fase": "sala", "posti": _posti_sala()})
			rete.suono("gira")
			sporco = true
		"via":
			stanza_posti.erase(int(e["s"]))
			sporco = true
		"atto":
			_atto_rete(int(e["s"]), str(e["k"]), str(e["v"]))
		"seduto":
			ospite_slot = int(e["slot"])
			ospite_stato = "seduto"
			sporco = true
		"gioco":
			_ricevi_gioco(str(e["d"]))
		"cacciato":
			ospite_stato = "La partita è stata chiusa da chi l'ha creata."
			sporco = true
		"errore_stanza", "errore":
			ospite_stato = str(e.get("msg", "errore"))
			sporco = true

func _posti_sala() -> Array:
	var l := []
	for i in posti_cfg.size():
		var p: Dictionary = posti_cfg[i]
		l.append({"nome": p["nome"], "tipo": p["tipo"], "agenzia": p.get("agenzia", ""), "preso": stanza_posti.has(i)})
	return l

func _atto_rete(slot: int, k: String, v: String) -> void:
	if ospite or R == null:
		return
	var a = JSON.parse_string(v)
	if not a is Dictionary:
		return
	a = ripara(a)
	if k == "d":
		if not richiesta.is_empty() and int(R.S.giocatori[int(richiesta.g)].get("slot", -1)) == slot and tipo_g(int(richiesta.g)) in ["casa", "telefono"]:
			risposta.emit(a.get("v"))
		return
	var chi := -1
	for i in R.S.giocatori.size():
		if int(R.S.giocatori[i].get("slot", -1)) == slot and tipo_g(i) in ["casa", "telefono"]:
			chi = i
	if chi < 0:
		return
	if a.get("t", "") != "alieno" and chi != R.g_corrente():
		_pubblica()
		return
	# Stations: un telefono può agire per un'impresa congiunta di cui ha quote
	var come := int(a.get("come", -1))
	if come >= 0 and R.e_impresa(come) and R.quote_di(chi, come) > 0:
		a.erase("come")
		await comando(a, come)
		return
	await comando(a, chi)

func _ricevi_gioco(d: String) -> void:
	var j = JSON.parse_string(d)
	if not j is Dictionary or j.get("fase") != "gioco":
		return
	var prima := R == null
	if R == null:
		R = Regole.new()
	var s: Dictionary = ripara(j["S"])
	# gli ospiti vedono gli avanzamenti come numero di esiti, i luoghi solo se rivelati
	for l in s.luoghi:
		if int(s.luoghi[l].carta) < 0:
			s.luoghi[l].carta = 0
	for p in s.giocatori:
		if not p.has("visti"):
			p.visti = {}
	R.S = s
	Dati.attive = s.get("espansioni", []).duplicate()
	inviato = false
	var rich: Dictionary = j.get("rich", {})
	richiesta = {}
	if not rich.is_empty() and int(rich.get("slot", -1)) == ospite_slot:
		richiesta = {"g": int(rich.g), "r": ripara(rich.r)}
		overlay = "decisione"
	elif overlay == "decisione":
		overlay = ""
	if str(j.get("banner", "")) != "":
		_banner(str(j["banner"]))
	if prima or schermo != "partita":
		_inizia_partita()
	if R.S.finita and overlay == "":
		overlay = "fine"
	for i in R.S.giocatori.size():
		if int(R.S.giocatori[i].get("slot", -1)) == ospite_slot:
			vista_g = i
	if io_gioco():
		rete.suono("tocca")
	_cambiato()

func _crea_stanza() -> void:
	stanza_posti = {}
	if rete.web:
		rete.avvia("")
	schermo = "sala"
	sporco = true

# ============================================================================ nuova partita
const NOMI_IA := ["Wernher", "Sergej", "Hélène", "Hideo", "Qian"]

func _nuova_partita() -> void:
	var seme := int(Time.get_unix_time_from_system()) % 1000000 + randi() % 1000
	if par.has("seme"):
		seme = int(par["seme"])
	var gioc := []
	for i in posti_cfg.size():
		var p: Dictionary = posti_cfg[i]
		var nome: String = str(p["nome"]).strip_edges().left(14)
		if nome == "":
			nome = NOMI_IA[i % 5] if p["tipo"] == "ia" else "Giocatore %d" % (i + 1)
		gioc.append({"nome": nome, "tipo": p["tipo"], "agenzia": p.get("agenzia", ""), "slot": i})
	_nuovo_motore()
	R.nuova_partita(gioc, difficolta, seme, {"espansioni": espansioni.duplicate(), "rapido": rapido})
	_crea_ia()
	tutorial = false
	_inizia_partita()
	_salva()
	_pubblica()

func _inizia_partita() -> void:
	schermo = "partita"
	overlay = ""
	sel_veicolo = -1
	sel_luogo = ""
	modo = ""
	scelti = {}
	mappa.R = R
	mappa3d.R = R
	vista_g = 0
	if not ospite:
		for i in R.S.giocatori.size():
			if tipo_g(i) == "umano":
				vista_g = i
				break
		if tipo_g(R.g_corrente()) == "umano":
			vista_g = R.g_corrente()
	call_deferred("_inquadra")
	_cambiato()

func _inquadra() -> void:
	mappa.inquadra()
	mappa3d.inquadra()

# ============================================================================ clic sul tavolo
func _clic_luogo(l: String) -> void:
	if overlay == "manovra" and od.has("dest_ok"):
		for k in od.dest_ok:
			if Dati.dest_di(k) == l and od.dest_ok[k].ok:
				od.dest = k
				od.anni = int(od.dest_ok[k].anni)
				od.razzi = []
				sporco = true
				return
	sel_luogo = l
	mappa.sel_luogo = l
	overlay = "luogo"
	od = {"l": l}
	_cambiato()

func _clic_veicolo(id: int) -> void:
	var v := R.veicolo(id)
	if v.is_empty():
		return
	if modo == "aggancia" and sel_veicolo >= 0 and id != sel_veicolo:
		var a := {"t": "aggancia", "v": sel_veicolo, "v2": id}
		modo = ""
		comando(a, vista_g)
		return
	sel_veicolo = id
	mappa.sel_veicolo = id
	modo = ""
	scelti = {}
	if int(v.g) != vista_g and not ospite and tipo_g(int(v.g)) == "umano":
		vista_g = int(v.g)
	_cambiato()

# ============================================================================ disegno
func _ridisegna() -> void:
	for c in radice.get_children():
		c.queue_free()
	var vp := get_viewport_rect().size
	var w := vp.x
	var h := vp.y
	mappa.visible = false
	mappa3d.visible = false
	match schermo:
		"menu":
			_menu(w, h)
		"nuova":
			_schermo_nuova(w, h)
		"sala":
			_sala(w, h)
		"entra":
			_entra(w, h)
		"partita":
			_partita(w, h)
	if overlay != "":
		_overlay(w, h)
	if banner != "":
		var bw: float = minf(w - 80, 1100)
		var b := _pan(radice, (w - bw) / 2, 74, bw, 58, Color(0.1, 0.07, 0.04, 0.95), ORO, 2, 10)
		_lab(b, 10, 12, bw - 20, banner, 22, CREMA, font_m, HORIZONTAL_ALIGNMENT_CENTER)
	if not esito_vis.is_empty() and overlay != "decisione":
		_mostra_esito(w, h)
	if not dado_vis.is_empty():
		_mostra_dado(w, h)
	if tutorial and schermo == "partita":
		_tutorial_box(w, h)

func _stile(sf: Color, bordo: Color, spess: int, rag: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = sf
	s.border_color = bordo
	s.set_border_width_all(spess)
	s.set_corner_radius_all(rag)
	return s

func _pan(padre: Control, x: float, y: float, w: float, h: float, sf: Color, bordo: Color, spess := 2, rag := 8) -> Panel:
	var p := Panel.new()
	p.position = Vector2(x, y)
	p.size = Vector2(w, h)
	p.add_theme_stylebox_override("panel", _stile(sf, bordo, spess, rag))
	padre.add_child(p)
	return p

func _lab(padre: Control, x: float, y: float, w: float, testo: String, dim := 18, col := TESTO, f: Font = null, allinea := HORIZONTAL_ALIGNMENT_LEFT, a_capo := false) -> Label:
	var l := Label.new()
	if a_capo:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	else:
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.custom_minimum_size = Vector2(w, 0)
	l.horizontal_alignment = allinea
	l.add_theme_font_size_override("font_size", dim)
	l.add_theme_color_override("font_color", col)
	if f:
		l.add_theme_font_override("font", f)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.position = Vector2(x, y)
	l.size = Vector2(w, 0)
	l.text = testo
	padre.add_child(l)
	return l

func _rtl(padre: Control, x: float, y: float, w: float, h: float, testo: String, dim := 18) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.position = Vector2(x, y)
	r.size = Vector2(w, h)
	r.custom_minimum_size = Vector2(w, h)
	r.bbcode_enabled = true
	r.scroll_active = false
	r.fit_content = false
	r.add_theme_font_size_override("normal_font_size", dim)
	r.add_theme_font_size_override("bold_font_size", dim)
	r.add_theme_font_override("normal_font", font_b)
	r.add_theme_font_override("bold_font", font_m)
	r.add_theme_color_override("default_color", TESTO)
	r.text = testo
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(r)
	return r

func _btn(padre: Control, x: float, y: float, w: float, h: float, testo: String, cb: Callable, sf := BTN, dim := 18, attivo := true, bordo := ORO) -> Button:
	var b := Button.new()
	b.position = Vector2(x, y)
	b.size = Vector2(w, h)
	b.custom_minimum_size = Vector2(w, h)
	b.text = testo
	b.clip_text = true
	b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.add_theme_font_override("font", font_m)
	b.add_theme_font_size_override("font_size", dim)
	b.add_theme_color_override("font_color", TESTO)
	b.add_theme_color_override("font_disabled_color", Color(0.55, 0.52, 0.46))
	b.add_theme_stylebox_override("normal", _stile(sf, bordo.darkened(0.35), 2, 7))
	b.add_theme_stylebox_override("hover", _stile(sf.lightened(0.15), bordo, 2, 7))
	b.add_theme_stylebox_override("pressed", _stile(sf.darkened(0.2), bordo, 2, 7))
	b.add_theme_stylebox_override("disabled", _stile(Color(0.13, 0.12, 0.11), Color(0.28, 0.26, 0.23), 2, 7))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.disabled = not attivo
	b.pressed.connect(cb)
	padre.add_child(b)
	return b

func _img(padre: Control, x: float, y: float, w: float, h: float, percorso: String) -> TextureRect:
	var t := TextureRect.new()
	t.position = Vector2(x, y)
	t.size = Vector2(w, h)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if ResourceLoader.exists(percorso):
		t.texture = load(percorso)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(t)
	return t

## carta cliccabile: la carta è il comando
func _carta(padre: Control, x: float, y: float, w: float, h: float, img: String, cb: Callable, evid := false, spenta := false) -> Button:
	var b := Button.new()
	b.position = Vector2(x, y)
	b.size = Vector2(w, h)
	b.flat = true
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_stylebox_override("normal", _stile(Color(0, 0, 0, 0), ORO if evid else Color(0, 0, 0, 0), 4 if evid else 0, 8))
	b.add_theme_stylebox_override("hover", _stile(Color(1, 1, 1, 0.07), CREMA, 3, 8))
	b.add_theme_stylebox_override("pressed", _stile(Color(1, 1, 1, 0.12), ORO, 3, 8))
	b.pressed.connect(cb)
	padre.add_child(b)
	var t := _img(b, 3, 3, w - 6, h - 6, img)
	if spenta:
		t.modulate = Color(0.45, 0.45, 0.45)
	return b

func _sfondo(w: float, h: float) -> void:
	var v := ColorRect.new()
	v.color = Color(0.03, 0.03, 0.04, 0.55)
	v.size = Vector2(w, h)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	radice.add_child(v)

# ---------------------------------------------------------------------------- menu
func _menu(w: float, h: float) -> void:
	_sfondo(w, h)
	var vert := h > w
	var lato: float = min(h * 0.8, w * 0.42) if not vert else min(w * 0.7, h * 0.42)
	var cx: float = w * 0.25 - lato * 0.65 / 2 if not vert else (w - lato * 0.65) / 2
	var cy: float = (h - lato) / 2 if not vert else 30.0
	var cop := _pan(radice, cx - 6, cy - 6, lato * 0.65 + 12, lato + 12, Color(0, 0, 0, 0.6), ORO, 2, 10)
	_img(cop, 6, 6, lato * 0.65, lato, "res://assets/img/copertina.webp")
	var bw := 520.0
	var x: float = w * 0.5 if not vert else (w - bw) / 2
	var y: float = h * 0.24 if not vert else cy + lato + 40
	_lab(radice, x, y - 150, bw + 200, "LEAVING EARTH", 64, CREMA, font_t)
	_lab(radice, x, y - 66, bw + 200, "La corsa allo spazio, 1956-1976. Il programma fa i conti di masse e spinte, pesca gli esiti e fa rispettare tutte le regole.", 18, GRIGIO, null, HORIZONTAL_ALIGNMENT_LEFT, true)
	var bh := 58.0
	_btn(radice, x, y, bw, bh, "Nuova partita", func(): schermo = "nuova"; sporco = true, BTN_OK, 24)
	y += bh + 14
	_btn(radice, x, y, bw, bh, "Riprendi la partita salvata", _riprendi, BTN, 22, salvato != "")
	y += bh + 14
	_btn(radice, x, y, bw, bh, "Tutorial: la prima corsa alla Luna", _avvia_tutorial, BTN_VERDE, 22, true, VERDE)
	y += bh + 14
	_btn(radice, x, y, bw, bh, "Entra in una partita online", func(): schermo = "entra"; sporco = true, BTN, 22, true, AZZURRO)
	y += bh + 14
	_btn(radice, x, y, bw, bh, "Regolamento completo", func(): overlay = "regole"; pagina_regole = 0; sporco = true, BTN, 22)
	_lab(radice, 0, h - 34, w, "Leaving Earth di Joseph Fatula (The Lumenaris Group). Conversione digitale per la ludoteca.", 15, GRIGIO, null, HORIZONTAL_ALIGNMENT_CENTER)

func _nome_tipo(t: String) -> String:
	return {"umano": "Questo schermo", "ia": "Computer", "telefono": "Smartphone (QR)", "casa": "Online da casa"}.get(t, t)

func _schermo_nuova(w: float, h: float) -> void:
	_sfondo(w, h)
	var pw: float = min(w - 40, 1240)
	var ph: float = min(h - 60, 860)
	var px := (w - pw) / 2
	var py := (h - ph) / 2
	var p := _pan(radice, px, py, pw, ph, PANNELLO, ORO, 2, 14)
	_lab(p, 0, 16, pw, "NUOVA PARTITA", 34, CREMA, font_t, HORIZONTAL_ALIGNMENT_CENTER)
	_lab(p, 30, 76, pw - 60, "Da 1 a 5 agenzie spaziali. Con una sola agenzia si gioca il solitario del regolamento: si vince se a fine 1976 hai più punti di quanti ne valgono le missioni non compiute. I posti del computer giocano da soli; «Smartphone» e «Online da casa» entrano con il QR code o il codice della stanza.", 17, GRIGIO, null, HORIZONTAL_ALIGNMENT_LEFT, true)
	var y := 150.0
	for i in posti_cfg.size():
		var cfg: Dictionary = posti_cfg[i]
		var riga := _pan(p, 30, y, pw - 60, 64, PANNELLO2, Color(0.35, 0.3, 0.22), 1, 8)
		var col := Carte.colore(cfg.get("agenzia", ""))
		var cb := ColorRect.new()
		cb.color = col
		cb.position = Vector2(0, 0)
		cb.size = Vector2(10, 64)
		riga.add_child(cb)
		var le := LineEdit.new()
		le.position = Vector2(24, 12)
		le.size = Vector2(200, 40)
		le.text = cfg["nome"]
		le.placeholder_text = "nome"
		le.max_length = 14
		le.add_theme_font_size_override("font_size", 19)
		var ii := i
		le.text_changed.connect(func(t): posti_cfg[ii]["nome"] = t)
		riga.add_child(le)
		var tx := 236.0
		for tp in ["umano", "ia", "telefono", "casa"]:
			var tt: String = tp
			_btn(riga, tx, 12, 150, 40, _nome_tipo(tp), func(): posti_cfg[ii]["tipo"] = tt; sporco = true, BTN_OK if cfg["tipo"] == tp else BTN, 15, true, ORO if cfg["tipo"] == tp else GRIGIO)
			tx += 156
		_btn(riga, tx + 6, 12, pw - 60 - tx - 20, 40, "%s (%s)" % [Carte.nome_agenzia(cfg.get("agenzia", "")), Carte.paese(cfg.get("agenzia", ""))], func(): _cicla_agenzia(ii), BTN, 16, true, col)
		y += 72
	var by := y + 6
	_btn(p, 30, by, 200, 44, "+ Agenzia", func():
		if posti_cfg.size() < 5:
			posti_cfg.append({"nome": "", "tipo": "ia", "agenzia": _agenzia_libera()})
		sporco = true, BTN, 17, posti_cfg.size() < 5)
	_btn(p, 240, by, 200, 44, "- Agenzia", func():
		if posti_cfg.size() > 1:
			posti_cfg.pop_back()
		sporco = true, BTN, 17, posti_cfg.size() > 1)
	# espansioni
	var op := espansioni.has("op")
	var stz := espansioni.has("st")
	var bw3: float = (pw - 60 - 440 - 20) / 3.0
	_btn(p, 470, by, bw3, 44, "Outer Planets: %s" % ("SÌ" if op else "no"), func():
		if espansioni.has("op"):
			espansioni.erase("op")
		else:
			espansioni.append("op")
		sporco = true, BTN_OK if op else BTN, 16, true, ORO if op else GRIGIO)
	_btn(p, 470 + bw3 + 10, by, bw3, 44, "Stations: %s" % ("SÌ" if stz else "no"), func():
		if espansioni.has("st"):
			espansioni.erase("st")
		else:
			espansioni.append("st")
		sporco = true, BTN_OK if stz else BTN, 16, true, ORO if stz else GRIGIO)
	_btn(p, 470 + 2 * (bw3 + 10), by, bw3, 44, ("Partenza 1966: %s" % ("SÌ" if rapido else "no")) if op else "Partenza 1966: solo OP", func(): rapido = not rapido; sporco = true, BTN_OK if (op and rapido) else BTN, 15, op, ORO if (op and rapido) else GRIGIO)
	var dy := by + 62
	_lab(p, 30, dy + 8, 200, "Missioni in gioco:", 18, CREMA, font_m)
	var dx := 220.0
	for d in ["facile", "normale", "difficile", "molto_difficile"]:
		var dd: String = d
		var info: Dictionary = Dati.DIFFICOLTA[d]
		var testo := "%s (%d+%d+%d)" % [info.nome, info.facile, info.media, info.difficile]
		if op:
			var io: Dictionary = Dati.DIFFICOLTA_OP[d]
			testo = "%s (%d+%d+%d+%d)" % [info.nome, io.facile, io.media, io.difficile, io.nonesp]
		if stz:
			var ist: Dictionary = Dati.DIFFICOLTA_ST[d]
			testo = "%s (%d+%d+%d)" % [info.nome, ist.facile, ist.media, ist.difficile]
			if op:
				testo = "%s (%d+%d+%d+%d)" % [info.nome, ist.facile, ist.media, ist.difficile, Dati.DIFFICOLTA_OP[d].nonesp]
		_btn(p, dx, dy, 230, 44, testo, func(): difficolta = dd; sporco = true, BTN_OK if difficolta == d else BTN, 16, true, ORO if difficolta == d else GRIGIO)
		dx += 238
	var spieg := "Fra parentesi quante missioni facili, medie e difficili si pescano. Per il solitario il regolamento consiglia «Difficile» o «Molto difficile»."
	if op:
		spieg = "Con Outer Planets si gioca fino al 1986: fra parentesi missioni facili, medie, difficili e non esplorabili dei pianeti esterni; le missioni esplorabili entrano in gioco quando si rivelano i loro luoghi. Partenza rapida: si comincia nel 1966 con due avanzamenti gratis e senza esiti."
	if stz:
		spieg = "Con Stations si gioca fino al 1986 con $30 l'anno e il mazzo di missioni di Stations (fra parentesi facili, medie, difficili%s), più una missione di occupazione e le due di vita extraterrestre. Caratteristiche da esplorare, rover, habitat, Shuttle, cibo, medicinali e ricambi; la salute mentale degli astronauti conta e ogni astronauta perso costa più del precedente." % (" e non esplorabili di Outer Planets" if op else "")
	_lab(p, 30, dy + 56, pw - 60, spieg, 16, GRIGIO, null, HORIZONTAL_ALIGNMENT_LEFT, true)
	var online := false
	for cfg in posti_cfg:
		if cfg["tipo"] in ["telefono", "casa"]:
			online = true
	_btn(p, 30, ph - 76, 200, 54, "Indietro", func(): schermo = "menu"; sporco = true, BTN, 20)
	if online:
		_btn(p, pw - 430, ph - 76, 400, 54, "Crea la stanza online", _crea_stanza, BTN_OK, 22)
	else:
		_btn(p, pw - 330, ph - 76, 300, 54, "Inizia la partita", _nuova_partita, BTN_OK, 22)

func _agenzia_libera() -> String:
	for a in Dati.AGENZIE:
		var usata := false
		for c in posti_cfg:
			if c.get("agenzia", "") == a.id:
				usata = true
		if not usata:
			return a.id
	return "nasa"

func _cicla_agenzia(i: int) -> void:
	var ids := Dati.AGENZIE.map(func(a): return a.id)
	var k: int = ids.find(posti_cfg[i].get("agenzia", ""))
	for n in ids.size():
		k = (k + 1) % ids.size()
		var libera := true
		for j in posti_cfg.size():
			if j != i and posti_cfg[j].get("agenzia", "") == ids[k]:
				libera = false
		if libera:
			break
	posti_cfg[i]["agenzia"] = ids[k]
	sporco = true

func _sala(w: float, h: float) -> void:
	_sfondo(w, h)
	var pw: float = min(w - 40, 1240)
	var ph: float = min(h - 60, 860)
	var p := _pan(radice, (w - pw) / 2, (h - ph) / 2, pw, ph, PANNELLO, ORO, 2, 14)
	_lab(p, 0, 16, pw, "STANZA ONLINE", 34, CREMA, font_t, HORIZONTAL_ALIGNMENT_CENTER)
	if rete.codice == "":
		_lab(p, 0, 120, pw, "Preparo la stanza..." if rete.web else "Le stanze online funzionano nella versione web.", 22, GRIGIO, null, HORIZONTAL_ALIGNMENT_CENTER)
		_btn(p, 30, ph - 76, 200, 54, "Indietro", func(): schermo = "nuova"; sporco = true, BTN, 20)
		return
	_lab(p, 30, 80, pw - 60, "Codice della stanza: %s" % rete.codice, 32, ORO, font_t)
	_lab(p, 30, 136, pw * 0.56, "Smartphone: inquadra il QR code (o apri il link) e scegli il tuo posto. Sul telefono hai la tua agenzia, i veicoli, il negozio e tutte le scelte; il tavolo resta su questo schermo.", 18, TESTO, null, HORIZONTAL_ALIGNMENT_LEFT, true)
	_lab(p, 30, 226, pw * 0.56, rete.url_tel, 16, AZZURRO)
	_lab(p, 30, 256, pw * 0.56, "Da casa (gioco completo con il tavolo): %s" % rete.url_casa, 16, GRIGIO)
	_qr(p, pw - 330, 90, 300, rete.url_tel)
	var y := 310.0
	for i in posti_cfg.size():
		var cfg: Dictionary = posti_cfg[i]
		var stato := ""
		if cfg["tipo"] in ["telefono", "casa"]:
			stato = ("seduto: " + str(stanza_posti[i]["nome"])) if stanza_posti.has(i) else "in attesa..."
		else:
			stato = _nome_tipo(cfg["tipo"])
		var riga := _pan(p, 30, y, pw * 0.6, 50, PANNELLO2, Carte.colore(cfg.get("agenzia", "")), 1, 8)
		_lab(riga, 14, 12, 320, "%s – %s" % [Carte.nome_agenzia(cfg.get("agenzia", "")), cfg["nome"] if cfg["nome"] != "" else "(libero)"], 19, TESTO, font_m)
		_lab(riga, 340, 12, pw * 0.6 - 350, stato, 17, VERDE if stanza_posti.has(i) else GRIGIO)
		y += 56
	_btn(p, 30, ph - 76, 200, 54, "Indietro", func(): schermo = "nuova"; sporco = true, BTN, 20)
	_btn(p, pw - 330, ph - 76, 300, 54, "Inizia la partita", _nuova_partita, BTN_OK, 22)

func _qr(padre: Control, x: float, y: float, lato: float, testo: String) -> void:
	var bits := rete.qr(testo)
	var n := int(sqrt(float(bits.length())))
	if n <= 0:
		return
	var sf := ColorRect.new()
	sf.color = Color.WHITE
	sf.position = Vector2(x, y)
	sf.size = Vector2(lato, lato)
	padre.add_child(sf)
	var img := Image.create(n + 2, n + 2, false, Image.FORMAT_RGB8)
	img.fill(Color.WHITE)
	for yy in n:
		for xx in n:
			if bits[yy * n + xx] == "1":
				img.set_pixel(xx + 1, yy + 1, Color.BLACK)
	var t := TextureRect.new()
	t.texture = ImageTexture.create_from_image(img)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.position = Vector2(x + 6, y + 6)
	t.size = Vector2(lato - 12, lato - 12)
	padre.add_child(t)

func _entra(w: float, h: float) -> void:
	_sfondo(w, h)
	var pw: float = min(w - 40, 760)
	var ph := 460.0
	var p := _pan(radice, (w - pw) / 2, (h - ph) / 2, pw, ph, PANNELLO, ORO, 2, 14)
	_lab(p, 0, 18, pw, "ENTRA IN UNA PARTITA", 30, CREMA, font_t, HORIZONTAL_ALIGNMENT_CENTER)
	_lab(p, 30, 90, 200, "Codice stanza", 19, GRIGIO)
	var le := LineEdit.new()
	le.position = Vector2(230, 80)
	le.size = Vector2(200, 46)
	le.text = ospite_codice
	le.max_length = 4
	le.add_theme_font_size_override("font_size", 24)
	le.text_changed.connect(func(t): ospite_codice = t.to_upper())
	p.add_child(le)
	_lab(p, 30, 160, 200, "Il tuo nome", 19, GRIGIO)
	var ln := LineEdit.new()
	ln.position = Vector2(230, 150)
	ln.size = Vector2(300, 46)
	ln.text = ospite_nome
	ln.max_length = 14
	ln.add_theme_font_size_override("font_size", 22)
	ln.text_changed.connect(func(t): ospite_nome = t)
	p.add_child(ln)
	_lab(p, 30, 220, pw - 60, ospite_stato if ospite_stato != "seduto" else "Sei seduto: aspetta che chi ha creato la stanza avvii la partita.", 18, ORO, null, HORIZONTAL_ALIGNMENT_LEFT, true)
	_btn(p, 30, ph - 76, 200, 54, "Indietro", func(): schermo = "menu"; sporco = true, BTN, 20)
	_btn(p, pw - 300, ph - 76, 270, 54, "Entra", func():
		ospite = true
		rete.salva("le_nome", ospite_nome)
		ospite_stato = "Entro..."
		rete.entra(ospite_codice, ospite_nome if ospite_nome != "" else "Ospite")
		sporco = true, BTN_OK, 22, ospite_codice.length() == 4)

# ---------------------------------------------------------------------------- partita
func _partita(w: float, h: float) -> void:
	if h > w:
		_partita_verticale(w, h)
		return
	var alto := 66.0
	var sin := 330.0
	var des := 450.0
	var basso := 236.0
	var vista: Control = mappa3d if vista3d else mappa
	vista.visible = true
	vista.position = Vector2(sin, alto)
	vista.size = Vector2(w - sin - des, h - alto - basso)
	_barra_alta(w, alto)
	_colonna_sinistra(0, alto, sin, h - alto)
	_pannello_destro(w - des, alto, des, h - alto)
	_barra_bassa(sin, h - basso, w - sin - des, basso)

func _partita_verticale(w: float, h: float) -> void:
	var alto := 66.0
	var mh: float = min(w * 0.8, h * 0.4)
	var vista: Control = mappa3d if vista3d else mappa
	vista.visible = true
	vista.position = Vector2(0, alto)
	vista.size = Vector2(w, mh)
	_barra_alta(w, alto)
	var y0 := alto + mh
	var basso := 236.0
	_barra_bassa(0, y0, w, basso)
	var sin := 380.0
	_colonna_sinistra(0, y0 + basso, sin, h - y0 - basso)
	_pannello_destro(sin, y0 + basso, w - sin, h - y0 - basso)

func _barra_alta(w: float, alto: float) -> void:
	var b := _pan(radice, 0, 0, w, alto, Color(0.07, 0.06, 0.05, 0.97), ORO.darkened(0.4), 0, 0)
	_lab(b, 16, 8, 250, "LEAVING EARTH", 34, CREMA, font_t)
	# calendario (1956-1976, con le espansioni fino al 1986); con Outer Planets i pallini delle fionde
	var cx := 270.0
	var a0 := Dati.ANNO_RAPIDO if R.S.get("rapido", false) else Dati.ANNO_INIZIO
	var na := int(R.S.get("anno_fine", Dati.ANNO_FINE)) - a0 + 1
	var cw: float = clampf((w - 270 - 380 - 330) / float(na), 18.0, 44.0)
	var col_f := {"giove": Color(0.85, 0.45, 0.2), "saturno": Color(0.92, 0.8, 0.3), "urano": Color(0.45, 0.8, 0.5), "nettuno": Color(0.4, 0.6, 0.95)}
	for k in na:
		var anno := a0 + k
		var cur := R != null and int(R.S.anno) == anno
		var pas := R != null and int(R.S.anno) > anno
		var c := _pan(b, cx + k * cw, 12, cw - 3, 42, ORO if cur else (Color(0.25, 0.22, 0.18) if pas else Color(0.14, 0.12, 0.1)), ORO.darkened(0.3), 1, 4)
		_lab(c, 0, 6, cw - 3, str(anno % 100).pad_zeros(2), 18 if cw > 30 else 14, Color(0.1, 0.08, 0.05) if cur else (GRIGIO if pas else CREMA), font_t, HORIZONTAL_ALIGNMENT_CENTER)
		if Dati.attiva("op"):
			var fx := 3.0
			var pw2: float = (cw - 9) / 4.0
			for f in ["giove", "saturno", "urano", "nettuno"]:
				if Dati.FIONDE[f].has(anno):
					var pt := ColorRect.new()
					pt.color = col_f[f]
					pt.position = Vector2(fx, 34)
					pt.size = Vector2(maxf(2.0, pw2 - 1), 5)
					pt.mouse_filter = Control.MOUSE_FILTER_IGNORE
					c.add_child(pt)
				fx += pw2
	var bx := cx + na * cw + 14
	var chi := R.g_corrente()
	var p: Dictionary = R.S.giocatori[chi]
	var tt := "Tocca a %s · %s" % [Carte.nome_agenzia(p.agenzia), p.nome] if not R.S.finita else "Partita finita"
	if R.occupato or ia_in_corso:
		tt = "%s sta giocando..." % p.nome if tipo_g(chi) == "ia" else tt
	_lab(b, bx, 18, w - bx - 380, tt, 20, Carte.colore(p.agenzia).lightened(0.35), font_m)
	var x := w - 372
	_btn(b, x, 12, 86, 42, "3D" if not vista3d else "2D", func(): vista3d = not vista3d; call_deferred("_inquadra"); sporco = true, BTN, 18)
	_btn(b, x + 92, 12, 86, 42, "Diario", func(): overlay = "diario"; sporco = true, BTN, 17)
	_btn(b, x + 184, 12, 86, 42, "Regole", func(): overlay = "regole"; sporco = true, BTN, 17)
	_btn(b, x + 276, 12, 86, 42, "Menu", func(): overlay = "menu"; sporco = true, BTN, 17)

func _colonna_sinistra(x: float, y: float, w: float, h: float) -> void:
	var p := _pan(radice, x, y, w, h, Color(0.07, 0.06, 0.05, 0.9), Color(0, 0, 0, 0), 0, 0)
	_lab(p, 14, 6, w - 28, "AGENZIE SPAZIALI", 18, ORO, font_t)
	var yy := 34.0
	var n: int = R.S.giocatori.size()
	var rh: float = clampf((h * 0.44 - 34) / maxf(1, n), 56, 78)
	for i in n:
		var g: Dictionary = R.S.giocatori[i]
		if g.get("sciolta", false):
			continue
		var col := Carte.colore(g.agenzia)
		var tocca: bool = R.g_corrente() == i and not R.S.finita
		var r := _pan(p, 8, yy, w - 16, rh - 6, Color(0.13, 0.11, 0.09) if not tocca else Color(0.22, 0.17, 0.1), ORO if tocca else col.darkened(0.2), 3 if tocca else 1, 7)
		var cb := ColorRect.new()
		cb.color = col
		cb.size = Vector2(8, rh - 6)
		cb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.add_child(cb)
		_lab(r, 18, 4, w - 150, "%s · %s" % [Carte.nome_agenzia(g.agenzia), g.nome], 19, TESTO, font_m)
		var info := "$%d  ·  %d veicoli  ·  %d missioni" % [int(g.soldi), R.veicoli_di(i).size(), g.missioni.size()]
		if R.e_impresa(i):
			var qq := []
			for k in R.nazionali():
				if R.quote_di(k, i) > 0:
					qq.append("%s %d" % [Carte.nome_agenzia(R.S.giocatori[k].agenzia), R.quote_di(k, i)])
			if R.quote_banca(i) > 0:
				qq.append("banca %d" % R.quote_banca(i))
			info = "$%d · quote: %s" % [int(g.soldi), ", ".join(qq)]
		if g.morti.size() > 0:
			info += "  ·  %d caduti" % g.morti.size()
		_lab(r, 18, 30, w - 110, info, 16, GRIGIO)
		_lab(r, w - 110, 6, 86, Regole.testo_punti(R.punti(i)), 32, ORO, font_t, HORIZONTAL_ALIGNMENT_RIGHT)
		_lab(r, w - 110, 44, 86, "punti", 13, GRIGIO, null, HORIZONTAL_ALIGNMENT_RIGHT)
		var bt := Button.new()
		bt.flat = true
		bt.position = Vector2.ZERO
		bt.size = r.size
		bt.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var ii := i
		bt.pressed.connect(func(): vista_g = ii; sel_veicolo = -1; sporco = true)
		r.add_child(bt)
		yy += rh
	# missioni
	yy += 6
	_lab(p, 14, yy, w - 28, "MISSIONI IN GIOCO", 18, ORO, font_t)
	yy += 30
	var ms: Array = R.S.missioni
	var cols := 3
	var cw := (w - 16 - (cols - 1) * 6) / cols
	var rows: int = int(ceil(ms.size() / float(cols)))
	var ch: float = minf(cw * 1.544, (h - yy - 10) / maxf(1, rows) - 6)
	var cww: float = ch / 1.544
	for k in ms.size():
		var mid: String = ms[k]
		var cxx := 8 + (k % cols) * (cw + 6) + (cw - cww) / 2
		var cyy: float = yy + (k / cols) * (ch + 6)
		_carta(p, cxx, cyy, cww, ch, Carte.missione(mid), func(): overlay = "missione"; od = {"m": mid}; sporco = true)
	if ms.is_empty():
		_lab(p, 14, yy, w - 28, "Nessuna missione rimasta.", 16, GRIGIO)

func _pannello_destro(x: float, y: float, w: float, h: float) -> void:
	var p := _pan(radice, x, y, w, h, Color(0.07, 0.06, 0.05, 0.9), Color(0, 0, 0, 0), 0, 0)
	var g: Dictionary = R.S.giocatori[vista_g]
	var col := Carte.colore(g.agenzia)
	var mio := _posso(vista_g)
	var testa := _pan(p, 8, 6, w - 16, 66, col.darkened(0.55), col, 2, 8)
	_lab(testa, 12, 4, w - 150, "%s · %s" % [Carte.nome_agenzia(g.agenzia), Carte.paese(g.agenzia)], 22, CREMA, font_t)
	_lab(testa, 12, 38, w - 150, g.nome + ("  (computer)" if tipo_g(vista_g) == "ia" else ""), 16, GRIGIO)
	_lab(testa, w - 160, 2, 136, "$%d" % int(g.soldi), 40, ORO, font_t, HORIZONTAL_ALIGNMENT_RIGHT)
	var yy := 80.0
	if R.e_impresa(vista_g):
		_pannello_impresa(p, w, h, yy)
		return
	# imprese congiunte (Stations): formarne una, agire per quelle di cui si hanno quote
	if R.st() and R.nazionali().size() > 1:
		var mot := R.motivo_impresa(vista_g)
		_btn(p, 8, yy - 4, 210, 34, "Forma impresa ($10)", func(): overlay = "impresa"; od = {"j": R.imprese_libere()[0] if not R.imprese_libere().is_empty() else "", "socio": -1, "mie": 5}; sporco = true, BTN, 15, mio and mot == "")
		var bx := 226.0
		for j in R.imprese_attive():
			if R.quote_di(vista_g, j) > 0 and bx + 120 < w:
				var jj: int = j
				_btn(p, bx, yy - 4, 116, 34, "Agisci: " + R.S.giocatori[j].nome, func(): vista_g = jj; sel_veicolo = -1; sporco = true, BTN_OK, 15, true)
				bx += 122
		yy += 36
	# avanzamenti: la carta è il comando (clic = ricerca, $10)
	var gratis := int(g.get("gratis", 0))
	_lab(p, 14, yy, w - 28, ("AVANZAMENTI  (partenza rapida: %d gratis, senza esiti)" % gratis) if gratis > 0 else "AVANZAMENTI  (clic per ricercare: $10)", 16, ORO, font_m)
	yy += 26
	var cw := (w - 16 - 2 * 6) / 3.0
	var lista_av: Array = Dati.ordine_av()
	var righe_av: int = int(ceil(lista_av.size() / 3.0))
	var chh := minf(cw * 465.0 / 720.0, (h * 0.42 - 26) / righe_av - 6)
	var cww := chh * 720.0 / 465.0
	for k in lista_av.size():
		var av: String = lista_av[k]
		var cx := 8 + (k % 3) * (cw + 6) + (cw - cww) / 2.0
		var cy := yy + (k / 3) * (chh + 6)
		var ha: bool = g.av.has(av)
		var motivo := R.motivo_ricerca(vista_g, av)
		var puo := mio and motivo == ""
		var b := _carta(p, cx, cy, cww, chh, Carte.avanzamento(av), func():
			if puo:
				comando({"t": "ricerca", "av": av}, vista_g)
			else:
				overlay = "avanzamento"; od = {"av": av, "g": vista_g}; sporco = true, false, not ha)
		if ha:
			var n: int = g.av[av].size()
			var testo := "%d esiti" % n if n != 1 else "1 esito"
			if n == 0:
				testo = "collaudato"
			elif g.scoperto.get(av, false):
				testo = "scoperto: " + {"S": "successo", "m": "minore", "M": "maggiore"}[g.av[av][0]]
			var bd := _pan(b, 4, chh - 30, cww - 8, 26, Color(0, 0, 0, 0.78), VERDE if n == 0 else ORO, 1, 5)
			_lab(bd, 0, 2, cww - 8, testo, 15, VERDE if n == 0 else CREMA, font_m, HORIZONTAL_ALIGNMENT_CENTER)
		elif puo:
			var bd := _pan(b, 4, chh - 30, cww - 8, 26, Color(0.3, 0.18, 0.05, 0.85), ORO, 1, 5)
			_lab(bd, 0, 2, cww - 8, "prendi gratis" if gratis > 0 else "ricerca $%d" % R.costo_ricerca(av), 15, CREMA, font_m, HORIZONTAL_ALIGNMENT_CENTER)
		elif not ha and motivo.begins_with("serve prima"):
			var bd := _pan(b, 4, chh - 30, cww - 8, 26, Color(0, 0, 0, 0.7), GRIGIO, 1, 5)
			_lab(bd, 0, 3, cww - 8, motivo, 13, GRIGIO, null, HORIZONTAL_ALIGNMENT_CENTER)
	yy += righe_av * (chh + 6) + 4
	# magazzino
	_lab(p, 14, yy, w - 160, "MAGAZZINO SULLA TERRA", 16, ORO, font_m)
	_btn(p, w - 150, yy - 6, 140, 34, "Negozio", func(): overlay = "negozio"; od = {}; sporco = true, BTN_OK, 16, mio)
	yy += 30
	var gruppi := {}
	var ordine := []
	for c in g.magazzino:
		var k: String = c.t + ("_" + str(c.get("ab", "")) if c.t == "astronauta" else "") + ("_d" if c.get("d", false) else "")
		if not gruppi.has(k):
			gruppi[k] = []
			ordine.append(k)
		gruppi[k].append(c)
	var mw := 58.0
	var mh := mw * 1.6
	var mx := 8.0
	for k in ordine:
		if mx + mw > w - 8:
			break
		var c0: Dictionary = gruppi[k][0]
		var b := _carta(p, mx, yy, mw, mh, Carte.componente(c0), func(): overlay = "componente"; od = {"c": c0}; sporco = true)
		if gruppi[k].size() > 1:
			var bd := _pan(b, mw - 30, mh - 26, 28, 24, Color(0, 0, 0, 0.8), ORO, 1, 5)
			_lab(bd, 0, 1, 28, "%d" % gruppi[k].size(), 15, CREMA, font_m, HORIZONTAL_ALIGNMENT_CENTER)
		mx += mw + 4
	if g.magazzino.is_empty():
		_lab(p, 14, yy + 20, w - 28, "Vuoto: compra i componenti dal negozio.", 16, GRIGIO)
	yy += mh + 6
	_btn(p, 8, yy, (w - 22) / 2, 40, "Assembla un veicolo", func(): overlay = "assembla"; od = {}; scelti = {}; sporco = true, BTN, 17, mio and not g.magazzino.is_empty())
	_btn(p, 14 + (w - 22) / 2, yy, (w - 22) / 2, 40, "Pianificatore", func(): overlay = "pianificatore"; od = {"dest": "luna", "carico": {"sonda": 1}, "ritorno": false}; sporco = true, BTN, 17)
	yy += 50
	# veicoli
	_lab(p, 14, yy, w - 28, "VEICOLI", 16, ORO, font_m)
	yy += 26
	var vs := R.veicoli_di(vista_g)
	var rh: float = clampf((h - yy - 8) / maxf(1, vs.size()), 30, 50)
	for v in vs:
		if yy + rh > h - 4:
			break
		var sel := int(v.id) == sel_veicolo
		var r := _pan(p, 8, yy, w - 16, rh - 4, Color(0.15, 0.12, 0.09) if not sel else Color(0.3, 0.22, 0.1), ORO if sel else col.darkened(0.3), 1, 6)
		var stato := Dati.nome_luogo(v.luogo)
		if int(v.tempo) > 0:
			stato = "verso %s (%s)" % [stato, _anni(int(v.tempo))]
		var na := R.astronauti(v).size()
		_lab(r, 10, (rh - 4) / 2 - 12, w - 40, "%s  ·  massa %d%s" % [stato, R.massa(v), ("  ·  %d astronauti" % na) if na > 0 else ""], 17, TESTO, font_m)
		var bt := Button.new()
		bt.flat = true
		bt.size = r.size
		bt.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var vid := int(v.id)
		bt.pressed.connect(func(): _clic_veicolo(vid))
		r.add_child(bt)
		yy += rh
	if vs.is_empty():
		_lab(p, 14, yy, w - 28, "Nessun veicolo: assemblane uno con i componenti del magazzino.", 16, GRIGIO, null, HORIZONTAL_ALIGNMENT_LEFT, true)

## questo schermo può agire per il giocatore g adesso?
## pannello di un'impresa congiunta: quote, compravendita con la banca, magazzino e veicoli
func _pannello_impresa(p: Control, w: float, h: float, yy: float) -> void:
	var j := vista_g
	var g: Dictionary = R.S.giocatori[j]
	var io := R.g_corrente()
	var mio := _posso(j)
	_rtl(p, 14, yy, w - 28, 92, "Impresa congiunta: non ha turni né fondi annui e usa gli avanzamenti dell'azionista che agisce. Punti propri: [b]%s[/b] (divisi per quote a fine partita). Una quota vale alla banca [b]$%d[/b]." % [Regole.testo_punti(R._punti_propri(j)), R.prezzo_quota(j)], 16)
	yy += 96
	var righe := []
	for k in R.nazionali():
		righe.append("%s: %d" % [Carte.nome_agenzia(R.S.giocatori[k].agenzia), R.quote_di(k, j)])
	righe.append("Banca: %d" % R.quote_banca(j))
	_lab(p, 14, yy, w - 28, "QUOTE  ·  " + "  ·  ".join(righe), 16, ORO, font_m)
	yy += 30
	var bw: float = (w - 34) / 3.0
	_btn(p, 8, yy, bw, 38, "Vendi una quota", func(): comando({"t": "vendi_quota", "j": j}, io), BTN, 15, _posso(io) and R.quote_di(io, j) > 0 and R.prezzo_quota(j) != 0)
	_btn(p, 14 + bw, yy, bw, 38, "Compra una quota", func(): comando({"t": "compra_quota", "j": j}, io), BTN, 15, _posso(io) and R.quote_banca(j) > 0 and R.S.giocatori[io].soldi >= R.prezzo_quota(j))
	_btn(p, 20 + 2 * bw, yy, bw, 38, "Torna alla tua agenzia", func(): vista_g = io if not R.e_impresa(io) else 0; sel_veicolo = -1; sporco = true, BTN_OK, 15)
	yy += 48
	_lab(p, 14, yy, w - 160, "MAGAZZINO SULLA TERRA", 16, ORO, font_m)
	_btn(p, w - 150, yy - 6, 140, 34, "Negozio", func(): overlay = "negozio"; od = {}; sporco = true, BTN_OK, 16, mio)
	yy += 30
	var mx := 8.0
	for c in g.magazzino:
		if mx + 58 > w - 8:
			break
		var c0: Dictionary = c
		_carta(p, mx, yy, 58, 93, Carte.componente(c0), func(): overlay = "componente"; od = {"c": c0}; sporco = true)
		mx += 62
	if g.magazzino.is_empty():
		_lab(p, 14, yy + 20, w - 28, "Vuoto: si compra con i soldi dell'impresa.", 16, GRIGIO)
	yy += 99
	_btn(p, 8, yy, w - 16, 40, "Assembla un veicolo", func(): overlay = "assembla"; od = {}; scelti = {}; sporco = true, BTN, 17, mio and not g.magazzino.is_empty())
	yy += 50
	_lab(p, 14, yy, w - 28, "VEICOLI", 16, ORO, font_m)
	yy += 26
	for v in R.veicoli_di(j):
		if yy + 40 > h - 4:
			break
		var vid := int(v.id)
		var r := _pan(p, 8, yy, w - 16, 36, Color(0.15, 0.12, 0.09) if vid != sel_veicolo else Color(0.3, 0.22, 0.1), ORO, 1, 6)
		_lab(r, 10, 6, w - 40, "%s  ·  massa %d" % [Dati.nome_luogo(v.luogo), R.massa(v)], 16, CREMA, font_m)
		var bt := Button.new()
		bt.flat = true
		bt.size = r.size
		bt.pressed.connect(func(): sel_veicolo = vid; sporco = true)
		r.add_child(bt)
		yy += 40

func _ov_impresa(w: float, h: float) -> void:
	var g := vista_g
	var p := _finestra(w, h, 980, 600, "FORMA UN'IMPRESA CONGIUNTA  ·  costa $%d" % Dati.COSTO_IMPRESA)
	_lab(p, 24, 64, 930, "Scegli l'impresa, l'agenzia con cui dividere le dieci quote e quante ne tieni. L'altra agenzia deve accettare. Chi ha quote può usare i beni dell'impresa nel proprio turno e commerciare con le altre agenzie che commerciano.", 17, TESTO, null, HORIZONTAL_ALIGNMENT_LEFT, true)
	var x := 24.0
	for jid in R.imprese_libere():
		var jj: String = jid
		_btn(p, x, 150, 160, 50, jj.to_upper(), func(): od.j = jj; sporco = true, BTN_OK if od.get("j", "") == jj else BTN, 20, true, ORO if od.get("j", "") == jj else GRIGIO)
		x += 170
	_lab(p, 24, 220, 300, "Socio:", 18, CREMA, font_m)
	x = 24.0
	for k in R.nazionali():
		if k == g:
			continue
		var kk: int = k
		_btn(p, x, 250, 200, 50, R.S.giocatori[k].nome, func(): od.socio = kk; sporco = true, BTN_OK if int(od.get("socio", -1)) == kk else BTN, 18, true, ORO if int(od.get("socio", -1)) == kk else GRIGIO)
		x += 210
	var mie := int(od.get("mie", 5))
	_lab(p, 24, 330, 600, "Quote tue: %d  ·  quote del socio: %d" % [mie, 10 - mie], 20, ORO, font_m)
	_btn(p, 24, 370, 120, 50, "- 1", func(): od.mie = maxi(1, mie - 1); sporco = true, BTN, 20, mie > 1)
	_btn(p, 154, 370, 120, 50, "+ 1", func(): od.mie = mini(9, mie + 1); sporco = true, BTN, 20, mie < 9)
	_btn(p, 24, 480, 360, 64, "Forma l'impresa", func():
		var a := {"t": "forma_impresa", "j": od.j, "socio": int(od.socio), "mie": mie}
		overlay = ""
		comando(a, g), BTN_OK, 22, od.get("j", "") != "" and int(od.get("socio", -1)) >= 0)

func _posso(g: int) -> bool:
	if R == null or R.S.finita or azione_in_corso or R.occupato or ia_in_corso or not richiesta.is_empty():
		return false
	if R.e_impresa(g):
		# un'impresa la manovra l'azionista di turno, se è umano
		return R.puo_agire(g) and _posso(R.g_corrente())
	if R.g_corrente() != g:
		return false
	if ospite:
		return int(R.S.giocatori[g].get("slot", -1)) == ospite_slot and not inviato
	return tipo_g(g) == "umano"

func _barra_bassa(x: float, y: float, w: float, h: float) -> void:
	var p := _pan(radice, x, y, w, h, Color(0.07, 0.06, 0.05, 0.94), ORO.darkened(0.5), 1, 0)
	var v := R.veicolo(sel_veicolo)
	var fw := 230.0
	if not v.is_empty():
		_pannello_veicolo(p, v, w - fw - 10, h)
	else:
		# diario recente
		_lab(p, 14, 8, w - fw - 30, "DIARIO DI BORDO", 16, ORO, font_m)
		var dia: Array = R.S.diario
		var righe := dia.slice(maxi(0, dia.size() - 7))
		var t := ""
		for d in righe:
			t += "[color=#a79f8f]%d[/color]  %s\n" % [int(d.a), d.t]
		_rtl(p, 14, 34, w - fw - 30, h - 40, t, 16)
	# fine turno
	var chi := R.g_corrente()
	var mio := _posso(chi)
	var fx := w - fw
	_btn(p, fx, 14, fw - 14, 80, "FINE TURNO", func(): comando({"t": "fine_turno"}, chi), BTN_OK, 26, mio)
	var hint := ""
	if R.S.finita:
		hint = "La partita è finita."
	elif mio:
		hint = "Fai tutte le azioni che vuoi, poi passa. Se tutti passano senza fare nulla, l'anno finisce."
	elif tipo_g(chi) == "ia":
		hint = "Il computer sta giocando per %s." % R.S.giocatori[chi].nome
	else:
		hint = "Aspetta il turno di %s." % R.S.giocatori[chi].nome
	_lab(p, fx, 102, fw - 14, hint, 15, GRIGIO, null, HORIZONTAL_ALIGNMENT_LEFT, true)

func _pannello_veicolo(p: Control, v: Dictionary, w: float, h: float) -> void:
	var g := int(v.g)
	var mio := _posso(g)
	var ag: String = R.S.giocatori[g].agenzia
	var titolo := "%s · %s" % [Carte.nome_agenzia(ag), Dati.nome_luogo(v.luogo)]
	if int(v.tempo) > 0:
		titolo += "  (in viaggio: %s)" % _anni(int(v.tempo))
	_lab(p, 14, 6, w - 300, titolo, 19, CREMA, font_t)
	var na := R.astronauti(v).size()
	var info := "Massa %d  ·  posti %d  ·  astronauti %d  ·  rifornimenti %d" % [R.massa(v), R.posti(v), na, R.unita_rifornimenti(v)]
	_lab(p, 14, 34, w - 20, info, 15, GRIGIO)
	_btn(p, w - 110, 6, 100, 32, "Chiudi", func(): sel_veicolo = -1; mappa.sel_veicolo = -1; modo = ""; scelti = {}; _cambiato(), BTN, 15)
	# componenti come carte (clic: dettagli, oppure selezione nei modi separa/scarica)
	var cy := 58.0
	var bh := 44.0
	var ch: float = h - cy - bh - 16
	var cw: float = ch / 1.6
	var n: int = v.comp.size()
	var passo: float = minf(cw + 4, (w - 20 - cw) / maxf(1, n - 1)) if n > 1 else cw
	for i in n:
		var c: Dictionary = v.comp[i]
		var cid := int(c.id)
		var evid := scelti.has(cid)
		_carta(p, 10 + i * passo, cy, cw, ch, Carte.componente(c), func():
			if modo in ["separa", "scarica"]:
				if scelti.has(cid):
					scelti.erase(cid)
				else:
					scelti[cid] = true
				sporco = true
			else:
				overlay = "componente"; od = {"c": c}; sporco = true, evid)
	# azioni
	var by := h - bh - 8
	var azioni := []
	if modo == "separa":
		azioni.append(["Separa i selezionati", func(): comando({"t": "separa", "v": int(v.id), "ids": scelti.keys()}, g); modo = ""; scelti = {}, not scelti.is_empty()])
		azioni.append(["Annulla", func(): modo = ""; scelti = {}; sporco = true, true])
	elif modo == "scarica":
		azioni.append(["Scarica i selezionati", func(): comando({"t": "scarica", "v": int(v.id), "ids": scelti.keys()}, g); modo = ""; scelti = {}, not scelti.is_empty()])
		azioni.append(["Annulla", func(): modo = ""; scelti = {}; sporco = true, true])
	elif modo == "aggancia":
		_lab(p, 14, by - 26, w - 20, "Tocca sul tavolo l'altro tuo veicolo nello stesso luogo.", 16, ORO, font_m)
		azioni.append(["Annulla", func(): modo = ""; sporco = true, true])
	else:
		azioni.append(["Manovra", func(): _apri_manovra(v), mio and int(v.tempo) == 0])
		if v.luogo == "terra":
			azioni.append(["Carica", func(): overlay = "carica"; od = {"v": int(v.id)}; scelti = {}; sporco = true, mio and not R.S.giocatori[g].magazzino.is_empty()])
			azioni.append(["Scarica", func(): modo = "scarica"; scelti = {}; sporco = true, mio])
			azioni.append(["Smonta", func(): comando({"t": "smonta", "v": int(v.id)}, g), mio])
		else:
			azioni.append(["Rileva", func(): overlay = "rileva"; od = {"v": int(v.id)}; sporco = true, mio and R.puo_rilevare(g, v)])
			var cp := R.campioni_possibili(v)
			for q in cp:
				var qq: String = q
				azioni.append(["Campione" if cp.size() == 1 else "Campione: " + Dati.NOMI_ESPLORABILI.get(qq, qq), func(): comando({"t": "campiona", "v": int(v.id), "q": qq}, g), mio])
			if R.puo_scartare_esploratore(v):
				azioni.append(["Lancia l'esploratore", func(): comando({"t": "esploratore", "v": int(v.id)}, g), mio])
			if R.puo_rifornirsi(v):
				azioni.append(["Raccogli cibo" if R.st() else "Rifornimenti", func(): comando({"t": "rifornisci", "v": int(v.id), "n": 1}, g), mio])
			if R.puo_rover(v):
				azioni.append(["Esplora col rover", func(): comando({"t": "rover", "v": int(v.id)}, g), mio])
			if R.puo_esperimento(v):
				azioni.append(["Esperimento", func(): comando({"t": "esperimento", "v": int(v.id)}, g), mio])
			if R.puo_grotta(v):
				azioni.append(["Habitat nelle grotte", func(): comando({"t": "grotta", "v": int(v.id)}, g), mio])
			if R.puo_relitto(v):
				var rivale := -1
				for i in R.S.giocatori.size():
					if i != g and (rivale < 0 or R.punti(i) > R.punti(rivale)):
						rivale = i
				azioni.append(["Relitto: 2 ricambi", func(): comando({"t": "relitto", "v": int(v.id), "cosa": "ricambi2", "a": rivale}, g), mio])
				azioni.append(["Relitto: sonda", func(): comando({"t": "relitto", "v": int(v.id), "cosa": "sonda", "a": rivale}, g), mio])
			azioni.append(["Aggancia", func(): modo = "aggancia"; sporco = true, mio and R.puo_rendezvous(g, v) == "" and int(v.tempo) == 0 and _altri_qui(v)])
			azioni.append(["Separa", func(): modo = "separa"; scelti = {}; sporco = true, mio and R.puo_rendezvous(g, v) == "" and v.comp.size() > 1])
			if R.puo_riparare(v):
				azioni.append(["Ripara", func(): comando({"t": "ripara", "v": int(v.id)}, g), mio])
			if R.puo_curare(v):
				azioni.append(["Cura", func(): comando({"t": "cura", "v": int(v.id)}, g), mio])
	var bw: float = minf(170.0, (w - 20) / maxf(1, azioni.size()) - 6)
	for k in azioni.size():
		var a: Array = azioni[k]
		_btn(p, 10 + k * (bw + 6), by, bw, bh, a[0], a[1], BTN_OK if k == 0 else BTN, 17, a[2])

func _altri_qui(v: Dictionary) -> bool:
	for x in R.veicoli_di(int(v.g)):
		if int(x.id) != int(v.id) and x.luogo == v.luogo and int(x.tempo) == 0:
			return true
	return false

# ---------------------------------------------------------------------------- esiti e dadi a schermo
func _mostra_esito(w: float, h: float) -> void:
	var e := esito_vis
	var cw := 200.0
	var ch := 320.0
	var x := w / 2 - 300
	var y := h / 2 - 200
	var p := _pan(radice, x, y, 600, 380, Color(0.06, 0.05, 0.04, 0.95), ORO, 2, 12)
	_img(p, 20, 30, cw, ch, Carte.esito(e.esito))
	var g: Dictionary = R.S.giocatori[int(e.g)]
	_lab(p, 240, 26, 340, str(e.get("contesto", "")), 24, CREMA, font_t, HORIZONTAL_ALIGNMENT_LEFT, true)
	var av: Dictionary = Dati.AVANZAMENTI.get(e.av, {})
	var testo := ""
	if e.get("auto", false):
		testo = "%s non ha più esiti: successo automatico." % av.get("nome", "")
	else:
		testo = "%s pesca da %s:\n" % [g.nome, av.get("nome", "")]
		match e.esito:
			"S":
				testo += "SUCCESSO."
			"m":
				testo += "FALLIMENTO MINORE: " + av.get("minore", "")
			"M":
				testo += "FALLIMENTO MAGGIORE: " + av.get("maggiore", "")
	_lab(p, 240, 130, 340, testo, 20, {"S": VERDE, "m": ORO, "M": ROSSO}.get(e.esito, TESTO), font_m, HORIZONTAL_ALIGNMENT_LEFT, true)

func _mostra_dado(w: float, h: float) -> void:
	var e := dado_vis
	var p := _pan(radice, w / 2 - 260, h / 2 + 200, 520, 100, Color(0.06, 0.05, 0.04, 0.95), AZZURRO, 2, 12)
	var d := _pan(p, 16, 14, 72, 72, CREMA, Color.BLACK, 2, 10)
	_lab(d, 0, 10, 72, str(e.n), 40, Color.BLACK, font_t, HORIZONTAL_ALIGNMENT_CENTER)
	var esito := "inabile" if int(e.n) <= int(e.soglia) else "sta bene"
	_lab(p, 104, 14, 400, "%s: %s tira il dado a 8 facce" % [str(e.perche).capitalize(), e.chi], 19, CREMA, font_m)
	_lab(p, 104, 50, 400, "serve più di %d: %s" % [int(e.soglia), esito], 19, ROSSO if int(e.n) <= int(e.soglia) else VERDE, font_m)

# ============================================================================ overlay
func _finestra(w: float, h: float, pw: float, ph: float, titolo: String, chiudi := true) -> Panel:
	var v := ColorRect.new()
	v.color = Color(0, 0, 0, 0.55)
	v.size = Vector2(w, h)
	radice.add_child(v)
	pw = minf(pw, w - 20)
	ph = minf(ph, h - 20)
	var p := _pan(radice, (w - pw) / 2, (h - ph) / 2, pw, ph, PANNELLO, ORO, 2, 14)
	_lab(p, 24, 12, pw - 160, titolo, 28, CREMA, font_t)
	if chiudi:
		_btn(p, pw - 130, 12, 110, 42, "Chiudi", func(): overlay = ""; sporco = true, BTN, 18)
	return p

func _overlay(w: float, h: float) -> void:
	match overlay:
		"decisione":
			_ov_decisione(w, h)
		"negozio":
			_ov_negozio(w, h)
		"impresa":
			_ov_impresa(w, h)
		"assembla":
			_ov_assembla(w, h, false)
		"carica":
			_ov_assembla(w, h, true)
		"manovra":
			_ov_manovra(w, h)
		"rileva":
			_ov_rileva(w, h)
		"luogo":
			_ov_luogo(w, h)
		"missione":
			_ov_missione(w, h)
		"componente":
			_ov_componente(w, h)
		"avanzamento":
			_ov_avanzamento(w, h)
		"diario":
			_ov_diario(w, h)
		"menu":
			_ov_menu(w, h)
		"fine":
			_ov_fine(w, h)
		"regole":
			_ov_regole(w, h)
		"pianificatore":
			_ov_pianificatore(w, h)

# ---------------------------------------------------------------- decisioni
func _ov_decisione(w: float, h: float) -> void:
	if richiesta.is_empty():
		overlay = ""
		return
	var r: Dictionary = richiesta.r
	var g := int(richiesta.g)
	var nome: String = R.S.giocatori[g].nome
	match r.tipo:
		"esito":
			var p := _finestra(w, h, 860, 520, "%s: %s" % [nome, r.get("contesto", "")], false)
			_img(p, 24, 70, 260, 420, Carte.esito(r.esito))
			var av: Dictionary = Dati.AVANZAMENTI[r.av]
			var cosa: String = "SUCCESSO" if r.esito == "S" else ("FALLIMENTO MINORE: " + av.minore if r.esito == "m" else "FALLIMENTO MAGGIORE: " + av.maggiore)
			_lab(p, 310, 80, 520, "Hai pescato da %s:" % av.nome, 20, GRIGIO)
			_lab(p, 310, 110, 520, cosa, 26, {"S": VERDE, "m": ORO, "M": ROSSO}[r.esito], font_t, HORIZONTAL_ALIGNMENT_LEFT, true)
			var spiega := ""
			if r.esito == "S":
				spiega = "Puoi pagare $10 per togliere questo successo dall'avanzamento: restano meno esiti da pescare (quando non ne resta nessuno, l'avanzamento riesce sempre). Altrimenti torna in mezzo agli altri."
			else:
				spiega = "Puoi pagare $5 per togliere questo fallimento dall'avanzamento, così non lo pescherai più. Quello che è successo adesso non cambia."
			if r.get("ultimo", false) and r.esito != "S":
				spiega += " È l'ultimo esito rimasto: se non lo togli resta scoperto e lo pescherai di nuovo."
			_lab(p, 310, 200, 520, spiega, 19, TESTO, null, HORIZONTAL_ALIGNMENT_LEFT, true)
			_lab(p, 310, 330, 520, "Hai $%d." % int(R.S.giocatori[g].soldi), 20, ORO, font_m)
			_btn(p, 310, 420, 250, 64, "Togli ($%d)" % int(r.costo), func(): _rispondi(true), BTN_OK, 22, int(R.S.giocatori[g].soldi) >= int(r.costo))
			_btn(p, 580, 420, 250, 64, "Lascialo" if r.esito != "S" else "Rimettilo", func(): _rispondi(false), BTN, 22)
		"danno":
			var v := R.veicolo(int(r.veicolo))
			var p := _finestra(w, h, 1100, 560, "%s: %s" % [nome, r.get("contesto", "")], false)
			_lab(p, 24, 64, 1050, "Scegli il componente che si danneggia (un astronauta diventa inabile). Tocca la carta.", 19, TESTO)
			var sc: Array = r.scelte
			var cw := 140.0
			var x := 24.0
			for id in sc:
				for c in v.get("comp", []):
					if int(c.id) == int(id):
						var cid := int(id)
						_carta(p, x, 110, cw, cw * 1.6, Carte.componente(c), func(): _rispondi(cid))
						_lab(p, x, 110 + cw * 1.6 + 4, cw, R.nome_comp(c), 15, GRIGIO, null, HORIZONTAL_ALIGNMENT_CENTER)
						x += cw + 10
		"rivela":
			var l: String = r.luogo
			var p := _finestra(w, h, 980, 560, "%s scopre %s" % [nome, Dati.NOMI_ESPLORABILI[l]], false)
			_img(p, 24, 70, 440, 440, Carte.luogo_carta(l, int(r.get("k", R.S.luoghi[l].carta))))
			var carta: Dictionary = r.carta
			_lab(p, 490, 80, 460, carta.get("testo", ""), 24, ORO, font_t, HORIZONTAL_ALIGNMENT_LEFT, true)
			var spiega := ""
			if r.get("obbligo", false):
				spiega = "Solo tu hai visto com'è questo luogo. Puoi rivelarlo a tutti (completi le missioni di esplorazione) oppure tenerlo segreto: in quel caso il tuo veicolo non dà più notizie di sé ed è perduto."
				if l == "suborbitale":
					spiega = "Se non riveli il volo suborbitale, le condizioni sono considerate fatali: gli astronauti a bordo muoiono."
			else:
				spiega = "Hai rilevato il luogo a distanza. Puoi rivelarlo a tutti oppure tenerlo per te: il veicolo è al sicuro in entrambi i casi."
			_lab(p, 490, 200, 460, spiega, 19, TESTO, null, HORIZONTAL_ALIGNMENT_LEFT, true)
			_btn(p, 490, 440, 220, 64, "Rivela a tutti", func(): _rispondi(true), BTN_OK, 21)
			_btn(p, 730, 440, 220, 64, "Tieni segreto", func(): _rispondi(false), BTN, 21)
		"spinta":
			var v := R.veicolo(int(r.veicolo))
			var p := _finestra(w, h, 1000, 520, "%s: spinta insufficiente" % nome, false)
			_lab(p, 24, 70, 950, "Mancano ancora %d di spinta. Puoi accendere altri razzi (tocca quelli da aggiungere) oppure rinunciare: il veicolo resta dov'è e i razzi già accesi sono persi." % int(r.mancano), 19, TESTO, null, HORIZONTAL_ALIGNMENT_LEFT, true)
			var x := 24.0
			for id in r.scelte:
				for c in v.get("comp", []):
					if int(c.id) == int(id):
						var cid := int(id)
						var ev := scelti.has(cid)
						_carta(p, x, 140, 120, 192, Carte.componente(c), func():
							if scelti.has(cid): scelti.erase(cid)
							else: scelti[cid] = true
							sporco = true, ev)
						x += 128
			_btn(p, 24, 420, 300, 60, "Accendi i selezionati", func(): var l := scelti.keys(); scelti = {}; _rispondi(l), BTN_OK, 20, not scelti.is_empty())
			_btn(p, 340, 420, 300, 60, "Rinuncia alla manovra", func(): scelti = {}; _rispondi([]), BTN, 20)
		"atterraggio_opz":
			var p := _finestra(w, h, 820, 360, "%s: atterraggio con i paracadute" % nome, false)
			_lab(p, 24, 70, 770, "L'atmosfera è abbastanza densa per atterrare con i paracadute, senza rischi. Puoi però mettere alla prova l'avanzamento Atterraggio (per collaudarlo e togliere esiti), rischiando danni al veicolo.", 19, TESTO, null, HORIZONTAL_ALIGNMENT_LEFT, true)
			_btn(p, 24, 260, 360, 64, "Paracadute (sicuro)", func(): _rispondi(false), BTN_OK, 20)
			_btn(p, 400, 260, 380, 64, "Prova l'Atterraggio", func(): _rispondi(true), BTN, 20)
		"esplora_caratt":
			var l: String = r.luogo
			var p := _finestra(w, h, 900, 460, "%s: esplorare %s?" % [nome, Dati.NOMI_ESPLORABILI.get(l, l)], false)
			_img(p, 24, 70, 220, 308, Carte.caratteristica(l, -1))
			_lab(p, 270, 80, 600, "Il veicolo è arrivato in un luogo già rivelato con posto per un'altra caratteristica (%d su %d). Puoi esplorarla: peschi una carta caratteristica (due se c'è un tuo pilota nel luogo) e ne applichi subito gli effetti, anche quelli pericolosi." % [R.caratt_presenti(l).size(), int(R.carta_luogo(l).get("nfeat", 0))], 19, TESTO, null, HORIZONTAL_ALIGNMENT_LEFT, true)
			_btn(p, 270, 360, 280, 64, "Esplora", func(): _rispondi(true), BTN_OK, 21)
			_btn(p, 570, 360, 280, 64, "Non ora", func(): _rispondi(false), BTN, 21)
		"scegli_caratt":
			var l: String = r.luogo
			var p := _finestra(w, h, 900, 600, "%s: il pilota aiuta l'esplorazione" % nome, false)
			_lab(p, 24, 64, 850, "Scegli quale caratteristica scoprire: l'altra torna in fondo al mazzetto. Tocca la carta.", 19, TESTO)
			var x := 60.0
			for k in r.scelte:
				var kk := int(k)
				_carta(p, x, 110, 330, 462, Carte.caratteristica(l, kk), func(): _rispondi(kk))
				x += 400
		"accetta_impresa":
			var p := _finestra(w, h, 820, 360, "%s: impresa congiunta" % nome, false)
			_lab(p, 24, 70, 770, "%s propone di formare l'impresa %s: a te andrebbero %d quote su dieci (gratis). Con una quota puoi usare i beni dell'impresa e commerciare con le agenzie che commerciano; a fine partita ricevi la tua parte dei suoi punti." % [R.S.giocatori[int(r.da)].nome, str(r.impresa).to_upper(), int(r.quote)], 19, TESTO, null, HORIZONTAL_ALIGNMENT_LEFT, true)
			_btn(p, 24, 260, 360, 64, "Accetta", func(): _rispondi(true), BTN_OK, 20)
			_btn(p, 400, 260, 380, 64, "Rifiuta", func(): _rispondi(false), BTN, 20)
		"costruisci":
			var p := _finestra(w, h, 820, 360, "%s: montare l'habitat di superficie?" % nome, false)
			_lab(p, 24, 70, 770, "Un meccanico in salute può montare ora l'habitat di superficie: diventa un habitat da 20 posti schermato dalla radiazione, ma non potrà più muoversi da qui.", 19, TESTO, null, HORIZONTAL_ALIGNMENT_LEFT, true)
			_btn(p, 24, 260, 360, 64, "Monta l'habitat", func(): _rispondi(true), BTN_OK, 20)
			_btn(p, 400, 260, 380, 64, "Non ancora", func(): _rispondi(false), BTN, 20)
		_:
			var p := _finestra(w, h, 600, 300, "Decisione", false)
			_btn(p, 24, 200, 200, 60, "Ok", func(): _rispondi(R._default(r)), BTN_OK, 20)

# ---------------------------------------------------------------- negozio e assemblaggio
func _ov_negozio(w: float, h: float) -> void:
	var g := vista_g
	var pl: Dictionary = R.S.giocatori[g]
	var p := _finestra(w, h, 1500, 900, "NEGOZIO  ·  hai $%d" % int(pl.soldi))
	_lab(p, 24, 58, 1400, "Tocca una carta per comprarla: va nel magazzino sulla Terra. Le carte spente richiedono un avanzamento che non hai.", 17, GRIGIO)
	var pw: float = minf(1500, w - 20)
	var ph: float = minf(900, h - 20)
	var voci: Array = Dati.negozio().filter(func(t): return t != "astronauta")
	# gli astronauti sono carte come le altre: si sceglie la specialità
	var abilita := ["pilota", "medico", "meccanico"]
	if Dati.attiva("op"):
		abilita.append("scienziato")
	var tutte: Array = voci + abilita.map(func(a): return "ab:" + a)
	var cols := 7 if tutte.size() <= 14 else (8 if tutte.size() <= 24 else 10)
	var righe: int = int(ceil(tutte.size() / float(cols)))
	var cw: float = minf((pw - 48 - (cols - 1) * 10) / cols, ((ph - 120) / righe - 30) / 1.6)
	var ch := cw * 1.6
	var y0 := 96.0
	var gx: float = (pw - (cols * cw + (cols - 1) * 10)) / 2.0
	for k in tutte.size():
		var t: String = tutte[k]
		var x := gx + (k % cols) * (cw + 10)
		var y := y0 + (k / cols) * (ch + 30)
		if t.begins_with("ab:"):
			var abb := t.substr(3)
			var m_ast := R.puo_comprare(g, "astronauta")
			_carta(p, x, y, cw, ch, Carte.astronauta_abilita(abb), func(): comando({"t": "compra", "c": "astronauta", "ab": abb}, g), false, m_ast != "" and m_ast != "soldi insufficienti")
			_lab(p, x, y + ch + 2, cw, "%s · $5" % abb.capitalize(), 15, CREMA if m_ast == "" else GRIGIO, font_m, HORIZONTAL_ALIGNMENT_CENTER)
			continue
		var info: Dictionary = Dati.COMPONENTI[t]
		var motivo := R.puo_comprare(g, t)
		_carta(p, x, y, cw, ch, Carte.tipo(t), func(): comando({"t": "compra", "c": t}, g), false, motivo != "" and motivo != "soldi insufficienti")
		var quanti := 0
		for c in pl.magazzino:
			if c.t == t:
				quanti += 1
		_lab(p, x, y + ch + 2, cw, "$%d%s" % [int(info.costo), ("  ·  hai %d" % quanti) if quanti > 0 else ""] if motivo == "" or motivo == "soldi insufficienti" else motivo, 15, CREMA if motivo == "" else GRIGIO, font_m, HORIZONTAL_ALIGNMENT_CENTER)

func _ov_assembla(w: float, h: float, carica: bool) -> void:
	var g := vista_g
	var pl: Dictionary = R.S.giocatori[g]
	var p := _finestra(w, h, 1500, 820, "CARICA SUL VEICOLO" if carica else "ASSEMBLA UN VEICOLO SULLA TERRA")
	_lab(p, 24, 58, 1400, "Tocca i componenti da mettere sul veicolo. Servono abbastanza posti nelle capsule per gli astronauti a bordo.", 17, GRIGIO)
	var pw: float = minf(1500, w - 20)
	var cw := 104.0
	var ch := cw * 1.6
	var cols: int = int((pw - 48) / (cw + 8))
	var massa := 0
	var ast := 0
	var post := 0
	for k in pl.magazzino.size():
		var c: Dictionary = pl.magazzino[k]
		var cid := int(c.id)
		var x: float = 24 + (k % cols) * (cw + 8)
		var y: float = 96 + (k / cols) * (ch + 10)
		if y + ch > 680:
			break
		var ev := scelti.has(cid)
		if ev:
			massa += int(Dati.COMPONENTI[c.t].massa)
			if c.t == "astronauta":
				ast += 1
			post += int(Dati.COMPONENTI[c.t].get("posti", 0))
		_carta(p, x, y, cw, ch, Carte.componente(c), func():
			if scelti.has(cid): scelti.erase(cid)
			else: scelti[cid] = true
			sporco = true, ev)
	var v := R.veicolo(int(od.get("v", -1)))
	if carica and not v.is_empty():
		massa += R.massa(v)
		ast += R.astronauti(v).size()
		post += R.posti(v)
	_lab(p, 24, 700, 900, "Massa totale %d  ·  astronauti %d su %d posti" % [massa, ast, post], 21, ORO if ast <= post else ROSSO, font_m)
	_btn(p, 24 + 940, 690, 220, 54, "Tutti", func():
		for c in pl.magazzino:
			scelti[int(c.id)] = true
		sporco = true, BTN, 18)
	var ok := not scelti.is_empty() and ast <= post
	if carica:
		_btn(p, pw - 320, 690, 290, 54, "Carica", func(): comando({"t": "carica", "v": int(od.v), "ids": scelti.keys()}, g); scelti = {}; overlay = "", BTN_OK, 21, ok)
	else:
		_btn(p, pw - 320, 690, 290, 54, "Assembla", func(): comando({"t": "assembla", "ids": scelti.keys()}, g); scelti = {}; overlay = "", BTN_OK, 21, ok)

# ---------------------------------------------------------------- manovra
func _apri_manovra(v: Dictionary) -> void:
	overlay = "manovra"
	var dest_ok := {}
	for m in Dati.manovre_di(v.luogo):
		dest_ok[Dati.chiave(m)] = {"anni": int(m.get("anni", 0)), "ok": R.motivo_manovra(m) == ""}
	od = {"v": int(v.id), "dest": "", "anni": 0, "razzi": [], "dest_ok": dest_ok}
	var ev := {}
	for k in dest_ok:
		if dest_ok[k].ok:
			ev[Dati.dest_di(k)] = AZZURRO
	sel_luogo = v.luogo
	mappa.sel_luogo = v.luogo
	mappa.evidenziati = ev
	_cambiato()

func _chiudi_manovra() -> void:
	overlay = ""
	mappa.evidenziati = {}
	_cambiato()

func _testo_rischi(m: Dictionary) -> String:
	var l := []
	var nomi := {"rad": "radiazione solare", "atm": "ingresso in atmosfera", "att": "atterraggio", "att?": "atterraggio facoltativo", "aero": "aerofrenata"}
	for r in m.get("rischi", []):
		l.append(nomi.get(r, "esplorazione: " + Dati.NOMI_ESPLORABILI.get(r.substr(4), r)))
	for r in m.get("arrivo", []):
		l.append("all'arrivo " + nomi.get(r, "esplorazione: " + Dati.NOMI_ESPLORABILI.get(r.substr(4), r)))
	return ", ".join(l)

func _ov_manovra(w: float, h: float) -> void:
	var v := R.veicolo(int(od.v))
	if v.is_empty():
		_chiudi_manovra()
		return
	var g := int(v.g)
	var manovre: Array = Dati.manovre_di(v.luogo)
	# al massimo 5 destinazioni per riga, così le scritte restano leggibili
	var per_riga: int = mini(5, maxi(1, manovre.size()))
	var righe: int = int(ceil(manovre.size() / float(per_riga)))
	var pw: float = minf(1180, w - 20)
	var ph: float = minf(470 + (righe - 1) * 72, h - 20)
	# finestra in basso, così il tavolo resta visibile per scegliere la destinazione
	var p := _pan(radice, (w - pw) / 2, h - ph - 10, pw, ph, PANNELLO, ORO, 2, 14)
	_lab(p, 24, 10, pw - 200, "MANOVRA da %s" % Dati.nome_luogo(v.luogo), 26, CREMA, font_t)
	_btn(p, pw - 140, 12, 120, 42, "Annulla", _chiudi_manovra, BTN, 18)
	# destinazioni
	var y := 62.0
	var bw: float = (pw - 48 - (per_riga - 1) * 8) / float(per_riga)
	for k in manovre.size():
		var m: Dictionary = manovre[k]
		var l: String = m.a
		var kk := Dati.chiave(m)
		var motivo := R.motivo_manovra(m)
		var sotto := "automatica" if m.get("auto", false) else "diff. %d%s" % [int(m.get("diff", 0)), (" · " + _anni(int(m.anni))) if int(m.get("anni", 0)) > 0 else ""]
		if m.get("aero", false):
			sotto += " · aerofrenata"
		if m.has("fionda"):
			sotto += " · fionda" if motivo == "" else " · fionda: non nel %d" % int(R.S.anno)
		var bx := 24 + (k % per_riga) * (bw + 8)
		var byy := y + (k / per_riga) * 72
		var b := _btn(p, bx, byy, bw, 64, "", func(): od.dest = kk; od.anni = int(m.get("anni", 0)); od.razzi = []; sporco = true, BTN_OK if od.dest == kk else BTN, 16, motivo == "")
		_lab(b, 6, 6, bw - 12, Dati.nome_luogo(l), 17, CREMA if motivo == "" else GRIGIO, font_m, HORIZONTAL_ALIGNMENT_CENTER)
		_lab(b, 6, 34, bw - 12, sotto, 14, GRIGIO, null, HORIZONTAL_ALIGNMENT_CENTER)
	y += righe * 72 + 4
	if od.dest == "":
		_lab(p, 24, y, pw - 48, "Scegli la destinazione (anche toccando la carta sul tavolo).", 19, GRIGIO)
		return
	var m := Dati.manovra(v.luogo, od.dest)
	var opz := R.opzioni_tempo(m)
	var diff := int(m.get("diff", 0))
	for o in opz:
		if int(o.anni) == int(od.anni):
			diff = int(o.diff)
	if m.get("auto", false):
		diff = 0
	# durata
	if opz.size() > 1:
		_lab(p, 24, y + 10, 120, "Durata:", 18, CREMA, font_m)
		var ox := 120.0
		for o in opz:
			var oo: Dictionary = o
			var tt := "%d anni" % int(o.anni) if int(o.anni) != 1 else "1 anno"
			if int(o.anni) == 0:
				tt = "subito"
			_btn(p, ox, y, 130, 42, "%s · d%d" % [tt, int(o.diff)], func(): od.anni = int(oo.anni); od.razzi = []; sporco = true, BTN_OK if int(od.anni) == int(o.anni) else BTN, 15)
			ox += 136
			if ox > pw - 150:
				break
		y += 52
	var massa := R.massa(v)
	var serve := massa * diff
	var rischi := _testo_rischi(m)
	_lab(p, 24, y, pw - 48, "Massa %d × difficoltà %d = spinta richiesta %d%s" % [massa, diff, serve, ("   ·   rischi: " + rischi) if rischi != "" else ""], 20, ORO, font_m, HORIZONTAL_ALIGNMENT_LEFT, true)
	y += 56
	# razzi da accendere
	var spinta := 0
	var cw := 92.0
	var ch := cw * 1.6
	var x := 24.0
	for c in v.comp:
		var info := R.comp_info(c)
		var tipo: String = info.get("tipo", "")
		if tipo != "razzo" and tipo != "ionico":
			continue
		var cid := int(c.id)
		var usabile: bool = not c.get("d", false) and (tipo == "razzo" or (int(od.anni) >= 1 and int(c.get("usato", 0)) != int(R.S.anno)))
		var ev: bool = od.razzi.has(cid)
		if ev:
			spinta += int(info.spinta) * (int(od.anni) if tipo == "ionico" else 1)
		_carta(p, x, y, cw, ch, Carte.componente(c), func():
			if not usabile:
				return
			if od.razzi.has(cid): od.razzi.erase(cid)
			else: od.razzi.append(cid)
			sporco = true, ev, not usabile)
		var pr := R.prob_successo(g, info.get("req", ""))
		var n_es := R.esiti_su(g, info.get("req", ""))
		_lab(p, x, y + ch, cw, ("%d" % int(info.spinta)) + (" ×%d" % int(od.anni) if tipo == "ionico" else "") + ("  ·  %d es." % n_es if n_es > 0 else ""), 14, CREMA, font_m, HORIZONTAL_ALIGNMENT_CENTER)
		x += cw + 6
		if x > pw - cw - 24:
			break
	y += ch + 28
	var ok := spinta >= serve or diff == 0
	_lab(p, 24, y, pw * 0.5, "Spinta scelta: %d su %d" % [spinta, serve], 22, VERDE if ok else ROSSO, font_t)
	_btn(p, pw * 0.5, y - 6, 200, 50, "Suggerisci", func(): od.razzi = _suggerisci(v, serve, int(od.anni)); sporco = true, BTN, 18, diff > 0)
	_btn(p, pw - 300, y - 6, 276, 50, "Accendi i motori" if diff > 0 else "Vai", func():
		var a := {"t": "manovra", "v": int(v.id), "dest": od.dest, "anni": int(od.anni), "razzi": od.razzi.duplicate()}
		_chiudi_manovra()
		comando(a, g), BTN_OK, 21, ok)

## combinazione di razzi a bordo con meno spinta sprecata (i più piccoli prima)
func _suggerisci(v: Dictionary, serve: int, anni: int) -> Array:
	var lim := {}
	for c in v.comp:
		if c.t in Dati.RAZZI and not c.get("d", false):
			lim[c.t] = int(lim.get(c.t, 0)) + 1
	var ionica := 0
	var ioni := []
	if anni >= 1:
		for c in v.comp:
			if c.t == "ionico" and not c.get("d", false) and int(c.get("usato", 0)) != int(R.S.anno):
				ionica += int(Dati.COMPONENTI.ionico.spinta) * anni
				ioni.append(int(c.id))
	var resto := maxi(0, serve - ionica)
	var ids: Array = ioni.duplicate() if ionica > 0 else []
	if resto == 0:
		return ids
	var comb := IA.new(R, int(v.g))._comb_bordo(1, resto, lim)
	if comb.is_empty():
		return ids
	for c in v.comp:
		if c.t in Dati.RAZZI and not c.get("d", false) and int(comb.get(c.t, 0)) > 0:
			comb[c.t] = int(comb[c.t]) - 1
			ids.append(int(c.id))
	return ids

func _ov_rileva(w: float, h: float) -> void:
	var v := R.veicolo(int(od.v))
	var lista := R.rilevabili(v)
	var pw: float = clampf(48 + lista.size() * 196, 900, w - 20)
	var lato: float = minf(180, (pw - 48) / maxf(1, lista.size()) - 16)
	var p := _finestra(w, h, pw, 420, "RILEVAMENTO")
	var galileo := false
	for c in R.rilevatori(v):
		if c.t == "galileo":
			galileo = true
	_lab(p, 24, 64, pw - 48, "Da qui puoi osservare questi luoghi. Si pesca un esito da Rilevamento: se riesce guardi la carta e decidi se rivelarla a tutti. Ogni sonda o capsula rileva una volta per turno." + (" A bordo c'è una sonda Galileo: il rilevamento è avanzato." if galileo else ""), 18, TESTO, null, HORIZONTAL_ALIGNMENT_LEFT, true)
	var x := 24.0
	for l in lista:
		var ll: String = l
		_carta(p, x, 140, lato, lato, Carte.luogo(R, l), func(): overlay = ""; comando({"t": "rileva", "v": int(v.id), "l": ll}, int(v.g)))
		_lab(p, x, 144 + lato, lato, Dati.NOMI_ESPLORABILI[l], 16, CREMA, font_m, HORIZONTAL_ALIGNMENT_CENTER)
		x += lato + 16

# ---------------------------------------------------------------- informazioni sulle carte
func _ov_luogo(w: float, h: float) -> void:
	var l: String = od.l
	var p := _finestra(w, h, 1240, 760, Dati.nome_luogo(l).to_upper())
	_img(p, 24, 70, 560, 560, Carte.luogo(R, l))
	var t := ""
	var info: Dictionary = Dati.LUOGHI.get(l, {})
	if info.has("note"):
		t += "[b]Regole del luogo:[/b] %s\n\n" % info.note
	if Dati.e_esplorabile(l):
		if R.rivelato(l):
			t += "[b]Esplorato:[/b] %s\n\n" % R.carta_luogo(l).testo
		else:
			t += "[b]Inesplorato.[/b] Nessuno sa ancora com'è: lo scopre il primo veicolo che ci arriva (o un rilevamento a distanza).\n\n"
			if not ospite and R.conosce(vista_g, l) and tipo_g(vista_g) == "umano" and _umani_locali() == 1:
				t += "[color=#e8b44a]Tu sai cosa c'è: %s[/color]\n\n" % R.carta_luogo(l).testo
	if l == "radiazione" and not R.rivelato(l):
		t += "La radiazione solare colpisce gli astronauti nei viaggi lunghi: un dado per astronauta, inabile se esce un numero fino a livello × anni.\n\n"
	var mv: Array = Dati.manovre_di(l)
	if info.has("fine_anno"):
		t += "[b]Pericolo di fine anno:[/b] ogni veicolo qui (anche con clessidre) affronta %s.\n\n" % _testo_rischi({"rischi": info.fine_anno})
	if info.has("ril"):
		t += "[b]Telescopio:[/b] da qui si rilevano anche %s.\n\n" % ", ".join(info.ril.map(func(x): return Dati.NOMI_ESPLORABILI.get(x, x)))
	if not mv.is_empty():
		t += "[b]Manovre da qui:[/b]\n"
		for m in mv:
			var riga := "• %s: " % Dati.nome_luogo(m.a)
			if m.get("auto", false):
				riga += "automatica a fine turno"
			else:
				riga += "difficoltà %d" % int(m.get("diff", 0))
				if int(m.get("anni", 0)) > 0:
					riga += ", " + _anni(int(m.anni))
				elif m.get("opz", false):
					riga += ", anni facoltativi"
				if m.get("aero", false):
					riga += ", con aerofrenata"
				if m.has("fionda"):
					riga += ", fionda verso %s (anni esatti, solo negli anni del calendario)" % Dati.NOMI_FIONDE[m.fionda]
			var rs := _testo_rischi(m)
			if rs != "":
				riga += " (" + rs + ")"
			t += riga + "\n"
	var qui: Array = R.S.veicoli.filter(func(x): return x.luogo == l)
	if not qui.is_empty():
		t += "\n[b]Veicoli qui:[/b] "
		t += ", ".join(qui.map(func(x): return "%s (massa %d)" % [Carte.nome_agenzia(R.S.giocatori[int(x.g)].agenzia), R.massa(x)]))
	_rtl(p, 610, 70, 600, 660, t, 18)

func _anni(n: int) -> String:
	return "1 anno" if n == 1 else "%d anni" % n

func _umani_locali() -> int:
	var n := 0
	for i in R.S.giocatori.size():
		if tipo_g(i) == "umano":
			n += 1
	return n

func _ov_missione(w: float, h: float) -> void:
	var m := Dati.missione(od.m)
	var p := _finestra(w, h, 980, 700, m.nome.to_upper())
	_img(p, 24, 70, 380, 590, Carte.missione(od.m))
	var liv: String = m.livello
	if liv == "op":
		liv = "di Outer Planets" + ("" if m.gruppo == "nonesp" else " (esplorabile: %s)" % Dati.NOMI_ESPLORABILI.get(m.gruppo, m.gruppo))
	var t := "[b]%d punti[/b]  ·  missione %s\n\n%s.\n\n" % [int(m.punti), liv, m.testo]
	match m.tipo:
		"spazio":
			t += "Basta una sonda o una capsula integra in qualunque luogo fuori dalla Terra, anche il volo suborbitale."
		"luogo":
			t += "La sonda o la capsula deve arrivare integra e restare integra dopo i rischi del luogo."
		"rivela":
			if m.has("luoghi"):
				t += "La completa chi rivela l'ultimo dei luoghi della serie (gli altri possono averli rivelati altre agenzie)."
			else:
				t += "La completa chi rivela per primo la carta del luogo a tutti: arrivandoci o con il rilevamento a distanza."
		"galileo":
			t += "La completa la prima agenzia che rileva il luogo con una sonda Galileo integra, anche se il luogo è già stato rivelato."
		"esploratore":
			t += "Serve un veicolo nel luogo fatto soltanto di un carico esploratore integro (se c'è altro a bordo prima si separa): lo lanci e la missione è tua."
		"campione":
			t += "Un veicolo con una sonda, una capsula o un astronauta in salute raccoglie il campione sul posto; il campione deve tornare sulla Terra. Le sonde attraversano l'atmosfera senza danni, le capsule no."
			if Dati.attiva("op"):
				t += " Con Outer Planets basta anche avere il campione a bordo dello stesso veicolo di uno scienziato in salute."
		"uomo":
			t += "L'astronauta deve arrivare nel luogo e tornare vivo sulla Terra (anche inabile)."
		"stazione":
			t += "Si controlla all'inizio dell'anno: l'astronauta deve essere vivo nel luogo (o nello spazio). Servono supporto vitale e rifornimenti per superare la fine dell'anno."
		"vita":
			t += "Si completa portando sulla Terra un campione di un luogo che si è rivelato abitato" + (" (o portandolo a uno scienziato)." if Dati.attiva("op") else ".")
	t += "\n\nQuando un'agenzia completa una missione, tutte le altre ricevono $10 per l'anno in corso."
	_rtl(p, 430, 80, 520, 580, t, 19)

func _ov_componente(w: float, h: float) -> void:
	var c: Dictionary = od.c
	var info := R.comp_info(c)
	var p := _finestra(w, h, 900, 640, R.nome_comp(c).to_upper())
	_img(p, 24, 70, 340, 544, Carte.componente(c))
	var t := ""
	match info.get("tipo", ""):
		"razzo":
			t = "Razzo. Massa %d, spinta %d, costo $%d. Si accende una volta sola e poi si stacca. Richiede l'avanzamento %s." % [int(info.massa), int(info.spinta), int(info.costo), Dati.AVANZAMENTI[info.req].nome]
		"ionico":
			t = "Propulsore ionico. Massa 1. Dà 5 di spinta per ogni anno di viaggio e si può riusare; si usa solo nelle manovre che durano almeno un anno, una volta per anno."
		"sonda":
			if c.t == "galileo":
				t = "Sonda Galileo (Outer Planets). Massa 2, costo $5, richiede Rilevamento. È una sonda a tutti gli effetti, con strumenti avanzati: il suo rilevamento completa le missioni di rilevamento avanzato e dall'orbita di Saturno può raccogliere un campione dai geyser di Encelado. È schermata: la radiazione la colpisce con un punto in meno."
			else:
				t = "Sonda. Massa 1, costo $2. Basta per le missioni con sonde, per i rilevamenti e per raccogliere campioni. Attraversa l'atmosfera senza bruciare."
		"esploratore":
			t = "Carico esploratore (Outer Planets). Massa 1, costo $3, richiede Rendezvous. Un veicolo monouso per ambienti insoliti: quando un veicolo fatto solo di un esploratore integro è nel luogo giusto lo lanci e completi la missione dell'esploratore. Non è una sonda."
		"capsula":
			t = "Capsula. Massa %d, %d posti, costo $%d.%s%s Richiede %s." % [int(info.massa), int(info.posti), int(info.costo), " Ha lo scudo termico: rientra nell'atmosfera pescando da Rientro." if info.get("scudo", false) else " Senza scudo termico: brucia nell'atmosfera.", " Riduce di 1 la radiazione solare." if info.has("schermo") else "", Dati.AVANZAMENTI[info.req].nome]
		"rifornimenti":
			t = "Rifornimenti (%d unità, massa %d). Ogni unità nutre fino a 5 astronauti per un anno fuori dalla Terra; un meccanico ne consuma una per riparare il veicolo." % [int(info.unita), int(info.massa)]
		"astronauta":
			t = "%s, astronauta. Massa 0, costo $5.\n\n%s" % [c.get("n", ""), Dati.ABILITA.get(c.get("ab", ""), "")]
			if c.get("d", false):
				t += "\n\nINABILE: va curato da un medico prima della fine dell'anno, altrimenti muore (sulla Terra guarisce da solo)."
		"campione":
			t = "Campione di %s, massa 1. Portalo sulla Terra per le missioni con campione." % Dati.NOMI_ESPLORABILI.get(c.get("c", ""), "")
	if c.get("d", false) and info.get("tipo", "") != "astronauta":
		t += "\n\nDANNEGGIATO: non funziona. Si ripara gratis sulla Terra a fine anno, o con un meccanico e un rifornimento."
	_lab(p, 390, 80, 480, t, 20, TESTO, null, HORIZONTAL_ALIGNMENT_LEFT, true)

func _ov_avanzamento(w: float, h: float) -> void:
	var av: String = od.av
	var a: Dictionary = Dati.AVANZAMENTI[av]
	var g := int(od.g)
	var p := _finestra(w, h, 1100, 620, a.nome.to_upper())
	_img(p, 24, 70, 520, 336, Carte.avanzamento(av))
	var t := "Si pesca un esito quando %s.\n\nSuccesso: funziona.\nFallimento minore: %s.\nFallimento maggiore: %s.\n\nSi ricerca con $%d e si parte con %d esiti coperti. Ogni volta che ne peschi uno puoi pagare per toglierlo ($5 un fallimento, $10 un successo). Senza esiti l'avanzamento riesce sempre." % [a.quando, a.minore, a.maggiore, R.costo_ricerca(av), int(a.esiti)]
	if a.has("prereq"):
		t += "\n\nPrima serve %s." % ", ".join(a.prereq.map(func(x): return Dati.AVANZAMENTI[x].nome))
	if R.ha_av(g, av):
		t += "\n\nOra ci sono %d esiti sulla carta." % R.esiti_su(g, av)
	_lab(p, 570, 80, 500, t, 19, TESTO, null, HORIZONTAL_ALIGNMENT_LEFT, true)
	if _posso(g) and not R.ha_av(g, av):
		var mt := R.motivo_ricerca(g, av)
		_btn(p, 24, 440, 400, 60, ("Ricerca ($%d)" % R.costo_ricerca(av)) if mt == "" else mt, func(): overlay = ""; comando({"t": "ricerca", "av": av}, g), BTN_OK, 20, mt == "")

func _ov_diario(w: float, h: float) -> void:
	var p := _finestra(w, h, 1200, 880, "DIARIO DELLA PARTITA")
	var dia: Array = R.S.diario
	var righe := dia.slice(maxi(0, dia.size() - 32))
	var t := ""
	for d in righe:
		t += "[color=#a79f8f]%d[/color]  %s\n" % [int(d.a), d.t]
	_rtl(p, 24, 70, 1150, 790, t, 17)

func _ov_menu(w: float, h: float) -> void:
	var p := _finestra(w, h, 560, 520, "MENU")
	var y := 80.0
	_btn(p, 40, y, 480, 56, "Torna alla partita", func(): overlay = ""; sporco = true, BTN_OK, 20)
	y += 70
	_btn(p, 40, y, 480, 56, "Schermo intero", func(): rete.schermo_intero(), BTN, 20)
	y += 70
	_btn(p, 40, y, 480, 56, "Partita veloce: %s" % ("sì" if veloce else "no"), func(): veloce = not veloce; sporco = true, BTN, 20)
	y += 70
	_btn(p, 40, y, 480, 56, "Esci al menu principale (la partita resta salvata)", func(): overlay = ""; schermo = "menu"; sporco = true, BTN, 18)
	y += 70
	if rete.web and not ospite and rete.codice == "":
		_btn(p, 40, y, 480, 56, "Apri la stanza online (telefoni e casa)", func():
			overlay = ""
			rete.avvia("")
			sporco = true, BTN, 18)
	elif rete.codice != "":
		_lab(p, 40, y + 10, 480, "Stanza online: %s" % rete.codice, 22, ORO, font_t)

func _ov_fine(w: float, h: float) -> void:
	var p := _finestra(w, h, 900, 640, "FINE DELLA PARTITA")
	var ord := range(R.S.giocatori.size())
	ord.sort_custom(func(a, b): return R.punti(a) > R.punti(b))
	var y := 80.0
	if R.S.giocatori.size() == 1:
		var resto := R.punti_restanti()
		_lab(p, 30, y, 840, ("VITTORIA! " if R.S.vincitore == 0 else "Sconfitta. ") + "Hai %s punti; le missioni non compiute ne valgono %s." % [Regole.testo_punti(R.punti(0)), Regole.testo_punti(resto)], 24, ORO, font_t, HORIZONTAL_ALIGNMENT_LEFT, true)
		y += 80
	for i in ord:
		var g: Dictionary = R.S.giocatori[i]
		var r := _pan(p, 30, y, 840, 70, PANNELLO2, Carte.colore(g.agenzia), 2, 8)
		_lab(r, 16, 8, 600, "%s · %s" % [Carte.nome_agenzia(g.agenzia), g.nome], 24, CREMA, font_t)
		_lab(r, 16, 40, 700, ", ".join(g.missioni.map(func(m): return Dati.missione(m).nome)) + ("   (caduti: %d, -%d)" % [g.morti.size(), 2 * g.morti.size()] if g.morti.size() > 0 else ""), 15, GRIGIO)
		_lab(r, 700, 10, 120, Regole.testo_punti(R.punti(i)), 40, ORO, font_t, HORIZONTAL_ALIGNMENT_RIGHT)
		y += 80
	_btn(p, 30, 560, 300, 56, "Menu principale", func(): overlay = ""; schermo = "menu"; sporco = true, BTN, 20)

func _ov_regole(w: float, h: float) -> void:
	var p := _finestra(w, h, 1300, 920, "REGOLAMENTO")
	var pagine := Regolamento.PAGINE
	pagina_regole = clampi(pagina_regole, 0, pagine.size() - 1)
	# indice a sinistra
	var y := 70.0
	var ih: float = minf(40.0, (minf(920, h - 20) - 90) / pagine.size())
	for k in pagine.size():
		var kk := k
		_btn(p, 20, y, 300, ih - 4, pagine[k][0], func(): pagina_regole = kk; sporco = true, BTN_OK if k == pagina_regole else BTN, 15)
		y += ih
	_rtl(p, 340, 70, minf(1300, w - 20) - 370, minf(920, h - 20) - 90, pagine[pagina_regole][1], 18)

# ---------------------------------------------------------------- pianificatore
const DEST_PIANO := ["suborbitale", "orbita_terrestre", "orbita_lunare", "luna", "sorvolo_marte", "orbita_marte", "marte", "phobos", "sorvolo_venere", "orbita_venere", "venere", "cerere", "sorvolo_mercurio", "orbita_mercurio", "mercurio"]

func _ov_pianificatore(w: float, h: float) -> void:
	var p := _finestra(w, h, 1440, 900, "PIANIFICATORE DI MISSIONI")
	var pw: float = minf(1440, w - 20)
	_lab(p, 24, 58, pw - 48, "Come nel capitolo «Pianificare le missioni»: scegli destinazione e carico, il programma calcola a ritroso i razzi di ogni stadio (i più economici fra quelli che esistono).", 17, GRIGIO, null, HORIZONTAL_ALIGNMENT_LEFT, true)
	var y := 100.0
	var x := 24.0
	for l in DEST_PIANO:
		var ll: String = l
		var bw := 128.0
		if x + bw > pw - 24:
			x = 24.0
			y += 44
		_btn(p, x, y, bw, 38, Dati.nome_luogo(l), func(): od.dest = ll; sporco = true, BTN_OK if od.dest == l else BTN, 13)
		x += bw + 6
	y += 52
	_btn(p, 24, y, 260, 40, "Ritorno sulla Terra: %s" % ("sì" if od.ritorno else "no"), func(): od.ritorno = not od.ritorno; sporco = true, BTN, 16)
	x = 300.0
	for t in ["sonda", "vostok", "eagle", "apollo", "aldrin", "astronauta", "rifornimenti"]:
		var tt: String = t
		var n := int(od.carico.get(t, 0))
		_btn(p, x, y, 140, 40, "%s: %d" % [Dati.COMPONENTI[t].nome, n], func(): od.carico[tt] = (int(od.carico.get(tt, 0)) + 1) % 4; sporco = true, BTN_OK if n > 0 else BTN, 14)
		x += 146
	y += 56
	var carico := []
	for t in od.carico:
		for k in int(od.carico[t]):
			carico.append(t)
	if carico.is_empty():
		_lab(p, 24, y, 800, "Scegli almeno un componente da portare.", 18, GRIGIO)
		return
	var ia := IA.new(R, vista_g)
	var piano := ia._p_viaggio(carico, od.dest, od.ritorno, [], false)
	if piano.is_empty():
		_lab(p, 24, y, 800, "Nessun piano possibile.", 18, ROSSO)
		return
	var t := "[b]Percorso e stadi[/b] (dal primo all'ultimo)\n"
	var tot := {}
	for i in piano.manovre.size():
		var m: Dictionary = piano.manovre[i]
		var st: Dictionary = piano.stadi[i]
		var razzi := []
		for r in st:
			razzi.append("%d %s" % [int(st[r]), Dati.COMPONENTI[r].nome])
			tot[r] = int(tot.get(r, 0)) + int(st[r])
		t += "• %s → %s  (diff. %s%s)  carico utile %d:  %s\n" % [Dati.nome_luogo(m.da), Dati.nome_luogo(m.a), str(m.get("diff", 0)) if not m.get("auto", false) else "auto", (", " + _anni(int(m.anni))) if int(m.get("anni", 0)) > 0 else "", int(piano.carichi[i]), ", ".join(razzi) if not razzi.is_empty() else "nessun razzo"]
	t += "\n[b]Da comprare:[/b] "
	var lista := []
	for r in tot:
		lista.append("%d %s" % [int(tot[r]), Dati.COMPONENTI[r].nome])
	t += ", ".join(lista) + " più il carico.\n"
	t += "[b]Costo dei componenti:[/b] $%d   ·   [b]avanzamenti necessari:[/b] %s   ·   [b]durata:[/b] %s" % [int(piano.costo), ", ".join(piano.avanzamenti.map(func(a): return Dati.AVANZAMENTI[a].nome)), _anni(int(piano.anni))]
	t += "\n\nAttenzione: il calcolo non tiene conto dei razzi che possono guastarsi (conviene un razzo di riserva) né dei rifornimenti per gli anni fuori dalla Terra."
	_rtl(p, 24, y, pw - 48, minf(900, h - 20) - y - 20, t, 18)

# ============================================================================ tutorial
func _avvia_tutorial() -> void:
	posti_cfg = [{"nome": "Direttore", "tipo": "umano", "agenzia": "nasa"}, {"nome": "Sergej", "tipo": "ia", "agenzia": "okb"}]
	difficolta = "normale"
	_nuovo_motore()
	R.nuova_partita([{"nome": "Direttore", "tipo": "umano", "agenzia": "nasa", "slot": 0}, {"nome": "Sergej", "tipo": "ia", "agenzia": "okb", "slot": 1}], "normale", 1957)
	Tutorial.prepara(R)
	_crea_ia()
	tutorial = true
	tut_passo = 0
	_inizia_partita()

func _tut_dopo(a: Dictionary) -> void:
	if tut_passo < Tutorial.PASSI.size() and Tutorial.compiuto(R, tut_passo, a):
		tut_passo += 1
		sporco = true

func _tutorial_box(w: float, h: float) -> void:
	if tut_passo >= Tutorial.PASSI.size():
		return
	var passo: Dictionary = Tutorial.PASSI[tut_passo]
	var bw := 560.0
	var bh := 300.0
	var p := _pan(radice, 340, h - 236 - bh - 10, bw, bh, Color(0.1, 0.14, 0.08, 0.96), VERDE, 2, 12)
	_lab(p, 16, 10, bw - 32, "TUTORIAL %d/%d · %s" % [tut_passo + 1, Tutorial.PASSI.size(), passo.titolo], 19, VERDE, font_t)
	_rtl(p, 16, 46, bw - 32, bh - 110, passo.testo, 17)
	if passo.get("avanti", false):
		_btn(p, bw - 170, bh - 56, 150, 44, "Avanti", func(): tut_passo += 1; sporco = true, BTN_VERDE, 18, true, VERDE)
	_btn(p, 16, bh - 56, 150, 44, "Esci", func(): tutorial = false; sporco = true, BTN, 16)

# ============================================================================ prove automatiche (screenshot)
func _prova(cosa: String) -> void:
	veloce = true
	match cosa:
		"menu":
			pass
		"nuova":
			schermo = "nuova"
		"partita", "negozio", "manovra", "veicolo", "3d", "decisione", "pianificatore", "regole", "luogo", "rileva":
			posti_cfg = [{"nome": "Stefano", "tipo": "umano", "agenzia": "nasa"}, {"nome": "", "tipo": "ia", "agenzia": "okb"}, {"nome": "", "tipo": "ia", "agenzia": "cnes"}]
			difficolta = "difficile"
			if par.has("op"):
				espansioni = ["op"]
				rapido = par.has("rapido")
			if par.has("st"):
				espansioni.append("st")
			_nuova_partita()
			if cosa != "partita":
				var g := 0
				R.S.ordine = [0, 1, 2]
				R.S.turno = 0
				await R.ricerca(g, "atlas")
				await R.ricerca(g, "juno")
				R.S.giocatori[g].soldi = 60
				R.compra(g, "atlas", 2)
				R.compra(g, "juno", 3)
				R.compra(g, "sonda")
				R.compra(g, "astronauta", 1, "pilota")
				if par.has("op"):
					R.S.giocatori[g].av["rilevamento"] = []
					R.compra(g, "galileo")
				var ids: Array = R.S.giocatori[g].magazzino.filter(func(c): return c.t != "astronauta").map(func(c): return int(c.id))
				sel_veicolo = R.assembla(g, ids)
				mappa.sel_veicolo = sel_veicolo
				if par.has("luogo"):
					R.veicolo(sel_veicolo).luogo = str(par["luogo"])
			match cosa:
				"negozio":
					overlay = "negozio"
				"manovra":
					_apri_manovra(R.veicolo(sel_veicolo))
					od.dest = str(par.get("dest", "suborbitale"))
				"rileva":
					overlay = "rileva"
					od = {"v": sel_veicolo}
				"3d":
					vista3d = true
				"decisione":
					richiesta = {"g": 0, "r": {"tipo": "esito", "av": "atlas", "esito": "m", "costo": 5, "contesto": "Accensione Atlas"}}
					overlay = "decisione"
				"pianificatore":
					overlay = "pianificatore"
					od = {"dest": "luna", "carico": {"vostok": 1, "astronauta": 1}, "ritorno": true}
				"regole":
					overlay = "regole"
					pagina_regole = 3
				"luogo":
					overlay = "luogo"
					od = {"l": str(par.get("l", "orbita_terrestre"))}
		"tutorial":
			_avvia_tutorial()
	call_deferred("_inquadra")
	_cambiato()
	if par.has("foto"):
		for k in 20:
			await get_tree().process_frame
		var img := get_viewport().get_texture().get_image()
		img.save_png(str(par["foto"]))
		get_tree().quit()

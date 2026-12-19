class_name Regole
extends RefCounted
## Motore delle regole di Leaving Earth (gioco base con Mercurio).
## Tutto lo stato è in S (un Dictionary che si salva in JSON). Le azioni sono funzioni che possono
## fermarsi ad aspettare una scelta del giocatore (await su `decisore`): l'IA risponde subito,
## un umano risponde dall'interfaccia o dal telefono.

signal evento(e: Dictionary)   # per l'interfaccia: esiti pescati, dadi, missioni, esplosioni...
signal cambiato                # lo stato è cambiato (ridisegnare)

var S: Dictionary = {}
var rng := RandomNumberGenerator.new()
## decisore.call(g: int, richiesta: Dictionary) -> risposta (può essere una coroutine)
var decisore: Callable
var occupato := false   # un'azione è in corso
## ritmo.call(cosa) -> pausa per far vedere le cose sullo schermo (coroutine); vuoto nei test
var ritmo: Callable

# =================================================================== partita
## opzioni: {"espansioni": ["op"], "rapido": true (Outer Planets: si parte dal 1966 con due avanzamenti gratis)}
func nuova_partita(giocatori: Array, difficolta := "normale", seme := 0, opzioni := {}) -> void:
	if seme == 0:
		seme = randi()
	rng.seed = seme
	var esp: Array = opzioni.get("espansioni", [])
	Dati.attive = esp.duplicate()
	var lungo := esp.has("op") or esp.has("st")
	var rapido: bool = esp.has("op") and opzioni.get("rapido", false)
	S = {
		"versione": 2, "seme": seme, "anno": Dati.ANNO_RAPIDO if rapido else Dati.ANNO_INIZIO, "difficolta": difficolta,
		"espansioni": esp.duplicate(), "anno_fine": Dati.ANNO_FINE_LUNGO if lungo else Dati.ANNO_FINE, "rapido": rapido,
		"nturno": 0, "mazzi_op": {},
		"giocatori": [], "veicoli": [], "prossimo_id": 1, "missioni": [], "missioni_fatte": {},
		"luoghi": {}, "mazzo": [], "scarti": [], "turno": 0, "ordine": [], "passi": 0,
		"diario": [], "finita": false, "vincitore": -1, "fase": "turni", "azioni_turno": 0,
	}
	for i in giocatori.size():
		var p: Dictionary = giocatori[i]
		var ag: Dictionary = Dati.AGENZIE[i % Dati.AGENZIE.size()]
		if p.has("agenzia"):
			for a in Dati.AGENZIE:
				if a.id == p.agenzia:
					ag = a
		S.giocatori.append({
			"nome": p.get("nome", ag.nome), "agenzia": ag.id, "tipo": p.get("tipo", "umano"),
			"soldi": 0, "av": {}, "scoperto": {}, "magazzino": [], "morti": [], "missioni": [],
			"visti": {}, "slot": p.get("slot", i), "gratis": 2 if rapido else 0,
		})
	# mazzo degli esiti
	for k in Dati.ESITI:
		for n in Dati.ESITI[k]:
			S.mazzo.append(k)
	_mescola(S.mazzo)
	# luoghi da esplorare: una carta coperta a caso
	for l in Dati.esplorabili():
		S.luoghi[l] = {"carta": rng.randi_range(0, Dati.CARTE_LUOGO[l].size() - 1), "rivelato": false}
	# missioni
	var d: Dictionary = Dati.DIFFICOLTA.get(difficolta, Dati.DIFFICOLTA.normale)
	if esp.has("op"):
		d = Dati.DIFFICOLTA_OP.get(difficolta, Dati.DIFFICOLTA_OP.normale)
	for liv in ["facile", "media", "difficile"]:
		var mazzo := []
		for m in Dati.MISSIONI:
			if m.livello == liv:
				mazzo.append(m.id)
		_mescola(mazzo)
		for k in mini(d[liv], mazzo.size()):
			S.missioni.append(mazzo[k])
	if esp.has("op"):
		# non esplorabili sul tavolo; le esplorabili in mazzetti accanto ai loro luoghi
		var ne := []
		for m in Dati.MISSIONI_OP:
			if int(m.punti) > int(d.tetto):
				continue
			if m.gruppo == "nonesp":
				ne.append(m.id)
			else:
				if not S.mazzi_op.has(m.gruppo):
					S.mazzi_op[m.gruppo] = []
				S.mazzi_op[m.gruppo].append(m.id)
		_mescola(ne)
		for k in mini(int(d.nonesp), ne.size()):
			S.missioni.append(ne[k])
		for l in S.mazzi_op:
			_mescola(S.mazzi_op[l])
	S.missioni.sort_custom(func(a, b): return Dati.missione(a).punti < Dati.missione(b).punti)
	_log("Inizia la corsa allo spazio: è il %d." % S.anno)
	_inizio_anno()

func carica(stato: Dictionary) -> void:
	S = stato
	Dati.attive = S.get("espansioni", []).duplicate()
	if not S.has("anno_fine"):
		S.anno_fine = Dati.ANNO_FINE
	rng.seed = int(S.get("seme", 1)) + int(S.get("prossimo_id", 1)) * 7919 + S.diario.size()

func g_corrente() -> int:
	if S.ordine.is_empty():
		return 0
	return int(S.ordine[int(S.turno) % S.ordine.size()])

func punti(g: int) -> int:
	var p: Dictionary = S.giocatori[g]
	var t := 0
	for m in p.missioni:
		t += int(Dati.missione(m).punti)
	return t - Dati.PENALITA_ASTRONAUTA * p.morti.size()

func punti_missioni(g: int) -> int:
	var t := 0
	for m in S.giocatori[g].missioni:
		t += int(Dati.missione(m).punti)
	return t

# =================================================================== utilità
func _mescola(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t

func _log(t: String, g := -1) -> void:
	S.diario.append({"a": S.anno, "t": t, "g": g})
	if S.diario.size() > 400:
		S.diario.pop_front()
	evento.emit({"e": "log", "t": t, "g": g})

func _nuovo_id() -> int:
	var i := int(S.prossimo_id)
	S.prossimo_id = i + 1
	return i

func _nome(g: int) -> String:
	return S.giocatori[g].nome

func comp_info(c: Dictionary) -> Dictionary:
	return Dati.COMPONENTI.get(c.t, {})

func nome_comp(c: Dictionary) -> String:
	if c.t == "astronauta":
		return c.get("n", "Astronauta")
	if c.t == "campione":
		return "Campione di " + Dati.NOMI_ESPLORABILI.get(c.get("c", ""), c.get("c", ""))
	return comp_info(c).get("nome", c.t)

func veicolo(id: int) -> Dictionary:
	for v in S.veicoli:
		if int(v.id) == id:
			return v
	return {}

func veicoli_di(g: int) -> Array:
	return S.veicoli.filter(func(v): return int(v.g) == g)

func massa(v: Dictionary) -> int:
	var m := 0
	for c in v.comp:
		m += int(comp_info(c).get("massa", 0))
	return m

func posti(v: Dictionary) -> int:
	var n := 0
	for c in v.comp:
		if c.t in Dati.CAPSULE:
			n += int(Dati.COMPONENTI[c.t].posti)
	return n

func astronauti(v: Dictionary, solo_sani := false) -> Array:
	return v.comp.filter(func(c): return c.t == "astronauta" and (not solo_sani or not c.get("d", false)))

func ha_lavoratore(v: Dictionary, anche_astronauta := false) -> bool:
	## sonda o capsula integra (o astronauta in salute)
	for c in v.comp:
		if c.get("d", false):
			continue
		if c.t in Dati.SONDE or c.t in Dati.CAPSULE:
			return true
		if anche_astronauta and c.t == "astronauta":
			return true
	return false

func ha_abilita(v: Dictionary, ab: String, tranne := -1) -> bool:
	for c in v.comp:
		if c.t == "astronauta" and not c.get("d", false) and c.get("ab", "") == ab and int(c.id) != tranne:
			return true
	return false

func carta_luogo(l: String) -> Dictionary:
	if not S.luoghi.has(l):
		return {}
	return Dati.CARTE_LUOGO[l][int(S.luoghi[l].carta)]

func rivelato(l: String) -> bool:
	return S.luoghi.has(l) and S.luoghi[l].rivelato

func conosce(g: int, l: String) -> bool:
	return rivelato(l) or S.giocatori[g].visti.has(l)

func livello_radiazione() -> int:
	return int(carta_luogo("radiazione").get("livello", 0))

func nello_spazio(l: String) -> bool:
	return l != "terra"

func ha_av(g: int, av: String) -> bool:
	return S.giocatori[g].av.has(av)

func esiti_su(g: int, av: String) -> int:
	return S.giocatori[g].av.get(av, []).size()

## probabilità di successo stimata della prossima pesca (per l'interfaccia e l'IA):
## se l'avanzamento ha esiti, conta come un mazzo medio; se l'ultimo è scoperto lo si conosce
func prob_successo(g: int, av: String) -> float:
	var p: Dictionary = S.giocatori[g]
	if not p.av.has(av):
		return 0.0
	var l: Array = p.av[av]
	if l.is_empty():
		return 1.0
	if p.scoperto.get(av, false) and l.size() == 1:
		return 1.0 if l[0] == "S" else 0.0
	# chi gioca non sa quali esiti ci sono: stima con le proporzioni del mazzo
	return 2.0 / 3.0

# =================================================================== esiti
func _pesca_mazzo() -> String:
	if S.mazzo.is_empty():
		S.mazzo = S.scarti.duplicate()
		S.scarti = []
		_mescola(S.mazzo)
		_log("Il mazzo degli esiti è finito: si rimescolano gli scarti.")
	if S.mazzo.is_empty():
		return "S"
	return S.mazzo.pop_back()

## pesca un esito da un avanzamento e chiede se pagare per toglierlo.
## Ritorna "S", "m" o "M" (già modificato dalle abilità se `modifica` lo dice).
func _esito(g: int, av: String, contesto: String, modifica := "") -> String:
	var p: Dictionary = S.giocatori[g]
	if not p.av.has(av):
		# componente ricevuto da un altro: l'avanzamento arriva gratis con tutti gli esiti
		await _dai_avanzamento(g, av, false)
	var l: Array = p.av[av]
	if l.is_empty():
		evento.emit({"e": "esito", "g": g, "av": av, "esito": "S", "auto": true, "contesto": contesto})
		return "S"
	var i := rng.randi_range(0, l.size() - 1)
	if p.scoperto.get(av, false):
		i = 0
	# esiti preparati (tutorial)
	var fz: Dictionary = S.get("forzati", {})
	if fz.has(av) and not fz[av].is_empty():
		var voluto: String = fz[av].pop_front()
		var k := l.find(voluto)
		if k < 0:
			l[0] = voluto
			k = 0
		i = k
	var e: String = l[i]
	var ultimo := l.size() == 1
	evento.emit({"e": "esito", "g": g, "av": av, "esito": e, "contesto": contesto})
	if ritmo.is_valid():
		await ritmo.call("esito")
	var nomi := {"S": "Successo", "m": "Fallimento minore", "M": "Fallimento maggiore"}
	_log("%s: %s pesca %s da %s." % [contesto, _nome(g), nomi[e].to_lower(), Dati.AVANZAMENTI[av].nome], g)
	if ultimo and e == "S":
		l.remove_at(i)
		S.scarti.append(e)
		p.scoperto.erase(av)
		_log("Era l'ultimo esito ed è un successo: %s ora funziona sempre." % Dati.AVANZAMENTI[av].nome, g)
	else:
		var costo := 10 if e == "S" else 5
		var togli = false
		if p.soldi >= costo:
			togli = await _chiedi(g, {"tipo": "esito", "av": av, "esito": e, "costo": costo, "ultimo": ultimo, "contesto": contesto})
		if togli:
			p.soldi -= costo
			l.remove_at(i)
			S.scarti.append(e)
			p.scoperto.erase(av)
			_log("%s paga $%d e toglie l'esito da %s (ne restano %d)." % [_nome(g), costo, Dati.AVANZAMENTI[av].nome, l.size()], g)
		elif ultimo:
			p.scoperto[av] = true
	cambiato.emit()
	# abilità degli astronauti
	if modifica == "pilota":
		if e == "m":
			_log("Il pilota a bordo trasforma il fallimento minore in successo.", g)
			e = "S"
		elif e == "M":
			_log("Il pilota a bordo trasforma il fallimento maggiore in minore.", g)
			e = "m"
	elif modifica == "meccanico" and e == "m":
		_log("Il meccanico a bordo trasforma il fallimento minore in successo.", g)
		e = "S"
	return e

func _chiedi(g: int, r: Dictionary):
	if decisore.is_valid():
		return await decisore.call(g, r)
	return _default(r)

func _default(r: Dictionary):
	match r.tipo:
		"esito":
			return r.esito != "S"
		"danno":
			return r.scelte[0]
		"rivela":
			return true
		"spinta":
			return []
		"alieno":
			return {}
		"atterraggio_opz":
			return false
	return null

func _dai_avanzamento(g: int, av: String, senza_esiti: bool) -> void:
	var l := []
	if not senza_esiti:
		for k in Dati.AVANZAMENTI[av].esiti:
			l.append(_pesca_mazzo())
	S.giocatori[g].av[av] = l

# =================================================================== azioni
func puo_agire(g: int) -> bool:
	return not S.finita and S.fase == "turni" and g_corrente() == g and not occupato

## "" se l'avanzamento si può ricercare, altrimenti il motivo
func motivo_ricerca(g: int, av: String) -> String:
	var p: Dictionary = S.giocatori[g]
	if not Dati.AVANZAMENTI.has(av) or not Dati.ok(Dati.AVANZAMENTI[av]):
		return "non in gioco"
	if p.av.has(av):
		return "già tuo"
	for r in Dati.AVANZAMENTI[av].get("prereq", []):
		if not p.av.has(r):
			return "serve prima " + Dati.AVANZAMENTI[r].nome
	if int(p.get("gratis", 0)) > 0:
		if not Dati.AVANZAMENTI[av].get("prereq", []).is_empty():
			return "non si prende gratis"
		return ""
	if p.soldi < costo_ricerca(av):
		return "soldi insufficienti"
	return ""

func costo_ricerca(av: String) -> int:
	return int(Dati.AVANZAMENTI.get(av, {}).get("costo", Dati.COSTO_RICERCA))

func ricerca(g: int, av: String) -> bool:
	var p: Dictionary = S.giocatori[g]
	if motivo_ricerca(g, av) != "":
		return false
	if int(p.get("gratis", 0)) > 0:
		p.gratis = int(p.gratis) - 1
		await _dai_avanzamento(g, av, true)
		S.azioni_turno += 1
		_log("%s prende %s gratis e senza esiti (partenza rapida)." % [_nome(g), Dati.AVANZAMENTI[av].nome], g)
		evento.emit({"e": "ricerca", "g": g, "av": av})
		cambiato.emit()
		return true
	p.soldi -= costo_ricerca(av)
	await _dai_avanzamento(g, av, false)
	S.azioni_turno += 1
	_log("%s ricerca %s ($%d, %d esiti sulla carta)." % [_nome(g), Dati.AVANZAMENTI[av].nome, costo_ricerca(av), p.av[av].size()], g)
	evento.emit({"e": "ricerca", "g": g, "av": av})
	cambiato.emit()
	return true

func puo_comprare(g: int, t: String) -> String:
	## "" se si può, altrimenti il motivo
	var info: Dictionary = Dati.COMPONENTI.get(t, {})
	if info.is_empty() or t == "campione" or not Dati.ok(info):
		return "non si compra"
	if info.req != "" and not ha_av(g, info.req):
		return "serve " + Dati.AVANZAMENTI[info.req].nome
	if S.giocatori[g].soldi < int(info.costo):
		return "soldi insufficienti"
	return ""

func compra(g: int, t: String, quanti := 1, abilita := "") -> bool:
	var ok := false
	for k in quanti:
		if puo_comprare(g, t) != "":
			break
		var p: Dictionary = S.giocatori[g]
		p.soldi -= int(Dati.COMPONENTI[t].costo)
		var c := {"id": _nuovo_id(), "t": t}
		if t == "astronauta":
			var a := _scegli_astronauta(abilita)
			c.n = a.nome
			c.ab = a.abilita
			c.vis = []
		p.magazzino.append(c)
		ok = true
		S.azioni_turno += 1
		_log("%s compra %s ($%d)." % [_nome(g), nome_comp(c), int(Dati.COMPONENTI[t].costo)], g)
	cambiato.emit()
	return ok

func _scegli_astronauta(abilita: String) -> Dictionary:
	# preferisce un nome non ancora in gioco con l'abilità voluta
	var usati := {}
	for p in S.giocatori:
		for c in p.magazzino:
			if c.t == "astronauta":
				usati[c.n] = 1
		for n in p.morti:
			usati[n] = 1
	for v in S.veicoli:
		for c in v.comp:
			if c.t == "astronauta":
				usati[c.n] = 1
	var cand := []
	var ammessi: Array = Dati.ASTRONAUTI.filter(func(a): return Dati.ok(a) and ((abilita == "" and a.abilita != "scienziato") or a.abilita == abilita))
	if ammessi.is_empty():
		ammessi = Dati.ASTRONAUTI.filter(func(a): return a.abilita != "scienziato")
	for a in ammessi:
		if not usati.has(a.nome):
			cand.append(a)
	if cand.is_empty():
		cand = ammessi
	return cand[rng.randi_range(0, cand.size() - 1)]

## monta un nuovo veicolo sulla Terra con componenti del magazzino
func assembla(g: int, ids: Array) -> int:
	var p: Dictionary = S.giocatori[g]
	var comp := []
	for c in p.magazzino:
		if ids.has(int(c.id)):
			comp.append(c)
	if comp.is_empty():
		return -1
	var v := {"id": _nuovo_id(), "g": g, "luogo": "terra", "tempo": 0, "comp": comp, "anni_tot": 0}
	if astronauti(v).size() > posti(v):
		return -1
	for c in comp:
		p.magazzino.erase(c)
	S.veicoli.append(v)
	S.azioni_turno += 1
	_log("%s assembla un veicolo sulla Terra (massa %d)." % [_nome(g), massa(v)], g)
	cambiato.emit()
	return int(v.id)

## sulla Terra si possono aggiungere e togliere componenti liberamente
func carica_su(g: int, vid: int, ids: Array) -> bool:
	var v := veicolo(vid)
	if v.is_empty() or int(v.g) != g or v.luogo != "terra":
		return false
	var p: Dictionary = S.giocatori[g]
	var presi := []
	for c in p.magazzino:
		if ids.has(int(c.id)):
			presi.append(c)
	var prova: Array = v.comp + presi
	if astronauti({"comp": prova}).size() > posti({"comp": prova}):
		return false
	for c in presi:
		p.magazzino.erase(c)
		v.comp.append(c)
	S.azioni_turno += 1
	cambiato.emit()
	return true

func scarica_da(g: int, vid: int, ids: Array) -> bool:
	var v := veicolo(vid)
	if v.is_empty() or int(v.g) != g or v.luogo != "terra":
		return false
	var resta: Array = v.comp.filter(func(c): return not ids.has(int(c.id)))
	if astronauti({"comp": resta}).size() > posti({"comp": resta}):
		return false
	var p: Dictionary = S.giocatori[g]
	for c in v.comp.duplicate():
		if ids.has(int(c.id)):
			v.comp.erase(c)
			p.magazzino.append(c)
	if v.comp.is_empty():
		S.veicoli.erase(v)
	S.azioni_turno += 1
	cambiato.emit()
	return true

func smonta(g: int, vid: int) -> bool:
	var v := veicolo(vid)
	if v.is_empty() or int(v.g) != g or v.luogo != "terra":
		return false
	return scarica_da(g, vid, v.comp.map(func(c): return int(c.id)))

# ------------------------------------------------------------------ manovre
## anni possibili per una manovra (più veloce raddoppiando la difficoltà; più lenta solo se dura almeno un anno)
func opzioni_tempo(m: Dictionary) -> Array:
	var base := int(m.get("anni", 0))
	var r := []
	if m.get("auto", false):
		return [{"anni": 0, "diff": 0}]
	var d := int(m.get("diff", 0))
	if m.has("fionda"):
		return [{"anni": base, "diff": d}]
	# più veloce
	var a := base
	var dd := d
	var veloci := []
	while a > 0:
		a = int(ceil(a / 2.0))
		dd *= 2
		if a == base:
			break
		veloci.append({"anni": a, "diff": dd})
		if a <= 1:
			break
	veloci.reverse()
	r.append_array(veloci)
	r.append({"anni": base, "diff": d})
	if base >= 1 or m.get("opz", false):
		for extra in range(1, 6):
			r.append({"anni": base + extra, "diff": d})
	# con difficoltà raddoppiata anche 0 anni?  no: le manovre di zero anni non si accelerano
	r.sort_custom(func(x, y): return x.anni < y.anni)
	return r

func spinta_disponibile(g: int, v: Dictionary, anni: int) -> int:
	var t := 0
	for c in v.comp:
		if c.get("d", false):
			continue
		var info := comp_info(c)
		if info.get("tipo") == "razzo":
			t += int(info.spinta)
		elif info.get("tipo") == "ionico" and anni >= 1 and int(c.get("usato", 0)) != int(S.anno):
			t += int(info.spinta) * anni
	return t

func motivo_no_manovra(g: int, v: Dictionary) -> String:
	if int(v.g) != g:
		return "non è tuo"
	if int(v.tempo) > 0:
		return "è ancora in viaggio"
	return ""

## "" se la manovra è disponibile quest'anno (le fionde solo negli anni del calendario)
func motivo_manovra(m: Dictionary) -> String:
	if m.has("fionda") and not Dati.FIONDE.get(m.fionda, []).has(int(S.anno)):
		var prossimo := 0
		for a in Dati.FIONDE.get(m.fionda, []):
			if int(a) > int(S.anno):
				prossimo = int(a)
				break
		return "fionda verso %s non disponibile nel %d%s" % [Dati.NOMI_FIONDE[m.fionda], int(S.anno), (" (prossima: %d)" % prossimo) if prossimo > 0 else ""]
	return ""

## esegue una manovra. propulsori = id dei razzi/propulsori ionici da accendere, nell'ordine.
## Ritorna "ok", "fermo" (spinta insufficiente) o "distrutto".
func manovra(g: int, vid: int, dest: String, anni: int, propulsori: Array) -> String:
	var v := veicolo(vid)
	if v.is_empty() or motivo_no_manovra(g, v) != "":
		return "fermo"
	var m := Dati.manovra(v.luogo, dest)
	if m.is_empty() or motivo_manovra(m) != "":
		return "fermo"
	dest = m.a
	occupato = true
	var diff := int(m.get("diff", 0))
	for o in opzioni_tempo(m):
		if int(o.anni) == anni:
			diff = int(o.diff)
	if m.get("auto", false):
		anni = 0
		diff = 0
	var richiesta := massa(v) * diff
	var spinta := 0
	var da: String = v.luogo
	_log("%s: manovra da %s a %s (difficoltà %d, massa %d, spinta richiesta %d%s)." % [_nome(g), Dati.nome_luogo(da), Dati.nome_luogo(dest), diff, massa(v), richiesta, (", %d anni" % anni) if anni > 0 else ""], g)
	var coda: Array = propulsori.duplicate()
	while spinta < richiesta:
		if coda.is_empty():
			var scelte := []
			for c in v.comp:
				var info := comp_info(c)
				if c.get("d", false):
					continue
				if info.get("tipo") == "razzo" or (info.get("tipo") == "ionico" and anni >= 1 and int(c.get("usato", 0)) != int(S.anno)):
					scelte.append(int(c.id))
			if scelte.is_empty():
				break
			var altri = await _chiedi(g, {"tipo": "spinta", "veicolo": vid, "mancano": richiesta - spinta, "scelte": scelte})
			if not (altri is Array) or altri.is_empty():
				break
			coda = altri
		var cid := int(coda.pop_front())
		var c := {}
		for x in v.comp:
			if int(x.id) == cid:
				c = x
		if c.is_empty() or c.get("d", false):
			continue
		var info := comp_info(c)
		var av: String = info.get("req", "")
		if info.get("tipo") == "razzo":
			var e := await _esito(g, av, "Accensione %s" % info.nome)
			if e == "S":
				spinta += int(info.spinta)
				v.comp.erase(c)
				evento.emit({"e": "razzo", "g": g, "v": vid, "t": c.t, "ok": true})
			elif e == "m":
				c.d = true
				evento.emit({"e": "razzo", "g": g, "v": vid, "t": c.t, "ok": false})
				_log("Il razzo %s è danneggiato e non dà spinta." % info.nome, g)
			else:
				evento.emit({"e": "esplosione", "g": g, "v": vid, "luogo": da})
				_log("ESPLOSIONE! Il veicolo di %s è distrutto." % _nome(g), g)
				await _distruggi(v, "esplosione")
				occupato = false
				cambiato.emit()
				return "distrutto"
		elif info.get("tipo") == "ionico":
			if anni < 1 or int(c.get("usato", 0)) == int(S.anno):
				continue
			var e := await _esito(g, "ionico", "Accensione propulsore ionico")
			if e == "S":
				spinta += int(info.spinta) * anni
				c.usato = int(S.anno)
			else:
				c.d = true
				_log("Il propulsore ionico è danneggiato e non dà spinta.", g)
	if spinta < richiesta:
		_log("Spinta insufficiente (%d su %d): il veicolo resta dov'è (%s)." % [spinta, richiesta, Dati.nome_luogo(da)], g)
		occupato = false
		S.azioni_turno += 1
		cambiato.emit()
		return "fermo"
	# si parte
	v.luogo = dest
	S.azioni_turno += 1
	evento.emit({"e": "manovra", "g": g, "v": vid, "da": da, "a": dest, "anni": anni})
	var esito := await _rischi_partenza(g, v, m, anni)
	_controlla_missioni(g)
	occupato = false
	cambiato.emit()
	return esito

func _rischi_partenza(g: int, v: Dictionary, m: Dictionary, anni: int) -> String:
	if m.a == "perso":
		# prima i pericoli scritti sulla manovra (per esempio il passaggio vicino a Giove), poi il veicolo si perde
		for r in m.get("rischi", []):
			if not S.veicoli.has(v):
				break
			await _rischio(g, v, r)
		if S.veicoli.has(v):
			_log("Il veicolo di %s si perde nello spazio." % _nome(g), g)
			await _distruggi(v, "perso")
		return "distrutto"
	for r in m.get("rischi", []):
		if r == "rad":
			await _radiazione(g, v, anni)
		else:
			var esito := await _rischio(g, v, r)
			if esito != "ok":
				return esito
	var arrivo: Array = m.get("arrivo", [])
	if anni > 0:
		v.tempo = anni
		v.arrivo = arrivo.duplicate()
		_log("Il veicolo è in viaggio verso %s: arriverà fra %s." % [Dati.nome_luogo(v.luogo), "un anno" if anni == 1 else "%d anni" % anni], g)
		return "ok"
	for r in arrivo:
		var esito := await _rischio(g, v, r)
		if esito != "ok":
			return esito
	_arrivato(v)
	_controlla_missioni(g)
	return "ok"

func _arrivato(v: Dictionary) -> void:
	for c in v.comp:
		if c.t == "astronauta":
			if not c.has("vis"):
				c.vis = []
			if not c.vis.has(v.luogo):
				c.vis.append(v.luogo)

func _radiazione(g: int, v: Dictionary, anni: int) -> void:
	var ast := astronauti(v)
	if ast.is_empty() or anni <= 0:
		return
	S.giocatori[g].visti["radiazione"] = true
	var liv := livello_radiazione()
	for c in v.comp:
		if c.t == "aldrin" and not c.get("d", false):
			liv -= 1
			break
	liv = maxi(liv, 0)
	var soglia := liv * anni
	for a in ast:
		var d := rng.randi_range(1, 8)
		evento.emit({"e": "dado", "g": g, "n": d, "soglia": soglia, "perche": "radiazione", "chi": a.n})
		if d <= soglia:
			if not a.get("d", false):
				a.d = true
				_log("Radiazione solare: %s tira %d (soglia %d) ed è inabile." % [a.n, d, soglia], g)
		else:
			_log("Radiazione solare: %s tira %d (soglia %d), nessun danno." % [a.n, d, soglia], g)

## un rischio della manovra: atmosfera, atterraggio, esplorazione
func _rischio(g: int, v: Dictionary, r: String) -> String:
	if r == "atm":
		return await _atmosfera(g, v)
	if r == "aero":
		return await _aerofrenata(g, v)
	if r == "att" or r == "att?":
		if r == "att?":
			if not ha_av(g, "atterraggio"):
				return "ok"
			var prova = await _chiedi(g, {"tipo": "atterraggio_opz", "veicolo": int(v.id)})
			if not prova:
				return "ok"
		if not ha_av(g, "atterraggio"):
			_log("Senza l'avanzamento Atterraggio il veicolo di %s si schianta." % _nome(g), g)
			await _distruggi(v, "schianto")
			return "distrutto"
		var mod := "pilota" if ha_abilita(v, "pilota") else ""
		var e := await _esito(g, "atterraggio", "Atterraggio", mod)
		if e == "m":
			if not await _danneggia(g, v, "Atterraggio duro"):
				return "distrutto"
		elif e == "M":
			evento.emit({"e": "esplosione", "g": g, "v": int(v.id), "luogo": v.luogo})
			_log("Schianto al suolo: il veicolo di %s è distrutto." % _nome(g), g)
			await _distruggi(v, "schianto")
			return "distrutto"
		return "ok"
	if r.begins_with("esp:"):
		return await _esplora(g, v, r.substr(4))
	return "ok"

func _atmosfera(g: int, v: Dictionary) -> String:
	# capsule danneggiate o senza scudo termico bruciano con chi c'è dentro
	var capsule: Array = v.comp.filter(func(c): return c.t in ["vostok", "eagle", "apollo", "aldrin"])
	if capsule.is_empty():
		return "ok"
	# gli astronauti vanno nelle capsule con scudo integre (fino ai posti), gli altri nelle altre
	var buone: Array = capsule.filter(func(c): return not c.get("d", false) and Dati.COMPONENTI[c.t].get("scudo", false))
	var posti_buoni := 0
	for c in buone:
		posti_buoni += int(Dati.COMPONENTI[c.t].posti)
	var ast := astronauti(v)
	var salvi := ast.slice(0, posti_buoni)
	var condannati := ast.slice(posti_buoni)
	for c in capsule:
		if not buone.has(c):
			v.comp.erase(c)
			_log("%s %s brucia nell'atmosfera." % [Dati.COMPONENTI[c.t].nome, "danneggiata" if c.get("d", false) else "senza scudo termico"], g)
	for a in condannati:
		await _uccidi(g, v, a, "bruciato nell'atmosfera")
	# ogni capsula con scudo pesca da Rientro: gli astronauti seduti in quella capsula ne seguono la sorte
	var idx := 0
	for c in buone:
		var n := int(Dati.COMPONENTI[c.t].posti)
		var dentro := salvi.slice(idx, idx + n)
		idx += n
		var e := await _esito(g, "rientro", "Rientro %s" % Dati.COMPONENTI[c.t].nome)
		if e == "m":
			c.d = true
			_log("Lo scudo termico regge a fatica: la capsula %s è danneggiata, gli occupanti sopravvivono." % Dati.COMPONENTI[c.t].nome, g)
		elif e == "M":
			v.comp.erase(c)
			_log("La capsula %s si disintegra nel rientro." % Dati.COMPONENTI[c.t].nome, g)
			evento.emit({"e": "esplosione", "g": g, "v": int(v.id), "luogo": v.luogo})
			for a in dentro:
				await _uccidi(g, v, a, "rientro fallito")
	if v.comp.is_empty():
		await _distruggi(v, "atmosfera")
		return "distrutto"
	return "ok"

## aerofrenata (Outer Planets): senza l'avanzamento il veicolo brucia; con l'avanzamento si pesca
func _aerofrenata(g: int, v: Dictionary) -> String:
	if not ha_av(g, "aerofrenata"):
		evento.emit({"e": "esplosione", "g": g, "v": int(v.id), "luogo": v.luogo})
		_log("Senza l'avanzamento Aerofrenata il veicolo di %s brucia nell'alta atmosfera." % _nome(g), g)
		await _distruggi(v, "aerofrenata")
		return "distrutto"
	var e := await _esito(g, "aerofrenata", "Aerofrenata")
	if e == "S":
		_log("Aerofrenata riuscita.", g)
		return "ok"
	if e == "M":
		evento.emit({"e": "esplosione", "g": g, "v": int(v.id), "luogo": v.luogo})
		_log("L'aerofrenata fallisce: il veicolo di %s è distrutto." % _nome(g), g)
		await _distruggi(v, "aerofrenata")
		return "distrutto"
	if not await _danneggia(g, v, "Aerofrenata difficile"):
		return "distrutto"
	return await _atmosfera(g, v)

## radiazione e detriti dei luoghi di Outer Planets (si tira un dado da 8 per ciascuno)
func _effetti_luogo(g: int, v: Dictionary, l: String, carta: Dictionary) -> String:
	var nome: String = Dati.NOMI_ESPLORABILI.get(l, l)
	if carta.has("rad_ast"):
		# chi siede nella capsula Aldrin (schermata) ha un punto di radiazione in meno
		var posti_schermati := 0
		for c in v.comp:
			if c.t == "aldrin" and not c.get("d", false):
				posti_schermati += int(Dati.COMPONENTI.aldrin.posti)
		var k := 0
		for a in astronauti(v):
			var soglia := int(carta.rad_ast) - (1 if k < posti_schermati else 0)
			k += 1
			var d := rng.randi_range(1, 8)
			evento.emit({"e": "dado", "g": g, "n": d, "soglia": soglia, "perche": "radiazione di " + nome, "chi": a.n})
			if d <= soglia:
				a.d = true
				_log("Radiazione di %s: %s tira %d (soglia %d) ed è inabile." % [nome, a.n, d, soglia], g)
			else:
				_log("Radiazione di %s: %s tira %d (soglia %d), nessun danno." % [nome, a.n, d, soglia], g)
	if carta.has("rad_sonde"):
		for c in v.comp.duplicate():
			if not (c.t in Dati.SONDE or c.t in Dati.CAPSULE) or c.get("d", false):
				continue
			var soglia := int(carta.rad_sonde) - int(Dati.COMPONENTI[c.t].get("schermo", 0))
			var d := rng.randi_range(1, 8)
			evento.emit({"e": "dado", "g": g, "n": d, "soglia": soglia, "perche": "radiazione di " + nome, "chi": Dati.COMPONENTI[c.t].nome})
			if d <= soglia:
				c.d = true
				_log("Radiazione di %s: %s tira %d (soglia %d) e si danneggia." % [nome, Dati.COMPONENTI[c.t].nome, d, soglia], g)
			else:
				_log("Radiazione di %s: %s tira %d (soglia %d), nessun danno." % [nome, Dati.COMPONENTI[c.t].nome, d, soglia], g)
	if carta.has("detriti"):
		var d := rng.randi_range(1, 8)
		evento.emit({"e": "dado", "g": g, "n": d, "soglia": int(carta.detriti), "perche": "detriti di " + nome, "chi": "veicolo"})
		if d <= int(carta.detriti):
			_log("Detriti di %s: il dado dà %d." % [nome, d], g)
			if not await _danneggia(g, v, "Detriti di " + nome):
				return "distrutto"
		else:
			_log("Detriti di %s: il dado dà %d, nessun danno." % [nome, d], g)
	return "ok"

## danneggia un componente a scelta; se non ce n'è nessuno danneggiabile il veicolo è distrutto
func _danneggia(g: int, v: Dictionary, perche: String) -> bool:
	var scelte := []
	for c in v.comp:
		if c.t in ["rifornimenti", "rifornimenti5", "campione"] or c.get("d", false):
			continue
		scelte.append(int(c.id))
	if scelte.is_empty():
		_log("%s: nessun componente può assorbire il danno, il veicolo è distrutto." % perche, g)
		await _distruggi(v, "danno")
		return false
	var id = await _chiedi(g, {"tipo": "danno", "veicolo": int(v.id), "scelte": scelte, "contesto": perche})
	if not scelte.has(int(id)):
		id = scelte[0]
	for c in v.comp:
		if int(c.id) == int(id):
			c.d = true
			_log("%s: %s %s." % [perche, nome_comp(c), "è inabile" if c.t == "astronauta" else "si danneggia"], g)
	return true

func _uccidi(g: int, v: Dictionary, a: Dictionary, perche: String) -> void:
	v.comp.erase(a)
	S.giocatori[g].morti.append(a.n)
	evento.emit({"e": "morto", "g": g, "chi": a.n})
	_log("%s muore (%s). Sarà ricordato come un eroe (-2 punti)." % [a.n, perche], g)

func _distruggi(v: Dictionary, perche: String) -> void:
	var g := int(v.g)
	for a in astronauti(v):
		S.giocatori[g].morti.append(a.n)
		evento.emit({"e": "morto", "g": g, "chi": a.n})
		_log("%s muore con il veicolo. Sarà ricordato come un eroe (-2 punti)." % a.n, g)
	S.veicoli.erase(v)
	evento.emit({"e": "distrutto", "g": g, "v": int(v.id), "perche": perche})
	_controlla_impossibili()

## il veicolo scopre il luogo: chi lo vede sceglie se rivelarlo a tutti, altrimenti il veicolo è perso
func _esplora(g: int, v: Dictionary, l: String) -> String:
	if not S.luoghi.has(l):
		return "ok"
	var carta := carta_luogo(l)
	if l == "suborbitale":
		# si esplora solo con un astronauta a bordo
		if astronauti(v).is_empty():
			return "ok"
		S.giocatori[g].visti[l] = true
		if not rivelato(l):
			var r = await _chiedi(g, {"tipo": "rivela", "luogo": l, "carta": carta, "k": int(S.luoghi[l].carta), "obbligo": true})
			if r:
				_rivela(g, l)
			else:
				_log("%s non rivela il volo suborbitale: gli astronauti a bordo non sopravvivono." % _nome(g), g)
				for a in astronauti(v):
					await _uccidi(g, v, a, "condizioni ignote")
				return "ok"
		if carta.has("malattia"):
			for a in astronauti(v):
				var d := rng.randi_range(1, 8)
				evento.emit({"e": "dado", "g": g, "n": d, "soglia": int(carta.malattia), "perche": "volo suborbitale", "chi": a.n})
				if d <= int(carta.malattia):
					a.d = true
					_log("Volo suborbitale: %s tira %d ed è inabile." % [a.n, d], g)
				else:
					_log("Volo suborbitale: %s tira %d e sta bene." % [a.n, d], g)
		return "ok"
	S.giocatori[g].visti[l] = true
	if not rivelato(l):
		var r = await _chiedi(g, {"tipo": "rivela", "luogo": l, "carta": carta, "k": int(S.luoghi[l].carta), "obbligo": true})
		if r:
			_rivela(g, l)
		else:
			_log("%s preferisce non rivelare %s: il veicolo non dà più notizie di sé." % [_nome(g), Dati.NOMI_ESPLORABILI[l]], g)
			await _distruggi(v, "segreto")
			return "distrutto"
	if carta.get("distrutto", false):
		evento.emit({"e": "esplosione", "g": g, "v": int(v.id), "luogo": v.luogo})
		_log("%s: %s" % [Dati.NOMI_ESPLORABILI[l], carta.testo], g)
		await _distruggi(v, "luogo")
		return "distrutto"
	return await _effetti_luogo(g, v, l, carta)

func _rivela(g: int, l: String) -> void:
	if rivelato(l):
		return
	S.luoghi[l].rivelato = true
	var carta := carta_luogo(l)
	_log("%s rivela %s: %s." % [_nome(g), Dati.NOMI_ESPLORABILI[l], carta.testo], g)
	evento.emit({"e": "rivelato", "g": g, "luogo": l})
	# Outer Planets: il luogo rivelato porta in gioco una missione esplorabile con la stessa lettera
	var lettere: Array = carta.get("lettere", [])
	if S.get("mazzi_op", {}).has(l) and not lettere.is_empty():
		var cand := []
		for id in S.mazzi_op[l]:
			for x in Dati.missione(id).lettere:
				if lettere.has(x) and not cand.has(id):
					cand.append(id)
		if not cand.is_empty():
			var id: String = cand[rng.randi_range(0, cand.size() - 1)]
			S.mazzi_op[l].erase(id)
			S.missioni.append(id)
			_log("Nuova missione in gioco: «%s» (%d punti)." % [Dati.missione(id).nome, int(Dati.missione(id).punti)])
			evento.emit({"e": "nuova_missione", "m": id})
	# missioni di esplorazione: a chi rivela per primo (o a chi completa la serie)
	for mid in S.missioni.duplicate():
		var m := Dati.missione(mid)
		if m.tipo != "rivela":
			continue
		var tutti: Array = m.get("luoghi", [m.get("luogo", "")])
		if not tutti.has(l):
			continue
		var fatto := true
		for x in tutti:
			if not rivelato(x):
				fatto = false
		if fatto:
			_assegna(g, mid)
	_controlla_impossibili()

# ------------------------------------------------------------------ aggancio, separazione
func puo_rendezvous(g: int, v: Dictionary) -> String:
	if not ha_av(g, "rendezvous"):
		return "serve Rendezvous"
	if v.luogo in ["terra", "suborbitale"]:
		return "non sulla Terra o in volo suborbitale"
	return ""

func aggancia(g: int, vid1: int, vid2: int) -> bool:
	var a := veicolo(vid1)
	var b := veicolo(vid2)
	if a.is_empty() or b.is_empty() or a == b or int(a.g) != g or int(b.g) != g:
		return false
	if a.luogo != b.luogo or int(a.tempo) > 0 or int(b.tempo) > 0 or puo_rendezvous(g, a) != "":
		return false
	occupato = true
	S.azioni_turno += 1
	var mod := "pilota" if (ha_abilita(a, "pilota") or ha_abilita(b, "pilota")) else ""
	var e := await _esito(g, "rendezvous", "Aggancio", mod)
	if e != "S":
		_log("L'aggancio fallisce.", g)
		await _danneggia(g, a, "Aggancio fallito")
		occupato = false
		cambiato.emit()
		return false
	for c in b.comp:
		a.comp.append(c)
	S.veicoli.erase(b)
	_log("%s aggancia due veicoli in %s." % [_nome(g), Dati.nome_luogo(a.luogo)], g)
	occupato = false
	cambiato.emit()
	return true

func separa(g: int, vid: int, ids: Array) -> int:
	var v := veicolo(vid)
	if v.is_empty() or int(v.g) != g or puo_rendezvous(g, v) != "":
		return -1
	var via: Array = v.comp.filter(func(c): return ids.has(int(c.id)))
	var resta: Array = v.comp.filter(func(c): return not ids.has(int(c.id)))
	if via.is_empty() or resta.is_empty():
		return -1
	if astronauti({"comp": via}).size() > posti({"comp": via}) or astronauti({"comp": resta}).size() > posti({"comp": resta}):
		return -1
	occupato = true
	S.azioni_turno += 1
	var mod := "pilota" if ha_abilita(v, "pilota") else ""
	var e := await _esito(g, "rendezvous", "Separazione", mod)
	if e != "S":
		_log("La separazione fallisce.", g)
		await _danneggia(g, v, "Separazione fallita")
		occupato = false
		cambiato.emit()
		return -1
	v.comp = resta
	var n := {"id": _nuovo_id(), "g": g, "luogo": v.luogo, "tempo": int(v.tempo), "comp": via, "arrivo": v.get("arrivo", []).duplicate()}
	S.veicoli.append(n)
	_log("%s separa il veicolo in due in %s." % [_nome(g), Dati.nome_luogo(v.luogo)], g)
	occupato = false
	cambiato.emit()
	return int(n.id)

# ------------------------------------------------------------------ rilevamento, campioni, riparazioni
## luoghi che un veicolo può rilevare da dove si trova
func rilevabili(v: Dictionary) -> Array:
	var r := []
	for m in Dati.manovre_di(v.luogo):
		for x in m.get("rischi", []) + m.get("arrivo", []):
			if x == "rad" and not r.has("radiazione"):
				r.append("radiazione")
			elif x.begins_with("esp:"):
				var l: String = x.substr(4)
				if l != "suborbitale" and not r.has(l) and S.luoghi.has(l):
					r.append(l)
	# il simbolo del telescopio: luoghi osservabili anche se non raggiungibili con una manovra
	for l in Dati.LUOGHI.get(v.luogo, {}).get("ril", []):
		if not r.has(l) and S.luoghi.has(l):
			r.append(l)
	return r

## sonde e capsule integre che non hanno ancora rilevato in questo turno (ognuna una volta per turno)
func rilevatori(v: Dictionary) -> Array:
	return v.comp.filter(func(c): return (c.t in Dati.SONDE or c.t in Dati.CAPSULE) and not c.get("d", false) and int(c.get("ril", -1)) != int(S.get("nturno", 0)))

func puo_rilevare(g: int, v: Dictionary) -> bool:
	return int(v.g) == g and int(v.tempo) == 0 and ha_av(g, "rilevamento") and not rilevatori(v).is_empty() and not rilevabili(v).is_empty()

func rileva(g: int, vid: int, l: String) -> bool:
	var v := veicolo(vid)
	if v.is_empty() or not puo_rilevare(g, v) or not rilevabili(v).has(l):
		return false
	# una Galileo integra fa il rilevamento avanzato
	var chi: Array = rilevatori(v)
	var strum: Dictionary = chi[0]
	for c in chi:
		if c.t == "galileo":
			strum = c
	strum.ril = int(S.get("nturno", 0))
	occupato = true
	S.azioni_turno += 1
	var e := await _esito(g, "rilevamento", "Rilevamento di %s" % Dati.NOMI_ESPLORABILI[l])
	if e != "S":
		_log("Il rilevamento di %s fallisce." % Dati.NOMI_ESPLORABILI[l], g)
		occupato = false
		cambiato.emit()
		return false
	S.giocatori[g].visti[l] = true
	if not rivelato(l):
		var r = await _chiedi(g, {"tipo": "rivela", "luogo": l, "carta": carta_luogo(l), "k": int(S.luoghi[l].carta), "obbligo": false})
		if r:
			_rivela(g, l)
		else:
			_log("%s osserva %s ma tiene per sé quello che ha visto." % [_nome(g), Dati.NOMI_ESPLORABILI[l]], g)
	if strum.t == "galileo":
		_log("La sonda Galileo studia %s nel dettaglio." % Dati.NOMI_ESPLORABILI[l], g)
		for mid in S.missioni.duplicate():
			var m := Dati.missione(mid)
			if m.tipo == "galileo" and m.luogo == l:
				_assegna(g, mid)
	occupato = false
	cambiato.emit()
	return true

## campioni che il veicolo può raccogliere dove si trova
func campioni_possibili(v: Dictionary) -> Array:
	var r := []
	if int(v.tempo) > 0 or v.luogo == "terra" or not ha_lavoratore(v, true):
		return r
	var info: Dictionary = Dati.LUOGHI.get(v.luogo, {})
	if info.get("corpo", false):
		r.append(v.luogo)
	if info.has("campione"):
		r.append(info.campione)
	# geyser di Encelado: una Galileo integra raccoglie il campione dall'orbita di Saturno
	if v.luogo == "orbita_saturno" and rivelato("encelado") and carta_luogo("encelado").get("geyser", false):
		for c in v.comp:
			if c.t == "galileo" and not c.get("d", false):
				r.append("encelado")
				break
	return r

func puo_campionare(v: Dictionary) -> bool:
	return not campioni_possibili(v).is_empty()

func campiona(g: int, vid: int, quale := "") -> bool:
	var v := veicolo(vid)
	if v.is_empty() or int(v.g) != g:
		return false
	var poss := campioni_possibili(v)
	if poss.is_empty():
		return false
	if quale == "" or not poss.has(quale):
		quale = poss[0]
	v.comp.append({"id": _nuovo_id(), "t": "campione", "c": quale})
	S.azioni_turno += 1
	_log("%s raccoglie un campione di %s." % [_nome(g), Dati.NOMI_ESPLORABILI.get(quale, Dati.nome_luogo(quale))], g)
	_controlla_missioni(g)
	cambiato.emit()
	return true

## Outer Planets: un veicolo fatto solo di un carico esploratore integro si sacrifica per esplorare
func puo_scartare_esploratore(v: Dictionary) -> bool:
	return int(v.tempo) == 0 and v.comp.size() == 1 and v.comp[0].t == "esploratore" and not v.comp[0].get("d", false) and v.luogo != "terra"

func scarta_esploratore(g: int, vid: int) -> bool:
	var v := veicolo(vid)
	if v.is_empty() or int(v.g) != g or not puo_scartare_esploratore(v):
		return false
	var l: String = v.luogo
	S.veicoli.erase(v)
	S.azioni_turno += 1
	_log("%s lancia il carico esploratore su %s." % [_nome(g), Dati.nome_luogo(l)], g)
	evento.emit({"e": "distrutto", "g": g, "v": vid, "perche": "esploratore"})
	for mid in S.missioni.duplicate():
		var m := Dati.missione(mid)
		if m.tipo == "esploratore" and m.luogo == l:
			_assegna(g, mid)
	cambiato.emit()
	return true

func puo_rifornirsi(v: Dictionary) -> bool:
	return Dati.e_esplorabile(v.luogo) and S.luoghi.has(v.luogo) and rivelato(v.luogo) and carta_luogo(v.luogo).get("rifornimenti", false) and int(v.tempo) == 0 and ha_lavoratore(v, true)

func rifornisci(g: int, vid: int, n: int) -> bool:
	var v := veicolo(vid)
	if v.is_empty() or int(v.g) != g or not puo_rifornirsi(v) or n <= 0:
		return false
	for k in n:
		v.comp.append({"id": _nuovo_id(), "t": "rifornimenti"})
	S.azioni_turno += 1
	_log("%s raccoglie %d rifornimenti su %s." % [_nome(g), n, Dati.nome_luogo(v.luogo)], g)
	cambiato.emit()
	return true

func unita_rifornimenti(v: Dictionary) -> int:
	var n := 0
	for c in v.comp:
		if c.t in ["rifornimenti", "rifornimenti5"]:
			n += int(Dati.COMPONENTI[c.t].unita)
	return n

func _consuma_rifornimento(v: Dictionary) -> bool:
	for c in v.comp:
		if c.t == "rifornimenti":
			v.comp.erase(c)
			return true
	for c in v.comp:
		if c.t == "rifornimenti5":
			v.comp.erase(c)
			for k in 4:
				v.comp.append({"id": _nuovo_id(), "t": "rifornimenti"})
			return true
	return false

func puo_riparare(v: Dictionary) -> bool:
	if v.luogo == "suborbitale" or not ha_abilita(v, "meccanico") or unita_rifornimenti(v) < 1:
		return false
	for c in v.comp:
		if c.get("d", false) and c.t != "astronauta":
			return true
	return false

func ripara(g: int, vid: int) -> bool:
	var v := veicolo(vid)
	if v.is_empty() or int(v.g) != g or not puo_riparare(v):
		return false
	_consuma_rifornimento(v)
	for c in v.comp:
		if c.t != "astronauta":
			c.d = false
	S.azioni_turno += 1
	_log("Il meccanico di %s consuma un rifornimento e ripara il veicolo." % _nome(g), g)
	cambiato.emit()
	return true

func puo_curare(v: Dictionary) -> bool:
	for c in v.comp:
		if c.t == "astronauta" and c.get("d", false) and ha_abilita(v, "medico", int(c.id)):
			return true
	return false

func cura(g: int, vid: int) -> bool:
	var v := veicolo(vid)
	if v.is_empty() or int(v.g) != g or not puo_curare(v):
		return false
	for c in v.comp:
		if c.t == "astronauta" and c.get("d", false) and ha_abilita(v, "medico", int(c.id)):
			c.d = false
	S.azioni_turno += 1
	_log("Il medico di %s cura gli astronauti a bordo." % _nome(g), g)
	cambiato.emit()
	return true

## cooperazione: soldi o componenti non montati a un'altra agenzia
func dona(g: int, a: int, soldi: int, ids: Array = []) -> bool:
	if g == a or soldi < 0 or S.giocatori[g].soldi < soldi:
		return false
	S.giocatori[g].soldi -= soldi
	S.giocatori[a].soldi += soldi
	for c in S.giocatori[g].magazzino.duplicate():
		if ids.has(int(c.id)):
			S.giocatori[g].magazzino.erase(c)
			S.giocatori[a].magazzino.append(c)
	_log("%s dona a %s $%d%s." % [_nome(g), _nome(a), soldi, (" e %d componenti" % ids.size()) if ids.size() > 0 else ""], g)
	cambiato.emit()
	return true

# =================================================================== missioni
func _assegna(g: int, mid: String) -> void:
	if not S.missioni.has(mid):
		return
	S.missioni.erase(mid)
	S.giocatori[g].missioni.append(mid)
	S.missioni_fatte[mid] = {"g": g, "anno": S.anno}
	var m := Dati.missione(mid)
	for i in S.giocatori.size():
		if i != g:
			S.giocatori[i].soldi += Dati.PREMIO_ALTRI
	evento.emit({"e": "missione", "g": g, "m": mid})
	_log("MISSIONE COMPIUTA: %s completa «%s» (%s). Le altre agenzie ricevono $10." % [_nome(g), m.nome, "1 punto" if int(m.punti) == 1 else "%d punti" % int(m.punti)], g)
	_controlla_fine()

func _soddisfa(g: int, m: Dictionary) -> bool:
	match m.tipo:
		"spazio":
			for v in veicoli_di(g):
				if nello_spazio(v.luogo) and v.luogo != "perso" and ha_lavoratore(v):
					return true
		"luogo":
			for v in veicoli_di(g):
				if v.luogo == m.luogo and int(v.tempo) == 0 and ha_lavoratore(v):
					return true
		"campione":
			for v in veicoli_di(g):
				if v.luogo == "terra" or ha_scienziato(v):
					for c in v.comp:
						if c.t == "campione" and c.get("c", "") == m.luogo:
							return true
		"vita":
			for v in veicoli_di(g):
				if v.luogo == "terra" or ha_scienziato(v):
					for c in v.comp:
						if c.t == "campione" and rivelato(c.get("c", "")) and carta_luogo(c.c).get("vita", false):
							return true
		"uomo":
			for v in veicoli_di(g):
				if v.luogo == "terra":
					for a in astronauti(v):
						for l in a.get("vis", []):
							if (m.luogo == "spazio" and l != "terra") or l == m.luogo:
								return true
	return false

## Outer Planets: uno scienziato in salute esamina i campioni a bordo del suo veicolo
func ha_scienziato(v: Dictionary) -> bool:
	return int(v.tempo) == 0 and ha_abilita(v, "scienziato")

func _controlla_missioni(g: int) -> void:
	for mid in S.missioni.duplicate():
		var m := Dati.missione(mid)
		if m.tipo in ["stazione", "rivela", "galileo", "esploratore"]:
			continue
		if _soddisfa(g, m):
			_assegna(g, mid)
	# gli astronauti tornati sulla Terra ricominciano da capo (la missione si fa una volta sola)

func _controlla_stazioni() -> void:
	# missioni di inizio anno, dalla meno preziosa alla più preziosa; a pari merito chi ha meno punti
	for mid in S.missioni.duplicate():
		var m := Dati.missione(mid)
		if m.tipo != "stazione":
			continue
		var chi := []
		var dove: Array = m.get("luoghi", [m.get("luogo", "")])
		for g in S.giocatori.size():
			for v in veicoli_di(g):
				if int(v.tempo) > 0 and m.get("luogo", "") != "spazio":
					continue
				if (m.get("luogo", "") == "spazio" and nello_spazio(v.luogo) and v.luogo != "perso") or dove.has(v.luogo):
					if not astronauti(v).is_empty():
						chi.append(g)
						break
		if chi.is_empty():
			continue
		chi.shuffle()
		chi.sort_custom(func(a, b): return punti(a) < punti(b))
		_assegna(int(chi[0]), mid)

func _controlla_impossibili() -> void:
	for mid in S.missioni.duplicate():
		var m := Dati.missione(mid)
		var imp := false
		if m.tipo in ["luogo", "campione", "uomo", "esploratore"] and S.luoghi.has(m.get("luogo", "")):
			if rivelato(m.luogo) and carta_luogo(m.luogo).get("distrutto", false):
				imp = true
		if m.tipo == "vita":
			imp = true
			for l in S.luoghi:
				var puo_vita := false
				for k in Dati.CARTE_LUOGO[l]:
					if k.get("vita", false):
						puo_vita = true
				if not puo_vita:
					continue
				if not rivelato(l) or (carta_luogo(l).get("vita", false) and not carta_luogo(l).get("distrutto", false)):
					imp = false
		if imp:
			S.missioni.erase(mid)
			_log("La missione «%s» è diventata impossibile e lascia il gioco." % m.nome)
			evento.emit({"e": "impossibile", "m": mid})

func _controlla_fine() -> void:
	if S.finita:
		return
	if S.missioni.is_empty():
		_fine("Non restano missioni da compiere.")
		return
	if S.giocatori.size() < 2:
		return
	var resto := 0
	for mid in S.missioni:
		resto += int(Dati.missione(mid).punti)
	var ordine := range(S.giocatori.size())
	ordine.sort_custom(func(a, b): return punti(a) > punti(b))
	var primo: int = ordine[0]
	var imbattibile := true
	for i in ordine.slice(1):
		if punti(i) + resto >= punti(primo):
			imbattibile = false
	if imbattibile:
		_fine("%s ha un vantaggio ormai imbattibile." % _nome(primo))

func _fine(perche: String) -> void:
	S.finita = true
	S.fase = "fine"
	var migliore := -1
	var best := -999
	for g in S.giocatori.size():
		if punti(g) > best:
			best = punti(g)
			migliore = g
	if S.giocatori.size() == 1:
		var resto := 0
		for mid in S.missioni:
			resto += int(Dati.missione(mid).punti)
		S.vincitore = 0 if punti(0) > resto else -1
		_log("Fine della partita: %s. Punti %d contro %d delle missioni non compiute: %s." % [perche, punti(0), resto, "VITTORIA" if S.vincitore == 0 else "sconfitta"])
	else:
		S.vincitore = migliore
		_log("Fine della partita: %s Vince %s con %d punti." % [perche, _nome(migliore), best])
	evento.emit({"e": "fine", "vincitore": S.vincitore})
	cambiato.emit()

# =================================================================== anni e turni
func _inizio_anno() -> void:
	for p in S.giocatori:
		p.soldi = Dati.FONDI_ANNUI
	_log("—— Anno %d: ogni agenzia riceve $%d. ——" % [S.anno, Dati.FONDI_ANNUI])
	_controlla_stazioni()
	# campioni consegnati sulla Terra: minerali in soldi, oggetti alieni in conoscenza
	for v in S.veicoli.duplicate():
		if v.luogo != "terra":
			continue
		var g := int(v.g)
		for c in v.comp.duplicate():
			if c.t != "campione" or not rivelato(c.get("c", "")):
				continue
			var carta := carta_luogo(c.c)
			if carta.has("minerali"):
				S.giocatori[g].soldi += int(carta.minerali)
				v.comp.erase(c)
				_log("%s vende il campione di minerali di %s: +$%d." % [_nome(g), Dati.NOMI_ESPLORABILI[c.c], int(carta.minerali)], g)
			elif carta.get("alieno", false):
				v.comp.erase(c)
				S.giocatori[g].alieni = int(S.giocatori[g].get("alieni", 0)) + 1
				_log("%s studia il campione alieno di %s." % [_nome(g), Dati.NOMI_ESPLORABILI[c.c]], g)
		if v.comp.is_empty():
			S.veicoli.erase(v)
	# ordine dei turni: chi ha meno punti comincia
	var ordine := range(S.giocatori.size())
	var spareggio := {}
	for g in ordine:
		spareggio[g] = rng.randi_range(1, 8) * 10 + rng.randi_range(0, 9)
	ordine.sort_custom(func(a, b): return punti_missioni(a) < punti_missioni(b) or (punti_missioni(a) == punti_missioni(b) and spareggio[a] < spareggio[b]))
	S.ordine = ordine
	S.turno = 0
	S.passi = 0
	S.azioni_turno = 0
	S.fase = "turni"
	cambiato.emit()

## oggetti alieni da usare: avanzamento nuovo senza esiti o togliere gli esiti da uno
func usa_alieno(g: int, scelta: Dictionary) -> bool:
	var p: Dictionary = S.giocatori[g]
	if int(p.get("alieni", 0)) <= 0:
		return false
	if scelta.has("nuovo") and not p.av.has(scelta.nuovo):
		p.av[scelta.nuovo] = []
		_log("%s ottiene %s senza esiti grazie alla tecnologia aliena." % [_nome(g), Dati.AVANZAMENTI[scelta.nuovo].nome], g)
	elif scelta.has("pulisci") and p.av.has(scelta.pulisci):
		for e in p.av[scelta.pulisci]:
			S.scarti.append(e)
		p.av[scelta.pulisci] = []
		p.scoperto.erase(scelta.pulisci)
		_log("%s toglie tutti gli esiti da %s grazie alla tecnologia aliena." % [_nome(g), Dati.AVANZAMENTI[scelta.pulisci].nome], g)
	else:
		return false
	p.alieni = int(p.alieni) - 1
	cambiato.emit()
	return true

## fine del turno del giocatore corrente: manovre automatiche, poi tocca al prossimo.
## Se un giro intero passa senza azioni, l'anno finisce.
func fine_turno(g: int) -> void:
	if S.finita or g_corrente() != g:
		return
	occupato = true
	S.nturno = int(S.get("nturno", 0)) + 1
	for v in veicoli_di(g).duplicate():
		if int(v.tempo) > 0 or not S.veicoli.has(v):
			continue
		for m in Dati.manovre_di(v.luogo):
			if m.get("auto", false):
				_log("Manovra automatica: il veicolo di %s lascia %s." % [_nome(g), Dati.nome_luogo(v.luogo)], g)
				var da: String = v.luogo
				v.luogo = m.a
				evento.emit({"e": "manovra", "g": g, "v": int(v.id), "da": da, "a": m.a, "anni": 0})
				await _rischi_partenza(g, v, m, 0)
				break
	_controlla_missioni(g)
	occupato = false
	if S.finita:
		return
	if int(S.azioni_turno) > 0:
		S.passi = 0
	else:
		S.passi = int(S.passi) + 1
	S.azioni_turno = 0
	if int(S.passi) >= S.ordine.size():
		await fine_anno()
	else:
		S.turno = (int(S.turno) + 1) % S.ordine.size()
		cambiato.emit()

func fine_anno() -> void:
	S.fase = "fine_anno"
	occupato = true
	_log("—— Fine del %d ——" % S.anno)
	# 1. sulla Terra si ripara e si guarisce
	for v in S.veicoli:
		if v.luogo == "terra":
			for c in v.comp:
				c.d = false
	for p in S.giocatori:
		for c in p.magazzino:
			c.d = false
	# 2. sopravvivenza fuori dalla Terra
	for g in S.giocatori.size():
		for v in veicoli_di(g).duplicate():
			if v.luogo == "terra" or not S.veicoli.has(v):
				continue
			await _sopravvivenza(g, v)
	# 3. calendario
	S.anno = int(S.anno) + 1
	if int(S.anno) > int(S.get("anno_fine", Dati.ANNO_FINE)):
		occupato = false
		_fine("Il calendario è finito.")
		return
	# 4. clessidre: chi arriva affronta i rischi d'arrivo
	for g in S.giocatori.size():
		for v in veicoli_di(g).duplicate():
			if int(v.tempo) <= 0 or not S.veicoli.has(v):
				continue
			v.tempo = int(v.tempo) - 1
			if int(v.tempo) == 0:
				_log("Il veicolo di %s arriva a %s." % [_nome(g), Dati.nome_luogo(v.luogo)], g)
				var ok := true
				for r in v.get("arrivo", []):
					if await _rischio(g, v, r) != "ok":
						ok = false
						break
				v.arrivo = []
				if ok and S.veicoli.has(v):
					_arrivato(v)
				_controlla_missioni(g)
	# 5. rischi di fine anno (Outer Planets): colpiscono i veicoli sul luogo, anche quelli con clessidre
	for g in S.giocatori.size():
		for v in veicoli_di(g).duplicate():
			if not S.veicoli.has(v):
				continue
			for r in Dati.LUOGHI.get(v.luogo, {}).get("fine_anno", []):
				if not S.veicoli.has(v):
					break
				_log("Fine anno: il veicolo di %s in %s affronta i pericoli del luogo." % [_nome(g), Dati.nome_luogo(v.luogo)], g)
				await _rischio(g, v, r)
	occupato = false
	if S.finita:
		return
	_inizio_anno()

func _sopravvivenza(g: int, v: Dictionary) -> void:
	var ast := astronauti(v)
	# astronauti ancora inabili muoiono
	for a in ast:
		if a.get("d", false):
			await _uccidi(g, v, a, "non curato in tempo")
	# supporto vitale per ogni capsula integra (anche vuota)
	var capsule: Array = v.comp.filter(func(c): return c.t in ["vostok", "eagle", "apollo", "aldrin"] and not c.get("d", false))
	var posti_ok := 0
	var mod := "meccanico" if ha_abilita(v, "meccanico") else ""
	for c in capsule:
		if not ha_av(g, "supporto"):
			break
		var e := await _esito(g, "supporto", "Supporto vitale %s" % Dati.COMPONENTI[c.t].nome, mod)
		if e == "S":
			posti_ok += int(Dati.COMPONENTI[c.t].posti)
		else:
			_log("Il supporto vitale della capsula %s cede." % Dati.COMPONENTI[c.t].nome, g)
	ast = astronauti(v)
	for a in ast.slice(posti_ok):
		await _uccidi(g, v, a, "supporto vitale assente")
	# rifornimenti: uno ogni cinque astronauti
	ast = astronauti(v)
	if not ast.is_empty():
		var serve := int(ceil(ast.size() / 5.0))
		var nutriti := 0
		for k in serve:
			if _consuma_rifornimento(v):
				nutriti += 5
		for a in ast.slice(nutriti):
			await _uccidi(g, v, a, "senza rifornimenti")
		if nutriti > 0:
			_log("Gli astronauti di %s consumano %d rifornimenti." % [_nome(g), mini(serve, int(ceil(nutriti / 5.0)))], g)

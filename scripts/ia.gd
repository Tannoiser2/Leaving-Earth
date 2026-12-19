class_name IA
extends RefCounted
## Agenzia spaziale guidata dal computer.
## Strategia (dai consigli dei giocatori esperti di Leaving Earth):
##  - si parte con missioni economiche (razzo sonda con 3 Juno, satellite) che servono anche a collaudare i razzi;
##  - si pagano $5 per togliere i fallimenti appena escono: un avanzamento "pulito" vale più di qualsiasi componente;
##  - i soldi non si accumulano da un anno all'altro: ciò che avanza si spende in componenti per il progetto successivo;
##  - ogni missione si pianifica a ritroso, stadio per stadio (come nel capitolo «Pianificare le missioni»);
##  - il rilevamento costa poco e vale tante missioni di esplorazione;
##  - gli astronauti si rischiano solo con gli avanzamenti collaudati (pochi esiti rimasti).

var R: Regole
var g := 0
var livello := 2   # 1 prudente/lento, 2 normale, 3 esperto

func _init(regole: Regole, giocatore: int) -> void:
	R = regole
	g = giocatore

# =================================================================== percorsi
## percorsi da un luogo a un altro: liste di manovre {da,a,diff,anni,rischi}. Cerca i più economici in difficoltà totale.
static func percorsi(da: String, a: String, max_n := 3) -> Array:
	var trovati := []
	var coda := [[da]]
	while not coda.is_empty() and trovati.size() < 40:
		var p: Array = coda.pop_front()
		var ultimo: String = p[-1]
		if ultimo == a:
			trovati.append(p)
			continue
		if p.size() > 8:
			continue
		for m in Dati.LUOGHI.get(ultimo, {}).get("manovre", []):
			if m.get("auto", false) and m.a == "perso":
				continue
			if p.has(m.a):
				continue
			var n := p.duplicate()
			n.append(m.a)
			coda.append(n)
	var out := []
	for p in trovati:
		var mv := []
		var tot := 0
		var anni := 0
		for i in p.size() - 1:
			var m := Dati.manovra(p[i], p[i + 1])
			var x := m.duplicate()
			x.da = p[i]
			mv.append(x)
			tot += int(m.get("diff", 0))
			anni += int(m.get("anni", 0))
		out.append({"luoghi": p, "manovre": mv, "diff": tot, "anni": anni})
	out.sort_custom(func(x, y): return x.diff * 10 + x.anni < y.diff * 10 + y.anni)
	return out.slice(0, max_n)

# =================================================================== razzi
## combinazione di razzi più economica per spingere `carico` con difficoltà `diff`.
## disponibili: tipi di razzo utilizzabili. limite: {tipo: quanti} (per scegliere fra quelli a bordo) o {}.
static var _memo := {}
static func combinazione(carico: int, diff: int, disponibili: Array, limite := {}) -> Dictionary:
	if diff <= 0:
		return {"razzi": {}, "massa": 0, "costo": 0, "spinta": 0, "n": 0}
	var chiave := "%d|%d|%s|%s" % [carico, diff, ",".join(disponibili), str(limite)]
	if _memo.has(chiave):
		return _memo[chiave]
	var mx := {}
	var base := {"saturn": 5, "soyuz": 7, "atlas": 7, "juno": 9}
	for t in ["saturn", "soyuz", "atlas", "juno"]:
		if not disponibili.has(t):
			mx[t] = 0
		elif limite.is_empty():
			mx[t] = base[t]
		else:
			mx[t] = int(limite.get(t, 0))
	var best := {}
	var bp := 1 << 40
	for a in range(mx.saturn + 1):
		for b in range(mx.soyuz + 1):
			for c in range(mx.atlas + 1):
				for d in range(mx.juno + 1):
					var n := a + b + c + d
					if n == 0:
						continue
					var m := a * 20 + b * 9 + c * 4 + d
					var s := a * 200 + b * 80 + c * 27 + d * 4
					if s < (carico + m) * diff:
						continue
					var co := a * 15 + b * 8 + c * 5 + d
					var pt := co * 1000 + n * 30 + m
					if pt < bp:
						bp = pt
						var r := {}
						if a: r.saturn = a
						if b: r.soyuz = b
						if c: r.atlas = c
						if d: r.juno = d
						best = {"razzi": r, "massa": m, "costo": co, "spinta": s, "n": n}
					break  # con più juno costa solo di più
	_memo[chiave] = best
	return best

## pianifica a ritroso: manovre (in avanti) e massa del carico utile dopo ogni manovra.
## carichi[i] = massa che deve arrivare a destinazione della manovra i (senza i razzi di quella manovra).
static func piano_stadi(manovre: Array, carichi: Array, disponibili: Array) -> Dictionary:
	var stadi := []
	stadi.resize(manovre.size())
	var sopra := 0   # massa dei razzi degli stadi successivi
	var costo := 0
	for i in range(manovre.size() - 1, -1, -1):
		var m: Dictionary = manovre[i]
		var carico: int = int(carichi[i]) + sopra
		var c := combinazione(carico, int(m.get("diff", 0)) if not m.get("auto", false) else 0, disponibili)
		if c.is_empty():
			return {}
		stadi[i] = c.razzi
		sopra += int(c.massa)
		costo += int(c.costo)
	return {"stadi": stadi, "massa_razzi": sopra, "costo": costo}

# =================================================================== progetti
## un progetto: cosa costruire per una missione
func progetto(mid: String) -> Dictionary:
	var m := Dati.missione(mid)
	var p := {}
	match m.tipo:
		"spazio":
			p = _p_viaggio(["sonda"], "suborbitale", false, [])
		"luogo":
			p = _p_viaggio(["sonda"], m.luogo, false, [])
		"rivela":
			p = _p_rivela(m.luogo)
		"campione":
			p = _p_viaggio(["sonda"], m.luogo, true, [], true)
		"vita":
			var dove := ""
			for l in ["luna", "marte", "venere"]:
				if R.rivelato(l) and R.carta_luogo(l).get("vita", false):
					dove = l
			if dove == "":
				for l in ["luna", "marte", "venere"]:
					if R.conosce(g, l) and R.carta_luogo(l).get("vita", false):
						dove = l
			if dove != "":
				p = _p_viaggio(["sonda"], dove, true, [], true)
		"uomo":
			if m.luogo == "spazio":
				p = _p_viaggio(["vostok", "astronauta"], "suborbitale", false, ["rientro"])
			else:
				p = _p_viaggio(["vostok", "astronauta"], m.luogo, true, ["rientro"])
		"stazione":
			if m.luogo == "spazio":
				p = _p_viaggio(["vostok", "astronauta", "rifornimenti"], "orbita_terrestre", false, ["rientro", "supporto"])
				if not p.is_empty():
					p.resta = true
	if p.is_empty():
		return {}
	p.missione = mid
	p.punti = int(m.punti)
	return p

func _p_rivela(l: String) -> Dictionary:
	if l == "radiazione":
		return {}
	# rilevamento da un'orbita vicina: costa poco e non rischia l'atterraggio
	var vicino := {"luna": "sorvolo_lunare", "marte": "sorvolo_marte", "venere": "sorvolo_venere", "mercurio": "sorvolo_mercurio",
		"phobos": "orbita_marte", "cerere": "interno"}
	var p := _p_viaggio(["sonda"], vicino.get(l, ""), false, ["rilevamento"])
	if not p.is_empty():
		p.rileva = l
	return p

## viaggio con carico utile fino a `dest`, eventuale ritorno sulla Terra con campione.
## Prova più percorsi e più insiemi di razzi e tiene il più economico (ricerche comprese).
func _p_viaggio(carico: Array, dest: String, ritorno: bool, req: Array, campione := false) -> Dictionary:
	if dest == "" or (R.S.luoghi.has(dest) and R.conosce(g, dest) and R.carta_luogo(dest).get("distrutto", false)):
		return {}
	var andate := percorsi("terra", dest, 4)
	var ritorni := percorsi(dest, "terra", 3) if ritorno else [{"manovre": []}]
	var posseduti: Array = Dati.RAZZI.filter(func(t): return R.ha_av(g, t))
	var insiemi := [posseduti]
	for t in Dati.RAZZI:
		if not posseduti.has(t):
			insiemi.append(posseduti + [t])
	if posseduti.size() < 3:
		insiemi.append(Dati.RAZZI.duplicate())
	var migliore := {}
	for an in andate:
		for ri in ritorni:
			var manovre: Array = an.manovre + ri.manovre
			var dove_campione: int = an.manovre.size() - 1 if ritorno else -1
			for ins in insiemi:
				var p := _p_calcola(carico, manovre, dove_campione, req, campione, ins)
				if p.is_empty():
					continue
				if migliore.is_empty() or p.costo + p.ricerca < migliore.costo + migliore.ricerca:
					migliore = p
	if not migliore.is_empty():
		migliore.dest = dest
	return migliore

func _p_calcola(carico: Array, manovre: Array, dove_campione: int, req: Array, campione: bool, razzi_ok: Array) -> Dictionary:
	if razzi_ok.is_empty():
		return {}
	var avz: Array = req.duplicate()
	for t in carico:
		var rq: String = Dati.COMPONENTI[t].req
		if rq != "" and not avz.has(rq):
			avz.append(rq)
	var anni := 0
	for m in manovre:
		anni += int(m.get("anni", 0))
		for r in m.get("rischi", []) + m.get("arrivo", []):
			if r == "att" and not avz.has("atterraggio"):
				avz.append("atterraggio")
	var massa := 0
	for t in carico:
		massa += int(Dati.COMPONENTI[t].massa)
	var carichi := []
	for i in manovre.size():
		carichi.append(massa + (1 if campione and i > dove_campione else 0))
	var piano := piano_stadi(manovre, carichi, razzi_ok)
	if piano.is_empty():
		return {}
	for st in piano.stadi:
		for t in st:
			if not avz.has(t):
				avz.append(t)
	var costo := int(piano.costo)
	for t in carico:
		costo += int(Dati.COMPONENTI[t].costo)
	var ricerca := 0
	for a in avz:
		if not R.ha_av(g, a):
			ricerca += Dati.COSTO_RICERCA
	return {"carico": carico, "manovre": manovre, "carichi": carichi, "stadi": piano.stadi, "costo": costo,
		"ricerca": ricerca, "avanzamenti": avz, "anni": anni, "campione_dopo": dove_campione}

func valuta(p: Dictionary) -> float:
	if p.is_empty():
		return -1.0
	var anni_rimasti := Dati.ANNO_FINE - int(R.S.anno)
	if int(p.anni) > anni_rimasti:
		return -1.0
	var spesa := float(p.costo + p.ricerca) + 4.0
	var v := float(p.punti) / spesa
	# rischio: ogni avanzamento non collaudato pesa
	for a in p.avanzamenti:
		v *= 0.93 if R.esiti_su(g, a) > 0 or not R.ha_av(g, a) else 1.0
	if p.carico.has("astronauta"):
		v *= 0.85
	# i progetti lunghi valgono meno a fine partita
	v /= 1.0 + 0.08 * float(p.anni)
	return v

func scegli_progetto(nuovo := false) -> Dictionary:
	# si resta fedeli al progetto avviato finché è possibile (altrimenti si sprecano ricerche e soldi)
	var pl: Dictionary = R.S.giocatori[g]
	var attuale: String = pl.get("ia_progetto", "")
	if not nuovo and attuale != "" and R.S.missioni.has(attuale) and not _in_corso(attuale):
		var pa := progetto(attuale)
		if valuta(pa) > 0.0:
			return pa
	var migliore := {}
	var best := 0.0
	for mid in R.S.missioni:
		# chi ha già un veicolo in volo per quella missione non la ripianifica
		if _in_corso(mid):
			continue
		var p := progetto(mid)
		var v := valuta(p)
		if v > best:
			best = v
			migliore = p
	if not nuovo:
		pl.ia_progetto = migliore.get("missione", "")
	return migliore

func _in_corso(mid: String) -> bool:
	for v in R.veicoli_di(g):
		if v.get("piano", {}).get("missione", "") == mid:
			return true
	return false

# =================================================================== decisioni
func decidi(r: Dictionary):
	var p: Dictionary = R.S.giocatori[g]
	match r.tipo:
		"esito":
			if r.esito != "S":
				return p.soldi >= r.costo
			# togliere un successo conviene se restano altri esiti: si "ripulisce" l'avanzamento
			if R.esiti_su(g, r.av) < 2:
				return false
			if r.av in ["atterraggio", "rientro", "supporto", "rendezvous"]:
				return p.soldi >= 10
			return p.soldi >= 16
		"danno":
			return _scegli_danno(r)
		"rivela":
			return true
		"spinta":
			var v := R.veicolo(int(r.veicolo))
			var scelte: Array = r.scelte
			var tot := 0
			var presi := []
			for id in scelte:
				for c in v.comp:
					if int(c.id) == int(id) and c.t in Dati.RAZZI:
						presi.append(int(id))
						tot += int(Dati.COMPONENTI[c.t].spinta)
				if tot >= int(r.mancano):
					return presi
			return []
		"atterraggio_opz":
			return false
		"alieno":
			return {}
	return R._default(r)

func _scegli_danno(r: Dictionary) -> int:
	var v := R.veicolo(int(r.veicolo))
	var ordine := ["ionico", "juno", "atlas", "soyuz", "saturn", "sonda", "eagle", "aldrin", "apollo", "vostok", "astronauta"]
	var best: int = int(r.scelte[0])
	var bi := 99
	for id in r.scelte:
		for c in v.comp:
			if int(c.id) == int(id):
				var i := ordine.find(c.t)
				if i >= 0 and i < bi:
					bi = i
					best = int(id)
	return best

# =================================================================== turno
## gioca un turno intero dell'agenzia
var assemblati := 0

func gioca_turno() -> void:
	assemblati = 0
	var giri := 0
	while giri < 30 and R.puo_agire(g) and not R.S.finita:
		giri += 1
		var fatto := false
		# 1. veicoli in volo con un piano
		for v in R.veicoli_di(g).duplicate():
			if not R.S.veicoli.has(v):
				continue
			if await _porta_avanti(v):
				fatto = true
		if R.S.finita:
			return
		# 2. tecnologia aliena
		if int(R.S.giocatori[g].get("alieni", 0)) > 0:
			_usa_alieno()
			fatto = true
		# 3. nuovo progetto
		if await _costruisci():
			fatto = true
		if not fatto:
			break
	# soldi avanzati: ricerche utili per il futuro
	await _spendi_avanzi()
	if R.puo_agire(g):
		await R.fine_turno(g)

func _usa_alieno() -> void:
	var p: Dictionary = R.S.giocatori[g]
	var peggiore := ""
	var n := 0
	for a in p.av:
		if p.av[a].size() > n:
			n = p.av[a].size()
			peggiore = a
	if peggiore != "":
		R.usa_alieno(g, {"pulisci": peggiore})
	else:
		for a in ["saturn", "atterraggio", "rientro", "supporto", "soyuz"]:
			if not p.av.has(a):
				R.usa_alieno(g, {"nuovo": a})
				return

## compra ciò che serve al progetto migliore; quando c'è tutto assembla e lancia
func _costruisci() -> bool:
	var p := scegli_progetto()
	if p.is_empty():
		return false
	# missione con equipaggio e avanzamenti non collaudati: prima un volo di prova senza astronauti
	if p.carico.has("astronauta"):
		var t := _collaudo(p)
		if not t.is_empty():
			p = t
	if p.get("vuoto", false):
		return false
	var pl: Dictionary = R.S.giocatori[g]
	var fatto := false
	# avanzamenti
	for a in p.avanzamenti:
		if not R.ha_av(g, a):
			if pl.soldi >= Dati.COSTO_RICERCA:
				await R.ricerca(g, a)
				fatto = true
			else:
				return fatto
	# elenco componenti richiesti
	var serve := {}
	for t in p.carico:
		serve[t] = int(serve.get(t, 0)) + 1
	for st in p.stadi:
		for t in st:
			serve[t] = int(serve.get(t, 0)) + int(st[t])
	# ciò che c'è già in magazzino
	var ha := {}
	for c in pl.magazzino:
		if not c.get("d", false):
			ha[c.t] = int(ha.get(c.t, 0)) + 1
	var mancano := false
	# prima i pezzi più cari: un razzo grande si compra appena possibile
	var tipi := serve.keys()
	tipi.sort_custom(func(a, b): return int(Dati.COMPONENTI[a].costo) > int(Dati.COMPONENTI[b].costo))
	for t in tipi:
		while int(ha.get(t, 0)) < int(serve[t]):
			if R.puo_comprare(g, t) == "":
				R.compra(g, t, 1, _abilita_voluta(p))
				ha[t] = int(ha.get(t, 0)) + 1
				fatto = true
			else:
				mancano = true
				break
	if mancano:
		return fatto
	# assembla con esattamente i pezzi richiesti
	var ids := []
	var conta := serve.duplicate()
	for c in pl.magazzino:
		if int(conta.get(c.t, 0)) > 0 and not c.get("d", false):
			conta[c.t] = int(conta[c.t]) - 1
			ids.append(int(c.id))
	assemblati += 1
	if assemblati > 3:
		return fatto
	var vid := R.assembla(g, ids)
	if vid < 0:
		return fatto
	if not str(p.missione).begins_with("collaudo"):
		R.S.giocatori[g].ia_progetto = ""
	else:
		var cl: Dictionary = R.S.giocatori[g].get("collaudi", {})
		var a: String = str(p.missione).substr(9)
		cl[a] = int(cl.get(a, 0)) + 1
		R.S.giocatori[g].collaudi = cl
	var v := R.veicolo(vid)
	v.piano = {"missione": p.missione, "manovre": p.manovre, "carichi": p.carichi, "stadi": p.stadi, "i": 0,
		"campione_dopo": p.campione_dopo, "rileva": p.get("rileva", ""), "resta": p.get("resta", false)}
	await _porta_avanti(v)
	return true

## volo di prova per un avanzamento critico ancora pieno di esiti (rientro, atterraggio, supporto vitale)
func _collaudo(p: Dictionary) -> Dictionary:
	if int(R.S.anno) >= 1971:
		return {}
	var pl: Dictionary = R.S.giocatori[g]
	if not pl.has("collaudi"):
		pl.collaudi = {}
	for a in ["rientro", "atterraggio", "supporto"]:
		if not p.avanzamenti.has(a) or not R.ha_av(g, a) or R.esiti_su(g, a) < 2:
			continue
		var id: String = "collaudo_" + a
		if int(pl.collaudi.get(a, 0)) >= 2 and not _in_corso(id):
			continue
		if _in_corso(id):
			return {"vuoto": true, "carico": [], "stadi": [], "avanzamenti": [], "missione": id, "manovre": []}
		var t := {}
		match a:
			"rientro":
				t = _p_viaggio(["vostok"], "orbita_terrestre", true, ["rientro"])
			"atterraggio":
				t = _p_viaggio(["sonda"], "luna", false, [])
			"supporto":
				t = _p_viaggio(["vostok"], "orbita_terrestre", false, ["supporto"])
				if not t.is_empty():
					t.resta = true
		if t.is_empty():
			continue
		t.missione = id
		t.punti = 0
		return t
	return {}

func _abilita_voluta(p: Dictionary) -> String:
	for m in p.manovre:
		for r in m.get("rischi", []) + m.get("arrivo", []):
			if r == "att":
				return "pilota"
	return "meccanico" if p.get("resta", false) else "pilota"

## esegue le prossime manovre del piano di un veicolo
func _porta_avanti(v: Dictionary) -> bool:
	if not v.has("piano") or int(v.tempo) > 0:
		# veicoli senza piano sulla Terra: si smontano; in una zona di sorvolo finirebbero persi
		return false
	var pi: Dictionary = v.piano
	var fatto := false
	var passi := 0
	while R.S.veicoli.has(v) and int(v.tempo) == 0 and passi < 12:
		passi += 1
		var i := int(pi.i)
		# rilevamento
		if pi.get("rileva", "") != "" and i >= pi.manovre.size():
			var l: String = pi.rileva
			if not R.rivelato(l) and R.rilevabili(v).has(l):
				await R.rileva(g, int(v.id), l)
				fatto = true
				if not R.rivelato(l) and R.S.veicoli.has(v):
					# riprova finché ci sono esiti da togliere (il prossimo turno)
					return fatto
			pi.rileva = ""
		# campione
		if i - 1 == int(pi.campione_dopo) and not _ha_campione(v) and R.puo_campionare(v):
			R.campiona(g, int(v.id))
			fatto = true
		if i >= pi.manovre.size():
			# arrivato: se resta (stazione) aspetta, altrimenti sulla Terra si smonta
			if v.luogo == "terra" and R.S.veicoli.has(v):
				v.erase("piano")
			return fatto
		var m: Dictionary = pi.manovre[i]
		if m.da != v.luogo:
			# fuori rotta: ripianifica da qui
			return fatto
		var anni := int(m.get("anni", 0))
		var razzi := _scegli_razzi(v, i)
		if razzi.is_empty() and int(m.get("diff", 0)) > 0 and not m.get("auto", false):
			if v.luogo == "terra":
				# mancano razzi (uno è esploso o si è guastato): si smonta, i pezzi tornano in magazzino
				var mid: String = pi.missione
				R.smonta(g, int(v.id))
				if not mid.begins_with("collaudo"):
					R.S.giocatori[g].ia_progetto = mid
				return true
			return fatto
		var esito = await R.manovra(g, int(v.id), m.a, anni, razzi)
		fatto = true
		if esito != "ok":
			return fatto
		pi.i = i + 1
	return fatto

func _ha_campione(v: Dictionary) -> bool:
	for c in v.comp:
		if c.t == "campione":
			return true
	return false

## sceglie i razzi da accendere per la manovra i: quelli dello stadio previsto; se qualcuno è
## danneggiato cerca un'alternativa fra quelli a bordo che non servono agli stadi successivi
func _scegli_razzi(v: Dictionary, i: int) -> Array:
	var pi: Dictionary = v.piano
	var m: Dictionary = pi.manovre[i]
	var diff := int(m.get("diff", 0))
	if m.get("auto", false) or diff == 0:
		return []
	var bordo := {}
	for c in v.comp:
		if c.t in Dati.RAZZI and not c.get("d", false):
			bordo[c.t] = int(bordo.get(c.t, 0)) + 1
	# razzi riservati agli stadi successivi
	var dopo := {}
	for j in range(i + 1, pi.stadi.size()):
		for t in pi.stadi[j]:
			dopo[t] = int(dopo.get(t, 0)) + int(pi.stadi[j][t])
	var liberi := {}
	for t in bordo:
		liberi[t] = maxi(0, int(bordo[t]) - int(dopo.get(t, 0)))
	var massa_tot := R.massa(v)
	var voluti: Dictionary = pi.stadi[i] if i < pi.stadi.size() else {}
	var ok := true
	var spinta := 0
	for t in voluti:
		if int(liberi.get(t, 0)) < int(voluti[t]):
			ok = false
		spinta += int(voluti[t]) * int(Dati.COMPONENTI[t].spinta)
	if not ok or spinta < massa_tot * diff:
		# alternativa: fra i razzi liberi (massa dei razzi compresa nel totale già a bordo)
		var c := _comb_bordo(massa_tot, diff, liberi)
		if c.is_empty():
			c = _comb_bordo(massa_tot, diff, bordo)
		if c.is_empty():
			return []
		voluti = c
	var ids := []
	var conta := voluti.duplicate()
	for c in v.comp:
		if c.t in Dati.RAZZI and not c.get("d", false) and int(conta.get(c.t, 0)) > 0:
			conta[c.t] = int(conta[c.t]) - 1
			ids.append(int(c.id))
	ids.sort_custom(func(a, b): return _massa_id(v, a) < _massa_id(v, b))
	return ids

## combinazione fra razzi già a bordo: la massa totale del veicolo è fissa (i razzi accesi si staccano dopo)
func _comb_bordo(massa_tot: int, diff: int, lim: Dictionary) -> Dictionary:
	var best := {}
	var bs := 1 << 40
	for a in range(int(lim.get("saturn", 0)) + 1):
		for b in range(int(lim.get("soyuz", 0)) + 1):
			for c in range(int(lim.get("atlas", 0)) + 1):
				for d in range(int(lim.get("juno", 0)) + 1):
					var s := a * 200 + b * 80 + c * 27 + d * 4
					if a + b + c + d == 0 or s < massa_tot * diff:
						continue
					if s < bs:
						bs = s
						best = {}
						if a: best.saturn = a
						if b: best.soyuz = b
						if c: best.atlas = c
						if d: best.juno = d
	return best

func _massa_id(v: Dictionary, id: int) -> int:
	for c in v.comp:
		if int(c.id) == id:
			return int(Dati.COMPONENTI[c.t].massa)
	return 0

## soldi avanzati a fine turno: un avanzamento utile, o componenti per i progetti futuri
func _spendi_avanzi() -> void:
	var p: Dictionary = R.S.giocatori[g]
	if not R.puo_agire(g):
		return
	await _prove_a_terra()
	var voglia := ["juno", "atlas", "rilevamento", "soyuz", "atterraggio", "rientro", "saturn", "supporto", "rendezvous"]
	for a in voglia:
		if p.soldi >= Dati.COSTO_RICERCA and not R.ha_av(g, a):
			# solo se servirà per qualche missione ancora in gioco
			if _serve_av(a):
				await R.ricerca(g, a)
	# il resto in razzi per il prossimo progetto
	var prossimo := scegli_progetto()
	if not prossimo.is_empty() and _in_corso(prossimo.missione):
		prossimo = {}
	if not prossimo.is_empty():
		for st in prossimo.stadi:
			for t in st:
				var ha := 0
				for c in p.magazzino:
					if c.t == t:
						ha += 1
				var vuole := int(st[t])
				while ha < vuole and R.puo_comprare(g, t) == "":
					R.compra(g, t)
					ha += 1

## collaudo a terra (trucco dei giocatori esperti): un razzo da solo prova a salire in orbita;
## non ce la fa, ma si pesca un esito e si può pagare per togliere i fallimenti. Costa solo il razzo.
func _prove_a_terra() -> void:
	var p: Dictionary = R.S.giocatori[g]
	var prossimo := scegli_progetto()
	var servono := {}
	if not prossimo.is_empty():
		for st in prossimo.stadi:
			for t in st:
				servono[t] = true
	for t in ["juno", "atlas", "soyuz", "saturn"]:
		if not servono.has(t) or not R.ha_av(g, t) or R.esiti_su(g, t) < 2:
			continue
		var costo := int(Dati.COMPONENTI[t].costo)
		# serve il razzo e almeno $5 per togliere un eventuale fallimento
		var prove := 0
		while prove < 2 and p.soldi >= costo + 5 and R.esiti_su(g, t) >= 2 and R.puo_agire(g):
			prove += 1
			R.compra(g, t)
			var id := -1
			for c in p.magazzino:
				if c.t == t and not c.get("d", false):
					id = int(c.id)
			if id < 0:
				break
			var vid := R.assembla(g, [id])
			if vid < 0:
				break
			var v := R.veicolo(vid)
			v.piano = {"missione": "prova", "manovre": [], "stadi": [], "i": 0, "campione_dopo": -1}
			await R.manovra(g, vid, "orbita_terrestre", 0, [id])
			# il razzo rimasto (danneggiato) torna in magazzino; se è esploso il veicolo non c'è più
			if R.S.veicoli.has(v):
				R.smonta(g, vid)

func _serve_av(a: String) -> bool:
	for mid in R.S.missioni:
		var pr := progetto(mid)
		if not pr.is_empty() and pr.avanzamenti.has(a):
			return true
	return false

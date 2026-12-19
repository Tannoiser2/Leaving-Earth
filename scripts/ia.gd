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
## ricerca "al meglio" sui percorsi semplici, dal più economico (difficoltà ×10 + anni); aero = usa anche l'aerofrenata
static func percorsi(da: String, a: String, max_n := 3, aero := false) -> Array:
	var out := []
	var coda := [{"luoghi": [da], "chiavi": [], "costo": 0}]
	var espansi := 0
	while not coda.is_empty() and out.size() < max_n and espansi < 4000:
		# estrae il percorso più economico
		var bi := 0
		for k in coda.size():
			if int(coda[k].costo) < int(coda[bi].costo):
				bi = k
		var p: Dictionary = coda[bi]
		coda.remove_at(bi)
		espansi += 1
		var ultimo: String = p.luoghi[-1]
		if ultimo == a:
			var mv := []
			var tot := 0
			var anni := 0
			for i in p.chiavi.size():
				var m := Dati.manovra(p.luoghi[i], p.chiavi[i])
				var x := m.duplicate()
				x.da = p.luoghi[i]
				x.k = p.chiavi[i]
				mv.append(x)
				tot += int(m.get("diff", 0))
				anni += int(m.get("anni", 0))
			out.append({"luoghi": p.luoghi, "manovre": mv, "diff": tot, "anni": anni})
			continue
		if p.luoghi.size() > 10:
			continue
		for m in Dati.manovre_di(ultimo):
			if m.a == "perso" or p.luoghi.has(m.a):
				continue
			if m.get("aero", false) and not aero:
				continue
			var n := {"luoghi": p.luoghi + [m.a], "chiavi": p.chiavi + [Dati.chiave(m)],
				"costo": int(p.costo) + int(m.get("diff", 0)) * 10 + int(m.get("anni", 0)) + 1}
			coda.append(n)
	return out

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
	var base := {"saturn": 5, "proton": 5, "soyuz": 7, "atlas": 7, "juno": 9}
	for t in ["saturn", "proton", "soyuz", "atlas", "juno"]:
		if not disponibili.has(t):
			mx[t] = 0
		elif limite.is_empty():
			mx[t] = base[t]
		else:
			mx[t] = int(limite.get(t, 0))
	var best := {}
	var bp := 1 << 40
	for a in range(mx.saturn + 1):
		for e in range(mx.proton + 1):
			for b in range(mx.soyuz + 1):
				for c in range(mx.atlas + 1):
					for d in range(mx.juno + 1):
						var n := a + e + b + c + d
						if n == 0:
							continue
						var m := a * 20 + e * 6 + b * 9 + c * 4 + d
						var s := a * 200 + e * 70 + b * 80 + c * 27 + d * 4
						if s < (carico + m) * diff:
							continue
						var co := a * 15 + e * 12 + b * 8 + c * 5 + d
						var pt := co * 1000 + n * 30 + m
						if pt < bp:
							bp = pt
							var r := {}
							if a: r.saturn = a
							if e: r.proton = e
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
			p = _p_viaggio(["sonda"], m.get("luogo", m.get("luoghi", [""])[0]), false, [])
		"rivela":
			if m.has("luoghi"):
				p = _p_rivela_molti(m.luoghi)
			else:
				p = _p_rivela(m.luogo)
		"galileo":
			p = _p_viaggio(["galileo"], _vicino(m.luogo), false, ["rilevamento"])
			if not p.is_empty():
				p.galileo = m.luogo
		"esploratore":
			p = _p_viaggio(["esploratore"], m.luogo, false, [])
			if not p.is_empty():
				p.esploratore = true
		"campione":
			var dest: String = "orbita_saturno" if m.luogo == "saturno" else m.luogo
			p = _p_viaggio(["sonda"], dest, true, [], true)
			if not p.is_empty():
				p.campione_luogo = m.luogo
		"habitat":
			# habitat spaziale dove non si attraversa l'atmosfera (bruciarebbe)
			if m.luogo in ["orbita_terrestre", "orbita_marte", "luna"]:
				p = _p_viaggio(["habitat_spazio"], m.luogo, false, ["sintesi"])
				if not p.is_empty():
					p.resta = true
		"esperimento":
			var equip := ["apollo", "astronauta", "mod_scienza", "esperimento"]
			p = _p_viaggio(equip, m.luogo, true, ["rientro", "rilevamento"])
			if not p.is_empty():
				p.esperimento = true
		"vita":
			var dove := ""
			if R.st():
				for l in R.S.luoghi:
					if R.ha_vita(l) and Dati.LUOGHI.get(l, {}).get("corpo", false):
						dove = l
			for l in R.S.luoghi:
				if R.rivelato(l) and R.carta_luogo(l).get("vita", false) and Dati.LUOGHI.get(l, {}).get("corpo", false):
					dove = l
			if dove == "":
				for l in R.S.luoghi:
					if R.conosce(g, l) and R.carta_luogo(l).get("vita", false) and Dati.LUOGHI.get(l, {}).get("corpo", false):
						dove = l
			if dove != "":
				p = _p_viaggio(["sonda"], dove, true, [], true)
				if not p.is_empty():
					p.campione_luogo = dove
		"uomo":
			var lu: String = m.get("luogo", m.get("luoghi", [""])[0])
			if lu == "spazio":
				p = _p_viaggio(["vostok", "astronauta"], "suborbitale", false, ["rientro"])
			else:
				p = _p_viaggio(["vostok", "astronauta"], lu, true, ["rientro"])
		"stazione":
			if m.luogo == "spazio":
				p = _p_viaggio(["vostok", "astronauta", R.tipo_viveri()], "orbita_terrestre", false, ["rientro", "supporto"])
				if not p.is_empty():
					p.resta = true
	if p.is_empty():
		return {}
	p.missione = mid
	p.punti = int(m.punti)
	# Stations: un equipaggio che resta nel luogo dell'occupazione frutta gettoni ogni anno
	if R.st() and p.get("resta", false) and p.carico.has("astronauta") and R.S.get("occupazione", "") != "":
		var mo := Dati.missione(R.S.occupazione)
		if mo.luogo == p.get("dest", ""):
			var anni_rimasti := int(R.S.get("anno_fine", Dati.ANNO_FINE)) - int(R.S.anno) - int(p.anni)
			p.punti += int(float(mo.gettoni) * clampf(float(anni_rimasti), 0.0, 4.0) * 0.6)
	return p

## da dove si rileva comodamente un luogo
func _vicino(l: String) -> String:
	return {"luna": "sorvolo_lunare", "marte": "sorvolo_marte", "venere": "sorvolo_venere", "mercurio": "sorvolo_mercurio",
		"phobos": "orbita_marte", "cerere": "interno", "giove": "sorvolo_giove", "io": "sorvolo_giove", "europa": "sorvolo_giove",
		"ganimede": "sorvolo_giove", "callisto": "sorvolo_giove", "saturno": "sorvolo_saturno", "titano": "sorvolo_saturno",
		"encelado": "sorvolo_saturno", "urano": "sorvolo_urano", "nettuno": "sorvolo_nettuno"}.get(l, "")

func _p_rivela(l: String) -> Dictionary:
	if l == "radiazione":
		return {}
	# rilevamento da un'orbita vicina: costa poco e non rischia l'atterraggio
	var p := _p_viaggio(["sonda"], _vicino(l), false, ["rilevamento"])
	if not p.is_empty():
		p.rileva = [l]
	return p

## più luoghi da rivelare: serve un punto di osservazione stabile (un'orbita) da cui si vedano tutti
func _p_rivela_molti(luoghi: Array) -> Dictionary:
	var resta := luoghi.filter(func(l): return not R.rivelato(l))
	if resta.is_empty():
		return {}
	for punto in ["orbita_giove", "orbita_saturno"]:
		var vede := R.rilevabili({"luogo": punto, "comp": []})
		var tutti := true
		for l in resta:
			if not vede.has(l):
				tutti = false
		if tutti:
			var p := _p_viaggio(["sonda", "sonda"], punto, false, ["rilevamento"])
			if not p.is_empty():
				p.rileva = resta
			return p
	return {}

## viaggio con carico utile fino a `dest`, eventuale ritorno sulla Terra con campione.
## Prova più percorsi e più insiemi di razzi e tiene il più economico (ricerche comprese).
func _p_viaggio(carico: Array, dest: String, ritorno: bool, req: Array, campione := false) -> Dictionary:
	if dest == "" or (R.S.luoghi.has(dest) and R.conosce(g, dest) and R.carta_luogo(dest).get("distrutto", false)):
		return {}
	var aero := R.ha_av(g, "aerofrenata") and R.esiti_su(g, "aerofrenata") <= 1
	var andate := percorsi("terra", dest, 4, aero)
	var ritorni := percorsi(dest, "terra", 3, aero) if ritorno else [{"manovre": []}]
	var tutti_razzi: Array = Dati.razzi().filter(func(t): return R.ha_av(g, t) or not R.motivo_ricerca(g, t).begins_with("serve prima"))
	var posseduti: Array = Dati.razzi().filter(func(t): return R.ha_av(g, t))
	var insiemi := [posseduti]
	for t in tutti_razzi:
		if not posseduti.has(t):
			insiemi.append(posseduti + [t])
	if posseduti.size() < 3:
		insiemi.append(tutti_razzi.duplicate())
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
	var anno := int(R.S.anno)
	for k in manovre.size():
		var m: Dictionary = manovre[k]
		# fionde: solo negli anni del calendario; nei luoghi stabili si può aspettare, nei sorvoli no
		if m.has("fionda"):
			var anni_ok: Array = Dati.FIONDE.get(m.fionda, [])
			var instabile := false
			for x in Dati.manovre_di(m.da):
				if x.get("auto", false):
					instabile = true
			if not anni_ok.has(anno):
				if instabile:
					return {}
				var prossimo := -1
				for y in anni_ok:
					if int(y) > anno:
						prossimo = int(y)
						break
				if prossimo < 0:
					return {}
				anni += prossimo - anno
				anno = prossimo
		anni += int(m.get("anni", 0))
		anno += int(m.get("anni", 0))
		for r in m.get("rischi", []) + m.get("arrivo", []):
			if r == "att" and not avz.has("atterraggio"):
				avz.append("atterraggio")
			if r == "aero" and not avz.has("aerofrenata"):
				avz.append("aerofrenata")
	# Stations, equipaggi che passano un anno nello spazio: due astronauti (medici, si curano a vicenda),
	# medicinali, cibo e supporto vitale (salute mentale e malattie uccidono chi resta inabile)
	var medico := false
	# Stations: un equipaggio può restare nello spazio a fine anno anche per un imprevisto: supporto vitale e un po' di cibo sempre
	if R.st() and carico.has("astronauta") and anni == 0:
		carico = carico.duplicate()
		carico.append("cibo")
		for a in ["supporto"]:
			if not avz.has(a):
				avz.append(a)
	if R.st() and carico.has("astronauta") and anni >= 1:
		carico = carico.duplicate()
		if carico.count("astronauta") < 2:
			carico.append("astronauta")
			if carico.has("vostok"):
				carico[carico.find("vostok")] = "apollo"
		# una capsula Aldrin in più: tanti posti liberi (niente crolli per la salute mentale) e schermo dalla radiazione;
		# al rientro brucia vuota, gli astronauti tornano nell'Apollo
		if not carico.has("aldrin"):
			carico.append("aldrin")
		var ast := carico.count("astronauta")
		for k in int(ceil(float(ast) / 5.0)) * anni:
			carico.append("cibo")
		carico.append("medicinali")
		carico.append("medicinali")
		medico = true
		for a in ["supporto", "rientro"] if carico.has("apollo") else ["supporto"]:
			if not avz.has(a):
				avz.append(a)
		for t in carico:
			var rq2: String = Dati.COMPONENTI[t].req
			if rq2 != "" and not avz.has(rq2):
				avz.append(rq2)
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
			ricerca += R.costo_ricerca(a)
	return {"carico": carico, "manovre": manovre, "carichi": carichi, "stadi": piano.stadi, "costo": costo,
		"ricerca": ricerca, "avanzamenti": avz, "anni": anni, "campione_dopo": dove_campione, "medico": medico}

func valuta(p: Dictionary) -> float:
	if p.is_empty():
		return -1.0
	var anni_rimasti := int(R.S.get("anno_fine", Dati.ANNO_FINE)) - int(R.S.anno)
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
	var po := _p_occupazione()
	if valuta(po) > best:
		migliore = po
		best = valuta(po)
	for pe in _p_esplorazioni():
		if valuta(pe) > best:
			migliore = pe
			best = valuta(pe)
	if not nuovo:
		pl.ia_progetto = migliore.get("missione", "")
	return migliore

## Stations: una sonda che atterra in un luogo rivelato pesca una caratteristica; vale quanto le carte da punti del mazzo
## (in media, contando la composizione rimasta, non l'ordine) meno il rischio di perdere la sonda
func _p_esplorazioni() -> Array:
	var out := []
	if not R.st():
		return out
	for l in R.S.get("caratt", {}):
		if _in_corso("esplora_" + l) or not Dati.LUOGHI.get(l, {}).get("corpo", false):
			continue
		var mazzo: Array = R.S.caratt[l].mazzo
		if mazzo.is_empty():
			continue
		# luogo ancora coperto: rivelarlo da lontano apre caratteristiche e vita
		if not R.rivelato(l):
			if R.conosce(g, l):
				continue
			var pr := _p_rivela(l)
			if not pr.is_empty():
				pr.missione = "esplora_" + l
				pr.punti = 1.5
				out.append(pr)
			continue
		if not R.puo_esplorare_caratt(l):
			continue
		var ev := 0.0
		var ev_rit := 0.0
		for k in mazzo:
			var f: Dictionary = Dati.CARATTERISTICHE[l][int(k)]
			if f.l == "B":
				ev += float(f.get("punti", 0))
			elif f.l in ["E", "I", "J", "L"]:
				ev_rit += float(f.get("punti", 0)) + float(f.get("soldi", 0)) / 10.0
			elif f.l == "K":
				ev -= 0.5
		ev /= float(mazzo.size())
		ev_rit /= float(mazzo.size())
		var p := {}
		if ev_rit > 0.4:
			p = _p_viaggio(["sonda"], l, true, [], true)
			if not p.is_empty():
				p.campione_luogo = l
				p.punti = ev + ev_rit
		if p.is_empty() and ev > 0.3:
			p = _p_viaggio(["sonda"], l, false, [])
			if not p.is_empty():
				p.punti = ev
		if p.is_empty():
			continue
		p.missione = "esplora_" + l
		out.append(p)
	return out

## Stations, occupazione orbitale: un equipaggio di due in orbita con cibo per qualche anno, poi rientra (passo 1c)
func _p_occupazione() -> Dictionary:
	if not R.st() or R.S.get("occupazione", "") == "":
		return {}
	var mo := Dati.missione(R.S.occupazione)
	if mo.luogo != "orbita_terrestre" or _in_corso("occupazione"):
		return {}
	for v in R.veicoli_di(g):
		if v.luogo == "orbita_terrestre" and not R.astronauti(v).is_empty():
			return {}
	var anni_rimasti := int(R.S.get("anno_fine", Dati.ANNO_FINE)) - int(R.S.anno)
	var anni := clampi(anni_rimasti, 0, 4)
	if anni < 1:
		return {}
	var carico := ["apollo", "astronauta", "astronauta", "medicinali"]
	for k in anni:
		carico.append("cibo")
	var p := _p_viaggio(carico, "orbita_terrestre", false, ["rientro", "supporto"])
	if p.is_empty():
		return {}
	p.missione = "occupazione"
	p.resta = true
	p.punti = float(mo.gettoni) * float(anni) * 0.7
	return p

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
		"esplora_caratt":
			# con astronauti a bordo non si rischia l'oceano di polvere
			var ve := R.veicolo(int(r.veicolo))
			return ve.is_empty() or R.astronauti(ve).is_empty()
		"scegli_caratt":
			var best: int = int(r.scelte[0])
			var bv := -99
			for k in r.scelte:
				var f: Dictionary = Dati.CARATTERISTICHE[r.luogo][int(k)]
				var val := int(f.get("punti", 0)) + int(f.get("soldi", 0)) / 10
				if f.l == "K": val = -50
				if f.l == "A": val = -5
				if f.l in ["G", "H"] and R.S.missioni.has("st_vita_rilievo"): val += 10
				if val > bv:
					bv = val
					best = int(k)
			return best
		"costruisci":
			return true
	return R._default(r)

func _scegli_danno(r: Dictionary) -> int:
	var v := R.veicolo(int(r.veicolo))
	var ordine := ["ionico", "juno", "atlas", "soyuz", "proton", "saturn", "sonda", "esploratore", "galileo", "eagle", "aldrin", "apollo", "vostok", "astronauta"]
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
	# partenza rapida (Outer Planets): due avanzamenti gratis senza esiti, i più rischiosi
	for a in ["saturn", "atterraggio", "rientro", "soyuz", "supporto", "atlas"]:
		if int(R.S.giocatori[g].get("gratis", 0)) <= 0:
			break
		if R.motivo_ricerca(g, a) == "":
			await R.ricerca(g, a)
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
		# 1b. cure e riparazioni in volo
		for v in R.veicoli_di(g).duplicate():
			if not R.S.veicoli.has(v) or v.luogo == "terra":
				continue
			if R.astronauti(v).any(func(a): return a.get("d", false)) and R.puo_curare(v):
				R.cura(g, int(v.id))
			if v.comp.any(func(c): return c.t != "astronauta" and c.get("d", false)) and R.puo_riparare(v):
				R.ripara(g, int(v.id))
		# 1c. equipaggi in orbita terrestre che non hanno più motivo di restare (missione fatta) o restano senza cibo: a casa
		for v in R.veicoli_di(g).duplicate():
			if R.S.veicoli.has(v) and await _rientra_se_serve(v):
				fatto = true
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

func _rientra_se_serve(v: Dictionary) -> bool:
	if v.luogo != "orbita_terrestre" or int(v.tempo) > 0:
		return false
	var ast := R.astronauti(v)
	if ast.is_empty():
		return false
	var pi: Dictionary = v.get("piano", {})
	if not pi.is_empty() and int(pi.get("i", 0)) < pi.get("manovre", []).size():
		return false
	var fame: bool = R._unita(v, R.tipo_viveri()) < int(ceil(ast.size() / 5.0))
	var mid: String = pi.get("missione", "")
	var inutile: bool = mid == "" or not R.S.missioni.has(mid)
	if R.st() and R.S.get("occupazione", "") != "" and Dati.missione(R.S.occupazione).luogo == "orbita_terrestre" and not fame:
		inutile = false
	if not fame and not inutile:
		return false
	if not v.comp.any(func(c): return R.e_capsula(c) and Dati.COMPONENTI[c.t].get("scudo", false) or c.t in ["vostok", "apollo", "aldrin", "shuttle"]):
		return false
	var esito = await R.manovra(g, int(v.id), "terra", 0, [])
	if esito == "ok" and R.S.veicoli.has(v):
		v.erase("piano")
	return true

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
			if R.motivo_ricerca(g, a) == "":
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
		"campione_dopo": p.campione_dopo, "rileva": p.get("rileva", []), "resta": p.get("resta", false),
		"galileo": p.get("galileo", ""), "esploratore": p.get("esploratore", false), "campione_luogo": p.get("campione_luogo", ""),
		"esperimento": p.get("esperimento", false), "medico": p.get("medico", false)}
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
	if p.get("medico", false):
		return "medico"
	if p.get("esperimento", false) and R.S.espansioni.has("op"):
		return "scienziato"
	for m in p.manovre:
		for r in m.get("rischi", []) + m.get("arrivo", []):
			if r == "att":
				return "pilota"
	return "meccanico" if p.get("resta", false) else "pilota"

## esegue le prossime manovre del piano di un veicolo
func _porta_avanti(v: Dictionary) -> bool:
	if int(v.tempo) > 0:
		return false
	# veicoli sulla Terra senza piano, o tornati giù fuori rotta (un volo suborbitale ricade a fine turno):
	# si smontano e i pezzi tornano in magazzino, altrimenti restano bloccati e si ricomprano all'infinito
	if v.luogo == "terra":
		var pv: Dictionary = v.get("piano", {})
		var ip := int(pv.get("i", 0))
		var bloccato: bool = pv.is_empty() or ip >= pv.get("manovre", []).size() or pv.manovre[ip].da != "terra"
		if bloccato:
			var mid: String = pv.get("missione", "")
			if R.smonta(g, int(v.id)):
				if mid != "" and R.S.missioni.has(mid):
					R.S.giocatori[g].ia_progetto = mid
				return true
			return false
	if not v.has("piano"):
		return false
	var pi: Dictionary = v.piano
	var fatto := false
	var passi := 0
	while R.S.veicoli.has(v) and int(v.tempo) == 0 and passi < 12:
		passi += 1
		var i := int(pi.i)
		# rilevamento (uno per sonda per turno)
		var da_rilevare: Array = []
		var rv = pi.get("rileva", [])
		if rv is Array:
			da_rilevare = rv
		elif str(rv) != "":
			da_rilevare = [str(rv)]
		if not da_rilevare.is_empty() and i >= pi.manovre.size():
			for l in da_rilevare.duplicate():
				if R.rivelato(l):
					da_rilevare.erase(l)
					continue
				if not R.S.veicoli.has(v) or not R.puo_rilevare(g, v) or not R.rilevabili(v).has(l):
					break
				await R.rileva(g, int(v.id), l)
				fatto = true
				if R.rivelato(l):
					da_rilevare.erase(l)
			pi.rileva = da_rilevare
			if not da_rilevare.is_empty() and R.S.veicoli.has(v):
				return fatto
		# rilevamento avanzato con la Galileo
		if pi.get("galileo", "") != "" and i >= pi.manovre.size():
			var lg: String = pi.galileo
			if _missione_galileo(lg) == "":
				pi.galileo = ""
			elif R.puo_rilevare(g, v) and R.rilevabili(v).has(lg):
				await R.rileva(g, int(v.id), lg)
				return true
			else:
				return fatto
		# carico esploratore
		if pi.get("esploratore", false) and i >= pi.manovre.size() and R.puo_scartare_esploratore(v):
			R.scarta_esploratore(g, int(v.id))
			return true
		# esperimento (Stations)
		if pi.get("esperimento", false) and i - 1 == int(pi.campione_dopo) and R.puo_esperimento(v):
			R.esegui_esperimento(g, int(v.id))
			fatto = true
		# campione
		if not pi.get("esperimento", false) and i - 1 == int(pi.campione_dopo) and not _ha_campione(v) and R.puo_campionare(v):
			R.campiona(g, int(v.id), pi.get("campione_luogo", ""))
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
		if R.motivo_manovra(m) != "":
			# fionda non ancora disponibile: si aspetta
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
		var esito = await R.manovra(g, int(v.id), m.get("k", m.a), anni, razzi)
		fatto = true
		if esito != "ok":
			return fatto
		pi.i = i + 1
	return fatto

func _missione_galileo(l: String) -> String:
	for mid in R.S.missioni:
		var m := Dati.missione(mid)
		if m.tipo == "galileo" and m.luogo == l:
			return mid
	return ""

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
		for e in range(int(lim.get("proton", 0)) + 1):
			for b in range(int(lim.get("soyuz", 0)) + 1):
				for c in range(int(lim.get("atlas", 0)) + 1):
					for d in range(int(lim.get("juno", 0)) + 1):
						var s := a * 200 + e * 70 + b * 80 + c * 27 + d * 4
						if a + e + b + c + d == 0 or s < massa_tot * diff:
							continue
						if s < bs:
							bs = s
							best = {}
							if a: best.saturn = a
							if e: best.proton = e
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
		if R.motivo_ricerca(g, a) == "":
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
	for t in ["juno", "atlas", "soyuz", "proton", "saturn"]:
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

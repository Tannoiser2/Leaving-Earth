extends SceneTree
## prova delle imprese congiunte di Stations: si forma un'impresa, usa gli avanzamenti dell'azionista,
## compie una missione senza pagare le altre, divide i punti e si scioglie quando un'agenzia ha tutte le quote
func _init() -> void:
	var r := Regole.new()
	var ias := []
	r.decisore = func(g, req): return ias[g].decidi(req) if g < ias.size() else r._default(req)
	r.nuova_partita([{"nome": "A", "tipo": "ia"}, {"nome": "B", "tipo": "ia"}, {"nome": "C", "tipo": "ia"}], "normale", 77, {"espansioni": ["st"]})
	for i in 3:
		ias.append(IA.new(r, i))
	r.S.missioni.append("st_satellite")
	var g := r.g_corrente()
	var socio := (g + 1) % 3
	r.S.giocatori[g].soldi = 100
	await r.ricerca(g, "juno")
	r.S.giocatori[g].av["juno"] = []
	var j: int = await r.forma_impresa(g, "iri", socio, 7)
	assert(j == 3, "impresa non formata")
	print("impresa ", r.S.giocatori[j].nome, " quote ", r.S.giocatori[j].quote, " commercia ", r.commerciante(g), r.commerciante(socio), r.commerciante(3 - g - socio))
	r.S.giocatori[j].soldi = 20
	r.S.attore = g
	assert(r.puo_agire(j))
	assert(r.ha_av(j, "juno"))
	for k in 3:
		r.compra(j, "juno")
	r.compra(j, "sonda")
	var ids: Array = r.S.giocatori[j].magazzino.map(func(c): return int(c.id))
	var vid := r.assembla(j, ids)
	var soldi_prima: Array = [r.S.giocatori[0].soldi, r.S.giocatori[1].soldi, r.S.giocatori[2].soldi]
	var esito = await r.manovra(j, vid, "suborbitale", 0, [])
	r.veicolo(vid).luogo = "orbita_terrestre"
	if r.veicolo(vid).comp.is_empty():
		r.veicolo(vid).comp.append({"id": 999, "t": "sonda"})
	r._controlla_missioni(j)
	print("manovra ", esito, " missioni impresa ", r.S.giocatori[j].missioni)
	print("soldi prima ", soldi_prima, " dopo ", [r.S.giocatori[0].soldi, r.S.giocatori[1].soldi, r.S.giocatori[2].soldi])
	print("punti impresa ", r._punti_propri(j), " punti A ", r.punti(g), " socio ", r.punti(socio))
	# il socio cede le sue quote: g ha tutto e l'impresa si scioglie
	r.cedi_quote(socio, g, j, 3)
	print("sciolta ", r.S.giocatori[j].get("sciolta", false), " missioni di A ", r.S.giocatori[g].missioni, " veicoli di A ", r.veicoli_di(g).size())
	quit()

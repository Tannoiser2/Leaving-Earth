extends SceneTree
## percorre il tutorial con le azioni che chiede e controlla che ogni passo si compia
var R: Regole
var passo := 0
var ia: IA

func dopo(a: Dictionary) -> void:
	while passo < Tutorial.PASSI.size():
		if Tutorial.PASSI[passo].get("avanti", false):
			passo += 1
			continue
		if Tutorial.compiuto(R, passo, a):
			print("  passo %d compiuto: %s" % [passo, Tutorial.PASSI[passo].titolo])
			passo += 1
			a = {}
		else:
			break

func decidi(g, r):
	if g == 1:
		return ia.decidi(r)
	if r.tipo == "esito":
		return r.esito != "S" and R.S.giocatori[0].soldi >= r.costo
	return R._default(r)

func ids(t: String, n: int) -> Array:
	var l := []
	for c in R.S.giocatori[0].magazzino:
		if c.t == t and l.size() < n:
			l.append(int(c.id))
	return l

func razzi(v: Dictionary, t: String, n: int) -> Array:
	var l := []
	for c in v.comp:
		if c.t == t and not c.get("d", false) and l.size() < n:
			l.append(int(c.id))
	return l

func fine() -> void:
	await R.fine_turno(0)
	dopo({"t": "fine_turno"})
	while R.g_corrente() == 1 and not R.S.finita:
		await R.fine_turno(1)

func _init() -> void:
	R = Regole.new()
	R.decisore = decidi
	R.nuova_partita([{"nome": "Tu", "agenzia": "nasa"}, {"nome": "Sergej", "agenzia": "okb", "tipo": "ia"}], "normale", 1957)
	Tutorial.prepara(R)
	ia = IA.new(R, 1)
	dopo({})
	await R.ricerca(0, "juno"); dopo({"t": "ricerca", "av": "juno"})
	R.compra(0, "juno", 3); R.compra(0, "sonda"); dopo({"t": "compra"})
	var v := R.assembla(0, ids("juno", 3) + ids("sonda", 1)); dopo({"t": "assembla"})
	var es = await R.manovra(0, v, "suborbitale", 0, razzi(R.veicolo(v), "juno", 3)); dopo({"t": "manovra"})
	await fine()
	await fine()
	print("anno ", R.S.anno, " soldi ", R.S.giocatori[0].soldi)
	await R.ricerca(0, "soyuz"); dopo({"t": "ricerca", "av": "soyuz"})
	R.compra(0, "soyuz"); R.compra(0, "sonda")
	v = R.assembla(0, ids("soyuz", 1) + ids("sonda", 1)); dopo({"t": "assembla"})
	es = await R.manovra(0, v, "orbita_terrestre", 0, razzi(R.veicolo(v), "soyuz", 1)); dopo({"t": "manovra"})
	print("primo lancio Soyuz: ", es, " soldi ", R.S.giocatori[0].soldi)
	await fine()
	await fine()
	print("anno ", R.S.anno)
	es = await R.manovra(0, v, "orbita_terrestre", 0, razzi(R.veicolo(v), "soyuz", 1)); dopo({"t": "manovra"})
	print("secondo lancio: ", es)
	await R.ricerca(0, "rilevamento"); dopo({"t": "ricerca", "av": "rilevamento"})
	R.compra(0, "soyuz"); R.compra(0, "juno"); R.compra(0, "sonda"); dopo({"t": "compra"})
	print("soldi ", R.S.giocatori[0].soldi)
	await fine()
	await fine()
	print("anno ", R.S.anno)
	R.compra(0, "soyuz"); dopo({"t": "compra"})
	v = R.assembla(0, ids("soyuz", 2) + ids("juno", 1) + ids("sonda", 1)); dopo({"t": "assembla"})
	es = await R.manovra(0, v, "suborbitale", 0, razzi(R.veicolo(v), "soyuz", 1)); dopo({"t": "manovra"})
	es = await R.manovra(0, v, "orbita_terrestre", 0, razzi(R.veicolo(v), "soyuz", 1)); dopo({"t": "manovra"})
	es = await R.manovra(0, v, "sorvolo_lunare", 0, razzi(R.veicolo(v), "juno", 1)); dopo({"t": "manovra"})
	await R.rileva(0, v, "luna"); dopo({"t": "rileva"})
	print("passo finale ", passo, " su ", Tutorial.PASSI.size(), " missioni ", R.S.giocatori[0].missioni)
	for d in R.S.diario.slice(-12):
		print(d.a, " ", d.t)
	quit()

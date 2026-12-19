extends SceneTree
## prova veloce del motore: una partita con decisioni di default
func _init() -> void:
	var r := Regole.new()
	r.nuova_partita([{"nome": "A"}, {"nome": "B"}], "normale", 42)
	print("missioni: ", r.S.missioni)
	var g: int = r.g_corrente()
	await r.ricerca(g, "juno")
	r.compra(g, "juno", 3)
	r.compra(g, "sonda")
	var ids: Array = r.S.giocatori[g].magazzino.map(func(c): return int(c.id))
	var v: int = r.assembla(g, ids)
	var vv: Dictionary = r.veicolo(v)
	var razzi: Array = vv.comp.filter(func(c): return c.t == "juno").map(func(c): return int(c.id))
	var es = await r.manovra(g, v, "suborbitale", 0, razzi)
	print("esito manovra: ", es, " soldi ", r.S.giocatori[g].soldi)
	await r.fine_turno(g)
	for d in r.S.diario:
		print(d.t)
	quit()

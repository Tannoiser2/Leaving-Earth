extends SceneTree
func _init() -> void:
	var r := Regole.new()
	r.nuova_partita([{"nome": "A"}, {"nome": "B"}, {"nome": "C"}], "normale", 1001)
	var ia := IA.new(r, 2)
	for mid in r.S.missioni:
		var p := ia.progetto(mid)
		if p.is_empty():
			print(mid, " -> niente"); continue
		print(mid, " costo ", p.costo, " ric ", p.ricerca, " anni ", p.anni, " carico ", p.carico, " val ", ia.valuta(p))
		for i in p.manovre.size():
			print("   ", p.manovre[i].da, "->", p.manovre[i].a, " d", p.manovre[i].get("diff",0), " carico ", p.carichi[i], " razzi ", p.stadi[i])
	quit()

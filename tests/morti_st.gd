extends SceneTree
func _init() -> void:
	var cause := {}
	for n in 3:
		var r := Regole.new()
		var ias := []
		r.decisore = func(g, req): return ias[g].decidi(req)
		r.nuova_partita([{"nome": "A", "tipo": "ia"}, {"nome": "B", "tipo": "ia"}, {"nome": "C", "tipo": "ia"}], "normale", 100 + n, {"espansioni": ["st"]})
		for i in 3:
			ias.append(IA.new(r, i))
		var passi := 0
		while not r.S.finita and passi < 4000:
			passi += 1
			var g := r.g_corrente()
			await ias[g].gioca_turno()
		for riga in r.S.diario:
			var t := str(riga.t)
			if t.contains("muore"):
				var k := t.get_slice("(", 1).get_slice(")", 0) if t.contains("(") else t.substr(0, 60)
				cause[k] = int(cause.get(k, 0)) + 1
	print(cause)
	quit()

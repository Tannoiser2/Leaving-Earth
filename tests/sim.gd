extends SceneTree
## partite automatiche fra IA: controlla che il motore non si blocchi e stampa i risultati
func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var n := 3
	var gioc := 3
	var diff := "normale"
	for a in args:
		if a.begins_with("n="): n = int(a.substr(2))
		if a.begins_with("g="): gioc = int(a.substr(2))
		if a.begins_with("d="): diff = a.substr(2)
	var verbose := args.has("v")
	for k in n:
		var r := Regole.new()
		var lista := []
		for i in gioc:
			lista.append({"nome": "IA%d" % (i + 1), "tipo": "ia"})
		var ias := []
		r.decisore = func(g, req): return ias[g].decidi(req)
		if args.has("traccia"):
			r.evento.connect(func(e): if e.e == "log": print(r.S.anno, " ", e.t))
		var esp := []
		if args.has("op"): esp.append("op")
		if args.has("st"): esp.append("st")
		r.nuova_partita(lista, diff, 1000 + k, {"espansioni": esp, "rapido": args.has("rapido")})
		for i in gioc:
			ias.append(IA.new(r, i))
		var passi := 0
		while not r.S.finita and passi < 4000:
			passi += 1
			await ias[r.g_corrente()].gioca_turno()
		var riga := "partita %d: anno %d, missioni rimaste %s, " % [k, r.S.anno, r.S.missioni]
		for i in gioc:
			riga += "%s %s pt (%s, morti %d)  " % [r.S.giocatori[i].nome, Regole.testo_punti(r.punti(i)), ",".join(r.S.giocatori[i].missioni), r.S.giocatori[i].morti.size()]
		print(riga, " turni ", passi, " ", r.S.missioni_fatte)
		if verbose:
			for d in r.S.diario:
				print(d.a, " ", d.t)
	quit()

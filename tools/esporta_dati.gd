extends SceneTree
## Scrive web/dati.json (i dati del gioco per la pagina dei telefoni): godot --headless -s tools/esporta_dati.gd
func _init() -> void:
	var d := {
		"avanzamenti": Dati.AVANZAMENTI, "ordine_av": Dati.ORDINE_AVANZAMENTI, "componenti": Dati.COMPONENTI, "negozio": Dati.NEGOZIO,
		"luoghi": Dati.LUOGHI, "carte_luogo": Dati.CARTE_LUOGO, "nomi_esp": Dati.NOMI_ESPLORABILI, "missioni": Dati.MISSIONI,
		"agenzie": Dati.AGENZIE, "abilita": Dati.ABILITA, "missioni_op": Dati.MISSIONI_OP, "fionde": Dati.FIONDE,
		"nomi_fionde": Dati.NOMI_FIONDE, "astronauti": Dati.ASTRONAUTI,
		"missioni_st": Dati.MISSIONI_ST, "carte_luogo_st": Dati.CARTE_LUOGO_ST, "manovre_st": Dati.MANOVRE_ST,
		"caratteristiche": Dati.CARATTERISTICHE, "non_in_stations": Dati.NON_IN_STATIONS, "abilita_st": Dati.ABILITA_ST,
	}
	var f := FileAccess.open("res://web/dati.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	print("dati.json scritto")
	quit()

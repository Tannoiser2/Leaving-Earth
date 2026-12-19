class_name Tutorial
extends RefCounted
## Partita guidata: i primi quattro anni della NASA, dal razzo sonda all'esplorazione della Luna.
## Gli esiti sono preparati in anticipo perché le spiegazioni tornino sempre.

const PASSI := [
	{"titolo": "Benvenuto, direttore", "avanti": true, "testo": "È il [b]1956[/b] e dirigi la [b]NASA[/b]. Il tuo rivale è Sergej, dell'OKB-1 sovietico (durante il tutorial resta a guardare).\n\nIn alto c'è il calendario: la partita dura fino al 1976. A sinistra le agenzie con i punti e le [b]missioni in gioco[/b]: chi ne compie una per primo prende i punti. A destra la tua agenzia: soldi, avanzamenti, magazzino, veicoli."},
	{"titolo": "Il tavolo", "avanti": true, "testo": "Al centro c'è il tavolo con le [b]carte luogo[/b]: Terra, volo suborbitale, orbita terrestre, la Luna, Marte, Venere... Le linee sono le rotte. I luoghi coperti (Luna, Marte...) sono [b]inesplorati[/b]: nessuno sa com'è finché qualcuno non ci arriva.\n\nPuoi spostare il tavolo trascinandolo, ingrandirlo con la rotella o con due dita, e toccare una carta per leggerne le regole in italiano."},
	{"titolo": "La prima tecnologia", "testo": "Ogni anno ricevi [b]$25[/b]. Per costruire razzi servono gli [b]avanzamenti[/b]: tocca la carta [b]Razzi Juno[/b] a destra per ricercarla ($10).\n\nSu ogni avanzamento ricercato si mettono 3 carte [b]esito[/b] coperte: successi o fallimenti, nessuno sa quali."},
	{"titolo": "Il negozio", "testo": "Ora apri il [b]Negozio[/b] e compra [b]tre razzi Juno[/b] ($1 l'uno) e [b]una sonda[/b] ($2). Vanno nel magazzino sulla Terra.\n\nUn Juno ha massa 1 e spinta 4; la sonda ha massa 1."},
	{"titolo": "Il primo veicolo", "testo": "Premi [b]Assembla un veicolo[/b], tocca i tre Juno e la sonda e conferma. Un veicolo è una pila di componenti: comparirà sulla carta della Terra."},
	{"titolo": "Il calcolo della spinta", "testo": "La regola d'oro: [b]spinta richiesta = massa × difficoltà[/b]. Il veicolo ha massa 4 (3 Juno + sonda); dalla Terra al [b]volo suborbitale[/b] la difficoltà è 3: servono 4 × 3 = 12 di spinta, e tre Juno danno proprio 12.\n\nSeleziona il veicolo, premi [b]Manovra[/b], scegli [b]Volo suborbitale[/b], poi [b]Suggerisci[/b] e [b]Accendi i motori[/b]. Per ogni razzo si pesca un esito."},
	{"titolo": "Missione compiuta!", "testo": "Il razzo sonda è nello spazio: hai completato la missione [b]Razzo sonda[/b] (1 punto). Sergej riceve $10 di consolazione.\n\nI razzi accesi si sono staccati. A fine turno il veicolo ricade da solo sulla Terra (manovra automatica, il punto esclamativo). Premi [b]FINE TURNO[/b]."},
	{"titolo": "Chiudere l'anno", "testo": "Si gioca a giro finché qualcuno fa qualcosa; quando tutti passano senza agire l'anno finisce. Sergej ha passato: premi di nuovo [b]FINE TURNO[/b] per chiudere il 1956.\n\nI soldi avanzati sono persi: ogni anno si riparte da $25."},
	{"titolo": "1957: un razzo vero", "testo": "Obiettivo: il [b]Satellite artificiale[/b] (2 punti), una sonda in orbita terrestre. Dalla Terra all'orbita la difficoltà è 8.\n\nUn trucco classico: una sonda in cima a un [b]Soyuz[/b] (massa 9, spinta 80) fa massa 10 × 8 = 80. Ricerca i [b]Razzi Soyuz[/b]."},
	{"titolo": "Costruisci il satellite", "testo": "Compra un [b]Soyuz[/b] ($8) e una [b]sonda[/b] ($2), poi assemblali in un nuovo veicolo (il vecchio, con la sua sonda, è tornato sulla Terra: puoi usarlo, aggiungendo il Soyuz con [b]Carica[/b])."},
	{"titolo": "Il lancio", "testo": "Seleziona il veicolo e fai la [b]Manovra[/b] verso l'[b]Orbita terrestre[/b] con il Soyuz.\n\nAttenzione: l'esito potrebbe non essere un successo. Se esce un fallimento, ti verrà chiesto se pagare [b]$5 per toglierlo[/b] dall'avanzamento: fallo, così non lo pescherai più."},
	{"titolo": "Un fallimento utile", "testo": "Fallimento minore: il Soyuz si è danneggiato e non ha dato spinta, il veicolo è rimasto a terra. Ma hai tolto quel fallimento: ora il Soyuz ha solo 2 esiti, e probabilmente buoni.\n\nSulla Terra i componenti si riparano gratis a fine anno. Premi [b]FINE TURNO[/b] (due volte) per passare al 1958."},
	{"titolo": "1958: riprova", "testo": "Il Soyuz è stato riparato. Seleziona il veicolo sulla Terra e rilancia verso l'[b]Orbita terrestre[/b]."},
	{"titolo": "Pianificare a ritroso", "avanti": true, "testo": "Il satellite è in orbita: 2 punti! Prossimo obiettivo: [b]Esplorazione lunare[/b] (4 punti), rivelare la carta della Luna.\n\nNon serve atterrare: con l'avanzamento [b]Rilevamento[/b] una sonda nel [b]Sorvolo lunare[/b] può osservare la Luna. Apri il [b]Pianificatore[/b] (a destra): per il sorvolo con una sonda servono 2 Soyuz e un Juno, passando dal volo suborbitale. Le missioni si calcolano dall'ultimo stadio al primo."},
	{"titolo": "Il rilevamento", "testo": "Ricerca [b]Rilevamento[/b] ($10). Ha un solo esito."},
	{"titolo": "Comprare in anticipo", "testo": "I soldi non bastano per tutto quest'anno, ma i componenti si conservano. Compra adesso [b]un Soyuz[/b], [b]un Juno[/b] e [b]una sonda[/b]: il secondo Soyuz lo comprerai l'anno prossimo."},
	{"titolo": "Fine del 1958", "testo": "Premi [b]FINE TURNO[/b] finché non arriva il 1959."},
	{"titolo": "1959: il veicolo lunare", "testo": "Compra il [b]secondo Soyuz[/b] e assembla un veicolo con [b]2 Soyuz, 1 Juno e 1 sonda[/b] (massa 20)."},
	{"titolo": "Verso la Luna", "testo": "Tre manovre di fila nello stesso turno:\n1. Terra → [b]Volo suborbitale[/b]: 20 × 3 = 60, un Soyuz.\n2. Volo suborbitale → [b]Orbita terrestre[/b]: 11 × 5 = 55, l'altro Soyuz.\n3. Orbita terrestre → [b]Sorvolo lunare[/b]: 2 × 1 = 2, il Juno.\nUsa [b]Suggerisci[/b] in ogni manovra."},
	{"titolo": "Osserva la Luna", "testo": "Sei nel sorvolo lunare. Premi [b]Rileva[/b] e tocca la Luna. Se riesce vedrai la carta: [b]rivelala a tutti[/b] per prendere la missione."},
	{"titolo": "Sei pronto!", "avanti": true, "testo": "Esplorazione lunare completata! A fine turno la sonda, rimasta nel sorvolo, si perderà nello spazio: ha fatto il suo lavoro.\n\nOra la partita continua davvero e Sergej comincerà a giocare. Consigli: collauda i razzi prima delle missioni importanti, togli i fallimenti, usa il Pianificatore e leggi le [b]Regole[/b] (capitolo Strategie). Buona corsa allo spazio!"},
]

static func prepara(R: Regole) -> void:
	R.S.missioni = ["sounding", "satellite", "uomo_spazio", "rivela_luna", "lander_luna", "campione_luna"]
	R.S.luoghi.luna.carta = 1
	R.S.ordine = [0, 1]
	R.S.turno = 0
	R.S.forzati = {"juno": ["S", "S", "S", "S", "S", "S"], "soyuz": ["m", "S", "S", "S", "S"], "rilevamento": ["S"]}

static func _conta(R: Regole, t: String) -> int:
	var n := 0
	for c in R.S.giocatori[0].magazzino:
		if c.t == t:
			n += 1
	return n

static func compiuto(R: Regole, passo: int, a: Dictionary) -> bool:
	var t: String = a.get("t", "")
	match passo:
		2:
			return t == "ricerca" and a.get("av", "") == "juno"
		3:
			return _conta(R, "juno") >= 3 and _conta(R, "sonda") >= 1
		4:
			return t == "assembla"
		5:
			return R.S.missioni_fatte.has("sounding")
		6:
			return t == "fine_turno"
		7:
			return int(R.S.anno) >= 1957
		8:
			return t == "ricerca" and a.get("av", "") == "soyuz"
		9:
			for v in R.veicoli_di(0):
				for c in v.comp:
					if c.t == "soyuz":
						return true
			return false
		10:
			return t == "manovra"
		11:
			return int(R.S.anno) >= 1958
		12:
			return R.S.missioni_fatte.has("satellite")
		14:
			return t == "ricerca" and a.get("av", "") == "rilevamento"
		15:
			return _conta(R, "soyuz") >= 1 and _conta(R, "juno") >= 1 and _conta(R, "sonda") >= 1
		16:
			return int(R.S.anno) >= 1959
		17:
			for v in R.veicoli_di(0):
				var n := 0
				for c in v.comp:
					if c.t == "soyuz":
						n += 1
				if n >= 2:
					return true
			return false
		18:
			for v in R.veicoli_di(0):
				if v.luogo == "sorvolo_lunare":
					return true
			return false
		19:
			return R.S.missioni_fatte.has("rivela_luna")
	return false

class_name Dati
extends RefCounted
## Dati del gioco base di Leaving Earth (con la mini-espansione Mercurio), ricavati dalle carte del modulo TTS
## e dal regolamento originale. Nomi in italiano, numeri identici alle carte.

# ------------------------------------------------------------------ avanzamenti
## esiti = quante carte esito si mettono sull'avanzamento quando lo si ricerca
const AVANZAMENTI := {
	"juno": {"nome": "Razzi Juno", "esiti": 3, "quando": "si accende un razzo Juno",
		"minore": "Il razzo si danneggia e non dà spinta", "maggiore": "Esplosione: il veicolo è distrutto"},
	"atlas": {"nome": "Razzi Atlas", "esiti": 3, "quando": "si accende un razzo Atlas",
		"minore": "Il razzo si danneggia e non dà spinta", "maggiore": "Esplosione: il veicolo è distrutto"},
	"soyuz": {"nome": "Razzi Soyuz", "esiti": 3, "quando": "si accende un razzo Soyuz",
		"minore": "Il razzo si danneggia e non dà spinta", "maggiore": "Esplosione: il veicolo è distrutto"},
	"saturn": {"nome": "Razzi Saturn", "esiti": 3, "quando": "si accende un razzo Saturn",
		"minore": "Il razzo si danneggia e non dà spinta", "maggiore": "Esplosione: il veicolo è distrutto"},
	"ionico": {"nome": "Propulsori ionici", "esiti": 3, "quando": "si accende un propulsore ionico",
		"minore": "Il propulsore si danneggia e non dà spinta", "maggiore": "Il propulsore si danneggia e non dà spinta"},
	"rendezvous": {"nome": "Rendezvous", "esiti": 3, "quando": "si aggancia o si separa un veicolo",
		"minore": "Aggancio/separazione falliti, un componente a scelta si danneggia", "maggiore": "Aggancio/separazione falliti, un componente a scelta si danneggia"},
	"rientro": {"nome": "Rientro", "esiti": 3, "quando": "uno scudo termico affronta l'atmosfera",
		"minore": "La capsula si danneggia, gli occupanti sopravvivono", "maggiore": "La capsula è distrutta con gli occupanti"},
	"atterraggio": {"nome": "Atterraggio", "esiti": 3, "quando": "il veicolo affronta un atterraggio",
		"minore": "Atterraggio duro: un componente a scelta si danneggia", "maggiore": "Schianto al suolo: il veicolo è distrutto"},
	"supporto": {"nome": "Supporto vitale", "esiti": 3, "quando": "una capsula finisce l'anno nello spazio",
		"minore": "Gli occupanti muoiono", "maggiore": "Gli occupanti muoiono"},
	"rilevamento": {"nome": "Rilevamento", "esiti": 1, "quando": "si rileva un luogo a distanza",
		"minore": "Il rilevamento fallisce", "maggiore": "Il rilevamento fallisce"},
	"proton": {"nome": "Razzi Proton", "esiti": 3, "quando": "si accende un razzo Proton", "prereq": ["soyuz"], "esp": "op",
		"minore": "Il razzo si danneggia e non dà spinta", "maggiore": "Esplosione: il veicolo è distrutto"},
	"aerofrenata": {"nome": "Aerofrenata", "esiti": 3, "quando": "il veicolo affronta l'aerofrenata", "prereq": ["rientro"], "esp": "op",
		"minore": "Un componente a scelta si danneggia, poi il veicolo affronta l'atmosfera", "maggiore": "Il veicolo è distrutto"},
}
const ORDINE_AVANZAMENTI := ["juno", "atlas", "soyuz", "saturn", "proton", "ionico", "rendezvous", "rientro", "aerofrenata", "atterraggio", "supporto", "rilevamento"]
const COSTO_RICERCA := 10

## mazzo degli esiti: 60 successi, 15 fallimenti minori, 15 fallimenti maggiori
const ESITI := {"S": 60, "m": 15, "M": 15}

# ------------------------------------------------------------------ componenti
## tipo: razzo, ionico, sonda, capsula, rifornimenti, astronauta, campione
const COMPONENTI := {
	"juno": {"nome": "Juno", "tipo": "razzo", "massa": 1, "spinta": 4, "costo": 1, "req": "juno"},
	"atlas": {"nome": "Atlas", "tipo": "razzo", "massa": 4, "spinta": 27, "costo": 5, "req": "atlas"},
	"soyuz": {"nome": "Soyuz", "tipo": "razzo", "massa": 9, "spinta": 80, "costo": 8, "req": "soyuz"},
	"saturn": {"nome": "Saturn", "tipo": "razzo", "massa": 20, "spinta": 200, "costo": 15, "req": "saturn"},
	"ionico": {"nome": "Propulsore ionico", "tipo": "ionico", "massa": 1, "spinta": 5, "costo": 10, "req": "ionico"},
	"sonda": {"nome": "Sonda", "tipo": "sonda", "massa": 1, "costo": 2, "req": ""},
	"vostok": {"nome": "Vostok", "tipo": "capsula", "massa": 2, "posti": 1, "costo": 2, "req": "rientro", "scudo": true},
	"eagle": {"nome": "Eagle", "tipo": "capsula", "massa": 1, "posti": 2, "costo": 4, "req": "atterraggio", "scudo": false},
	"apollo": {"nome": "Apollo", "tipo": "capsula", "massa": 3, "posti": 3, "costo": 4, "req": "rientro", "scudo": true},
	"aldrin": {"nome": "Aldrin", "tipo": "capsula", "massa": 3, "posti": 8, "costo": 4, "req": "supporto", "scudo": false, "schermo": 1},
	"rifornimenti": {"nome": "Rifornimenti", "tipo": "rifornimenti", "massa": 1, "costo": 1, "req": "supporto", "unita": 1},
	"rifornimenti5": {"nome": "Rifornimenti ×5", "tipo": "rifornimenti", "massa": 5, "costo": 5, "req": "supporto", "unita": 5},
	"astronauta": {"nome": "Astronauta", "tipo": "astronauta", "massa": 0, "costo": 5, "req": ""},
	"campione": {"nome": "Campione", "tipo": "campione", "massa": 1, "costo": 0, "req": ""},
	"proton": {"nome": "Proton", "tipo": "razzo", "massa": 6, "spinta": 70, "costo": 12, "req": "proton", "esp": "op"},
	"galileo": {"nome": "Sonda Galileo", "tipo": "sonda", "massa": 2, "costo": 5, "req": "rilevamento", "schermo": 1, "esp": "op"},
	"esploratore": {"nome": "Carico esploratore", "tipo": "esploratore", "massa": 1, "costo": 3, "req": "rendezvous", "esp": "op"},
}
const NEGOZIO := ["juno", "atlas", "soyuz", "saturn", "proton", "ionico", "sonda", "galileo", "esploratore", "vostok", "eagle", "apollo", "aldrin", "rifornimenti", "rifornimenti5", "astronauta"]
const RAZZI := ["juno", "atlas", "soyuz", "saturn", "proton"]
const SONDE := ["sonda", "galileo"]
const CAPSULE := ["vostok", "eagle", "apollo", "aldrin"]

## astronauti (le abilità sono quelle delle carte): medico, meccanico, pilota
const ASTRONAUTI := [
	{"nome": "Boris Yegorov", "abilita": "medico"}, {"nome": "Buzz Aldrin", "abilita": "meccanico"},
	{"nome": "Neil Armstrong", "abilita": "pilota"}, {"nome": "Valery Bykovsky", "abilita": "medico"},
	{"nome": "Mike Collins", "abilita": "medico"}, {"nome": "Konstantin Feoktistov", "abilita": "meccanico"},
	{"nome": "Yuri Gagarin", "abilita": "pilota"}, {"nome": "John Glenn", "abilita": "pilota"},
	{"nome": "Gus Grissom", "abilita": "meccanico"}, {"nome": "Vladimir Komarov", "abilita": "meccanico"},
	{"nome": "Jim Lovell", "abilita": "meccanico"}, {"nome": "Alan Shepard", "abilita": "pilota"},
	{"nome": "Valentina Tereshkova", "abilita": "medico"}, {"nome": "Gherman Titov", "abilita": "medico"},
	{"nome": "Joseph Walker", "abilita": "pilota"},
	{"nome": "Sally Ride", "abilita": "scienziato", "esp": "op"}, {"nome": "Jack Schmitt", "abilita": "scienziato", "esp": "op"},
	{"nome": "Story Musgrave", "abilita": "scienziato", "esp": "op"}, {"nome": "Jean-Loup Chretien", "abilita": "scienziato", "esp": "op"},
	{"nome": "Ulf Merbold", "abilita": "scienziato", "esp": "op"},
]
const ABILITA := {"medico": "Medico: cura tutti gli altri astronauti a bordo",
	"meccanico": "Meccanico: supporto vitale +1, con 1 rifornimento ripara tutto",
	"pilota": "Pilota: atterraggio +1, rendezvous +1",
	"scienziato": "Scienziato: esamina i campioni a bordo e completa le missioni con campione senza tornare sulla Terra"}

# ------------------------------------------------------------------ agenzie
const AGENZIE := [
	{"id": "nasa", "nome": "NASA", "paese": "Stati Uniti", "colore": "2f5f8a"},
	{"id": "okb", "nome": "OKB-1", "paese": "Unione Sovietica", "colore": "8a3a2a"},
	{"id": "cnes", "nome": "CNES", "paese": "Francia", "colore": "5d7fa6"},
	{"id": "isas", "nome": "ISAS", "paese": "Giappone", "colore": "c8484a"},
	{"id": "sac", "nome": "SAC", "paese": "Cina", "colore": "d6a52a"},
]

# ------------------------------------------------------------------ luoghi
## rischi di una manovra, nell'ordine in cui si affrontano:
##  "rad" radiazione solare (sempre alla partenza), "atm" ingresso in atmosfera,
##  "att" atterraggio, "att?" atterraggio facoltativo (c'è abbastanza atmosfera per i paracadute),
##  "esp:<luogo>" esplorazione del luogo (il veicolo scopre com'è).
## anni = clessidre; opz = clessidre tra parentesi (si possono aggiungere anni a piacere);
## arrivo = rischi che arrivano quando cade l'ultima clessidra (scritti dopo la clessidra sulla carta).
## auto = manovra automatica (punto esclamativo), difficoltà zero, alla fine del turno.
const LUOGHI := {
	"terra": {"nome": "Terra", "corpo": true, "atmosfera": true, "note": "Niente aggancio/separazione. Riparazioni gratuite a fine anno. Non si consumano rifornimenti.",
		"manovre": [
			{"a": "suborbitale", "diff": 3, "rischi": ["esp:suborbitale"]},
			{"a": "orbita_terrestre", "diff": 8, "rischi": ["esp:suborbitale"]},
		]},
	"suborbitale": {"nome": "Volo suborbitale", "note": "Niente aggancio/separazione, niente riparazioni.",
		"manovre": [
			{"a": "orbita_terrestre", "diff": 5},
			{"a": "terra", "auto": true, "rischi": ["att?"]},
		]},
	"orbita_terrestre": {"nome": "Orbita terrestre",
		"manovre": [
			{"a": "terra", "diff": 0, "rischi": ["atm", "att?"]},
			{"a": "orbita_lunare", "diff": 3, "opz": true},
			{"a": "sorvolo_lunare", "diff": 1, "opz": true},
			{"a": "interno", "diff": 3, "anni": 1},
			{"a": "sorvolo_marte", "diff": 3, "anni": 3, "rischi": ["rad"]},
			{"a": "orbita_marte", "diff": 5, "anni": 3, "rischi": ["rad"]},
			{"a": "esterno", "diff": 6, "anni": 1, "rischi": ["rad"], "esp": "op"},
		]},
	"sorvolo_lunare": {"nome": "Sorvolo lunare",
		"manovre": [
			{"a": "orbita_terrestre", "diff": 1, "opz": true},
			{"a": "orbita_lunare", "diff": 2, "opz": true},
			{"a": "luna", "diff": 4, "rischi": ["att", "esp:luna"]},
			{"a": "perso", "auto": true},
		]},
	"orbita_lunare": {"nome": "Orbita lunare",
		"manovre": [
			{"a": "orbita_terrestre", "diff": 3, "opz": true},
			{"a": "luna", "diff": 2, "rischi": ["att", "esp:luna"]},
		]},
	"luna": {"nome": "Luna", "corpo": true, "esplorabile": true,
		"manovre": [{"a": "orbita_lunare", "diff": 2}]},
	"interno": {"nome": "Trasferimento ai pianeti interni",
		"manovre": [
			{"a": "orbita_terrestre", "diff": 3, "anni": 1},
			{"a": "orbita_marte", "diff": 4, "anni": 2, "rischi": ["rad"]},
			{"a": "sorvolo_venere", "diff": 2, "anni": 1, "rischi": ["rad"]},
			{"a": "orbita_venere", "diff": 3, "anni": 1, "rischi": ["rad"]},
			{"a": "cerere", "diff": 5, "anni": 1, "rischi": ["rad"], "arrivo": ["att", "esp:cerere"]},
			{"a": "sorvolo_mercurio", "diff": 5, "anni": 1, "rischi": ["rad"]},
			{"a": "perso", "auto": true},
		]},
	"sorvolo_marte": {"nome": "Sorvolo di Marte",
		"manovre": [
			{"a": "orbita_marte", "diff": 3, "opz": true},
			{"a": "marte", "diff": 3, "rischi": ["atm", "att", "esp:marte"]},
			{"a": "perso", "auto": true},
		],
		"manovre_op": [
			{"a": "sorvolo_giove", "diff": 4, "anni": 3, "fionda": "giove", "rischi": ["rad"]},
			{"a": "orbita_marte", "diff": 3, "opz": true},
			{"a": "orbita_marte", "diff": 1, "aero": true, "rischi": ["aero"]},
			{"a": "marte", "diff": 3, "rischi": ["atm", "att", "esp:marte"]},
			{"a": "perso", "auto": true},
		]},
	"orbita_marte": {"nome": "Orbita di Marte",
		"manovre": [
			{"a": "interno", "diff": 4, "anni": 2, "rischi": ["rad"]},
			{"a": "orbita_terrestre", "diff": 5, "anni": 3, "rischi": ["rad"]},
			{"a": "phobos", "diff": 1, "opz": true, "arrivo": ["att", "esp:phobos"]},
			{"a": "esterno", "diff": 5, "anni": 1, "rischi": ["rad"], "esp": "op"},
			{"a": "marte", "diff": 0, "rischi": ["atm", "att", "esp:marte"]},
		]},
	"marte": {"nome": "Marte", "corpo": true, "esplorabile": true, "atmosfera": true,
		"manovre": [{"a": "orbita_marte", "diff": 3}]},
	"phobos": {"nome": "Phobos", "corpo": true, "esplorabile": true,
		"manovre": [{"a": "orbita_marte", "diff": 1, "opz": true}]},
	"sorvolo_venere": {"nome": "Sorvolo di Venere",
		"manovre": [
			{"a": "orbita_venere", "diff": 1, "opz": true},
			{"a": "venere", "diff": 1, "rischi": ["atm", "att?", "esp:venere"]},
			{"a": "perso", "auto": true},
		],
		"manovre_op": [
			{"a": "sorvolo_giove", "diff": 1, "anni": 1, "fionda": "giove", "rischi": ["rad"]},
			{"a": "orbita_venere", "diff": 1, "opz": true},
			{"a": "orbita_venere", "diff": 0, "aero": true, "rischi": ["aero"]},
			{"a": "venere", "diff": 1, "rischi": ["atm", "att?", "esp:venere"]},
			{"a": "perso", "auto": true},
		]},
	"orbita_venere": {"nome": "Orbita di Venere",
		"manovre": [
			{"a": "interno", "diff": 3, "anni": 1, "rischi": ["rad"]},
			{"a": "venere", "diff": 0, "rischi": ["atm", "att?", "esp:venere"]},
		]},
	"venere": {"nome": "Venere", "corpo": true, "esplorabile": true, "atmosfera": true,
		"manovre": [{"a": "orbita_venere", "diff": 6}]},
	"cerere": {"nome": "Cerere", "corpo": true, "esplorabile": true,
		"manovre": [
			{"a": "interno", "diff": 5, "anni": 2, "rischi": ["rad"]},
			{"a": "esterno", "diff": 3, "anni": 1, "rischi": ["rad"], "esp": "op"},
		]},
	"sorvolo_mercurio": {"nome": "Sorvolo di Mercurio",
		"manovre": [
			{"a": "orbita_mercurio", "diff": 2, "opz": true},
			{"a": "mercurio", "diff": 4, "rischi": ["att", "esp:mercurio"]},
			{"a": "perso", "auto": true},
		]},
	"orbita_mercurio": {"nome": "Orbita di Mercurio",
		"manovre": [
			{"a": "interno", "diff": 7, "anni": 1, "rischi": ["rad"]},
			{"a": "mercurio", "diff": 2, "rischi": ["att", "esp:mercurio"]},
		]},
	"mercurio": {"nome": "Mercurio", "corpo": true, "esplorabile": true,
		"manovre": [{"a": "orbita_mercurio", "diff": 2}]},

	# ---------------------------------------------------------- Outer Planets
	"esterno": {"nome": "Trasferimento ai pianeti esterni", "esp": "op",
		"manovre": [
			{"a": "sorvolo_giove", "diff": 4, "anni": 2, "fionda": "giove", "rischi": ["rad"]},
			{"a": "sorvolo_saturno", "diff": 3, "anni": 3, "fionda": "saturno", "rischi": ["rad"]},
			{"a": "sorvolo_urano", "diff": 4, "anni": 9, "fionda": "urano", "rischi": ["rad"]},
			{"a": "orbita_marte", "diff": 5, "anni": 1, "rischi": ["rad"]},
			{"a": "orbita_marte", "diff": 2, "anni": 1, "aero": true, "rischi": ["rad"], "arrivo": ["aero"]},
			{"a": "orbita_terrestre", "diff": 9, "anni": 1, "rischi": ["rad"]},
			{"a": "orbita_terrestre", "diff": 1, "anni": 1, "aero": true, "rischi": ["rad"], "arrivo": ["aero"]},
			{"a": "cerere", "diff": 3, "anni": 1, "rischi": ["rad"], "arrivo": ["att", "esp:cerere"]},
			{"a": "perso", "auto": true},
		]},
	"sorvolo_giove": {"nome": "Sorvolo di Giove", "esp": "op", "ril": ["io", "europa", "ganimede", "callisto"],
		"manovre": [
			{"a": "esterno", "diff": 4, "anni": 2, "rischi": ["rad"]},
			{"a": "sorvolo_saturno", "diff": 0, "anni": 2, "fionda": "saturno", "rischi": ["esp:giove", "rad"]},
			{"a": "orbita_giove", "diff": 10, "opz": true, "rischi": ["esp:giove"]},
			{"a": "orbita_giove", "diff": 3, "aero": true, "rischi": ["aero", "esp:giove"]},
			{"a": "perso", "auto": true, "rischi": ["esp:giove"]},
		]},
	"orbita_giove": {"nome": "Orbita di Giove", "esp": "op", "ril": ["ganimede"], "fine_anno": ["esp:giove"],
		"manovre": [
			{"a": "sorvolo_giove", "diff": 10, "opz": true, "rischi": ["esp:giove"]},
			{"a": "callisto", "diff": 5, "opz": true, "arrivo": ["att", "esp:callisto"]},
			{"a": "europa", "diff": 2, "opz": true, "rischi": ["esp:giove"], "arrivo": ["att", "esp:europa"]},
			{"a": "io", "diff": 2, "opz": true, "rischi": ["esp:giove"], "arrivo": ["att", "esp:io"]},
			{"a": "orbita_ganimede", "diff": 3, "opz": true, "rischi": ["esp:giove"]},
		]},
	"orbita_ganimede": {"nome": "Orbita di Ganimede", "esp": "op",
		"manovre": [
			{"a": "orbita_giove", "diff": 3, "opz": true},
			{"a": "ganimede", "diff": 2, "rischi": ["att", "esp:ganimede"]},
		]},
	"ganimede": {"nome": "Ganimede", "corpo": true, "esplorabile": true, "esp": "op",
		"manovre": [{"a": "orbita_ganimede", "diff": 2}]},
	"europa": {"nome": "Europa", "corpo": true, "esplorabile": true, "esp": "op", "fine_anno": ["esp:giove"],
		"manovre": [{"a": "orbita_giove", "diff": 2, "opz": true}]},
	"io": {"nome": "Io", "corpo": true, "esplorabile": true, "esp": "op", "fine_anno": ["esp:giove"],
		"manovre": [{"a": "orbita_giove", "diff": 2, "opz": true}]},
	"callisto": {"nome": "Callisto", "corpo": true, "esplorabile": true, "esp": "op",
		"manovre": [
			{"a": "sorvolo_giove", "diff": 5, "rischi": ["esp:giove"]},
			{"a": "orbita_giove", "diff": 5, "opz": true},
		]},
	"sorvolo_saturno": {"nome": "Sorvolo di Saturno", "esp": "op", "ril": ["encelado", "titano"],
		"manovre": [
			{"a": "esterno", "diff": 3, "anni": 3, "rischi": ["rad"]},
			{"a": "sorvolo_urano", "diff": 0, "anni": 5, "fionda": "urano", "rischi": ["esp:saturno", "rad"]},
			{"a": "orbita_saturno", "diff": 7, "opz": true, "rischi": ["esp:saturno"]},
			{"a": "orbita_saturno", "diff": 1, "aero": true, "rischi": ["aero", "esp:saturno"]},
			{"a": "perso", "auto": true, "rischi": ["esp:saturno"]},
		]},
	"orbita_saturno": {"nome": "Orbita di Saturno", "esp": "op", "fine_anno": ["esp:saturno"], "campione": "saturno",
		"manovre": [
			{"a": "sorvolo_saturno", "diff": 7, "opz": true, "rischi": ["esp:saturno"]},
			{"a": "orbita_titano", "diff": 2, "opz": true},
			{"a": "orbita_titano", "diff": 1, "aero": true, "rischi": ["aero"]},
			{"a": "titano", "diff": 1, "rischi": ["atm", "esp:titano"]},
			{"a": "encelado", "diff": 2, "opz": true, "arrivo": ["att", "esp:encelado"]},
		]},
	"orbita_titano": {"nome": "Orbita di Titano", "esp": "op",
		"manovre": [
			{"a": "orbita_saturno", "diff": 2, "opz": true},
			{"a": "titano", "diff": 0, "rischi": ["att?", "esp:titano"]},
		]},
	"titano": {"nome": "Titano", "corpo": true, "esplorabile": true, "atmosfera": true, "esp": "op",
		"manovre": [{"a": "orbita_titano", "diff": 2}]},
	"encelado": {"nome": "Encelado", "corpo": true, "esplorabile": true, "esp": "op",
		"manovre": [{"a": "orbita_saturno", "diff": 2, "opz": true}]},
	"sorvolo_urano": {"nome": "Sorvolo di Urano", "esp": "op",
		"manovre": [
			{"a": "esterno", "diff": 4, "anni": 9, "rischi": ["rad"]},
			{"a": "sorvolo_nettuno", "diff": 0, "anni": 4, "fionda": "nettuno", "rischi": ["esp:urano", "rad"]},
			{"a": "perso", "auto": true, "rischi": ["esp:urano"]},
		]},
	"sorvolo_nettuno": {"nome": "Sorvolo di Nettuno", "esp": "op",
		"manovre": [{"a": "perso", "auto": true, "rischi": ["esp:nettuno"]}]},
	"perso": {"nome": "Perso nello spazio", "manovre": []},
}

## luoghi che hanno più carte coperte: se ne pesca una a inizio partita
## ogni carta: tipo (vuoto, distrutto, minerali, rifornimenti, vita, alieno, malattia, radiazione) + valori
const CARTE_LUOGO := {
	"luna": [
		{"testo": "Nessun effetto particolare"},
		{"minerali": 25, "testo": "Minerali preziosi: campione sulla Terra $25"},
		{"vita": true, "testo": "Microbi abitano la regolite lunare"},
		{"distrutto": true, "testo": "Veicolo distrutto da vasti oceani di polvere"},
	],
	"marte": [
		{"vita": true, "rifornimenti": true, "testo": "Crescite stagionali di vita vegetale, rifornimenti disponibili"},
		{"minerali": 50, "testo": "Minerali preziosi: campione sulla Terra $50"},
		{"testo": "Nessun effetto particolare"},
	],
	"phobos": [
		{"alieno": true, "testo": "Phobos è cavo e metallico. Campione sulla Terra: avanzamento gratis senza esiti, oppure togli gli esiti da un avanzamento"},
		{"testo": "Nessun effetto particolare"},
		{"testo": "Nessun effetto particolare"},
	],
	"cerere": [
		{"minerali": 50, "testo": "Minerali preziosi: campione sulla Terra $50"},
		{"rifornimenti": true, "testo": "Abbondante ghiaccio d'acqua, rifornimenti disponibili"},
		{"testo": "Nessun effetto particolare"},
	],
	"venere": [
		{"rifornimenti": true, "testo": "Oceani di acqua liquida, rifornimenti disponibili"},
		{"vita": true, "rifornimenti": true, "testo": "Vaste paludi piene di vita, rifornimenti disponibili"},
		{"distrutto": true, "testo": "Veicolo distrutto da calore e pressione estremi"},
		{"distrutto": true, "testo": "Veicolo distrutto da calore e pressione estremi"},
	],
	"mercurio": [
		{"minerali": 50, "testo": "Minerali preziosi: campione sulla Terra $50"},
		{"testo": "Nessun effetto particolare"},
	],
	"radiazione": [
		{"livello": 2, "testo": "Radiazione di livello 2: un dado per astronauta, con 2×anni o meno si ammala"},
		{"livello": 1, "testo": "Radiazione di livello 1: un dado per astronauta, con anni o meno si ammala"},
		{"livello": 0, "testo": "Nessuna radiazione significativa"},
	],
	"suborbitale": [
		{"testo": "Nessun effetto particolare"},
		{"malattia": 3, "testo": "Un dado per astronauta: con 1-3 è inabile"},
		{"malattia": 1, "testo": "Un dado per astronauta: con 1 è inabile"},
		{"testo": "Nessun effetto particolare"},
	],
	# ---- Outer Planets (lettere: α = a, β = b, γ = g: quali missioni esplorabili si pescano)
	"giove": [
		{"rad_ast": 1, "lettere": ["b"], "testo": "Un dado per astronauta: con 1 è inabile"},
		{"rad_ast": 6, "rad_sonde": 4, "lettere": ["a"], "testo": "Un dado per astronauta: con 1-6 è inabile. Un dado per sonda/capsula: con 1-4 si danneggia"},
		{"rad_ast": 3, "rad_sonde": 1, "lettere": ["b"], "testo": "Un dado per astronauta: con 1-3 è inabile. Un dado per sonda/capsula: con 1 si danneggia"},
	],
	"saturno": [
		{"rad_ast": 2, "lettere": ["b"], "testo": "Un dado per astronauta: con 1-2 è inabile"},
		{"lettere": ["b"], "testo": "Nessun effetto particolare"},
		{"detriti": 2, "lettere": ["a"], "testo": "Detriti degli anelli di Saturno: con 1-2 al dado un componente a scelta si danneggia"},
	],
	"urano": [{"testo": "Nessun effetto particolare"}],
	"nettuno": [{"testo": "Nessun effetto particolare"}],
	"io": [
		{"lettere": ["a"], "testo": "Attività vulcanica"},
		{"minerali": 75, "lettere": ["a"], "testo": "Minerali preziosi: campione sulla Terra $75"},
		{"testo": "Nessun effetto particolare"},
	],
	"europa": [
		{"lettere": ["a"], "testo": "Oceano d'acqua liquida sotto chilometri di ghiaccio"},
		{"lettere": ["b"], "testo": "Oceano d'acqua liquida sotto una sottile crosta di ghiaccio"},
		{"distrutto": true, "lettere": ["g"], "testo": "Letture strane: veicolo distrutto da una forza sconosciuta"},
		{"vita": true, "lettere": ["b"], "testo": "Vita acquatica in un vasto oceano sotto il ghiaccio sottile"},
	],
	"ganimede": [
		{"lettere": ["a"], "testo": "Oceano liquido sotto chilometri di roccia e ghiaccio"},
		{"testo": "Nessun effetto particolare"},
		{"minerali": 50, "lettere": ["a"], "testo": "Minerali preziosi: campione sulla Terra $50"},
	],
	"callisto": [
		{"testo": "Nessun effetto particolare"},
		{"testo": "Nessun effetto particolare"},
		{"minerali": 25, "lettere": ["a"], "testo": "Minerali preziosi: campione sulla Terra $25"},
	],
	"titano": [
		{"lettere": ["a"], "testo": "Atmosfera densa di azoto e metano"},
		{"vita": true, "lettere": ["b"], "testo": "Vita a base di metano, diversa da tutto ciò che c'è sulla Terra"},
		{"rifornimenti": true, "lettere": ["a"], "testo": "Idrocarburi liquidi, rifornimenti disponibili"},
	],
	"encelado": [
		{"geyser": true, "lettere": ["a"], "testo": "Geyser: una sonda Galileo può raccogliere un campione di Encelado dall'orbita di Saturno"},
		{"lettere": ["a", "b"], "testo": "Oceano d'acqua liquida sotto una sottile crosta di ghiaccio"},
		{"vita": true, "lettere": ["b"], "testo": "Vita acquatica in un vasto oceano sotto il ghiaccio sottile"},
	],
}
const ESPLORABILI := ["luna", "marte", "phobos", "cerere", "venere", "mercurio", "radiazione", "suborbitale"]
const ESPLORABILI_OP := ["giove", "saturno", "urano", "nettuno", "io", "europa", "ganimede", "callisto", "titano", "encelado"]
const NOMI_ESPLORABILI := {"luna": "Luna", "marte": "Marte", "phobos": "Phobos", "cerere": "Cerere", "venere": "Venere",
	"mercurio": "Mercurio", "radiazione": "Radiazione solare", "suborbitale": "Volo suborbitale",
	"giove": "Giove", "saturno": "Saturno", "urano": "Urano", "nettuno": "Nettuno", "io": "Io", "europa": "Europa",
	"ganimede": "Ganimede", "callisto": "Callisto", "titano": "Titano", "encelado": "Encelado"}

# ------------------------------------------------------------------ missioni
## livello: facile, media, difficile. tipo:
##  spazio (sonda/capsula funzionante nello spazio), luogo (sonda/capsula funzionante in un luogo),
##  rivela (rivelare un luogo), campione (campione di un luogo sulla Terra), uomo (astronauta in un luogo e ritorno),
##  stazione (astronauta in un luogo a inizio anno), vita (campione di un luogo con vita sulla Terra)
const MISSIONI := [
	{"id": "sounding", "nome": "Razzo sonda", "punti": 1, "livello": "facile", "tipo": "spazio", "testo": "Sonda o capsula funzionante nello spazio"},
	{"id": "satellite", "nome": "Satellite artificiale", "punti": 2, "livello": "facile", "tipo": "luogo", "luogo": "orbita_terrestre", "testo": "Sonda o capsula funzionante in orbita terrestre"},
	{"id": "uomo_spazio", "nome": "Uomo nello spazio", "punti": 2, "livello": "facile", "tipo": "uomo", "luogo": "spazio", "testo": "Un uomo nello spazio e ritorno"},
	{"id": "uomo_orbita", "nome": "Uomo in orbita", "punti": 4, "livello": "facile", "tipo": "uomo", "luogo": "orbita_terrestre", "testo": "Un uomo in orbita terrestre e ritorno"},
	{"id": "rivela_luna", "nome": "Esplorazione lunare", "punti": 4, "livello": "facile", "tipo": "rivela", "luogo": "luna", "testo": "Rivela il luogo Luna"},
	{"id": "rivela_marte", "nome": "Esplorazione di Marte", "punti": 5, "livello": "facile", "tipo": "rivela", "luogo": "marte", "testo": "Rivela il luogo Marte"},
	{"id": "rivela_venere", "nome": "Esplorazione di Venere", "punti": 6, "livello": "media", "tipo": "rivela", "luogo": "venere", "testo": "Rivela il luogo Venere"},
	{"id": "rivela_mercurio", "nome": "Esplorazione di Mercurio", "punti": 7, "livello": "media", "tipo": "rivela", "luogo": "mercurio", "testo": "Rivela il luogo Mercurio"},
	{"id": "lander_luna", "nome": "Lander lunare", "punti": 6, "livello": "media", "tipo": "luogo", "luogo": "luna", "testo": "Sonda o capsula funzionante sulla Luna"},
	{"id": "stazione", "nome": "Stazione spaziale", "punti": 6, "livello": "media", "tipo": "stazione", "luogo": "spazio", "testo": "Un uomo nello spazio a inizio anno"},
	{"id": "lander_marte", "nome": "Lander marziano", "punti": 7, "livello": "media", "tipo": "luogo", "luogo": "marte", "testo": "Sonda o capsula funzionante su Marte"},
	{"id": "lander_cerere", "nome": "Lander su Cerere", "punti": 8, "livello": "media", "tipo": "luogo", "luogo": "cerere", "testo": "Sonda o capsula funzionante su Cerere"},
	{"id": "campione_luna", "nome": "Campione lunare", "punti": 10, "livello": "media", "tipo": "campione", "luogo": "luna", "testo": "Campione della Luna sulla Terra"},
	{"id": "lander_venere", "nome": "Lander venusiano", "punti": 11, "livello": "media", "tipo": "luogo", "luogo": "venere", "testo": "Sonda o capsula funzionante su Venere"},
	{"id": "uomo_luna", "nome": "Uomo sulla Luna", "punti": 12, "livello": "media", "tipo": "uomo", "luogo": "luna", "testo": "Un uomo sulla Luna e ritorno"},
	{"id": "campione_phobos", "nome": "Campione di Phobos", "punti": 12, "livello": "media", "tipo": "campione", "luogo": "phobos", "testo": "Campione di Phobos sulla Terra"},
	{"id": "lander_mercurio", "nome": "Lander su Mercurio", "punti": 13, "livello": "media", "tipo": "luogo", "luogo": "mercurio", "testo": "Sonda o capsula funzionante su Mercurio"},
	{"id": "campione_cerere", "nome": "Campione di Cerere", "punti": 14, "livello": "difficile", "tipo": "campione", "luogo": "cerere", "testo": "Campione di Cerere sulla Terra"},
	{"id": "stazione_luna", "nome": "Stazione lunare", "punti": 15, "livello": "difficile", "tipo": "stazione", "luogo": "luna", "testo": "Un uomo sulla Luna a inizio anno"},
	{"id": "campione_marte", "nome": "Campione marziano", "punti": 16, "livello": "difficile", "tipo": "campione", "luogo": "marte", "testo": "Campione di Marte sulla Terra"},
	{"id": "campione_mercurio", "nome": "Campione di Mercurio", "punti": 19, "livello": "difficile", "tipo": "campione", "luogo": "mercurio", "testo": "Campione di Mercurio sulla Terra"},
	{"id": "stazione_marte", "nome": "Stazione marziana", "punti": 20, "livello": "difficile", "tipo": "stazione", "luogo": "marte", "testo": "Un uomo su Marte a inizio anno"},
	{"id": "uomo_marte", "nome": "Uomo su Marte", "punti": 24, "livello": "difficile", "tipo": "uomo", "luogo": "marte", "testo": "Un uomo su Marte e ritorno"},
	{"id": "campione_venere", "nome": "Campione venusiano", "punti": 24, "livello": "difficile", "tipo": "campione", "luogo": "venere", "testo": "Campione di Venere sulla Terra"},
	{"id": "stazione_venere", "nome": "Stazione venusiana", "punti": 27, "livello": "difficile", "tipo": "stazione", "luogo": "venere", "testo": "Un uomo su Venere a inizio anno"},
	{"id": "uomo_venere", "nome": "Uomo su Venere", "punti": 32, "livello": "difficile", "tipo": "uomo", "luogo": "venere", "testo": "Un uomo su Venere e ritorno"},
	{"id": "vita", "nome": "Vita extraterrestre", "punti": 40, "livello": "difficile", "tipo": "vita", "testo": "Campione con vita extraterrestre portato sulla Terra"},
]
const MISSIONI_OP := [
	{"id": "campione_ganimede", "nome": "Campione di Ganimede", "punti": 24, "livello": "op", "gruppo": "ganimede", "lettere": ["a"], "tipo": "campione", "luogo": "ganimede", "testo": "Campione di Ganimede sulla Terra", "esp": "op"},
	{"id": "lander_ganimede", "nome": "Lander su Ganimede", "punti": 16, "livello": "op", "gruppo": "ganimede", "lettere": ["a"], "tipo": "luogo", "luogo": "ganimede", "testo": "Sonda o capsula funzionante su Ganimede", "esp": "op"},
	{"id": "lander_callisto", "nome": "Lander su Callisto", "punti": 15, "livello": "op", "gruppo": "callisto", "lettere": ["a"], "tipo": "luogo", "luogo": "callisto", "testo": "Sonda o capsula funzionante su Callisto", "esp": "op"},
	{"id": "campione_europa", "nome": "Campione di Europa", "punti": 21, "livello": "op", "gruppo": "europa", "lettere": ["b"], "tipo": "campione", "luogo": "europa", "testo": "Campione di Europa sulla Terra", "esp": "op"},
	{"id": "esploratore_europa", "nome": "Esploratore dei ghiacci di Europa", "punti": 16, "livello": "op", "gruppo": "europa", "lettere": ["b"], "tipo": "esploratore", "luogo": "europa", "testo": "Separa e scarta un carico esploratore su Europa", "esp": "op"},
	{"id": "galileo_europa", "nome": "Rilevamento avanzato di Europa", "punti": 8, "livello": "op", "gruppo": "europa", "lettere": ["a", "g"], "tipo": "galileo", "luogo": "europa", "testo": "Rileva Europa con una sonda Galileo", "esp": "op"},
	{"id": "lander_europa", "nome": "Lander su Europa", "punti": 14, "livello": "op", "gruppo": "europa", "lettere": ["a", "b"], "tipo": "luogo", "luogo": "europa", "testo": "Sonda o capsula funzionante su Europa", "esp": "op"},
	{"id": "esploratore_titano", "nome": "Esploratore delle nubi di Titano", "punti": 22, "livello": "op", "gruppo": "titano", "lettere": ["a"], "tipo": "esploratore", "luogo": "titano", "testo": "Separa e scarta un carico esploratore su Titano", "esp": "op"},
	{"id": "lander_titano", "nome": "Lander su Titano", "punti": 17, "livello": "op", "gruppo": "titano", "lettere": ["b"], "tipo": "luogo", "luogo": "titano", "testo": "Sonda o capsula funzionante su Titano", "esp": "op"},
	{"id": "uomo_titano", "nome": "Uomo su Titano", "punti": 42, "livello": "op", "gruppo": "titano", "lettere": ["a", "b"], "tipo": "uomo", "luogo": "titano", "testo": "Un uomo su Titano e ritorno", "esp": "op"},
	{"id": "campione_titano", "nome": "Campione di Titano", "punti": 26, "livello": "op", "gruppo": "titano", "lettere": ["a", "b"], "tipo": "campione", "luogo": "titano", "testo": "Campione di Titano sulla Terra", "esp": "op"},
	{"id": "galileo_titano", "nome": "Rilevamento avanzato di Titano", "punti": 10, "livello": "op", "gruppo": "titano", "lettere": ["a", "b"], "tipo": "galileo", "luogo": "titano", "testo": "Rileva Titano con una sonda Galileo", "esp": "op"},
	{"id": "uomo_sorvolo_giove", "nome": "Sorvolo umano di Giove", "punti": 25, "livello": "op", "gruppo": "giove", "lettere": ["b"], "tipo": "uomo", "luogo": "sorvolo_giove", "testo": "Un uomo al sorvolo di Giove e ritorno", "esp": "op"},
	{"id": "stazione_giove", "nome": "Stazione gioviana", "punti": 25, "livello": "op", "gruppo": "giove", "lettere": ["b"], "tipo": "stazione", "luoghi": ["orbita_giove", "orbita_ganimede", "io", "europa", "ganimede", "callisto"], "testo": "Un uomo su Giove, in orbita o su una sua luna a inizio anno", "esp": "op"},
	{"id": "orbiter_giove", "nome": "Sonda in orbita di Giove", "punti": 9, "livello": "op", "gruppo": "giove", "lettere": ["a", "b"], "tipo": "luogo", "luogo": "orbita_giove", "testo": "Sonda o capsula funzionante in orbita di Giove", "esp": "op"},
	{"id": "esploratore_encelado", "nome": "Esploratore dei ghiacci di Encelado", "punti": 16, "livello": "op", "gruppo": "encelado", "lettere": ["b"], "tipo": "esploratore", "luogo": "encelado", "testo": "Separa e scarta un carico esploratore su Encelado", "esp": "op"},
	{"id": "lander_encelado", "nome": "Lander su Encelado", "punti": 12, "livello": "op", "gruppo": "encelado", "lettere": ["b"], "tipo": "luogo", "luogo": "encelado", "testo": "Sonda o capsula funzionante su Encelado", "esp": "op"},
	{"id": "campione_encelado", "nome": "Campione di Encelado", "punti": 20, "livello": "op", "gruppo": "encelado", "lettere": ["a", "b"], "tipo": "campione", "luogo": "encelado", "testo": "Campione di Encelado sulla Terra", "esp": "op"},
	{"id": "galileo_encelado", "nome": "Rilevamento avanzato di Encelado", "punti": 8, "livello": "op", "gruppo": "encelado", "lettere": ["a", "b"], "tipo": "galileo", "luogo": "encelado", "testo": "Rileva Encelado con una sonda Galileo", "esp": "op"},
	{"id": "lander_io", "nome": "Lander su Io", "punti": 12, "livello": "op", "gruppo": "io", "lettere": ["a"], "tipo": "luogo", "luogo": "io", "testo": "Sonda o capsula funzionante su Io", "esp": "op"},
	{"id": "campione_io", "nome": "Campione di Io", "punti": 20, "livello": "op", "gruppo": "io", "lettere": ["a"], "tipo": "campione", "luogo": "io", "testo": "Campione di Io sulla Terra", "esp": "op"},
	{"id": "galileo_io", "nome": "Rilevamento avanzato di Io", "punti": 7, "livello": "op", "gruppo": "io", "lettere": ["a"], "tipo": "galileo", "luogo": "io", "testo": "Rileva Io con una sonda Galileo", "esp": "op"},
	{"id": "orbiter_saturno", "nome": "Sonda in orbita di Saturno", "punti": 13, "livello": "op", "gruppo": "saturno", "lettere": ["a"], "tipo": "luogo", "luogo": "orbita_saturno", "testo": "Sonda o capsula funzionante in orbita di Saturno", "esp": "op"},
	{"id": "campione_saturno", "nome": "Campione degli anelli di Saturno", "punti": 25, "livello": "op", "gruppo": "saturno", "lettere": ["a"], "tipo": "campione", "luogo": "saturno", "testo": "Campione degli anelli di Saturno sulla Terra", "esp": "op"},
	{"id": "uomo_sorvolo_saturno", "nome": "Sorvolo umano di Saturno", "punti": 35, "livello": "op", "gruppo": "saturno", "lettere": ["b"], "tipo": "uomo", "luogo": "sorvolo_saturno", "testo": "Un uomo al sorvolo di Saturno e ritorno", "esp": "op"},
	{"id": "stazione_saturno", "nome": "Stazione saturniana", "punti": 30, "livello": "op", "gruppo": "saturno", "lettere": ["b"], "tipo": "stazione", "luoghi": ["orbita_saturno", "orbita_titano", "titano", "encelado"], "testo": "Un uomo in orbita di Saturno o su una sua luna a inizio anno", "esp": "op"},
	{"id": "rivela_urano", "nome": "Esplorazione di Urano", "punti": 9, "livello": "op", "gruppo": "nonesp", "lettere": [], "tipo": "rivela", "luogo": "urano", "testo": "Rivela il luogo Urano", "esp": "op"},
	{"id": "rivela_io", "nome": "Esplorazione di Io", "punti": 4, "livello": "op", "gruppo": "nonesp", "lettere": [], "tipo": "rivela", "luogo": "io", "testo": "Rivela il luogo Io", "esp": "op"},
	{"id": "grand_tour", "nome": "Grand Tour", "punti": 10, "livello": "op", "gruppo": "nonesp", "lettere": [], "tipo": "rivela", "luoghi": ["giove", "saturno", "urano", "nettuno"], "testo": "Rivela Giove, Saturno, Urano e Nettuno", "esp": "op"},
	{"id": "rivela_titano", "nome": "Esplorazione di Titano", "punti": 6, "livello": "op", "gruppo": "nonesp", "lettere": [], "tipo": "rivela", "luogo": "titano", "testo": "Rivela il luogo Titano", "esp": "op"},
	{"id": "rivela_nettuno", "nome": "Esplorazione di Nettuno", "punti": 10, "livello": "op", "gruppo": "nonesp", "lettere": [], "tipo": "rivela", "luogo": "nettuno", "testo": "Rivela il luogo Nettuno", "esp": "op"},
	{"id": "rivela_saturno", "nome": "Esplorazione di Saturno", "punti": 6, "livello": "op", "gruppo": "nonesp", "lettere": [], "tipo": "rivela", "luogo": "saturno", "testo": "Rivela il luogo Saturno", "esp": "op"},
	{"id": "rivela_callisto", "nome": "Esplorazione di Callisto", "punti": 3, "livello": "op", "gruppo": "nonesp", "lettere": [], "tipo": "rivela", "luogo": "callisto", "testo": "Rivela il luogo Callisto", "esp": "op"},
	{"id": "rivela_encelado", "nome": "Esplorazione di Encelado", "punti": 3, "livello": "op", "gruppo": "nonesp", "lettere": [], "tipo": "rivela", "luogo": "encelado", "testo": "Rivela il luogo Encelado", "esp": "op"},
	{"id": "rivela_europa", "nome": "Esplorazione di Europa", "punti": 4, "livello": "op", "gruppo": "nonesp", "lettere": [], "tipo": "rivela", "luogo": "europa", "testo": "Rivela il luogo Europa", "esp": "op"},
	{"id": "rivela_ganimede", "nome": "Esplorazione di Ganimede", "punti": 3, "livello": "op", "gruppo": "nonesp", "lettere": [], "tipo": "rivela", "luogo": "ganimede", "testo": "Rivela il luogo Ganimede", "esp": "op"},
	{"id": "rivela_giove", "nome": "Esplorazione di Giove", "punti": 5, "livello": "op", "gruppo": "nonesp", "lettere": [], "tipo": "rivela", "luogo": "giove", "testo": "Rivela il luogo Giove", "esp": "op"},
	{"id": "sistema_giove", "nome": "Esplorazione del sistema di Giove", "punti": 5, "livello": "op", "gruppo": "nonesp", "lettere": [], "tipo": "rivela", "luoghi": ["giove", "io", "europa", "ganimede", "callisto"], "testo": "Rivela Giove e tutte le sue lune", "esp": "op"},
]
## partite: quante missioni per livello
const DIFFICOLTA := {
	"facile": {"nome": "Facile", "facile": 5, "media": 0, "difficile": 0},
	"normale": {"nome": "Normale", "facile": 4, "media": 2, "difficile": 0},
	"difficile": {"nome": "Difficile", "facile": 3, "media": 3, "difficile": 2},
	"molto_difficile": {"nome": "Molto difficile", "facile": 1, "media": 4, "difficile": 4},
}
## con Outer Planets: missioni base (facile/media/difficile) + non esplorabili, tetto ai punti delle missioni Outer Planets
const DIFFICOLTA_OP := {
	"facile": {"facile": 5, "media": 0, "difficile": 0, "nonesp": 3, "tetto": 6},
	"normale": {"facile": 3, "media": 1, "difficile": 0, "nonesp": 4, "tetto": 13},
	"difficile": {"facile": 3, "media": 2, "difficile": 1, "nonesp": 5, "tetto": 24},
	"molto_difficile": {"facile": 1, "media": 2, "difficile": 1, "nonesp": 6, "tetto": 999},
}
## anni in cui sono disponibili le manovre a fionda (calendario di Outer Planets)
const FIONDE := {
	"giove": [1956, 1958, 1960, 1962, 1964, 1966, 1968, 1970, 1972, 1974, 1976, 1978, 1980, 1982, 1984, 1986],
	"saturno": [1957, 1960, 1963, 1966, 1969, 1972, 1975, 1978, 1981, 1984],
	"urano": [1957, 1962, 1967, 1972, 1977, 1982],
	"nettuno": [1958, 1964, 1970, 1976, 1982],
}
const NOMI_FIONDE := {"giove": "Giove", "saturno": "Saturno", "urano": "Urano", "nettuno": "Nettuno"}
const ANNO_INIZIO := 1956
const ANNO_FINE := 1976
const ANNO_FINE_LUNGO := 1986
const ANNO_RAPIDO := 1966
const FONDI_ANNUI := 25
const PREMIO_ALTRI := 10
const PENALITA_ASTRONAUTA := 2

## espansioni in gioco nella partita corrente ("op" = Outer Planets, "st" = Stations)
static var attive: Array = []

static func attiva(e: String) -> bool:
	return e == "" or attive.has(e)

static func ok(d: Dictionary) -> bool:
	return attiva(d.get("esp", ""))

static func missione(id: String) -> Dictionary:
	for m in MISSIONI:
		if m.id == id:
			return m
	for m in MISSIONI_OP:
		if m.id == id:
			return m
	return {}

static func e_esplorabile(l: String) -> bool:
	return l in ESPLORABILI or l in ESPLORABILI_OP

static func esplorabili() -> Array:
	var r: Array = ESPLORABILI.duplicate()
	if attiva("op"):
		r.append_array(ESPLORABILI_OP)
	return r

static func negozio() -> Array:
	return NEGOZIO.filter(func(t): return ok(COMPONENTI[t]))

static func razzi() -> Array:
	return RAZZI.filter(func(t): return ok(COMPONENTI[t]))

static func ordine_av() -> Array:
	return ORDINE_AVANZAMENTI.filter(func(a): return ok(AVANZAMENTI[a]))

static func luoghi_attivi() -> Array:
	var r := []
	for l in LUOGHI:
		if ok(LUOGHI[l]):
			r.append(l)
	return r

## manovre di un luogo con le espansioni in gioco
static func manovre_di(l: String) -> Array:
	var info: Dictionary = LUOGHI.get(l, {})
	if attiva("op") and info.has("manovre_op"):
		return info.manovre_op
	return info.get("manovre", []).filter(func(m): return ok(m))

## chiave univoca di una manovra (due manovre possono portare allo stesso luogo, per esempio con l'aerofrenata)
static func chiave(m: Dictionary) -> String:
	return m.a + ("+aero" if m.get("aero", false) else "")

static func dest_di(k: String) -> String:
	return k.get_slice("+", 0)

static func nome_luogo(id: String) -> String:
	return LUOGHI.get(id, {}).get("nome", id)

static func manovra(da: String, k: String) -> Dictionary:
	for m in manovre_di(da):
		if chiave(m) == k:
			return m
	return {}

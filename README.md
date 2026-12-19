# Leaving Earth

Versione digitale di **Leaving Earth** (Joseph Fatula, The Lumenaris Group, 2015): la corsa allo spazio dal
1956 al 1976. Gioco base con la mini-espansione Mercurio, espansioni Outer Planets e Stations (anche insieme).

Si gioca su GitHub Pages: https://tannoiser2.github.io/Leaving-Earth/

## Cosa fa

- Tiene i conti di **massa × difficoltà = spinta**, pesca gli **esiti** dagli avanzamenti (60 successi, 15 minori,
  15 maggiori), tira i dadi della radiazione e del volo suborbitale, applica atmosfera, atterraggi ed esplorazioni,
  controlla le **missioni** (anche quelle di inizio anno), la sopravvivenza degli astronauti, i $10 di consolazione,
  le missioni diventate impossibili e la fine della partita.
- Tavolo con le **carte originali** in 2D e in 3D (spostamento, zoom, rotazione e inclinazione anche con le dita su iPad).
- **Pianificatore di missioni**: calcola a ritroso i razzi di ogni stadio, come nel capitolo del regolamento.
- **Avversari del computer** (IA) per i posti vuoti, con le strategie dei giocatori esperti: collaudi a terra,
  missioni che collaudano i razzi, fallimenti tolti subito, rilevamento a distanza, voli di prova senza equipaggio.
- **Solitario** del regolamento (vinci se a fine 1976 hai più punti delle missioni non compiute).
- **Online** con salvataggio su Firebase (progetto condiviso della ludoteca, radice `leavingearth`):
  smartphone via QR code (agenzia, veicoli, negozio e scelte sul telefono, tavolo sulla TV) e giocatori da casa.
- **Tutorial** guidato (i primi quattro anni della NASA, dal razzo sonda all'esplorazione della Luna) e
  **regolamento** completo in italiano.

## Struttura

- `scripts/dati.gd` – carte del gioco (componenti, avanzamenti, luoghi e manovre, missioni)
- `scripts/regole.gd` – motore delle regole (stato in JSON, azioni che aspettano le scelte dei giocatori)
- `scripts/ia.gd` – giocatori del computer
- `scripts/main.gd` – interfaccia; `vista2d.gd`, `vista3d.gd` – il tavolo
- `scripts/regolamento.gd`, `scripts/tutorial.gd`
- `web/telefono.html` – pagina degli smartphone; `web/dati.json` si rigenera con `godot --headless -s tools/esporta_dati.gd`
- `assets/img/` – carte ritagliate dai moduli TTS (Desktop/Ludoteca/Leaving Earth); Stations con `tools/carte_estrai_st.py`

## Prove

```
godot --headless --path . -s tests/sim.gd -- n=10 g=3 d=normale   # partite fra IA (aggiungi op e/o st per le espansioni)
godot --headless --path . -s tests/tutorial.gd                    # il tutorial dall'inizio alla fine
python3 tools/controlla_glifi.py                                  # niente caratteri mancanti nei font
tools/foto.sh partita 1600x1000 /tmp/partita.png                  # screenshot
```

## Pubblicazione

Solo a richiesta: Actions → *Pubblica* → *Run workflow*, oppure un commit con `[pubblica]` nel messaggio.
La ludoteca (anche quella privata su Cloudflare) trova il gioco da sola grazie alla cartella `ludoteca/`.

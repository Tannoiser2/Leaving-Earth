#!/usr/bin/env python3
"""Ritaglia le carte di Stations dai fogli del modulo TTS (Desktop/Ludoteca/Leaving Earth, modulo 1833069189).
Uso: carte_estrai_st.py <cartella immagini del modulo> <file json del modulo> [cartella di uscita]
Le immagini si riconoscono dalle ultime 40 cifre esadecimali dell'indirizzo, come nel modulo."""
import json, os, re, sys
from PIL import Image

SRC, JS = sys.argv[1], sys.argv[2]
OUT = sys.argv[3] if len(sys.argv) > 3 else 'assets/img'
idx = {os.path.splitext(f)[0][-40:]: os.path.join(SRC, f) for f in os.listdir(SRC)}

def trova(url):
    return idx.get(re.sub(r'[^A-Za-z0-9]', '', url)[-40:])

fogli, retri, unici = {}, {}, {}
tiles = {}
def walk(o):
    for k, v in o.get('CustomDeck', {}).items():
        fogli.setdefault(int(k), (trova(v['FaceURL']), v['NumWidth'], v['NumHeight']))
        retri.setdefault(int(k), trova(v['BackURL']))
        unici.setdefault(int(k), v.get('UniqueBack', False))
    ci = o.get('CustomImage')
    if ci:
        tiles.setdefault(o.get('Nickname', ''), (trova(ci.get('ImageURL', '')), trova(ci.get('ImageSecondaryURL', ''))))
    for c in o.get('ContainedObjects', []):
        walk(c)
for o in json.load(open(JS))['ObjectStates']:
    walk(o)

_cache = {}
def foglio(path):
    if path not in _cache:
        _cache[path] = Image.open(path).convert('RGB')
    return _cache[path]

def taglia(k, i, retro=False):
    path, cols, rows = fogli[k]
    if retro and not unici.get(k, False):
        return foglio(retri[k]).copy()   # un solo retro per tutto il mazzo
    im = foglio(retri[k] if retro else path)
    w, h = im.width / cols, im.height / rows
    r, c = divmod(i, cols)
    return im.crop((round(c * w), round(r * h), round(c * w + w), round(r * h + h)))

def salva(img, rel, dim):
    p = os.path.join(OUT, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    img.resize(dim, Image.LANCZOS).save(p, 'WEBP', quality=88, method=4)

COMP = (232, 372); LUO = (720, 720); MIS = (480, 741); AV = (720, 465)

# componenti (fronte e lato danneggiato); le carte aggiornate del modulo sostituiscono le prime versioni
nomi = ['daedalus', 'esperimento', 'cibo', 'cibo5', 'generatore', 'habitat_suolo', 'idroponica', 'serbatoio_g', 'mod_medico',
        'medicinali', 'rover', 'mod_scienza', 'serbatoio_p', 'habitat_spazio', 'shuttle', 'ricambi', 'ricambi5']
retro_nome = {'esperimento': 'esperimento_fatto', 'habitat_suolo': 'habitat_suolo_montato'}
senza_danno = {'cibo', 'cibo5', 'medicinali', 'ricambi', 'ricambi5'}
for i, n in enumerate(nomi):
    salva(taglia(436, i), f'componenti/{n}.webp', COMP)
    if n not in senza_danno:
        salva(taglia(436, i, True), f'componenti/{retro_nome.get(n, n + "_d")}.webp', COMP)
for i, n in [(4, 'daedalus'), (5, 'serbatoio_g'), (6, 'generatore')]:
    salva(taglia(435, i), f'componenti/{n}.webp', COMP)
    salva(taglia(447, i), f'componenti/{n}_d.webp', COMP)

# astronauti di Stations
ast = {0: 'tamayo', 1: 'prunariu', 2: 'garneau', 8: 'baudry', 9: 'neri', 10: 'sharma', 16: 'jahn', 17: 'ockels', 18: 'remek'}
for i, n in ast.items():
    salva(taglia(443, i), f'componenti/astronauta_{n}.webp', COMP)
    salva(taglia(443, i, True), f'componenti/astronauta_{n}_d.webp', COMP)

# avanzamenti
for nick, n in [('Rover Advancement', 'rover'), ('Synthesis Advancement', 'sintesi'), ('Space Shuttle Advancement', 'shuttle')]:
    a, _b = tiles[nick]
    salva(Image.open(a).convert('RGB'), f'avanzamenti/{n}.webp', AV)

# missioni
for i in range(12):
    salva(taglia(452, i), f'missioni/st_facile_{i}.webp', MIS)
salva(taglia(456, 21), 'missioni/st_facile_12.webp', MIS)
salva(taglia(456, 25), 'missioni/st_facile_13.webp', MIS)
for i in range(17):
    salva(taglia(442, i), f'missioni/st_media_{i}.webp', MIS)
for i in range(19):
    salva(taglia(319, i), f'missioni/st_difficile_{i}.webp', MIS)
for i in range(4):
    salva(taglia(451, i), f'missioni/st_occupazione_{i}.webp', MIS)
salva(taglia(440, 1), 'missioni/st_vita_0.webp', MIS)
salva(taglia(440, 0), 'missioni/st_vita_1.webp', MIS)
for k, n in [(452, 'facile'), (442, 'media'), (319, 'difficile'), (451, 'occupazione'), (440, 'vita')]:
    salva(taglia(k, 0, True), f'missioni/retro_st_{n}.webp', MIS)

# luoghi fissi di Stations
fissi = ['sorvolo_venere', 'orbita_venere', 'orbita_terrestre', 'terra', 'ciclatore_terra', 'sorvolo_lunare', 'orbita_lunare',
         'sorvolo_marte', 'orbita_marte', 'ciclatore_marte', 'interno']
for i, n in enumerate(fissi):
    salva(taglia(331, i), f'luoghi/st_{n}.webp', LUO)
salva(taglia(329, 0), 'luoghi/st_sorvolo_mercurio.webp', LUO)
salva(taglia(329, 1), 'luoghi/st_orbita_mercurio.webp', LUO)

# luoghi esplorabili: carte (nell'ordine di Dati.CARTE_LUOGO_ST) e retro
espl = {'luna': (323, [0, 1, 2, 3]), 'venere': (322, [0, 1, 2, 3, 4, 5]), 'suborbitale': (324, [0, 2, 3, 4]),
        'cerere': (325, [0, 1, 2, 3, 4]), 'marte': (326, [0, 1, 2, 3, 4]), 'phobos': (327, [0, 1, 2, 3, 4]),
        'radiazione': (328, [0, 1, 2, 3, 4]), 'mercurio': (318, [0, 1, 2])}
for n, (k, ii) in espl.items():
    for j, i in enumerate(ii):
        salva(taglia(k, i), f'luoghi/st_{n}_{j}.webp', LUO)
    salva(taglia(k, 0, True), f'luoghi/st_{n}_retro.webp', LUO)

# caratteristiche (nell'ordine di Dati.CARATTERISTICHE) e retro
car = {'luna': (459, range(12)), 'marte': (460, range(14)), 'phobos': (399, range(8)), 'venere': (115, range(6)),
       'cerere': (447, range(4))}
CAR = (372, 520)
for n, (k, ii) in car.items():
    for j, i in enumerate(ii):
        salva(taglia(k, i), f'caratteristiche/{n}_{j}.webp', CAR)
    if n == 'cerere':
        salva(taglia(435, 0), 'caratteristiche/cerere_retro.webp', CAR)
    else:
        salva(taglia(k, 0, True), f'caratteristiche/{n}_retro.webp', CAR)
print('fatto')

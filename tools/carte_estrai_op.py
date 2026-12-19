#!/usr/bin/env python3
"""Ritaglia le carte di Outer Planets dai fogli del modulo TTS (stesse dimensioni delle carte base)."""
import os, sys
from PIL import Image
SRC = '/mnt/user-data/uploads/Leaving Earth/_estratto/1732435552/Images/httpiimgurcom%s'
OUT = sys.argv[1] if len(sys.argv) > 1 else '/home/claude/carte/orig'
def foglio(n, ext='jpg'):
    return Image.open(SRC % (n + ext + '.' + ext)).convert('RGB')
def taglia(im, idx, cols, rows):
    w = im.width / cols; h = im.height / rows
    r, c = divmod(idx, cols)
    return im.crop((round(c * w), round(r * h), round(c * w + w), round(r * h + h)))
def salva(img, rel, dim=None):
    p = os.path.join(OUT, rel); os.makedirs(os.path.dirname(p), exist_ok=True)
    if dim:
        img = img.resize(dim, Image.LANCZOS)
    img.save(p, 'WEBP', quality=88, method=4)

# luoghi
luo = foglio('gr2xqOD'); lr = foglio('vJUQnfQ')
fissi = {0: 'orbita_ganimede', 1: 'sorvolo_marte_op', 2: 'sorvolo_nettuno', 3: 'orbita_giove', 4: 'sorvolo_giove', 5: 'esterno',
         6: 'sorvolo_saturno', 7: 'orbita_saturno', 8: 'orbita_titano', 9: 'sorvolo_venere_op', 10: 'sorvolo_urano'}
for i, n in fissi.items():
    salva(taglia(luo, i, 10, 7), f'luoghi/{n}.webp', (720, 720))
gruppi = {'ganimede': [11, 12, 13], 'europa': [14, 15, 16, 17], 'titano': [18, 19, 20], 'saturno': [21, 22, 23], 'nettuno': [24],
          'urano': [25], 'giove': [26, 27, 28], 'io': [29, 30, 31], 'encelado': [32, 33, 34], 'callisto': [35, 36, 37]}
for n, idx in gruppi.items():
    for k, i in enumerate(idx):
        salva(taglia(luo, i, 10, 7), f'luoghi/{n}_{k}.webp', (720, 720))
    salva(taglia(lr, idx[0], 10, 7), f'luoghi/{n}_retro.webp', (720, 720))

# componenti
co = foglio('IZOefna'); cd = foglio('LpkcGBl')
nomi = {0: 'esploratore', 1: 'galileo', 2: 'proton', 3: 'astronauta_ride', 4: 'astronauta_schmitt', 5: 'astronauta_musgrave',
        6: 'astronauta_chretien', 7: 'astronauta_merbold', 8: 'campione_callisto', 9: 'campione_ganimede', 10: 'campione_europa',
        11: 'campione_encelado', 12: 'campione_titano', 13: 'campione_io', 14: 'campione_saturno'}
for i, n in nomi.items():
    salva(taglia(co, i, 10, 7), f'componenti/{n}.webp', (232, 372))
    if i <= 7:
        salva(taglia(cd, i, 10, 7), f'componenti/{n}_d.webp', (232, 372))

# avanzamenti
av = foglio('GwZHKDw')
for i, n in enumerate(['aerofrenata', 'proton']):
    salva(taglia(av, i, 10, 7), f'avanzamenti/{n}.webp', (720, 465))

# missioni
mi = foglio('P9i0Zyc')
ordine = ['campione_ganimede', 'lander_ganimede', 'lander_callisto', 'campione_europa', 'esploratore_europa', 'galileo_europa',
          'lander_europa', 'esploratore_titano', 'lander_titano', 'uomo_titano', 'campione_titano', 'galileo_titano',
          'uomo_sorvolo_giove', 'stazione_giove', 'orbiter_giove', 'esploratore_encelado', 'lander_encelado', 'campione_encelado',
          'galileo_encelado', 'lander_io', 'campione_io', 'galileo_io', 'orbiter_saturno', 'campione_saturno', 'uomo_sorvolo_saturno',
          'stazione_saturno', 'rivela_urano', 'rivela_io', 'grand_tour', 'rivela_titano', 'rivela_nettuno', 'rivela_saturno',
          'rivela_callisto', 'rivela_encelado', 'rivela_europa', 'rivela_ganimede', 'rivela_giove', 'sistema_giove']
for i, n in enumerate(ordine):
    salva(taglia(mi, i, 10, 7), f'missioni/{n}.webp', (480, 741))
print('fatto')

#!/usr/bin/env python3
"""Ritaglia le carte originali dai fogli del modulo TTS e le salva come webp nel progetto."""
import os, sys
from PIL import Image
SRC = '/mnt/user-data/uploads/Leaving Earth/_estratto/1329346692/Images/httpiimgurcom%s'
OUT = sys.argv[1] if len(sys.argv) > 1 else '/home/claude/carte/orig'
def foglio(n, ext='jpg'):
    return Image.open(SRC % (n + ext + '.' + ext)).convert('RGB')
def taglia(im, idx, cols, rows):
    w = im.width / cols; h = im.height / rows
    r, c = divmod(idx, cols)
    return im.crop((round(c * w), round(r * h), round(c * w + w), round(r * h + h)))
def salva(img, rel, larg=None):
    p = os.path.join(OUT, rel); os.makedirs(os.path.dirname(p), exist_ok=True)
    if larg and img.width > larg:
        img = img.resize((larg, round(img.height * larg / img.width)), Image.LANCZOS)
    img.save(p, 'WEBP', quality=88, method=4)

comp = foglio('OULAYz9'); retro = foglio('qnN0nJA')
astro = ['yegorov','aldrin','armstrong','bykovsky','collins','feoktistov','gagarin','glenn','grissom','komarov','lovell','shepard','tereshkova','titov','walker']
astro_retro = ['aldrin','feoktistov','grissom','komarov','lovell','armstrong','gagarin','glenn','shepard','walker','bykovsky','collins','tereshkova','titov','yegorov']
for i, n in enumerate(astro):
    salva(taglia(comp, i, 10, 7), f'componenti/astronauta_{n}.webp')
    salva(taglia(retro, astro_retro.index(n), 10, 7), f'componenti/astronauta_{n}_d.webp')
altri = {15: 'aldrin', 16: 'apollo', 17: 'eagle', 18: 'vostok', 19: 'sonda', 20: 'ionico', 24: 'atlas', 25: 'juno', 26: 'saturn', 27: 'soyuz',
         28: 'campione_cerere', 29: 'campione_marte', 30: 'campione_mercurio', 31: 'campione_luna', 32: 'campione_phobos', 33: 'rifornimenti', 34: 'rifornimenti5', 35: 'campione_venere'}
for i, n in altri.items():
    salva(taglia(comp, i, 10, 7), f'componenti/{n}.webp')
    if i <= 20 or 24 <= i <= 27:
        salva(taglia(retro, i, 10, 7), f'componenti/{n}_d.webp')
for i, n in {21: 'maggiore', 22: 'minore', 23: 'successo'}.items():
    salva(taglia(comp, i, 10, 7), f'esiti/{n}.webp')
salva(taglia(retro, 21, 10, 7), 'esiti/retro.webp')

luo = foglio('yi0661v'); lr = foglio('UktV6KQ')
fissi = {3: 'orbita_terrestre', 4: 'terra', 6: 'sorvolo_lunare', 7: 'orbita_lunare', 8: 'sorvolo_marte', 9: 'orbita_marte', 10: 'sorvolo_venere',
         11: 'orbita_venere', 12: 'interno', 13: 'sorvolo_mercurio', 14: 'orbita_mercurio'}
for i, n in fissi.items():
    salva(taglia(luo, i, 10, 7), f'luoghi/{n}.webp')
gruppi = {'cerere': [0, 2, 1], 'marte': [15, 16, 17], 'mercurio': [18, 19], 'luna': [21, 22, 20, 23], 'phobos': [24, 25, 26],
          'radiazione': [27, 28, 29], 'suborbitale': [30, 31, 33, 32], 'venere': [34, 35, 36, 37]}
for n, idx in gruppi.items():
    for k, i in enumerate(idx):
        salva(taglia(luo, i, 10, 7), f'luoghi/{n}_{k}.webp')
    salva(taglia(lr, idx[0], 10, 7), f'luoghi/{n}_retro.webp')

mis = foglio('riTb49y'); mr = foglio('5kzcZEY')
ordine = {20: 'rivela_luna', 21: 'uomo_orbita', 22: 'rivela_marte', 23: 'sounding', 24: 'satellite', 25: 'uomo_spazio', 26: 'stazione_venere',
          27: 'campione_venere', 28: 'uomo_marte', 29: 'stazione_marte', 30: 'vita', 31: 'uomo_venere', 32: 'stazione_luna', 33: 'campione_marte',
          34: 'campione_mercurio', 35: 'campione_cerere', 36: 'uomo_luna', 37: 'campione_phobos', 38: 'lander_mercurio', 39: 'lander_cerere',
          40: 'campione_luna', 41: 'lander_venere', 42: 'lander_luna', 43: 'rivela_venere', 44: 'rivela_mercurio', 45: 'stazione', 46: 'lander_marte'}
for i, n in ordine.items():
    salva(taglia(mis, i, 10, 7), f'missioni/{n}.webp')
salva(taglia(mr, 20, 10, 7), 'missioni/retro_facile.webp')
salva(taglia(mr, 36, 10, 7), 'missioni/retro_media.webp')
salva(taglia(mr, 26, 10, 7), 'missioni/retro_difficile.webp')
ag = {0: 'cnes', 4: 'sac', 8: 'okb', 12: 'nasa', 16: 'isas'}
for i0, n in ag.items():
    for k in range(4):
        salva(taglia(mis, i0 + k, 10, 7), f'veicoli/{n}_{k}.webp')
        salva(taglia(mr, i0 + k, 10, 7), f'veicoli/{n}_retro.webp')

av = foglio('kt7rUs1')
for i, n in enumerate(['ionico', 'juno', 'atterraggio', 'supporto', 'rientro', 'rendezvous', 'saturn', 'soyuz', 'rilevamento', 'atlas']):
    salva(taglia(av, i, 10, 7), f'avanzamenti/{n}.webp')
a1 = foglio('OTyBGnQ'); a2 = foglio('pNfeD5D')
for i, n in enumerate(['sac', 'cnes', 'isas', 'nasa', 'okb']):
    salva(taglia(a1, i, 10, 7), f'agenzie/{n}_ionico.webp')
    salva(taglia(a2, i, 10, 7), f'agenzie/{n}.webp')
salva(taglia(a2, 5, 10, 7), 'agenzie/calendario_1.webp')
salva(taglia(a1, 5, 10, 7), 'agenzie/calendario_2.webp')
soldi = foglio('gz1XIFV')
for i, n in enumerate([1, 2, 5, 10, 20]):
    salva(taglia(soldi, i, 10, 7), f'soldi/{n}.webp')
print('fatto')

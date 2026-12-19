#!/usr/bin/env python3
"""Controlla che ogni carattere usato nei testi del gioco esista nei font (niente quadratini).

Uso: python3 tools/controlla_glifi.py
Legge i testi di scripts/*.gd, dei dati e delle pagine web (gioco e telefono) e li confronta con i font dei testi
(Archivo Narrow normale e grassetto) e dei titoli (Oswald). Esce con errore se manca qualcosa.
"""
import glob, os, sys, re
from fontTools.ttLib import TTFont

R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
testo = ''
for f in glob.glob(R + '/scripts/*.gd'):
    src = open(f, encoding='utf-8').read()
    # solo le stringhe (i commenti non si vedono)
    testo += ''.join(re.findall(r'"((?:[^"\\]|\\.)*)"', src)) + ''.join(re.findall(r'"""(.*?)"""', src, re.S))
for f in [R + '/web/shell.html', R + '/web/telefono.html', R + '/web/dati.json']:
    testo += open(f, encoding='utf-8').read()
caratteri = set(testo) - set('\n\t\r')
errori = 0
# Oswald (titoli) ha Archivo Narrow come riserva: basta che i caratteri ci siano in Archivo
for font in ['ArchivoNarrow-Regular.ttf', 'ArchivoNarrow-Bold.ttf']:
    cmap = TTFont(R + '/assets/font/' + font).getBestCmap()
    manca = sorted(ch for ch in caratteri if ord(ch) not in cmap and ord(ch) > 31)
    if manca:
        print(f'{font}: mancano {"".join(manca)!r} ' + ' '.join(f'U+{ord(c):04X}' for c in manca))
        errori += 1
    else:
        print(f'{font}: tutti i {len(caratteri)} caratteri ci sono')
sys.exit(1 if errori else 0)

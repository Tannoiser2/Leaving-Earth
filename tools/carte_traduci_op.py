#!/usr/bin/env python3
"""Testi italiani sulle carte di Outer Planets (stessa tecnica di traduci.py)."""
import sys
ARGV = list(sys.argv)
sys.argv = sys.argv[:3]
try:
    import traduci as T
except ImportError:
    import carte_traduci as T
from carte_traduci import carica, salva, cancella, colore_testo, scrivi, fondo_moda, maschera_luce, sfuma, a_capo, componente, danneggiato, contrasto, cancella_colore

NOMI = {
    'orbita_ganimede': ['ORBITA DI', 'GANIMEDE'], 'sorvolo_marte_op': ['SORVOLO', 'DI MARTE'], 'sorvolo_nettuno': ['SORVOLO', 'DI NETTUNO'],
    'orbita_giove': ['ORBITA', 'DI GIOVE'], 'sorvolo_giove': ['SORVOLO', 'DI GIOVE'], 'esterno': ['TRASFERIMENTO', 'PIANETI', 'ESTERNI'],
    'sorvolo_saturno': ['SORVOLO', 'DI SATURNO'], 'orbita_saturno': ['ORBITA', 'DI SATURNO'], 'orbita_titano': ['ORBITA', 'DI TITANO'],
    'sorvolo_venere_op': ['SORVOLO', 'DI VENERE'], 'sorvolo_urano': ['SORVOLO', 'DI URANO'],
}
BOX_NOME = {
    'orbita_ganimede': (150, 296, 596, 420), 'sorvolo_marte_op': (250, 298, 488, 438), 'sorvolo_nettuno': (190, 262, 556, 382),
    'orbita_giove': (208, 136, 526, 258), 'sorvolo_giove': (214, 316, 532, 432), 'esterno': (234, 286, 508, 394),
    'sorvolo_saturno': (214, 312, 530, 432), 'orbita_saturno': (240, 262, 556, 380), 'orbita_titano': (258, 262, 490, 382),
    'sorvolo_venere_op': (258, 316, 492, 450), 'sorvolo_urano': (206, 270, 534, 388),
}
ETICHETTE = {
    'orbita_ganimede': [((186, 56, 340, 152), ['ORBITA', 'DI GIOVE'], 0, 'c'), ((612, 388, 662, 606), 'GANIMEDE', 90, 'c')],
    'sorvolo_marte_op': [((86, 40, 140, 318), 'SORVOLO GIOVE', 270, 'c'), ((86, 498, 132, 598), 'PERSO', 270, 'c'),
                         ((578, 148, 668, 262), ['ORBITA', 'MARTE'], 90, 'c'), ((504, 604, 606, 652), 'MARTE', 0, 's')],
    'sorvolo_nettuno': [((86, 396, 132, 492), 'PERSO', 270, 'c')],
    'orbita_giove': [((612, 36, 662, 320), 'SORVOLO GIOVE', 90, 'c'), ((404, 594, 612, 628), 'ORBITA', 0, 's'), ((404, 630, 520, 668), 'GANIMEDE', 0, 's')],
    'sorvolo_giove': [((84, 118, 166, 272), ['SORVOLO', 'SATURNO'], 270, 'c'), ((408, 64, 528, 104), 'ESTERNO', 0, 's'),
                      ((98, 496, 182, 652), ['ORBITA', 'GIOVE'], 270, 'c'), ((612, 498, 660, 596), 'PERSO', 90, 'c')],
    'esterno': [((66, 52, 140, 194), ['SORVOLO', 'GIOVE'], 270, 'c'), ((314, 42, 456, 110), ['SORVOLO', 'SATURNO'], 0, 's'),
                ((596, 112, 674, 270), ['SORVOLO', 'URANO'], 90, 'c'), ((68, 410, 142, 518), ['ORBITA', 'MARTE'], 270, 'c'),
                ((594, 400, 674, 522), ['ORBITA', 'TERRESTRE'], 90, 'c'), ((360, 468, 454, 506), 'PERSO', 0, 's'), ((322, 636, 418, 672), 'CERERE', 0, 's')],
    'sorvolo_saturno': [((88, 196, 124, 316), 'ESTERNO', 270, 'c'), ((580, 108, 664, 288), ['SORVOLO', 'URANO'], 90, 'c'),
                        ((576, 348, 650, 494), ['ORBITA', 'SATURNO'], 90, 'c'), ((88, 500, 124, 596), 'PERSO', 270, 'c')],
    'orbita_saturno': [((134, 62, 408, 108), 'SORVOLO SATURNO', 0, 's'), ((100, 390, 174, 496), ['ORBITA', 'TITANO'], 270, 'c'),
                       ((134, 606, 246, 650), 'TITANO', 0, 's'), ((404, 606, 620, 650), 'ENCELADO', 0, 's')],
    'orbita_titano': [((578, 170, 664, 328), ['ORBITA', 'SATURNO'], 90, 'c'), ((406, 608, 518, 652), 'TITANO', 0, 's')],
    'sorvolo_venere_op': [((308, 62, 576, 106), 'SORVOLO GIOVE', 0, 's'), ((576, 140, 664, 264), ['ORBITA', 'VENERE'], 90, 'c'),
                          ((626, 474, 666, 590), 'VENERE', 90, 'c'), ((254, 608, 334, 648), 'PERSO', 0, 'd')],
    'sorvolo_urano': [((88, 196, 124, 322), 'ESTERNO', 270, 'c'), ((404, 66, 580, 158), ['SORVOLO', 'NETTUNO'], 0, 's'),
                      ((622, 398, 662, 490), 'PERSO', 90, 'c')],
}
# luoghi esplorabili: nome, intestazione (manovra), riquadro "inesplorato" (fronte = carta rivelata, retro = coperta)
ESP = {
    'ganimede': {'nome': ((168, 290, 584, 358), 'GANIMEDE'), 'testa': [((80, 390, 172, 610), ['ORBITA', 'GANIMEDE'], 270, 'c')],
                 'nome_r': ((152, 292, 568, 356), 'GANIMEDE'), 'testa_r': [((80, 390, 172, 600), ['ORBITA', 'GANIMEDE'], 270, 'c')]},
    'europa': {'testa': [((138, 62, 404, 108), 'ORBITA DI GIOVE', 0, 's')], 'testa_r': [((118, 66, 390, 114), 'ORBITA DI GIOVE', 0, 's')],
               'inesp': (284, 440, 484, 486)},
    'titano': {'nome': ((250, 262, 486, 318), 'TITANO'), 'testa': [((404, 58, 652, 114), 'ORBITA DI TITANO', 0, 's')],
               'nome_r': ((232, 268, 466, 322), 'TITANO'), 'testa_r': [((378, 66, 620, 116), 'ORBITA DI TITANO', 0, 's')], 'inesp': (282, 474, 482, 524)},
    'saturno': {'nome': ((210, 278, 532, 330), 'SATURNO'), 'nome_r': ((186, 282, 504, 336), 'SATURNO'), 'inesp': (280, 462, 476, 508)},
    'giove': {'nome': ((150, 268, 590, 330), 'GIOVE'), 'nome_r': ((140, 266, 566, 334), 'GIOVE'), 'inesp': (286, 458, 482, 504)},
    'io': {'testa': [((404, 58, 556, 100), 'ORBITA', 0, 's'), ((404, 108, 560, 150), 'DI GIOVE', 0, 's')],
           'testa_r': [((390, 64, 544, 108), 'ORBITA', 0, 's'), ((390, 114, 548, 154), 'DI GIOVE', 0, 's')], 'inesp': (292, 452, 486, 502)},
    'encelado': {'nome': ((160, 284, 590, 348), 'ENCELADO'), 'testa': [((400, 62, 552, 106), 'ORBITA', 0, 's'), ((400, 112, 556, 152), 'DI SATURNO', 0, 's')],
                 'nome_r': ((142, 288, 572, 352), 'ENCELADO'), 'testa_r': [((380, 66, 528, 106), 'ORBITA', 0, 's'), ((380, 112, 532, 154), 'DI SATURNO', 0, 's')],
                 'inesp': (284, 488, 482, 534)},
    'callisto': {'testa': [((86, 118, 128, 396), 'SORVOLO GIOVE', 270, 'c'), ((404, 58, 558, 100), 'ORBITA', 0, 's'), ((404, 106, 520, 150), 'GIOVE', 0, 's')],
                 'testa_r': [((70, 110, 116, 402), 'SORVOLO GIOVE', 270, 'c'), ((376, 62, 530, 104), 'ORBITA', 0, 's'), ((376, 110, 496, 154), 'GIOVE', 0, 's')],
                 'inesp': (280, 500, 476, 546)},
    'urano': {'nome': ((208, 268, 538, 318), 'URANO'), 'nome_r': ((188, 276, 522, 324), 'URANO'), 'inesp': (288, 468, 488, 514)},
    'nettuno': {'nome': ((186, 278, 558, 328), 'NETTUNO'), 'nome_r': ((166, 286, 538, 336), 'NETTUNO'), 'inesp': (284, 478, 482, 526)},
}
EFFETTI = {
    'ganimede_0': ((222, 480, 474, 610), ['OCEANO LIQUIDO', 'SOTTO CHILOMETRI', 'DI ROCCIA E GHIACCIO']),
    'ganimede_2': ((286, 470, 484, 650), ['MINERALI', 'PREZIOSI', 'CAMPIONE SULLA', 'TERRA: $50']),
    'europa_0': ((168, 428, 516, 516), ["OCEANO D'ACQUA LIQUIDA", 'SOTTO MOLTO GHIACCIO']),
    'europa_1': ((150, 428, 540, 516), ["OCEANO D'ACQUA LIQUIDA", 'SOTTO UNA CROSTA SOTTILE']),
    'europa_2': ((182, 402, 562, 536), ['LETTURE STRANE, VEICOLO', 'DISTRUTTO DA UNA', 'FORZA SCONOSCIUTA']),
    'europa_3': ((236, 404, 512, 540), ['VITA ACQUATICA IN UN', 'VASTO OCEANO SOTTO', 'IL GHIACCIO SOTTILE']),
    'titano_0': ((142, 462, 530, 556), ['ATMOSFERA DENSA', 'DI AZOTO E METANO']),
    'titano_1': ((214, 456, 546, 592), ['VITA A BASE DI METANO,', 'DIVERSA DA TUTTO CIÒ', "CHE C'È SULLA TERRA"]),
    'titano_2': ((196, 456, 566, 550), ['IDROCARBURI LIQUIDI,', 'RIFORNIMENTI']),
    'saturno_0': ((190, 455, 610, 536), ['UN DADO PER ASTRONAUTA:', 'CON 1-2 È INABILE']),
    'saturno_2': ((200, 448, 566, 624), ['DETRITI DEGLI ANELLI', 'DI SATURNO: CON 1-2', 'AL DADO DANNO A UN', 'COMPONENTE A SCELTA']),
    'giove_0': ((182, 455, 604, 544), ['UN DADO PER ASTRONAUTA:', 'CON 1 È INABILE']),
    'giove_1': ((150, 446, 646, 582), ['UN DADO PER ASTRONAUTA:', 'CON 1-6 È INABILE', 'UN DADO PER SONDA/CAPSULA:']),
    'giove_1b': ((150, 584, 596, 630), ['CON 1-4 SI DANNEGGIA']),
    'giove_2': ((150, 446, 646, 582), ['UN DADO PER ASTRONAUTA:', 'CON 1-3 È INABILE', 'UN DADO PER SONDA/CAPSULA:']),
    'giove_2b': ((150, 584, 596, 630), ['CON 1 SI DANNEGGIA']),
    'io_0': ((256, 430, 420, 514), ['ATTIVITÀ', 'VULCANICA']),
    'io_1': ((180, 436, 568, 524), ['MINERALI PREZIOSI', 'CAMPIONE SULLA TERRA: $75']),
    'encelado_0': ((165, 470, 586, 606), ['GEYSER: UNA GALILEO', 'RACCOGLIE IL CAMPIONE', "DALL'ORBITA DI SATURNO"]),
    'encelado_0b': ((586, 568, 630, 606), ['']),
    'encelado_1': ((155, 475, 542, 564), ["OCEANO D'ACQUA LIQUIDA", 'SOTTO UNA CROSTA SOTTILE']),
    'encelado_2': ((240, 470, 508, 604), ['VITA ACQUATICA IN UN', 'VASTO OCEANO SOTTO', 'IL GHIACCIO SOTTILE']),
    'callisto_2': ((186, 490, 570, 576), ['MINERALI PREZIOSI', 'CAMPIONE SULLA TERRA: $25']),
}
N_CARTE = {'ganimede': 3, 'europa': 4, 'titano': 3, 'saturno': 3, 'nettuno': 1, 'urano': 1, 'giove': 3, 'io': 3, 'encelado': 3, 'callisto': 3}

def etichette(im, lista):
    for box, t, rot, al in lista:
        col = colore_testo(im, box)
        im = cancella(im, box, soglia=50, dil=3)
        col = contrasto(im, box, col)
        scrivi(im, box, t, 'grassetto', col, ruota=rot, allinea=al, ombra=(0, 0, 0, 150) if sum(col) > 450 else None, margine=0.04)
    return im

## riquadri di cancellazione più larghi della scritta inglese, dove il titolo originale sborda dal riquadro di scrittura
## (la scritta scura si toglie con la maschera dei pixel più scuri del fondo vicino, che rispetta il bordo del pianeta)
CANC_NOME = {'ganimede': (124, 282, 664, 366), 'encelado': (96, 280, 652, 358)}

def nome(im, box, righe, canc=None):
    col = colore_testo(im, box)
    if canc:
        im = maschera_alone(im, canc)
    else:
        im = cancella(im, box, soglia=55, dil=4)
    col = contrasto(im, box, col)
    scrivi(im, box, righe, 'grassetto', col, spazio=3, margine=0.07, ombra=(0, 0, 0, 140) if sum(col) > 450 else None)
    return im

def riquadro(im, box, righe, allinea='s'):
    f = fondo_moda(im, box)
    col = colore_testo(im, box, scuro=sum(f) / 3 > 128)
    im = cancella(im, box, soglia=50, dil=2, fondo=f)
    scrivi(im, box, righe, 'mono', col, allinea=allinea)
    return im

def luoghi():
    for l in NOMI:
        im = carica(f'luoghi/{l}.webp')
        im = etichette(im, ETICHETTE.get(l, []))
        im = nome(im, BOX_NOME[l], NOMI[l])
        salva(im, f'luoghi/{l}.webp', 600)
    for l, n in N_CARTE.items():
        s = ESP[l]
        for k in range(n):
            im = carica(f'luoghi/{l}_{k}.webp')
            im = etichette(im, s.get('testa', []))
            if 'nome' in s:
                im = nome(im, *s['nome'], canc=CANC_NOME.get(l))
            for suf in ('', 'b'):
                if f'{l}_{k}{suf}' in EFFETTI:
                    im = riquadro(im, *EFFETTI[f'{l}_{k}{suf}'])
            salva(im, f'luoghi/{l}_{k}.webp', 600)
        im = carica(f'luoghi/{l}_retro.webp')
        im = etichette(im, s.get('testa_r', []))
        if 'nome_r' in s:
            c = CANC_NOME.get(l)
            im = nome(im, *s['nome_r'], canc=(c[0] - (0 if l == 'ganimede' else 18), c[1] + 4, c[2] - 18, c[3] + 4) if c else None)
        if 'inesp' in s:
            im = riquadro(im, s['inesp'], 'INESPLORATO')
        salva(im, f'luoghi/{l}_retro.webp', 600)

MISSIONI = {
    'campione_ganimede': ('CAMPIONE DI GANIMEDE SULLA TERRA', ['CAMPIONE', 'DI GANIMEDE']),
    'lander_ganimede': ('SONDA O CAPSULA FUNZIONANTE SU GANIMEDE', ['LANDER', 'SU GANIMEDE']),
    'lander_callisto': ('SONDA O CAPSULA FUNZIONANTE SU CALLISTO', ['LANDER', 'SU CALLISTO']),
    'campione_europa': ('CAMPIONE DI EUROPA SULLA TERRA', ['CAMPIONE', 'DI EUROPA']),
    'esploratore_europa': ('SEPARA E SCARTA UN ESPLORATORE SU EUROPA', ['ESPLORATORE', 'DEI GHIACCI']),
    'galileo_europa': ('RILEVA EUROPA CON UNA SONDA GALILEO', ['RILEVAMENTO', 'AVANZATO']),
    'lander_europa': ('SONDA O CAPSULA FUNZIONANTE SU EUROPA', ['LANDER', 'SU EUROPA']),
    'esploratore_titano': ("SEPARA E SCARTA UN CARICO ESPLORATORE SU TITANO", ['ESPLORATORE', 'DELLE NUBI']),
    'lander_titano': ('SONDA O CAPSULA FUNZIONANTE SU TITANO', ['LANDER', 'SU TITANO']),
    'uomo_titano': ('UN UOMO SU TITANO E RITORNO', ['UOMO', 'SU TITANO']),
    'campione_titano': ('CAMPIONE DI TITANO SULLA TERRA', ['CAMPIONE', 'DI TITANO']),
    'galileo_titano': ('RILEVA TITANO CON UNA SONDA GALILEO', ['RILEVAMENTO', 'AVANZATO']),
    'uomo_sorvolo_giove': ('UN UOMO AL SORVOLO DI GIOVE E RITORNO', ['SORVOLO UMANO', 'DI GIOVE']),
    'stazione_giove': ('UN UOMO SU GIOVE, IN ORBITA O SU UNA LUNA A INIZIO ANNO', ['STAZIONE', 'GIOVIANA']),
    'orbiter_giove': ('SONDA O CAPSULA FUNZIONANTE IN ORBITA DI GIOVE', ['SONDA', 'IN ORBITA']),
    'esploratore_encelado': ('SEPARA E SCARTA UN ESPLORATORE SU ENCELADO', ['ESPLORATORE', 'DEI GHIACCI']),
    'lander_encelado': ('SONDA O CAPSULA FUNZIONANTE SU ENCELADO', ['LANDER', 'SU ENCELADO']),
    'campione_encelado': ('CAMPIONE DI ENCELADO SULLA TERRA', ['CAMPIONE', 'DI ENCELADO']),
    'galileo_encelado': ('RILEVA ENCELADO CON UNA SONDA GALILEO', ['RILEVAMENTO', 'AVANZATO']),
    'lander_io': ('SONDA O CAPSULA FUNZIONANTE SU IO', ['LANDER', 'SU IO']),
    'campione_io': ('CAMPIONE DI IO SULLA TERRA', ['CAMPIONE', 'DI IO']),
    'galileo_io': ('RILEVA IO CON UNA SONDA GALILEO', ['RILEVAMENTO', 'AVANZATO']),
    'orbiter_saturno': ('SONDA O CAPSULA FUNZIONANTE IN ORBITA DI SATURNO', ['SONDA', 'IN ORBITA']),
    'campione_saturno': ('CAMPIONE DEGLI ANELLI DI SATURNO SULLA TERRA', ['CAMPIONE', 'DEGLI ANELLI']),
    'uomo_sorvolo_saturno': ('UN UOMO AL SORVOLO DI SATURNO E RITORNO', ['SORVOLO UMANO', 'DI SATURNO']),
    'stazione_saturno': ('UN UOMO IN ORBITA O SU UNA LUNA DI SATURNO A INIZIO ANNO', ['STAZIONE', 'SATURNIANA']),
    'rivela_urano': ('RIVELA IL LUOGO URANO', ['ESPLORAZIONE', 'DI URANO']),
    'rivela_io': ('RIVELA IL LUOGO IO', ['ESPLORAZIONE', 'DI IO']),
    'grand_tour': ('RIVELA GIOVE, SATURNO, URANO E NETTUNO', ['GRAND', 'TOUR']),
    'rivela_titano': ('RIVELA IL LUOGO TITANO', ['ESPLORAZIONE', 'DI TITANO']),
    'rivela_nettuno': ('RIVELA IL LUOGO NETTUNO', ['ESPLORAZIONE', 'DI NETTUNO']),
    'rivela_saturno': ('RIVELA IL LUOGO SATURNO', ['ESPLORAZIONE', 'DI SATURNO']),
    'rivela_callisto': ('RIVELA IL LUOGO CALLISTO', ['ESPLORAZIONE', 'DI CALLISTO']),
    'rivela_encelado': ('RIVELA IL LUOGO ENCELADO', ['ESPLORAZIONE', 'DI ENCELADO']),
    'rivela_europa': ('RIVELA IL LUOGO EUROPA', ['ESPLORAZIONE', 'DI EUROPA']),
    'rivela_ganimede': ('RIVELA IL LUOGO GANIMEDE', ['ESPLORAZIONE', 'DI GANIMEDE']),
    'rivela_giove': ('RIVELA IL LUOGO GIOVE', ['ESPLORAZIONE', 'DI GIOVE']),
    'sistema_giove': ('RIVELA GIOVE E TUTTE LE SUE LUNE', ['SISTEMA', 'DI GIOVE']),
}
DIDA_SCURA = {'campione_europa', 'galileo_europa', 'galileo_titano', 'stazione_giove', 'orbiter_giove', 'campione_encelado', 'galileo_encelado',
              'lander_io', 'campione_io', 'galileo_io', 'orbiter_saturno', 'stazione_saturno', 'rivela_io', 'rivela_titano',
              'rivela_encelado', 'rivela_europa', 'rivela_ganimede'}
TIT_SCURO = {'campione_europa', 'lander_europa', 'esploratore_titano', 'stazione_giove', 'orbiter_giove', 'lander_encelado', 'campione_encelado',
             'lander_io', 'campione_io', 'galileo_io', 'orbiter_saturno', 'stazione_saturno', 'rivela_io', 'rivela_titano'}

def maschera_alone(im, box, dil=5):
    """titoli scuri con un alone chiaro attorno: si tolgono i pixel che si staccano dal fondo vicino in tutte e due le direzioni"""
    import numpy as np, cv2
    from PIL import Image
    x0, y0, x1, y1 = [int(v) for v in box]
    a = np.array(im)
    lum = a[y0:y1, x0:x1].astype(np.float32).mean(axis=2)
    fondo = cv2.medianBlur(lum.astype(np.uint8), 101).astype(np.float32)
    m = (np.abs(lum - fondo) > 24).astype(np.uint8) * 255
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((2, 2), np.uint8))
    m = cv2.dilate(m, np.ones((dil * 2 + 1, dil * 2 + 1), np.uint8))
    mask = np.zeros(a.shape[:2], np.uint8)
    mask[y0:y1, x0:x1] = m
    r = cv2.inpaint(cv2.cvtColor(a, cv2.COLOR_RGB2BGR), mask, 7, cv2.INPAINT_TELEA)
    return Image.fromarray(cv2.cvtColor(r, cv2.COLOR_BGR2RGB))

def maschera_scura(im, box, dil=4):
    import numpy as np, cv2
    from PIL import Image
    x0, y0, x1, y1 = [int(v) for v in box]
    a = np.array(im)
    reg = a[y0:y1, x0:x1].astype(np.int32)
    lum = reg.mean(axis=2)
    # scritte scure: più scure del fondo locale
    fondo = cv2.blur(lum.astype(np.float32), (41, 41))
    m = (lum < fondo - 28).astype(np.uint8) * 255
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((2, 2), np.uint8))
    m = cv2.dilate(m, np.ones((dil * 2 + 1, dil * 2 + 1), np.uint8))
    mask = np.zeros(a.shape[:2], np.uint8)
    mask[y0:y1, x0:x1] = m
    r = cv2.inpaint(cv2.cvtColor(a, cv2.COLOR_RGB2BGR), mask, 6, cv2.INPAINT_TELEA)
    return Image.fromarray(cv2.cvtColor(r, cv2.COLOR_BGR2RGB))

def missioni():
    for mid, (cap, tit) in MISSIONI.items():
        im = carica(f'missioni/{mid}.webp')
        chiaro = mid not in DIDA_SCURA
        cb = (16, 20, 380, 182)
        im = maschera_luce(im, cb, True, 150, 3) if chiaro else maschera_scura(im, cb, 3)
        im = sfuma(im, 0, 150, (0, 0, 0) if chiaro else (245, 238, 220), 0.35, verso_basso=False)
        righe = a_capo(cap, 26) if len(cap) > 28 else [cap]
        ccol = (238, 232, 218) if chiaro else (70, 64, 56)
        scrivi(im, (26, 28, 372, 100 if len(righe) < 3 else 116), righe, 'grassetto', ccol, spazio=1.5, dim=30 if len(righe) == 1 else None)
        tchiaro = mid not in TIT_SCURO
        x0 = 150
        im = maschera_luce(im, (x0, 576, 462, 718), True, 150, 4) if tchiaro else maschera_scura(im, (x0, 576, 462, 718), 4)
        im = sfuma(im, 520, 741, (0, 0, 0) if tchiaro else (245, 238, 220), 0.45, x0=x0)
        tcol = (240, 234, 220) if tchiaro else (52, 48, 44)
        scrivi(im, (x0 + 4, 588, 448, 708), tit, 'sottile', tcol, allinea='d', interlinea=0.75, ombra=(0, 0, 0, 160) if tchiaro else None)
        salva(im, f'missioni/{mid}.webp')

def componenti():
    salva(componente('esploratore', titolo='ESPLORATORE', tit_box=(100, 12, 364, 100), sotto='CARICO', sub_box=(140, 100, 330, 138),
                     req='RIC. RENDEZVOUS', req_box=(30, 186, 86, 520)), 'componenti/esploratore.webp')
    salva(componente('galileo', sotto='SONDA', sub_box=(150, 102, 320, 136), req='RIC. RILEVAMENTO', req_box=(30, 186, 86, 520)), 'componenti/galileo.webp')
    salva(componente('proton', sotto='RAZZO', sub_box=(150, 104, 320, 140), req='RIC. PROTON', req_box=(34, 240, 90, 480), req_col=(226, 222, 212),
                     basso='SCARTA:', basso_box=(190, 654, 360, 708)), 'componenti/proton.webp')
    for n in ['ride', 'schmitt', 'musgrave', 'chretien', 'merbold']:
        salva(componente('astronauta_' + n, basso=['COMPLETA LE', 'MISSIONI CON', 'CAMPIONE'], basso_box=(90, 576, 366, 712)), f'componenti/astronauta_{n}.webp')
        salva(danneggiato('astronauta_' + n, (50, 326, 410, 408), 'INABILE'), f'componenti/astronauta_{n}_d.webp')
    for n, t in [('callisto', 'CALLISTO'), ('ganimede', 'GANIMEDE'), ('europa', 'EUROPA'), ('encelado', 'ENCELADO'), ('titano', 'TITANO'), ('io', 'IO')]:
        tb = (92, 16, 374, 100) if n in ('ganimede', 'encelado', 'callisto') else (104, 18, 374, 100)
        salva(componente('campione_' + n, titolo=t, tit_box=tb, sotto='CAMPIONE', sub_box=(132, 100, 310, 140)), f'componenti/campione_{n}.webp')
    salva(componente('campione_saturno', titolo='SATURNO', tit_box=(126, 26, 316, 100), sotto='CAMPIONE', sub_box=(140, 102, 300, 138),
                     basso=['SI RACCOGLIE', 'SOLO IN ORBITA', 'DI SATURNO'], basso_box=(92, 576, 366, 712)), 'componenti/campione_saturno.webp')
    salva(danneggiato('esploratore', (88, 326, 368, 408), 'DANNEGGIATO', titolo='ESPLORATORE', tit_box=(100, 12, 364, 100), sotto='CARICO', sub_box=(140, 100, 330, 138)), 'componenti/esploratore_d.webp')
    salva(danneggiato('galileo', (88, 326, 368, 408), 'DANNEGGIATO', sotto='SONDA', sub_box=(150, 102, 320, 136)), 'componenti/galileo_d.webp')
    salva(danneggiato('proton', (88, 326, 368, 408), 'DANNEGGIATO', sotto='RAZZO', sub_box=(150, 104, 320, 140)), 'componenti/proton_d.webp')

def avanzamenti():
    dati = {
        'proton': ('RAZZI PROTON', 'SI ACCENDE UN PROTON', T.RIS_RAZZO, 'RIC. RAZZI SOYUZ', 614),
        'aerofrenata': ('AEROFRENATA', "IL VEICOLO AFFRONTA L'AEROFRENATA", (['AEROFRENATA', 'RIUSCITA'], ['DANNO A UN COMPONENTE,', "POI L'ATMOSFERA"], ['VEICOLO', 'DISTRUTTO']), 'RIC. RIENTRO', 676),
    }
    def scr(im, box, t, font='mono', soglia=40, dil=2, **kw):
        c = colore_testo(im, box)
        im = cancella(im, box, soglia=soglia, dil=dil)
        scrivi(im, box, t, font, c, **kw)
        return im
    for av, (tit, quando, ris, req, destra) in dati.items():
        im = carica(f'avanzamenti/{av}.webp')
        im = scr(im, (280, 34, 600 if av == 'aerofrenata' else 612, 90), tit, 'titolo', 45, 3, allinea='s')
        im = scr(im, (282, 90, 445, 107), 'AVANZAMENTO', 'sotto', 35, allinea='s', spazio=3)
        im = scr(im, (112, 112, 238, 138), 'SI PARTE CON')
        im = scr(im, (124, 184, 228, 210), 'ESITI')
        im = scr(im, (112, 256, 238, 282), 'SENZA ESITI:')
        im = scr(im, (108, 284, 242, 338), ['SUCCESSO', 'AUTOMATICO'])
        im = scr(im, (34, 112, 62, 310), req, ruota=90, allinea='c')
        im = scr(im, (282, 118, destra, 144), 'Si pesca un esito quando:', allinea='s', dim=24)
        im = scr(im, (282, 144, 700 if av == 'aerofrenata' else destra + 30, 174), quando, allinea='s', dim=28)
        for k, (y0, y1) in enumerate([(180, 248), (265, 332), (350, 416)]):
            et = [['SUCCESSO'], ['FALLIMENTO', 'MINORE'], ['FALLIMENTO', 'MAGGIORE']][k]
            box = (290, y0 + 4, 398, y1 - 4)
            im = cancella(im, box, soglia=40, dil=2)
            scrivi(im, box, et, 'mono', [(28, 70, 22), (120, 34, 12), (250, 222, 200)][k], allinea='d' if len(et) > 1 else 'c')
            im = scr(im, (412, y0 + 2, destra, y1 - 2), ris[k], allinea='s', dim=26)
        salva(im, f'avanzamenti/{av}.webp')

if __name__ == '__main__':
    T.ORIG = ARGV[1] if len(ARGV) > 1 else '/home/claude/carte/orig'
    T.OUT = ARGV[2] if len(ARGV) > 2 else '/home/claude/carte/it'
    cosa = ARGV[3:] or ['luoghi', 'missioni', 'componenti', 'avanzamenti']
    for c in cosa:
        globals()[c]()
    print('fatto')

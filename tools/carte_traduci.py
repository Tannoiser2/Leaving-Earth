#!/usr/bin/env python3
"""Mette i testi italiani sulle carte originali di Leaving Earth (grafica del modulo TTS).

Per ogni zona di testo: si cancella la scritta inglese (maschera dei pixel che si staccano dallo sfondo,
poi inpainting) e si scrive l'italiano con un carattere simile, nello stesso colore, adattato allo spazio.
Uso: python3 traduci.py <cartella originali> <cartella di uscita>
"""
import os, sys
import numpy as np
import cv2
from PIL import Image, ImageDraw, ImageFont

ORIG = sys.argv[1] if len(sys.argv) > 1 else '/home/claude/carte/orig'
OUT = sys.argv[2] if len(sys.argv) > 2 else '/home/claude/carte/it'
F = '/home/claude/font/'
FONT = {
    'titolo': F + 'BebasNeue-Regular.ttf',
    'gotico': F + 'LeagueGothic%5Bwdth%5D.ttf',
    'sotto': F + 'ArchivoNarrow-Regular.ttf',
    'mono': F + 'ShareTechMono-Regular.ttf',
    'oswald': F + 'Oswald-SemiBold.ttf',
    'sottile': F + 'Oswald-Light.ttf',
    'grassetto': F + 'ArchivoNarrow-Bold.ttf',
}

def carica(rel, scala=1):
    im = Image.open(os.path.join(ORIG, rel)).convert('RGB')
    if scala != 1:
        im = im.resize((im.width * scala, im.height * scala), Image.LANCZOS)
    return im

def salva(im, rel, larg=None):
    p = os.path.join(OUT, rel)
    os.makedirs(os.path.dirname(p), exist_ok=True)
    if larg and im.width != larg:
        im = im.resize((larg, round(im.height * larg / im.width)), Image.LANCZOS)
    im.save(p, 'WEBP', quality=90, method=4)

def cancella(im, box, soglia=48, dil=3, fondo=None):
    """cancella la scritta nel riquadro: pixel lontani dal colore di fondo → inpainting"""
    x0, y0, x1, y1 = [int(v) for v in box]
    a = np.array(im)
    reg = a[y0:y1, x0:x1].astype(np.int32)
    if fondo is None:
        # colore di fondo: mediana del bordo del riquadro
        bordo = np.concatenate([reg[0], reg[-1], reg[:, 0], reg[:, -1]])
        fondo = np.median(bordo, axis=0)
    d = np.sqrt(((reg - np.array(fondo)) ** 2).sum(axis=2))
    m = (d > soglia).astype(np.uint8) * 255
    if dil:
        m = cv2.dilate(m, np.ones((dil * 2 + 1, dil * 2 + 1), np.uint8))
    mask = np.zeros(a.shape[:2], np.uint8)
    mask[y0:y1, x0:x1] = m
    bgr = cv2.cvtColor(a, cv2.COLOR_RGB2BGR)
    r = cv2.inpaint(bgr, mask, 5, cv2.INPAINT_TELEA)
    return Image.fromarray(cv2.cvtColor(r, cv2.COLOR_BGR2RGB))

def cancella_colore(im, box, colore, tol=70, dil=3):
    """cancella i pixel vicini al colore della scritta (per le scritte sopra le illustrazioni)"""
    x0, y0, x1, y1 = [int(v) for v in box]
    a = np.array(im)
    reg = a[y0:y1, x0:x1].astype(np.int32)
    d = np.sqrt(((reg - np.array(colore)) ** 2).sum(axis=2))
    m = (d < tol).astype(np.uint8) * 255
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((2, 2), np.uint8))
    if dil:
        m = cv2.dilate(m, np.ones((dil * 2 + 1, dil * 2 + 1), np.uint8))
    mask = np.zeros(a.shape[:2], np.uint8)
    mask[y0:y1, x0:x1] = m
    bgr = cv2.cvtColor(a, cv2.COLOR_RGB2BGR)
    r = cv2.inpaint(bgr, mask, 4, cv2.INPAINT_TELEA)
    return Image.fromarray(cv2.cvtColor(r, cv2.COLOR_BGR2RGB))

def riempi(im, box, colore):
    d = ImageDraw.Draw(im)
    d.rectangle(box, fill=tuple(colore))
    return im

def colore_testo(im, box, scuro=None):
    """colore medio dei pixel della scritta (i più lontani dal fondo)"""
    x0, y0, x1, y1 = [int(v) for v in box]
    r2 = np.array(im)[y0:y1, x0:x1].astype(np.int32)
    reg = r2.reshape(-1, 3)
    lum = reg.mean(axis=1)
    if scuro is None:
        # il fondo (bordo del riquadro) è chiaro → la scritta è scura, e viceversa
        bordo = np.concatenate([r2[0], r2[-1], r2[:, 0], r2[:, -1]]).mean(axis=1)
        scuro = np.median(bordo) > 128
    sel = reg[lum <= np.percentile(lum, 3)] if scuro else reg[lum >= np.percentile(lum, 97)]
    return tuple(int(v) for v in sel.mean(axis=0))

def contrasto(im, box, col, minimo=95):
    """se la scritta si confonde col fondo (dopo la cancellazione) si passa a bianco crema o a quasi nero"""
    f = fondo_moda(im, box)
    lf = 0.3 * f[0] + 0.59 * f[1] + 0.11 * f[2]
    lc = 0.3 * col[0] + 0.59 * col[1] + 0.11 * col[2]
    if abs(lf - lc) >= minimo:
        return col
    return (245, 240, 225) if lf < 140 else (30, 26, 22)

def scrivi(im, box, righe, font='titolo', colore=(240, 230, 200), dim=None, allinea='c', spazio=0, ruota=0, interlinea=1.18, ombra=None, margine=0.0):
    """scrive le righe dentro il riquadro: il carattere più grande con cui l'inchiostro ci sta (larghezza e altezza)"""
    x0, y0, x1, y1 = box
    if margine:
        mx = (x1 - x0) * margine
        my = (y1 - y0) * margine
        x0, y0, x1, y1 = x0 + mx, y0 + my, x1 - mx, y1 - my
    if isinstance(righe, str):
        righe = righe.split('\n')
    w, h = x1 - x0, y1 - y0
    if ruota in (90, 270):
        w, h = h, w
    n = len(righe)
    dmax = dim or int(h * 1.6 / n)
    for dd in range(dmax, 6, -1):
        f = ImageFont.truetype(FONT[font], dd)
        cap = f.getbbox('HÈ')[3] - f.getbbox('H')[1]
        capH = f.getbbox('H')
        hcap = capH[3] - capH[1]
        larg = [larghezza(f, r, spazio) for r in righe]
        alt = hcap * n + (n - 1) * hcap * (interlinea + 0.25 - 1 + 0.35)
        if max(larg) <= w and alt <= h:
            break
    lay = Image.new('RGBA', (int(w), int(h)), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    capH = f.getbbox('H')
    hcap = capH[3] - capH[1]
    passo = hcap * (1 + 0.6 * interlinea)
    tot = hcap + passo * (n - 1)
    y = (h - tot) / 2 - capH[1]
    for r, lw in zip(righe, larg):
        x = {'c': (w - lw) / 2, 's': 0, 'd': w - lw}[allinea]
        if ombra:
            testo(d, x + 2, y + 2, r, f, ombra, spazio)
        testo(d, x, y, r, f, colore, spazio)
        y += passo
    if ruota:
        lay = lay.rotate(-ruota, expand=True)
    im.paste(lay, (int(x0), int(y0)), lay)
    return im

def larghezza(f, t, spazio):
    if not spazio:
        return f.getlength(t)
    return sum(f.getlength(c) for c in t) + spazio * (len(t) - 1)

def testo(d, x, y, t, f, colore, spazio):
    if not spazio:
        d.text((x, y), t, font=f, fill=colore)
        return
    for c in t:
        d.text((x, y), c, font=f, fill=colore)
        x += f.getlength(c) + spazio

# ======================================================================= componenti (scala 2: 464 x 744)
TIT = (138, 44, 336, 134)
SUB = (118, 132, 346, 170)
REQ = (26, 200, 84, 590)

def componente(nome, titolo=None, sotto=None, req=None, basso=None, req_box=REQ, basso_box=None, tit_box=TIT, sub_box=SUB, basso_font='mono', req_col=None, file=None):
    im = carica(file or f'componenti/{nome}.webp', 2)
    if titolo:
        col = colore_testo(im, tit_box, scuro=False) if not nome.startswith('campione_') else colore_testo(im, tit_box)
        im = cancella(im, tit_box, soglia=60)
        scrivi(im, tit_box, titolo, 'titolo', col)
    if sotto:
        col = colore_testo(im, sub_box)
        im = cancella(im, sub_box, soglia=30, dil=4)
        scrivi(im, (sub_box[0], sub_box[1] + 4, sub_box[2], sub_box[3] - 2), sotto, 'sotto', col, spazio=4)
    if req:
        col = req_col or colore_testo(im, req_box)
        im = cancella(im, req_box, soglia=40)
        scrivi(im, (req_box[0] + 8, req_box[1], req_box[2] - 6, req_box[3]), req, 'mono', col, ruota=90, allinea='s', dim=34)
    if basso:
        col = colore_testo(im, basso_box)
        im = cancella(im, basso_box, soglia=55)
        scrivi(im, basso_box, basso, basso_font, col)
    return im

def danneggiato(nome, pill, testo_it, **kw):
    im = componente(nome, file=f'componenti/{nome}_d.webp', **kw) if kw else carica(f'componenti/{nome}_d.webp', 2)
    x0, y0, x1, y1 = pill
    a = np.array(im)[y0:y1, x0:x1].reshape(-1, 3)
    bianco = tuple(int(v) for v in np.percentile(a, 90, axis=0))
    riempi(im, (x0, y0, x1, y1), bianco)
    scrivi(im, (x0 + 6, y0 + 2, x1 - 6, y1 - 2), testo_it, 'mono', (20, 20, 20))
    return im

def componenti():
    rk = dict(sotto='RAZZO', req_col=(226, 222, 212))
    salva(componente('juno', **rk, req='RIC. JUNO', basso='SCARTA:', basso_box=(198, 680, 392, 730)), 'componenti/juno.webp')
    salva(componente('atlas', **rk, req='RIC. ATLAS', basso='SCARTA:', basso_box=(180, 680, 380, 730)), 'componenti/atlas.webp')
    salva(componente('soyuz', **rk, req='RIC. SOYUZ', basso='SCARTA:', basso_box=(180, 680, 380, 730)), 'componenti/soyuz.webp')
    salva(componente('saturn', **rk, req='RIC. SATURN', basso='SCARTA:', basso_box=(180, 680, 380, 730)), 'componenti/saturn.webp')
    salva(componente('ionico', titolo='IONICO', sotto='PROPULSORE', req='RIC. PROPULSORI IONICI'), 'componenti/ionico.webp')
    salva(componente('sonda', titolo='SONDA', tit_box=(150, 44, 330, 128)), 'componenti/sonda.webp')
    for n in ('vostok', 'apollo'):
        im = componente(n, sotto='CAPSULA', req='RIC. RIENTRO', basso=['SE IL RIENTRO', 'NON RIESCE'], basso_box=(84, 646, 410, 732))
        col = colore_testo(im, (160, 600, 400, 646))
        im = cancella(im, (158, 600, 404, 646), soglia=55)
        scrivi(im, (160, 602, 400, 644), ': BRUCIA', 'mono', col, allinea='s')
        salva(im, f'componenti/{n}.webp')
    salva(componente('eagle', sotto='CAPSULA', req='RIC. ATTERRAGGIO', basso=': BRUCIA', basso_box=(165, 674, 372, 724)), 'componenti/eagle.webp')
    salva(componente('aldrin', sotto='CAPSULA', req='RIC. SUPPORTO VITALE', basso=': BRUCIA', basso_box=(165, 674, 372, 724)), 'componenti/aldrin.webp')
    salva(componente('rifornimenti', titolo='RIFORNIMENTI', tit_box=(110, 52, 372, 130), req='RIC. SUPPORTO VITALE', req_box=(26, 190, 84, 580)), 'componenti/rifornimenti.webp')
    salva(componente('rifornimenti5', titolo='RIFORNIMENTI', tit_box=(110, 52, 372, 130), req='RIC. SUPPORTO VITALE', req_box=(26, 190, 84, 580),
                     basso=['EQUIVALE A', 'CINQUE', 'RIFORNIMENTI 1X'], basso_box=(104, 596, 376, 732)), 'componenti/rifornimenti5.webp')
    for n, t in [('luna', 'LUNA'), ('marte', 'MARTE'), ('venere', 'VENERE'), ('cerere', 'CERERE'), ('phobos', 'PHOBOS'), ('mercurio', 'MERCURIO')]:
        salva(componente('campione_' + n, titolo=t, tit_box=(120, 48, 345, 132), sotto='CAMPIONE', sub_box=(140, 128, 340, 168)), f'componenti/campione_{n}.webp')
    abil = {
        'medico': ['CURA TUTTI GLI', 'ASTRONAUTI'],
        'pilota': ['ATTERRAGGIO +1', 'RENDEZVOUS +1'],
        'meccanico': ['SUPP. VITALE +1', 'RIFORNIM.: RIPARA'],
    }
    chi = {'yegorov': 'medico', 'aldrin': 'meccanico', 'armstrong': 'pilota', 'bykovsky': 'medico', 'collins': 'medico', 'feoktistov': 'meccanico',
           'gagarin': 'pilota', 'glenn': 'pilota', 'grissom': 'meccanico', 'komarov': 'meccanico', 'lovell': 'meccanico', 'shepard': 'pilota',
           'tereshkova': 'medico', 'titov': 'medico', 'walker': 'pilota'}
    for n, ab in chi.items():
        salva(componente('astronauta_' + n, basso=abil[ab], basso_box=(84, 636, 410, 730), basso_font='mono'), f'componenti/astronauta_{n}.webp')
        salva(danneggiato('astronauta_' + n, (64, 346, 422, 412), 'INABILE'), f'componenti/astronauta_{n}_d.webp')
    sott = {'juno': 'RAZZO', 'atlas': 'RAZZO', 'soyuz': 'RAZZO', 'saturn': 'RAZZO', 'vostok': 'CAPSULA', 'apollo': 'CAPSULA', 'eagle': 'CAPSULA', 'aldrin': 'CAPSULA'}
    for n in ['juno', 'atlas', 'soyuz', 'saturn', 'ionico', 'sonda', 'vostok', 'apollo', 'eagle', 'aldrin']:
        kw = {'sotto': sott[n]} if n in sott else ({'titolo': 'IONICO', 'sotto': 'PROPULSORE'} if n == 'ionico' else {'titolo': 'SONDA', 'tit_box': (150, 44, 330, 128)})
        if n in ('eagle', 'aldrin'):
            kw['basso'] = ': BRUCIA'
            kw['basso_box'] = (165, 674, 372, 724)
        if n in ('vostok', 'apollo'):
            kw['basso'] = ': BRUCIA'
            kw['basso_box'] = (165, 674, 372, 724)
        salva(danneggiato(n, (104, 348, 382, 418), 'DANNEGGIATO', **kw), f'componenti/{n}_d.webp')

def esiti():
    for n, sopra, grande in [('minore', 'FALLIMENTO', 'MINORE'), ('maggiore', 'FALLIMENTO', 'MAGGIORE')]:
        im = carica(f'esiti/{n}.webp', 2)
        c1 = colore_testo(im, (140, 70, 335, 122), scuro=False)
        c1 = colore_testo(im, (140, 70, 335, 122), scuro=True) if sum(c1) > 600 else c1
        c2 = colore_testo(im, (112, 122, 368, 214), scuro=True)
        im = cancella(im, (100, 64, 380, 216), soglia=60)
        scrivi(im, (110, 66, 370, 116), sopra, 'titolo', c1)
        scrivi(im, (96, 118, 384, 214), grande, 'titolo', c2)
        cb = colore_testo(im, (90, 586, 392, 680), scuro=True)
        im = cancella(im, (86, 582, 396, 684), soglia=60)
        scrivi(im, (90, 586, 392, 680), ['$5: TOGLILO', 'DOPO GLI EFFETTI'], 'mono', cb)
        salva(im, f'esiti/{n}.webp')
    im = carica('esiti/successo.webp', 2)
    c2 = colore_testo(im, (80, 70, 390, 210), scuro=True)
    im = cancella(im, (70, 60, 400, 220), soglia=60)
    scrivi(im, (76, 76, 396, 200), 'SUCCESSO', 'titolo', c2)
    cb = colore_testo(im, (90, 586, 392, 680), scuro=True)
    im = cancella(im, (86, 582, 396, 684), soglia=60)
    scrivi(im, (90, 586, 392, 680), ['$10: TOGLILO', 'DOPO GLI EFFETTI'], 'mono', cb)
    salva(im, 'esiti/successo.webp')

# ======================================================================= missioni (480 x 741)
MISSIONI = {
    'sounding': ('SONDA O CAPSULA FUNZIONANTE NELLO SPAZIO', ['RAZZO', 'SONDA']),
    'satellite': ('SONDA O CAPSULA FUNZIONANTE IN ORBITA TERRESTRE', ['SATELLITE', 'ARTIFICIALE']),
    'uomo_spazio': ('UN UOMO NELLO SPAZIO E RITORNO', ['UOMO NELLO', 'SPAZIO']),
    'uomo_orbita': ('UN UOMO IN ORBITA TERRESTRE E RITORNO', ['UOMO', 'IN ORBITA']),
    'rivela_luna': ('RIVELA IL LUOGO LUNA', ['ESPLORAZIONE', 'LUNARE']),
    'rivela_marte': ('RIVELA IL LUOGO MARTE', ['ESPLORAZIONE', 'DI MARTE']),
    'rivela_venere': ('RIVELA IL LUOGO VENERE', ['ESPLORAZIONE', 'DI VENERE']),
    'rivela_mercurio': ('RIVELA IL LUOGO MERCURIO', ['ESPLORAZIONE', 'DI MERCURIO']),
    'lander_luna': ('SONDA O CAPSULA FUNZIONANTE SULLA LUNA', ['LANDER', 'LUNARE']),
    'stazione': ('UN UOMO NELLO SPAZIO A INIZIO ANNO', ['STAZIONE', 'SPAZIALE']),
    'lander_marte': ('SONDA O CAPSULA FUNZIONANTE SU MARTE', ['LANDER', 'MARZIANO']),
    'lander_cerere': ('SONDA O CAPSULA FUNZIONANTE SU CERERE', ['LANDER', 'SU CERERE']),
    'campione_luna': ('CAMPIONE DELLA LUNA SULLA TERRA', ['CAMPIONE', 'LUNARE']),
    'lander_venere': ('SONDA O CAPSULA FUNZIONANTE SU VENERE', ['LANDER', 'VENUSIANO']),
    'uomo_luna': ('UN UOMO SULLA LUNA E RITORNO', ['UOMO', 'SULLA LUNA']),
    'campione_phobos': ('CAMPIONE DI PHOBOS SULLA TERRA', ['CAMPIONE', 'DI PHOBOS']),
    'lander_mercurio': ('SONDA O CAPSULA FUNZIONANTE SU MERCURIO', ['LANDER', 'SU MERCURIO']),
    'campione_cerere': ('CAMPIONE DI CERERE SULLA TERRA', ['CAMPIONE', 'DI CERERE']),
    'stazione_luna': ('UN UOMO SULLA LUNA A INIZIO ANNO', ['STAZIONE', 'LUNARE']),
    'campione_marte': ('CAMPIONE DI MARTE SULLA TERRA', ['CAMPIONE', 'MARZIANO']),
    'campione_mercurio': ('CAMPIONE DI MERCURIO SULLA TERRA', ['CAMPIONE', 'DI MERCURIO']),
    'stazione_marte': ('UN UOMO SU MARTE A INIZIO ANNO', ['STAZIONE', 'MARZIANA']),
    'uomo_marte': ('UN UOMO SU MARTE E RITORNO', ['UOMO', 'SU MARTE']),
    'campione_venere': ('CAMPIONE DI VENERE SULLA TERRA', ['CAMPIONE', 'VENUSIANO']),
    'stazione_venere': ('UN UOMO SU VENERE A INIZIO ANNO', ['STAZIONE', 'VENUSIANA']),
    'uomo_venere': ('UN UOMO SU VENERE E RITORNO', ['UOMO', 'SU VENERE']),
    'vita': ('CAMPIONE DI VITA EXTRATERRESTRE PORTATO SULLA TERRA', ['VITA', 'EXTRATERRESTRE']),
}

def a_capo(t, n):
    """divide una frase in righe di circa n caratteri"""
    parole, righe, cur = t.split(), [], ''
    for p in parole:
        if cur and len(cur) + 1 + len(p) > n:
            righe.append(cur)
            cur = p
        else:
            cur = (cur + ' ' + p).strip()
    righe.append(cur)
    return righe

def maschera_luce(im, box, chiaro=True, soglia=150, dil=4):
    """inpainting dei pixel chiari (o scuri) poco saturi: le scritte bianche sopra le illustrazioni"""
    x0, y0, x1, y1 = [int(v) for v in box]
    a = np.array(im)
    reg = a[y0:y1, x0:x1].astype(np.int32)
    lum = reg.mean(axis=2)
    sat = reg.max(axis=2) - reg.min(axis=2)
    m = ((lum > soglia) & (sat < 70)) if chiaro else ((lum < soglia) & (sat < 60))
    m = m.astype(np.uint8) * 255
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((2, 2), np.uint8))
    m = cv2.dilate(m, np.ones((dil * 2 + 1, dil * 2 + 1), np.uint8))
    mask = np.zeros(a.shape[:2], np.uint8)
    mask[y0:y1, x0:x1] = m
    r = cv2.inpaint(cv2.cvtColor(a, cv2.COLOR_RGB2BGR), mask, 6, cv2.INPAINT_TELEA)
    return Image.fromarray(cv2.cvtColor(r, cv2.COLOR_BGR2RGB))

def sfuma(im, y0, y1, colore, alfa_max, verso_basso=True, x0=0):
    """velo sfumato orizzontale (per rendere leggibile il testo sopra l'illustrazione); da x0 in poi, con bordo morbido"""
    a = np.array(im).astype(np.float32)
    w = a.shape[1]
    lato = np.clip((np.arange(w) - x0) / 40.0, 0, 1) if x0 > 0 else np.ones(w)
    for y in range(y0, y1):
        t = (y - y0) / max(1, y1 - y0)
        al = alfa_max * (t if verso_basso else 1 - t) * lato
        a[y] = a[y] * (1 - al[:, None]) + np.array(colore) * al[:, None]
    return Image.fromarray(a.clip(0, 255).astype(np.uint8))

def missioni():
    for mid, (cap, tit) in MISSIONI.items():
        im = carica(f'missioni/{mid}.webp')
        chiaro = mid != 'vita'
        merc = 'mercurio' in mid
        # didascalia in alto
        cb = (16, 20, 396 if merc else 464, 128)
        im = maschera_luce(im, cb, chiaro, 150 if chiaro else 110, 3)
        im = sfuma(im, 0, 110, (0, 0, 0) if chiaro else (245, 238, 220), 0.35, verso_basso=False)
        righe = a_capo(cap, 30) if len(cap) > 34 else [cap]
        ccol = (238, 232, 218) if chiaro else (70, 64, 56)
        scrivi(im, (26, 28, 386 if merc else 454, 96), righe, 'grassetto', ccol, spazio=1.5, dim=30 if len(righe) == 1 else None)
        # titolo in basso a destra (il numero dei punti resta)
        x0 = 142 if mid == 'vita' else 146
        im = maschera_luce(im, (128 if mid == 'vita' else x0, 576, 462, 718), chiaro, 150 if chiaro else 110, 4)
        im = sfuma(im, 520, 741, (0, 0, 0) if chiaro else (245, 238, 220), 0.45, x0=x0)
        tcol = (240, 234, 220) if chiaro else (52, 48, 44)
        scrivi(im, (x0 + 4, 588, 448, 708), tit, 'sottile', tcol, allinea='d', interlinea=0.75, ombra=(0, 0, 0, 160) if chiaro else None)
        salva(im, f'missioni/{mid}.webp')

# ======================================================================= avanzamenti (720 x 465)
RIS_RAZZO = (['RAZZO SCARTATO,', 'DÀ LA SPINTA'], ['RAZZO DANNEGGIATO,', 'NON DÀ SPINTA'], ['ESPLOSIONE:', 'VEICOLO', 'DISTRUTTO'])
AVANZ = {
    'juno': ('RAZZI JUNO', 'SI ACCENDE UN JUNO', RIS_RAZZO),
    'atlas': ('RAZZI ATLAS', 'SI ACCENDE UN ATLAS', RIS_RAZZO),
    'soyuz': ('RAZZI SOYUZ', 'SI ACCENDE UN SOYUZ', RIS_RAZZO),
    'saturn': ('RAZZI SATURN', 'SI ACCENDE UN SATURN', RIS_RAZZO),
    'ionico': ('PROPULSORI IONICI', 'SI ACCENDE UN PROPULSORE', (['IL PROPULSORE', 'DÀ LA SPINTA'], ['PROPULSORE DANNEGGIATO,', 'NON DÀ SPINTA'], ['PROPULSORE DANNEGGIATO,', 'NON DÀ SPINTA'])),
    'rendezvous': ('RENDEZVOUS', 'AGGANCIO O SEPARAZIONE', (['AGGANCIO O', 'SEPARAZIONE RIUSCITI'], ['FALLISCONO, DANNO A UN', 'COMPONENTE A SCELTA'], ['FALLISCONO, DANNO A UN', 'COMPONENTE A SCELTA'])),
    'rientro': ('RIENTRO', "LO SCUDO AFFRONTA L'ATMOSFERA", (['RIENTRO NELL\'ATMOSFERA', 'RIUSCITO'], ['CAPSULA DANNEGGIATA,', 'OCCUPANTI SALVI'], ['CAPSULA DISTRUTTA', 'CON GLI OCCUPANTI'])),
    'atterraggio': ('ATTERRAGGIO', "IL VEICOLO AFFRONTA L'ATTERRAGGIO", (['ATTERRAGGIO', 'RIUSCITO'], ['ATTERRAGGIO DURO: DANNO', 'A UN COMPONENTE A SCELTA'], ['SCHIANTO AL SUOLO:', 'VEICOLO DISTRUTTO'])),
    'supporto': ('SUPPORTO VITALE', "UNA CAPSULA FINISCE L'ANNO NELLO SPAZIO", (['GLI OCCUPANTI', 'SOPRAVVIVONO'], ['GLI OCCUPANTI', 'MUOIONO'], ['GLI OCCUPANTI', 'MUOIONO'])),
    'rilevamento': ('RILEVAMENTO', 'SI RILEVA UN LUOGO', (["GUARDI L'ALTRO LATO", 'DELLA CARTA LUOGO'], ['IL RILEVAMENTO', 'FALLISCE'], ['IL RILEVAMENTO', 'FALLISCE'])),
}

def avanzamenti():
    for av, (tit, quando, ris) in AVANZ.items():
        im = carica(f'avanzamenti/{av}.webp')
        destra = 606 if av in ('juno', 'atlas', 'soyuz', 'saturn') else 694
        # titolo e "advancement"
        tb = (280, 26, 590 if destra > 610 else 590, 92)
        tcol = colore_testo(im, tb)
        im = cancella(im, tb, soglia=45, dil=3)
        scrivi(im, (tb[0], tb[1] + 6, tb[2], tb[3] - 4), tit, 'titolo', tcol, allinea='s')
        sb = (284, 90, 470, 108)
        scol = colore_testo(im, sb)
        im = cancella(im, sb, soglia=35, dil=2)
        scrivi(im, sb, 'AVANZAMENTO', 'sotto', scol, allinea='s', spazio=3)
        # riquadro di sinistra
        n1 = 1 if av == 'rilevamento' else 3
        for box, t in [((84, 114, 222, 142), 'SI PARTE CON'), ((92, 192, 212, 216), 'ESITO' if n1 == 1 else 'ESITI'), ((88, 266, 216, 292), 'SENZA ESITI:')]:
            c = colore_testo(im, box)
            im = cancella(im, box, soglia=35, dil=2)
            scrivi(im, box, t, 'mono', c)
        box = (84, 290, 222, 344)
        c = colore_testo(im, box)
        im = cancella(im, box, soglia=40, dil=2)
        scrivi(im, box, ['SUCCESSO', 'AUTOMATICO'], 'mono', c)
        # quando
        box = (284, 118, destra - 4, 144)
        c = colore_testo(im, box)
        im = cancella(im, box, soglia=40, dil=2)
        scrivi(im, box, 'Si pesca un esito quando:', 'mono', c, allinea='s', dim=24)
        box = (284, 142, destra + 20 if destra < 610 else 700, 174)
        c = colore_testo(im, box)
        im = cancella(im, box, soglia=40, dil=2)
        scrivi(im, box, quando, 'mono', c, allinea='s', dim=28)
        # etichette colorate e risultati
        for k, (yb, et) in enumerate([((182, 248), ['SUCCESSO']), ((268, 336), ['FALLIMENTO', 'MINORE']), ((356, 424), ['FALLIMENTO', 'MAGGIORE'])]):
            y0, y1 = yb
            box = (294, y0 + 4, 404, y1 - 4)
            c = colore_testo(im, box)
            im = cancella(im, box, soglia=40, dil=2)
            scrivi(im, box, et, 'mono', c, allinea='d' if len(et) > 1 else 'c')
            box = (418, y0 + 2, destra, y1 - 2)
            c = colore_testo(im, box)
            im = cancella(im, box, soglia=40, dil=2)
            scrivi(im, box, ris[k], 'mono', c, allinea='s', dim=26)
        salva(im, f'avanzamenti/{av}.webp')

# ======================================================================= luoghi (720 x 720)
NOMI = {
    'orbita_terrestre': ['ORBITA', 'TERRESTRE'], 'terra': ['TERRA'], 'sorvolo_lunare': ['SORVOLO', 'LUNARE'], 'orbita_lunare': ['ORBITA', 'LUNARE'],
    'sorvolo_marte': ['SORVOLO', 'DI MARTE'], 'orbita_marte': ['ORBITA', 'DI MARTE'], 'sorvolo_venere': ['SORVOLO', 'DI VENERE'],
    'orbita_venere': ['ORBITA', 'DI VENERE'], 'interno': ['TRASFERIMENTO', 'PIANETI', 'INTERNI'], 'sorvolo_mercurio': ['SORVOLO', 'DI MERCURIO'],
    'orbita_mercurio': ['ORBITA', 'DI MERCURIO'], 'cerere': ['CERERE'], 'marte': ['MARTE'], 'mercurio': ['MERCURIO'], 'luna': ['LUNA'],
    'radiazione': ['RADIAZIONE', 'SOLARE'], 'suborbitale': ['VOLO', 'SUBORBITALE'], 'venere': ['VENERE'],
}
# riquadro del nome al centro
BOX_NOME = {
    'orbita_terrestre': (232, 288, 474, 424), 'terra': (236, 292, 474, 352), 'sorvolo_lunare': (236, 292, 480, 428), 'orbita_lunare': (232, 284, 474, 418),
    'sorvolo_marte': (236, 292, 480, 428), 'orbita_marte': (246, 292, 464, 428), 'sorvolo_venere': (236, 292, 480, 428), 'orbita_venere': (240, 288, 478, 424),
    'interno': (214, 270, 500, 440), 'sorvolo_mercurio': (186, 292, 528, 428), 'orbita_mercurio': (182, 292, 528, 428), 'cerere': (236, 298, 484, 358),
    'marte': (256, 302, 464, 362), 'mercurio': (192, 286, 534, 348), 'luna': (250, 298, 470, 358), 'radiazione': (126, 232, 550, 372),
    'suborbitale': (132, 262, 566, 398), 'venere': (236, 308, 474, 364),
}
# etichette delle manovre: riquadro, testo, rotazione (90 = si legge dall'alto in basso, 270 = dal basso in alto), allineamento
ETICHETTE = {
    'orbita_terrestre': [((388, 70, 502, 114), 'INTERNO', 0, 's'), ((388, 133, 512, 177), 'ESTERNO', 0, 's'),
                         ((58, 118, 104, 338), 'ORBITA MARTE', 270, 'c'), ((126, 118, 172, 338), 'SORVOLO MARTE', 270, 'c'),
                         ((558, 234, 646, 366), ['ORBITA', 'LUNARE'], 90, 's'), ((558, 476, 646, 602), ['SORVOLO', 'LUNARE'], 90, 's'),
                         ((202, 610, 320, 654), 'TERRA', 0, 's')],
    'terra': [((388, 68, 610, 114), 'SUBORBITALE', 0, 's'), ((388, 132, 646, 178), 'ORBITA TERRESTRE', 0, 's')],
    'sorvolo_lunare': [((558, 116, 648, 248), ['ORBITA', 'TERRESTRE'], 90, 's'), ((558, 383, 648, 507), ['ORBITA', 'LUNARE'], 90, 's'),
                       ((118, 603, 220, 647), 'PERSO', 0, 's'), ((470, 603, 594, 647), 'LUNA', 0, 'd')],
    'orbita_lunare': [((388, 68, 624, 114), 'ORBITA TERRESTRE', 0, 's'), ((382, 603, 488, 650), 'LUNA', 0, 's')],
    'sorvolo_marte': [((558, 388, 648, 498), ['ORBITA', 'MARTE'], 90, 's'), ((66, 496, 108, 588), 'PERSO', 270, 'c'),
                      ((484, 603, 594, 647), 'MARTE', 0, 'd')],
    'orbita_marte': [((120, 70, 244, 110), 'ESTERNO', 0, 's'), ((388, 70, 502, 110), 'INTERNO', 0, 's'),
                     ((602, 126, 648, 354), 'ORBITA TERRESTRE', 90, 's'), ((386, 603, 492, 650), 'MARTE', 0, 's')],
    'sorvolo_venere': [((558, 202, 648, 322), ['ORBITA', 'VENERE'], 90, 's'), ((602, 472, 648, 592), 'VENERE', 90, 's'),
                       ((228, 603, 328, 647), 'PERSO', 0, 'd')],
    'orbita_venere': [((122, 70, 234, 112), 'INTERNO', 0, 's'), ((450, 70, 590, 112), 'ESTERNO', 0, 'd'), ((392, 603, 514, 647), 'VENERE', 0, 's')],
    'interno': [((190, 70, 322, 110), 'CERERE', 0, 'd'), ((558, 118, 648, 248), ['ORBITA', 'VENERE'], 90, 's'),
                ((66, 212, 160, 324), ['ORBITA', 'MARTE'], 270, 's'), ((558, 382, 648, 508), ['SORVOLO', 'VENERE'], 90, 's'),
                ((222, 538, 332, 580), 'PERSO', 0, 'd'), ((412, 552, 602, 650), ['SORVOLO', 'MERCURIO'], 0, 'd'),
                ((96, 603, 326, 647), 'ORBITA TERRESTRE', 0, 's')],
    'sorvolo_mercurio': [((558, 392, 648, 562), ['ORBITA', 'MERCURIO'], 90, 's'), ((66, 496, 108, 588), 'PERSO', 270, 'c'),
                         ((418, 603, 594, 647), 'MERCURIO', 0, 'd')],
    'orbita_mercurio': [((388, 70, 500, 110), 'INTERNO', 0, 's'), ((388, 603, 560, 647), 'MERCURIO', 0, 's')],
    'cerere': [((392, 70, 512, 110), 'ESTERNO', 0, 's'), ((394, 616, 508, 657), 'INTERNO', 0, 's')],
    'marte': [((392, 78, 616, 120), 'ORBITA MARTE', 0, 's')],
    'mercurio': [((396, 58, 578, 158), ['ORBITA', 'MERCURIO'], 0, 's')],
    'luna': [((80, 76, 326, 126), 'ORBITA LUNARE', 0, 'd')],
    'phobos': [((602, 126, 648, 350), 'ORBITA MARTE', 90, 's')],
    'suborbitale': [((382, 78, 624, 120), 'ORBITA TERRESTRE', 0, 's'), ((386, 623, 512, 667), 'TERRA', 0, 's')],
    'venere': [((386, 78, 624, 120), 'ORBITA VENERE', 0, 's')],
}
# testi dei riquadri con gli effetti (lato esplorato)
EFFETTI = {
    'terra': ((88, 518, 612, 638), ['NIENTE AGGANCIO/SEPARAZIONE,', 'RIPARAZIONI GRATIS A FINE ANNO,', 'NON SI CONSUMANO RIFORNIMENTI']),
    'cerere_0': ((198, 486, 594, 574), ['MINERALI PREZIOSI', 'CAMPIONE SULLA TERRA: $50']),
    'cerere_1': ((204, 486, 578, 576), ['ABBONDANTE GHIACCIO', "D'ACQUA, RIFORNIMENTI"]),
    'luna_1': ((198, 486, 562, 578), ['MINERALI PREZIOSI', 'CAMPIONE SULLA TERRA: $25']),
    'luna_2': ((210, 486, 572, 580), ['MICROBI ABITANO', 'LA REGOLITE LUNARE']),
    'luna_3': ((168, 492, 618, 586), ['VEICOLO DISTRUTTO DA', 'VASTI OCEANI DI POLVERE']),
    'marte_0': ((210, 484, 574, 618), ['CRESCITE STAGIONALI', 'DI VITA VEGETALE,', 'RIFORNIMENTI']),
    'marte_1': ((188, 484, 582, 582), ['MINERALI PREZIOSI', 'CAMPIONE SULLA TERRA: $50']),
    'mercurio_0': ((202, 484, 592, 568), ['MINERALI PREZIOSI', 'CAMPIONE SULLA TERRA: $50']),
    'phobos_0': ((124, 486, 674, 658), ['PHOBOS È CAVO E METALLICO.', 'CAMPIONE SULLA TERRA:', 'AVANZAMENTO SENZA ESITI', 'O TOGLI GLI ESITI DA UNO']),
    'radiazione_0': ((168, 500, 606, 642), ['RADIAZIONE DI LIVELLO 2', 'UN DADO PER ASTRONAUTA:', 'CON 2 × ANNI O MENO, INABILE']),
    'radiazione_1': ((180, 504, 608, 632), ['RADIAZIONE DI LIVELLO 1', 'UN DADO PER ASTRONAUTA:', 'CON ANNI O MENO, INABILE']),
    'radiazione_2': ((250, 504, 532, 582), ['NESSUNA RADIAZIONE', 'SIGNIFICATIVA']),
    'suborbitale_1': ((174, 510, 620, 590), ['UN DADO PER ASTRONAUTA', 'CON 1-3: INABILE']),
    'suborbitale_2': ((174, 510, 620, 590), ['UN DADO PER ASTRONAUTA', 'CON 1: INABILE']),
    'venere_0': ((172, 486, 606, 578), ['OCEANI DI ACQUA LIQUIDA,', 'RIFORNIMENTI DISPONIBILI']),
    'venere_1': ((199, 486, 606, 578), ['VASTE PALUDI PIENE DI', 'VITA, RIFORNIMENTI']),
    'venere_2': ((146, 486, 606, 578), ['VEICOLO DISTRUTTO DA', 'CALORE E PRESSIONE']),
    'venere_3': ((146, 486, 606, 578), ['VEICOLO DISTRUTTO DA', 'CALORE E PRESSIONE']),
}
SUBORB_ALTO = ((140, 160, 578, 242), ['NIENTE AGGANCIO/SEPARAZIONE,', 'NIENTE RIPARAZIONI'])
INESPLORATO = {'cerere': (286, 504, 492, 548), 'marte': (284, 490, 490, 534), 'mercurio': (288, 494, 490, 536), 'luna': (288, 488, 492, 530),
               'phobos': (290, 498, 494, 540), 'radiazione': (284, 498, 486, 542), 'suborbitale': (282, 516, 488, 560), 'venere': (288, 490, 494, 534)}

def fondo_moda(im, box):
    x0, y0, x1, y1 = [int(v) for v in box]
    reg = np.array(im)[y0:y1, x0:x1].reshape(-1, 3)
    q = (reg // 16).astype(np.int32)
    chiavi = q[:, 0] * 256 + q[:, 1] * 16 + q[:, 2]
    k = np.bincount(chiavi).argmax()
    sel = reg[chiavi == k]
    return tuple(int(v) for v in sel.mean(axis=0))

DY_RETRO = {'luna': -13, 'venere': -14, 'marte': -10, 'suborbitale': -16, 'mercurio': 4, 'cerere': -4}

def _sposta(box, dy):
    return (box[0], box[1] + dy, box[2], box[3] + dy)

def cancella_alone(im, box, dil=4, soglia=24):
    """toglie le scritte che si staccano dal fondo vicino, chiare o scure (anche bianco su luna grigia, dove la soglia fissa fallisce)"""
    import numpy as np, cv2
    x0, y0, x1, y1 = [int(v) for v in box]
    a = np.array(im)
    lum = a[y0:y1, x0:x1].astype(np.float32).mean(axis=2)
    k = max(31, min(101, (min(x1 - x0, y1 - y0) // 2) * 2 + 61)) | 1
    fondo = cv2.medianBlur(lum.astype(np.uint8), min(k, 101)).astype(np.float32)
    m = (np.abs(lum - fondo) > soglia).astype(np.uint8) * 255
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((2, 2), np.uint8))
    m = cv2.dilate(m, np.ones((dil * 2 + 1, dil * 2 + 1), np.uint8))
    mask = np.zeros(a.shape[:2], np.uint8)
    mask[y0:y1, x0:x1] = m
    r = cv2.inpaint(cv2.cvtColor(a, cv2.COLOR_RGB2BGR), mask, 7, cv2.INPAINT_TELEA)
    return Image.fromarray(cv2.cvtColor(r, cv2.COLOR_BGR2RGB))

def _allarga(box, d):
    x0, y0, x1, y1 = box
    return (max(0, x0 - d), max(0, y0 - d), min(719, x1 + d), min(719, y1 + d))

def luogo_it(src_rel, base, effetto=None, retro=False):
    im = carica(src_rel)
    dy = DY_RETRO.get(base, 0) if retro else 0
    if base in ETICHETTE:
        for box, t, rot, al in ETICHETTE[base]:
            box = _sposta(box, dy)
            col = colore_testo(im, box)
            im = cancella(im, box, soglia=50, dil=3)
            im = cancella_alone(im, _allarga(box, 5), dil=3)
            col = contrasto(im, box, col)
            scrivi(im, box, t, 'grassetto', col, ruota=rot, allinea=al, ombra=(0, 0, 0, 150) if sum(col) > 450 else None, margine=0.04)
    if base in BOX_NOME and base != 'phobos':
        box = _sposta(BOX_NOME[base], dy)
        col = colore_testo(im, box)
        im = cancella(im, box, soglia=55, dil=4)
        im = cancella_alone(im, _allarga(box, 9), dil=4)
        col = contrasto(im, box, col)
        scrivi(im, box, NOMI[base], 'grassetto', col, spazio=3, margine=0.06, ombra=(0, 0, 0, 140) if sum(col) > 450 else None)
    if base == 'suborbitale':
        box, t = SUBORB_ALTO
        box = _sposta(box, dy)
        f = fondo_moda(im, box)
        col = colore_testo(im, box, scuro=True)
        im = cancella(im, box, soglia=50, dil=2, fondo=f)
        scrivi(im, box, t, 'mono', col)
    if effetto:
        box, t = effetto
        f = fondo_moda(im, box)
        lum = sum(f) / 3
        col = colore_testo(im, box, scuro=lum > 128)
        im = cancella(im, box, soglia=50, dil=2, fondo=f)
        # le scritte inglesi sbordavano un po' dal riquadro (soprattutto a destra)
        im = cancella_alone(im, (box[0], box[1] - 2, box[2] + (32 if box[2] < 612 else 8), box[3] + 2), dil=2, soglia=30)
        scrivi(im, box, t, 'mono', col, allinea='s', margine=0.02)
    if retro and base in INESPLORATO:
        box = INESPLORATO[base]
        f = fondo_moda(im, box)
        col = colore_testo(im, box, scuro=sum(f) / 3 > 128)
        im = cancella(im, box, soglia=50, dil=2, fondo=f)
        scrivi(im, box, 'INESPLORATO', 'mono', col, allinea='s')
    return im

def luoghi():
    for l in ['orbita_terrestre', 'terra', 'sorvolo_lunare', 'orbita_lunare', 'sorvolo_marte', 'orbita_marte', 'sorvolo_venere', 'orbita_venere',
              'interno', 'sorvolo_mercurio', 'orbita_mercurio']:
        salva(luogo_it(f'luoghi/{l}.webp', l, EFFETTI.get(l)), f'luoghi/{l}.webp', 600)
    n = {'cerere': 3, 'marte': 3, 'mercurio': 2, 'luna': 4, 'phobos': 3, 'radiazione': 3, 'suborbitale': 4, 'venere': 4}
    for l, k in n.items():
        for i in range(k):
            salva(luogo_it(f'luoghi/{l}_{i}.webp', l, EFFETTI.get(f'{l}_{i}')), f'luoghi/{l}_{i}.webp', 600)
        salva(luogo_it(f'luoghi/{l}_retro.webp', l, None, True), f'luoghi/{l}_retro.webp', 600)

if __name__ == '__main__':
    cosa = sys.argv[3:] or ['componenti', 'esiti']
    for c in cosa:
        globals()[c]()
    print('fatto')

#!/usr/bin/env python3
"""Carte avanzamento (gioco base e Outer Planets) in italiano, rifatte con zone ripulite a tinta unita.

Invece di cancellare le scritte inglesi e ricucire il fondo (che lasciava pezzetti e sbavature), ogni zona di testo
si ricopre col suo colore pieno (fascia del titolo, fondo della carta, riquadri colorati e bianchi degli esiti),
poi si scrive l'italiano centrato e con un margine, con la stessa misura nei tre riquadri degli esiti.
Uso: python3 carte_avanzamenti.py <originali> <uscita>
"""
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
sys.argv, ARGV = sys.argv[:3], list(sys.argv)
import carte_traduci as T
from carte_traduci import carica, salva, cancella, colore_testo, scrivi, fondo_moda, riempi, FONT

RIS_RAZZO = (['RAZZO SCARTATO,', 'DÀ LA SPINTA'], ['RAZZO DANNEGGIATO,', 'NON DÀ SPINTA'], ['ESPLOSIONE:', 'VEICOLO DISTRUTTO'])
# titolo, «si pesca un esito quando», esiti, requisito (scritta verticale a sinistra), dove comincia il disegno
# accanto al titolo, fin dove arrivano le righe del «quando», fin dove arrivano i riquadri degli esiti
DATI = {
    'juno': ('RAZZI JUNO', 'SI ACCENDE UN JUNO', RIS_RAZZO, None, 618, 600, 626),
    'atlas': ('RAZZI ATLAS', 'SI ACCENDE UN ATLAS', RIS_RAZZO, None, 636, 620, 628),
    'soyuz': ('RAZZI SOYUZ', 'SI ACCENDE UN SOYUZ', RIS_RAZZO, None, 636, 620, 628),
    'saturn': ('RAZZI SATURN', 'SI ACCENDE UN SATURN', RIS_RAZZO, None, 632, 620, 626),
    'proton': ('RAZZI PROTON', 'SI ACCENDE UN PROTON', RIS_RAZZO, 'RIC. RAZZI SOYUZ', 612, 596, 614),
    'ionico': ('PROPULSORI IONICI', 'SI ACCENDE UN PROPULSORE', (['IL PROPULSORE', 'DÀ LA SPINTA'], ['PROPULSORE DANNEGGIATO,', 'NON DÀ SPINTA'],
               ['PROPULSORE DANNEGGIATO,', 'NON DÀ SPINTA']), None, 588, 584, 700),
    'rendezvous': ('RENDEZVOUS', 'AGGANCIO O SEPARAZIONE', (['AGGANCIO O', 'SEPARAZIONE RIUSCITI'], ['FALLISCONO: DANNO A UN', 'COMPONENTE A SCELTA'],
                   ['FALLISCONO: DANNO A UN', 'COMPONENTE A SCELTA']), None, 548, 598, 700),
    'rientro': ('RIENTRO', "LO SCUDO AFFRONTA L'ATMOSFERA", (["RIENTRO NELL'ATMOSFERA", 'RIUSCITO'], ['CAPSULA DANNEGGIATA,', 'OCCUPANTI SALVI'],
                ['CAPSULA DISTRUTTA', 'CON GLI OCCUPANTI']), None, 716, 604, 700),
    'atterraggio': ('ATTERRAGGIO', "IL VEICOLO AFFRONTA L'ATTERRAGGIO", (['ATTERRAGGIO', 'RIUSCITO'], ['ATTERRAGGIO DURO: DANNO', 'A UN COMPONENTE A SCELTA'],
                    ['SCHIANTO AL SUOLO:', 'VEICOLO DISTRUTTO']), None, 598, 588, 700),
    'supporto': ('SUPPORTO VITALE', "UNA CAPSULA FINISCE L'ANNO NELLO SPAZIO", (['GLI OCCUPANTI', 'SOPRAVVIVONO'], ['GLI OCCUPANTI', 'MUOIONO'],
                 ['GLI OCCUPANTI', 'MUOIONO']), None, 544, 700, 700),
    'rilevamento': ('RILEVAMENTO', 'SI RILEVA UN LUOGO', (["GUARDI L'ALTRO LATO", 'DELLA CARTA LUOGO'], ['IL RILEVAMENTO', 'FALLISCE'],
                    ['IL RILEVAMENTO', 'FALLISCE']), None, 588, 596, 700),
    'aerofrenata': ('AEROFRENATA', "IL VEICOLO AFFRONTA L'AEROFRENATA", (['AEROFRENATA', 'RIUSCITA'], ['DANNO A UN COMPONENTE,', "POI L'ATMOSFERA"],
                    ['VEICOLO', 'DISTRUTTO']), 'RIC. RIENTRO', 588, 700, 700),
}
ETICHETTE = (['SUCCESSO'], ['FALLIMENTO', 'MINORE'], ['FALLIMENTO', 'MAGGIORE'])
# Stations (originali in un'altra cartella): stesse voci più qualche differenza
ST = {
    'rover': dict(tit=None, quando='UN ROVER TENTA DI ESPLORARE', riga1='Si pescano 2 esiti a caso quando:', n=5,
                  ris=(['ESPLORA UNA CARATT.,', "ROVER FERMO PER L'ANNO"], ['NIENTE DI FATTO,', "ROVER FERMO PER L'ANNO"], ['ROVER DANNEGGIATO']),
                  etich=(['2 SUCCESSI'], ['ALTRO'], ['MAGGIORE', '+ QUALSIASI']), req='RIC. RILEVAMENTO', illus=590, lim_q=680, lim_e=690,
                  riserva=[(282, 177, 396, 243), (282, 264, 396, 330), (282, 352, 396, 418)]),
    'shuttle': dict(tit=None, quando='SI ACCENDE SHUTTLE/DAEDALUS', n=3,
                    ris=(['DÀ LA SPINTA,', 'SERBATOIO CONSUMATO'], ['DANNEGGIATO, TIENE', 'IL SERBATOIO, NIENTE', 'SPINTA'], ['ESPLOSIONE:', 'VEICOLO DISTRUTTO']),
                    req='RIC. RIENTRO E ATLAS', illus=700, lim_q=640, lim_e=596,
                    riserva=[(282, 178, 398, 244), (282, 266, 398, 332), (282, 354, 398, 420)]),
    'sintesi': dict(tit='SINTESI', quando=['GENERATORE IN AMBIENTE CON CO2,', 'IDROPONICA CON ASTRONAUTA SANO'], riga1='Si pesca a inizio anno per:', n=5,
                    ris=(['FA CIBO / CARBURANTE'], ['NIENTE DI FATTO'], ['GENERATORE/IDROPONICA', 'DANNEGGIATI']),
                    req='RIC. SUPPORTO VITALE', illus=548, lim_q=708, lim_e=706, dy=6,
                    riserva=[(280, 180, 402, 246), (280, 270, 402, 336), (280, 360, 402, 426)]),
}
ORIG_ST = '/home/claude/st_orig'



def hsv(a):
    import cv2
    return cv2.cvtColor(a, cv2.COLOR_RGB2HSV).astype(int)


def riquadri_esiti(im, op=False, riserva=None):
    """i tre riquadri colorati (verde, arancio, rosso) a sinistra degli esiti: rettangoli (x0, y0, x1, y1)"""
    a = np.array(im)
    h = hsv(a)
    out = []
    zona = np.zeros(a.shape[:2], bool)
    zona[165:445, 270:440] = True
    for lo, hi in ((30, 50), (8, 22), (-1, 6)):
        hh = h[:, :, 0]
        if lo < 0:
            m = (hh <= hi) | (hh >= 172)
        else:
            m = (hh >= lo) & (hh <= hi)
        m &= (h[:, :, 1] > 110) & (h[:, :, 2] > 110) & zona
        ys, xs = np.nonzero(m)
        # le righe e le colonne piene (le scritte dentro il riquadro non contano)
        righe = [y for y in range(ys.min(), ys.max() + 1) if m[y].sum() > 50]
        y0, y1 = min(righe), max(righe)
        col = [x for x in range(xs.min(), xs.max() + 1) if m[y0:y1 + 1, x].sum() > (y1 - y0) * 0.4]
        out.append((min(col), y0, max(col), y1))
    # riconoscimento poco credibile (riquadri troppo alti o sovrapposti): le posizioni standard
    ok = all(55 <= r[3] - r[1] <= 80 and 90 <= r[2] - r[0] <= 135 for r in out) and out[0][3] < out[1][1] and out[1][3] < out[2][1]
    if not ok:
        if riserva:
            return riserva
        if op:
            return [(285, 179, 399, 245), (284, 264, 399, 331), (284, 349, 398, 416)]
        return [(293, 180, 409, 248), (293, 267, 409, 336), (293, 355, 409, 423)]
    return out


def chiaro(p):
    r, g, b = [int(v) for v in p]
    return min(r, g, b) > 175 and max(r, g, b) - min(r, g, b) < 70


def riquadro_bianco(im, et, limite):
    """il riquadro chiaro a destra di un'etichetta colorata: si segue la riga centrale finché resta chiaro"""
    x0, y0, x1, y1 = et
    a = np.array(im)
    ya, yb = y0 + 5, y1 - 5
    x = x1 + 4
    while x < x1 + 40 and not (chiaro(a[ya, x]) and chiaro(a[yb, x])):
        x += 1
    inizio = x
    buchi = 0
    fine = inizio
    while x < min(limite, a.shape[1] - 1):
        if chiaro(a[ya, x]) or chiaro(a[yb, x]):
            fine = x
            buchi = 0
        else:
            buchi += 1
            if buchi > 14:
                break
        x += 1
    return (inizio, y0, fine, y1)


def morbido(im, box, col, bordo=7):
    """ricopre il riquadro col colore di fondo sfumando i bordi, così non si vede il rettangolo sulla carta screziata"""
    from PIL import ImageFilter
    x0, y0, x1, y1 = [int(v) for v in box]
    m = Image.new('L', im.size, 0)
    b2 = max(1, min(bordo, (y1 - y0) // 3, (x1 - x0) // 3))
    ImageDraw.Draw(m).rectangle((x0 + b2 // 2, y0 + b2 // 2, x1 - b2 // 2, y1 - b2 // 2), fill=255)
    m = m.filter(ImageFilter.GaussianBlur(b2 / 2))
    # dentro il riquadro la copertura resta piena
    ImageDraw.Draw(m).rectangle((x0 + b2, y0 + b2, x1 - b2, y1 - b2), fill=255)
    im.paste(Image.new('RGB', im.size, tuple(col)), (0, 0), m)

def pulisci(im, box, k=41, bordo=6):
    """toglie le scritte da una zona tenendo le sfumature della carta: filtro mediano largo, incollato coi bordi sfumati"""
    import cv2
    from PIL import ImageFilter
    x0, y0, x1, y1 = [int(v) for v in box]
    p = k
    a = np.array(im)
    X0, Y0, X1, Y1 = max(0, x0 - p), max(0, y0 - p), min(a.shape[1], x1 + p), min(a.shape[0], y1 + p)
    reg = cv2.medianBlur(np.ascontiguousarray(a[Y0:Y1, X0:X1]), k)
    reg = cv2.medianBlur(reg, k)
    pezza = Image.fromarray(reg).crop((x0 - X0, y0 - Y0, x1 - X0, y1 - Y0))
    m = Image.new('L', pezza.size, 0)
    ImageDraw.Draw(m).rectangle((bordo // 2, bordo // 2, pezza.width - bordo // 2, pezza.height - bordo // 2), fill=255)
    m = m.filter(ImageFilter.GaussianBlur(bordo / 2))
    ImageDraw.Draw(m).rectangle((bordo, bordo, pezza.width - bordo, pezza.height - bordo), fill=255)
    im.paste(pezza, (x0, y0), m)

def strisce(im, box, xa, xb, duro=False, righe=(122, 132)):
    """riempie il riquadro con il colore di fondo di ogni colonna, letto subito sotto (righe 122-132)"""
    from PIL import ImageFilter
    x0, y0, x1, y1 = [int(v) for v in box]
    a = np.array(im).astype(int)
    pezza = np.zeros((y1 - y0, x1 - x0, 3), np.uint8)
    for x in range(x0, x1):
        xs = min(max(x, xa), xb - 4)
        pezza[:, x - x0] = np.median(a[righe[0]:righe[1], xs], axis=0)
    p = Image.fromarray(pezza).filter(ImageFilter.BoxBlur(3))
    m = Image.new('L', p.size, 0)
    if p.height < 12 or duro:
        m = Image.new('L', p.size, 255)
    else:
        ImageDraw.Draw(m).rectangle((3, 3, p.width - 3, p.height - 3), fill=255)
        m = m.filter(ImageFilter.GaussianBlur(2))
        ImageDraw.Draw(m).rectangle((5, 5, p.width - 5, p.height - 5), fill=255)
    im.paste(p, (x0, y0), m)

def mediana(im, box):
    x0, y0, x1, y1 = [int(v) for v in box]
    reg = np.array(im)[y0:y1, x0:x1].reshape(-1, 3)
    return tuple(int(v) for v in np.median(reg, axis=0))


def misura(font, righe, w, h, dmax, interlinea=1.0):
    for dd in range(dmax, 8, -1):
        f = ImageFont.truetype(FONT[font], dd)
        hcap = f.getbbox('H')[3] - f.getbbox('H')[1]
        alt = hcap * len(righe) + (len(righe) - 1) * hcap * 0.75 * interlinea
        if max(f.getlength(r) for r in righe) <= w and alt <= h:
            return dd
    return 9


def scrivi_misura(im, box, righe, font, col, dd, allinea='s'):
    """righe a una misura data, centrate in verticale nel riquadro"""
    x0, y0, x1, y1 = box
    d = ImageDraw.Draw(im)
    f = ImageFont.truetype(FONT[font], dd)
    hb = f.getbbox('H')
    hcap = hb[3] - hb[1]
    passo = hcap * 1.75
    tot = hcap + passo * (len(righe) - 1)
    y = y0 + (y1 - y0 - tot) / 2 - hb[1]
    for r in righe:
        lw = f.getlength(r)
        x = {'s': x0, 'c': x0 + (x1 - x0 - lw) / 2, 'd': x1 - lw}[allinea]
        d.text((x, y), r, font=f, fill=col)
        y += passo


def carta(av):
    st = ST.get(av)
    if st:
        tit, quando, ris, req, illus, lim_q, lim_e = st['tit'], st['quando'], st['ris'], st['req'], st['illus'], st['lim_q'], st['lim_e']
        im = Image.open(f'{ORIG_ST}/avanzamenti/{av}.webp').convert('RGB')
    else:
        tit, quando, ris, req, illus, lim_q, lim_e = DATI[av]
        st = {}
        im = carica(f'avanzamenti/{av}.webp')
    if im.size != (720, 465):
        im = im.resize((720, 465), Image.LANCZOS)
    a = np.array(im)
    fondo = fondo_moda(im, (290, 112, 560, 180))
    x_t = 289
    if tit is None:
        # titolo che resta uguale in italiano: si ripulisce solo la zona del «quando» e si riscrive «avanzamento»
        pulisci(im, (x_t - 14, 112, lim_q + 4, 171))
        sb = (x_t - 10, 84, 470, 109)
        sotto = colore_testo(im, sb)
        strisce(im, sb, x_t, 460, righe=(109, 113), duro=True)
        d = ImageDraw.Draw(im)
        fs = ImageFont.truetype(FONT['sotto'], 16)
        x = x_t - 6
        for ch in 'AVANZAMENTO':
            d.text((x, 88), ch, font=fs, fill=sotto)
            x += fs.getlength(ch) + 3.2
    else:
        # --- fascia del titolo: righe dove la colonna fra il riquadro di sinistra e il titolo ha il colore della fascia
        for col_x in (280, 276, 284, 270, 266):
            righe = [y for y in range(15, 115) if np.abs(a[y, col_x].astype(int) - np.array(fondo)).sum() > 90]
            if len(righe) > 20:
                break
        ft, fb = max(30, min(righe)), min(90, max(righe))
        fascia = mediana(im, (col_x - 6, ft + 3, col_x + 2, fb - 3))
        d = ImageDraw.Draw(im)
        # tutto quello che c'era (titolo inglese) sparisce: fondo sopra e sotto, fascia in mezzo
        # prima la zona del «quando» (filtro mediano: restano le sfumature), poi le strisce sopra e sotto la fascia
        # con i colori presi colonna per colonna dalla zona appena ripulita
        pulisci(im, (x_t - 14, 110, lim_q + 4, 177))
        strisce(im, (x_t - 4, 14, illus + 2, ft + 2), x_t, illus - 4, righe=(9, 15))
        strisce(im, (x_t - 4, fb - 2, illus + 2, 118), x_t, lim_q)
        d = ImageDraw.Draw(im)
        d.rectangle((x_t, ft, illus - 2, fb), fill=fascia)
        # titolo in italiano, condensato come l'originale, nel colore della fascia, su un tratto di fondo
        alt_t = (fb - ft) + 12
        wmax = illus - x_t - 20
        dd = alt_t + 18
        while dd > 20:
            f = ImageFont.truetype(FONT['gotico'], dd)
            hb = f.getbbox('H')
            if hb[3] - hb[1] <= alt_t and f.getlength(tit) <= wmax:
                break
            dd -= 1
        f = ImageFont.truetype(FONT['gotico'], dd)
        hb = f.getbbox('H')
        tw = f.getlength(tit)
        cy = (ft + fb) / 2
        # dopo il titolo la fascia continua solo se resta un tratto lungo, altrimenti un mozzicone stonerebbe
        fine_t = x_t + tw + 14 if illus - 2 - (x_t + tw + 14) >= 34 else illus - 2
        strisce(im, (x_t - 1, ft - 3, int(fine_t) + 1, fb + 3), x_t, lim_q, duro=True)
        d = ImageDraw.Draw(im)
        d.text((x_t + 4, cy - (hb[3] + hb[1]) / 2), tit, font=f, fill=fascia)
        # «avanzamento»
        sotto = tuple(int(c * 0.55 + f2 * 0.45) for c, f2 in zip(fascia, fondo))
        fs = ImageFont.truetype(FONT['sotto'], 16)
        x = x_t + 6
        for ch in 'AVANZAMENTO':
            d.text((x, fb + 5), ch, font=fs, fill=sotto)
            x += fs.getlength(ch) + 3.2
    # --- riquadro di sinistra (come prima: scritte piccole su fondo uniforme)
    n1 = 1 if av == 'rilevamento' else st.get('n', 3)
    sinistra = [((84, 114, 222, 142), ['SI PARTE CON']), ((92, 192, 212, 216), ['ESITO' if n1 == 1 else 'ESITI']),
                ((88, 266, 216, 292), ['SENZA ESITI:']), ((84, 290, 222, 344), ['SUCCESSO', 'AUTOMATICO'])]
    if av in ('aerofrenata', 'proton'):
        sinistra = [((112, 112, 238, 138), ['SI PARTE CON']), ((124, 184, 228, 210), ['ESITI']),
                    ((112, 256, 238, 282), ['SENZA ESITI:']), ((108, 284, 242, 338), ['SUCCESSO', 'AUTOMATICO'])]
    if st:
        dy = st.get('dy', 0)
        sinistra = [((84, 106 + dy, 246, 132 + dy), ['SI PARTE CON']), ((84, 184 + dy, 246, 210 + dy), ['ESITI']),
                    ((84, 262 + dy, 246, 286 + dy), ['SENZA ESITI:']), ((84, 286 + dy, 246, 342 + dy), ['SUCCESSO', 'AUTOMATICO'])]
    for box, t in sinistra:
        c = colore_testo(im, box)
        fb2 = fondo_moda(im, box)
        riempi(im, box, fb2)
        scrivi(im, box, t, 'mono', c, margine=0.04)
    if req:
        box = (14, 96, 60, 350) if st else (34, 112, 62, 310)
        c = colore_testo(im, box)
        im = cancella(im, box, soglia=40, dil=2)
        scrivi(im, box, req, 'mono', c, ruota=90)
    d = ImageDraw.Draw(im)
    # --- «si pesca un esito quando»
    d = ImageDraw.Draw(im)
    scur = (40, 38, 36)
    riga1 = st.get('riga1', 'Si pesca un esito quando:')
    if isinstance(quando, list):
        scrivi_misura(im, (x_t + 4, 112, lim_q, 132), [riga1], 'mono', scur, 20)
        dq = misura('mono', quando, lim_q - x_t - 8, 42, 26)
        scrivi_misura(im, (x_t + 4, 134, lim_q, 176), quando, 'mono', scur, dq)
    else:
        scrivi_misura(im, (x_t + 4, 116, lim_q, 144), [riga1], 'mono', scur, 22 if len(riga1) < 30 else 20)
        dq = misura('mono', [quando], lim_q - x_t - 8, 28, 28)
        scrivi_misura(im, (x_t + 4, 146, lim_q, 176), [quando], 'mono', scur, dq)
    # --- esiti: etichette colorate e riquadri chiari, tutti alla stessa misura
    ets = riquadri_esiti(im, av in ('proton', 'aerofrenata'), st.get('riserva'))
    etich = st.get('etich', ETICHETTE)
    bianchi = [riquadro_bianco(im, e, lim_e) for e in ets]
    # riquadri chiari non riconosciuti (fondo colorato): dall'etichetta fino al limite
    bianchi = [b if b[2] - b[0] > 60 else (e[2] + 14, e[1], lim_e, e[3]) for b, e in zip(bianchi, ets)]
    dim_e = min(misura('mono', r, (b[2] - b[0]) - 20, (b[3] - b[1]) - 14, 26) for r, b in zip(ris, bianchi))
    dim_l = min(misura('mono', t, (e[2] - e[0]) - 14, (e[3] - e[1]) - 12, 24) for t, e in zip(etich, ets))
    for e, b, t, r in zip(ets, bianchi, etich, ris):
        ce = mediana(im, (e[0] + 3, e[1] + 3, e[0] + 12, e[3] - 3))
        txt_e = tuple(min(255, int(c + (255 - c) * 0.72)) for c in ce)
        riempi(im, (e[0] + 3, e[1] + 3, e[2] - 3, e[3] - 3), ce)
        scrivi_misura(im, (e[0] + 7, e[1] + 4, e[2] - 7, e[3] - 4), t, 'mono', txt_e, dim_l, allinea='d' if len(t) > 1 else 'c')
        cb = mediana(im, (b[0] + 2, b[1] + 4, b[0] + 10, b[3] - 4))
        riempi(im, (b[0] + 2, b[1] + 3, b[2] - 2, b[3] - 3), cb)
        scrivi_misura(im, (b[0] + 10, b[1] + 4, b[2] - 6, b[3] - 4), r, 'mono', scur, dim_e)
    salva(im, f'avanzamenti/{av}.webp')


if __name__ == '__main__':
    T.ORIG = ARGV[1] if len(ARGV) > 1 else '/home/claude/carte/orig'
    T.OUT = ARGV[2] if len(ARGV) > 2 else '/home/claude/carte/it'
    for av in (ARGV[3:] or list(DATI) + ['rover', 'shuttle']):
        carta(av)
    print('fatto')

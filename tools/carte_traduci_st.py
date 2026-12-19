#!/usr/bin/env python3
"""Testi italiani sulle carte di Stations (stessa tecnica di carte_traduci.py).
Uso: python3 carte_traduci_st.py <cartella con le carte ritagliate originali> <cartella di uscita (assets/img)>"""
import sys
import numpy as np
import cv2
from PIL import ImageDraw
from PIL import Image
sys.argv = sys.argv[:3]
import carte_traduci as T
from carte_traduci import carica, salva, cancella, colore_testo, scrivi, maschera_luce, sfuma, a_capo, riempi

# ======================================================================= missioni (480 x 741)
M = {
    'facile_0': ('SONDA O CAPSULA FUNZIONANTE AL SORVOLO O IN ORBITA DI VENERE', ['SORVOLO', 'DI VENERE']),
    'facile_1': ('SONDA O CAPSULA FUNZIONANTE IN ORBITA TERRESTRE', ['SATELLITE', 'ARTIFICIALE']),
    'facile_2': ('RIVELA IL LUOGO CERERE', ['ESPLORAZIONE', 'DI CERERE']),
    'facile_3': ('SONDA O CAPSULA FUNZIONANTE AL SORVOLO O IN ORBITA LUNARE', ['SORVOLO', 'LUNARE']),
    'facile_4': ('RIVELA IL LUOGO LUNA', ['ESPLORAZIONE', 'LUNARE']),
    'facile_5': ('UN UOMO AL SORVOLO O IN ORBITA LUNARE E RITORNO', ['SORVOLO LUNARE', 'CON EQUIPAGGIO']),
    'facile_6': ('SONDA O CAPSULA FUNZIONANTE AL SORVOLO, IN ORBITA O NEL CICLATORE DI MARTE', ['SORVOLO', 'DI MARTE']),
    'facile_7': ('RIVELA IL LUOGO MARTE', ['ESPLORAZIONE', 'DI MARTE']),
    'facile_8': ('COMPI UN ESPERIMENTO IN ORBITA TERRESTRE E RIPORTALO SULLA TERRA', ['ESPERIMENTO', 'ORBITALE']),
    'facile_9': ('COMPI UN ESPERIMENTO IN ORBITA TERRESTRE E RIPORTALO SULLA TERRA', ['ESPERIMENTO', 'ORBITALE']),
    'facile_10': ('HABITAT FUNZIONANTE IN ORBITA TERRESTRE', ['HABITAT', 'ORBITALE']),
    'facile_11': ('RIVELA IL LUOGO PHOBOS', ['ESPLORAZIONE', 'DI PHOBOS']),
    'facile_12': ('UN UOMO IN ORBITA TERRESTRE E RITORNO', ['UOMO', 'IN ORBITA']),
    'facile_13': ('UN UOMO NELLO SPAZIO E RITORNO', ['UOMO NELLO', 'SPAZIO']),
    'media_0': ('RIVELA IL LUOGO VENERE', ['ESPLORAZIONE', 'DI VENERE']),
    'media_1': ('SONDA O CAPSULA FUNZIONANTE SU CERERE', ['LANDER', 'SU CERERE']),
    'media_2': ('COMPI UN ESPERIMENTO SULLA LUNA E RIPORTALO SULLA TERRA', ['ESPERIMENTO', 'LUNARE']),
    'media_3': ('COMPI UN ESPERIMENTO SULLA LUNA E RIPORTALO SULLA TERRA', ['ESPERIMENTO', 'LUNARE']),
    'media_4': ('HABITAT FUNZIONANTE SULLA LUNA', ['HABITAT', 'LUNARE']),
    'media_5': ('SONDA O CAPSULA FUNZIONANTE SULLA LUNA', ['LANDER', 'LUNARE']),
    'media_6': ('CAMPIONE DELLA LUNA SULLA TERRA', ['CAMPIONE', 'LUNARE']),
    'media_7': ('UN UOMO AL SORVOLO, IN ORBITA O NEL CICLATORE DI MARTE E RITORNO', ['SORVOLO DI MARTE', 'CON EQUIPAGGIO']),
    'media_8': ('UN UOMO SULLA LUNA E RITORNO', ['UOMO', 'SULLA LUNA']),
    'media_9': ('UN UOMO SULLA LUNA E RITORNO', ['UOMO', 'SULLA LUNA']),
    'media_10': ('SONDA O CAPSULA FUNZIONANTE SU MARTE', ['LANDER', 'MARZIANO']),
    'media_11': ('SONDA O CAPSULA FUNZIONANTE SU MERCURIO', ['LANDER', 'SU MERCURIO']),
    'media_12': ('RIVELA IL LUOGO MERCURIO', ['ESPLORAZIONE', 'DI MERCURIO']),
    'media_13': ('SONDA O CAPSULA FUNZIONANTE SU PHOBOS', ['LANDER', 'SU PHOBOS']),
    'media_14': ('CAMPIONE DI PHOBOS SULLA TERRA', ['CAMPIONE', 'DI PHOBOS']),
    'media_15': ('UN UOMO NELLO SPAZIO A INIZIO ANNO', ['STAZIONE', 'SPAZIALE']),
    'media_16': ('SONDA O CAPSULA FUNZIONANTE SU VENERE', ['LANDER', 'VENUSIANO']),
    'difficile_0': ('UN UOMO SU VENERE A INIZIO ANNO', ['STAZIONE', 'VENUSIANA']),
    'difficile_1': ('UN UOMO SULLA LUNA A INIZIO ANNO', ['STAZIONE', 'LUNARE']),
    'difficile_2': ('UN UOMO SU CERERE E RITORNO', ['UOMO', 'SU CERERE']),
    'difficile_3': ('UN UOMO SU MARTE E RITORNO', ['UOMO', 'SU MARTE']),
    'difficile_4': ('UN UOMO SU MARTE E RITORNO', ['UOMO', 'SU MARTE']),
    'difficile_5': ('UN UOMO SU MERCURIO E RITORNO', ['UOMO', 'SU MERCURIO']),
    'difficile_6': ('UN UOMO SU PHOBOS E RITORNO', ['UOMO', 'SU PHOBOS']),
    'difficile_7': ('UN UOMO SU VENERE E RITORNO', ['UOMO', 'SU VENERE']),
    'difficile_8': ('UN UOMO AL SORVOLO O IN ORBITA DI VENERE E RITORNO', ['SORVOLO DI VENERE', 'CON EQUIPAGGIO']),
    'difficile_9': ('COMPI UN ESPERIMENTO SU MARTE E RIPORTALO SULLA TERRA', ['ESPERIMENTO', 'MARZIANO']),
    'difficile_10': ('COMPI UN ESPERIMENTO SU MARTE E RIPORTALO SULLA TERRA', ['ESPERIMENTO', 'MARZIANO']),
    'difficile_11': ('HABITAT FUNZIONANTE SU MARTE', ['HABITAT', 'MARZIANO']),
    'difficile_12': ('HABITAT FUNZIONANTE IN ORBITA DI MARTE', ['HABITAT IN', 'ORBITA DI MARTE']),
    'difficile_13': ('CAMPIONE DI MARTE SULLA TERRA', ['CAMPIONE', 'MARZIANO']),
    'difficile_14': ('UN UOMO SU MARTE A INIZIO ANNO', ['STAZIONE', 'MARZIANA']),
    'difficile_15': ('UN UOMO SU MARTE A INIZIO ANNO', ['STAZIONE', 'MARZIANA']),
    'difficile_16': ('COMPI UN ESPERIMENTO SU VENERE E RIPORTALO SULLA TERRA', ['ESPERIMENTO', 'VENUSIANO']),
    'difficile_17': ('HABITAT FUNZIONANTE SU VENERE', ['HABITAT', 'VENUSIANO']),
    'difficile_18': ('CAMPIONE DI VENERE SULLA TERRA', ['CAMPIONE', 'VENUSIANO']),
    'occupazione_0': ('UN UOMO SULLA LUNA A INIZIO DI OGNI ANNO', ['OCCUPAZIONE', 'LUNARE']),
    'occupazione_1': ('UN UOMO SU MARTE A INIZIO DI OGNI ANNO', ['OCCUPAZIONE', 'MARZIANA']),
    'occupazione_2': ('UN UOMO IN ORBITA TERRESTRE A INIZIO DI OGNI ANNO', ['OCCUPAZIONE', 'ORBITALE']),
    'occupazione_3': ('UN UOMO SU VENERE A INIZIO DI OGNI ANNO', ['OCCUPAZIONE', 'VENUSIANA']),
    'vita_0': ('RIVELA UN LUOGO CON VITA EXTRATERRESTRE', ['RILIEVO DI VITA', 'EXTRATERRESTRE']),
    'vita_1': ('CAMPIONE DI VITA EXTRATERRESTRE SULLA TERRA', ['CAMPIONE DI VITA', 'EXTRATERRESTRE']),
}

def missioni():
    for k, (cap, tit) in M.items():
        im = carica(f'missioni/st_{k}.webp')
        a = np.array(im).astype(int)
        chiaro = a[560:720, 150:460].mean() < 150      # scritte chiare su fondo scuro
        cchiaro = a[10:120, 16:380].mean() < 160
        # didascalia in alto (a destra c'è il simbolo di Stations)
        cb = (16, 18, 394, 132)
        im = maschera_luce(im, cb, cchiaro, 150 if cchiaro else 110, 3)
        im = sfuma(im, 0, 118, (0, 0, 0) if cchiaro else (245, 238, 220), 0.30, verso_basso=False)
        righe = a_capo(cap, 26) if len(cap) > 28 else [cap]
        scrivi(im, (24, 24, 372, 24 + 34 * len(righe)), righe, 'grassetto', (238, 232, 218) if cchiaro else (50, 46, 42), spazio=1.2, allinea='s', dim=26)
        # titolo in basso a destra (i punti restano)
        x0 = 176 if k.startswith('occupazione') or k == 'vita_1' else 150
        im = maschera_luce(im, (max(x0 - 12, 140), 570, 464, 720), chiaro, 128 if chiaro else 110, 5)
        im = sfuma(im, 520, 741, (0, 0, 0) if chiaro else (245, 238, 220), 0.45, x0=x0)
        scrivi(im, (x0 + 4, 588, 450, 708), tit, 'sottile', (240, 234, 220) if chiaro else (52, 48, 44), allinea='d', interlinea=0.75,
               ombra=(0, 0, 0, 160) if chiaro else None)
        salva(im, f'missioni/st_{k}.webp')

# ======================================================================= componenti (scala 2: 464 x 744)
TIT = (100, 30, 372, 112)
SUB = (110, 112, 362, 162)
REQ = (18, 186, 94, 572)

def pillola(im, testo_it):
    """il cartiglio bianco «DAMAGED» / «INCAPACITATED» al centro della carta, trovato da solo"""
    a = np.array(im).astype(int)
    lum = a.mean(axis=2)
    zona = (lum[200:520] > 225)
    ys, xs = np.nonzero(zona)
    if len(ys) < 200:
        return im
    y0, y1 = 200 + int(np.percentile(ys, 2)), 200 + int(np.percentile(ys, 98))
    x0, x1 = int(np.percentile(xs, 2)), int(np.percentile(xs, 98))
    bianco = tuple(int(v) for v in np.percentile(a[y0:y1, x0:x1].reshape(-1, 3), 90, axis=0))
    riempi(im, (x0 + 10, y0 + 6, x1 - 10, y1 - 6), bianco)
    scrivi(im, (x0 + 16, y0 + 8, x1 - 16, y1 - 8), testo_it, 'mono', (20, 20, 20))
    return im

def comp(file, titolo=None, sotto=None, req=None, basso=None, basso_box=None, tit_box=TIT, sub_box=SUB, extra=None, danno=None, riempi_basso=False):
    im = carica(f'componenti/{file}.webp', 2)
    if titolo:
        col = colore_testo(im, tit_box)
        im = cancella(im, tit_box, soglia=40, dil=6)
        scrivi(im, tit_box, titolo, 'titolo', col)
    if sotto:
        col = colore_testo(im, sub_box, scuro=False)
        im = cancella(im, sub_box, soglia=45, dil=4)
        scrivi(im, (sub_box[0], sub_box[1] + 6, sub_box[2], sub_box[3] - 4), sotto, 'sotto', col, spazio=4)
    if req:
        col = colore_testo(im, REQ, scuro=False)
        im = cancella(im, REQ, soglia=45)
        scrivi(im, (REQ[0] + 10, REQ[1], REQ[2] - 8, REQ[3]), req, 'mono', col, ruota=90, allinea='s', dim=34)
    if basso:
        col = colore_testo(im, basso_box, scuro=False)
        im = cancella(im, basso_box, soglia=40, dil=4)
        scrivi(im, basso_box, basso, 'mono', col, allinea='d')
    for box, t in (extra or []):
        col = colore_testo(im, box, scuro=False)
        im = cancella(im, box, soglia=55)
        scrivi(im, box, t, 'mono', col, allinea='s')
    if danno:
        im = pillola(im, danno)
    salva(im, f'componenti/{file}.webp')

def componenti():
    B = (100, 572, 412, 724)
    comp('daedalus', sotto='RAZZO', req='RIC. SHUTTLE', basso=['SCARTA SERB.', 'PICCOLO:'], basso_box=(110, 616, 360, 718))
    comp('daedalus_d', sotto='RAZZO', danno='DANNEGGIATO')
    comp('esperimento', titolo='ESPERIMENTO', sotto='PRONTO', req='RIC. RILEVAMENTO', basso=["L'ASTRONAUTA LO", 'COMPIE NEL MODULO', 'SCIENTIFICO'], basso_box=B)
    comp('esperimento_fatto', titolo='ESPERIMENTO', sotto='COMPIUTO')
    comp('cibo', titolo='CIBO', req='RIC. SUPPORTO VITALE', basso=['NUTRE CINQUE', 'A FINE ANNO'], basso_box=B)
    comp('cibo5', titolo='CIBO', req='RIC. SUPPORTO VITALE', basso=['EQUIVALE A', 'CINQUE CIBO 1X'], basso_box=B)
    comp('generatore', titolo='CARBURANTE', sotto='GENERATORE', req='RIC. SINTESI', basso=['INIZIO ANNO CON', 'CO2: PESCA SINTESI', 'E FA UN SERBATOIO', 'PICCOLO'], basso_box=(120, 548, 444, 734),
         tit_box=(110, 32, 360, 118), sub_box=(110, 116, 372, 160), riempi_basso=True)
    comp('generatore_d', titolo='CARBURANTE', sotto='GENERATORE', danno='DANNEGGIATO', tit_box=(110, 32, 360, 118), sub_box=(110, 116, 372, 160))
    comp('habitat_suolo', titolo='HABITAT', sotto='DI SUPERFICIE (PARTI)', req='RIC. SINTESI', basso=['UN MECCANICO LO', 'MONTA SUL SUOLO', 'A INIZIO ANNO'], basso_box=B)
    comp('habitat_suolo_montato', titolo='HABITAT', sotto='DI SUPERFICIE')
    comp('idroponica', titolo='IDROPONICA', sotto='MODULO', req='RIC. SINTESI', basso=['INIZIO ANNO CON', 'ASTRONAUTA:', 'PESCA SINTESI'], basso_box=B)
    comp('idroponica_d', titolo='IDROPONICA', sotto='MODULO', danno='DANNEGGIATO')
    comp('serbatoio_g', titolo='SERBATOIO', sotto='GRANDE', req='RIC. SHUTTLE', tit_box=(92, 56, 384, 168), sub_box=(104, 18, 368, 62))
    comp('serbatoio_g_d', titolo='SERBATOIO', sotto='GRANDE', tit_box=(92, 56, 384, 168), sub_box=(104, 18, 368, 62), danno='DANNEGGIATO')
    comp('serbatoio_p', titolo='SERBATOIO', sotto='PICCOLO', req='RIC. SHUTTLE', tit_box=(92, 56, 384, 168), sub_box=(104, 18, 368, 62))
    comp('serbatoio_p_d', titolo='SERBATOIO', sotto='PICCOLO', tit_box=(92, 56, 384, 168), sub_box=(104, 18, 368, 62), danno='DANNEGGIATO')
    comp('mod_medico', titolo='MEDICO', sotto='MODULO', req='RIC. SUPPORTO VITALE', basso=['IL MEDICO CURA', 'GLI ALTRI A BORDO', 'GRATIS'], basso_box=B)
    comp('mod_medico_d', titolo='MEDICO', sotto='MODULO', danno='DANNEGGIATO')
    comp('medicinali', titolo='MEDICINALI', req='RIC. SUPPORTO VITALE', basso=['IL MEDICO LI USA', 'PER CURARE GLI', 'ALTRI A BORDO'], basso_box=B)
    comp('rover', sotto='SONDA', req='RIC. ROVER', basso=['SEPARATO PUÒ', 'TENTARE DI', 'ESPLORARE'], basso_box=B)
    comp('rover_d', sotto='SONDA', danno='DANNEGGIATO')
    comp('mod_scienza', titolo='SCIENTIFICO', sotto='MODULO', req='RIC. RILEVAMENTO', basso=["L'ASTRONAUTA", 'COMPIE GLI', 'ESPERIMENTI'], basso_box=B)
    comp('mod_scienza_d', titolo='SCIENTIFICO', sotto='MODULO', danno='DANNEGGIATO')
    comp('habitat_spazio', titolo='HABITAT', sotto='SPAZIALE', req='RIC. SINTESI', extra=[((150, 660, 300, 716), ': BRUCIA')])
    comp('habitat_spazio_d', titolo='HABITAT', sotto='SPAZIALE', extra=[((150, 660, 300, 716), ': BRUCIA')], danno='DANNEGGIATO')
    comp('shuttle', req='RIC. SHUTTLE', basso=['SCARTA SERB.', 'GRANDE:'], basso_box=(110, 616, 360, 718), extra=[((126, 158, 412, 206), ': PESCA RIENTRO')])
    comp('shuttle_d', extra=[((126, 158, 412, 206), ': BRUCIA')], danno='DANNEGGIATO')
    comp('ricambi', titolo='RICAMBI', basso=['IL MECCANICO', 'RIPARA TUTTI', 'I DANNI'], basso_box=B)
    comp('ricambi5', titolo='RICAMBI', basso=['EQUIVALE A', 'CINQUE', 'RICAMBI 1X'], basso_box=B)
    # astronauti di Stations
    ab = {'pilota': ['ESPLORA DUE CARTE', 'ATTERRAGGIO +1', 'RENDEZVOUS +1'], 'meccanico': ['RICAMBIO: RIPARA', 'TUTTI I DANNI', 'SUPP. VITALE +1'],
          'medico': ['MEDICINALE: CURA', 'TUTTI GLI ALTRI']}
    chi = {'tamayo': 'pilota', 'baudry': 'pilota', 'jahn': 'pilota', 'prunariu': 'meccanico', 'neri': 'meccanico', 'ockels': 'meccanico',
           'garneau': 'medico', 'sharma': 'medico', 'remek': 'medico'}
    for n, a in chi.items():
        im = carica(f'componenti/astronauta_{n}.webp', 2)
        box = (86, 606, 398, 740)
        col = colore_testo(im, box)
        fondo = tuple(int(v) for v in np.median(np.array(im)[box[1]:box[3], box[0]:box[2]].reshape(-1, 3), axis=0))
        riempi(im, box, fondo)
        scrivi(im, box, ab[a], 'mono', col, allinea='s')
        salva(im, f'componenti/astronauta_{n}.webp')
        im = carica(f'componenti/astronauta_{n}_d.webp', 2)
        salva(pillola(im, 'INABILE'), f'componenti/astronauta_{n}_d.webp')

# ======================================================================= caratteristiche (372 x 520)
TESTI = {
    'luna': [['BAGLIORE SULL', "ORIZZONTE LUNARE", 'SUBITO DOPO', 'IL TRAMONTO'], ['UN MINERALE', 'RICCO DI TITANIO', 'MAI VISTO PRIMA', 'SULLA LUNA'],
             ['BAGLIORE', 'INSPIEGATO VICINO', 'AL CRATERE', 'ARISTARCO,', 'FORSE RADON', 'CHE SFUGGE'], ['NIENTE DI', 'INTERESSANTE'], ['NIENTE DI', 'INTERESSANTE'],
             ['GIACIMENTI', 'DI COBALTO', '', 'CAMPIONI LUNARI', 'SULLA TERRA', 'VALGONO $15'], ['GIACIMENTI', "D'ORO", '', 'CAMPIONI LUNARI', 'SULLA TERRA', 'VALGONO $15'],
             ['OGNI VEICOLO QUI,', 'ORA O IN FUTURO,', 'È INFETTATO DA', 'VITA LUNARE, ANCHE', 'SE SI SEPARA', '', '-10 PUNTI SE', 'ARRIVA SULLA TERRA'],
             ['VEICOLO', 'DISTRUTTO:', 'AFFONDA IN UN', 'GRANDE OCEANO', 'DI POLVERE'], ['VEICOLO', 'DISTRUTTO:', 'AFFONDA IN UN', 'GRANDE OCEANO', 'DI POLVERE'],
             ['METEORITE', 'RICCO DI', 'PALLADIO', '', 'VALE COME', 'CAMPIONE LUNARE'], ['GROTTE PROFONDE', '', 'IL MECCANICO', 'TRASFORMA', '2 RICAMBI IN UN', 'HABITAT DI', 'SUPERFICIE MONTATO']],
    'marte': [['TERRENO', 'ACCIDENTATO', '', 'ALLA SCOPERTA', 'TIRA UN DADO', '', 'CON 1-2: DANNO', 'A UN COMPONENTE', 'A SCELTA'],
              ["UN'AURORA SU", 'TUTTO MARTE', 'CAUSATA DAL', 'VENTO SOLARE'], ["L'EMATITE GRIGIA", 'FA PENSARE CHE', 'MARTE AVESSE', 'TANTA ACQUA'],
              ['LIVELLI DI METANO', 'VARIABILI', "NELL'ATMOSFERA", 'DA UNA FONTE', 'SCONOSCIUTA'], ['ACQUA SALATA', 'CHE SCORRE SULLA', 'SUPERFICIE', 'DI MARTE'],
              ['NIENTE DI', 'INTERESSANTE'], ['GIACIMENTI', 'DI RODIO', '', 'CAMPIONI MARZIANI', 'SULLA TERRA', 'VALGONO $30'],
              ['GIACIMENTI', 'DI GERMANIO', '', 'CAMPIONI MARZIANI', 'SULLA TERRA', 'VALGONO $30'], ['VITA NATIVA', 'SIMILE AI', 'LICHENI'],
              ['DELICATA VITA', 'MICROBICA', 'SOTTO LE ROCCE'], ['STRANA ROCCIA,', 'FORSE FLORA', 'MARZIANA', 'FOSSILE', '', 'VALE COME', 'CAMPIONE MARZIANO'],
              ['METEORITE', 'RICCO DI IRIDIO', '', 'VALE COME', 'CAMPIONE MARZIANO'], ['METEORITE', 'RICCO DI PLATINO', '', 'VALE COME', 'CAMPIONE MARZIANO'],
              ['GROTTE PROFONDE', '', 'IL MECCANICO', 'TRASFORMA', '2 RICAMBI IN UN', 'HABITAT DI', 'SUPERFICIE MONTATO']],
    'cerere': [['NIENTE DI', 'INTERESSANTE'], ['NIENTE DI', 'INTERESSANTE'], ['GIACIMENTI', 'DI RUTENIO', '', 'CAMPIONI DI', 'CERERE SULLA', 'TERRA: $15'],
               ['MACCHIE', 'LUMINOSE DI', "GHIACCIO D'ACQUA"]],
    'phobos': [['NIENTE DI', 'INTERESSANTE'], ['NIENTE DI', 'INTERESSANTE'],
               ['RELITTO DI UN', 'VEICOLO RIVALE', 'SEGRETO', '', 'IL MECCANICO NE', 'RICAVA 1-2 RICAMBI', 'O UNA SONDA, POI', 'LA CARTA VA A', "UN'AGENZIA RIVALE"],
               ['STRANO OGGETTO', 'METALLICO', '', 'SULLA TERRA: PUNTI', 'E UN AVANZAMENTO', 'SENZA ESITI', '', 'NON È UN CAMPIONE', 'DI PHOBOS'],
               ['GROTTE PROFONDE', '', 'IL MECCANICO', 'TRASFORMA', '2 RICAMBI IN UN', 'HABITAT DI', 'SUPERFICIE MONTATO'],
               ['NIENTE DI', 'INTERESSANTE'], ['NIENTE DI', 'INTERESSANTE'], ['NIENTE DI', 'INTERESSANTE']],
    'venere': [['VITA VEGETALE', 'ABBONDANTE E', 'NUTRIENTE', '', 'CIBO DISPONIBILE'], ['FORESTE', 'SOTTOMARINE DI', 'PIANTE SIMILI', 'ALLE ALGHE'],
               ['ENORMI FALESIE', 'DI CALCARE DI', 'ORIGINE ORGANICA'], ['NIENTE DI', 'INTERESSANTE'], ['NIENTE DI', 'INTERESSANTE'],
               ['OSSERVATA', "UN'ERUZIONE", 'VULCANICA']],
}
NOMI = {
    'luna': ['BAGLIORE', 'ARMALCOLITE', 'FLUORESCENZA', 'DESOLAZIONE', 'DESOLAZIONE', 'COBALTO', 'ORO', 'INFEZIONE', 'POLVERE', 'POLVERE', 'PALLADIO', 'GROTTE'],
    'marte': ['CALANCHI', 'AURORA', 'EMATITE', 'METANO', 'ACQUA LIQUIDA', 'DESERTO', 'RODIO', 'GERMANIO', 'LICHENI', 'MICROBI', 'FOSSILE?', 'IRIDIO', 'PLATINO', 'GROTTE'],
    'cerere': ['STERILE', 'STERILE', 'RUTENIO', "GHIACCIO D'ACQUA"],
    'phobos': ['DETRITI', 'DETRITI', 'RELITTO', 'OGGETTO ALIENO', 'GROTTE', 'DETRITI', 'DETRITI', 'DETRITI'],
    'venere': ['PIANTE COMMESTIBILI', 'FORESTE DI ALGHE', 'CALCARE', 'FANGO', 'FANGO', 'VULCANI'],
}
LETTERE = {'luna': 'BBBCCDDHKKLM', 'marte': 'ABBBBCDDGGJLLM', 'cerere': 'CCDB', 'phobos': 'CCEIMCCC', 'venere': 'FBBCCB'}
TIPO = {'B': 'PUNTI', 'E': 'COMPONENTE', 'I': 'COMPONENTE', 'J': 'COMPONENTE', 'L': 'COMPONENTE'}

def riquadro(im, soglia=45):
    """il riquadro del testo: la zona del colore del pannello (a sinistra del centro) chiusa sopra le scritte"""
    a = np.array(im).astype(int)
    c = np.median(a[180:300, 60:90].reshape(-1, 3), axis=0)
    m = (np.sqrt(((a - c) ** 2).sum(axis=2)) < soglia).astype(np.uint8)
    m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((25, 25), np.uint8))
    n, lab, st, _ = cv2.connectedComponentsWithStats(m)
    k = lab[240, 75]
    x, y, w, h = st[k][:4]
    x0, y0, x1, y1 = max(int(x), 30), max(int(y), 104), min(int(x + w), 342), min(int(y + h), 452)
    return (x0 + 12, y0 + 10, x1 - 12, y1 - 10), tuple(int(v) for v in c)

def caratteristiche():
    for l, testi in TESTI.items():
        for k, righe in enumerate(testi):
            im = carica(f'caratteristiche/{l}_{k}.webp', 2)
            im = im.resize((372, 520), Image.LANCZOS)
            lett = LETTERE[l][k]
            # intestazione (tipo) e nome
            hb = (60, 14, 310, 48)
            scuro = np.median(np.array(im)[50:100, 14:50]) < 110
            col = (232, 226, 214) if scuro else (34, 30, 28)
            im = cancella(im, hb, soglia=50)
            scrivi(im, hb, TIPO.get(lett, 'CONDIZIONI LOCALI'), 'sotto', col, spazio=2)
            nb = (64, 48, 306, 102)
            ncol = colore_testo(im, nb, scuro=not scuro)
            im = cancella(im, nb, soglia=40, dil=5)
            scrivi(im, nb, NOMI[l][k], 'gotico', ncol)
            # riquadro del testo
            if l == 'marte':
                # su Marte il pannello ha quasi il colore del fondo: se ne disegna uno nuovo, con il bordo
                a = np.array(im).astype(int)
                fondo = tuple(int(v) for v in np.median(a[200:300, 70:110].reshape(-1, 3), axis=0))
                d = ImageDraw.Draw(im)
                d.rounded_rectangle((34, 112, 338, 414), radius=16, fill=fondo, outline=(110, 40, 30), width=3)
                box = (48, 124, 324, 402)
            else:
                box, fondo = riquadro(im)
            ink = (30, 26, 22) if sum(fondo) > 300 else (235, 230, 220)
            riempi(im, box, fondo)
            scrivi(im, box, righe, 'mono', ink, interlinea=1.0)
            if lett == 'L':
                vb = (96, 432, 298, 500)
                col = colore_testo(im, vb)
                im = cancella(im, vb, soglia=50)
                scrivi(im, vb, ['VALORE SULLA', 'TERRA:'], 'mono', col, allinea='d')
            salva(im, f'caratteristiche/{l}_{k}.webp')

if __name__ == '__main__':
    missioni()
    componenti()
    caratteristiche()
    print('fatto')

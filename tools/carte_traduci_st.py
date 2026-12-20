#!/usr/bin/env python3
"""Testi italiani sulle carte di Stations (stessa tecnica di carte_traduci.py).
Uso: python3 carte_traduci_st.py <cartella con le carte ritagliate originali> <cartella di uscita (assets/img)>"""
import sys
import numpy as np
import cv2
from PIL import ImageDraw
from PIL import Image
sys.argv_extra = sys.argv[3:]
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


# ======================================================================= luoghi (720 x 720)
from carte_traduci import fondo_moda, contrasto
from pannelli_luogo import pannelli as trova_pannelli

def colore_scritta(im, box):
    """il colore delle scritte: quello (fra i più scuri e i più chiari) più lontano dal fondo"""
    x0, y0, x1, y1 = [int(v) for v in box]
    a = np.array(im)[y0:y1, x0:x1].reshape(-1, 3).astype(int)
    lum = a.mean(axis=1)
    fondo = np.median(lum)
    scuri = a[lum <= np.percentile(lum, 3)]
    chiari = a[lum >= np.percentile(lum, 97)]
    if abs(fondo - scuri.mean()) >= abs(chiari.mean() - fondo):
        return tuple(int(v) for v in scuri.mean(axis=0))
    return tuple(int(v) for v in chiari.mean(axis=0))

## riquadri di cancellazione più ampi di quello di scrittura (la scritta inglese sbordava), per carta e testo
CANC_ST = {('sorvolo_venere', 'SORVOLO\nGIOVE'): (500, 118, 650, 224), ('sorvolo_mercurio', 'PERSO'): (60, 488, 118, 604),
           ('sorvolo_mercurio', 'NOME'): (180, 256, 524, 444), ('interno', 'SORVOLO\nMERCURIO'): (436, 548, 606, 660),
           ('cerere', 'ESTERNO'): (401, 68, 519, 112), ('terra', 'ORBITA TERRESTRE'): (386, 134, 620, 184), ('suborbitale', 'TERRA'): (396, 598, 526, 642), ('suborbitale_r', 'TERRA'): (372, 606, 502, 650), ('cerere_r', 'ESTERNO'): (385, 74, 503, 114)}

def etichetta(im, box, t, rot=0, al='s', canc=None):
    col = colore_scritta(im, box)
    im = cancella(im, canc or box, soglia=50, dil=3)
    col = contrasto(im, box, col)
    scrivi(im, box, t, 'grassetto', col, ruota=rot, allinea=al, ombra=(0, 0, 0, 150) if sum(col) > 450 else None, margine=0.04)
    return im

def nome_st(im, nb, righe, allinea='c', canc=None):
    col = colore_scritta(im, nb)
    if canc is None and allinea == 'd':
        canc = (nb[0], nb[1], nb[2] + 10, nb[3])
    im = cancella(im, canc or nb, soglia=55, dil=4)
    col = contrasto(im, nb, col)
    scrivi(im, nb, righe, 'grassetto', col, allinea=allinea, spazio=3, margine=0.06, ombra=(0, 0, 0, 140) if sum(col) > 450 else None)
    return im

def riquadro_testo(im, box, righe, icona=0, al='s', riempi_da=None, ricopri=True):
    """riquadro dei testi: si ricopre l'interno (lasciando intatto il bordo arrotondato) e si scrive con un margine"""
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    bx = max(12, int(w * 0.035))
    by = max(9, min(int(h * 0.15), 14))
    b = (x0 + bx + icona, y0 + by, x1 - bx, y1 - by)
    f = fondo_moda(im, b)
    col = (30, 26, 22) if sum(f) / 3 > 128 else (236, 230, 220)
    if ricopri:
        # un po' più del riquadro di scrittura: le scritte inglesi arrivavano fin quasi al bordo
        riempi(im, riempi_da or (b[0] - (5 if icona else 3), b[1], x1 - bx + 1, b[3]), f)
    tb = (b[0] + 4, b[1] + 1, b[2] - 4, b[3] - 1)
    scrivi(im, tb, righe, 'mono', col, allinea=al)
    return im

def esplora_fino(im, box, n):
    """«esplora fino a N caratteristiche presenti»: il numero grande resta al centro, i testi ai due lati"""
    x0, y0, x1, y1 = box
    w, h = x1 - x0, y1 - y0
    bx = max(12, int(w * 0.035))
    by = max(9, min(int(h * 0.15), 14))
    num = (x0 + int(0.455 * w), y0 + 2, x0 + int(0.545 * w), y1 - 2)
    cifra = im.crop(num)
    # si ricopre tutto l'interno, poi i due testi ai lati e il numero originale al centro
    f = fondo_moda(im, (x0 + int(0.6 * w), y0 + by, x1 - bx, y1 - by))
    riempi(im, (x0 + bx - 2, y0 + by, x1 - bx + 1, y1 - by), f)
    im = riquadro_testo(im, (x0, y0, x0 + int(0.44 * w), y1), ['ESPLORA', 'FINO A'], al='d', ricopri=False)
    im = riquadro_testo(im, (x0 + int(0.56 * w), y0, x1, y1), ['CARATT.', 'PRESENTI' if n > 1 else 'PRESENTE'], ricopri=False)
    im.paste(cifra, num[:2])
    return im

FISSI_ST = {
    'orbita_terrestre': ((244, 306, 456, 420), ['ORBITA', 'TERRESTRE'], [((384, 70, 495, 116), 'INTERNO', 0, 's'), ((384, 134, 502, 180), 'ESTERNO', 0, 's'),
        ((58, 125, 104, 340), 'ORBITA MARTE', 270, 'c'), ((126, 125, 170, 345), 'SORVOLO MARTE', 270, 'c'),
        ((560, 232, 650, 355), ['ORBITA', 'LUNARE'], 90, 's'), ((560, 476, 650, 600), ['SORVOLO', 'LUNARE'], 90, 's'),
        ((116, 585, 258, 668), ['CICLATORE', 'TERRA'], 0, 's'), ((386, 612, 505, 656), 'TERRA', 0, 's')]),
    'terra': ((186, 306, 416, 364), ['TERRA'], [((388, 74, 602, 120), 'SUBORBITALE', 0, 's'), ((388, 136, 604, 182), 'ORBITA TERRESTRE', 0, 's')]),
    'ciclatore_terra': ((210, 282, 496, 446), ['CICLATORE', 'TERRA'], [((176, 72, 318, 164), ['CICLATORE', 'MARTE'], 0, 'd'),
        ((596, 128, 640, 348), 'ORBITA TERRESTRE', 90, 'c')]),
    'ciclatore_marte': ((214, 290, 490, 420), ['CICLATORE', 'MARTE'], [((60, 125, 110, 330), 'ORBITA MARTE', 270, 'c'),
        ((560, 195, 640, 335), ['CICLATORE', 'TERRA'], 90, 's'), ((118, 610, 215, 650), 'MARTE', 0, 's')]),
    'sorvolo_lunare': ((236, 296, 470, 428), ['SORVOLO', 'LUNARE'], [((556, 120, 640, 245), ['ORBITA', 'TERRESTRE'], 90, 's'),
        ((556, 385, 640, 510), ['ORBITA', 'LUNARE'], 90, 's'), ((116, 604, 210, 648), 'PERSO', 0, 's'), ((478, 604, 584, 648), 'LUNA', 0, 'd')]),
    'orbita_lunare': ((236, 290, 470, 425), ['ORBITA', 'LUNARE'], [((388, 76, 616, 120), 'ORBITA TERRESTRE', 0, 's'), ((384, 610, 494, 654), 'LUNA', 0, 's')]),
    'sorvolo_venere': ((236, 296, 470, 450), ['SORVOLO', 'DI VENERE'], [((214, 75, 322, 118), 'INTERNO', 0, 'd'),
        ((506, 140, 648, 222), ['SORVOLO', 'GIOVE'], 0, 'd'), ((552, 400, 632, 512), ['ORBITA', 'VENERE'], 90, 's'),
        ((232, 614, 320, 654), 'PERSO', 0, 'd'), ((468, 614, 584, 654), 'VENERE', 0, 'd')]),
    'orbita_venere': ((242, 296, 470, 446), ['ORBITA', 'DI VENERE'], [((126, 78, 250, 120), 'INTERNO', 0, 's'), ((464, 78, 600, 120), 'ESTERNO', 0, 'd'),
        ((388, 614, 524, 654), 'VENERE', 0, 's')]),
    'sorvolo_marte': ((236, 296, 470, 430), ['SORVOLO', 'DI MARTE'], [((480, 76, 586, 118), 'INTERNO', 0, 'd'),
        ((64, 64, 108, 330), 'SORVOLO GIOVE', 270, 'c'), ((578, 164, 650, 268), ['ORBITA', 'MARTE'], 90, 's'),
        ((64, 500, 108, 590), 'PERSO', 270, 'c'), ((484, 606, 584, 650), 'MARTE', 0, 'd')]),
    'orbita_marte': ((248, 306, 470, 440), ['ORBITA', 'DI MARTE'], [((68, 120, 112, 244), 'ESTERNO', 270, 'c'), ((212, 74, 318, 116), 'INTERNO', 0, 'd'),
        ((562, 130, 640, 248), ['ORBITA', 'TERRESTRE'], 90, 's'), ((564, 398, 640, 528), ['CICLATORE', 'MARTE'], 90, 's'),
        ((386, 610, 484, 652), 'MARTE', 0, 's')]),
    'interno': ((244, 296, 460, 440), ['TRASFERIMENTO', 'PIANETI', 'INTERNI'], [((272, 80, 390, 122), 'CERERE', 0, 'd'),
        ((68, 125, 148, 240), ['SORVOLO', 'MARTE'], 270, 's'), ((564, 128, 640, 250), ['ORBITA', 'VENERE'], 90, 's'),
        ((68, 404, 148, 512), ['ORBITA', 'MARTE'], 270, 's'), ((564, 386, 640, 500), ['SORVOLO', 'VENERE'], 90, 's'),
        ((232, 548, 324, 592), 'PERSO', 0, 'd'), ((444, 576, 584, 656), ['SORVOLO', 'MERCURIO'], 0, 'd'), ((94, 612, 322, 656), 'ORBITA TERRESTRE', 0, 's')]),
    'sorvolo_mercurio': ((184, 290, 520, 440), ['SORVOLO', 'DI MERCURIO'], [((562, 400, 636, 570), ['ORBITA', 'MERCURIO'], 90, 's'),
        ((68, 500, 112, 592), 'PERSO', 270, 'c'), ((414, 608, 578, 652), 'MERCURIO', 0, 'd')]),
    'orbita_mercurio': ((184, 300, 520, 432), ['ORBITA', 'DI MERCURIO'], [((386, 74, 492, 118), 'INTERNO', 0, 's'), ((386, 610, 552, 654), 'MERCURIO', 0, 's')]),
}

NOME_ESP = {'luna': 'LUNA', 'marte': 'MARTE', 'venere': 'VENERE', 'cerere': 'CERERE', 'mercurio': 'MERCURIO', 'phobos': None,
            'radiazione': ['RADIAZIONE', 'SOLARE'], 'suborbitale': ['VOLO', 'SUBORBITALE']}
TESTA = {'luna': [((104, 72, 336, 112), 'ORBITA LUNARE', 0, 's')], 'marte': [((408, 72, 616, 112), 'ORBITA MARTE', 0, 's')],
         'venere': [((404, 68, 632, 108), 'ORBITA VENERE', 0, 's')], 'cerere': [((404, 70, 517, 110), 'ESTERNO', 0, 's'), ((404, 604, 512, 644), 'INTERNO', 0, 's')],
         'phobos': [((620, 120, 664, 336), 'ORBITA MARTE', 90, 'c')], 'mercurio': [((404, 72, 576, 152), ['ORBITA', 'MERCURIO'], 0, 's')],
         'radiazione': [], 'suborbitale': [((404, 68, 632, 108), 'ORBITA TERRESTRE', 0, 's'), ((408, 600, 524, 640), 'TERRA', 0, 's')]}
DISTR = (['VEICOLO DISTRUTTO DA', 'CALORE E PRESSIONE'], 64)
CO2 = (['ATMOSFERA DI CO2'], 64)
# testi dei riquadri, nell'ordine in cui compaiono (numero = «esplora fino a N»); (righe, spazio per le icone a sinistra)
PANNELLI = {
    'luna': [[(['VEICOLO DISTRUTTO DA', 'VASTI OCEANI DI POLVERE'], 40)], [1], [1], [1]],
    'marte': [[CO2, 2, (['UN DADO PER ASTRONAUTA', 'CON 1-2: INABILE'], 110)], [CO2, 2], [CO2, 2, (['UN DADO PER ASTRONAUTA', 'CON 1-2: INABILE'], 110)], [CO2, 3], [3]],
    'venere': [[DISTR], [(['VASTE PALUDI PIENE DI VITA', 'ATMOSFERA DI CO2'], 116), 3],
               [(['CALORE E PRESSIONE ESTREMI', 'UN DADO: CON 1-4 DANNO', 'A UN COMPONENTE A SCELTA'], 64), (['VEICOLO DISTRUTTO'], 110)], [DISTR], [DISTR], [DISTR]],
    'cerere': [[1], [], [1], [1], [1]],
    'phobos': [[1], [], [1], [1], [1]],
    'mercurio': [[(['MINERALI PREZIOSI', 'CAMPIONE SULLA TERRA: $30'], 60)], [(['UN DADO PER ASTRONAUTA', 'CON 1: INABILE'], 104)], []],
    'radiazione': [[(['NESSUNA RADIAZIONE', 'SIGNIFICATIVA'], 50)], [],
                   [(['RADIAZIONE DI LIVELLO 2', 'UN DADO PER ASTRONAUTA:', 'CON 2 X ANNI O MENO, MALATO'], 56)],
                   [(['RADIAZIONE DI LIVELLO 2', 'UN DADO PER ASTRONAUTA:', 'CON 2 X ANNI O MENO, MALATO'], 56)],
                   [(['RADIAZIONE DI LIVELLO 1', 'UN DADO PER ASTRONAUTA:', 'CON ANNI O MENO, MALATO'], 56)]],
    'suborbitale': [[(['IL VOLO SPAZIALE NON HA', 'EFFETTI SUGLI ESSERI UMANI'], 0)], [(['UN DADO PER ASTRONAUTA', 'CON 1-3: INABILE'], 50)],
                    [(['UN DADO PER ASTRONAUTA', 'CON 1: INABILE'], 50)], [(['IL VOLO SPAZIALE NON HA', 'EFFETTI SUGLI ESSERI UMANI'], 0)]],
}
# riquadri che il riconoscimento automatico non trova
PANNELLI_FISSI = {'radiazione_1': [(84, 300, 664, 580)]}
TESTO_FISSO = {'radiazione_1': [(['RADIAZIONE DI LIVELLO 3', 'UN DADO PER ASTRONAUTA: CON 3 X', 'ANNI O MENO, MALATO. UN DADO PER', 'SONDA O CAPSULA: CON ANNI', 'O MENO, DANNEGGIATA'], 60)]}
NOME_FISSO = {'phobos_1': None, 'cerere_1': (208, 320, 436, 384), 'mercurio_2': (156, 332, 492, 392),
              'radiazione_0': (132, 248, 496, 372), 'radiazione_2': (132, 248, 496, 372), 'radiazione_3': (132, 248, 496, 372),
              'radiazione_4': (132, 248, 496, 372), 'radiazione_1': (132, 160, 500, 276)}
SUB_ALTO = ((152, 160, 584, 256), ['NIENTE AGGANCIO/SEPARAZIONE,', 'NIENTE RIPARAZIONI'])
RETRO = {
    'luna': ([((88, 76, 324, 112), 'ORBITA LUNARE', 0, 's')], (196, 292, 400, 352), (284, 408, 480, 444)),
    'marte': ([((384, 76, 592, 112), 'ORBITA MARTE', 0, 's')], (200, 292, 392, 356), (288, 412, 480, 448)),
    'venere': ([((380, 76, 608, 112), 'ORBITA VENERE', 0, 's')], (184, 296, 412, 360), (284, 428, 480, 464)),
    'cerere': ([((388, 76, 501, 112), 'ESTERNO', 0, 's'), ((388, 612, 500, 648), 'INTERNO', 0, 's')], (184, 296, 416, 360), (292, 412, 480, 448)),
    'phobos': ([((592, 136, 640, 344), 'ORBITA MARTE', 90, 'c')], None, (284, 416, 480, 452)),
    'mercurio': ([((380, 80, 548, 156), ['ORBITA', 'MERCURIO'], 0, 's')], (136, 304, 464, 368), (284, 432, 476, 468)),
    'radiazione': ([], (112, 308, 480, 424), (280, 496, 472, 532)),
    'suborbitale': ([((384, 72, 612, 108), 'ORBITA TERRESTRE', 0, 's'), ((384, 608, 500, 648), 'TERRA', 0, 's')], (96, 304, 508, 420), (284, 488, 476, 524)),
}
SUB_ALTO_RETRO = (132, 164, 572, 260)

def luoghi_st():
    import os
    for l, (nb, nome, et) in FISSI_ST.items():
        im = carica(f'luoghi/st_{l}.webp')
        for box, t, rot, al in et:
            k = t if isinstance(t, str) else '\n'.join(t)
            im = etichetta(im, box, t, rot, al, canc=CANC_ST.get((l, k)))
        im = nome_st(im, nb, nome, canc=CANC_ST.get((l, 'NOME')))
        if l == 'terra':
            im = riquadro_testo(im, (124, 428, 650, 612), ['NIENTE AGGANCIO/SEPARAZIONE,', 'ATMOSFERA DI CO2,', 'RIPARAZIONI GRATIS A FINE ANNO,', 'NON SI CONSUMA CIBO'], icona=10, riempi_da=(136, 438, 640, 610))
        salva(im, f'luoghi/st_{l}.webp', 600)
    for l, carte in PANNELLI.items():
        for k, testi in enumerate(carte):
            chiave = f'{l}_{k}'
            src = os.path.join(T.ORIG, f'luoghi/st_{chiave}.webp')
            pans = PANNELLI_FISSI.get(chiave) or trova_pannelli(src)
            im = carica(f'luoghi/st_{chiave}.webp')
            if l == 'suborbitale':
                im = riquadro_testo(im, SUB_ALTO[0], SUB_ALTO[1], riempi_da=(160, 168, 578, 250))
            # nome (davanti all'icona del pianeta, allineato a destra)
            nb = NOME_FISSO.get(chiave, 0)
            if nb == 0:
                y0 = pans[0][1] if pans else 330
                nb = {'mercurio': (146, y0 - 100, 494, y0 - 24), 'suborbitale': (114, 296, 530, 420)}.get(l, (190, y0 - 100, 428, y0 - 26))
            if nb and NOME_ESP[l]:
                im = nome_st(im, nb, NOME_ESP[l], allinea='d')
            for box, t, rot, al in TESTA[l]:
                im = etichetta(im, box, t, rot, al, canc=CANC_ST.get((l, t)) if isinstance(t, str) else None)
            testi = TESTO_FISSO.get(chiave, testi)
            for box, t in zip(pans, testi):
                if isinstance(t, int):
                    im = esplora_fino(im, box, t)
                else:
                    im = riquadro_testo(im, box, t[0], t[1], riempi_da=(158, 314, 654, 568) if chiave == 'radiazione_1' else None)
            if len(pans) != len(testi):
                print('attenzione: riquadri', chiave, len(pans), len(testi))
            salva(im, f'luoghi/st_{chiave}.webp', 600)
        teste, nb, ib = RETRO[l]
        im = carica(f'luoghi/st_{l}_retro.webp')
        for box, t, rot, al in teste:
            im = etichetta(im, box, t, rot, al, canc=CANC_ST.get((l + '_r', t)) if isinstance(t, str) else None)
        if nb and NOME_ESP[l]:
            im = nome_st(im, nb, NOME_ESP[l], allinea='d')
        if l == 'suborbitale':
            im = riquadro_testo(im, SUB_ALTO_RETRO, SUB_ALTO[1], riempi_da=(140, 172, 566, 254))
        im = riquadro_testo(im, (ib[0] - 8, ib[1] - 6, ib[2] + 14, ib[3] + 6), ['INESPLORATO'])
        salva(im, f'luoghi/st_{l}_retro.webp', 600)

def avanzamenti_st():
    pass

def avanzamenti_st():
    """le tessere avanzamento di Stations hanno un'impaginazione propria (720 x 465)"""
    C = {
        'rover': {'tit': 'ROVER', 'quando': [((278, 116, 640, 140), 'Si pescano 2 esiti a caso quando:'), ((278, 140, 680, 170), 'UN ROVER TENTA DI ESPLORARE')],
                  'righe': [(175, 245), (262, 332), (350, 420)], 'lx': (282, 396), 'tx': (410, 678),
                  'etich': [['2 SUCCESSI'], ['ALTRO'], ['MAGGIORE', '+ QUALSIASI']],
                  'testi': [['ESPLORA UNA CARATT.,', "ROVER FERMO PER L'ANNO"], ['NIENTE DI FATTO,', "ROVER FERMO PER L'ANNO"], ['ROVER DANNEGGIATO']], 'n': 5, 'req': 'RIC. RILEVAMENTO'},
        'sintesi': {'tit': 'SINTESI', 'quando': [((276, 568 - 465 + 0, 600, 588 - 465 + 4), 'Si pesca a inizio anno per:'),
                                                ((276, 590 - 465, 708, 640 - 465), ['GENERATORE IN AMBIENTE CON CO2,', 'IDROPONICA CON ASTRONAUTA SANO'])],
                    'righe': [(178, 248), (268, 338), (358, 428)], 'lx': (280, 402), 'tx': (418, 706),
                    'etich': [['SUCCESSO'], ['FALLIMENTO', 'MINORE'], ['FALLIMENTO', 'MAGGIORE']],
                    'testi': [['FA CIBO / CARBURANTE'], ['NIENTE DI FATTO'], ['GENERATORE/IDROPONICA', 'DANNEGGIATI']], 'n': 5, 'dy': 6, 'req': 'RIC. SUPPORTO VITALE'},
        'shuttle': {'tit': 'SPACE SHUTTLE', 'quando': [((278, 1046 - 930, 640, 1068 - 930), 'Si pesca un esito quando:'),
                                                       ((278, 1068 - 930, 610, 1100 - 930), 'SI ACCENDE SHUTTLE/DAEDALUS')],
                    'righe': [(176, 246), (264, 334), (352, 422)], 'lx': (282, 398), 'tx': (412, 590),
                    'etich': [['SUCCESSO'], ['FALLIMENTO', 'MINORE'], ['FALLIMENTO', 'MAGGIORE']],
                    'testi': [['DÀ LA SPINTA,', 'SERBATOIO', 'CONSUMATO'], ['DANNEGGIATO,', 'TIENE IL SERB.,', 'NIENTE SPINTA'], ['ESPLOSIONE:', 'VEICOLO', 'DISTRUTTO']], 'n': 3, 'req': 'RIC. RIENTRO E ATLAS'},
    }
    for av, c in C.items():
        im = carica(f'avanzamenti/{av}.webp')
        im = im.resize((720, 465), Image.LANCZOS)
        # titolo (solo se cambia) e «avanzamento»
        if av == 'sintesi':
            tb = (276, 18, 546, 90)
            col = colore_scritta(im, tb)
            f = fondo_moda(im, tb)
            riempi(im, tb, f)
            scrivi(im, tb, c['tit'], 'titolo', col, allinea='s')
        sb = (278, 84, 450, 104)
        col = colore_scritta(im, sb)
        riempi(im, sb, fondo_moda(im, sb))
        scrivi(im, sb, 'AVANZAMENTO', 'sotto', col, allinea='s', spazio=3)
        for box, t in c['quando']:
            col = colore_scritta(im, box)
            riempi(im, box, fondo_moda(im, box))
            scrivi(im, box, t, 'mono', col, allinea='s')
        for (y0, y1), et, tt in zip(c['righe'], c['etich'], c['testi']):
            lb = (c['lx'][0], y0 + 2, c['lx'][1], y1 - 2)
            col = colore_scritta(im, lb)
            riempi(im, lb, fondo_moda(im, lb))
            scrivi(im, lb, et, 'mono', col, dim=20)
            tb = (c['tx'][0], y0 + 4, c['tx'][1], y1 - 4)
            col = colore_scritta(im, tb)
            riempi(im, tb, fondo_moda(im, tb))
            scrivi(im, tb, tt, 'mono', col, allinea='s', dim=24)
        # riquadro di sinistra
        dy = c.get('dy', 0)
        rb = (6, 92, 62, 352)
        col = colore_scritta(im, rb)
        riempi(im, rb, fondo_moda(im, rb))
        scrivi(im, (rb[0] + 10, rb[1], rb[2] - 10, rb[3]), c['req'], 'mono', col, ruota=90, dim=22)
        for box, t in [((84, 106 + dy, 246, 132 + dy), 'SI PARTE CON'), ((84, 184 + dy, 246, 210 + dy), 'ESITI'), ((84, 262 + dy, 246, 286 + dy), 'SENZA ESITI:'),
                       ((84, 286 + dy, 246, 342 + dy), ['SUCCESSO', 'AUTOMATICO'])]:
            col = colore_scritta(im, box)
            riempi(im, box, fondo_moda(im, box))
            scrivi(im, box, t, 'mono', col)
        salva(im, f'avanzamenti/{av}.webp')

if __name__ == '__main__':
    cosa = sys.argv_extra if hasattr(sys, 'argv_extra') else []
    for c in (cosa or ['missioni', 'componenti', 'caratteristiche', 'luoghi_st']):
        globals()[c]()
    print('fatto')

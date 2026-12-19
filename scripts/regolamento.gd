class_name Regolamento
extends RefCounted
## Regolamento completo in italiano (gioco base con la mini-espansione Mercurio), scritto per la versione digitale.

const PAGINE := [
	["1. Il gioco in breve", """[b]1956: comincia l'era spaziale.[/b] Ogni giocatore dirige l'agenzia spaziale di un paese (NASA, OKB-1, CNES, ISAS, SAC) e compete per compiere le grandi imprese della corsa allo spazio: il primo satellite, la prima sonda su un altro pianeta, il primo uomo sulla Luna.

Le imprese sono le [b]carte missione[/b]: ognuna vale dei punti e va a chi la compie per primo. La partita dura al massimo vent'anni, dal 1956 al 1976. Vince chi ha più punti.

Leaving Earth è un gioco di [b]pianificazione e di gestione del rischio[/b]. Ogni anno ricevi un budget; con quei soldi ricerchi tecnologie (gli [b]avanzamenti[/b]), compri componenti (razzi, sonde, capsule, astronauti) e li assembli in veicoli spaziali. Poi accendi i razzi per spostarti da un luogo all'altro del sistema solare.

Niente è sicuro: ogni volta che usi una tecnologia peschi una carta [b]esito[/b] che può dire successo o fallimento. Collaudare le tecnologie, togliendo i fallimenti dagli avanzamenti, è il cuore della strategia: ma il tempo passa e gli avversari possono arrivare prima di te.

[b]Cosa fa il programma.[/b] Tiene i conti di massa e spinta, pesca gli esiti, tira i dadi, applica i rischi di ogni manovra, controlla le missioni e la sopravvivenza degli astronauti, assegna i $10 di consolazione e decide la fine della partita. A te restano le scelte."""],
	["2. I materiali", """[b]Carte agenzia[/b]: una per paese, con la tabella del carico massimo per ogni razzo (vedi «Pianificare le missioni»).

[b]Carte veicolo e pedine[/b]: un veicolo è una carta su cui si impilano i componenti; la pedina mostra dove si trova sul tavolo. Nella versione digitale i veicoli sono i razzetti colorati sulle carte luogo.

[b]Componenti[/b]: razzi (Juno, Atlas, Soyuz, Saturn), propulsori ionici, sonde, capsule (Vostok, Eagle, Apollo, Aldrin), rifornimenti, astronauti e campioni. Ogni carta mostra in alto a sinistra la [b]massa[/b], in basso a destra la [b]spinta[/b], in basso a sinistra il [b]costo[/b]; i posti delle capsule sono in basso a destra; a lato c'è l'avanzamento richiesto per comprarla. Il retro è il lato danneggiato (per gli astronauti: inabile).

[b]Avanzamenti[/b]: dieci tecnologie da ricercare. Ognuna dice quando si pesca un esito e cosa succede con un fallimento minore o maggiore.

[b]Esiti[/b]: un mazzo di 90 carte, 60 successi, 15 fallimenti minori e 15 fallimenti maggiori.

[b]Luoghi[/b]: le carte dei posti dove si può andare. Alcuni luoghi sono noti alla scienza del 1956 e hanno una sola carta; altri (Luna, Marte, Phobos, Cerere, Venere, Mercurio, Radiazione solare, Volo suborbitale) hanno più carte, e se ne pesca una coperta: nessuno sa com'è finché non viene esplorata.

[b]Missioni[/b]: facili, medie e difficili, con il valore in punti.

[b]Calendario[/b] dal 1956 al 1976, [b]clessidre[/b] per i viaggi lunghi, un [b]dado a 8 facce[/b] e il denaro (in milioni di dollari, scritto $)."""],
	["3. Preparazione", """1. Ogni giocatore sceglie un'agenzia spaziale.

2. Si dividono le missioni per livello, si mescolano e se ne pescano:
• partita [b]facile[/b]: 5 facili;
• partita [b]normale[/b]: 4 facili e 2 medie;
• partita [b]difficile[/b]: 3 facili, 3 medie e 2 difficili;
• partita [b]molto difficile[/b]: 1 facile, 4 medie e 4 difficili.
Le missioni pescate si mettono in vista; le altre tornano nella scatola.

3. Si dispongono le carte luogo. Per ogni luogo esplorabile si mescolano le sue carte dal lato «inesplorato», se ne pesca una senza guardarla e la si mette al suo posto; le altre tornano nella scatola senza guardarle.

4. Si mescola il mazzo degli esiti. Componenti, avanzamenti, denaro, clessidre e dado restano a disposizione. Il numero di pezzi nella scatola non è un limite.

5. Il calendario parte dal 1956.

Nella versione digitale tutto questo lo fa il programma quando premi «Inizia la partita»."""],
	["4. Basi della missilistica", """[b]Massa, spinta, difficoltà.[/b] Ogni manovra da un luogo a un altro ha una [b]difficoltà[/b] (il numero sulla carta luogo accanto al nome della destinazione). Per eseguirla il veicolo deve produrre almeno:

[b]spinta richiesta = massa del veicolo × difficoltà[/b]

La massa è la somma delle masse di tutti i componenti a bordo, razzi compresi.

[b]Esempio.[/b] Una sonda (massa 1) con un razzo Juno (massa 1, spinta 4) in orbita lunare ha massa 2. Scendere sulla Luna ha difficoltà 2: servono 2 × 2 = 4 di spinta. Il Juno dà proprio 4: la sonda atterra e il razzo, usato, si stacca.

I razzi si usano [b]una sola volta[/b]: si accendono, danno la loro spinta e si scartano. Se la spinta prodotta non basta (perché un razzo si guasta o perché decidi di non accenderne altri), il veicolo resta dov'è e i razzi già accesi sono comunque persi. Si può sempre usare più spinta del necessario, mai meno.

[b]Andata e ritorno.[/b] Sonda e tre Juno in orbita lunare: massa 4. Scendere costa 4 × 2 = 8: si accendono due Juno. Resta massa 2 con un Juno, che basta per risalire (2 × 2 = 4).

Il segreto è che i razzi pesano: un razzo grande deve spingere anche tutti i razzi che serviranno dopo. Per questo le missioni si pianificano a ritroso (vedi «Pianificare le missioni»). Il pulsante [b]Pianificatore[/b] fa questo calcolo per te."""],
	["5. L'anno di gioco", """Ogni anno si svolge così:

[b]1. Fondi.[/b] Ogni agenzia restituisce i soldi avanzati e riceve [b]$25[/b]. I soldi non si accumulano: quello che non spendi entro l'anno è perduto (come nei bilanci pubblici). Si possono però conservare i componenti comprati.

[b]2. Missioni di inizio anno.[/b] Si controllano le missioni «stazione» (un uomo nello spazio, sulla Luna, su Marte, su Venere all'inizio dell'anno). Se più agenzie la compiono insieme, va a chi ha meno punti (a pari punti, a caso); si assegnano dalla meno preziosa alla più preziosa.

[b]3. Campioni consegnati.[/b] I campioni di minerali preziosi arrivati sulla Terra si vendono (+$25 o +$50); quelli di origine aliena danno un avanzamento gratis senza esiti, oppure tolgono tutti gli esiti da un avanzamento.

[b]4. Turni.[/b] Comincia l'agenzia con meno punti dalle missioni (a pari merito si tira il dado), poi si procede a giro. Nel tuo turno fai tutte le azioni che vuoi; puoi giocare altri turni finché qualcuno agisce. Quando tutti passano senza fare nulla, l'anno finisce.

[b]5. Fine dell'anno.[/b]
• sulla Terra si riparano tutti i componenti e guariscono gli astronauti;
• gli astronauti fuori dalla Terra devono sopravvivere (vedi «Astronauti»);
• il calendario avanza: dopo il 1976 la partita finisce;
• si toglie una clessidra da ogni veicolo in viaggio; chi toglie l'ultima arriva a destinazione e affronta i rischi d'arrivo."""],
	["6. Le azioni del turno", """Nel tuo turno puoi fare, in qualunque ordine e quante volte vuoi:

• [b]Ricercare[/b] un avanzamento ($10).
• [b]Comprare[/b] un componente (il prezzo sulla carta; serve l'avanzamento indicato).
• [b]Assemblare[/b] un veicolo sulla Terra, o [b]smontarlo[/b] (sulla Terra puoi anche caricare e scaricare componenti).
• Eseguire una [b]manovra[/b].
• [b]Agganciare[/b] due veicoli o [b]separarne[/b] uno in due (serve Rendezvous).
• [b]Rilevare[/b] un luogo inesplorato a distanza (serve Rilevamento).
• Raccogliere un [b]campione[/b] su un corpo solido, o [b]rifornimenti[/b] dove ce ne sono.
• [b]Riparare[/b] i componenti (un meccanico e un rifornimento) o [b]curare[/b] gli astronauti (un medico).
• [b]Cooperare[/b] con un'altra agenzia (regalare soldi o componenti).

Alla fine del turno avvengono le [b]manovre automatiche[/b] dei tuoi veicoli (quelle con il punto esclamativo): per esempio un veicolo in volo suborbitale ricade sulla Terra, un veicolo rimasto in un sorvolo si perde nello spazio.

Nella versione digitale: le carte degli avanzamenti e del negozio sono i comandi (toccale), i veicoli si toccano sul tavolo o nell'elenco a destra, e le azioni del veicolo selezionato compaiono nella barra in basso."""],
	["7. Avanzamenti ed esiti", """[b]Ricerca.[/b] Paghi $10, prendi l'avanzamento e ci metti sopra, coperti, tanti esiti quanti dice la carta (3, oppure 1 per Rilevamento). Nessuno, nemmeno tu, sa quali sono.

[b]Pescare un esito.[/b] Quando usi l'avanzamento ne peschi uno a caso e lo riveli a tutti. Se sull'avanzamento non c'è più nessun esito, è un successo automatico.

[b]Togliere l'esito.[/b] Dopo averne subito l'effetto puoi pagare [b]$5 per togliere un fallimento[/b] o [b]$10 per togliere un successo[/b]: l'esito finisce negli scarti e non verrà più pescato. Altrimenti torna in mezzo agli altri. Pagare non cambia quello che è appena successo.

[b]L'ultimo esito.[/b] Se sull'avanzamento c'era un solo esito, dopo averlo pescato puoi lasciarlo scoperto (lo pescherai di nuovo, ma almeno sai cos'è). Se è un successo lo togli gratis: l'avanzamento funzionerà sempre.

[b]Mai due insieme.[/b] Se devi pescare più esiti (per esempio accendendo due Atlas) li peschi uno alla volta, decidendo ogni volta se toglierlo.

[b]Tabella dei fallimenti[/b]
• Razzi: minore = il razzo si danneggia e non dà spinta; maggiore = esplosione, il veicolo è distrutto.
• Propulsori ionici: il propulsore si danneggia e non dà spinta.
• Rendezvous: aggancio/separazione falliscono e un componente a scelta si danneggia.
• Rientro: minore = la capsula si danneggia ma gli occupanti sopravvivono; maggiore = capsula distrutta con chi c'è dentro.
• Atterraggio: minore = un componente a scelta si danneggia; maggiore = il veicolo è distrutto.
• Supporto vitale: gli occupanti muoiono.
• Rilevamento: il luogo resta inesplorato.

Gli astronauti contano come componenti: possono essere scelti per subire un danno (diventano inabili). Rifornimenti e campioni non si danneggiano. Se nessun componente può subire il danno, il veicolo è distrutto.

Se il mazzo degli esiti finisce, si rimescolano gli scarti."""],
	["8. Componenti e veicoli", """[b]Comprare.[/b] Paghi il prezzo e metti il componente nel tuo magazzino sulla Terra. Serve l'avanzamento scritto sulla carta: Juno, Atlas, Soyuz e Saturn richiedono i loro razzi; il propulsore ionico i Propulsori ionici; Vostok e Apollo il Rientro; Eagle l'Atterraggio; Aldrin e i rifornimenti il Supporto vitale. Sonde e astronauti non richiedono nulla. I campioni non si comprano: si raccolgono.

[b]Valori[/b]
• Juno: massa 1, spinta 4, $1.  • Atlas: massa 4, spinta 27, $5.
• Soyuz: massa 9, spinta 80, $8.  • Saturn: massa 20, spinta 200, $15.
• Propulsore ionico: massa 1, spinta 5 per anno, $10.
• Sonda: massa 1, $2.
• Vostok: massa 2, 1 posto, scudo termico, $2.
• Eagle: massa 1, 2 posti, $4.
• Apollo: massa 3, 3 posti, scudo termico, $4.
• Aldrin: massa 3, 8 posti, schermo antiradiazioni (−1), $4.
• Rifornimenti: massa 1, $1 (×5: massa 5, $5).
• Astronauta: massa 0, $5.  • Campione: massa 1.

[b]Danneggiato.[/b] Un componente danneggiato (girato sul retro) non funziona: un razzo non dà spinta, una capsula senza integrità brucia nell'atmosfera, una sonda non conta per le missioni.

[b]Assemblare.[/b] Sulla Terra prendi una carta veicolo libera e ci metti sopra i componenti che vuoi. Un veicolo può essere fatto di qualunque cosa, purché ci siano abbastanza posti nelle capsule per gli astronauti a bordo. Smontare è il contrario e si fa solo sulla Terra."""],
	["9. Le manovre", """Per eseguire una manovra scegli la destinazione tra quelle scritte sulla carta del luogo in cui ti trovi, calcola la spinta richiesta (massa × difficoltà) e accendi razzi e propulsori. Per ogni razzo peschi un esito dal suo avanzamento. Quando hai abbastanza spinta il veicolo si sposta.

[b]Clessidre.[/b] Le manovre con le clessidre durano anni: sposti subito il veicolo a destinazione e metti sulla sua carta una clessidra per anno. Finché ha anche una sola clessidra non è ancora arrivato: non può fare manovre, rilevare, agganciarsi né raccogliere campioni (può però separarsi). Le clessidre fra parentesi sono facoltative: puoi aggiungerne quante vuoi (utile per i propulsori ionici).

[b]Più veloce, più lenta.[/b] Raddoppiando la difficoltà dimezzi gli anni (arrotondando per eccesso), e lo puoi ripetere: da Orbita terrestre a Sorvolo di Marte (difficoltà 3, 3 anni) puoi andare in 2 anni con difficoltà 6 o in 1 anno con difficoltà 12. Le manovre di almeno un anno si possono anche allungare, con la stessa difficoltà. La durata si decide prima di accendere i motori.

[b]Propulsori ionici.[/b] Non si consumano: danno 5 di spinta per ogni anno di manovra, quindi funzionano solo nelle manovre di almeno un anno; un propulsore che ha funzionato non si riaccende nello stesso anno.

[b]Manovre automatiche[/b] (punto esclamativo): difficoltà zero, avvengono da sole alla fine del tuo turno se il veicolo è ancora lì; puoi anche farle prima, volontariamente. Una manovra verso «Perso» distrugge il veicolo.

[b]Componenti regalati.[/b] Se devi accendere un razzo di cui non hai l'avanzamento (perché te l'ha dato un'altra agenzia), ottieni l'avanzamento in quel momento, con tutti i suoi esiti."""],
	["10. I rischi delle manovre", """Molte manovre hanno simboli di pericolo, che si affrontano nell'ordine in cui sono scritti.

[b]Radiazione solare[/b] (simbolo giallo). Si guarda la carta Radiazione solare (chi la guarda non è obbligato a rivelarla). Per ogni astronauta a bordo si tira il dado a 8 facce: se esce un numero minore o uguale a [b]livello × anni della manovra[/b], l'astronauta diventa inabile. Esempio: da Orbita terrestre a Orbita di Marte (3 anni) con radiazione di livello 2, ci si ammala con 6 o meno. Si tira una volta sola, alla partenza. La capsula Aldrin riduce il livello di 1.

[b]Ingresso in atmosfera[/b] (nuvola). Le capsule danneggiate e quelle senza scudo termico (Aldrin, Eagle) bruciano con chi c'è dentro. Ogni capsula integra con scudo (Vostok, Apollo) pesca un esito da Rientro. Gli altri componenti, sonde comprese, non subiscono nulla. Prima dell'ingresso si dichiara chi sta in quale capsula: il programma mette gli astronauti nelle capsule con lo scudo.

[b]Atterraggio[/b] (sagoma del lander). Si pesca un esito da Atterraggio; senza l'avanzamento il veicolo si schianta. Se il simbolo è fra parentesi l'atmosfera è abbastanza densa per i paracadute: si atterra senza rischi, ma si può scegliere di mettere alla prova l'Atterraggio per collaudarlo.

[b]Esplorazione[/b] (il simbolo del luogo). Il veicolo scopre com'è il luogo: chi lo guida guarda la carta e sceglie se rivelarla a tutti; se non la rivela, il veicolo è perduto. Si esplora solo dopo aver superato gli altri rischi. Il Volo suborbitale si esplora solo con un astronauta a bordo e non ha effetto sui veicoli senza equipaggio: se non lo si rivela gli astronauti muoiono.

[b]Rischi d'arrivo.[/b] I simboli scritti dopo le clessidre (per esempio l'atterraggio su Cerere) si affrontano all'arrivo, quando si toglie l'ultima clessidra."""],
	["11. Esplorazione, rilevamento, campioni", """[b]Cosa si può trovare[/b] (una carta per luogo esplorabile):
• [b]nulla di particolare[/b];
• [b]veicolo distrutto[/b] (oceani di polvere sulla Luna, calore e pressione su Venere): chi ci arriva è perduto;
• [b]minerali preziosi[/b]: un campione portato sulla Terra si vende all'inizio dell'anno ($25 la Luna, $50 Marte, Cerere e Mercurio);
• [b]rifornimenti[/b] (ghiaccio su Cerere, oceani su Venere, vegetazione su Marte): una volta rivelato il luogo, un veicolo con sonda, capsula o astronauta in salute li raccoglie gratis;
• [b]vita[/b] (microbi sulla Luna, piante su Marte, paludi su Venere): un campione portato sulla Terra completa la missione Vita extraterrestre;
• [b]oggetto alieno[/b] (Phobos cavo e metallico): un campione sulla Terra dà un avanzamento senza esiti o toglie tutti gli esiti da un avanzamento;
• [b]malattia[/b] (volo suborbitale): un dado per astronauta, inabile con 1-3 o con 1;
• [b]radiazione[/b] solare di livello 0, 1 o 2.

[b]Rilevamento.[/b] Con l'avanzamento Rilevamento, una sonda o una capsula integra (senza clessidre) può osservare a distanza ogni luogo il cui simbolo di esplorazione compare nelle manovre che partono dal luogo in cui si trova: per esempio dall'Orbita di Marte si rilevano Marte, Phobos e la Radiazione solare. Se l'esito è un successo guardi la carta e decidi se rivelarla; il veicolo è al sicuro comunque. Il Volo suborbitale non si rileva; la Radiazione solare sì, anche se non si visita. Si può rilevare anche un luogo già rivelato, per collaudare l'avanzamento.

[b]Campioni.[/b] Su un corpo solido (Luna, Marte, Phobos, Cerere, Venere, Mercurio) un veicolo con sonda o capsula integra o un astronauta in salute raccoglie un campione (massa 1), senza bisogno di avanzamenti."""],
	["12. Aggancio e separazione", """Con l'avanzamento [b]Rendezvous[/b] due tuoi veicoli nello stesso luogo, entrambi senza clessidre, possono [b]agganciarsi[/b] e diventare uno solo; oppure un veicolo può [b]separarsi[/b] in due (anche se ha clessidre: entrambi i pezzi ne conservano lo stesso numero). Si pesca un esito da Rendezvous: in caso di fallimento l'operazione non riesce e un componente a scelta si danneggia. Un pilota a bordo migliora l'esito.

Non si aggancia né si separa sulla Terra né in volo suborbitale. Dopo una separazione ogni astronauta deve avere un posto.

[b]A cosa serve.[/b] Lasciare in orbita i pezzi pesanti che servono solo alla fine: per esempio una Vostok resta in orbita terrestre mentre l'astronauta va sulla Luna con una leggera Eagle, poi si riaggancia per rientrare. Oppure montare in orbita un grande veicolo con più lanci. Oppure portare in orbita il carico di un'altra agenzia (cooperazione)."""],
	["13. Gli astronauti", """[b]Specialità[/b] (valgono solo se l'astronauta è in salute):
• [b]Pilota[/b]: negli esiti di Atterraggio e Rendezvous del suo veicolo un fallimento minore vale come successo e uno maggiore come minore (più piloti non si sommano).
• [b]Medico[/b]: cura gratis tutti gli altri astronauti inabili sul suo veicolo (non se stesso).
• [b]Meccanico[/b]: consumando un rifornimento ripara tutti i componenti del veicolo (astronauti esclusi). Con lui a bordo un fallimento minore del Supporto vitale vale come successo.
Un fallimento modificato si toglie comunque per $5.

[b]Inabili.[/b] Un astronauta inabile (girato) va curato da un medico prima della fine dell'anno, altrimenti muore; sulla Terra guarisce da solo.

[b]Sopravvivere fuori dalla Terra.[/b] Alla fine di ogni anno, per gli astronauti nello spazio:
1. gli inabili muoiono;
2. per ogni capsula integra fuori dalla Terra (anche vuota) si pesca un esito da Supporto vitale: se fallisce, o se l'agenzia non ha l'avanzamento, chi è in quella capsula muore (con più capsule, i sopravvissuti si sistemano nei posti delle capsule che funzionano);
3. ogni rifornimento nutre fino a 5 astronauti dello stesso veicolo; chi resta senza cibo muore.

[b]Caduti.[/b] Ogni astronauta morto vale [b]−2 punti[/b] a fine partita. Non conta per l'ordine di turno.

Nella versione digitale ogni astronauta comprato ha la specialità che scegli nel negozio (i nomi sono quelli delle carte)."""],
	["14. Le missioni", """Chi soddisfa per primo le condizioni di una missione la prende (è obbligatorio) e [b]tutte le altre agenzie ricevono subito $10[/b]: i loro governi, allarmati, aumentano i fondi.

[b]Tipi di missione[/b]
• [b]Sonda[/b] (razzo sonda, satellite, lander): una sonda o una capsula integra deve arrivare nel luogo e restare integra dopo i suoi rischi. «Nello spazio» vuol dire qualunque luogo diverso dalla Terra, anche il volo suborbitale.
• [b]Esplorazione[/b]: la completa chi rivela per primo il luogo a tutti, arrivandoci o rilevandolo.
• [b]Campione[/b]: il primo campione del luogo che arriva sulla Terra.
• [b]Uomo[/b]: un astronauta va nel luogo e torna vivo sulla Terra (anche inabile).
• [b]Stazione[/b]: un astronauta vivo nel luogo (o nello spazio) all'inizio dell'anno; non serve riportarlo a casa.
• [b]Vita extraterrestre[/b]: un campione di un luogo rivelato con vita portato sulla Terra.

[b]Missioni impossibili.[/b] Quando un luogo rivelato rende impossibile una missione (per esempio Venere distrugge i veicoli), la missione esce dal gioco.

[b]Valori[/b]: razzo sonda 1, satellite 2, uomo nello spazio 2, uomo in orbita 4, esplorazione lunare 4, esplorazione di Marte 5, di Venere 6, di Mercurio 7, lander lunare 6, stazione spaziale 6, lander marziano 7, lander su Cerere 8, campione lunare 10, lander venusiano 11, uomo sulla Luna 12, campione di Phobos 12, lander su Mercurio 13, campione di Cerere 14, stazione lunare 15, campione marziano 16, campione di Mercurio 19, stazione marziana 20, uomo su Marte 24, campione venusiano 24, stazione venusiana 27, uomo su Venere 32, vita extraterrestre 40."""],
	["15. Fine della partita e solitario", """La partita finisce quando succede una di queste cose:
• il calendario supera il 1976;
• un'agenzia ha un vantaggio imbattibile (nemmeno con tutte le missioni rimaste gli altri la raggiungerebbero);
• non restano missioni da compiere.

Vince chi ha più punti (missioni compiute, −2 per ogni astronauta morto).

[b]Squadre.[/b] Più persone possono dirigere insieme la stessa agenzia: un direttore, un pianificatore, un ingegnere dei razzi... Nella versione digitale basta guardare insieme lo stesso schermo.

[b]Solitario.[/b] Con una sola agenzia la corsa è contro il tempo: giochi tutti i vent'anni e vinci se alla fine hai [b]più punti di quanti ne valgono le missioni non compiute[/b]. Per una sfida soddisfacente si consiglia una partita difficile o molto difficile. Se tutti i giocatori fanno squadra si usano le stesse condizioni di vittoria."""],
	["16. Pianificare le missioni", """Le missioni si pianificano [b]a ritroso[/b], dall'ultima manovra alla prima. Per ogni stadio:
1. si cerca, per la difficoltà della manovra e la massa del carico, quale razzo basta;
2. si aggiunge la massa di quel razzo;
3. carico + razzo diventano il carico dello stadio precedente.

[b]Tabella del carico massimo[/b] (sulla carta agenzia): quanto carico può spingere un solo razzo per ogni difficoltà.
• diff. 1: Juno 3, Atlas 23, Soyuz 71, Saturn 180
• diff. 2: Juno 1, Atlas 9 e 1/2, Soyuz 31, Saturn 80
• diff. 3: Juno 1/3, Atlas 5, Soyuz 17 e 2/3, Saturn 46 e 2/3
• diff. 4: Atlas 2 e 3/4, Soyuz 11, Saturn 30
• diff. 5: Atlas 1 e 2/5, Soyuz 7, Saturn 20
• diff. 6: Atlas 1/2, Soyuz 4 e 1/3, Saturn 13 e 1/3
• diff. 7: Soyuz 2 e 3/7, Saturn 8 e 4/7
• diff. 8: Soyuz 1, Saturn 5
• diff. 9: Saturn 2 e 2/9

[b]Esempio: una sonda sulla Luna.[/b] Discesa (diff. 2, carico 1): un Juno, massa 1. Trasferimento lunare (diff. 3, carico 2): un Atlas, massa 4. Verso l'orbita dal volo suborbitale (diff. 5, carico 6): un Soyuz, massa 9. Lancio (diff. 3, carico 15): un altro Soyuz. Totale: due Soyuz, un Atlas, un Juno e la sonda.

[b]Rendezvous.[/b] Lasciando in orbita i pezzi che servono solo alla fine (la capsula pesante per il rientro) il veicolo che fa il viaggio pesa meno e costa meno.

Il pulsante [b]Pianificatore[/b] calcola il piano più economico per qualunque destinazione e carico."""],
	["17. Strategie e consigli", """[b]Collauda prima di rischiare.[/b] Un avanzamento appena ricercato ha 3 esiti ignoti: in media uno è un fallimento. Pagare $5 per togliere un fallimento è quasi sempre l'affare migliore del gioco.

[b]Il trucco del collaudo a terra.[/b] Un razzo da solo che prova a salire in orbita non ce la fa, ma si pesca comunque un esito: con un Juno ($1) o un Atlas ($5) puoi ripulire l'avanzamento spendendo pochissimo.

[b]Missioni che collaudano.[/b] Il razzo sonda (una sonda e tre Juno, $5) vale un punto e collauda i Juno. Una sonda in cima a un Soyuz arriva dritta in orbita (massa 10 × 8 = 80) e prende razzo sonda e satellite insieme.

[b]Spendi tutto ogni anno.[/b] I soldi non si accumulano: ciò che avanza va in componenti per i progetti futuri o nel togliere esiti.

[b]Il rilevamento vale oro.[/b] Costa $10 e un solo esito, e con una sonda in un sorvolo prende le missioni di esplorazione senza rischiare l'atterraggio.

[b]Le sonde non bruciano.[/b] Per i campioni basta una sonda: torna attraverso l'atmosfera senza capsula.

[b]Guarda gli avversari.[/b] Ogni missione completata da altri ti dà $10, ma la missione sparisce. Se un avversario sta per lanciare verso la Luna, forse conviene puntare altrove.

[b]Astronauti.[/b] Un pilota rende molto più sicuri atterraggio e rendezvous; un meccanico salva il supporto vitale; un medico salva gli astronauti colpiti dalla radiazione. Per i viaggi lunghi servono Supporto vitale collaudato e rifornimenti.

[b]Margini.[/b] Un razzo di riserva costa poco e salva un'intera missione quando un altro si guasta."""],
	["18. I luoghi uno per uno", """[b]Terra[/b]: verso Volo suborbitale 3, Orbita terrestre 8 (entrambe esplorano il volo suborbitale se c'è un astronauta). Niente aggancio; riparazioni gratuite a fine anno; non si consumano rifornimenti.
[b]Volo suborbitale[/b]: verso Orbita terrestre 5; ricaduta automatica sulla Terra (atterraggio facoltativo). Niente aggancio né riparazioni.
[b]Orbita terrestre[/b]: Terra 0 (atmosfera, atterraggio facoltativo); Orbita lunare 3; Sorvolo lunare 1; Trasferimento ai pianeti interni 3 (1 anno); Sorvolo di Marte 3 (3 anni, radiazione); Orbita di Marte 5 (3 anni, radiazione).
[b]Sorvolo lunare[/b]: Orbita terrestre 1; Orbita lunare 2; Luna 4 (atterraggio); se resti, ti perdi.
[b]Orbita lunare[/b]: Orbita terrestre 3; Luna 2 (atterraggio).
[b]Luna[/b]: Orbita lunare 2.
[b]Trasferimento ai pianeti interni[/b]: Orbita terrestre 3 (1 anno); Orbita di Marte 4 (2 anni, radiazione); Sorvolo di Venere 2 e Orbita di Venere 3 (1 anno, radiazione); Cerere 5 (1 anno, radiazione, atterraggio all'arrivo); Sorvolo di Mercurio 5 (1 anno, radiazione); se resti, ti perdi.
[b]Sorvolo di Marte[/b]: Orbita di Marte 3; Marte 3 (atmosfera, atterraggio); se resti, ti perdi.
[b]Orbita di Marte[/b]: Trasferimento interno 4 (2 anni, radiazione); Orbita terrestre 5 (3 anni, radiazione); Phobos 1 (atterraggio); Marte 0 (atmosfera, atterraggio).
[b]Marte[/b]: Orbita di Marte 3.  [b]Phobos[/b]: Orbita di Marte 1.
[b]Sorvolo di Venere[/b]: Orbita di Venere 1; Venere 1 (atmosfera, atterraggio facoltativo); se resti, ti perdi.
[b]Orbita di Venere[/b]: Trasferimento interno 3 (1 anno, radiazione); Venere 0 (atmosfera, atterraggio facoltativo).
[b]Venere[/b]: Orbita di Venere 6.
[b]Cerere[/b]: Trasferimento interno 5 (2 anni, radiazione).
[b]Sorvolo di Mercurio[/b]: Orbita di Mercurio 2; Mercurio 4 (atterraggio); se resti, ti perdi.
[b]Orbita di Mercurio[/b]: Trasferimento interno 7 (1 anno, radiazione); Mercurio 2 (atterraggio).  [b]Mercurio[/b]: Orbita di Mercurio 2.

Le manovre «Esterno» verso il Trasferimento ai pianeti esterni servono solo con l'espansione Outer Planets."""],
	["19. Outer Planets: preparazione", """[b]Outer Planets[/b] porta la corsa allo spazio fino al [b]1986[/b] e ai pianeti giganti: Giove con le sue quattro grandi lune, Saturno con Titano ed Encelado, Urano e Nettuno. La si attiva nella schermata «Nuova partita».

[b]Luoghi.[/b] Il sistema esterno si aggiunge al tavolo: Trasferimento ai pianeti esterni, sorvoli e orbite di Giove e Saturno, Orbita di Ganimede e di Titano, sorvoli di Urano e Nettuno, le lune (Io, Europa, Ganimede, Callisto, Titano, Encelado) e i pericoli dei pianeti (Giove, Saturno, Urano, Nettuno), che si esplorano come la Radiazione solare. Le carte Sorvolo di Marte e Sorvolo di Venere sono sostituite da quelle nuove, con la fionda verso Giove e l'aerofrenata. Le carte base Orbita terrestre, Orbita di Marte e Cerere hanno una manovra «Esterno» verso il trasferimento esterno, che ora diventa disponibile.

[b]Missioni.[/b] Si pescano missioni del gioco base e missioni [b]non esplorabili[/b] dei pianeti esterni:
• Facile: 5 facili + 3 non esplorabili (tetto 6 punti)
• Normale: 3 facili, 1 media + 4 non esplorabili (tetto 13 punti)
• Difficile: 3 facili, 2 medie, 1 difficile + 5 non esplorabili (tetto 24 punti)
• Molto difficile: 1 facile, 2 medie, 1 difficile + 6 non esplorabili (nessun tetto)
Le missioni di Outer Planets che valgono più del tetto escono dal gioco. Le [b]missioni esplorabili[/b] stanno in mazzetti accanto ai loro luoghi (Giove, Saturno, le lune): quando un luogo viene rivelato si guarda la lettera greca sulla carta (alfa, beta, gamma) e si pesca a caso una missione del suo mazzetto con la stessa lettera. Quella missione entra in gioco subito, e l'azione che ha rivelato il luogo può già completarla.

[b]Partenza rapida.[/b] Si può cominciare nel 1966: ogni agenzia prende due avanzamenti gratis, senza esiti, fra quelli che non hanno prerequisiti (non Aerofrenata né Razzi Proton). Il programma li offre come «prendi gratis» sulle carte avanzamento.

[b]Nuovi componenti e avanzamenti.[/b] Razzo [b]Proton[/b] (massa 6, spinta 70, $12; serve l'avanzamento Razzi Proton, che si ricerca solo dopo i Razzi Soyuz). Sonda [b]Galileo[/b] (massa 2, $5, serve Rilevamento): una sonda schermata con strumenti avanzati. [b]Carico esploratore[/b] (massa 1, $3, serve Rendezvous). [b]Scienziati[/b] ($5): astronauti che esaminano i campioni. Avanzamento [b]Aerofrenata[/b] (si ricerca solo dopo il Rientro). Nuovi campioni: Io, Europa, Ganimede, Callisto, Titano, Encelado e gli anelli di Saturno."""],
	["20. Outer Planets: manovre", """[b]Fionde gravitazionali.[/b] Le manovre con il simbolo di un pianeta (Giove, Saturno, Urano, Nettuno) sono fionde: si possono fare [b]solo negli anni segnati sul calendario[/b] e durano [b]esattamente[/b] gli anni scritti, né di più né di meno. Il calendario in alto mostra sotto ogni anno i pallini colorati delle fionde disponibili (arancio Giove, giallo Saturno, verde Urano, blu Nettuno):
• Giove: tutti gli anni pari dal 1956 al 1986
• Saturno: 1957, 1960, 1963, 1966, 1969, 1972, 1975, 1978, 1981, 1984
• Urano: 1957, 1962, 1967, 1972, 1977, 1982
• Nettuno: 1958, 1964, 1970, 1976, 1982
Esempio: per arrivare a Saturno nel 1983 serve il sorvolo di Giove nel 1981, quindi il sorvolo di Venere nel 1980, quindi la partenza dall'orbita terrestre nel 1978. Partendo nel 1972 c'è un unico viaggio che tocca Giove, Saturno, Urano e Nettuno: il Grand Tour delle Voyager. Attenzione: in un sorvolo non si aspetta, a fine turno il veicolo si perde; nei luoghi stabili (orbite, trasferimento esterno) si può attendere l'anno giusto.

[b]Più manovre verso lo stesso luogo.[/b] Alcuni luoghi hanno due manovre verso la stessa destinazione, con difficoltà e pericoli diversi (per esempio dal Trasferimento esterno all'Orbita terrestre: difficoltà 9, oppure 1 con l'aerofrenata). Nella finestra della manovra compaiono come due pulsanti distinti.

[b]Aerofrenata.[/b] Sfiorare l'alta atmosfera per frenare. Senza l'avanzamento Aerofrenata il veicolo brucia ed è distrutto. Con l'avanzamento si pesca: successo, nessun danno; fallimento minore, un componente a scelta si danneggia e poi il veicolo affronta l'ingresso in atmosfera (come un rientro); fallimento maggiore, il veicolo è distrutto.

[b]Ordine dei pericoli.[/b] I pericoli si affrontano nell'ordine scritto: per esempio dall'Orbita di Giove a Io si affronta subito il pericolo di Giove, poi si possono aggiungere clessidre, e all'arrivo si affrontano l'atterraggio e Io. Il programma li applica da solo e li elenca nella finestra della manovra."""],
	["21. Outer Planets: luoghi e radiazione", """[b]Radiazione.[/b] Fra i pianeti esterni la radiazione è comune. Oltre alla radiazione solare (che dipende dagli anni di viaggio) ci sono due tipi nuovi, che non dipendono dagli anni:
• [b]un dado per astronauta[/b]: con il numero indicato o meno è inabile;
• [b]un dado per sonda/capsula[/b]: con il numero indicato o meno si danneggia.
Si tira per tutti prima di qualunque altra azione (un medico cura solo dopo). La capsula [b]Aldrin[/b] e la sonda [b]Galileo[/b] sono schermate: riducono di uno il livello di radiazione per sé stesse e per gli occupanti, non per gli altri componenti.

[b]Detriti.[/b] Gli anelli di Saturno possono avere detriti: un dado, e con 1-2 un componente a scelta si danneggia (se nessuno può danneggiarsi, il veicolo è distrutto).

[b]Pericoli di fine anno.[/b] L'Orbita di Giove, Io, Europa e l'Orbita di Saturno hanno un pericolo di fine anno (simbolo della clessidra accanto al pianeta): colpisce ogni veicolo che si trova lì alla fine dell'anno, anche con clessidre. Si risolve dopo aver tolto le clessidre. L'ordine dell'anno diventa: missioni di inizio anno, fondi, turni, riparazioni sulla Terra, sopravvivenza, clessidre, pericoli di fine anno.

[b]Rilevamento col telescopio.[/b] Da alcuni luoghi si possono rilevare anche luoghi non raggiungibili con una sola manovra (simbolo del telescopio): dal Sorvolo di Giove le quattro lune, dall'Orbita di Giove Ganimede, dal Sorvolo di Saturno Titano ed Encelado. Ogni sonda o capsula rileva [b]una sola volta per turno[/b]: è importante nei sorvoli, dove a fine turno parte la manovra automatica.

[b]Cosa si può scoprire.[/b] Oceani sotto il ghiaccio, vulcani, minerali preziosi (campioni da vendere sulla Terra: Io $75, Ganimede $50, Callisto $25), idrocarburi su Titano (rifornimenti), vita su Europa, Titano o Encelado, una forza sconosciuta che distrugge i veicoli su Europa, geyser su Encelado (una Galileo in orbita di Saturno ne raccoglie un campione). Il campione degli anelli di Saturno si raccoglie solo in orbita di Saturno."""],
	["22. Outer Planets: missioni nuove", """[b]Missioni di rilevamento multiplo.[/b] Alcune chiedono di rivelare più luoghi (Grand Tour: Giove, Saturno, Urano e Nettuno; Sistema di Giove: Giove e le quattro lune). Le completa chi rivela l'ultimo luogo della serie, anche se gli altri li hanno rivelati altre agenzie.

[b]Rilevamento avanzato.[/b] Lo completa la prima agenzia che rileva il luogo con una sonda [b]Galileo[/b] integra, anche se il luogo era già stato rivelato. Il programma usa da solo la Galileo, se è a bordo e non ha ancora rilevato in questo turno.

[b]Esploratori.[/b] Serve un veicolo nel luogo fatto soltanto di un carico esploratore integro: se c'è altro a bordo, prima si separa. Poi si «lancia» l'esploratore (pulsante nel pannello del veicolo): il veicolo si scarta e la missione è tua.

[b]Campioni e vita con gli scienziati.[/b] Le missioni che chiedono di portare un campione sulla Terra si completano anche avendo il campione a bordo dello stesso veicolo di uno scienziato in salute, ovunque sia. Lo stesso vale per la vita extraterrestre.

[b]Stazioni.[/b] Stazione gioviana: un astronauta in orbita di Giove, in orbita di Ganimede o su una luna di Giove a inizio anno. Stazione saturniana: in orbita di Saturno, in orbita di Titano, su Titano o su Encelado.

[b]Missioni impossibili.[/b] Una missione esce dal gioco solo quando si dimostra che non si può più fare. La vita extraterrestre è impossibile solo quando tutti i luoghi che potrebbero ospitarla sono stati rivelati senza vita.

[b]Consigli.[/b] Le missioni non esplorabili di rilevamento valgono parecchi punti e costano poco: una sonda con il Rilevamento al sorvolo di Giove nel giusto anno rivela il pianeta e le lune in pochi turni. Pianifica i viaggi con il calendario delle fionde: un anno di ritardo può costare un decennio. Le sonde Galileo resistono meglio alla radiazione di Giove. L'aerofrenata fa risparmiare moltissima spinta, ma solo con l'avanzamento collaudato."""],
	["23. Stations: preparazione e anni", """[b]Stations[/b] si attiva nella schermata «Nuova partita» (anche insieme a Outer Planets). Si gioca fino al [b]1986[/b] e ogni agenzia riceve [b]$30[/b] l'anno invece di $25.

[b]Missioni.[/b] Stations ha un suo mazzo: si pescano missioni facili, medie e difficili secondo la difficoltà scelta (Facile 6+0+0, Normale 6+3+0, Difficile 4+5+3, Molto difficile 1+6+6). Alcune carte esistono in due copie: se escono entrambe, la seconda porta con sé gettoni pari a un decimo dei suoi punti (arrotondato al mezzo punto in su), che prende chi la compie. Chi ha compiuto una copia non può prendere l'altra. In solitario la seconda copia si scarta e se ne pesca un'altra.
In più sono sempre in gioco il [b]Rilievo di vita extraterrestre[/b] (rivelare per primi un luogo con vita) e, dopo di esso, il [b]Campione di vita extraterrestre[/b]; e c'è una missione di [b]occupazione[/b] a caso, che non si compie mai ma dà gettoni a inizio anno a ogni agenzia con un astronauta in quel luogo.

[b]Ogni anno.[/b] A inizio anno: l'idroponica produce cibo, i generatori producono carburante, i meccanici montano gli habitat di superficie; poi i fondi, le missioni di inizio anno e l'occupazione. A fine anno, dopo supporto vitale e cibo, si controlla la [b]salute mentale[/b]: se un veicolo ha un solo astronauta, o più di metà dei posti occupati, si tira un dado per ciascuno e con 1 diventa inabile. Alcuni luoghi hanno pericoli di fine anno.

[b]Astronauti perduti.[/b] Il primo vale -2 punti, il secondo -4, il terzo -6, e così via."""],
	["24. Stations: componenti nuovi", """[b]Cibo, medicinali, ricambi.[/b] Sostituiscono i rifornimenti. Un'unità di cibo nutre fino a cinque astronauti a fine anno (non sulla Terra). Il medico spende un medicinale per curare tutti gli altri a bordo, gratis se c'è un [b]modulo medico[/b]. Il meccanico spende un ricambio per riparare tutto il veicolo.

[b]Razzi riutilizzabili.[/b] Con l'avanzamento Space Shuttle si comprano lo [b]Shuttle[/b] (spinta 75, consuma un serbatoio grande) e il [b]Daedalus[/b] (spinta 22, consuma un serbatoio piccolo). Riuscendo non si staccano: consumano un serbatoio. Con un fallimento minore si danneggiano e il serbatoio resta; con un maggiore esplodono. Ognuno si accende una volta per manovra. Lo Shuttle è anche una capsula da 6 posti con scudo termico.

[b]Habitat.[/b] Richiedono Sintesi. L'[b]habitat spaziale[/b] (20 posti) funziona ovunque ma brucia in atmosfera. L'[b]habitat di superficie[/b] arriva in parti: a inizio anno, su un corpo celeste con un meccanico in salute, si monta e non si sposta più. Gli habitat sono capsule, sono schermati del tutto dalla radiazione e valgono come «ritorno» per le missioni con equipaggio.

[b]Idroponica e generatori.[/b] A inizio anno ogni modulo idroponico con un astronauta in salute pesca da Sintesi: successo = un cibo, maggiore = guasto. Un generatore in un luogo con CO2 (la Terra, Marte, a volte Venere) fa allo stesso modo un serbatoio piccolo.

[b]Modulo scientifico ed esperimenti.[/b] Con un astronauta (uno scienziato, se c'è anche Outer Planets), un modulo scientifico e un esperimento pronto, nel luogo giusto si compie l'esperimento (pulsante nel pannello del veicolo); riportato sulla Terra completa la missione di esperimento."""],
	["25. Stations: luoghi e caratteristiche", """[b]Ciclatore Marte-Terra.[/b] Due luoghi nuovi: ci si entra con propulsione dall'orbita terrestre o marziana, poi una manovra automatica di tre anni porta il veicolo dall'uno all'altro, avanti e indietro, senza carburante.

[b]Radiazione.[/b] La carta della radiazione solare può arrivare al livello 3, che colpisce anche sonde e capsule. La capsula Aldrin scherma di un livello; gli habitat del tutto.

[b]Caratteristiche.[/b] Molti luoghi hanno un mazzetto di caratteristiche. La carta del luogo dice quante ne possono essere presenti. Quando un veicolo con una sonda o capsula funzionante arriva con una manovra in un luogo [b]già rivelato[/b] che ha posto, può esplorare: si pesca una caratteristica (due con un pilota nel luogo, se ne tiene una). Ci sono condizioni locali (restano sul luogo: minerali che fanno valere i campioni, vita, cibo, grotte, polvere che distrugge il veicolo, terreno accidentato), punti (la carta va a chi l'ha scoperta) e reperti da raccogliere (meteoriti da vendere sulla Terra, un possibile fossile, un relitto, un oggetto alieno).

[b]Rover.[/b] L'avanzamento costa $3 e ha cinque esiti. Un veicolo fatto solo di un rover può esplorare senza manovre una volta l'anno: si pescano due esiti; con due successi scopre una caratteristica, con un fallimento maggiore si guasta (e una volta riparato può riprovare)."""],
	["26. Stations: imprese congiunte", """Le [b]imprese congiunte[/b] (ESA, IRI, OLA, USC) sono agenzie formate da più agenzie che si dividono [b]dieci quote[/b]. Non ci sono nel solitario.

[b]Formarne una.[/b] Nel tuo turno paghi $10 (pulsante «Forma impresa» nel pannello della tua agenzia) e dividi le dieci quote con almeno un'altra agenzia, che deve accettare.

[b]Usarla.[/b] L'impresa non ha turni propri né fondi annui (e non perde i soldi che avanzano). Nel tuo turno, se hai una quota, puoi usare i suoi soldi, componenti e veicoli (pulsante «Agisci» con il suo nome). Gli esiti si pescano dai [b]tuoi[/b] avanzamenti. Un'impresa non può ricercare né possedere quote di altre imprese.

[b]Commercio.[/b] Con Stations commerciano solo le imprese e le agenzie che hanno una quota di un'impresa: solo fra loro si regalano soldi e componenti. Una quota si vende alla banca, o si compra dalla banca, per $1 a punto dell'impresa (per difetto); a zero punti la banca non compra.

[b]Missioni.[/b] Quando un'impresa compie una missione nessuno riceve i $10. Un'impresa non può prendere una missione doppia se qualcuno ne ha già compiuta l'altra copia.

[b]Scioglimento e fine.[/b] Chi possiede tutte le quote scioglie l'impresa e ne prende tutto; se le ha tutte la banca, tutto va perso. A fine partita i punti di ogni impresa si dividono fra gli azionisti, un decimo per quota (i decimi non si arrotondano).

[b]Nella versione digitale.[/b] Gli azionisti del computer non mettono mai il veto sulle azioni con i beni dell'impresa, e accettano di entrare in un'impresa se ricevono almeno tre quote."""],
	["27. Note sulla versione digitale", """• Il programma tiene segreti gli esiti sugli avanzamenti: vedi solo quanti sono, come nel gioco da tavolo.
• Le carte dei luoghi esplorati da un solo giocatore restano coperte sul tavolo finché non vengono rivelate; chi le ha viste le ritrova descritte toccando il luogo (se gioca da solo su questo schermo, o sul proprio telefono).
• Gli astronauti si comprano scegliendo la specialità; il nome è quello di una carta originale.
• Negli ingressi in atmosfera il programma sistema da solo gli astronauti nelle capsule con lo scudo termico (la scelta migliore). Nel supporto vitale i sopravvissuti occupano i posti delle capsule che hanno funzionato.
• La cooperazione è limitata al regalo di soldi e componenti; la condivisione delle ricerche e il collaudo completo del Rendezvous non sono ancora disponibili.
• Il pianificatore e il pulsante «Suggerisci» nella manovra fanno i conti per te, ma la scelta resta tua.
• Partite online: chi crea la stanza tiene la partita; i telefoni (QR code) mostrano agenzia, veicoli e scelte, la TV il tavolo. Le partite si salvano da sole (anche su Firebase)."""],
]

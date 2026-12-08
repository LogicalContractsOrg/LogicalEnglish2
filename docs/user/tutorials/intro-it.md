# Introduzione all'Italiano Logico

*Tipo: tutorial · Pubblico: principianti, spesso giuristi o funzionari della pubblica amministrazione · Stato: aggiornato (verificato il 2026-12-08)*

L'**Italiano Logico** è la versione italiana del Logical English (LE), un
linguaggio in cui si scrivono le regole come compaiono in una legge, in un
regolamento o in un contratto, ma in una forma che il computer sa eseguire.
È italiano comune, con un numero ridotto di forme di frase. Scritte le
regole, si chiede al sistema che cosa dicono di un caso concreto: il sistema
risponde e, per ogni risposta, mostra da quali regole e da quali fatti
discende.

In questo tutorial leggiamo un programma già pronto, una parte della legge
britannica sulla cittadinanza, e poi ne scriviamo uno nostro, una versione
molto semplificata del bonus asilo nido. Lungo la strada incontriamo il
modello, il fatto, la regola, lo scenario e l'interrogazione; vediamo come si
legge la spiegazione di una risposta, come si descrive un caso proprio e come
si chiede al sistema di controllare, ogni volta che il programma cambia, che
le risposte siano ancora quelle attese. Non serve saper programmare, e non
serve installare nulla: tutto si fa nel browser, su
**<https://le2.logicalcontracts.com>**.

L'Italiano Logico è per ora una **bozza**: le parole chiave sono state
tradotte prima da una macchina e sono ancora in revisione, i programmi di
esempio in italiano sono due e gli assistenti del sistema seguono istruzioni
scritte in inglese. Alcune costruzioni dell'italiano non sono ancora lette
come ci si aspetterebbe; la sezione 9 le raccoglie.

## Indice

- [1. I menu in italiano](#1-i-menu-in-italiano)
- [2. Aprire il programma `cittadinanza`](#2-aprire-il-programma-cittadinanza)
- [3. Leggere il programma](#3-leggere-il-programma)
- [4. Fare un'interrogazione](#4-fare-uninterrogazione)
- [5. Leggere la spiegazione](#5-leggere-la-spiegazione)
- [6. Uno scenario tuo](#6-uno-scenario-tuo)
- [7. I test: dire che cosa ci si aspetta](#7-i-test-dire-che-cosa-ci-si-aspetta)
- [8. Un programma tuo: il bonus asilo nido](#8-un-programma-tuo-il-bonus-asilo-nido)
- [9. Attenzione all'italiano](#9-attenzione-allitaliano)
- [10. Dove andare dopo](#10-dove-andare-dopo)

---

## 1. I menu in italiano

L'editor, la pagina web in cui si scrivono e si eseguono i programmi, ha due
lingue indipendenti: quella dei menu, dei pulsanti e dei messaggi, e quella
del programma aperto. La lingua del programma la stabilisce la prima frase
del programma stesso (sezione 3); quella dei menu si sceglie nell'editor.

La prima volta, l'editor usa la lingua preferita del browser. Se il tuo
browser è in italiano, i menu sono già in italiano e puoi passare alla
sezione 2. Altrimenti segui questi passi:

1. Apri <https://le2.logicalcontracts.com> e fai clic su un esempio qualsiasi,
   in modo che compaia l'editor.
2. Nella barra dei menu, apri il menu **Misc**.
3. Porta il puntatore del mouse su **Language**.
4. Nell'elenco che si apre accanto, seleziona **Italiano**.

La pagina si ricarica e i menu si chiamano ora **File**, **Modifica**,
**Varie** e **Aiuto**. Il browser ricorda la scelta per la visita successiva;
per cambiarla di nuovo il percorso è **Varie ▸ Lingua**.

In questo tutorial i nomi in **grassetto** sono quelli che compaiono sullo
schermo, con i menu in italiano; le parole del programma sono invece scritte
`così`.

## 2. Aprire il programma `cittadinanza`

Il server conserva molti programmi di esempio. Quelli in Italiano Logico
stanno nella cartella `it`. Per aprire il primo:

1. Apri il menu **File**.
2. Seleziona **Apri esempio dal server...**.
3. Nella finestra che si apre, scrivi `cittadinanza` nella casella del filtro.
4. Seleziona `it/cittadinanza` e aprilo.

Il programma compare al centro dell'editor, con le parole chiave colorate.
Quello che hai aperto è una copia: le modifiche che fai non toccano il file
del server.

C'è anche un'altra strada. La pagina iniziale dell'editor ha una riga
**Altre lingue**, che porta a
<https://le2.logicalcontracts.com/multilingual?lang=it>: questa pagina mostra
soltanto gli esempi in Italiano Logico, e un clic su uno di essi lo apre
nell'editor.

## 3. Leggere il programma

Ecco il programma completo. È la traduzione italiana dell'esempio classico
del Logical English sull'acquisto della cittadinanza britannica per nascita:

<!-- from: examples/it/cittadinanza.le -->
```le
% Traduzione italiana dell'esempio classico di cittadinanza britannica (Italiano Logico).
il linguaggio obiettivo è: prolog.

i modelli sono:
*una persona* acquisisce la cittadinanza britannica in *una data*.
*una persona* nasce in *un luogo* in *una data*,
*una data* è posteriore alla data di riferimento,
*una persona* è la madre di *una persona*,
*una persona* è il padre di *una persona*,
*una persona* è cittadina britannica in *una data*,
*una persona* è residente nel Regno Unito in *una data*,
*una persona* dice che *una frase*,
*una persona* è qualificata per determinare la paternità.

la base di conoscenza cittadinanza include:

una persona acquisisce la cittadinanza britannica in una data
se la persona nasce in il Regno Unito in la data
	e la data è posteriore alla data di riferimento
	e una altra persona è la madre di la persona
    	o la altra persona è il padre di la persona
	e la altra persona è cittadina britannica in la data
    	o la altra persona è residente nel Regno Unito in la data.

una persona è il padre di una altra persona
se una terza persona dice
    che la persona è il padre di la altra persona
    e la terza persona è qualificata per determinare la paternità.

scenario alice è:
    John nasce in il Regno Unito in 2021-10-09.
	2021-10-09 è posteriore alla data di riferimento.
	Alice è la madre di John.
	Alice è cittadina britannica in 2021-10-09.
    uno attende risposte ["John acquisisce la cittadinanza britannica in 2021-10-09"].

scenario harry è:
	John nasce in il Regno Unito in 2021-10-09.
	2021-10-09 è posteriore alla data di riferimento.
	Harry dice che Harry è il padre di John.
	Harry è qualificata per determinare la paternità.
	Harry è residente nel Regno Unito in 2021-10-09.
    uno attende risposte ["John acquisisce la cittadinanza britannica in 2021-10-09"].

interrogazione uno è:
    quale persona acquisisce la cittadinanza britannica in quale data.
```

Le righe che cominciano con `%` sono commenti, che il sistema ignora. Il
resto lo leggiamo un pezzo alla volta.

### La prima frase

`il linguaggio obiettivo è: prolog.` dice all'editor due cose: che il
programma è scritto in Italiano Logico (lo rivelano le parole
`il linguaggio obiettivo è`) e che va eseguito con il motore di ragionamento
abituale (`prolog`). Senza questa frase l'editor legge il programma come se
fosse in inglese, e nulla del resto avrebbe senso.

### I modelli

Prima di usare una frase, il programma ne dichiara la forma. Ogni forma si
chiama **modello**, e i modelli stanno dopo `i modelli sono:`:

<!-- from: examples/it/cittadinanza.le lines 5-8 -->
```le
*una persona* acquisisce la cittadinanza britannica in *una data*.
*una persona* nasce in *un luogo* in *una data*,
*una data* è posteriore alla data di riferimento,
*una persona* è la madre di *una persona*,
```

Le parti tra asterischi sono gli spazi che cambiano da una frase all'altra; il
nome dentro ciascuno (`persona`, `luogo`, `data`) dice che tipo di cosa ci va.
Le altre parole (`acquisisce la cittadinanza britannica in`, `è la madre di`)
sono fisse, ed è da queste che il sistema riconosce a quale modello appartiene
una frase. Con il modello `*una persona* è la madre di *una persona*`, il
sistema accetta il fatto `Alice è la madre di John` e la domanda
`quale persona è la madre di quale persona`.

Il modello `*una persona* dice che *una frase*` ha uno spazio per una frase
intera e non per una cosa: permette di scrivere
`Harry dice che Harry è il padre di John`.

### I fatti

Un **fatto** è una frase che segue un modello e finisce con un punto. In
questo programma i fatti stanno negli scenari:

<!-- from: examples/it/cittadinanza.le lines 31-34 -->
```le
    John nasce in il Regno Unito in 2021-10-09.
	2021-10-09 è posteriore alla data di riferimento.
	Alice è la madre di John.
	Alice è cittadina britannica in 2021-10-09.
```

`John`, `Alice` e `il Regno Unito` sono **costanti**, cioè nomi di cose
precise. Le date si scrivono sempre con l'anno davanti: `2021-10-09` è il 9
ottobre 2021. Nota `in il Regno Unito`, scritto senza la preposizione
articolata `nel`: il perché è nella sezione 9.

### Le regole

Una **regola** dice che una conclusione è vera se lo sono certe condizioni. La
conclusione viene prima, le condizioni dopo `se`:

<!-- from: examples/it/cittadinanza.le lines 17-23 -->
```le
una persona acquisisce la cittadinanza britannica in una data
se la persona nasce in il Regno Unito in la data
	e la data è posteriore alla data di riferimento
	e una altra persona è la madre di la persona
    	o la altra persona è il padre di la persona
	e la altra persona è cittadina britannica in la data
    	o la altra persona è residente nel Regno Unito in la data.
```

Gli articoli contano. `una persona` introduce una **variabile**, un posto che
qualunque persona può occupare; `la persona`, più avanti, rimanda alla stessa
persona. Allo stesso modo `una altra persona` introduce una seconda variabile
e `la altra persona` torna su di essa. In tutta la regola, le stesse parole
indicano la stessa cosa. (Il programma scrive `una altra` e `la altra`; si
può scrivere anche `un'altra` e `l'altra`, come spiega la sezione 9.)

Anche il rientro delle righe ha un significato. Ogni riga che comincia con `o`
è più rientrata di quella sopra ed è un'alternativa a quella riga: l'altra
persona deve essere la madre *o* il padre, e deve essere cittadina britannica
*o* residente nel Regno Unito. Letta ad alta voce, la regola dice: una persona
acquisisce la cittadinanza britannica in una data se in quella data nasce nel
Regno Unito, se la data è posteriore alla data di riferimento della legge, e
se la madre o il padre è cittadino britannico o residente nel Regno Unito in
quella data.

La seconda regola dice quando qualcuno è il padre di qualcuno: quando lo dice
una terza persona qualificata a stabilirlo.

Le regole stanno dopo `la base di conoscenza cittadinanza include:`. La
**base di conoscenza** è l'insieme delle regole del programma, e
`cittadinanza` è il suo nome.

### Gli scenari e l'interrogazione

Uno **scenario** è un insieme di fatti con un nome: descrive un caso. Questo
programma ne ha due, `alice` e `harry`. Nel primo la madre di John è
cittadina britannica; nel secondo Harry dichiara di essere il padre di John,
è qualificato a stabilirlo ed è residente nel Regno Unito.

Un'**interrogazione** è la domanda che si fa al programma:

<!-- from: examples/it/cittadinanza.le lines 45-46 -->
```le
interrogazione uno è:
    quale persona acquisisce la cittadinanza britannica in quale data.
```

`quale persona` e `quale data` sono i vuoti che il sistema deve riempire.
L'ultima riga di ogni scenario, quella che comincia con
`uno attende risposte`, è un test: ne parliamo nella sezione 7.

## 4. Fare un'interrogazione

Le interrogazioni si fanno nella scheda **Interrogazione**, nella parte bassa
dell'editor.

1. Nell'elenco **Scenario:**, seleziona `alice`.
2. Nell'elenco **Interrogazione:**, seleziona la voce che comincia con
   `quale persona acquisisce`.
3. Fai clic sul pulsante **Interrogazione**.

A sinistra, sotto **Risposte**, compare una risposta:

- *John acquisisce la cittadinanza britannica in 2021-10-09*

Prova anche lo scenario `harry`: la risposta è la stessa, ma ci si arriva per
un'altra strada, perché qui il genitore non è cittadino britannico ma è
residente nel Regno Unito, e tanto basta.

Se il programma contiene un errore, l'interrogazione non parte: cerca prima le
righe sottolineate in rosso nel testo. Se un'interrogazione impiega troppo
tempo, il pulsante **Interrompi** la ferma.

L'indirizzo in cima al browser contiene ora l'esempio, lo scenario e
l'interrogazione: chi lo riceve vede la stessa interrogazione.

## 5. Leggere la spiegazione

Dopo un'interrogazione, la prima risposta è già selezionata e il riquadro
**Spiegazione**, a destra, mostra perché è vera. Per lo scenario `alice` la
spiegazione è un albero, con la risposta in cima e sotto le quattro condizioni
della regola che si sono verificate:

- *John acquisisce la cittadinanza britannica in 2021-10-09*
  - *John nasce in il Regno Unito in 2021-10-09*
  - *2021-10-09 è posteriore alla data di riferimento*
  - *Alice è la madre di John*
  - *Alice è cittadina britannica in 2021-10-09*

Ogni riga corrisponde a una condizione, e il colore dice che cosa ne ha
concluso il sistema: verde quando l'ha dimostrata, rosso quando non è
riuscito a dimostrarla. Qui tutte le righe sono verdi. Delle alternative
scritte con `o`, l'albero mostra soltanto quella che si è verificata: la
madre e non il padre, la cittadinanza e non la residenza.

Per vedere da dove viene una riga:

1. Fai clic su una riga dell'albero.

L'editor salta alla regola o al fatto che l'ha prodotta e la evidenzia. I
pulsanti `−` e `+` chiudono e aprono i rami dell'albero. Con il tasto destro
del mouse sull'albero, la voce **Copia spiegazione** copia la spiegazione come
testo, pronta da incollare in un documento.

Vale la pena guardare anche la spiegazione dello scenario `harry`. L'albero ha
due piani: Harry è il padre di John perché lo dice ed è qualificato a
stabilirlo, e John acquisisce la cittadinanza perché il padre è residente nel
Regno Unito:

- *John acquisisce la cittadinanza britannica in 2021-10-09*
  - *John nasce in il Regno Unito in 2021-10-09*
  - *2021-10-09 è posteriore alla data di riferimento*
  - *Harry è il padre di John*
    - *Harry dice che Harry è il padre di John*
    - *Harry è qualificata per determinare la paternità*
  - *Harry è residente nel Regno Unito in 2021-10-09*

## 6. Uno scenario tuo

Finora abbiamo usato i casi che accompagnano il programma. Adesso ne scriviamo
due: quello di Marco, la cui madre Giulia risiede nel Regno Unito, e lo stesso
caso senza la residenza.

1. Nell'editor, metti il cursore sulla riga vuota prima di
   `interrogazione uno è:`.
2. Scrivi i due scenari qui sotto.
3. Nella scheda **Interrogazione**, apri l'elenco **Scenario:**, che ora
   comprende anche `giulia` e `senza_legame`.
4. Seleziona `giulia` e fai clic su **Interrogazione**.

```le
scenario giulia è:
    Marco nasce in il Regno Unito in 2023-05-02.
    2023-05-02 è posteriore alla data di riferimento.
    Giulia è la madre di Marco.
    Giulia è residente nel Regno Unito in 2023-05-02.
    uno attende risposte ["Marco acquisisce la cittadinanza britannica in 2023-05-02"].

scenario senza_legame è:
    Marco nasce in il Regno Unito in 2023-05-02.
    2023-05-02 è posteriore alla data di riferimento.
    Giulia è la madre di Marco.
    uno attende risposte [].
```

Lo scenario `giulia` dà la risposta *Marco acquisisce la cittadinanza
britannica in 2023-05-02*.

Seleziona ora `senza_legame` e fai di nuovo clic su **Interrogazione**. In
questo scenario Giulia è la madre di Marco, ma non è cittadina britannica né
residente nel Regno Unito, e nessun fatto dice chi sia il padre. L'elenco
delle risposte mostra **Nessuna risposta (falso)**, e il riquadro
**Spiegazione** mostra perché l'interrogazione non è riuscita: in verde le
condizioni verificate (Marco nasce nel Regno Unito, Giulia è la madre di
Marco), in rosso quelle mancanti (*Giulia è cittadina britannica in
2023-05-02*, *Giulia è residente nel Regno Unito in 2023-05-02* e
*una persona è il padre di Marco*).

Uno scenario è il modo più semplice per chiedersi "e se?": si copia uno
scenario, si cambia un fatto e si confronta la risposta.

## 7. I test: dire che cosa ci si aspetta

I due scenari della sezione precedente finiscono con una riga come questa:

```le
    uno attende risposte ["Marco acquisisce la cittadinanza britannica in 2023-05-02"].
```

Questa riga è un **test**. Dice che, in questo scenario, l'interrogazione `uno`
deve dare esattamente queste risposte, scritte tra virgolette e separate da
virgole dentro le parentesi quadre. `uno attende risposte []` dice invece che
l'interrogazione non deve dare alcuna risposta, come nello scenario
`senza_legame`.

Per eseguire tutti i test del programma in una volta:

1. Apri il menu **Varie**.
2. Seleziona **Eseguire i Test del Programma…**.

Si apre una finestra intitolata **Test di** seguito dal nome del file. Con i
due scenari che hai aggiunto, i quattro test del programma sono superati. Una
tabella ha una riga per ogni test, con le colonne **Scenario**,
**Interrogazione**, **Atteso** e **Ottenuto**, e un segno verde accanto a ogni
test superato.

Per vedere un test che fallisce, cambia nello scenario `giulia` la data attesa
da `2023-05-02` a `2023-05-03` ed esegui di nuovo i test. La riga di `giulia`
ha ora un segno rosso: in **Atteso** c'è la data che hai scritto, in
**Ottenuto** quella che il programma ha dato. Un clic sulla riga seleziona lo
scenario e l'interrogazione nella scheda **Interrogazione**, così puoi
guardarne la spiegazione. Alla fine rimetti la data giusta.

I test sono ciò che permette di modificare un programma con fiducia: quando
correggi una regola, basta eseguirli per sapere se un caso che prima era
giusto ha smesso di esserlo.

## 8. Un programma tuo: il bonus asilo nido

Ora scriviamo un programma da zero, su una regola dell'amministrazione
italiana: il bonus asilo nido. Le soglie e gli importi sono quelli introdotti
dalla legge di bilancio 2020, ma la regola è molto semplificata: non tiene
conto, per esempio, di chi non presenta l'ISEE (l'Indicatore della Situazione
Economica Equivalente), delle rette effettivamente pagate né delle modifiche
degli anni successivi. Serve a imparare la lingua, non a calcolare un bonus
vero.

In parole, la regola è questa: un genitore che ha a carico un figlio iscritto
all'asilo nido riceve 3000 euro se il suo ISEE non supera 25.000 euro, 2500
euro se lo supera ma non supera 40.000 euro, e 1500 euro oltre questa soglia.

1. Apri il menu **File** e seleziona **Nuovo**.

   L'editor apre una nuova scheda che contiene già la prima frase:

   ```
   il linguaggio obiettivo è: prolog.
   ```

2. Sotto quella frase, scrivi il resto del programma. Il riquadro qui sotto
   mostra il programma intero, a partire dalla prima frase che c'è già.

<!-- from: examples/it/bonus_asilo_nido.le lines 3-45 -->
```le
il linguaggio obiettivo è: prolog.

i modelli sono:
*un genitore* riceve *un importo* euro di bonus asilo nido per *un figlio*.
*un genitore* ha a carico *un figlio*,
*un figlio* frequenta l'asilo nido,
*un genitore* dichiara un ISEE di *un importo*.

la base di conoscenza bonus_asilo_nido include:

un genitore riceve 3000 euro di bonus asilo nido per un figlio
se il genitore ha a carico il figlio
    e il figlio frequenta l'asilo nido
    e il genitore dichiara un ISEE di un importo
    e l'importo è inferiore o uguale a 25000.

un genitore riceve 2500 euro di bonus asilo nido per un figlio
se il genitore ha a carico il figlio
    e il figlio frequenta l'asilo nido
    e il genitore dichiara un ISEE di un importo
    e l'importo è superiore a 25000
    e l'importo è inferiore o uguale a 40000.

un genitore riceve 1500 euro di bonus asilo nido per un figlio
se il genitore ha a carico il figlio
    e il figlio frequenta l'asilo nido
    e il genitore dichiara un ISEE di un importo
    e l'importo è superiore a 40000.

interrogazione uno è:
    quale genitore riceve quale importo euro di bonus asilo nido per quale figlio.

scenario maria è:
    Maria ha a carico Luca.
    Luca frequenta l'asilo nido.
    Maria dichiara un ISEE di 18.500,50.
    uno attende risposte ["Maria riceve 3000 euro di bonus asilo nido per Luca"].

scenario paolo è:
    Paolo ha a carico Sara.
    Sara frequenta l'asilo nido.
    Paolo dichiara un ISEE di 32000.
    uno attende risposte ["Paolo riceve 2500 euro di bonus asilo nido per Sara"].
```

3. Nella scheda **Interrogazione**, seleziona lo scenario `maria` e
   l'interrogazione `uno`, poi fai clic su **Interrogazione**.

Sotto **Risposte** compare *Maria riceve 3000 euro di bonus asilo nido per
Luca*, e la spiegazione mostra le quattro condizioni della prima regola:

- *Maria riceve 3000 euro di bonus asilo nido per Luca*
  - *Maria ha a carico Luca*
  - *Luca frequenta l'asilo nido*
  - *Maria dichiara un ISEE di 18500,5*
  - *18500,5 è inferiore o uguale a 25000*

Qualche osservazione su quello che hai scritto.

- Ci sono tre regole con la stessa conclusione, una per fascia di ISEE. Il
  sistema le prova tutte e tiene quelle le cui condizioni si verificano;
  poiché le fasce non si sovrappongono, ogni caso riceve un solo importo.
- `è inferiore o uguale a` e `è superiore a` non compaiono tra i modelli del
  programma: sono frasi che il sistema conosce già, per confrontare numeri.
  Ce ne sono altre per le date, come `è posteriore a` e `è anteriore a`.
- In `l'importo`, l'apostrofo fa il lavoro dell'articolo: `l'importo` rimanda
  a `un importo`, come `il genitore` rimanda a `un genitore`.
- `18.500,50` è scritto all'italiana, con il punto per le migliaia e la
  virgola per i decimali. La spiegazione mostra lo stesso numero come
  `18500,5`, senza il punto delle migliaia e senza lo zero finale.
- I modelli sono scritti in modo da non dipendere dal genere: `ha a carico` e
  `frequenta` valgono per Luca come per Sara. Un modello come
  `*un figlio* è iscritto all'asilo nido` costringerebbe a scrivere
  `Sara è iscritto`, perché le parole fisse di un modello non si accordano.

Ora aggiungi un caso per la terza fascia e un caso senza asilo nido.

4. In fondo al programma, scrivi questi due scenari:

<!-- from: examples/it/bonus_asilo_nido.le lines 47-56 -->
```le
scenario chiara è:
    Chiara ha a carico Nicola.
    Nicola frequenta l'asilo nido.
    Chiara dichiara un ISEE di 45000.
    uno attende risposte ["Chiara riceve 1500 euro di bonus asilo nido per Nicola"].

scenario senza_asilo è:
    Chiara ha a carico Nicola.
    Chiara dichiara un ISEE di 45000.
    uno attende risposte [].
```

5. Apri il menu **Varie** e seleziona **Eseguire i Test del Programma…**.

Tutti e quattro i test sono superati. Nello scenario `senza_asilo`
l'interrogazione non dà risposte, e la spiegazione mostra, per ciascuna delle
tre regole, la condizione che manca: *Nicola frequenta l'asilo nido*, in
rosso.

6. Se vuoi conservare il programma, seleziona **File ▸ Salva come...**.

Lo stesso programma, con i suoi quattro scenari, è anche tra gli esempi del
server con il nome `it/bonus_asilo_nido`, e i suoi test fanno parte della
batteria di prove del sistema.

## 9. Attenzione all'italiano

L'Italiano Logico legge l'italiano con alcuni limiti che conviene conoscere
dall'inizio.

**Le elisioni.** Il sistema scioglie gli apostrofi più comuni prima di leggere
una frase: `l'` diventa `lo`, `un'` diventa `una`, `d'` diventa `di`, e
`dell'`, `all'`, `dall'`, `nell'`, `sull'` diventano `dello`, `allo`,
`dallo`, `nello`, `sullo`; `quest'`, `quell'` e `c'` diventano `questa`,
`quello` e `ci`. Le due forme sono quindi la stessa frase: si può scrivere
`l'importo` o `lo importo`, `un'altra persona` o `una altra persona`, e un
modello con `all'asilo nido` accetta anche un fatto scritto
`allo asilo nido`. Risposte e spiegazioni mostrano di nuovo la forma con
l'apostrofo.

**Le preposizioni articolate.** `nel`, `del`, `al`, `dal`, `sul` e le altre
non vengono sciolte: per il sistema `nel` è una parola a sé, non `in il`. Va
bene finché la preposizione articolata sta tra le parole fisse di un modello,
come in `*una persona* è residente nel Regno Unito in *una data*`. Diventa un
problema quando la preposizione sta in un modello e l'articolo appartiene al
nome che riempie lo spazio. Il modello `*una persona* nasce in *un luogo* in
*una data*` ha la preposizione `in` prima dello spazio del luogo, e la
costante è `il Regno Unito`; perciò un fatto deve dire
`Marco nasce in il Regno Unito in 2023-05-02`. Il fatto
`Marco nasce nel Regno Unito in 2023-05-02` non corrisponde al modello: il
sistema lo segnala con un messaggio che comincia con `Manca un modello per`,
e lo scenario resta senza quel fatto. Lo stesso accade con `all'` davanti a
un nome proprio (`nasce all'Aquila`), e in quel caso il sistema non sempre lo
segnala: un test con la risposta attesa è il modo più sicuro per accorgersene.
Per evitare il problema, scegli parole fisse che non chiedano un articolo
davanti allo spazio (`nasce a *un luogo*` con la costante `Londra`), oppure
accetta la forma sciolta `in il`.

**Le date.** Le date si scrivono sempre con l'anno davanti, `2026-12-08`.
`in 2021-10-09` non è un italiano elegante; un modello può dire
`in data *una data*` (per esempio
`*una persona* nasce a *un luogo* in data *una data*`), che si legge come un
atto amministrativo.

**I numeri.** La virgola separa i decimali e il punto le migliaia: `1,5` è
uno e mezzo, `1.234.567` è più di un milione. In un elenco, scrivi uno spazio
dopo ogni virgola, `[1, 5]`, perché l'editor non la prenda per una virgola
decimale.

**Il genere e il numero.** Le parole fisse di un modello non si accordano al
nome che riempie lo spazio. Nel programma `cittadinanza` il modello dice
`è qualificata per determinare la paternità`, e il fatto su Harry deve quindi
dire `Harry è qualificata`. Quando è possibile, scegli parole che valgano per
tutti (`ha a carico`, `frequenta`, `dichiara`).

**Due spazi di seguito.** Un modello non può avere due spazi uno accanto
all'altro, in nessuna lingua: tra `*una persona*` e `*una cosa*` deve esserci
almeno una parola fissa.

## 10. Dove andare dopo

Per cercare una costruzione mentre scrivi, il
[Riferimento dell'Italiano Logico](../reference/language.it.md) le descrive
una per una, con le stesse sezioni numerate del riferimento inglese. La
guida [Logical English in other languages](../guide/languages.md), in
inglese, confronta le parole chiave delle sei lingue e spiega come scegliere
la lingua dei menu e quella di un programma.

Il tutorial inglese, [A Gentle Introduction to Logical English
2](intro-to-le/intro-to-le.md), va molto più lontano: le domande "e se?" con
le **Variazioni di scenario**, le supposizioni, la domanda "perché no?", le
citazioni delle fonti, il **Gioco della Prova** e le schermate per gli utenti
di un programma. Gli esempi di quel tutorial sono in inglese; per scrivere le
stesse costruzioni in italiano, la tabella delle parole chiave della guida
sulle lingue e il riferimento italiano danno, per ognuna, la forma
dell'Italiano Logico.

I due programmi in italiano si trovano anche nel repository pubblico, in
[`examples/it/`](https://github.com/LogicalContractsOrg/LogicalEnglish2/tree/main/examples/it).

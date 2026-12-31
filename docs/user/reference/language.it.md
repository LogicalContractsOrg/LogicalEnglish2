# Riferimento dell'Italiano Logico

*Tipo: riferimento · Pubblico: utenti, sviluppatori, assistenti (letto per intero dalle funzioni che usano un modello linguistico) · Stato: aggiornato (verificato il 2026-12-20)*

Questo documento descrive le costruzioni del Logical English (LE) nella sua versione
italiana, l'**Italiano Logico**. Una costruzione è una forma di frase o di sezione del
linguaggio. L'elenco è quello delle costruzioni che `le_grammar.pl`, la parte del
software che legge un programma LE, accetta in italiano, con le parole di
`i18n/keywords.csv` (le parole chiave) e di `i18n/system_templates.csv` (i modelli di
sistema). Un programma dichiara la propria lingua nella **prima frase**:
`il linguaggio obiettivo è: prolog.`

L'Italiano Logico è per ora una **bozza** (`i18n/languages.csv`): le parole chiave sono
state tradotte prima da una macchina e sono ancora in revisione, e gli esempi in
italiano sono pochi (`examples/it/`). Alcune costruzioni non funzionano ancora in
italiano; ogni sezione interessata lo dice in una frase, nella forma «Non ancora
disponibile in Italiano Logico: …». Sono le risorse scritte
in inglese, cioè le librerie, le ontologie e la libreria dei precedenti (§14, §14.2,
§14.6, §17.8).

Le sezioni hanno gli stessi numeri di quelle del riferimento inglese,
[language.md](language.md): un rimando «§» in un messaggio del verificatore vale per
entrambi. Ciò che è proprio dell'italiano (elisioni e preposizioni articolate, accordo
delle parole fisse, numeri, date, articoli nei nomi) è raccolto alla fine, nel §18, che
non ha un corrispondente inglese. Gli esempi sono stati controllati dal sistema: ogni
programma completo si carica senza errori, e le risposte riportate sono quelle che dà.
Il tutorial corrispondente è l'[Introduzione all'Italiano Logico](../tutorials/intro-it.md);
la guida [Logical English in other languages](../guide/languages.md), in inglese,
confronta le parole chiave delle sei lingue.

## Indice
- [Riferimento dell'Italiano Logico](#riferimento-dellitaliano-logico)
  - [Indice](#indice)
  - [1. Le sezioni di un programma](#1-le-sezioni-di-un-programma)
  - [2. Modelli](#2-modelli)
    - [2.1 Aggiunte a un modello (dopo `;`)](#21-aggiunte-a-un-modello-dopo-)
      - [2.1.1 `; opposto: <modello>`](#211--opposto-modello)
      - [2.1.2 `; sinonimo <modello>`](#212--sinonimo-modello)
      - [2.1.3 `; preposizionale`](#213--preposizionale)
      - [2.1.4 `; assumibile`](#214--assumibile)
      - [2.1.5 `; indefinito`](#215--indefinito)
      - [2.1.6 `; giudicato`](#216--giudicato)
      - [2.1.7 `; memorabile`](#217--memorabile)
      - [2.1.8 `; un valore`](#218--un-valore)
      - [2.1.9 `; tramite il servizio <nome>`](#219--tramite-il-servizio-nome)
      - [2.1.10 `; immagine "<indirizzo>"`](#2110--immagine-indirizzo)
      - [2.1.11 `; <valore> per impostazione predefinita`](#2111--valore-per-impostazione-predefinita)
      - [2.1.12 `; noto come <nome>`](#2112--noto-come-nome)
    - [2.2 Modelli preposizionali](#22-modelli-preposizionali)
    - [2.3 Costanti con nome: `le costanti sono:`](#23-costanti-con-nome-le-costanti-sono)
    - [2.4 Funzioni: `le funzioni sono:`](#24-funzioni-le-funzioni-sono)
    - [2.5 Modelli memorabili: `; memorabile`](#25-modelli-memorabili--memorabile)
  - [3. Regole e fatti](#3-regole-e-fatti)
    - [3.1 Sezioni di regole](#31-sezioni-di-regole)
    - [3.2 Il corpo di un'interrogazione](#32-il-corpo-di-uninterrogazione)
    - [3.3 Vincoli di integrità: `non deve essere vero che …`](#33-vincoli-di-integrità-non-deve-essere-vero-che-)
  - [4. Operatori logici](#4-operatori-logici)
  - [5. Aggregati](#5-aggregati)
  - [6. Variabili e costanti](#6-variabili-e-costanti)
    - [6.0 Descrizioni definite: rimando o costante globale](#60-descrizioni-definite-rimando-o-costante-globale)
    - [6.1 Nomi e tipi delle variabili](#61-nomi-e-tipi-delle-variabili)
    - [6.2 Controllo dei tipi](#62-controllo-dei-tipi)
    - [6.3 Una variabile in un fatto: «ogni», non «uno»](#63-una-variabile-in-un-fatto-ogni-non-uno)
  - [7. Aritmetica e confronti](#7-aritmetica-e-confronti)
    - [7.1 Date e confronti tra date](#71-date-e-confronti-tra-date)
  - [8. Tassonomia (ontologia)](#8-tassonomia-ontologia)
  - [9. Parole ignorabili](#9-parole-ignorabili)
  - [10. Commenti](#10-commenti)
  - [11. Meta-modelli](#11-meta-modelli)
  - [12. Test e risposte attese](#12-test-e-risposte-attese)
  - [13. Predicati di sistema](#13-predicati-di-sistema)
  - [14. Risorse incluse](#14-risorse-incluse)
  - [15. Estensioni di LE](#15-estensioni-di-le)
  - [16. Rendere LE più umano](#16-rendere-le-più-umano)
  - [17. Costruzioni per le decisioni regolamentari](#17-costruzioni-per-le-decisioni-regolamentari)
    - [17.1 Indicazioni di provenienza e modelli giudicati](#171-indicazioni-di-provenienza-e-modelli-giudicati)
      - [17.1.1 Indicazioni dopo un fatto: `secondo`, `come indicato in`, `perché`, `confronta`](#1711-indicazioni-dopo-un-fatto-secondo-come-indicato-in-perché-confronta)
      - [17.1.2 Il documento predefinito di uno scenario: `scenario <nome> è, come indicato in <documento>:`](#1712-il-documento-predefinito-di-uno-scenario-scenario-nome-è-come-indicato-in-documento)
      - [17.1.3 Provenienza obbligatoria: `i fatti dello scenario richiedono una provenienza.`](#1713-provenienza-obbligatoria-i-fatti-dello-scenario-richiedono-una-provenienza)
      - [17.1.4 Dove si trova un documento: `è pubblicato a` e `il testo di … è a`](#1714-dove-si-trova-un-documento-è-pubblicato-a-e-il-testo-di--è-a)
      - [17.1.5 Modelli giudicati: `<modello>; giudicato.`](#1715-modelli-giudicati-modello-giudicato)
      - [17.1.6 I valori che le regole verificano in uno spazio](#1716-i-valori-che-le-regole-verificano-in-uno-spazio)
    - [17.2 Cascate con `altrimenti`](#172-cascate-con-altrimenti)
    - [17.3 Tabelle di decisione](#173-tabelle-di-decisione)
    - [17.4 Lo scheletro di una decisione: applicabilità, questione, rimedio](#174-lo-scheletro-di-una-decisione-applicabilità-questione-rimedio)
    - [17.5 Prova limitata a una fonte: `secondo` in una regola](#175-prova-limitata-a-una-fonte-secondo-in-una-regola)
    - [17.6 Servizi e predicati semantici su un testo](#176-servizi-e-predicati-semantici-su-un-testo)
    - [17.7 Interrogazioni di inversione: quale cambiamento minimo inverte l'esito](#177-interrogazioni-di-inversione-quale-cambiamento-minimo-inverte-lesito)
    - [17.8 Fattori e precedenti: uno schema, non una sintassi](#178-fattori-e-precedenti-uno-schema-non-una-sintassi)
    - [17.9 Fatti da un documento](#179-fatti-da-un-documento)
    - [17.10 Viste: come uno schermo mostra un programma](#1710-viste-come-uno-schermo-mostra-un-programma)
    - [17.11 Ricerche di casi: tutti i casi, e le proprietà](#1711-ricerche-di-casi-tutti-i-casi-e-le-proprietà)
  - [18. Particolarità dell'italiano](#18-particolarità-dellitaliano)
    - [18.1 Elisioni e preposizioni articolate](#181-elisioni-e-preposizioni-articolate)
    - [18.2 Genere e numero delle parole fisse](#182-genere-e-numero-delle-parole-fisse)
    - [18.3 Numeri](#183-numeri)
    - [18.4 Date](#184-date)
    - [18.5 Articoli e maiuscole nei nomi](#185-articoli-e-maiuscole-nei-nomi)
    - [18.6 Due spazi di seguito](#186-due-spazi-di-seguito)
  - [19. Costruzioni dalle formulazioni di polizze e leggi](#19-costruzioni-dalle-formulazioni-di-polizze-e-leggi)
    - [19.1 Liste di valori: `uno dei seguenti:`](#191-liste-di-valori-uno-dei-seguenti)
    - [19.2 Condizioni di una sezione: `sezione … si applica quando:`](#192-condizioni-di-una-sezione-sezione--si-applica-quando)
    - [19.3 Deroghe: `regola … non si applica se …`](#193-deroghe-regola--non-si-applica-se-)
    - [19.4 Espressioni di importo: `fino a`, `meno`, `il minore dei due`](#194-espressioni-di-importo-fino-a-meno-il-minore-dei-due)
    - [19.5 Catene causali: `; catena di:`](#195-catene-causali--catena-di)

## 1. Le sezioni di un programma
Un programma si scrive per sezioni. L'intestazione di ogni sezione dice come il sistema
legge le frasi che seguono, e termina con i due punti `:`.

- **Risorse incluse:** `la base di conoscenza <nome> include queste risorse:` o
  `il contratto <nome> include queste risorse:`. La sezione porta nel programma altri
  file LE, o documenti a un indirizzo web (URL). Si scrive prima dell'intestazione
  della base di conoscenza principale.
- **Contesto dei fatti:** `il contesto dei fatti include queste risorse:`. Nomina i
  programmi che il sistema usa solo per leggere fatti da un testo (§14.5).
- **Scenari inclusi:** `la base di conoscenza <nome> include questi scenari:`. Porta
  nel programma gli scenari e le interrogazioni di altri file LE, con le loro regole
  (§14.3). Si scrive prima dell'intestazione della base di conoscenza principale.
- **Base di conoscenza:** `la base di conoscenza <nome> include:` o
  `il contratto <nome> stabilisce che:`.
- **Scenario:** `scenario <nome> è:`. Elenca i fatti di un caso, di solito un caso che
  mette alla prova il programma.
  - Uno scenario può contenere le risposte attese:
    `<NomeInterrogazione> attende risposte [<elenco di testi>] e sconosciuti [<elenco di testi>].`
    La parola `risposte` si può omettere. Con `e qualsiasi sconosciuto`, il test
    controlla solo le risposte (§12).
- **Interrogazione:** `interrogazione <nome> è:`. Dice che cosa il programma deve
  cercare di dimostrare. Il corpo di un'interrogazione è una **condizione completa,
  come il corpo di una regola**: non necessariamente una sola frase, ma condizioni
  unite da `e`, `o`, dalla negazione (`non è il caso che …`) e da
  `per tutti i casi in cui …` (§3.2).
- **Tassonomia:** `la tassonomia è:`. Dice quali tipi di cosa sono sottotipi di altri
  (§8). In inglese la sezione si chiama *ontology*.
- **Modelli:** `i predicati sono:` o `i modelli sono:`. Elenca le forme di frase del
  programma (§2).
- **Costanti:** `le costanti sono:`. Valori con un nome, uno per riga:
  `la tassa fissa è 5.` (§2.3).
- **Funzioni:** `le funzioni sono:`. Modelli della forma `... è *un valore*`, il cui
  valore si può scrivere senza l'ultimo spazio (§2.4).
- **Basi (destinazione LPS):** LPS (Logic Production System) è il sistema compagno per
  le regole sul tempo e sul cambiamento.
  `la base di conoscenza <nome> estende <base>, <base>.` porta nel programma i modelli,
  le leggi e i vincoli delle basi, ma non la loro istanza (`le_lps_surface.md` §1.1).
- **Dinamica:** `i fluenti sono:`, `gli eventi sono:` e `le azioni sono:`. Sezioni per
  ragionare sul tempo, con la destinazione LPS; le loro frasi sono descritte nella
  documentazione di LPS (`le_lps_surface.md` §3.1).
- **Meta:** `il linguaggio obiettivo è: prolog.` Questa riga è necessaria perché il
  sistema possa produrre Prolog. Con `lps` al posto di `prolog`, il programma è per
  LPS.

## 2. Modelli
Un **modello** è una forma di frase: dice come si scrive un tipo di frase. In logica,
un modello dichiara un **predicato**, cioè una relazione con un nome, che il programma
Prolog prodotto dal sistema a partire dal Logical English usa.

**Forma.** Un modello è una sequenza di parole e di **spazi**. Uno spazio è un gruppo
di parole tra asterischi, come `*una persona*`, e sta per una cosa.
- **«Spazio», «argomento», «parametro».** Questo documento dice *spazio*. In logica e
  in Prolog la stessa cosa è un **argomento** del predicato; altri documenti dicono
  anche *parametro*. Le tre parole qui hanno lo stesso significato.
- **L'ordine degli spazi.** Gli spazi di un modello si contano da sinistra a destra:
  il primo spazio è il primo argomento del predicato, e così via. Il numero degli
  spazi è l'arità del predicato. `*una prima persona* è amica di *una seconda persona*`
  ha due spazi, e il suo predicato due argomenti.
- **Il tipo di uno spazio.** Il **nome principale** del gruppo tra asterischi è il
  tipo dello spazio (`persona`). Il §6 dice come il sistema distingue nomi e tipi.
- **Un modello senza spazi** è una frase fissa, come `la corrente è accesa`. In logica
  è una proposizione.

**Una frase che corrisponde a un modello.** Una frase corrisponde a un modello quando
ha le stesse parole e qualcosa in ogni spazio. In ogni spazio la frase ha un
**valore** (una costante, come `alice` o `12570`) o una **variabile** (come
`una persona` o `la persona`). Quando una frase ha un valore in uno spazio, questo
documento dice che il valore **riempie** lo spazio. Quando una dimostrazione trova il
valore di una variabile, i logici dicono che la dimostrazione **lega** la variabile.
- **La portata di una variabile.** La stessa variabile scritta due volte in una frase,
  o in un'interrogazione, indica la stessa cosa.
  - `quale persona è il padre di quale persona` corrisponde solo a una persona che è
    padre di sé stessa.
  - Per due persone diverse si scrive
    `quale persona è il padre di quale altra persona`.

Le parole fisse di un modello non si accordano in genere e numero con il nome che
riempie lo spazio: il §18 spiega come scriverle.

### 2.1 Aggiunte a un modello (dopo `;`)
Dopo un modello si possono scrivere una o più **aggiunte**. Ognuna comincia con `;` e
viene prima del punto finale del modello:
```le
i modelli sono:
    *un danno* è accidentale; giudicato.
    *un pagamento* riguarda *una pretesa*; sinonimo *un pagamento* copre *una pretesa*.
```
Un'aggiunta cambia il modo in cui il sistema legge o risolve le frasi del modello. La
tabella le elenca tutte; ognuna ha la sua sottosezione.

| Aggiunta | Sinonimi | In breve | Sezione |
|---|---|---|---|
| `; opposto: <modello>` | | Un secondo modello per l'affermazione opposta. | [2.1.1](#211--opposto-modello) |
| `; sinonimo <modello>` | | Un secondo modo di dire la stessa relazione. | [2.1.2](#212--sinonimo-modello) |
| `; preposizionale` | `; composto`, `; composta` | Un modello di due spazi che può prolungare la condizione precedente. | [2.1.3](#213--preposizionale) |
| `; assumibile` | `; sconosciuto`, `; sconosciuta`, `; assunto`, `; assunta` | Una frase che il programma non sa dimostrare può essere assunta. | [2.1.4](#214--assumibile) |
| `; indefinito` | `; indefinita`, `; elemento di scenario` | Le frasi vengono solo dagli scenari. | [2.1.5](#215--indefinito) |
| `; giudicato` | `; giudicata`, `; valutativo`, `; valutativa` | Le frasi le decide una persona, non le regole. | [2.1.6](#216--giudicato) |
| `; memorabile` | `; memorizzabile`, `; memorizzato`, `; memorizzata` | Le risposte si conservano e si riusano durante un'interrogazione. | [2.1.7](#217--memorabile) |
| `; un valore` | `; valore unico` | L'ultimo spazio ha un solo valore per ogni scelta degli altri. | [2.1.8](#218--un-valore) |
| `; tramite il servizio <nome>` | `; via servizio <nome>` | Un servizio dà le risposte mentre l'interrogazione è in corso. | [2.1.9](#219--tramite-il-servizio-nome) |
| `; immagine "<indirizzo>"` | | Un'immagine per la frase nella Bento Box. | [2.1.10](#2110--immagine-indirizzo) |
| `; <valore> per impostazione predefinita` | `; <valore> di default` | Solo LPS: il valore dell'ultimo spazio quando nessun fatto lo dà. | [2.1.11](#2111--valore-per-impostazione-predefinita) |
| `; noto come <nome>` | | Solo LPS: il nome del predicato. | [2.1.12](#2112--noto-come-nome) |

Le forme al maschile e al femminile si equivalgono: si sceglie quella che si accorda
con il modello.

**Combinazioni.** Un modello può avere più aggiunte, in qualsiasi ordine, con due
limiti:
- `; assumibile`, `; indefinito` e `; giudicato` si escludono a vicenda. Quando un
  modello ne ha più di una, vale solo l'ultima.
- Un modello con `; sinonimo` non può avere altre aggiunte (§2.1.2).

#### 2.1.1 `; opposto: <modello>`
**Forma.** `<modello>; opposto: <secondo modello>`. Il secondo modello ha gli stessi
spazi del primo, nello stesso ordine.

**Significato.** Il secondo modello è la formulazione dell'affermazione opposta. Una
regola può concludere la forma opposta, e una spiegazione può mostrarla. In logica la
forma opposta è un **predicato distinto**, non la negazione del primo: il sistema non
ricava l'una forma dall'altra.

**Uso come condizione.** Come condizione, la forma opposta interroga il predicato
distinto, che solo una regola con quella conclusione può dimostrare. Una regola così
è una regola `solo se` (§15.1). Per verificare che la prima forma non è vera si scrive
`non è il caso che` davanti alla prima forma.

**Controlli.** Il verificatore dà l'avviso `opposite_as_condition` quando una
condizione usa una forma opposta che nessuna regola conclude.

**Esempio.**
```le
*un richiedente* ha un'altra forma di reddito; opposto: *un richiedente* non ha un'altra forma di reddito.
```
La condizione `il richiedente non ha un'altra forma di reddito` è vera solo se una
regola la conclude. La condizione
`non è il caso che il richiedente ha un'altra forma di reddito` è vera quando il
programma non sa dimostrare `il richiedente ha un'altra forma di reddito`.

#### 2.1.2 `; sinonimo <modello>`
**Forma.** `<modello>; sinonimo <secondo modello>`. Un modello può avere più aggiunte
`; sinonimo`, una dopo l'altra.

**Significato.** Il secondo modello è un **secondo modo di dire la stessa cosa**: i
due modelli dichiarano lo **stesso predicato**. Un fatto, la conclusione di una
regola, una condizione e un'interrogazione possono usare l'una o l'altra forma. Gli
spazi dei due modelli si corrispondono **per posizione**, il primo al primo e così
via, quindi le due forme devono avere gli spazi nello stesso ordine.

**Presentazione.** Il sistema mostra di norma la prima forma, quella scritta per
prima. Una spiegazione mostra ogni passo nella forma della regola o del fatto che lo
dimostra; un'interrogazione mostra le risposte nella forma che usa.

**Controlli.** Un modello con un sinonimo **non può avere altre aggiunte**
(`opposto`, `preposizionale`, `assumibile`, `indefinito`): il sistema lo segnala con
l'errore `synonym_with_other_additions`.

**Esempio.**
```le
*un pagamento* riguarda *una pretesa*; sinonimo *un pagamento* copre *una pretesa*.
```
Il fatto `p1 copre c1` è lo stesso fatto di `p1 riguarda c1`: l'interrogazione
`quale pagamento riguarda quale pretesa` risponde `p1 riguarda c1`.

#### 2.1.3 `; preposizionale`
**Forma.** `<modello>; preposizionale`. I sinonimi sono `; composto` e `; composta`.
Il modello ha esattamente due spazi, e la sua prima parola è uno spazio.

**Significato.** Una frase del modello può prolungare la condizione che la precede,
senza il suo primo spazio. La descrizione completa è nel §2.2.

#### 2.1.4 `; assumibile`
**Forma.** `<modello>; assumibile`. I sinonimi sono `; sconosciuto`, `; sconosciuta`,
`; assunto` e `; assunta`.

**Significato.** Quando il programma non sa dimostrare una frase del modello, la
risposta può dipendere dall'**assunzione** che la frase sia vera. La risposta elenca
allora la frase tra i suoi **sconosciuti**: uno sconosciuto è una frase che deve essere
vera perché la risposta lo sia. In logica una frase così è un **abducibile**, e questo
modo di ragionare è la programmazione logica abduttiva.
- Quando i fatti e le regole dimostrano la frase, la frase non è anche uno
  sconosciuto.
- I vincoli di integrità limitano le assunzioni (§3.3).

**Negazione.** `non è il caso che` davanti a una frase assumibile è vero solo come
assunzione, quando nessun fatto dice se la frase è vera. La risposta elenca allora la
frase come falsa tra i suoi sconosciuti: è una risposta a condizione che la frase sia
falsa. Lo stesso vale quando la frase è dimostrata da regole che hanno bisogno di
un'assunzione:
1. Se i fatti e le regole dimostrano la frase senza assunzioni, la negazione è falsa.
2. Se nessuna regola dimostra la frase, nemmeno con assunzioni, la negazione è vera.
3. Altrimenti la negazione è vera a condizione che ogni modo di dimostrare la frase
   fallisca: per ognuno, la risposta assume falsa una delle sue assunzioni.
4. La negazione vede ciò che la risposta ha già assunto nelle condizioni precedenti.
   Un modo di dimostrare la frase che richiede il contrario di quelle assunzioni non
   conta: per esempio due valori di un modello `; un valore` (§2.1.8), o una frase che
   la risposta assume falsa. Un modo le cui assunzioni la risposta fa già dimostra la
   frase, e la negazione è falsa.

Per esempio, una voce residuale di una tariffa doganale si applica se nessun'altra
voce si applica. Se un'altra voce si applica solo quando l'uso principale del bene è
domestico, la voce residuale si applica a condizione che l'uso principale non sia
domestico. Un'interrogazione dà quindi una risposta per ogni decisione possibile
(§17.1.5).

**Controlli.** Il verificatore dà l'avviso `negated_unknown` per una frase assumibile
dopo `non è il caso che`.

**Esempio.**
```le
i modelli sono:
    *una persona* paga le imposte in *un paese*.
    *una persona* è residente in *un paese*; assumibile.

la base di conoscenza imposte include:
    una persona paga le imposte in un paese se la persona è residente nel paese.
```
Uno scenario non ha alcun fatto sulla residenza di bob. La risposta
`bob paga le imposte in Francia` ha allora lo sconosciuto `bob è residente in Francia`.

#### 2.1.5 `; indefinito`
**Forma.** `<modello>; indefinito`. I sinonimi sono `; indefinita` e
`; elemento di scenario`.

**Significato.** Le frasi del modello vengono solo dagli **scenari**: descrivono un
caso. La base di conoscenza non ha né fatti né regole per loro. In logica il predicato
è un ingresso (un predicato aperto) del programma. La dimostrazione procede come al
solito: una frase che nessuno scenario afferma è falsa.

**Controlli.** Il verificatore cambia i suoi controlli sul modello in due modi:
- **non** dà l'avviso `undefined_predicate`, anche se la base di conoscenza non ha
  regole né fatti per il modello;
- dà l'avviso `defined_scenario_element` quando la base di conoscenza ha un fatto del
  modello, o una regola che lo conclude.

**Esempio.** `*una persona* ha superato l'esame; indefinito.`

#### 2.1.6 `; giudicato`
**Forma.** `<modello>; giudicato`. I sinonimi sono `; giudicata`, `; valutativo` e
`; valutativa`.

**Significato.** Le frasi del modello le **decide una persona**; le regole non le
calcolano. Una frase di un modello così è un **giudizio**. I giuristi parlano di
concetto *a trama aperta* (in inglese *open-textured*). In un modello con due o più
spazi, l'**ultimo spazio contiene la decisione**, e gli altri dicono su che cosa verte.
In logica un modello giudicato è un modello assumibile con un vincolo di integrità:
una sola decisione per ogni combinazione di valori degli altri spazi.

**Controlli.** Una regola che conclude un modello giudicato è un errore
(`judged_with_rules`). Un giudizio in uno scenario senza `secondo` o `perché` produce
l'avviso `judgment_without_provenance`.

La descrizione completa, con un esempio, è nel §17.1.5.

#### 2.1.7 `; memorabile`
**Forma.** `<modello>; memorabile`. I sinonimi sono `; memorizzabile`,
`; memorizzato` e `; memorizzata`.

**Significato.** Durante un'interrogazione il sistema calcola una sola volta le
risposte a ogni domanda distinta sul modello, e poi le riusa. Nella programmazione
logica il metodo si chiama *tabling*, o memoizzazione. La descrizione completa è nel
§2.5.

#### 2.1.8 `; un valore`
**Forma.** `<modello>; un valore`. Il sinonimo è `; valore unico`.

**Significato.** **L'ultimo spazio del modello ha un solo valore** per ogni scelta di
valori negli altri spazi. In logica è una dipendenza funzionale. Due parti del sistema
leggono questa aggiunta:
- **La ricerca dei casi** (§17.11) tratta due fatti del modello sulle stesse cose come
  un solo fatto, così un caso non ha mai bisogno di una persona con due redditi.
- **Un modello assumibile** (§2.1.4) con questa aggiunta non viene assunto con un
  valore nuovo quando i fatti e le regole dimostrano già un valore per le stesse cose,
  e una risposta non assume mai due valori per le stesse cose. Per esempio
  `il reddito di *una persona* è *un importo*; un valore; assumibile.` assume un
  reddito solo per una persona di cui il programma non sa dimostrare il reddito.

Per il resto le interrogazioni danno le stesse risposte con e senza l'aggiunta. Uno
scenario che afferma due valori li ha entrambi.

**Esempio.** `il reddito di *una persona* è *un importo*; un valore.` Una persona ha
un solo reddito.

Il traduttore da Rune, il linguaggio del Common Domain Model (un progetto FINOS),
marca con questa aggiunta ogni attributo che in Rune ha un solo valore.

#### 2.1.9 `; tramite il servizio <nome>`
**Forma.** `<modello>; tramite il servizio <nome>`, o `; via servizio <nome>`.
`<nome>` è il nome di un servizio che il programma dichiara.

**Significato.** Quando un'interrogazione è in corso, il servizio dà le risposte alle
frasi del modello; le regole non le calcolano. I servizi sono descritti nel §17.6.

#### 2.1.10 `; immagine "<indirizzo>"`
**Forma.** `; immagine "<indirizzo>"` dopo un modello senza spazi, o dopo un fatto di
scenario senza variabili, prima del punto finale. `<indirizzo>` è un indirizzo web
completo tra virgolette doppie, che comincia con `http://` o `https://`.

**Significato.** La **Bento Box** mostra l'immagine al posto della frase. La Bento Box
è la presentazione di una spiegazione come scatole dentro scatole (§12
dell'[introduzione a LE](../tutorials/intro-to-le/intro-to-le.md#12-bento-box-an-explanation-as-boxes-in-boxes),
in inglese). L'immagine non cambia le risposte.
- **Su un fatto di scenario:** l'immagine è di quel fatto:
  `bruno è iscritto; immagine "https://example.org/bruno.png".`
- **Su un modello senza spazi:** l'immagine è della frase, dovunque nessun fatto abbia
  un'immagine propria: `la corrente è accesa; immagine "https://example.org/spina.png".`

**Controlli.** Il verificatore dà un avviso per un'immagine su un fatto con variabili
(`image_nonground`), su una regola (`image_on_rule`) e su un modello con spazi
(`image_template_vars`), e per un indirizzo che non è un indirizzo web completo
(`image_bad_url`). In tutti questi casi il sistema ignora l'immagine.

Si veda `examples/moreExamples/domains/other/sequencer.le` (in inglese).

#### 2.1.11 `; <valore> per impostazione predefinita`
**Forma.** `<modello>; <valore> per impostazione predefinita` (o `; <valore> di default`),
dopo il modello di un **fluente**, in un programma per la **destinazione LPS**. Un
fluente è un fatto che può cambiare nel tempo.

**Significato.** `<valore>` è il valore dell'ultimo spazio quando nessun fatto ne dà
uno, per esempio `il saldo di *un conto* è *un importo*; 0 per impostazione predefinita`.
La documentazione di LPS descrive l'aggiunta (`le_lps_surface.md` §2).

**Controlli.** Il sistema segnala un valore predefinito su un modello che non è un
fluente della destinazione LPS (`default_not_lps`).

#### 2.1.12 `; noto come <nome>`
**Forma.** `<modello>; noto come <nome>`, in un programma per la **destinazione LPS**.

**Significato.** `<nome>` è il nome del predicato nel programma che il sistema produce
per LPS. Senza l'aggiunta il sistema forma il nome con le parole del modello. La
documentazione di LPS descrive l'aggiunta (`le-for-lps.md` §2).

### 2.2 Modelli preposizionali
Un modello preposizionale mette in relazione due cose e **comincia con una di esse**,
così può prolungare la condizione che lo precede. In una catena di modelli così si
può omettere il primo argomento: il sistema lo riprende dalla condizione precedente,
usando la variabile di tipo compatibile.
- **Dichiarazione:**
  ```le
  *un pagamento* ai sensi di *una polizza*; preposizionale.
  ```
- **Vincoli:** il modello deve avere esattamente due argomenti `*variabile*`, e la sua
  prima parola deve essere una `*variabile*`. Il sistema segnala un modello che non
  rispetta questi vincoli come `prepositional_arity` o `prepositional_first_arg`.
- **Uso in catena** (senza il primo argomento): la catena richiede `le_extensions.pl`
  ([extensions.md](extensions.md) §15.7, in inglese). Il sistema trasforma una
  condizione come `faremo un pagamento ai sensi di questa polizza per una pretesa` in
  una congiunzione: `faremo un pagamento`, `e il pagamento ai sensi di questa polizza`,
  `e il pagamento per una pretesa`. Ogni modello preposizionale diventa una
  **condizione in più** della regola, sia nella conclusione sia nelle condizioni.
- **Uso isolato:** si scrive il primo argomento, e la frase corrisponde al modello
  direttamente:
  ```le
  un pagamento è dovuto
      se il pagamento è un pagamento
      e il pagamento ai sensi di questa polizza.
  ```

### 2.3 Costanti con nome: `le costanti sono:`
La sezione dà valori con un nome, uno per riga, nella forma `<nome> è <valore>.`:
```le
le costanti sono:
    la franchigia è 12570.
```
Il nome ha il significato del valore in ogni regola, scenario o interrogazione che lo
usa:
```le
una persona paga un importo di imposta
    se la persona guadagna un reddito
    e il reddito > la franchigia
    e l'importo = (il reddito - la franchigia) * 0,2.
```
Una spiegazione mostra il valore come una ragione. Con il fatto
`anna guadagna 20.000,50.`, l'interrogazione
`quale persona paga quale importo di imposta` risponde
`anna paga 1486,1 di imposta`.

Ogni riga dichiara il modello `il valore di <nome> è *un <tipo>*`, dove il tipo è
`number`, `text` o `thing` secondo la forma del valore, e afferma l'unico fatto di quel
modello: `il valore di <nome> è <valore>`. La riga sopra dichiara quindi
`il valore di la franchigia è *un numero*` e afferma
`il valore di la franchigia è 12570`. Così si può anche mettere il valore in una
variabile: `il valore di la franchigia è un importo A`. Il nome si può scrivere anche
in un'espressione aritmetica, come sopra (il §2.4 dice come il sistema legge gli
operandi). Dopo `di` l'articolo resta staccato (`di la franchigia`); la forma
`della franchigia` è la stessa frase (§18).

Una variabile di una regola prevale su una costante con lo stesso nome. In questo
programma `il coniglio` della regola è il coniglio introdotto da `un coniglio`, non
`jonas`:
```le
le costanti sono:
    il coniglio è jonas.

la base di conoscenza conigli include:
    un coniglio è felice se il coniglio ha dei coniglietti.
```
Il nome ha il significato della costante solo in una regola che non introduce una
variabile con quel nome, per esempio
`una creatura è felice se il coniglio ha dei coniglietti.`

Il sistema ricava il tipo dal valore così come è scritto: un numero, un testo o un
nome. Quando il nome stesso contiene la parola `è`, il valore è la parte dopo l'ultimo
`è`. Il verificatore segnala una costante che nessuno usa (`unused_constant`).
`le_writer.pl`, la parte del software che riscrive un programma LE, scrive la sezione
a partire dall'elemento `constant(F, Name, Value)`.

Una costante è un caso particolare di **funzione** (§2.4): il suo valore è scritto,
non calcolato. Quando le regole calcolano il valore, si usa la sezione delle funzioni.

### 2.4 Funzioni: `le funzioni sono:`
Una **funzione** è un modello ordinario della forma `... è *un valore*`. L'ultimo
spazio, dopo la parola `è`, è il valore che la funzione dà. Una funzione si dichiara in
una sezione a parte:
```le
le funzioni sono:
    il prezzo di una tazza da *un numero* ml è *un importo*.
```
Una volta dichiarata la funzione, la frase si può scrivere **senza l'ultimo spazio**
dovunque serva un valore. Le due condizioni
```le
    e il prezzo di una tazza da la capacità ml è un prezzo
    e il prezzo > 10
```
diventano una sola:
```le
    e il prezzo di una tazza da la capacità ml > 10
```
Nient'altro cambia: la frase completa funziona ancora. Una regola o un fatto ordinario
definisce la funzione
(`il prezzo di una tazza da un numero ml è un importo se l'importo è il numero / 10.`).
Una funzione può anche essere una relazione con **più risposte**, e allora ogni frase
che la usa ha più risposte. Quando una frase usa due volte la stessa funzione nello
stesso modo, il sistema pone la domanda **una volta**, così la frase ripetuta non
moltiplica le risposte.

Una funzione senza spazi propri è un valore con un nome, per esempio
`la nostra polizza è *una polizza*`, usato come `la nostra polizza`. Sostituisce
l'aggiunta `; definisce globale`, che il sistema non ha più: quando un programma la
contiene ancora, il sistema la segnala su quella riga (`defines_global_removed`). Un
valore scritto è una costante (§2.3); un valore che le regole calcolano è una funzione.
Il nome di una funzione sono le parole della sua frase, non un nome inventato a parte.

Dettagli importanti:

- **Dove si può scrivere.** Dovunque serva un valore: un confronto, un `è`, lo spazio
  di un altro modello, o il valore della conclusione di una regola. Un fatto il cui
  valore è il valore di una funzione è una regola.
- **Aritmetica.** La funzione può essere un operando di un'espressione (un operando è
  un valore su cui operano `+`, `-`, `*`, `/` o `mod`):
  ```le
  il totale con tassa è un importo
      se l'importo = il prezzo di una tazza da 200 ml + 5.
  ```
  Con la regola del prezzo qui sopra, il totale è 25. Una costante (§2.3) si scrive
  allo stesso modo. Valgono queste regole:
  - L'operando sono tutte le parole e i numeri fino all'operatore successivo, quindi la
    funzione si calcola per prima: `il doppio di il prezzo della tazza + la tassa` è il
    doppio del prezzo, più la tassa.
  - Per dare alla funzione un valore calcolato si mette il valore tra parentesi:
    `il doppio di (la tassa + 1) - 1`.
  - Una funzione può essere il valore di uno spazio di un'altra funzione:
    `il doppio di il prezzo di una tazza da 200 ml`.
  - Una variabile della regola prevale su una costante o una funzione con lo stesso
    nome, come nel §2.3.
  - Il nome di una variabile in un'espressione deve comunque essere un identificatore
    (§7).
- **Il valore va dato con `=`, non con `è`.** Un fatto come
  `il totale con tassa è il prezzo di una tazza da 200 ml + 5.` non calcola nulla: la
  risposta è `il totale con tassa è 20+5`. Il calcolo si scrive come condizione, con
  `=`, come nell'esempio sopra. (Lo stesso vale in inglese.)
- **Nulla può seguire il gruppo di parole quando la frase prosegue con `è`.**
  `il prezzo della tazza > 10` è corretto, ma `il prezzo della tazza è in [10, 20]` non
  lo è: la frase della funzione corrisponde dall'inizio, e legge `in [10, 20]` come il
  suo valore. Per queste forme (`è in`, `è uguale a`, `è un`, o un modello che comincia
  con lo spazio che si riempie) si mette il valore in una variabile, in una condizione
  a parte.
- **La condizione viene prima.** Il sistema mette la domanda che chiede alla funzione
  il suo valore prima della condizione che usa il valore, perché un confronto possa
  operare.
- **Il sistema controlla la forma.** Il verificatore segnala una riga della sezione
  che non ha la forma `... è *un valore*` (`function_not_is_form`). Quella riga resta un
  modello ordinario.
- **LPS.** La stessa sezione, con lo stesso significato, è disponibile con
  `il linguaggio obiettivo è: lps.` Un fluente, un evento o un'azione restano nella
  loro sezione di dichiarazione, che dà loro il ruolo in LPS; il valore di un fluente
  va quindi ancora scritto per intero.
- **Lo scrittore** riscrive un programma come testo LE, a partire dall'elemento
  `function(F, Text)`. Quando il programma usa un valore dopo che i suoi ingressi sono
  noti, scrive la funzione nella forma breve. Anche i traduttori da altri sistemi
  producono questa forma.

L'esempio completo, in inglese, è `examples/moreExamples/language/templates/functions.le`.

### 2.5 Modelli memorabili: `; memorabile`
Un'interrogazione su un programma grande dimostra spesso la stessa cosa molte volte:
più regole, o più casi di una regola, arrivano alla stessa condizione con gli stessi
valori. Dopo l'interrogazione, la spiegazione mostra la ripetizione raggruppando le
parti ripetute. L'aggiunta `; memorabile` evita il lavoro ripetuto stesso, per i
modelli scelti:
```le
i modelli sono:
    *un antenato* è un antenato di *una persona*; memorabile.
```
- **Che cosa il sistema conserva.** La prima volta che un'interrogazione pone una
  domanda sul modello, il sistema calcola **tutte** le risposte a quella domanda,
  ciascuna con i suoi sconosciuti e la sua spiegazione. Una domanda successiva
  identica, salvo i nomi delle variabili, riceve la risposta da ciò che il sistema ha
  conservato: per esempio di nuovo `quale antenato è un antenato di Lettice`. Invece
  `Owen è un antenato di Lettice` è un'altra domanda. Il sistema riconosce una domanda
  già risolta da un breve codice calcolato sulla forma della domanda.
- **Si riusano solo le domande complete.** Il sistema conserva una domanda quando ne ha
  calcolato tutte le risposte. Quando il controllo contro i cicli infiniti (sotto)
  interrompe il lavoro su una domanda a causa di una domanda *esterna* a essa, il
  sistema non la conserva: le sue risposte valgono solo dove il programma l'ha posta,
  e la volta successiva la calcola di nuovo.
- **Ricorsione su un valore non ancora noto.** (Una ricorsione è una regola che usa sé
  stessa.) Senza l'aggiunta, il sistema impedisce a una regola di usare sé stessa
  all'infinito: rifiuta una condizione identica a una che sta dimostrando in quel
  momento, nella forma che la condizione aveva quando la sua dimostrazione è
  cominciata. Una regola come
  ```le
  l'obbligo comincia in un giorno
      se l'obbligo comincia in un giorno precedente
      e una persona paga nel giorno
      e il giorno > il giorno precedente.
  ```
  trova i giorni che seguono il primo giorno dell'obbligo, ma non quelli che seguono
  questi. Con `; memorabile`, il sistema risponde alla stessa domanda, dentro il suo
  stesso lavoro, con le risposte trovate fino a quel momento, e ripete il lavoro, giro
  dopo giro, finché un giro non trova nessuna risposta nuova. La domanda ha allora
  tutte le sue risposte: ogni giorno che segue un giorno precedente. (I logici chiamano
  il risultato il minimo punto fisso. Quando la ricorsione passa per
  `non è il caso che`, i giri possono non stabilizzarsi mai; il sistema si ferma allora
  dopo 200 giri e non conserva le risposte.)
- **Stesse risposte, stesse spiegazioni.** La ricorsione qui sopra è l'unico caso in
  cui l'aggiunta trova risposte che la regola semplice non trova. In tutti gli altri
  casi l'aggiunta cambia quando il sistema fa il lavoro, non che cosa conclude. Una
  domanda risolta con ciò che il sistema ha conservato dà le risposte della prima
  volta, nello stesso ordine, e la sua spiegazione è la stessa dimostrazione, quindi
  l'editor raggruppa come al solito le spiegazioni ripetute. Quando una domanda così
  non ha risposta, il sistema riprende dalla prima volta la spiegazione del fallimento
  e le alternative provate. Una differenza c'è: la prima volta il sistema calcola tutte
  le risposte prima di usare la prima, così un'interrogazione che si ferma presto (con
  `once`, o con un limite di tempo) fa tutto quel lavoro all'inizio.
- **Catene lunghe.** Una catena di domande conservate, ciascuna risolta con quella
  precedente, non è una dimostrazione senza controllo. Un esempio sono le 360 rate
  mensili di un mutuo, in cui ogni saldo viene dal saldo del mese prima. Il sistema
  dimostra una volta ogni anello della catena. Una dimostrazione senza controllo si
  ferma a 100 condizioni annidate; il sistema ricomincia il conto dentro ogni domanda
  conservata, e il limite per queste catene è di 5.000 domande conservate annidate.
- **Spiegazioni di catene lunghe.** Una spiegazione di al massimo 150 passi si
  conserva per intero; altrimenti il sistema conserva i primi livelli, quanti ne
  restano entro quella dimensione. Senza questo limite, una catena di istanze che si
  leggono a vicenda produce una spiegazione che cresce in modo esponenziale con la
  lunghezza della catena. La spiegazione mostra le ragioni di ogni anello dove il
  programma lo chiede. In una spiegazione, un elenco di più di 12 elementi mostra i
  primi 10 e il numero totale.
- **Per interrogazione, non per sessione.** Il sistema dimentica le risposte
  conservate quando comincia un'interrogazione, perché i fatti di una sessione cambiano
  tra un'interrogazione e l'altra (si sceglie uno scenario, un'interrogazione di
  inversione prova dei cambiamenti), e una risposta calcolata con altri fatti può
  essere sbagliata. In un'interrogazione, alcune dimostrazioni avvengono dentro
  un'altra: un tentativo «perché no», un controllo delle sezioni, il controllo di
  un'assunzione rispetto ai vincoli, un'inversione. Ognuna conserva le proprie risposte
  a parte; anche una dimostrazione limitata a una fonte (`secondo`, §17.5).
- **Quando serve.** L'aggiunta serve per un modello che il programma interroga molte
  volte con gli stessi argomenti e che ha una dimostrazione lenta: un conteggio che usa
  sé stesso, una classificazione usata da molte regole, una relazione costruita passo
  per passo dai fatti. Un modello che il sistema trova solo in una tabella di fatti non
  ne trae vantaggio, e il sistema deve comunque calcolare il codice di ogni domanda.
  Per scegliere i modelli, si guardano le spiegazioni ripetute che l'editor mostra.
- **Avvisi.** Il verificatore segnala:
  - `memorable_under_negation`: una domanda memorabile posta sotto
    `non è il caso che`, sotto `a meno che` o nella guardia di `altrimenti`. Una
    negazione si ferma alla prima risposta, ma una domanda memorabile calcola tutte le
    risposte prima di dare la prima, quindi il lavoro è sprecato, a meno che il
    programma non ponga la stessa domanda anche fuori da una negazione;
  - `memorable_calls_prolog`: una regola della relazione memorabile esegue un goal
    `prolog` incorporato (§15.6). Un goal può cambiare qualcosa che il programma non
    vede, e le risposte conservate diventano superate senza che nulla lo noti.
- **Solo per la destinazione Prolog.** La parte che risponde alle interrogazioni per
  Prolog legge l'aggiunta; le destinazioni s(CASP) e LPS la ignorano. Lo scrittore la
  conserva quando riscrive il programma.

Si vedano, in inglese, `examples/moreExamples/language/memoization/`
(`lattice_paths.le`, `family_relatives.le`, `memorable_warnings.le`).

## 3. Regole e fatti
- **Fatto:** un'affermazione semplice che termina con un punto.
  - `Alice è una persona.`
  - Un fatto deve nominare i suoi individui. Un gruppo con `un`, `una` o `qualche` in
    un fatto è una variabile, e il fatto vale allora per ogni valore: si veda il §6.3.
- **Regola:** un'affermazione con una conclusione e delle condizioni.
  - `Conclusione se Condizioni.`
  - `una persona è idonea se la persona è cittadina.`
- **Fatto sconosciuto:** `è sconosciuto se <frase>.` dice che una frase di un modello
  è sconosciuta (in inglese, `it is unknown whether <frase>.`). Il sistema legge questa
  forma prima di cercare una regola, quindi il `se` non la rende una regola.
  - `è sconosciuto se ana è residente.`
- **Fatto negato:** in uno `scenario`, l'affermazione che una frase di un modello *non*
  è vera: `non è il caso che` (o `non risulta che`), seguito dalla frase.
  - `non è il caso che l'acquedotto di valle è fuori dalla classe dei gestori idrici.`

  Finché lo scenario è caricato, il sistema non dimostra la frase e non la assume,
  anche quando il modello ha l'aggiunta `; assumibile`. Con un'affermazione così uno
  scenario dice che un accertamento ha avuto l'esito opposto. Nella base di conoscenza,
  una frase che comincia con le stesse parole è un vincolo di integrità (§3.3). In una
  regola, `non è il caso che` resta una condizione (§4). La frase negata non deve cominciare
  con una parola maiuscola: in `non è il caso che Ugo è radiato.` il sistema legge
  `Ugo` come una variabile e dà l'avviso `single_variable_fact` (lo stesso accade in
  inglese); si scrive `ugo`.

### 3.1 Sezioni di regole
Le regole di una base di conoscenza si possono raggruppare in **sezioni** con un nome,
ma non è obbligatorio. Un segnale di sezione è una riga di questa forma:
```le
sezione <nome> è:
```
Ogni regola e ogni fatto che segue il segnale appartiene alla sezione `<nome>`, fino al
segnale successivo. Il sistema registra la sezione di ogni regola in
`le_source_section/2` (§13). Il nome di una sezione è solo un'etichetta: non cambia il
modo in cui le regole operano quando il sistema risponde a un'interrogazione.

Convenzioni:
- Quando una base di conoscenza non ha segnali di sezione, tutte le sue regole sono
  nella sezione predefinita **`main`**.
- I nomi **`applicabilità`**, **`questione`** e **`rimedio`** sono riservati allo
  scheletro di una decisione (§17.4). Non cambiano il modo in cui il sistema risponde,
  ma quando un'interrogazione fallisce il sistema riporta il fallimento rispetto a
  questi nomi.
- Anche le regole prima del primo segnale sono in **`main`**.

Esiste una forma breve per una sezione frequente, gli allegati:
```le
gli allegati al contratto sono:
```
Questa riga equivale a `sezione allegati è:`. Il sinonimo
`gli allegati alla base di conoscenza sono:` ha lo stesso significato.

Esempio:
```le
la base di conoscenza esempio include:

un cliente è preferito se il cliente è fedele.   % sezione 'main'

gli allegati al contratto sono:

regola extra:
un cliente è fedele se il cliente è anziano.     % sezione 'allegati'
```

### 3.2 Il corpo di un'interrogazione
Il sistema legge il corpo di una sezione `interrogazione <nome> è:` **esattamente come
il corpo di una regola**. Il corpo è una condizione completa, non necessariamente una
sola frase, e può unire condizioni con gli operatori del §4:

- **Congiunzione e disgiunzione** con `e` e `o`. Le condizioni condividono le loro
  variabili, quindi lo stesso nome indica lo stesso individuo:
  ```le
  interrogazione entrambi è:
      una persona è felice
      e la persona ha un lavoro.
  ```
- **Negazione** con `non è il caso che …`. Come nel corpo di una regola, la frase
  negata va su una riga a parte, rientrata:
  ```le
  interrogazione sicuro è:
      una persona è felice
      e non è il caso che
          la persona ha un lavoro.
  ```
- **Quantificazione universale** con `per tutti i casi in cui … è il caso che …`, con
  la stessa disposizione rientrata delle regole (§4):
  ```le
  interrogazione tutti è:
      per tutti i casi in cui
          una persona è un drago
          è il caso che
          la persona è felice.
  ```

Di solito un'interrogazione è una sola frase, per esempio `quale drago è felice.`, e
funziona come sempre. Per un'interrogazione di più condizioni il sistema scrive ogni
risposta con le parole dell'interrogazione e i valori trovati per le variabili:
`bruno è felice e bruno ha un lavoro`.

> Le regole di disposizione del corpo di una regola valgono anche qui. Una frase
> negata, e ogni parte di un `per tutti i casi`, deve stare su una riga a parte,
> rientrata. Se si scrive tutto `… e non è il caso che la persona è triste` su una
> riga, il sistema **non** separa la negazione (il corpo di una regola ha lo stesso
> limite): la frase negata va sulla riga successiva.

Un'interrogazione non deve cominciare con un nome proprio maiuscolo: in
`Bob paga le imposte in Francia.` il sistema legge `Bob` come una variabile, e la
risposta mostra `_` al suo posto (lo stesso accade in inglese). Si scrive
`bob paga le imposte in Francia.`

### 3.3 Vincoli di integrità: `non deve essere vero che …`
Un **vincolo di integrità** dice che certe condizioni non devono mai essere vere
insieme; si chiama anche *negazione* nel senso di divieto (in inglese *denial*). Un
vincolo si scrive nella base di conoscenza. Somiglia al corpo di una regola, ma non se
ne conclude nulla. La stessa frase vale per tutte le destinazioni:
```le
non deve essere vero che
    una persona è residente in un paese
    e la persona è residente in un secondo paese
    e il paese è diverso dal secondo paese.
```
Un vincolo può cominciare anche con `non è il caso che`, con lo stesso significato. In uno
scenario quelle parole enunciano un fatto negato (§3) e reggono una sola frase; con più
condizioni il sistema dà l'errore `negated_conditions_in_scenario`.

- **Destinazione Prolog:** un vincolo controlla ciò che una risposta **assume**, cioè
  i modelli con l'aggiunta `; assumibile` (§2.1.4). Quando il sistema trova una
  risposta perché assume qualcosa, la conserva solo se il caso rispetta tutti i
  vincoli. Per questo controllo il sistema prende per vere le assunzioni e non assume
  nient'altro; tutto ciò che non è affermato né assunto è falso, quindi un vincolo può
  usare `non è il caso che`.
  - Quando la negazione di una cosa assumibile viola un vincolo, il sistema **ripara la
    risposta con altre assunzioni**. Con il vincolo
    `non deve essere vero che una persona è sposata con una seconda persona e non è il caso che la seconda persona è sposata con la persona`
    (la negazione su una riga a parte), quando il sistema assume che dan sia sposato con
    qualcuno, assume anche che quella persona sia sposata con dan, e la risposta elenca
    i due sconosciuti.
  - In tutti gli altri casi il sistema **scarta la risposta**. Con il primo vincolo
    sopra, il sistema non può assumere che carla, residente in Spagna, sia residente in
    Francia: l'interrogazione `carla paga le imposte in Francia` non ha risposta,
    mentre `dario paga le imposte in Francia` ha lo sconosciuto
    `dario è residente in Francia`.
  - Quando i **fatti** di un caso violano un vincolo senza alcuna assunzione, e
    nessuna assunzione può riparare il caso, il caso è **incoerente, e non se ne segue
    nulla**: nessuna interrogazione ha risposta. La spiegazione della risposta vuota è
    il vincolo, con la dimostrazione delle sue condizioni («il caso viola un vincolo …»).
  - I vincoli non cambiano nient'altro: le regole `se`, le interrogazioni e le risposte
    definitive dei casi coerenti. Un programma senza vincoli funziona esattamente come
    prima che i vincoli esistessero.
- **Destinazione s(CASP):** il sistema scrive ogni vincolo come vincolo globale,
  `false :- Conditions.`. Ogni modello stabile lo deve rispettare, e così ogni insieme
  di frasi assunte (`#abducible`). Attenzione: s(CASP) 1.1.4 dà risultati sbagliati per
  un vincolo che ha ancora variabili aperte e usa `è diverso da` insieme a frasi
  assunte. Il sistema funziona correttamente su un vincolo i cui valori sono tutti
  fissati.
- **Destinazione LPS:** la stessa frase è un vincolo LPS su azioni e stati (`d_pre/1`,
  `le_lps_surface.md` §3.7). In LPS gli abducibili sono le azioni e gli eventi; il
  motore reattivo e il pianificatore non scelgono mai un'azione che viola un vincolo.

Si veda `examples/moreExamples/language/unknowns/assumption_constraints.le` (in
inglese). Alcuni traduttori portano in LE programmi s(CASP) e Prolog
(`le_writer:prolog_to_ir/3`); leggono una negazione `:- Body.` o `false :- Body.` come
un vincolo di questo tipo.

## 4. Operatori logici
- **E:** `e` (o una nuova riga con lo stesso rientro).
- **O:** `o` oppure `oppure`. Le alternative raggruppate `una delle seguenti:`,
  `qualcuna delle seguenti:`, `tutte le seguenti:` richiedono `le_extensions.pl`
  ([extensions.md](extensions.md) §15.4, in inglese).
- **Quale operatore si applica per primo:** il sistema legge dall'alto le righe con lo
  stesso rientro, e il connettivo di ogni riga la unisce a tutte le righe sopra. Così
  ```le
  una persona è idonea
      se la persona è residente
      o la persona è cittadina
      e la persona è adulta.
  ```
  significa (residente o cittadina) e adulta: la riga `e` si applica alle due
  alternative sopra. Poiché un lettore può capire residente o (cittadina e adulta), il
  verificatore dà un avviso ogni volta che una riga `e` segue una riga `o` con lo
  stesso rientro. Per toglierlo, il rientro mostra il significato voluto:
  - per residente o (cittadina e adulta), si rientra la riga `e` sotto la riga `o` di
    cui fa parte;
  - per (residente o cittadina) e adulta, si rientra la riga `o` sotto la riga di cui è
    l'alternativa, senza spostare la riga `e`.

  Una riga `o` che segue una riga `e` non dà avvisi: `a` / `e b` / `o c` significa
  (a e b) o c, come la maggior parte dei lettori si aspetta.
- **Altrimenti:** una riga che comincia con `altrimenti` apre una nuova alternativa,
  che si applica solo quando tutte le precedenti falliscono (§17.2).
- **Secondo:** `<condizione> secondo <fonte>` dimostra la condizione solo con le prove
  di quella fonte (§17.5).
- **Negazione:** `non è il caso che` o `non risulta che`.
  - `non è il caso che *una persona* è cittadina`
  - `non risulta che *una persona* è cittadina`
- **Negazione condizionale:** `a meno che` o `salvo che`.
  - `Conclusione se Condizioni a meno che Condizione.` (Equivale a
    `Conclusione se Condizioni e non è il caso che Condizione.`)
  - Esempio:
    ```le
    una persona ha diritto al sussidio
        se la persona ha un reddito basso
        a meno che la persona riceve altri sussidi.
    ```
- **Quantificazione universale:**
  ```le
  per tutti i casi in cui
      <condizione 1>
      <condizione 2>
  è il caso che
      <conseguenza>
  ```

Le frasi dopo `che` (`non è il caso che`, `a meno che`, `è il caso che`) si scrivono
all'indicativo, come qualunque altra condizione: `a meno che la persona riceve altri
sussidi`, non `riceva`. Il congiuntivo non corrisponde al modello (§18).

## 5. Aggregati
Un aggregato calcola un valore da un insieme completo di risposte.
- **Operatori:** `somma`, `conteggio` (o `conto`), `media`, `minimo` (o `min`),
  `massimo` (o `max`), `lista`.
- **Sintassi:** `<Variabile> è la <operatore> di ogni <Variabile> tale che <condizione>`.
  Si scrive `è la somma`, `è la media`, `è la lista`, ma `è il conteggio`, `è il minimo`,
  `è il massimo`: le due forme dell'articolo sono parole chiave.
- **Esempio:**
  ```le
  il totale di una persona è un importo T
      se la persona guadagna un reddito
      e T è la somma di ogni I tale che
          la persona paga I.
  ```
  Con i fatti `anna paga 50.`, `anna paga 20.` e `anna paga 30.`, il totale di anna è
  100.
- **Liste:** `L è la lista di ogni I tale che anna paga I` dà le risposte stesse, come
  lista. I valori restano nell'ordine in cui il sistema li trova, che è l'ordine dei
  fatti e delle regole che li danno. Un valore trovato due volte compare due volte. La
  lista di niente è la lista vuota, `[]`. Una risposta mostra una lista con le virgole
  tra i valori: `[50, 20, 30] è la lista di ogni I tale che anna paga I`. Si veda
  `examples/moreExamples/language/aggregates/lists.le` (in inglese).
- **Niente da aggregare:** quando nessuna risposta soddisfa la condizione, la somma e
  il conteggio valgono 0, e la lista è `[]`. Il minimo, il massimo e la media di niente
  non esistono, quindi la condizione fallisce e la regola non dà risposte. (Prima del
  29 settembre 2026 questi valori erano 0, così «il primo pagamento dopo la scadenza»
  era il tempo 0 quando quel pagamento non c'era.)
- **Portata:** le condizioni di `tale che` sono le righe rientrate sotto di esso. Una
  riga allo stesso livello dell'aggregato (`e N > 3`) è una condizione che viene dopo
  l'aggregato. Lo stesso vale quando l'aggregato è la prima condizione, sulla riga
  dell'intestazione, e in una sezione di interrogazione, il cui corpo può cominciare
  con un aggregato:
  ```le
  interrogazione totale è:
      un numero N è la somma di ogni I tale che
          una persona paga I
      e N > 12.
  ```
- **Prima si nomina la cosa.** Nella regola
  `l'importo massimo per una voce è un importo P se P è il massimo di ogni V tale che il beneficio della voce è V`
  nessuna condizione prima dell'aggregato dice quale voce, quindi l'aggregato usa i
  benefici di tutte le voci insieme, e la regola dà una sola risposta, per nessuna voce
  in particolare. Si nomina prima la voce:
  `se una pretesa ha la voce e P è il massimo di ogni V tale che ...`. Il verificatore
  dà un avviso per la prima forma (`unbound_aggregate_variable`).
- **Risposte e spiegazioni** mostrano un aggregato come una frase, con il valore
  trovato e le condizioni. Quando un nome indica la cosa che l'aggregato conta o somma,
  la frase usa `il <nome>` in quelle condizioni, con l'articolo accordato:
  l'interrogazione `N è il conteggio di ogni persona tale che la persona è felice`
  risponde `2 è il conteggio di ogni persona tale che la persona è felice`.

## 6. Variabili e costanti
- **Variabili:**
  - Esplicite: `*la mia variabile*`
  - Implicite: `una persona`, `qualche persona`, `ogni persona`, `quale persona`, e
    anche `la persona`, ma **solo come rimando**: si veda il §6.0.
  - Speciali: `chi`, `cosa`, `quando`, `dove`.

### 6.0 Descrizioni definite: rimando o costante globale
Un gruppo **indefinito** (`una persona`, `un importo`, `qualche coniglio`) *apre* una
variabile. Un gruppo **definito** (`la persona`, `il coniglio bianco`) non apre mai una
variabile: è una variabile solo quando la *stessa frase* ha aperto prima una variabile
con quel nome. Altrimenti il gruppo definito è il nome di una **costante globale**:
l'unico individuo a cui il gruppo si riferisce, scritto con il suo articolo
(`il coniglio bianco`). È lo stesso individuo in tutte le regole, gli scenari e le
interrogazioni del programma.

```le
un coniglio ha fretta
    se il coniglio è in ritardo per un appuntamento.    % "il coniglio" = la variabile della conclusione

una persona cade nella tana del coniglio
    se la persona segue il coniglio bianco              % "il coniglio bianco" = una costante,
    e il coniglio bianco è in ritardo per il tè.        % e così "il tè"
```
La seconda regola parla di **un** coniglio. Il fatto di scenario
`il coniglio bianco è in ritardo per il tè.` riguarda lo stesso individuo, perché in uno
scenario un gruppo definito è sempre stato una costante. Con quel fatto e
`alice segue il coniglio bianco.`, l'interrogazione
`quale persona cade nella tana del coniglio` risponde `alice`, e
`quale coniglio ha fretta` risponde `il coniglio bianco`. Si veda, in inglese,
`examples/moreExamples/language/templates/white_rabbit.le`.

Conseguenze importanti di questa regola:
- Conta l'ordine nella frase, non solo la presenza del nome: il gruppo che apre la
  variabile deve venire prima. Il sistema legge la conclusione di una regola prima
  delle condizioni, e le condizioni da sinistra a destra; LE si scrive di solito in
  quest'ordine.
- Un rimando scritto male (`la presona`) non diventa più una variabile che corrisponde
  a tutto senza alcun messaggio: diventa una costante che nessun'altra parte del
  programma usa, e la regola non si applica mai.
- Per usare come variabile un gruppo definito che nulla apre, lo si nomina
  esplicitamente: `*il coniglio bianco*` (§6.1).

L'elisione e la preposizione articolata non cambiano il rimando: `l'importo` rimanda a
`un importo`, e `del cliente` rimanda a `un cliente` (§18).

### 6.1 Nomi e tipi delle variabili
Un gruppo variabile può avere un **nome** e un **tipo**, così più variabili possono
avere lo stesso tipo e restare distinte:
- **Tipo** = il **nome principale** del gruppo. Il gruppo intero è il **nome** della
  variabile: decide se due gruppi parlano della stessa cosa, e il sistema lo mostra
  sullo schermo.
- **Qualificatore iniziale:** un ordinale (`primo`, `secondo`, …, `decimo`, e i
  femminili `prima`, `seconda`, …), o uno di `altro`, `altra`, `nuovo`, `nuova`,
  `precedente`, `prossimo`, `prossima`, `successivo`, `successiva`, `attuale`,
  `ultimo`, `ultima`, `stesso`, `stessa`, `originale`, `unico`, `unica`, davanti al
  nome. Un qualificatore indica una variabile dello stesso tipo ma distinta dalle
  altre: `una prima persona` e `una seconda persona` sono **due variabili diverse,
  entrambe di tipo `persona`**, e il sistema accetta un valore `persona` in ciascuno dei
  due spazi.
  - `*una prima persona* è amica di *una seconda persona*`: due argomenti `persona`.
    Si veda `examples/moreExamples/language/templates/named_vars.le` (in inglese).
- **Convenzione dell'identificatore in maiuscolo:** un nome breve alla fine, una
  lettera maiuscola o una parola breve tutta in maiuscolo, è il nome della variabile;
  il nome o i nomi che lo precedono sono il tipo. `una persona X` e `una persona Y`
  sono due variabili diverse di tipo `persona`; lo stesso vale per `un numero N` e
  `una data D`.
- **I tipi di più parole** (senza qualificatore iniziale e senza identificatore alla
  fine) restano interi: `un danno fisico` ha il tipo `danno fisico`, e
  `un costo di riparazione` ha il tipo `costo di riparazione`.
- **Al massimo cinque parole.** Dopo l'articolo, un gruppo variabile ha al massimo
  cinque parole, senza contare un qualificatore iniziale. Il sistema legge un gruppo
  più lungo come parole, cioè come una costante.
- Quando lo *stesso* gruppo ricompare (`una prima persona` … `la prima persona`), si
  riferisce allo stesso individuo, come nel §2.

### 6.2 Controllo dei tipi
Il sistema usa il **tipo** di una variabile (§6.1) per rifiutare i valori che non sono
di quel tipo. Il controllo è **tardivo**: avviene quando l'argomento ha un valore. È
anche **tollerante**: rifiuta un valore solo quando c'è un conflitto chiaro, e accetta
sempre un valore di tipo sconosciuto. Il sistema cerca i fatti `is_a` nella **base di
conoscenza** e nei fatti di scenario della **sessione** in corso.

- **Valori di istanza.** Un valore ha un tipo noto quando un fatto `is_a`, come il
  fatto di scenario `questo pagamento è un pagamento`, gli dà quel tipo. Il sistema
  accetta un valore così in uno spazio di tipo `T` solo quando il valore *è un* `T`:
  direttamente, attraverso la tassonomia `is_a`, o perché i nomi principali coincidono.
  Per esempio il sistema **rifiuta** un valore dichiarato `pagamento` in uno spazio per
  un `importo`. Accetta in ogni spazio un valore **senza** tipo noto.
- **Valori che sono tipi.** Un valore può essere esso stesso un *tipo*, come nel
  ragionamento su una tassonomia (`*sotto* è un *sopra*`). Un valore così deve essere un
  sottotipo del tipo dello spazio, ma solo quando il tipo dello spazio fa parte della
  tassonomia, cioè quando qualcosa è un `T`, o `T` è qualcosa. Un tipo segnaposto come
  `sopra`, che nulla è e che non sta sopra né sotto un altro tipo, non pone condizioni,
  quindi il sistema accetta in quello spazio un tipo vero come `drago`.
- **Tipi universali.** `any` e i tipi universali `thing`, `object`, `entity`, `asset`,
  `element` accettano tutti i valori. Questi nomi interni restano in inglese.
- **Tenere separate le regole che concludono la stessa relazione.** Quando le
  conclusioni di due regole concludono una relazione ma dichiarano **tipi di argomento
  diversi**, il tipo tiene separate le regole. Per esempio, con queste due regole:
  ```le
  un pagamento a fronte di una pretesa se il pagamento riguarda la pretesa.
  un importo a fronte di una pretesa se l'importo riguarda la pretesa.
  ```
  il fatto `questo pagamento riguarda questa pretesa`, insieme a
  `questo pagamento è un pagamento`, corrisponde **solo** alla prima regola, perché la
  conclusione della seconda chiede un `importo` e rifiuta `questo pagamento`. Il sistema
  controlla così la conclusione di una regola **solo quando i modelli non concordano**
  sul tipo di uno spazio, come qui, dove il primo argomento è un `pagamento` in un
  modello e un `importo` nell'altro. Quando i modelli concordano, il tipo non può
  distinguere una regola dall'altra, e il sistema non controlla la conclusione. Un unico
  modello `affiliata` ne è un esempio: una `società` può legittimamente fare da
  `affiliata`.

In una spiegazione il sistema mostra un controllo di tipo come l'affermazione che
controlla, per esempio `questo pagamento è un pagamento`.

- **Costanti:**
  - Nomi propri: `Alice`, `Bob`
  - Testi: `"Buongiorno"`, `'Mondo'`
  - Numeri: `42`, `3,14`, `18.500,50` (virgola decimale, punto delle migliaia: §18)
  - Date: `2023-10-27`

### 6.3 Una variabile in un fatto: «ogni», non «uno»
Un gruppo indefinito (`una persona`, `un importo`, `qualche persona`) apre una
variabile in ogni frase. Il significato della variabile cambia con la posizione del
gruppo:

- **In una condizione di una regola**, una variabile che non compare nella conclusione
  significa «ce n'è uno». `una persona è felice se la persona ha un gatto` è vera quando
  la persona ha almeno un gatto.
- **Nella conclusione di una regola, e in un fatto**, una variabile significa «ogni».
  Il fatto `una persona ama i gatti.` dice che ogni persona ama i gatti. I fatti
  `qualche persona ama i gatti.` e `ogni persona ama i gatti.` hanno lo stesso
  significato, anche se in italiano «qualche» non vuol dire «ogni». L'interrogazione
  `42 ama i gatti` riesce con ciascuno di questi fatti.

LE non ha un fatto che significhi «un individuo, di cui non si sa il nome, ama i
gatti». Con la destinazione Prolog, ogni variabile di un fatto o di una conclusione
vale per tutti i valori. Per dire che un individuo così esiste, gli si dà un nome:

```le
persona uno ama i gatti.
```

Per dire che la frase vale per ogni individuo, si scrive una regola con una
condizione, così il lettore vede che la frase è generale:

```le
una persona ama i gatti
    se la persona è residente.
```

Il verificatore dà un avviso per un fatto con una variabile (`single_variable_fact`),
nella base di conoscenza e in uno scenario. Dà un avviso anche per una regola in cui
nessuna condizione nomina una variabile della conclusione
(`unnamed_conclusion_variable`): `una persona ama i gatti se il tempo è bello.`
significa «ogni persona». Si veda [Warnings](../guide/warnings.md) (in inglese).
`qualsiasi persona` non è una variabile: il sistema legge le due parole come il nome di
un individuo.

Non si usa `qualche` in un fatto o nella conclusione di una regola. Un altro sistema
che legge LE può dare a `qualche` il significato «ce n'è uno» in queste posizioni, e
allora lo stesso programma dà risposte diverse nei due sistemi. Un programma che nomina
i propri individui dà le stesse risposte in entrambi. Un esempio, in inglese, è
`examples/moreExamples/collections/logical-thinking-talk/leniency.le`.

## 7. Aritmetica e confronti
- **Calcolo:** `+`, `-`, `*`, `/`, `( )`, la divisione intera `//` e il resto `mod`
  (`S = B // 3 + B mod 3`). I contratti che tengono un numero fisso di decimali usano
  questa aritmetica (sulla rete Ethereum, per esempio, un importo è un numero intero di
  una piccola unità: 1 ether vale 10^18 wei).
- **Funzioni aritmetiche:** `ceiling`, `floor`, `round`, `truncate`, `integer`, `abs`,
  `sign` e `sqrt` prendono ciascuna un argomento tra parentesi, e `min` e `max` ne
  prendono due (sotto), come in
  `il risultato = il multiplo * ceiling(l'importo / il multiplo)`. Prolog le calcola con
  `is/2` mentre l'interrogazione è in corso. I loro nomi restano in inglese.
- **Costanti e funzioni come operandi:** il nome di una costante (§2.3) e una funzione
  scritta senza l'ultimo spazio (§2.4) possono essere operandi:
  `l'importo = il prezzo di una tazza da 200 ml + 5`.
- **Confronto:** `=`, `>`, `<`, `>=`, `<=`, `==`, `!=` (`==` è `è uguale a`, `!=` è
  `è diverso da`). Un'espressione può stare **da ciascun lato**: `N mod 3 = 2`,
  `2 = N mod 3`, `N mod 3 == 2` e `N mod 3 è uguale a 2` calcolano tutti `N mod 3` e
  confrontano i numeri. Quando un lato non ha ancora un valore, `=` gli dà il valore
  dell'altro, come in `R = N mod 3`. Il sistema confronta i valori che non sono
  espressioni (nomi, testi, date) esattamente come sono scritti.
- **Nomi di variabili nelle espressioni:** in un'espressione aritmetica il sistema
  prende una parola per una variabile solo quando è un **identificatore**: una lettera
  maiuscola o una parola breve tutta in maiuscolo (§6.1), come in `ENT = ETI * ATR - TO`.
  Una parola descrittiva in minuscolo, come `importo`, fa parte di un *tipo* e non è il
  nome di una variabile, quindi in un'espressione non è la stessa cosa di una variabile
  della conclusione. Per le variabili aritmetiche si usano identificatori (`A`, `IMP`),
  oppure gruppi definiti come `il reddito`, che rimandano a una variabile della stessa
  frase.
- **Modelli di sistema** (`i18n/system_templates.csv`):
  - `*V1* è uguale a *V2*`
  - `*V1* non è uguale a *V2*`, `*V1* è diverso da *V2*`, `*V1* è diversa da *V2*`
  - `*V1* è superiore o uguale a *V2*` (numeri)
  - `*V1* è inferiore o uguale a *V2*` (numeri)
  - `*V1* è superiore a *V2*` (numeri)
  - `*V1* è inferiore a *V2*` (numeri)
  - `*V1* è posteriore o uguale a *V2*` (date)
  - `*V1* è anteriore o uguale a *V2*` (date)
  - `*V1* è posteriore a *V2*` (date)
  - `*V1* è anteriore a *V2*` (date)
  - `*V1* è *V2* giorni dopo *V3*` (date e numeri)
  - `*V1* è *V2* mesi dopo *V3*` (mesi di calendario, per le date). Quando V3 e V2
    sono noti, il sistema calcola V1: conserva il giorno del mese se il mese successivo
    ha quel giorno, e altrimenti usa l'ultimo giorno del mese (31 agosto più 6 mesi è
    il 28 febbraio). Quando le due date sono note, il sistema calcola V2 come il numero
    di mesi INTERI tra loro (il 28 febbraio è 6 mesi dopo il 28 agosto, ma il 27
    febbraio è solo 5 mesi dopo). Una scadenza si scrive
    `un limite è 6 mesi dopo la data e l'altra data è anteriore o uguale al limite`,
    non come «183 giorni»: sei mesi dopo il 28 agosto sono 184 giorni.
  - `*V1* è noto`, `*V1* è nota`
  - `*V1* è il caso` (V1 è una frase). Dimostra la frase contenuta in una variabile:
    `la frase è il caso`.
  - `*V1* è in *V2*` (V1 è uno degli elementi della lista V2):
    `il colore è in [rosso, giallo, blu]`
  - `*V1* inizia con *V2*`: `il codice inizia con "IT"`
  - `il minimo di *V1* e *V2* è *V3*` (numeri)
  - `il massimo di *V1* e *V2* è *V3*` (numeri)
- **`min` e `max`** prendono due argomenti tra parentesi, separati da una virgola:
  `il pagamento = min(l'importo dopo la franchigia, il limite)`. Sono anch'esse
  funzioni aritmetiche, quindi i loro argomenti possono essere formule, funzioni (§2.4)
  e costanti (§2.3), e l'una può stare dentro l'altra:
  `P = min(max(R - la franchigia, 0), il limite)`. Una parola `min` o `max` non seguita
  da una parentesi è una parola come le altre. Le condizioni
  `il minimo di A e B è C` e `il massimo di A e B è C` hanno lo stesso significato e
  restano valide, ma LE per LPS non le sa tradurre: in un programma per LPS si scrivono
  `min` e `max`. Le espressioni di importo del §19.4 (`fino a`, `meno`,
  `il minore dei due`) diventano queste funzioni.

### 7.1 Date e confronti tra date
Il Logical English tratta una data come un valore a sé, come un numero o un nome:
- **Rappresentazione:** il sistema riconosce una data quando legge il documento, nella
  forma `AAAA-MM-GG` (`2021-10-09`). Internamente la conserva come un termine
  `date(Anno, Mese, Giorno)`, per esempio `date(2021, 10, 9)`. La forma italiana
  `09/10/2021` non è una data.
- **Tipi:** `date` è un tipo ordinario. Quando un modello dichiara una variabile come
  `*una data*`, il sistema aggiunge da sé il tipo ai tipi del programma, come fa per il
  tipo di ogni spazio di un modello (`le_type/1`, §13).
- **Confronti:** i modelli di sistema confrontano due date secondo il loro ordine nel
  tempo:
  - `*V1* è posteriore a *V2*` (corrisponde a `le_gt`)
  - `*V1* è anteriore a *V2*` (corrisponde a `le_lt`)
  - `*V1* è posteriore o uguale a *V2*` (corrisponde a `le_ge`)
  - `*V1* è anteriore o uguale a *V2*` (corrisponde a `le_le`)
  Ognuno diventa uno degli operatori di confronto standard di Prolog (`@>`, `@<`,
  `@>=`, `@=<`), che confrontano i termini `date(A, M, G)` nel giusto ordine
  temporale.

Esempio, con una scadenza calcolata:
```le
il limite di una pratica è una data L
    se la pratica è presentata in data una data D
    e L è 6 mesi dopo D.
```
Con i fatti `p1 è presentata in data 2026-01-15.` e
`p2 è presentata in data 2025-08-31.`, i limiti sono `2026-07-15` e `2026-02-28`. Il
§18 dice perché il modello scrive `in data` davanti alla data.

## 8. Tassonomia (ontologia)
- **Gerarchia «è un»:** `<sottotipo> è un <supertipo>` o `<sottotipo> è una <supertipo>`,
  nella sezione `la tassonomia è:`.
- **Esempio:**
  ```le
  la tassonomia è:
      uno studente è una persona.
  ```

## 9. Parole ignorabili
Quando confronta una frase con un modello, il sistema ignora alcune parole di
riempimento, così la frase si può scrivere in modo naturale (categoria `ignorable` di
`i18n/keywords.csv`):
- gli articoli `un`, `una`, `uno`, `il`, `lo`, `la`, `i`, `gli`, `le`;
- `sono`, `era`, `erano`, `fu`, `furono`;
- `ha`, `hanno`, `aveva`, `avevano`, `stato`, `stata`.

Le elisioni e le preposizioni articolate si sciolgono prima del confronto (§18), quindi
`l'` conta come `lo`, e `nel` come `in il`.

## 10. Commenti
- **Commenti di riga:** `%`. Il carattere `#` comincia un commento solo all'inizio di
  una riga dentro una sezione; prima della prima sezione, o dopo una frase sulla stessa
  riga, dà l'errore `unknown_section` (lo stesso accade in inglese). `%` vale ovunque.
- **Commenti a blocco:** `/* ... */`

**Avvisi legali.** Un commento che comincia con una delle parole `Copyright`, `©`,
`(c)`, `Licenza`, `Avvertenza`, `Avviso legale` o `Esclusione di responsabilità`, in
maiuscolo o in minuscolo, è un **avviso legale** (categoria `notice` di
`i18n/keywords.csv`). Le forme inglesi, come `Licensed under` o
`SPDX-License-Identifier:`, valgono solo in un programma inglese. L'avviso continua fino alla prima riga di commento vuota e non ha
effetto sul programma. Serve a dare il copyright, la licenza o un'esclusione di
responsabilità del programma:

```le
% Copyright 2026 Esempio Srl. Tutti i diritti riservati.
% Licenza Apache, versione 2.0.
%
% Un commento ordinario.
```

Un documento leggibile del programma (**File ▸ Salva come documento leggibile…**)
omette i commenti ordinari, perché un commento può essere una nota privata
dell'autore, ma mostra sempre gli avvisi legali. Si veda
[Readable documents](../guide/readable-documents.md) (in inglese).

## 11. Meta-modelli
Un modello può prendere una frase intera come uno dei suoi argomenti.
- **Parole chiave:** `dice`, `che`.
- **Esempio:** il modello `*una persona* dice che *una frase*.` e la regola di
  `examples/it/cittadinanza.le`:

<!-- from: examples/it/cittadinanza.le lines 25-28 -->
```le
una persona è il padre di una altra persona
se una terza persona dice
    che la persona è il padre di la altra persona
    e la terza persona è qualificata per determinare la paternità.
```
Con i fatti `Harry dice che Harry è il padre di John.` e
`Harry è qualificata per determinare la paternità.`, Harry è il padre di John.
- **È il caso che:** apre la conseguenza di una quantificazione universale, o mette
  un'affermazione al suo interno.

## 12. Test e risposte attese
Uno scenario può indicare le risposte che un'interrogazione deve dare; l'esecutore dei
test le controlla.
- **Sintassi:**
  `<NomeInterrogazione> attende risposte ["Risposta 1", "Risposta 2"] e sconosciuti ["Sconosciuto 1"].`
  La parte `e sconosciuti [...]` è facoltativa, come la parola `risposte`. Si può
  scrivere anche `e sconosciute`.
- **Le risposte, con qualsiasi sconosciuto:**
  `<NomeInterrogazione> attende risposte ["Risposta 1"] e qualsiasi sconosciuto.`
  (o `e qualunque sconosciuto`). Senza una parte `e sconosciuti [...]`, una risposta
  attesa dice anche che le risposte non dipendono da sconosciuti. Con
  `e qualsiasi sconosciuto` il test controlla solo le risposte: una risposta che dipende
  da sconosciuti passa, quali che siano. Questa forma serve quando ci si aspetta un
  cambiamento in ciò da cui una risposta dipende ma non nella risposta, per esempio in
  un programma le cui condizioni non sono ancora tutte tradotte in regole.
- La riga nomina direttamente l'interrogazione, **senza** `interrogazione` davanti. (Il
  sistema segnala una parola chiave di sezione all'inizio come risposta attesa fuori
  posto.)
- **Le interrogazioni di inversione** (§17.7) indicano gli insiemi minimi di
  cambiamenti attesi:
  `<NomeInterrogazione> attende cambiamenti [["aggiungere: <fatto>"], ["togliere: <fatto>", "aggiungere: <fatto>"]].`
- **Come si scrive una risposta attesa.** Una risposta attesa si scrive come la frase
  che l'interrogazione produce, ma il confronto scioglie le elisioni e le preposizioni
  articolate da entrambe le parti: `"Marco nasce nel Regno Unito"` corrisponde alla
  risposta `Marco nasce in il Regno Unito` (§18). Un numero si scrive con la virgola
  decimale e **senza** il punto delle migliaia: `"2000000 è grande"` passa,
  `"2.000.000 è grande"` no.
- **Quando si eseguono:** l'esecutore dei test (`runTests`, `runTestsFor/2`) esegue tutte
  le risposte attese. Anche la verifica, che avviene ogni volta che l'editor carica un
  programma, le esegue, entro un tempo limitato (l'opzione Prolog
  `le_verify_tests_seconds`, 5 secondi se non diversamente impostata). Allo scadere del
  tempo il sistema interrompe il test in corso, e segnala una volta, con l'avviso
  `tests_not_run`, i test non eseguiti e quello interrotto: così un programma con molti
  scenari, o con un test lento, si apre comunque in fretta. L'esecutore dei test esegue
  tutti i test per intero.
- **Numeri con decimali.** Quando un numero atteso ha dei decimali, una risposta passa se
  il suo numero, arrotondato a quel numero di decimali, è il numero atteso:
  `["la rata di p1 è 2398,20"]` passa quando la risposta è 2398,2021006110276. Chi
  scrive i test indica un importo al centesimo, come fanno i casi di prova di altri
  sistemi di regole. L'aritmetica del sistema conserva tutte le cifre. Il sistema
  confronta prima il testo esatto, e un numero intero (`2398`) sempre esattamente.
- **Esempio**, da `examples/it/cittadinanza.le`:

<!-- from: examples/it/cittadinanza.le lines 30-35 -->
```le
scenario alice è:
    John nasce in il Regno Unito in 2021-10-09.
	2021-10-09 è posteriore alla data di riferimento.
	Alice è la madre di John.
	Alice è cittadina britannica in 2021-10-09.
    uno attende risposte ["John acquisisce la cittadinanza britannica in 2021-10-09"].
```
Le altre forme sono `due attende ["John è cittadino britannico"].` e
`tre attende ["…"] e qualsiasi sconosciuto.`

## 13. Predicati di sistema
Il Logical English offre alcuni predicati predefiniti, cioè relazioni con un nome che
il sistema stesso definisce. Sono gli stessi in tutte le lingue, con i nomi Prolog in
inglese. Un programma li usa con la parola chiave `prolog` (§15.6); con essi un
programma può anche porre domande su sé stesso.

- **`le_my_kb(KB)`**: dà a `KB` il nome della base di conoscenza in esecuzione.
- **`le_my_id(ID)`**: dà a `ID` l'identificatore della regola o del fatto che il sistema
  sta usando.
- **`le_type(Type)`**: vero quando `Type` è un tipo definito dalla tassonomia o dai
  modelli.
- **`is_a(Subtype, Supertype)`**: vero quando `Subtype` sta sotto `Supertype` nella
  tassonomia.
- **`le_source_element(RuleID, Designator, Goal)`**: dice a quale condizione di una
  regola numerata si riferisce ogni designatore (come `1.1.a`).
- **`le_source_section(SectionName, RuleID)`**: dà la sezione di ogni regola (§3.1). Una
  regola senza segnale di sezione sopra di sé è in `main`.
- **`le_source_info(Ref, Start, End, ID)`**: dà la posizione nel file sorgente (il primo e
  l'ultimo carattere) e l'identificatore della regola o del fatto.
- **`le_issue(Severity, Type, Description, Fix, Start, End)`**: un problema, errore o
  avviso, trovato dal sistema leggendo o controllando il programma.
- **`le_dict(dict(FunctorArgs, NamedTypes, WordsAndVars))`**: contiene un modello nella
  forma interna del sistema.
- **`le_kb(Name)`**: contiene il nome che il sorgente dà alla base di conoscenza.
- **`scenario(Name, Facts)`**: contiene i fatti di uno scenario con nome.
- **`query_info(Name, Goal, Items)`**: contiene i dati del sistema su un'interrogazione
  con nome.
- **`le_expected(QueryName, ScenarioName, ExpectedAnswers)`**: contiene le risposte che
  un'interrogazione deve dare in uno scenario.
- **`ontology(Content)`**: contiene la sezione della tassonomia esattamente come è
  scritta.

## 14. Risorse incluse
Un programma Logical English può includere altri programmi LE con un'intestazione
`include queste risorse:`.
- **Sintassi:**
  ```le
  la base di conoscenza tassa include queste risorse:
      regole_tassa.
  ```
- **Risorse:** una risorsa è un percorso relativo al programma (per esempio
  `regole_tassa`), o un indirizzo web
  (`https://le2.logicalcontracts.com/source/royal_family`). Non serve scrivere `.le`
  alla fine. Più risorse si separano con virgole.
- **Comportamento:** il sistema aggiunge le regole, i fatti, i modelli e la tassonomia
  inclusi alla base di conoscenza che li include, e li usa per rispondere. Ignora gli
  scenari e le interrogazioni di una risorsa inclusa; per averli si usa
  `include questi scenari:` (§14.3).
- **La stessa lingua.** Una risorsa deve essere scritta nella lingua del programma che
  la include. Non ancora disponibile in Italiano Logico: le risorse scritte in inglese,
  cioè le librerie di `lib/` (§14.2), le ontologie pubblicate (§14.6) e la libreria dei
  precedenti (§17.8). Il sistema legge la prima riga inglese della risorsa come una
  sezione sconosciuta e segnala l'errore `unknown_section`, con il nome della risorsa e
  la riga (`temporal.le, line 1`).
- **Transitività:** una risorsa inclusa può includerne altre, fino a una lunghezza
  massima della catena (l'opzione Prolog `le_include_max_depth`, 5 se non diversamente
  impostata). Il sistema riconosce una risorsa inclusa due volte, o un cerchio di
  inclusioni, e la salta. Il percorso di ogni risorsa è **relativo al file che la
  include**, cioè alla cartella di quel file, o alla sua cartella sul web.
- **Limite sui percorsi locali:** una risorsa può essere un file sullo stesso computer
  solo se si trova sotto la cartella del file che la include, o se è un file che tutti
  gli utenti possono leggere sul server, come permette `restricted_paths`. Il limite non
  vale per una risorsa a un indirizzo `http(s)` su un altro computer.
- **Posizioni nel sorgente:** ogni risorsa `.le` inclusa ha un proprio intervallo di
  posizioni dei caratteri. Il sistema sposta le posizioni dei caratteri della risorsa in
  quell'intervallo (un multiplo di `le_grammar:resource_offset_unit/1`, un intervallo per
  risorsa, `le_kbs:resource_base/2`), così non confonde mai i dati di una risorsa (dove
  comincia e finisce una regola, il suo identificatore, una condizione, un problema,
  l'origine di un fatto) con quelli del documento che la include. Ogni risposta
  dell'indirizzo `/leapi` del server marca un intervallo in una risorsa con `resource`,
  `resourceExample`, `resourceLine`, `resourceStart` e `resourceEnd`
  (`le_kbs:annotate_resource_ranges/2`). Per un passo di una spiegazione, un nodo del
  grafo e **Mostra definizione**, l'editor apre allora la risorsa a quella riga in una
  nuova scheda, invece di selezionare testo nel documento sullo schermo. L'editor mostra
  i problemi di una risorsa sulla sezione `include queste risorse:`. Un messaggio
  stampato indica il file e la riga, `(regole_tassa.le, line 5)`.

### 14.1 Risorse Prolog (`.pl`)
Una risorsa il cui nome termina con `.pl` (un file o un indirizzo web) è una **risorsa
Prolog**: dà a una base di conoscenza LE un file di fatti e predicati Prolog, per
esempio una grande tabella di consultazione. Il programma LE usa quel file attraverso
un *livello sottile*: pochi modelli e regole le cui condizioni sono goal `prolog`
(§15.6). Il programma principale include il livello, e il livello include il file `.pl`:
```le
% livello.le
il linguaggio obiettivo è: prolog.
la base di conoscenza livello include queste risorse:
    cap_regioni.pl.
i modelli sono:
    *un codice* è nella regione *una regione*.
la base di conoscenza livello include:
    un codice è nella regione una regione se
        prolog codice_regione(il codice, la regione).
```
Con il file `cap_regioni.pl` che contiene `codice_regione(mi1, lombardia).`, e un
programma principale che include `livello` e ha la regola
`una persona abita in una regione se la persona abita al codice un codice e il codice è nella regione la regione`,
il fatto `anna abita al codice mi1.` dà la risposta `anna abita in lombardia`.
- **Il sistema conserva soltanto le clausole del file, non lo esegue mai** (non usa mai
  `consult`). Le conserva in un modulo a parte, con un nome ricavato dal contenuto del
  file, che una sessione di ragionamento poi importa. Durante il caricamento il sistema
  obbedisce solo a tre direttive: `dynamic/1`, `discontiguous/1` e
  `use_module(library(...))`. Toglie una direttiva `:- module(...)`, con un avviso, e
  carica le clausole che seguono; salta tutte le altre direttive, con un avviso. Così un
  file `.pl` venuto da altrove non può eseguire codice per il solo fatto di essere
  incluso.
- **Sicurezza durante un'interrogazione:** `library(sandbox)` controlla ogni goal di una
  condizione `prolog` prima che venga eseguito. Il controllo lascia eseguire i predicati
  di LE stesso, che leggono dati e non cambiano nulla. Un'installazione che si fida dei
  propri programmi può disattivarlo impostando l'opzione Prolog `le_sandbox_prolog` a
  `false`.
- **Un solo caricamento:** il sistema carica di nuovo un file `.pl` quando l'ora della
  sua ultima modifica è più recente. Scarica un file `.pl` a un indirizzo web una volta
  per ogni avvio del server, così, quando si modifica il programma LE, non ricarica un
  grosso file di fatti.
- Si veda, in inglese, `examples/moreExamples/language/includes/prolog_resources/`
  (codici postali: programma principale → livello sottile → fatti `.pl`).

### 14.2 Librerie distribuite (`lib/`)
Una libreria è una risorsa LE ordinaria conservata in `lib/`. Il sistema copia una
libreria nella cartella del programma che la include (per i traduttori la copia la fa
`le_migration:copy_library/2`), così un programma e le sue librerie stanno in una sola
cartella.

Non ancora disponibile in Italiano Logico: le librerie sono scritte in inglese, e solo
un programma in inglese le può includere (§14); un programma italiano che include
`temporal` riceve l'errore `unknown_section` sulla prima riga della libreria. Questo
elenco dice che cosa offre ciascuna; i suoi modelli sono nel §14.2 di
[language.md](language.md).
- **`lib/temporal.le`** (+ `temporal.pl`): date, periodi e *lock time*. L'età in una
  data, gli anni, i mesi e i giorni interi tra due date, una data alcuni anni o mesi di
  calendario dopo un'altra, l'appartenenza a un periodo, una data negli ultimi mesi o
  giorni prima di un'altra, il primo e l'ultimo giorno di un mese, l'anno, il mese e il
  giorno della settimana di una data, gli anni bisestili e i *lock time* di Bitcoin.
  Calcola anche con le durate nella forma ISO 8601 (`"P12M"`, `"P20D"`, `"PT72H"`), le
  date di un ritmo, una data senza anno («30 settembre») e i **momenti**, cioè date con
  un'ora del giorno scritte come testo (`"2026-03-01T14:30"`). Ogni modello è risolto
  dal predicato di `temporal.pl` con il suo nome, quindi la libreria fa parte di LE di
  base. Si veda `testing/fixtures/temporal/uses_temporal.le`.
- **`lib/text.le`** (+ `text.pl`): testi. L'unione degli elementi di una lista, il
  testo di un valore, la lunghezza di un testo, un testo che contiene o che termina con
  una parte (`inizia con` fa parte di LE stesso, §7), le parti di un testo divise da un
  separatore. I sistemi di regole che i traduttori leggono compongono così messaggi e
  HTML. Si veda `testing/fixtures/libraries/uses_text_maths_lists.le`.
- **`lib/maths.le`** (+ `maths.pl`): la potenza di un numero. Le espressioni di LE non
  hanno l'elevamento a potenza (per esempio, per la rata di un mutuo, 1,005 alla -360).
- **`lib/feel.le`** (+ `feel.pl`): le funzioni predefinite di FEEL, il linguaggio delle
  espressioni di DMN, che le altre librerie non hanno: date scritte come testo, parti di
  testi, funzioni sulle liste, i modi di arrotondamento di FEEL, numeri pari e dispari,
  `all()` e `any()` a tre valori. Il traduttore DMN la usa. Si veda
  `testing/fixtures/feel/uses_feel.le`.
- **`lib/lists.le`** (+ `lists.pl`): una lista come un elemento seguito da un'altra
  lista, per costruirla un elemento alla volta, nelle due direzioni.
- **`lib/deontic.le`**: obblighi, permessi e divieti (la libreria dei modelli deontici).
  Un programma conclude le affermazioni deontiche; la libreria dice quando
  un'affermazione è violata (la frase di un obbligo non è il caso, o la frase di un
  divieto lo è), chi è inadempiente, e i diritti con il dovere corrispondente della
  controparte. Non dice nulla sul tempo. Il traduttore per LegalRuleML
  (`migration/legalruleml/`) scrive i suoi programmi con questa libreria.
- **`lib/lomo.le`** (+ `lomo.pl`): le parole di LOMO, la Legal Obligation Metadata
  Ontology delle istituzioni europee, e ciò che una descrizione LOMO significa: i tipi
  di regola, i collegamenti nei due sensi, chi agisce in quale ruolo, gli atti e gli
  articoli di un ELI, le date, i ritmi e il calendario, chi è vincolato in un caso, le
  condizioni di una regola, la deroga e gli obblighi di una parte. Include `temporal` e
  `deontic`. Il traduttore LOMO (`migration/lomo/`) scrive i suoi registri con questa
  libreria. Si veda [LOMO and Logical English](../integrations/lomo.md) (in inglese).

### 14.3 Scenari da altri file (`include questi scenari:`)
Un programma può prendere i suoi scenari e le sue interrogazioni da un altro file con
un'intestazione `include questi scenari:`.
- **Sintassi:**
  ```le
  la base di conoscenza tassa include questi scenari:
      casi/base.
  ```
- **Nomi dei file:** si scrivono come per `include queste risorse:` (§14). I percorsi, il
  limite sulla lunghezza della catena, il limite sui percorsi locali e l'estensione `.le`
  sono gli stessi.
- **Comportamento:** il sistema legge ogni file per intero. Ne conserva gli scenari e le
  interrogazioni, con le loro righe `attende`, e tutto ciò che conserva
  `include queste risorse:`: le regole, i fatti, i modelli e la tassonomia.
- **Un file di scenari può includere le regole che mette alla prova.** Si scrive
  `include queste risorse:` nel file di scenari, che allora si può anche aprire ed
  eseguire da solo. Quando il programma include le stesse regole, il sistema le legge
  una volta sola.
- **Gli scenari di una risorsa non sono inclusi.** Quando il file di scenari include una
  risorsa, il sistema ignora gli scenari e le interrogazioni di quella risorsa. Quando il
  file di scenari ha una propria riga `include questi scenari:`, il sistema conserva
  anche quegli scenari.
- **Ordine:** prima gli scenari del programma, poi quelli inclusi. Un'esecuzione che non
  sceglie uno scenario usa il primo.
- **I nomi devono essere diversi.** Quando due scenari, o due interrogazioni, hanno lo
  stesso nome, il sistema mostra un errore (`included_case_clash`) sulla riga
  `include questi scenari:`, con le due posizioni, per esempio
  `at line 11 and at fee_cases.le, line 8`.
- **Test:** i test degli scenari inclusi si eseguono con quelli del programma. La
  batteria dei test (`runTests`) esegue un file di scenari solo attraverso il programma
  che lo include, non da solo, perché il file può non avere regole proprie. Questo vale
  quando il programma è nella stessa cartella del file di scenari o in una cartella
  superiore.
- **L'editor:** l'elenco degli scenari mostra quelli inclusi. **Mostra definizione** sul
  nome di un file apre il file. L'editor mostra i problemi di un file di scenari sulla
  riga `include questi scenari:`.
- Si vedano, in inglese, `examples/moreExamples/language/includes/scenarios/` e
  `testing/test_include_scenarios.pl`.

Esempio: il programma principale include le regole e un file di scenari.
```le
il linguaggio obiettivo è: prolog.
la base di conoscenza tassa include queste risorse:
    regole_tassa.

la base di conoscenza tassa include questi scenari:
    casi/base.
```
Il file `casi/base.le`:
```le
il linguaggio obiettivo è: prolog.
scenario anna è:
    anna è iscritta.
    tassa attende ["anna paga la tassa di 5"].
interrogazione tassa è:
    quale persona paga la tassa di quale importo.
```

### 14.4 Tre modi di usare il testo di un altro file
Un documento può usare il testo di un altro file in tre modi, che la tabella confronta.

| | `include queste risorse:` | `estende` | File `.lps` compagno |
|---|---|---|---|
| Dove si usa | LE semplice e LE per LPS. | LE per LPS. LE semplice legge la riga, ma solo i controlli LPS la usano. | Solo LPS2. |
| Come lo chiede un documento | Una sezione prima della base di conoscenza. | `la base di conoscenza X estende B.` | Il documento non lo chiede: LPS2 usa `foo.lps` con `foo.le` perché i due file hanno lo stesso nome. |
| Dove sta il software | LE2 `le_kbs.pl`, `fetch_resources/3`. | LE2 `le_kbs.pl`, `fetch_base/4`; i controlli in `le_lps.pl`. | LPS2 `src/edges/lps_le.pl`. |
| Che cosa riceve il documento | I modelli, le regole, la tassonomia e le risorse del file. Per LPS anche le frasi `inizialmente` e le impostazioni. | Solo l'accordo: i modelli, le leggi, i vincoli e le regole senza tempo. | Clausole LPS e Prolog: `display/2`, `findall`, le impostazioni del motore. |
| Che cosa non riceve | Gli scenari e le interrogazioni. | Gli scenari, le interrogazioni, le frasi `inizialmente` e le impostazioni. | — |
| Capacità particolari | Una risorsa `.pl` dà clausole Prolog ai goal `prolog` (§14.1); solo il ragionatore di LE2 le usa, non la traduzione LPS. | `questa legge sostituisce la legge L di B.`, e gli avvisi `lps_replaces` e `lps_extends_clash`. | — |

`include questi scenari:` (§14.3) è un quarto modo: riceve tutto ciò che riceve
`include queste risorse:`, più gli scenari e le interrogazioni. Per LPS conserva anche
le frasi `inizialmente` del file, perché descrivono un caso.

### 14.5 Il contesto dei fatti: `il contesto dei fatti include queste risorse:`
Un testo spesso non usa le parole delle regole: l'annuncio di un negozio dice
«maglietta», le regole dicono «il tipo del capo è T-shirt». Il **contesto dei fatti** è
la conoscenza che collega i due vocabolari. Il sistema lo usa solo quando legge fatti
da un testo.

**Forma.**
```le
il contesto dei fatti include queste risorse:
    contesto/parole.
```
- I nomi si scrivono come per `include queste risorse:` (§14): un percorso relativo al
  programma, o un indirizzo web.
- Ogni nome è un programma Logical English ordinario, un **programma di contesto**, che
  si può aprire, verificare e mettere alla prova da solo.
- Un programma riceve il contesto dei fatti che nomina, e anche quello che nominano i
  programmi che include.

**Che cosa ne fa il sistema.**
- **Il sistema non ragiona con un programma di contesto.** Un'interrogazione, un test,
  una vista e un'esportazione del programma danno lo stesso risultato che senza la
  sezione.
- **Scrivilo in italiano** (si veda la guida dell'**Editor degli scenari**), l'assistente
  dell'editor e gli strumenti per altri assistenti usano il contesto dei fatti così:
  1. Danno al lettore (un modello linguistico) i modelli di scenario del programma e i
     **modelli annotati** del contesto.
  2. Il lettore scrive ogni fatto che il testo afferma in un modello di scenario del
     programma, come senza contesto. Poi scrive anche ciò che il testo dice nei modelli
     annotati, con parole vicine a quelle del testo. Non indovina fatti che il testo non
     afferma, e non sceglie tra due valori che il testo dà. L'istruzione al lettore ha
     un esempio, preso dai programmi di contesto: un fatto annotato, e un fatto del
     programma che il contesto ricava da quel fatto annotato.
  3. Il sistema esegue ogni programma di contesto su questi fatti, nell'ordine della
     sezione. Ogni programma riceve anche i fatti dati dai programmi precedenti.
  4. Il sistema restituisce solo i fatti dei modelli di scenario del programma, non i
     fatti annotati.

**I tre tipi di modello di un programma di contesto.**

| Tipo | Che cos'è | Esempio |
|---|---|---|
| Modello annotato | Ciò che un lettore può scrivere da un testo. Si marca `; indefinito` nel programma di contesto. | `*una cosa* si chiama *un nome*; indefinito.` |
| Conoscenza propria | Fatti e regole del contesto. | `*un nome* è una parola per il tipo *un tipo*.` |
| Modello condiviso | Un modello del programma principale, con le stesse parole. Le regole del contesto lo concludono. | `il tipo di *un capo* è *un tipo*.` |

I valori di un fatto annotato si confrontano in minuscolo. Le parole di un programma di
contesto si scrivono in minuscolo: `"maglietta" è una parola per il tipo T-shirt.`

**Da dove viene ogni fatto.** Ogni fatto dato da un programma di contesto porta le
indicazioni del §17.1: `secondo` dà il nome della base di conoscenza del programma di
contesto, `perché` il nome della regola, e `confronta` il passo del testo citato dal
fatto annotato sottostante.

**Presunzioni.** Una regola sempre vera è un **ponte** («il PVC è policloruro di
vinile»). Una regola vera quando il testo non dice altrimenti è una **presunzione**
(«una T-shirt è di tessuto leggero»). I due tipi hanno la stessa sintassi. Le
presunzioni si mettono in un programma di contesto a parte, così ogni fatto dice quale
tipo di regola lo ha dato, e la prova limitata a una fonte del §17.5 dà due letture,
senza e con le presunzioni.

**Quando i fatti non concordano.** Il passo di lettura applica queste regole, che non
cambiano il ragionatore.
- **Un fatto affermato dal testo prevale su un fatto dato da una regola del contesto.**
  Per un modello con un solo valore (un modello di `le funzioni sono:`, §2.4), il sistema
  non restituisce un valore dato da una regola del contesto quando il testo afferma un
  altro valore; mostra invece una nota.
- **Due regole del contesto che danno due valori** di un modello con un solo valore danno
  delle **alternative**. Il sistema non sceglie: tiene ogni valore a parte, con i fatti
  che ne dipendono, e mostra una domanda a chi rivede i fatti.
- **Due valori affermati dal testo** per un modello con un solo valore danno anch'essi
  alternative, con il passo di ciascuno. (Il sistema trova questi valori solo in un
  modello che anche un programma di contesto dichiara.)
- **Le alternative danno più scenari.** Ogni scenario prende un valore di ogni
  alternativa, e un'interrogazione su ciascuno dà le risposte del caso. Quando tutti gli
  scenari danno la stessa risposta, quella è la risposta; altrimenti ogni risposta
  dipende dal suo valore, e la spiegazione lo mostra. L'operazione
  `applyFactsBackground` dà le alternative. La finestra **Scrivilo in italiano** mostra la
  domanda, e mette nello scenario solo i fatti che hanno un solo valore.
- Per far prevalere una regola del contesto su un'altra, si scrive l'ordine nel
  programma di contesto: una cascata `altrimenti` (§17.2), o una condizione sui fatti
  annotati.

**Il verificatore** mostra questi avvisi sulla riga della sezione:

| Avviso | Significato |
|---|---|
| `background_missing` | Il sistema non trova o non riesce a caricare un programma di contesto. |
| `background_decides` | Una regola del contesto conclude un modello che le regole del programma concludono, come una voce doganale o un codice. Un contesto non deve decidere la risposta. |
| `background_unread_value` | Una regola del contesto conclude un valore che nessuna regola del programma legge. |
| `background_unused_noted` | Nessuna regola del contesto legge un modello annotato. |
| `background_shares_nothing` | Il contesto non conclude nessun modello del programma. |
| `background_without_source` | Una regola del contesto non ha fonte (`con provenienza`). |

Il sistema legge e controlla la sezione in italiano (gli avvisi qui sopra compaiono), e
un programma di contesto in italiano si carica e si mette alla prova come qualunque
altro, e il passo di lettura funziona anche in italiano: lo scenario che
`le_background.pl` aggiunge ha l'intestazione nella lingua del programma (`scenario …
è:`). Gli esempi completi sono in inglese, in
`examples/moreExamples/language/includes/facts_background/`.

### 14.6 Ontologie pubblicate (`examples/ontologies/`)
Un'**ontologia** è una tabella pubblicata di parole e dei legami tra loro. Il legame più
importante è «è un tipo di»: un mocassino è un tipo di scarpa, e una scarpa è un tipo di
calzatura. Un programma può usare un'ontologia per il significato generale di una
parola, e avere bisogno di parole proprie solo dove un testo dà un significato più
preciso.

LE2 ha **WordNet** (Open English WordNet 2025, https://en-word.net), un dizionario
dell'**inglese**, con licenza Creative Commons Attribution 4.0. Il livello che lo offre a
un programma, `examples/ontologies/wordnet.le`, è un programma in inglese. Non ancora
disponibile in Italiano Logico: un programma italiano non può includerlo (§14), e
WordNet non conosce comunque le parole italiane. Il §14.6 di [language.md](language.md)
descrive i modelli di `wordnet.le`, dove si conserva l'ontologia (una cartella di cache,
`tmp/ontologies/` o quella indicata dalla variabile d'ambiente `LE_ONTOLOGY_DIR`) e come
installarla in anticipo:
`swipl -g "use_module(le_ontology), ontology_install(wordnet)" -t halt`. Il modulo
dell'ontologia è `le_ontology.pl`; i suoi predicati leggono soltanto le tabelle, quindi
una condizione `prolog` li può chiamare (§15.6).

Un'ontologia non è la legge. In WordNet il primo senso di «pants» è la biancheria
intima femminile, mentre la tariffa doganale legge «pants» come pantaloni. Una regola
dovrebbe usare l'ontologia solo quando nessuna parola del programma conosce il nome,
così ogni parola di un testo citato viene usata per prima
(`examples/regulatory/customs/background/footwear.le`, in inglese).

## 15. Estensioni di LE
Questa sezione riguarda funzioni che stanno fuori dalle costruzioni di base descritte
sopra. Tre di esse fanno parte di LE di base, e questo documento le descrive: le regole
`solo se` (§15.1), le etichette delle regole con la loro provenienza (§15.5) e i goal
`prolog` incorporati (§15.6). Le altre costruzioni sono le proposizioni relative con
`quale` (§15.2), `a meno che` dentro le condizioni (§15.3), le alternative raggruppate
`una delle seguenti:` / `qualcuna delle seguenti:` / `almeno una delle seguenti:` /
`tutte le seguenti:` (§15.4), i corpi numerati delle regole (§15.5) e la catena
preposizionale (§15.7). Richiedono il modulo proprietario `le_extensions.pl`, installato
dove il Logical English è offerto come servizio in rete; senza di esso non sono
disponibili. [LE Extensions](extensions.md), in inglese, le descrive con gli stessi
numeri di sezione; le parole chiave italiane sono in `i18n/keywords.csv`.

### 15.1 Regole `solo se` (condizioni necessarie)
`Conclusione solo se Condizioni.` (o `soltanto se`) dice che le condizioni sono
**necessarie** per la conclusione. È la regola letta nella direzione opposta: il sistema
trasforma la frase nella regola *«opposto-della-conclusione se non è il caso che
Condizioni»*:
- quando il modello della conclusione dichiara una forma `; opposto:`, la regola
  derivata conclude quella forma, così il programma può dire direttamente
  `non pagheremo X` quando una condizione del pagamento fallisce;
- senza una forma opposta dichiarata, la conclusione è la semplice negazione della
  conclusione.
```le
i modelli sono:
    io sposerò *una donna*; opposto: io non sposerò *una donna*.
    io amo *una donna*.

la base di conoscenza nozze include:
    io sposerò una donna se la donna è "Alice".   % condizione sufficiente
    io sposerò una donna solo se io amo la donna.  % condizione necessaria:
                                                   % io non sposerò D se
                                                   % non è il caso che io amo D
```
Senza alcun fatto `io amo …`, l'interrogazione `io non sposerò Beatrice` riesce. Una
regola `se` ordinaria dà una condizione sufficiente; una regola `solo se` opera come un
vincolo e produce conclusioni negative. Si veda, in inglese,
`examples/moreExamples/language/negation/only_if.le`.

### 15.5 Etichette delle regole e provenienza
Una regola può avere un'etichetta: `regola <nome>: Conclusione se ...`. L'etichetta
diventa l'identificatore della regola, che `le_source_element/3` e `le_source_info/4`
mostrano (§13). Un'etichetta può anche dare l'origine della regola. Questo è LE di base,
senza estensioni. L'etichetta nomina un documento e, se possibile, un punto di quel
documento:
```le
regola nota_61_4_tasche con provenienza HTSUS capitolo 61,
        confronta "Le voci 6105 e 6106 non comprendono gli indumenti con tasche sotto la vita":
un capo è escluso dalla voce una voce
    se la voce è una voce di camicie
    e il capo ha tasche sotto la vita.
```
Si scrive `con provenienza <documento>`. Il documento è un nome, o un testo tra
virgolette come un indirizzo web
(`con provenienza "https://example.org/atto.html#art2"`). Dopo il documento si può
scrivere `a <punto>` (`a sezione 4`), o `, confronta "<passo>"`, una citazione del
documento (§17.1). Il punto si introduce con `a`, non con `alla`: con
`alla sezione 4` il sistema registra il punto `lla sezione 4`. Il sistema accetta qui
anche le indicazioni di un fatto (`secondo`, `come indicato in`, `perché`). Registra la
provenienza come `le_rule_provenance(ID, Prov)`, con la stessa forma che per un fatto.
La provenienza non cambia nulla nella dimostrazione; le spiegazioni e l'editor la
mostrano (§17.1.4). L'intestazione di una tabella di decisione accetta la stessa
aggiunta: `la tabella spedizione è, con prima corrispondenza, con provenienza ...:`. Il
sistema la registra con l'identificatore della tabella, `table_<nome>`.

### 15.6 Goal Prolog incorporati
Una condizione della forma `prolog <goal>` esegue un goal scritto direttamente in
Prolog. Più goal si mettono tra parentesi: `prolog (g1, g2)`. Nel goal, una variabile
LE si scrive come un gruppo definito (`il codice`, `la regione`), come un segnale
`*un nome*`, o come un identificatore in maiuscolo. La variabile riceve allora il
valore che il goal trova. Questi goal usano spesso i predicati predefiniti del §13. Un
programma usa così anche una risorsa Prolog (§14.1):
```le
un id ha il designatore un d se
    prolog (le_my_kb(KB), KB:le_source_element(il id, il d, il g)).

un codice è nella regione una regione se
    prolog codice_regione(il codice, la regione).
```
Dentro il goal l'articolo non si elide: si scrive `il id`, non `l'id`, perché
l'apostrofo è un carattere di Prolog.
- **Sicurezza:** `library(sandbox)` controlla ogni goal `prolog` prima che venga
  eseguito (§14.1). Quando il controllo rifiuta un goal, l'interrogazione si ferma con
  un errore.
- **Spiegazioni:** mostrano il goal come un passo predefinito. Le altre destinazioni non
  eseguono un goal così; s(CASP) lo segnala come non supportato
  ([scasp.md](scasp.md), in inglese).
- **Risposte conservate:** il verificatore segnala un modello memorabile (§2.5) le cui
  regole usano un goal `prolog` (`memorable_calls_prolog`), perché un goal che cambia
  qualcosa altrove può rendere superate le risposte conservate.

Si vedano, in inglese, `examples/moreExamples/language/prolog/prolog_call.le`,
`language/includes/prolog_resources/` e `language/rules/rule_id_test.le`.

## 16. Rendere LE più umano
Giuristi ed esperti di un settore leggono i programmi LE più spesso di quanto li
scrivano. Le indicazioni che seguono usano le funzioni descritte sopra per tenere un
programma vicino a un testo ordinario:

- **`solo se` per le condizioni necessarie.** Una polizza dice «pagheremo solo se il
  premio è stato pagato»: si scrive esattamente così. Si dichiara anche la forma
  `; opposto:` naturale, perché la conclusione negativa derivata abbia le parole che
  l'autore del testo userebbe (`non pagheremo ...`).
- **Le aggiunte preposizionali per una catena in una sola frase.** Si dichiara
  `; preposizionale` per le relazioni che somigliano a complementi preposizionali, così
  una condizione può essere
  `faremo un pagamento ai sensi di questa polizza per una pretesa`, invece di tre frasi
  innaturali che ripetono il soggetto.
- **`quale` per proseguire un'idea** (con `le_extensions.pl`): una relativa evita una
  seconda variabile inventata da ripetere.
- **`a meno che` per le eccezioni.** Quando il testo dà una condizione come eccezione,
  `a meno che la pretesa è fraudolenta` si legge molto meglio di
  `e non è il caso che la pretesa è fraudolenta`.
- **I blocchi `una delle seguenti:` / `qualcuna delle seguenti:`** (con
  `le_extensions.pl`) per gli elenchi di alternative, invece di righe `o` su più
  livelli, soprattutto quando il testo stesso è un elenco.
- **La struttura del documento di partenza.** Si dà a ogni regola un'etichetta
  `regola <nome>:` tratta dalla clausola che codifica, si raggruppano le regole con
  `sezione ... è:` o con l'intestazione degli allegati, si cita la clausola in un
  commento `%`. Quando un lettore trova l'origine di ogni regola, il programma si legge
  meglio.
- **Le forme `; sinonimo`**, perché un fatto, una riga di scenario e un'interrogazione
  usino ciascuno le parole più naturali al loro posto. Una spiegazione mostra ogni frase
  nelle parole in cui è stata scritta.
- **Le parole dei modelli vicine al testo di partenza.** Le parole ignorabili (gli
  articoli, `sono`, `ha`...) danno la grammatica. Più modelli brevi, ciascuno con le sue
  parti ben visibili, valgono più di un modello lungo come una frase intera, che
  nasconde la logica. In italiano conviene scegliere parole fisse che non dipendano dal
  genere (§18).
- **Dire come il programma conosce ogni affermazione.** `; assumibile` per una questione
  di giudizio esperto, `; indefinito` per i dati di un caso. Il lettore vede subito
  quali affermazioni sono prove, quali decisioni di una persona e quali calcoli delle
  regole.
- **Nomi significativi per gli individui:** costanti descrittive senza articolo
  (`pretesa uno`, `lesione al polso`, `Regno Unito`). Questi nomi compaiono tali e quali
  nelle risposte e nelle spiegazioni.

## 17. Costruzioni per le decisioni regolamentari
Questa sezione riguarda le costruzioni per i programmi che applicano regole scritte a
casi documentati. Un programma così ha la forma di una decisione regolamentare. La
regola è applicabile? Qual è la risposta all'unica questione controversa? Che cosa ne
segue? Ogni fatto ha una fonte, e una persona decide la questione controversa.
Gli esempi sono in `examples/regulatory/`, quasi tutti in inglese.
`eu261_integration.le` usa tutte queste costruzioni insieme, sui fatti della sentenza
Wallentin-Hermann della Corte di giustizia dell'Unione europea. Ci sono anche due
applicazioni più grandi. `examples/regulatory/customs/` classifica merci secondo una
tariffa doganale: applica le Regole generali di interpretazione e le note dei capitoli
39, 61 e 62 a decisioni delle dogane statunitensi e a informazioni tariffarie
vincolanti dell'Unione europea. `examples/regulatory/medicare/` contiene le 58 politiche
di copertura di Medicare per le attrezzature mediche durevoli, e le applica a richieste
di rimborso e a decisioni del Medicare Appeals Council. Le due applicazioni sono esempi,
forniti «così come sono», e non sono consulenza; il primo commento di ogni programma lo
dice per intero.

### 17.1 Indicazioni di provenienza e modelli giudicati
La **provenienza** di un fatto dice da dove viene il fatto: chi lo afferma, in quale
documento e perché. Questa sezione descrive le costruzioni che registrano la
provenienza, e l'aggiunta `; giudicato` per le questioni che una persona decide:

| Sottosezione | Costruzione |
|---|---|
| 17.1.1 | `<fatto>, secondo …, come indicato in … a …, perché "…", confronta "…"` |
| 17.1.2 | `scenario <nome> è, come indicato in <documento>:` |
| 17.1.3 | `i fatti dello scenario richiedono una provenienza.` |
| 17.1.4 | `<documento> è pubblicato a "<indirizzo>"` e `il testo di <documento> è a "<indirizzo>"` |
| 17.1.5 | `<modello>; giudicato.` |
| 17.1.6 | I valori che le regole verificano in uno spazio, e l'avviso `unread_value` |

#### 17.1.1 Indicazioni dopo un fatto: `secondo`, `come indicato in`, `perché`, `confronta`
**Forma.**
```
<fatto>, <indicazione>, <indicazione>, … .
```
Un'**indicazione** è una delle quattro forme della tabella. Ognuna viene dopo una
virgola, e possono stare in qualsiasi ordine. Un fatto di scenario e un fatto della base
di conoscenza possono avere indicazioni.

| Indicazione | Sinonimi | Significato |
|---|---|---|
| `secondo <fonte>` | `stando a` | Chi afferma il fatto: una parte, un testimone, un tipo di documento, un servizio, un giudice. `<fonte>` è una costante ordinaria. |
| `come indicato in <documento> a <punto>` | `come risulta da` | Dove il fatto è scritto. `a <punto>` è facoltativo. |
| `perché "<testo>"` | `poiché` | La ragione del fatto. |
| `confronta "<passo>"` | `confer` | Una citazione del passo del documento che afferma il fatto. Il documento è quello di `come indicato in`, o il documento predefinito dello scenario (17.1.2). |

- Le indicazioni possono cominciare sulla riga del fatto o sulla riga successiva; nel
  secondo caso la riga del fatto termina con la virgola.
- Una virgola che *non* è seguita da una parola chiave di indicazione resta parte del
  fatto, come al solito.
- Quando un fatto non ha `secondo`, la sua fonte è il suo documento.
- In un'indicazione non si usano preposizioni articolate né `alla`: si scrive
  `come indicato in il modulo di denuncia a sezione 2`, non
  `come indicato nel modulo di denuncia alla sezione 2`. Con le forme contratte il
  sistema registra un documento e un punto storpiati (`el modulo di denuncia`,
  `lla sezione 2`).

**Significato.** Le indicazioni **non cambiano la dimostrazione**: un fatto con
indicazioni ha sulle risposte lo stesso effetto dello stesso fatto senza. Il sistema
conserva le indicazioni con il fatto, e una **spiegazione** mostra un fatto dimostrato
con le sue indicazioni. (Per chi programma: la forma Prolog di questo dato è
`le_provenance(Fact, Source, Document, Locator, Rationale)`, con `none` per una parte che
il fatto non dà.)

**Esempio.**
```le
scenario deciso è:
    la pretesa uno riguarda il tubo scoppiato, come indicato in il modulo di denuncia a sezione 2.
    il tubo scoppiato è accidentale,
        secondo il perito, come indicato in perizia LA-17 a pagina 3,
        perché "la corrosione non era visibile durante il sopralluogo".
```
Una spiegazione che usa il secondo fatto lo mostra con le sue indicazioni. In italiano
la spiegazione usa per ora le forme `stando a` e `a il`:
`il tubo scoppiato è accidentale, stando a il perito, come indicato in perizia LA-17 a il pagina 3, perché "la corrosione non era visibile durante il sopralluogo"`.

#### 17.1.2 Il documento predefinito di uno scenario: `scenario <nome> è, come indicato in <documento>:`
**Forma.**
```
scenario <nome> è, come indicato in <documento>:
```
**Significato.** `<documento>` è il **documento predefinito** dello scenario, e vale per
ogni suo fatto così:
- un fatto senza indicazioni ha il documento predefinito;
- un fatto le cui indicazioni non nominano un documento (`confronta`, `secondo`,
  `perché`) ha il documento predefinito;
- un fatto con un proprio `come indicato in` ha il proprio documento.

**Esempio.** Di solito uno scenario prende tutti i suoi fatti da un documento:
l'intestazione lo nomina una volta, e ogni fatto rimanda solo al proprio passo.
```le
scenario ny_n362700 è, come indicato in decisione NY N362700:
    il modello 1025AD ha tasche sotto la vita,
        secondo la dogana, confronta "una parte di ciascuna di queste tasche è sotto la vita".
```

#### 17.1.3 Provenienza obbligatoria: `i fatti dello scenario richiedono una provenienza.`
**Forma.** `i fatti dello scenario richiedono una provenienza.` L'affermazione riguarda
tutto il programma, e si scrive dopo la riga del linguaggio obiettivo.

**Significato.** Ogni fatto di scenario senza indicazioni produce l'avviso
`fact_without_provenance`. Le risposte non cambiano.

#### 17.1.4 Dove si trova un documento: `è pubblicato a` e `il testo di … è a`
**Forma.** Un documento citato da un fatto è una costante ordinaria
(`decisione NY N362700`, `la legge sui sussidi`) o un testo tra virgolette, come un
indirizzo web. Due modelli di sistema danno la posizione di un documento:
```
<documento> è pubblicato a "<indirizzo>".
il testo di <documento> è a "<indirizzo>".
```
Si può scrivere anche `è pubblicata a`.

**Significato.**
- `è pubblicato a` dà la pagina che un lettore apre.
- `il testo di … è a` dà il testo semplice del documento. L'indirizzo è un file nella
  cartella del programma, o un indirizzo web. Il sistema cerca il file solo nella
  cartella del programma, mai fuori. A un indirizzo web prende il campo `text` di una
  risposta in JSON (un formato comune per i dati che i programmi si scambiano); quando la
  risposta è una pagina web, prende il testo della pagina. Il sistema non sa usare un
  file PDF.
- I due fatti non hanno bisogno di una provenienza propria.

**Esempio.**
```le
decisione NY N362700 è pubblicata a "https://rulings.cbp.gov/ruling/N362700".
il testo di decisione NY N362700 è a "sources/cbp/N362700.txt".
```

**Effetti.** Con i due fatti:
- **Il verificatore controlla ogni citazione.** Cerca il passo di un'indicazione
  `confronta` nel testo del documento, quando quel testo è un file nella cartella del
  programma o in una sottocartella. Ignora le differenze di spazi, di spazi non
  divisibili, di maiuscole e minuscole, e tra virgolette e apostrofi tipografici e
  semplici (’ e '). Dà l'avviso `quote_not_found` quando non trova il passo, e l'avviso
  `text_not_read` quando non riesce a leggere il file, per esempio perché l'indirizzo
  esce dalla cartella del programma (`../sources/atto.txt`); in quel caso non può
  controllare le citazioni del documento. Un punto tra virgolette, come
  `a "sezione 4, lettera a)"`, è una posizione, non una citazione, e il verificatore non
  lo cerca.
- **Le spiegazioni mostrano la fonte.** Ogni passo di una spiegazione dimostrato da un
  fatto citato o da una regola con etichetta ha la sua provenienza. L'editor marca il
  passo con un distintivo **§**; un clic sul distintivo apre il visualizzatore delle
  fonti, che mostra il testo del documento con il passo citato evidenziato. **Apri
  originale** apre l'indirizzo pubblicato, alla citazione. La vista esecutiva elenca i
  passi citati di una risposta, ciascuno con la sua citazione. (Per chi programma: il
  passo ha il campo `provenance: {source, document, locator, quote, rationale, url, text}`,
  più `rule` per una regola, e il campo `plain`, la sua frase senza le indicazioni.
  L'operazione `documentText` del server dà il testo di un documento. Quando l'indirizzo
  pubblicato non ha un'ancora propria, l'editor aggiunge un frammento `#:~:text=`, così
  il browser va alla citazione.)
- **L'editor apre la fonte dal programma.** Il menu contestuale dell'editor ha la voce
  **Mostra il testo originale** su ogni riga che cita un documento con un indirizzo: un
  fatto con provenienza, l'etichetta `con provenienza` di una regola o di una tabella e
  le righe sotto di essa, uno scenario «come indicato in» un documento (l'intestazione e
  i fatti), e un'affermazione `… è pubblicato a` o `il testo di … è a`. L'editor apre lo
  stesso visualizzatore, al passo che la riga cita; quando è noto solo l'indirizzo
  pubblicato, apre quella pagina. Quando una riga di uno scenario con documento
  predefinito nomina un proprio documento, l'editor apre quello della riga. (Per chi
  programma: la risposta che carica il programma elenca queste righe in `citations`;
  l'operazione `provenanceAt` dà il documento della riga sotto il cursore.)

#### 17.1.5 Modelli giudicati: `<modello>; giudicato.`
**Forma.** `<modello>; giudicato.` I sinonimi sono `; giudicata`, `; valutativo` e
`; valutativa`.

**Definizioni.**
- Una frase di un modello giudicato è un **giudizio**.
- In un modello con due o più spazi, l'**ultimo spazio contiene la decisione**. I valori
  degli altri spazi dicono su che cosa verte: l'**oggetto** della decisione. Due giudizi
  con lo stesso oggetto e decisioni diverse sono due decisioni diverse sullo stesso
  oggetto.
- In un modello con un solo spazio, la frase intera è il giudizio, e non c'è uno spazio
  della decisione a parte.

**Significato.** Una persona decide i giudizi; le regole non li calcolano.
1. Un giudizio è vero quando un fatto lo afferma, di solito in uno scenario, con una
   provenienza (17.1.1).
2. Un giudizio che nessun fatto afferma può essere un'**assunzione** di una risposta,
   come per un modello assumibile (§2.1.4). La risposta lo elenca allora tra i suoi
   sconosciuti, e una spiegazione lo mostra con le parole *(giudizio necessario)*, per
   esempio `il tubo scoppiato è accidentale (giudizio necessario)`.
3. La regola 2 ha un'eccezione: quando un fatto afferma una decisione per un oggetto,
   un'altra decisione per lo stesso oggetto non può essere un'assunzione.
4. Un giudizio assunto ha sempre la decisione che una condizione di una regola nomina.
5. Una risposta assume al massimo una decisione per oggetto. Una risposta che ha bisogno
   di due decisioni diverse sullo stesso oggetto non viene data.
6. Una condizione `non è il caso che` su un giudizio che nessuno ha dato è vera a
   condizione che il giudizio sia falso (§2.1.4, *Negazione*).
7. Una tabella `con prima corrispondenza` che legge un giudizio che nessuno ha dato dà
   una risposta per ogni riga. Ogni risposta assume una decisione nominata dalla riga;
   una riga con `qualsiasi` assume una decisione che le righe precedenti non nominano.
   La risposta dice le decisioni che esclude.

**Controlli.**
- Una regola che conclude un modello giudicato è un **errore** (`judged_with_rules`): la
  questione la decide una persona, quindi una regola non la deve calcolare.
- Un giudizio in uno scenario senza `secondo` o `perché` produce l'avviso
  `judgment_without_provenance`: una decisione registrata deve dire chi l'ha presa, o
  perché.

**Esempio.** Un funzionario delle dogane decide l'uso principale di una merce.
```le
i modelli sono:
    *un bene* è tassato al *un'aliquota*.
    *un bene* è importato; indefinito.
    l'uso principale di *un bene* è *un uso*; giudicato.

la base di conoscenza tariffa include:

un bene è tassato al 5
    se il bene è importato
    e l'uso principale del bene è uso domestico.

un bene è tassato al 10
    se il bene è importato
    e l'uso principale del bene è uso industriale.
```
L'oggetto della decisione è un bene; la decisione è un uso, come `uso domestico`.
1. **Una persona ha registrato la decisione.** Uno scenario ha i fatti
   `il secchio è importato.` e
   `l'uso principale del secchio è uso domestico, secondo la dogana.` La risposta a
   `quale bene è tassato al quale aliquota` è `il secchio è tassato al 5`. L'aliquota 10
   non è una risposta, per la regola 3: la decisione per il secchio è nello scenario.
2. **Nessuno ha ancora registrato una decisione.** Ci sono due risposte,
   `il secchio è tassato al 5` e `il secchio è tassato al 10`. Ognuna elenca come
   sconosciuto il giudizio da cui dipende: `l'uso principale del secchio è uso domestico`
   per la prima, `l'uso principale del secchio è uso industriale` per la seconda. La
   spiegazione della prima mostra
   `l'uso principale del secchio è uso domestico (giudizio necessario)`.

Il modello scrive `al *un'aliquota*`: le parole fisse `al` restano uguali qualunque sia
il numero che riempie lo spazio (§18).

**La decisione va nell'ultimo spazio.** Solo l'ultimo spazio è la decisione, quindi il
modello `*un bene* è *un tipo*; giudicato.` di solito non è corretto: con esso, il
giudizio `il secchio è un contenitore` rende impossibile il giudizio
`il secchio è un articolo di plastica`, perché il tipo sta nell'ultimo spazio. Un bene
può essere di più tipi, e una persona decide ciascun tipo separatamente. Si dà alla
decisione uno spazio proprio, dopo il bene e il tipo:
```le
    la classificazione di *un bene* come *un tipo* è *una decisione*; giudicato.
```
Il modello ha tre spazi: il bene, il tipo e la decisione, per esempio `accettata` o
`respinta`. L'oggetto di ogni decisione è una coppia di un bene e di un tipo. Una regola
nomina allora la decisione di cui ha bisogno, per esempio
`la classificazione del bene come contenitore è accettata`.

**`; giudicato` e `; assumibile`.** In logica un modello giudicato è un modello
assumibile (§2.1.4) con un vincolo di integrità (§3.3): una decisione per oggetto. Per
l'esempio sopra, questo vincolo ha lo stesso effetto sulle risposte:
```le
non deve essere vero che
    l'uso principale di un bene è un uso
    e l'uso principale del bene è un secondo uso
    e l'uso è diverso dal secondo uso.
```
Per un modello giudicato con un solo spazio non c'è differenza nelle risposte. Quindi
`; giudicato` non permette a un programma di dimostrare di più: mostra al lettore che la
questione la decide una persona e non le regole, aggiunge i due controlli sopra e le
parole *giudizio necessario* in una spiegazione, e fa mostrare alle viste (§17.10) i
giudizi separati dagli altri fatti. Senza `; giudicato` bisogna scrivere il vincolo per
ogni modello, e i controlli non vengono fatti.

#### 17.1.6 I valori che le regole verificano in uno spazio
**Definizione.** Per ogni spazio di un modello di scenario, i **valori attesi** sono i
valori che le regole del programma verificano in quello spazio. Il sistema li trova
nelle condizioni delle regole che usano il modello:
- una costante che una condizione scrive nello spazio; le celle di una colonna di una
  tabella di decisione sono costanti di questo tipo;
- i fatti di una seconda relazione che una condizione collega allo spazio con una
  variabile in comune;
- gli elementi di una lista che una condizione confronta con lo spazio (`è in [...]`);
- i valori che le regole verificano in uno spazio della conclusione di una regola,
  quando la regola passa il valore dello spazio a quella conclusione.

**Effetti.**
- I moduli dei fatti dell'editor, nell'**Editor degli scenari** e nelle **Variazioni di
  scenario**, propongono i valori attesi per lo spazio, e le istruzioni che ricavano
  fatti da un documento li elencano.
- Il verificatore dà l'avviso **`unread_value`** quando un fatto di scenario ha in uno
  spazio un valore che nessuna regola, fatto o riga di tabella usa, e un valore atteso
  di quello spazio gli somiglia. Non segnala un valore che non somiglia a un valore
  atteso, come una descrizione libera o un nome.

**Esempio.** Le regole verificano la costruzione del tessuto di un modello di capo per i
valori `a maglia`, `tessuto` e altri. Il fatto di scenario
`la costruzione del tessuto del modello A è maglia` produce l'avviso `unread_value`, che
elenca i valori verificati dalle regole in quella posizione: `a maglia, tessuto`.

Si vedano, in inglese, `examples/regulatory/judged_damage.le` e i programmi delle dogane
e di Medicare (`examples/regulatory/customs/`, `examples/regulatory/medicare/`), in cui
ogni regola, tabella e fatto cita il suo passo.

### 17.2 Cascate con `altrimenti`
Una riga di condizioni che **comincia** con `altrimenti` apre una nuova alternativa.
`altrimenti` lega meno di `e` e di `o`, quindi tutto il testo che lo precede, nello
stesso blocco, è l'alternativa precedente.
```le
l'aliquota di sconto per un cliente è un'aliquota
    se il cliente è socio e l'aliquota è 20
    altrimenti il cliente è studente e l'aliquota è 10
    altrimenti l'aliquota è 0.
```
`A altrimenti B` significa `A`, oppure `B` ma solo quando `A` fallisce. Il sistema
trasforma la coppia in `A o (non è il caso che A, e B)`. Il fallimento di tutte le
alternative precedenti è quindi la guardia di ogni alternativa, e se ne applica
esattamente una. Con i fatti `ugo è studente.` e `il secchio è un cliente.`, le
aliquote sono 10 per ugo e 0 per il secchio. Dettagli:
- **La guardia sono le condizioni dell'alternativa precedente.** Alcune condizioni
  fissano solo un risultato, come `e l'aliquota è 20`, che dà un valore a una variabile
  che nessun'altra condizione dell'alternativa usa. Il sistema non mette una condizione
  così nella guardia, quindi la domanda «l'aliquota di sconto per anna è 10?» non supera
  la guardia solo perché 10 non è 20. Il sistema lo decide dalle sole parole: prende una
  variabile per un risultato ogni volta che nessun'altra condizione dell'alternativa la
  usa, anche quando la regola le ha dato un valore *prima* della cascata. Quando
  un'alternativa termina con un test su una variabile così
  (`… e il codice è uguale a "X"`), la guardia dell'alternativa seguente non ha quel
  test. Scrivendo il test con la costante per prima (`"X" è uguale a il codice`), la
  guardia lo conserva.
- **Si decide un caso alla volta.** La guardia opera quando il sistema non riesce a
  dimostrare qualcosa, quindi le sue variabili devono avere un valore prima che il
  sistema arrivi alla cascata. Si trova prima l'individuo, per esempio nella regola che
  usa questa:
  `se il cliente è un cliente e l'aliquota di sconto per il cliente è l'aliquota`, e poi
  si lascia decidere la cascata.
- **Disposizione.** Solo una riga che *comincia* con la parola chiave è una riga della
  cascata: `la pretesa è altrimenti coperta` è una frase ordinaria. In un blocco
  annidato (per esempio sotto `non è il caso che`) il rientro fissa i limiti di una
  cascata, come per tutte le altre condizioni. Una riga come
  `il cliente è socio e l'aliquota è 20`, quando tutta la riga corrisponde solo a una
  forma generica (`... è un ...`, `... è ...`, o un confronto come `... = ...`) e ogni
  parte corrisponde separatamente, viene divisa dal sistema al suo `e`, da ciascun lato
  della forma generica che conteneva la `e`. Così un'alternativa su una riga
  (`altrimenti l'ospite festeggia un non-compleanno oggi e la percentuale è 10`) ha lo
  stesso significato della stessa alternativa su due righe.
- **Le spiegazioni** mostrano una guardia fallita come una negazione che rimanda alla
  riga `altrimenti`: `non è il caso che il secchio è socio`.

Si veda, in inglese, `examples/regulatory/otherwise_table.le`.

### 17.3 Tabelle di decisione
Una **tabella di decisione** scrive una relazione come una griglia, con una colonna per
ogni argomento e una riga per ogni caso. Una tabella serve all'UNICO modello le cui
parole contengono il nome della tabella: il modello dice `tabella <nome>`, e la tabella
dice `la tabella <nome> è`:

```le
i modelli sono:
    il costo di spedizione per un peso di *un numero* kg è *un costo* in base alla tabella spedizione.

la tabella spedizione è, con prima corrispondenza:
    fascia | peso kg          | costo
    s      | <= 1             | 5
    m      | > 1 e <= 10      | 12
    l      | > 10             | 30
```

Il sistema trova il modello dalle parole `tabella spedizione`, una dopo l'altra; le
parole che le precedono si scelgono liberamente. `secondo la tabella` non va bene,
perché `secondo` è la parola chiave della provenienza (§17.1.1); `in base alla tabella`
funziona.

Una riga si legge come una regola. La riga `m` dice *il costo di spedizione per un peso
di un numero kg è 12 se il numero > 1 e il numero <= 10*. Il sistema trasforma anche la
riga in quella regola, così un'interrogazione, una spiegazione e il verificatore vedono
regole ordinarie su `il costo di spedizione …`. La griglia aggiunge ciò che le regole non
possono dire in un solo punto: l'ordine in cui il sistema prova le righe, e che cosa fare
quando se ne applica più di una (la **politica di corrispondenza**, sotto).

**Dove si scrive una tabella.** Dovunque si può scrivere una regola: in una sezione a
parte, come sopra, tra le regole di una base di conoscenza, o tra i fatti di uno
scenario, con lo stesso rientro dei fatti. La tabella termina alla prima riga che non è
una riga della tabella, cioè la prima senza `|`; le regole o i fatti dopo quella riga
continuano come prima.

Una tabella in uno **scenario** fa parte di quello scenario, esattamente come i suoi
fatti, e risponde solo mentre quello scenario è il caso. **Sostituisce** una tabella con
lo stesso nome scritta altrove, così un caso può portare le proprie aliquote, il proprio
listino, il proprio calendario:

```le
scenario anno_2025 è:
    il reddito di anna è 20000.
    la tabella aliquote è, con prima corrispondenza:
        fascia | reddito   | numero
        bassa  | <= 10000  | 5
        alta   | > 10000   | 30
```

Solo una tabella **rientrata**, con lo stesso rientro dei fatti, fa parte di uno
scenario. Una tabella al margine dopo uno scenario è una sezione a parte: la tabella di
tutto il programma.

Una tabella di **una colonna** è l'eccezione: non ha `|`, quindi il sistema non distingue
le sue righe da frasi ordinarie, e le righe continuano fino alla sezione successiva. Una
tabella così si scrive come sezione a parte.

**Interrogare la tabella.** `in base alla tabella spedizione` fa parte delle parole del
modello, quindi anche una regola (o un'interrogazione) che usa la tabella scrive queste
parole:

```le
il costo di spedizione per un cliente è un costo
    se l'ordine del cliente pesa un numero kg
    e il costo di spedizione per un peso di il numero kg è il costo in base alla tabella spedizione.
```
Con i fatti `l'ordine di ugo pesa 4 kg.` e `l'ordine di eva pesa 0,5 kg.`, i costi sono
12 per ugo e 5 per eva.

**La riga di intestazione.** Si scrive `la tabella <nome> è`, poi queste parti, ciascuna
facoltativa, in quest'ordine:

| Scritto | Significato |
|---|---|
| `caricata da <file>.csv` | le righe stanno in un file CSV (valori separati da virgole), non nella sezione (*Righe in un file*, sotto). |
| `, con prima corrispondenza` / `, con corrispondenza unica` / `, con tutte le corrispondenze` | la politica di corrispondenza: che cosa fare quando si applica più di una riga. Se non indicata, vale `con corrispondenza unica`. |
| `, con provenienza <documento>` | il documento che la tabella codifica, esattamente come per una regola con etichetta (§15.5). È anche il documento dei passi di una colonna `confronta`. |

Poi si scrivono i due punti `:`. La provenienza può dare il passo che l'intera tabella
traduce in regole, come la provenienza di una regola:
`, con provenienza <documento>, confronta "<passo>"`.

**Colonne e argomenti.** Le colonne sono gli argomenti del modello, **nell'ordine**. La
tabella conclude l'**ultima** colonna; le colonne precedenti sono i dati che la tabella
riceve. Due colonne non sono argomenti:

- **Un nome di riga**, in una colonna in più all'inizio. Una spiegazione cita allora la
  riga con quel nome (`riga m della tabella spedizione`); senza questa colonna, la cita
  con il suo numero.
- **Una colonna di citazioni**, in qualsiasi posizione (*Citare un passo per riga*,
  sotto).

Il sistema segnala `table_arity_mismatch` quando le altre colonne non corrispondono agli
argomenti del modello.

**Che cosa può dire una cella.** Una cella di una colonna di **ingresso** dice che cosa
deve essere quell'argomento:

| Cella | Corrisponde a |
|---|---|
| un valore: `seta`, `5`, `"Di seta"`, `2026-08-31` | quel valore. Il sistema lo legge esattamente come legge le stesse parole in uno scenario. |
| niente, `-` o `qualsiasi` | tutti i valori: la colonna non pone condizioni per questa riga |
| `seta o lana o cotone` | uno di quei valori |
| `> 1 e <= 10` | una condizione: `<`, `<=`, `>`, `>=`, `=`, `!=` (il sistema accetta anche `=<` e `==`), unite da `e` / `o` |

Una cella è una condizione solo quando *ogni* sua parte è una condizione, quindi un
valore le cui parole contengono `e` o `o` resta quel valore
(`con bronchite acuta e cronica`).

Una cella dell'**ultima** colonna è la risposta, non un test: contiene un valore, o più
valori uniti da `o`, che rispondono uno alla volta. Il sistema segnala
`table_bad_output` per ogni altro contenuto.

Quando la cella di un ingresso è una **condizione**, quell'ingresso deve avere un valore
prima che il sistema usi la tabella, perché il sistema sa verificare una condizione su
un valore, ma una condizione non sa produrre un valore. Quando il sistema usa la tabella
mentre un ingresso così non ha valore, l'interrogazione si ferma con un errore che nomina
quella colonna.

**Politiche di corrispondenza.** Il sistema prova le righe dall'alto.

| Politica | Quando si applica più di una riga | Per |
|---|---|---|
| `con prima corrispondenza` | risponde la prima riga, e il sistema non prova le altre | fasce e cascate, in cui le ultime righe sono il caso generale |
| `con corrispondenza unica` (predefinita) | un errore mentre l'interrogazione è in corso, che nomina le righe: la tabella diceva che il caso aveva una sola riga possibile, e non era vero | tabelle le cui righe non devono applicarsi insieme |
| `con tutte le corrispondenze` | ogni riga che si applica dà una risposta | una relazione, non una funzione: un elenco di codici, una tabella di coppie |

`con corrispondenza unica` dà un errore solo per un caso su cui l'interrogazione ha
davvero chiesto alla tabella. Più righe possono applicarsi a un ingresso ancora
sconosciuto.

```le
la tabella dazi è, con tutte le corrispondenze:
    materiale            | numero
    seta o lana          | 5
    qualsiasi            | 9
```
Con il modello `il dazio su *un materiale* è *un numero* in base alla tabella dazi.`,
l'interrogazione `il dazio su seta è quale numero in base alla tabella dazi` dà due
risposte, 5 e 9.

**Righe in un file.** Una tabella lunga si può mettere in un file CSV nella cartella del
programma, o in una sua sottocartella. La sezione contiene allora solo la riga di
intestazione e i titoli delle colonne:

```le
la tabella codici è caricata da codici.csv, con corrispondenza unica:
    codice | regione
```

Il sistema legge le celle come sopra, con due differenze che contano per i dati:

- **La cella di uscita di una riga CSV è sempre un valore**, anche quando il suo testo
  contiene `o` o `e`. (`distrofia muscolare di Duchenne o di Becker` è una risposta, non
  due.)
- **I codici conservano la loro forma.** Il sistema rimette le virgolette attorno a una
  cella di testo quando la legge, così `012` o `G71.01` resta quel codice e non diventa
  il numero 12.

Quando la prima riga del file CSV ripete solo i titoli delle colonne, il sistema la
salta. Tiene le righe in memoria, e le rilegge quando il file cambia. Una tabella da un
file non ha colonna di citazioni. Il sistema segnala `table_csv_missing` quando il file
non c'è. Anche una tabella in uno scenario può venire da un file, così un caso può
portare il proprio file di dati.

**Citare un passo per riga.** In una tabella scritta nel programma, una colonna può
citare, riga per riga, il passo che ogni riga codifica, per esempio la riga di una legge
per una fascia, o la riga di una tariffa per una sottovoce. Il titolo di questa colonna
è `confronta`, per i passi del documento nominato da `con provenienza`, oppure
`come indicato in <documento>`, per i passi di un altro documento. Ogni cella è un passo
tra virgolette, o vuota:

```le
la tabella tessuti è, con prima corrispondenza, con provenienza Tariffa capitolo 62:
    riga | materiale | codice    | confronta
    w93  | seta      | "6214.10" | "Di seta o di cascami di seta"
```

Il sistema toglie la colonna di citazioni prima di far corrispondere le altre colonne
agli argomenti del modello, quindi la colonna non è un argomento. Il passo di ogni riga
diventa la provenienza di quella riga, esattamente come il passo di un fatto (§17.1):
nella spiegazione, il distintivo **§** della riga apre il passo; anche **Visualizza il testo originale** sulla riga lo trova. Il verificatore
controlla la citazione sul testo del documento (`quote_not_found`).

**Che cosa produce il sistema da una tabella.** Scrive una regola per il modello,
`Head :- le_table(Name, Args)`, e un dato per ogni riga (`le_table/6`,
`le_table_row/6`). Li registra con il nome della tabella, o con
`in_scenario(<scenario>, <nome>)` per una tabella in uno scenario, così un nome può
contenere righe diverse in scenari diversi. Il sistema collega il modello a una tabella
una sola volta, alla tabella scritta per prima, e decide quale tabella risponde mentre
l'interrogazione è in corso, secondo lo scenario caricato nella sessione. Una spiegazione
cita la riga che ha risposto (`riga alta della tabella aliquote`); per una tabella del
programma, la citazione rimanda alla riga del testo.

Il sistema segnala questi problemi quando carica il programma:
`table_without_template` (nessun modello dice `tabella <nome>`), `table_arity_mismatch`,
`table_row_width` (una riga con un numero sbagliato di celle), `table_bad_cell`,
`table_bad_output` e `table_csv_missing`.

Si vedano, in inglese, `examples/regulatory/otherwise_table.le`, `loaded_table.le`
(+ `shipping.csv`) e `scenario_table.le` (una tabella per scenario). Per una tabella in
un programma completo, il §16 dell'[introduzione a LE](../tutorials/intro-to-le/intro-to-le.md#a-decision-table)
(in inglese).

### 17.4 Lo scheletro di una decisione: applicabilità, questione, rimedio
Lo scheletro di una decisione non richiede parole chiave nuove. La forma generale di una
decisione è: *la regola è applicabile, qual è la risposta alla questione, che cosa ne
segue*. Questa forma si scrive con i normali segnali di sezione (§3.1) e tre nomi
riservati. Ogni lingua ha i propri tre nomi in `i18n/keywords.csv`; in italiano sono
`applicabilità`, `questione` e `rimedio`:
```le
sezione applicabilità è:
una persona rientra nell'ambito se la persona è residente.

sezione questione è:
una persona ha diritto all'aiuto
    se la persona rientra nell'ambito
    e la persona ha un reddito basso.

sezione rimedio è:
l'aiuto per una persona è 100 se la persona ha diritto all'aiuto.
```
Il sistema risponde a un'interrogazione come al solito. I tre nomi aggiungono un modo di
leggere un'interrogazione che **fallisce**:
- **`l'interrogazione fallisce alla sezione *una sezione*`** (anche
  `l'interrogazione fallisce a *una sezione*`) è un modello di sistema. È vero quando la
  prima interrogazione del programma, chiamata «l'interrogazione», non ha risposta, e
  nomina la sezione in cui fallisce. L'ordine dell'elenco è applicabilità, questione,
  rimedio, e poi le altre sezioni con un nome nell'ordine del programma. La sezione in cui
  l'interrogazione fallisce è la prima di quest'ordine che contiene una regola per
  qualcosa che il tentativo ha cercato di dimostrare senza riuscirci.
  `l'interrogazione *un nome* fallisce alla sezione *una sezione*` fa lo stesso per
  un'interrogazione con nome.
  ```le
  interrogazione fase è:
      l'interrogazione fallisce alla sezione quale sezione.
  ```
  Per bob, che non è residente, la risposta è
  `l'interrogazione fallisce alla sezione applicabilità` (la risposta stampata scioglie
  le contrazioni: `lo interrogazione fallisce a la sezione applicabilità`, §18).
- **La spiegazione di un fallimento comincia con l'elenco delle sezioni:**
  `elenco delle sezioni: applicabilità: non vale, questione: da esaminare, rimedio: da esaminare`
  (le parole sono quelle di `i18n/messages.csv`). Questo non cambia nulla in un
  programma che non usa i nomi riservati.

Si veda, in inglese, `examples/regulatory/sections_benefit.le`.

### 17.5 Prova limitata a una fonte: `secondo` in una regola
Nelle condizioni di una regola, o di un'interrogazione, `secondo <ambito>` limita la
dimostrazione delle condizioni che lo precedono alle prove di una sola fonte. Con questa
costruzione si scrive l'onere della prova:
```le
un inquilino deve la penale di ritardo
    se l'affitto dell'inquilino è scaduto
    e la diffida è stata consegnata all'inquilino
        secondo il locatore.

il corriere è ammissibile secondo il locatore.
```
`G secondo S` è vero solo quando il sistema sa dimostrare G con questi dati: le regole e i
fatti del programma, più i soli **fatti di scenario** la cui fonte è **ammissibile secondo
S**. La fonte di un fatto è quella nominata dal suo `secondo`; senza `secondo`, è il
documento del suo `come indicato in` (§17.1). Un fatto di scenario senza provenienza non
è mai ammissibile in una prova limitata. I fatti della base di conoscenza sono sempre
ammissibili, perché sono regole, non prove.

Con lo scenario
```le
scenario affitto è, come indicato in il contratto di locazione:
    l'affitto di carla è scaduto.
    la diffida è stata consegnata a carla, secondo il corriere.
    l'affitto di bruno è scaduto.
    la diffida è stata consegnata a bruno, secondo bruno.
```
la penale la deve carla, non bruno: la consegna a bruno la afferma solo bruno, che non è
ammissibile secondo il locatore.
- **Disposizione.** Scritto su una riga a parte, rientrato sotto una condizione,
  `secondo <ambito>` si applica a quella condizione. Scritto su una riga dopo più
  condizioni dello stesso livello, si applica a tutte, per esempio alle condizioni di un
  blocco `non è il caso che`. Si può anche scrivere alla fine della riga della
  condizione.
- **L'ammissibilità** è il modello di sistema
  `*una fonte* è ammissibile secondo *un ambito*` (o `è ammissibile per`). Da solo è vero
  solo quando la fonte e l'ambito coincidono. Un programma può aggiungere fatti o regole
  perché valga per altre fonti (`il registro di manutenzione è ammissibile secondo il vettore.`).
- **L'ambito** è un valore ordinario: una costante (`il locatore`), una variabile già
  aperta dalla regola, o una variabile nuova. `secondo una parte` dà la parte le cui prove
  dimostrano la condizione.
- **Le presunzioni** non hanno bisogno di una sintassi speciale:
  `G se non è il caso che <non-G> secondo <l'altra parte>`.
- **Le spiegazioni** mostrano la condizione con la sua fonte; in italiano, per ora, nella
  forma `la diffida è stata consegnata a carla stando al locatore`. Una prova limitata
  che fallisce elenca le prove che non ha potuto usare:
  `la diffida è stata consegnata a bruno, secondo bruno, non è ammissibile secondo il locatore`.
- Il motore s(CASP) non ha questa costruzione.

Si veda, in inglese, `examples/regulatory/scoped_notice.le`.

### 17.6 Servizi e predicati semantici su un testo
Le regole non sanno decidere alcune domande, perché i loro argomenti sono testo libero:
«questa descrizione è un veicolo?». Un programma può dichiarare dei **servizi**, e
lasciare che rispondano a modelli di questo tipo:
```le
la base di conoscenza confronto include questi servizi:
    comparatore a stub:matcher come un comparatore semantico.

i modelli sono:
    la categoria di *un oggetto* è *una categoria*.
    la descrizione di *un oggetto* è *un testo*; indefinito.
    la migliore corrispondenza di *un testo* tra *una lista* è *una categoria*; tramite il servizio comparatore.

la base di conoscenza confronto include:
    la categoria di un oggetto è una categoria
        se la descrizione dell'oggetto è un testo
        e la migliore corrispondenza del testo tra [fruit, vehicle, tool] è la categoria.
```
- **Dichiarazione:** si scrive `la base di conoscenza <nome> include questi servizi:`,
  poi `<nome> a <indirizzo> come un <tipo>` per ogni servizio (anche `come una` o
  `come`), con le virgole tra i servizi e un punto alla fine. Il nome di un servizio è
  una parola. Il tipo `comparatore semantico` è la parola chiave del comparatore
  semantico; gli altri tipi sono descrittivi (`come un calcolatore`). Un indirizzo ha una
  di quattro forme:
  - con `http(s)://...`, il sistema manda la domanda a quell'indirizzo in JSON. La
    risposta è `{"answers": [[arg, ...], ...], "rationale": "..."}`;
  - con `llm:<modello>`, il sistema interroga un modello linguistico attraverso
    `llm/llm_client.pl`, per esempio `llm:openai/gpt-oss-120b` su Groq con
    `GROQ_API_KEY`, dandogli il modello di frase e gli argomenti noti;
  - con `stub:matcher` o `stub:judge`, il sistema interroga un servizio sostitutivo per i
    test, che dà sempre la stessa risposta. Il server LE offre questi servizi a
    `/test_services/<nome>`. Il comparatore sostitutivo riconosce solo parole inglesi:
    con le categorie `[fruit, vehicle, tool]` classifica `"a red bicycle with a basket"`
    come `vehicle`, con `[frutta, veicolo, attrezzo]` non trova nulla;
  - con `sheet:<cartella di lavoro>`, il sistema interroga un foglio di calcolo nella
    cartella del programma (*Un foglio di calcolo come servizio*, sotto).
- **`; tramite il servizio <nome>`** (un'aggiunta al modello, §2.1.9): quel servizio
  risponde alle domande sul modello. L'**ultimo** argomento può essere sconosciuto, e
  allora il servizio ne dà il valore. Tutti gli altri devono avere un valore quando il
  sistema arriva alla domanda, altrimenti l'interrogazione si ferma con un errore. Quando
  tutti gli argomenti sono noti, il servizio risponde sì o no.
- **Modelli semantici di sistema.** Il primo servizio del programma dichiarato
  `come un comparatore semantico` risponde a questi modelli:
  `*un testo* è semanticamente simile a *un secondo testo*`,
  `la migliore corrispondenza di *un testo* tra *una lista* è *un elemento*`,
  `*un testo* soddisfa la descrizione *una descrizione*`.
- **Una domanda, una risposta conservata.** Il sistema manda ogni richiesta distinta
  **una volta per sessione**. Due richieste sono distinte quando cambia uno di questi
  elementi: il servizio; il modello; gli ingressi, scritti in una forma standard (spazi
  normali nei testi, liste ordinate); la versione del servizio (il suo indirizzo, o il
  modello linguistico); la versione del formato della richiesta. Quando l'opzione Prolog
  `le_service_cache_dir` nomina una cartella, il sistema vi conserva anche le risposte,
  registrate con la richiesta stessa e non con il programma, e le riusa in sessioni
  successive e in altri programmi. Rifiuta una risposta conservata per un altro modello
  o un'altra versione.
- **Attribuzione.** Una risposta entra nella dimostrazione con il servizio come fonte, di
  nome `servizio comparatore`, e la spiegazione lo mostra con la motivazione del
  servizio: `la migliore corrispondenza … è vehicle, stando a servizio comparatore, perché "bicycle names a kind of vehicle"`.
  Una prova limitata (§17.5) accetta la risposta solo sotto
  `secondo servizio comparatore`, o sotto un ambito per cui il servizio è ammissibile.
- **Un servizio irraggiungibile:** quando non c'è una risposta conservata da prima, la
  domanda diventa uno sconosciuto. L'interrogazione dà comunque risposte, con quella
  condizione, e nulla si rompe.
- **Scrivere le risposte come fatti:**
  `le_services:service_materialise(Session, KB, Lines)` scrive le risposte usate in una
  sessione come fatti di scenario ordinari. Un programma con quei fatti funziona senza il
  servizio e senza le risposte conservate, così un'esecuzione si può ripetere con lo
  stesso risultato.
- **Un foglio di calcolo come servizio.** Una cartella di lavoro (un file Excel `.xlsx` o
  `.xlsm`) nella cartella del programma può rispondere a un modello senza traduzione, per
  esempio il calcolatore di un'autorità. Una sezione del programma,
  `le celle del servizio <nome> sono:`, dice quali celle rispondono a ciascun modello.
  Ogni frase della sezione è un'istanza di un modello a cui il servizio risponde, con un
  riferimento di cella tra virgolette doppie in ogni spazio. Il sistema scrive in quelle
  celle i valori che una domanda dà per i primi spazi, poi ricalcola la cartella di
  lavoro; la cella dell'ultimo spazio contiene la risposta:
  ```le
  la base di conoscenza vitamina d include questi servizi:
      imc a sheet:sources/imc/imc_adulti.xlsx come un calcolatore.

  i modelli sono:
      il codice ICD10 del BMI di *un numero* kg e *un numero* cm è *un codice*; tramite il servizio imc.

  le celle del servizio imc sono:
      il foglio è "BMI".
      il codice ICD10 del BMI di "B1" kg e "B2" cm è "B4".
  ```
  La sezione può avere altre due frasi:
  - `il foglio è "<nome>"` nomina il foglio delle celle che non nominano il proprio. (Una
    cella di un altro foglio si scrive come in Excel, `"'Aliquote 2026'!B4"`.) Senza
    questa frase, le celle sono nel primo foglio della cartella di lavoro.
  - `la cella "<cella>" è <valore>.` dà a una cella lo stesso testo o numero per tutte le
    domande.

  Tutte le altre celle conservano il valore salvato nella cartella di lavoro. La
  spiegazione dà la cartella di lavoro come fonte. La cartella di lavoro deve stare nella
  cartella del programma. Una cartella di lavoro modificata è una nuova versione, quindi
  il sistema non riusa una risposta conservata dalla versione precedente. Per interrogare
  un foglio di calcolo il server deve avere Node e i pacchetti del motore dei fogli
  (`npm ci` in `services/sheet`); quando mancano, e nelle edizioni che funzionano nel
  browser, la domanda diventa uno sconosciuto.

  Il verificatore segnala questi errori:
  - una frase della sezione che non sa leggere (`cells_unknown_sentence`);
  - una frase su un modello a cui il servizio non risponde (`cells_not_backed`);
  - uno spazio che non è un riferimento di cella (`cells_not_a_cell`);
  - due frasi per un modello (`cells_twice`);
  - una sezione per un servizio che non è una cartella di lavoro
    (`cells_unknown_service`);
  - un modello a cui risponde una cartella di lavoro ma che non ha una frase
    (`cells_missing`);
  - un indirizzo con un `#` (`sheet_address_port`, la forma di una versione precedente).

  Il verificatore dà un avviso per una cartella di lavoro che non si trova all'indirizzo
  (`sheet_no_workbook`). Si vedano, in inglese,
  `examples/regulatory/medicare/vitamin_d_bmi.le` e
  [Spreadsheets](../integrations/spreadsheets.md#asking-a-workbook-instead).
- Il verificatore segnala `service_undeclared` come errore in due casi: quando
  `; tramite il servizio X` nomina un servizio X che il programma non dichiara, e quando
  un programma usa un modello semantico di sistema senza dichiarare un comparatore
  semantico.

Si vedano, in inglese, `examples/regulatory/semantic_match.le` (un servizio sostitutivo,
con i test) e `semantic_llm.le` (un classificatore che usa un modello linguistico). Il
secondo programma non indica risposte attese, perché le sue risposte dipendono dal
modello.

### 17.7 Interrogazioni di inversione: quale cambiamento minimo inverte l'esito
```le
interrogazione inv è:
    quale cambiamento minimo dello scenario fa sì che
        bob riceve il sostegno all'affitto.
```
Le risposte sono gli **insiemi minimi di cambiamenti** che ottengono il risultato: il
numero minimo di cambiamenti, e ogni insieme di quella dimensione che funziona. Dopo un
insieme così, l'obiettivo è vero direttamente, senza assunzioni. Per
`non è il caso che G`, G non ha più una dimostrazione. Un cambiamento **aggiunge** o
**toglie** un fatto di un modello di elemento di scenario, cioè di un modello marcato
`; indefinito` o `; giudicato` (§17.1). In un programma che non marca nessun modello, un
cambiamento può riguardare ogni modello che nessuna regola conclude. Un'inversione non
cambia mai ciò che le regole calcolano.

Con le regole del §17.4 e la regola
```le
una persona riceve il sostegno all'affitto
    se la persona è residente
    e la persona ha un reddito basso
    e non è il caso che
        la persona riceve altri sussidi.
```
lo scenario di bob, che ha solo un reddito basso, dà il cambiamento
`aggiungere: bob è residente`; lo scenario di rich, che è residente, ha un reddito basso e
riceve altri sussidi, dà per la stessa domanda su rich il cambiamento
`togliere: rich riceve altri sussidi`.
- Il sistema scrive una risposta come i suoi cambiamenti: `aggiungere: <fatto>` e
  `togliere: <fatto>`. La parola `e` unisce più cambiamenti. Quando l'obiettivo è già
  vero, la risposta è `non serve alcun cambiamento`. La dimostrazione dello scenario
  cambiato spiega la risposta.
- Un'istanza non decisa di un modello giudicato è un cambiamento di un passo, come gli
  altri; questo cambiamento è un giudizio (`aggiungere: il tubo scoppiato è accidentale`).
- **Risposte attese:**
  `inv attende cambiamenti [["aggiungere: bob è residente"]].` (L'ordine non conta, né
  dentro un insieme né tra gli insiemi.) Le parole `aggiungere:` e `togliere:` sono
  quelle che il sistema scrive in italiano; `add:` e `remove:` non corrispondono.
- **Come procede la ricerca.** La spiegazione guida la ricerca, e il sistema controlla
  ogni risposta che propone. Esamina solo i cambiamenti che vengono da ciò che un
  tentativo di raggiungere l'obiettivo ha usato: una frase di elemento di scenario che il
  tentativo ha cercato senza trovarla come fatto (il sistema la può aggiungere), o un
  fatto di scenario che il tentativo ha usato (il sistema lo può togliere). Quando la
  frase cercata ha uno spazio aperto, e lo scenario non dà risposte per esso (per esempio
  *per tutti i casi in cui bob è genitore di un altro drago* quando bob non ha figli), il
  sistema mette nello spazio ogni individuo del tipo dello spazio che lo scenario nomina,
  così esamina `aggiungere: bob è genitore di alice`. Non inventa mai un individuo nuovo,
  e non riempie mai uno spazio per un numero, una data, una lista o un testo. Ignora una
  frase con più di due spazi aperti, e non riempie una frase a cui lo scenario risponde
  già (una richiesta che nomina il suo articolo non riceve un secondo articolo). Non
  esamina mai tutti i fatti che il programma può affermare. Un insieme di cambiamenti
  cresce un cambiamento alla volta: il sistema applica ogni insieme a una copia della
  sessione e risolve di nuovo l'obiettivo, e il tentativo di ogni insieme dà i
  cambiamenti successivi da esaminare. Un cambiamento che apre una nuova strada porta
  così nella ricerca le condizioni di quella strada. Due opzioni Prolog fissano i limiti
  della ricerca: `le_flip_max_changes` (3 se non diversamente impostata) e
  `le_flip_max_evaluations` (400).
- **Fatti mantenuti:** una richiesta può nominare modelli che l'inversione non deve
  cambiare (il campo `keep` di `answeringQuery`, una lista di etichette di modelli, e
  `l'inversione mantiene …` in una vista, §17.10). Sono i fatti che definiscono il caso,
  così nessuna risposta propone di cambiarli in un altro codice articolo o in un altro
  beneficiario.
- **Senza un'interrogazione scritta:** un'inversione si può anche chiedere come
  interrogazione propria. Il campo dell'interrogazione personalizzata dell'editor, e il
  `customQuery` di `answeringQuery`, accettano la frase, come accettano ogni corpo di
  interrogazione, con le condizioni unite da `e`, `o` e `non è il caso che`. Il pulsante
  **Invertire…** dell'editor, accanto a **Interrogazione**, scrive la frase al posto
  dell'utente. L'obiettivo è la negazione della risposta scelta: chiede che cosa la
  renderebbe non vera. Quando l'interrogazione non ha risposte, l'obiettivo è
  l'interrogazione stessa. La frase si può modificare prima che venga eseguita, e
  l'obiettivo può ancora avere variabili (`la voce di quale merce è 3924`).
- La forma plurale `quali cambiamenti minimi dello scenario fanno sì che` ha lo stesso
  significato.

Si veda, in inglese, `examples/regulatory/flip_housing.le`.

### 17.8 Fattori e precedenti: uno schema, non una sintassi
Per decidere una questione a trama aperta (una questione marcata `; giudicato`) a partire
da decisioni precedenti non serve una costruzione speciale. Il metodo è il *modello del
risultato* del vincolo dei precedenti di Horty. `examples/regulatory/precedent.le` è una
libreria in LE semplice: un programma la include come risorsa e fornisce tre cose:
- **i fattori**, come regole che li nominano, con la direzione di ciascuno (a favore o
  contro una decisione);
- **la base dei casi**, come fatti su ogni caso deciso, citati con le indicazioni del
  §17.1;
- **il collegamento con le regole**, che è una cascata `altrimenti` (§17.2) attorno al
  modello giudicato.

Un caso deciso a favore di una questione *impone* la stessa decisione a una situazione
nuova che ha almeno i suoi fattori a favore e al massimo i suoi fattori contrari; un caso
deciso contro impone allo stesso modo la decisione opposta. Quando una decisione è
imposta, la spiegazione è l'analogia stessa: la decisione citata, e ogni fattore che i
due casi condividono, con la sua fonte. Quando nessuna decisione è imposta, il modello
giudicato resta aperto, e il sistema lo segnala come giudizio necessario.

Non ancora disponibile in Italiano Logico: la libreria `precedent.le` è scritta in
inglese, e un programma italiano non la può includere (§14). Lo schema si può riscrivere
in italiano nel proprio programma; il §17.8 di [language.md](language.md) dà le frasi
della libreria, e `examples/regulatory/precedent_pattern.le` un esempio, in inglese.

### 17.9 Fatti da un documento
La finestra **Scrivilo in italiano…** dell'**Editor degli scenari** sa anche ricavare
fatti da un documento. Sotto **Da un documento** si dà il nome del documento: la costante
che i nuovi fatti citeranno. Si può dare anche l'indirizzo del testo del documento, un
indirizzo web o un file nella cartella del programma; **Recupera testo** carica il
testo. Si incolla o si recupera il testo, poi si fa clic su **Genera**. La funzione non è
legata a un tipo particolare di documento o di programma:
- ogni fatto che il sistema scrive è una frase di uno dei modelli del programma, compresi
  quelli delle risorse che il programma include, e cita il passo che lo afferma:
  `<fatto>, confronta "<passo copiato dal testo>"`, sotto uno scenario la cui
  intestazione nomina il documento (o `come indicato in <documento>, confronta "..."`);
- quando il programma marca i suoi modelli di scenario con `; indefinito` o
  `; giudicato`, il sistema offre solo quei modelli. Con ciascuno dà i valori che le sue
  regole verificano in ogni spazio, compresi quelli di una colonna di una tabella di
  decisione a cui lo spazio porta (§17.1.6), fino a un massimo di 200 valori. Il modello
  linguistico scrive allora le parole delle regole, e non quasi-sinonimi che nessuna
  regola usa. Quando il programma non marca nessun modello, il sistema li offre tutti;
- il sistema chiede al modello linguistico poco ragionamento (`reasoning(minimal)`) e gli
  permette risposte lunghe (`max_tokens(16384)`), così non taglia un documento lungo a
  metà di un fatto. Nella risposta cambia un `%` fuori da un passo citato nella parola
  `percent`, perché in LE un `%` apre un commento, e sposta dopo le indicazioni un punto
  che le precede;
- il sistema scrive un modello `; giudicato` quando il testo riporta la decisione di una
  persona (`secondo <chi>`, `perché "..."`), e anche quando l'autore del testo afferma il
  valore in parole semplici: quando l'annuncio di un negozio dice che un prodotto è una
  decorazione, il fatto nomina l'autore (`secondo il venditore`). Un valore che il testo
  si limita a suggerire non viene scritto, e il programma risponde allora a condizione
  (§2.1.4). Il sistema non scrive mai un modello che le regole concludono: le conclusioni
  del documento sono ciò che le regole devono ricalcolare, non fatti da dare al
  programma;
- il sistema controlla ogni passo sul testo, e dà l'avviso `quote_not_in_text` quando il
  modello linguistico ha scritto il passo con altre parole invece di copiarlo. Poi
  controlla i fatti sul programma, come per ogni risultato di **Scrivilo in italiano**;
- quando si è dato un indirizzo, il sistema aggiunge anche i fatti che dicono dove si
  trova il documento (§17.1.4), così i distintivi § dei nuovi fatti mostrano i loro passi.

L'editor conserva la provenienza di ogni fatto con la sua riga. Nel software la funzione
è `nl_to_le:english_to_le/8`, con le opzioni `document(Name)` e `base(Dir)`.

### 17.10 Viste: come uno schermo mostra un programma
Una **vista** dice come appare, a chi la usa, una schermata che esegue il programma:
quali fatti afferma un caso, come lo schermo li raggruppa, quale interrogazione dà il
risultato, e che cosa lo schermo mostra accanto al risultato. Una vista è una sezione di
frasi fisse, nel programma o in una risorsa che il programma include. Nulla ragiona con
quelle frasi, come nulla ragiona con `i fatti dello scenario richiedono una provenienza.`:
```le
la vista sportello affitti è:
    il titolo è "Sportello del sostegno all'affitto".
    il caso è uno scenario.
    i fatti su "la persona" sono
        una persona è residente,
        una persona ha un reddito basso,
        una persona riceve altri sussidi.
    gli altri fatti non possono essere aggiunti.
    il risultato è la risposta alla interrogazione aiuto.
    il risultato mostra le sue ragioni.
    il risultato mostra la fase raggiunta.
    la sezione rimedio dice "Condizioni di pagamento".
    il risultato può essere invertito.
    l'inversione mantiene una persona ha un reddito basso.
    il risultato è confrontato con lo scenario rich.
    il risultato chiede ciò che manca.
    i numeri sono mostrati con 2 decimali.
    la bozza dice "Esito: {the result}" quando vale.
```
La vista esecutiva (`/executive?program=<programma>&view=<nome>`) mostra la vista con
parti già pronte sullo schermo; quando un programma ha delle viste, la vista esecutiva le
elenca. I fatti, le domande e i risultati che una vista nomina sono **frasi dei modelli
del programma**, scritte come le condizioni di una regola. La tabella elenca le frasi che
una vista può usare. Stanno nella categoria `view` di `i18n/keywords.csv`, quindi una
vista si scrive nella lingua del programma:

| Frase | Che cosa mostra lo schermo |
|---|---|
| `il titolo è "<testo>"` | il titolo dello schermo |
| `il caso è uno scenario[, con i documenti in cui è indicato]` | un elenco da cui si sceglie uno degli scenari del programma (o un caso nuovo); i documenti che i suoi fatti citano |
| `il caso riguarda <costante>` | l'oggetto dei fatti che le risposte di un'intervista affermano |
| `i fatti su "<titolo>" sono <istanza>, <istanza>, …` | un gruppo di righe di fatti modificabili, ciascuna con la sua citazione. Un clic afferma ognuno dei fatti del gruppo che il caso non afferma. |
| `i giudizi sono <istanza>, …` | i fatti `; giudicato`, a parte |
| `gli altri fatti possono essere aggiunti` / `… non possono essere aggiunti` | se il caso può affermare fatti di altri modelli |
| `ogni fatto mostra chi lo afferma` | il `secondo` di ogni fatto |
| `il risultato è la risposta alla interrogazione <nome>[, guidato da <la parola>][, in <unità>]` | le risposte dell'interrogazione, con il valore del suo `quale <parola>` in grande |
| `il risultato è se <istanza>` | un risultato sì/no, per l'interrogazione che la vista scrive |
| `il risultato dice "<testo>" quando vale` / `… quando non vale` | il risultato con le parole della vista |
| `il risultato mostra le sue citazioni` | i passi citati della dimostrazione; ognuno apre il suo passo |
| `il risultato mostra le sue ragioni` | i fatti da cui il risultato dipende. Per un risultato che FALLISCE: il **perché no**, cioè le condizioni non soddisfatte (sotto) |
| `il risultato mostra la fase raggiunta` | l'elenco delle sezioni applicabilità / questione / rimedio (§17.4) |
| `il risultato chiede ciò che manca` | i fatti del caso che la dimostrazione fallita ha cercato; un clic afferma ciascuno |
| `i fatti sono chiesti uno alla volta` | un'intervista: le domande della vista. Lo schermo pone ogni domanda solo finché la risposta ne può ancora dipendere. |
| `la domanda per <istanza> è "<testo>"` | la domanda per un fatto (e le sue parole nelle ragioni e nell'inversione) |
| `il risultato può essere invertito[, come "<testo>"]` | i cambiamenti minimi che cambiano il risultato (§17.7) |
| `l'inversione mantiene <istanza>, <istanza>, …` | fatti che l'inversione non aggiunge, non toglie e non cambia mai. Definiscono il caso (l'articolo e il suo codice, una data di prestazione), così nessuna risposta ne propone un altro. |
| `la sezione <nome> dice "<testo>"` | l'elenco delle sezioni e il «fallisce a» con le parole della vista (`la sezione rimedio dice "Condizioni di pagamento"`) |
| `le risposte a "<corpo di interrogazione>" sono elencate come "<titolo>"` | una tabella delle risposte di un'altra interrogazione, con una colonna per ogni `quale` |
| `il risultato è confrontato con lo scenario <nome>` | il risultato di un altro scenario, e dove fallisce |
| `i documenti del caso sono mostrati accanto ai fatti` | i documenti citati, aperti, con i loro passi segnati |
| `i casi sono elencati con i loro risultati` | tutti gli scenari, ciascuno con il suo risultato e la sua risposta attesa, eseguiti uno dopo l'altro (con l'avanzamento e un pulsante per fermare) |
| `il caso è segnalato come "<etichetta>" quando "<corpo di interrogazione>"` / `… quando la query <nome> ha una risposta` | una fascia sopra tutte le altre parti ogni volta che l'interrogazione ha una risposta per il caso (un rifiuto, un rinvio: una decisione che ferma la pratica). La seconda forma serve per un'interrogazione con valori di testo, che un corpo tra virgolette non può contenere. |
| `i numeri sono mostrati con <N> decimali` | i numeri dello schermo, con N decimali. Senza questa frase lo schermo toglie solo il rumore della virgola mobile: mostra 698.4000000000001 come 698.4. |
| `la bozza dice "<testo con {the result}, {the answer}, {the answers}, {the facts}, {the citations}, {the reasons}, {the missing}, {the case}>"` | un testo da copiare, riempito con il risultato |
| `la bozza dice "<testo>" quando vale` / `… quando non vale` | un testo per ogni esito: un'approvazione e un rifiuto |

Tre particolarità dell'italiano. La parola chiave è `alla interrogazione`, senza elisione:
`all'interrogazione` si scioglie in `a lo interrogazione` e non corrisponde. La forma con
nome di `il caso è segnalato come` dice `quando la query <nome>`, con la parola `query`,
come è scritta in `i18n/keywords.csv`. I segnaposto della bozza (`{the result}`,
`{the reasons}`, …) restano in inglese.

- **Il verificatore controlla la vista.** Questi sono errori:
  - una frase che non corrisponde a nessuna forma di vista (`view_unknown_sentence`);
  - una frase di nessun modello (`view_unknown_template`);
  - un'interrogazione o uno scenario che il programma non ha (`view_unknown_query`,
    `view_unknown_scenario`);
  - una domanda per una tabella che non è un'interrogazione (`view_bad_question`);
  - due viste con lo stesso nome (`view_duplicate_name`).

  Questi sono avvisi:
  - un giudizio il cui modello non ha `; giudicato` (`view_not_judged`);
  - un fatto che il caso può affermare ma che le regole concludono anche
    (`view_derived_fact`);
  - nessun risultato (`view_no_result`);
  - una frase scritta due volte (`view_said_twice`);
  - un titolo che l'interrogazione non chiede (`view_headed_by_unknown`);
  - l'elenco delle sezioni in un programma senza le sezioni riservate
    (`view_stage_without_sections`);
  - citazioni o documenti in un programma che non cita nulla (`view_nothing_cited`);
  - una sezione che il programma non ha (`view_unknown_section`);
  - un fatto mantenuto che le regole concludono (`view_keeps_derived`).
- **Perché no.** Quando un risultato fallisce, il pannello delle ragioni elenca le
  **condizioni che il caso non ha soddisfatto** (`le_why_not.pl`; `answeringQuery` con
  `whyNot: true` risponde `unmet`). Il sistema le legge nella spiegazione del fallimento,
  una regola per tentativo. Quando più regole possono concludere qualcosa, segue solo i
  tentativi arrivati PIÙ VICINO: quelli in cui erano vere più condizioni prima di quella
  che è fallita, e tra questi quelli che hanno soddisfatto la parte più grande di sé
  stessi. Così non dà mai come ragione il primo test di un'altra alternativa (per esempio
  l'elenco dei codici di un'altra polizza). Ogni condizione in fondo all'elenco è di uno
  di due tipi:
  - **non indicato** (`not_stated`): un fatto che il caso può affermare ma non afferma; la
    pratica non ne dice nulla;
  - **non soddisfatto** (`not_met`): un confronto falso per i valori del caso, una negazione il cui
    oggetto è vero, un fatto che il caso afferma con un altro valore, un giudizio
    registrato nella direzione opposta, o qualcosa che nessuna regola conclude.

  Lo schermo mostra ogni condizione con la regola che la chiede, la provenienza di quella
  regola e i fatti che la regola ha confrontato. Le citazioni di un risultato fallito sono
  i passi di quelle regole. `openQuestions` chiede solo i fatti che i tentativi più vicini
  non hanno. Una bozza li nomina come `{the reasons}` (tutti) e `{the missing}` (i fatti
  da chiedere). Un segnaposto di lista su una riga a parte dà un elemento per riga; `\n`
  in una bozza va a capo.
- **Modificare il caso.** Quando si cambia un fatto, i risultati diventano superati e si
  attiva il pulsante **Rivalutare**; premere Invio in un campo fa lo stesso. Una casella
  **automaticamente** rivaluta dopo ogni modifica. Dopo la nuova valutazione l'editor
  evidenzia le risposte cambiate e barra quelle che non ci sono più. Le regole non sanno
  usare alcuni valori al loro posto: un numero tra virgolette dove le regole lo
  confrontano con un numero, un testo scritto come un numero, o un valore quasi uguale a
  uno che le regole verificano. L'editor segnala un valore così sopra il risultato
  (`answeringQuery` risponde `valueWarnings` per un caso digitato;
  `le_verifier:fact_value_warnings/3`; lo stesso controllo sugli scenari di un programma
  dà l'avviso `mistyped_value`). Un fatto che dà solo un tipo (`veicolo 1 è un veicolo`)
  resta nel caso, ma lo schermo lo mostra su una riga, non come riga a parte. Ogni parte
  dello schermo dice che cos'è quando ci si porta sopra il puntatore del mouse.
- **Quando l'editor carica un programma**, la risposta contiene ogni vista pronta all'uso
  (`views`, `le_views:program_views/2`). L'operazione `answeringQuery` aggiunge la
  sezione `checklist`, e con essa `unmet`. `openQuestions` dà i fatti che una
  dimostrazione fallita ha cercato. `draftView` prepara la bozza di una vista.
- **La vista automatica.** Quando un programma non dichiara una vista propria, la vista
  esecutiva ne offre una (`view=*`): la bozza descritta al punto seguente, che il sistema
  calcola solo quando si apre la vista (l'operazione `automaticView`,
  `le_views:automatic_view/3`). Una vista dichiarata dal programma la sostituisce.
- **Genera vista LE** dell'assistente LE aggiunge una prima vista, ricavata dal programma
  stesso: i fatti del caso come un gruppo, i modelli giudicati, la prima interrogazione
  (o la prima conclusione) come risultato, e tutto il resto che il programma può
  mostrare. L'assistente propone poi una richiesta per migliorare quella vista.

Un tutorial che costruisce una vista passo per passo, in inglese:
[IntroducingLEViews.md](../tutorials/views.md). Si vedano, in inglese, le viste di
`examples/regulatory/eu261_integration.le` (uno sportello reclami), `flip_housing.le`
(un'intervista), `judged_damage.le`, `sections_benefit.le`,
`examples/regulatory/customs/cbp_62.le` (un foglio di lavoro di classificazione) e gli
sportelli di copertura di `examples/regulatory/medicare/pap_cases.le` e `pmd_cases.le`.
Una vista in spagnolo è in `examples/regulatory/es_riesgos_extraordinarios/quien_paga.le`.

### 17.11 Ricerche di casi: tutti i casi, e le proprietà
```le
interrogazione casi è:
    quali casi fanno sì che
        una persona riceve il sostegno all'affitto.

interrogazione prop è:
    c'è un caso in cui
        una persona ha diritto all'aiuto
        e la persona riceve altri sussidi.
```
Un **caso** è ciò che uno scenario deve dire per rendere vero un obiettivo: i fatti che lo
scenario afferma, quelli che non deve affermare, e i valori che quei fatti devono avere.
Uno scenario mette alla prova un caso; una ricerca di casi esamina tutti i casi che un
programma permette, senza scenario.

- **`quali casi fanno sì che G`** (o `quale caso fa sì che G`) elenca ogni caso in cui G
  è vero. Ogni risposta è un caso, in termini generali, e nomina gli scenari del programma
  che lo soddisfano, o dice che nessuno scenario lo copre. Un caso che nessuno scenario
  copre è un caso che i test del programma non hanno mai provato. Per elencare i casi in
  cui G fallisce, si chiede `non è il caso che G`. Con le regole del §17.7 la prima
  interrogazione risponde, nell'ortografia attuale del sistema:
  `caso 1 di 1: una persona è residente e la persona ha un reddito basso e non è il caso che la persona riceve altri sussidi; nessuno scenario lo copre`.
- **`c'è un caso in cui G`** (o `può essere il caso che G`) cerca un caso che violi una
  proprietà. G si scrive come la situazione che non deve mai verificarsi. Ogni risposta è
  un caso in cui la situazione si verifica. Quando non c'è, l'unica risposta lo dice, e
  dice se la ricerca ha esaminato tutti i casi
  (*non esiste un tale caso: la ricerca ha coperto tutti i casi*) o si è fermata a uno dei
  suoi limiti. Uno scenario può attendere quella risposta
  (`… attende risposte ["non esiste un tale caso: la ricerca ha coperto tutti i casi"]`),
  e la proprietà diventa uno dei test del programma.
- **Nell'editor.** **Varie ▸ Cerca casi** pone l'una o l'altra ricerca sull'interrogazione
  scelta. L'editor mostra la frase dell'interrogazione in una finestra, dove si può
  modificare.
- **Uno scenario pronto.** Ogni caso viene con uno scenario che lo soddisfa. La ricerca
  sceglie gli individui e i valori: `person_1`, un reddito di 17500 tra i limiti 15000 e
  20000, una data compatibile con i confronti tra date. Nell'editor, un caso che nessuno
  scenario copre ha il pulsante **Aggiungi come scenario**, che aggiunge quello scenario
  al programma con il nome `case_2` (o il primo nome libero). Eseguendo di nuovo
  l'interrogazione, il caso mostra *coperto dallo scenario case_2*.
- **Quali fatti può affermare un caso.** Un caso afferma fatti dei modelli di elemento di
  scenario, come un'inversione (§17.7): i modelli marcati `; indefinito` o `; giudicato`,
  oppure, in un programma che non marca nessun modello, quelli che nessuna regola
  conclude. Quando il programma stesso afferma i fatti di un modello (per esempio una
  tabella di aliquote), la ricerca legge quel modello da quei fatti e non lo assume mai.
  La ricerca può anche assumere un modello marcato `; assumibile` (§2.1.4). I vincoli di
  integrità del programma (`non deve essere vero che …`, §3.3) eliminano i casi che
  vietano.
- **Come procede la ricerca.** La ricerca è il ragionamento stesso del Logical English,
  eseguito su uno scenario vuoto. Ogni volta che il ragionamento ha bisogno di un fatto di
  un modello di elemento di scenario, lo assume. Quando ha bisogno che un fatto manchi
  (`non è il caso che …`), registra ogni modo in cui il fatto può essere vero, e quando il
  caso è completo si assicura che nessuno di questi modi lo sia. Un fatto assunto che il
  caso non afferma semplicemente manca. Un confronto che può rendere vero il fatto è
  sostituito dal suo opposto (*l'importo è inferiore o uguale a 15000*). Un confronto su un
  numero non ancora noto diventa un vincolo su quel numero: un risolutore di vincoli (la
  `library(clpq)` di SWI-Prolog) conserva i vincoli, elimina i casi i cui vincoli si
  contraddicono, e dà a ogni numero i suoi limiti. La ricerca risolve allo stesso modo i
  confronti tra date, in giorni. Due fatti di un modello il cui ultimo spazio contiene un
  valore (*una persona ha un reddito di un importo*), o di un modello `; un valore`
  (§2.1.8), contano come un solo fatto: una persona ha un solo reddito. Quando un caso più
  piccolo dà già un caso, la ricerca non lo elenca.
- **Totali e liste di fatti assunti.** Un conteggio di fatti che il caso assume si legge
  come *almeno* il numero di fatti che il caso mostra, e una nota lo dice. Una lista di
  questi fatti è quella dei fatti che il caso mostra. Un totale è la somma dei valori che
  il caso mostra, compresi quelli non ancora noti, e la ricerca lo conserva come vincolo.
- **Che cosa la ricerca non fa esattamente:** ogni risposta lo dice in una nota. Può
  essere un totale o un conteggio (`è la somma di ogni …`) o un `per tutti i casi in cui`
  su fatti assunti (sopra), una condizione che la ricerca non ha saputo risolvere e ha
  conservato senza cambiarla, o un limite raggiunto. Quattro opzioni Prolog fissano i
  limiti: `le_cases_max` (200 casi), `le_cases_seconds` (60 secondi),
  `le_cases_max_negation_proofs` (40 modi di dimostrare l'obiettivo di un
  `non è il caso che`) e `le_cases_max_denials` (64). «Tutti i casi» vuol dire ogni
  combinazione dei fatti che i modelli del programma permettono, entro quei limiti.
- **Senza un'interrogazione scritta:** come ogni corpo di interrogazione, una ricerca di
  casi si può anche scrivere nel campo dell'interrogazione personalizzata dell'editor.

Si vedano, in inglese, `examples/regulatory/case_search.le` e l'interrogazione
`rn cases` di `examples/regulatory/medicare/aeds_cases.le` (41 casi della copertura
Medicare dei defibrillatori esterni, di cui le richieste di prova del programma ne
coprono nove).

## 18. Particolarità dell'italiano
Questa sezione non ha un corrispondente nel riferimento inglese. Raccoglie ciò che
l'Italiano Logico ha di proprio, come l'hanno misurato le prove fatte per questo
documento.

### 18.1 Elisioni e preposizioni articolate
Prima di leggere una frase, il sistema scioglie gli apostrofi e le preposizioni
articolate, secondo le colonne `elisions` e `contractions` della riga italiana di
`i18n/languages.csv`:

| Forma scritta | Forma sciolta |
|---|---|
| `l'`, `d'`, `un'`, `c'` | `lo`, `di`, `una`, `ci` |
| `quest'`, `quell'` | `questa`, `quello` |
| `dell'`, `all'`, `dall'`, `nell'`, `sull'` | `dello`, `allo`, `dallo`, `nello`, `sullo` |
| `al`, `allo`, `alla`, `ai`, `agli`, `alle` | `a il`, `a lo`, `a la`, `a i`, `a gli`, `a le` |
| `dal`, `dallo`, `dalla`, `dai`, `dagli`, `dalle` | `da il`, `da lo`, `da la`, `da i`, `da gli`, `da le` |
| `del`, `dello`, `della`, `dei`, `degli`, `delle` | `di il`, `di lo`, `di la`, `di i`, `di gli`, `di le` |
| `nel`, `nello`, `nella`, `nei`, `negli`, `nelle` | `in il`, `in lo`, `in la`, `in i`, `in gli`, `in le` |
| `sul`, `sullo`, `sulla`, `sui`, `sugli`, `sulle` | `su il`, `su lo`, `su la`, `su i`, `su gli`, `su le` |

Con l'apostrofo le due cose si sommano: `dell'anno` diventa `di lo anno`, `all'Aquila`
diventa `a lo Aquila`. Le due forme sono quindi la stessa frase:
- un modello, una regola, un fatto e un'interrogazione possono scrivere l'una o l'altra.
  Una regola può dire `nel Regno Unito` e uno scenario `in il Regno Unito`, o il
  contrario; `l'importo` e `lo importo` sono lo stesso rimando a `un importo`, e
  `un'altra persona` è `una altra persona`;
- con il modello `*una persona* nasce in *un luogo*`, il fatto
  `Marco nasce nel Regno Unito.` ha nello spazio la costante `il Regno Unito`;
- una risposta attesa (§12) si confronta dopo lo scioglimento, quindi
  `"Marco nasce nel Regno Unito"` passa.

Le **risposte** di un'interrogazione mostrano la forma sciolta, le **spiegazioni** di
nuovo la forma breve. L'interrogazione `quale persona nasce in il quale luogo` risponde
`Marco nasce in il Regno Unito`, e la sua spiegazione mostra
*Marco nasce nel Regno Unito*. Poiché `l'` diventa sempre `lo`, anche davanti a un nome
femminile, una risposta mostra `lo aliquota di anna è 30`.

La **preposizione resta quella scritta**. `Dora è nata all'Aquila` è
`Dora è nata a lo Aquila`, e non corrisponde al modello `*una persona* è nata in *un luogo*`,
che chiede `in`: il sistema segnala il fatto con un messaggio che comincia con
`Manca un modello per`, e lo scenario resta senza quel fatto. Si scrive un modello per
ogni preposizione che si userà, o si scelgono parole fisse che non chiedano un articolo
davanti allo spazio (`nasce a *un luogo*`, con la costante `Londra`).

Limiti misurati:
- la `d` eufonica non è riconosciuta: `ad anna` non è `a anna`, e
  `la diffida è stata consegnata ad anna.` dà `Manca un modello per`. Si scrive
  `a anna`, o si sceglie un nome o una parola fissa che eviti la forma;
- in un'indicazione di provenienza (`come indicato in`, `a <punto>`) e nell'etichetta di
  una regola le forme contratte storpiano il documento e il punto registrati: si scrive
  `come indicato in il modulo a sezione 2` (§17.1.1, §15.5);
- in una vista la parola chiave è `alla interrogazione`, non `all'interrogazione`
  (§17.10);
- dentro un goal `prolog` l'articolo non si elide: `il id`, non `l'id` (§15.6);
- una spiegazione elide `di` davanti a una vocale anche dove l'italiano non lo fa:
  `il reddito d'anna è 20000`, `la migliore corrispondenza d'a red bicycle …`;
- le frasi delle indicazioni nelle spiegazioni usano `stando a` e `a il`
  (`stando a il perito, … a il pagina 3`).

### 18.2 Genere e numero delle parole fisse
Le parole fisse di un modello non si accordano al nome che riempie lo spazio. Nel
programma `examples/it/cittadinanza.le` il modello dice
`*una persona* è qualificata per determinare la paternità`, e il fatto su Harry deve
quindi dire `Harry è qualificata per determinare la paternità`. Ci sono due rimedi:
- scegliere parole che valgano per tutti: `ha a carico`, `frequenta`, `dichiara`, come in
  `examples/it/bonus_asilo_nido.le`;
- dichiarare la seconda forma come sinonimo (§2.1.2), così le due forme sono lo stesso
  predicato:
  ```le
  i modelli sono:
      *una persona* è qualificata; sinonimo *una persona* è qualificato.
      *una persona* può decidere.

  la base di conoscenza k include:
      una persona può decidere se la persona è qualificata.
  ```
  Con i fatti `Harry è qualificato.` e `Anna è qualificata.`, l'interrogazione
  `quale persona può decidere` risponde `Anna` e `Harry`, e ogni spiegazione mostra il
  fatto nella forma in cui è scritto.

Le parole chiave che dipendono dal genere hanno già le due forme: `; sconosciuto` /
`; sconosciuta`, `è noto` / `è nota`, `è diverso da` / `è diversa da`, `è pubblicato a` /
`è pubblicata a`, `una delle seguenti` / `uno dei seguenti`. Le parole dei qualificatori
(§6.1) hanno il maschile e il femminile (`primo`, `prima`, `altro`, `altra`).

Lo stesso vale per il numero: un modello al singolare non corrisponde a una frase al
plurale, e una frase dopo `che` resta all'indicativo (`a meno che la persona riceve altri
sussidi`): il congiuntivo `riceva` è un'altra parola e non corrisponde al modello.

### 18.3 Numeri
La virgola separa i decimali e il punto le migliaia (colonne `decimal_sep` e
`thousands_sep` di `i18n/languages.csv`): `1,5` è uno e mezzo, `18.500,50` è
diciottomilacinquecento e cinquanta centesimi. Una risposta e una spiegazione mostrano lo
stesso numero senza il punto delle migliaia e senza gli zeri finali: `18500,5`.
- In un elenco si scrive uno spazio dopo ogni virgola, `[1, 5]`, perché `[1,5]` è la lista
  del solo numero uno e mezzo.
- In una risposta attesa (§12) un numero si scrive senza il punto delle migliaia:
  `"2000000 è grande"` passa, `"2.000.000 è grande"` no.
- I numeri delle espressioni aritmetiche seguono le stesse regole: `* 0,2`,
  `> 1.234.567`.

### 18.4 Date
Le date si scrivono sempre nella forma `AAAA-MM-GG`, con l'anno davanti: `2026-12-08`
(§7.1). La forma `08/12/2026` non è una data. `in 2021-10-09`, come scrive il programma
`cittadinanza`, non è un italiano elegante; un modello può dire `in data *una data*`,
che si legge come un atto amministrativo:
```le
i modelli sono:
    *una persona* nasce a *un luogo* in data *una data*.
```
Il fatto è allora `Marco nasce a Londra in data 2023-05-02.`

### 18.5 Articoli e maiuscole nei nomi
- Un gruppo definito che nessuna variabile ha aperto è una costante con il suo articolo
  (§6.0): `il Regno Unito`, `il coniglio bianco`. Una costante senza articolo (`Londra`,
  `pretesa uno`) evita la domanda su quale articolo usare e si legge uguale nelle
  risposte e nelle spiegazioni.
- Un nome proprio maiuscolo all'inizio di un'interrogazione o dopo `non è il caso che` in
  uno scenario è letto come una variabile (§3, §3.2); in quelle posizioni si scrive il
  nome in minuscolo (`bob`, `ugo`). Nei fatti ordinari di uno scenario i nomi maiuscoli
  funzionano (`Alice è la madre di John.`).
- Un nome che comincia con una vocale non deve seguire `ad` (§18.1).

### 18.6 Due spazi di seguito
Un modello non può avere due spazi uno accanto all'altro, in nessuna lingua: tra
`*una persona*` e `*una cosa*` deve esserci almeno una parola fissa.

## 19. Costruzioni dalle formulazioni di polizze e leggi

Le polizze assicurative, le loro schede e molte leggi dicono alcune cose in un modo
fisso: un elenco dopo «uno dei seguenti:», condizioni che valgono per un'intera
sezione, un'eccezione che nomina la clausola che limita («questa esclusione non si
applica a …»), importi con limiti e franchigie, e cause che agiscono «direttamente o
indirettamente». Le costruzioni di questa sezione permettono a un programma di dire
queste cose nello stesso modo. Ognuna è una forma breve del Logical English comune: il
sistema la trasforma nelle condizioni descritte dai §3–§7, e risposte, spiegazioni e
test sono quelli della forma lunga. Fanno parte di LE di base, e anche LE per LPS le
legge, salvo dove una sottosezione dice altrimenti. I programmi di esempio indicati sono
in inglese; gli esempi di questa sezione sono stati verificati in italiano.

### 19.1 Liste di valori: `uno dei seguenti:`

Una condizione che finisce con `uno dei seguenti:` è una **radice**. Ogni riga sotto di
essa dà un valore che completa la frase:

```le
regola rischi_nominati:
paghiamo un sinistro se
    il sinistro è causato da uno dei seguenti:
        incendio;
        fulmine;
        tempesta;
        alluvione; o
        fuoriuscita di acqua
    e non è il caso che
        il sinistro è escluso.
```

I valori riempiono l'ultimo spazio della frase, quindi il sistema legge la condizione
come una sola frase con una variabile in quello spazio e una lista:
`il sinistro è causato da una causa e la causa è in [incendio, fulmine, tempesta,
alluvione, fuoriuscita di acqua]` (§7, `*V1* è in *V2*`).

- `nessuno dei seguenti:` dice che la frase non è vera per nessun valore della lista:
  `non è il caso che` la coppia di condizioni qui sopra.
- `tutti i seguenti:` (o `ciascuno dei seguenti:`) chiede ogni valore a turno: una
  condizione per ogni valore, unite da `e`.
- **Una lista con un nome.** Una lista che più regole usano può essere una costante
  (§2.3), e una condizione può allora nominarla con `uno di` o `nessuno di`:
  ```le
  le costanti sono:
      i rischi coperti è [incendio, fulmine, tempesta, alluvione, fuoriuscita di acqua].
  ...
      e il sinistro è causato da uno dei rischi coperti
  ```
  La preposizione articolata si scioglie come sempre (§18.1): `uno dei rischi coperti`
  è `uno di` seguito dal nome `i rischi coperti`.
- **Le voci.** Ogni voce è una riga. Il sistema toglie un `;`, una `,`, un `; o` o un
  `; e` alla fine della riga, e un contrassegno `(a)`, `(1)`, `(iv)` o `a)` all'inizio.
  (Un contrassegno con il punto, come `a.`, non è possibile, perché un punto chiude una
  frase del Logical English.) Il sistema non divide una voce alle sue virgole o alla sua
  *o*, perché le parole di una voce possono contenerle: `terreni, prati, alberi o
  colture` è un solo valore, e uno scenario deve dare esattamente quel valore. Si
  scrive un valore per riga quando ogni valore deve essere separato. Un valore di più
  parole, come `fuoriuscita di acqua`, è un solo valore.
- **Voci che non sono valori.** Quando le voci non riempiono lo stesso spazio di una
  sola frase (per esempio quando sono parti di frasi: `dura indefinitamente; non ha
  una cura nota`), il sistema legge le frasi completate, unite da `o` (da `e` per
  `tutti i seguenti`), e dà la nota `value_list_sentences`. Così un autore che voleva
  una lista di valori vede che i valori non hanno riempito un solo spazio.
- Le parole prima dell'espressione devono essere una radice. In italiano
  `uno dei seguenti` e `tutti i seguenti` sono anche parole delle alternative
  raggruppate delle estensioni di InsurLE ([extensions.md](extensions.md) §15.4, in
  inglese; §4): una riga che comincia con `uno dei seguenti:` senza nulla prima è quel
  blocco, e le sue righe sono frasi intere.

Vedere `examples/moreExamples/language/wordings/lists.le`.

### 19.2 Condizioni di una sezione: `sezione … si applica quando:`

Una polizza dice spesso una sola volta ciò che vale per un intero gruppo di clausole:
«Le seguenti esclusioni si applicano alla garanzia A», «Queste definizioni valgono per
questa sezione». Un contrassegno di sezione (§3.1) può portare condizioni di questo
tipo. Valgono per ogni regola della sezione, fino al contrassegno di sezione seguente:

```le
sezione fabbricati si applica quando:
    un sinistro riguarda un bene
    e il bene fa parte dei fabbricati
    e il sinistro avviene durante il periodo di assicurazione.

regola usura:
un sinistro è escluso se il sinistro è causato gradualmente.

regola disabitato:
un sinistro è escluso se
    il bene è disabitato da più di 60 giorni consecutivi
    e il sinistro è causato da uno dei seguenti:
        fuoriuscita di acqua; o
        furto.
```

Il sistema legge le condizioni della sezione dopo la testa di ogni regola e prima delle
condizioni della regola stessa. Quindi `regola usura` significa:
`un sinistro è escluso se il sinistro riguarda un bene e il bene fa parte dei
fabbricati e il sinistro avviene durante il periodo di assicurazione e il sinistro è
causato gradualmente`.

- **Le cose della testa.** Nelle condizioni della sezione, un'espressione `un <cosa>` o
  `una <cosa>` che nomina una cosa della testa della regola è quella cosa: `un sinistro`
  qui sopra è il sinistro della testa di ogni regola. Le altre espressioni con `un`
  nominano cose nuove, che le regole nominano poi con l'articolo determinativo, come
  `regola disabitato` nomina `il bene`.
- **Fatti.** Un fatto nella sezione diventa una regola che ha per condizioni quelle
  della sezione: `un sinistro è un sinistro ai fabbricati.` vi significa
  `un sinistro è un sinistro ai fabbricati se` le tre condizioni.
- **Le deroghe** (§19.3) nella sezione non prendono le sue condizioni: si leggono nella
  regola che limitano, che le ha già.
- Il nome della sezione è registrato come per ogni sezione (§3.1), e il contrassegno
  `sezione <nome> è:` (senza condizioni) chiude le condizioni della sezione precedente.
- **LE per LPS.** In una legge causale (`quando … allora …`) le condizioni della
  sezione vengono dopo le condizioni della legge, così l'evento che fa scattare la legge
  resta il suo unico evento. Una condizione della sezione che è un evento o un'azione è
  un errore (`section_conditions_event`): darebbe a ogni legge un secondo innesco.
- Una condizione della sezione che il sistema non riesce a leggere è un errore sulla
  sezione (`section_conditions_unread`), e le regole si leggono senza le condizioni
  della sezione.

Vedere `examples/moreExamples/language/wordings/sections.le`.

### 19.3 Deroghe: `regola … non si applica se …`

In una polizza, un'esclusione è spesso seguita da un'eccezione: «Questa esclusione non
si applica tuttavia a …». In inglese gli assicuratori la chiamano **write-back**; qui la
chiamiamo **deroga**. Una deroga è una regola a sé che nomina, con la sua etichetta
(§15.5), la regola che limita, e dice quando quella regola non si applica:

```le
regola veicoli_semoventi con provenienza la polizza a articolo IV.5,
    confronta "Veicoli o macchine semoventi, comprese le loro parti e attrezzature.":
una voce di danno è esclusa se
    la voce di danno riguarda un bene
    e il bene è un veicolo semovente.

regola veicoli_di_servizio con provenienza la polizza a articolo IV.5,
    confronta "Copriamo però i veicoli o le macchine semoventi non immatricolati per la circolazione su strade pubbliche":
regola veicoli_semoventi non si applica se
    non è il caso che il bene è immatricolato per la circolazione su strade pubbliche
    e il bene serve principalmente al luogo descritto.
```

Il sistema aggiunge `e non è il caso che` e le condizioni della deroga alla regola che
essa nomina. Così `regola veicoli_semoventi` non dà risposta per un bene che non è
immatricolato per le strade pubbliche e serve al luogo descritto.

- **Le cose della regola.** Le condizioni della deroga si leggono nella regola che
  limita, quindi `il bene` è il bene di quella regola. Un'espressione con `un` nomina
  una cosa nuova, come in ogni condizione.
- **Eccezioni alle eccezioni.** Una deroga può avere un'etichetta, e un'altra deroga può
  nominarla. Il sistema applica prima la più interna: le condizioni della deroga interna
  vanno dentro la negazione che aggiunge quella esterna. I tre livelli della clausola
  sul gelo di una polizza per la casa (il gelo; salvo che si sia usata una cura
  ragionevole; ma per un edificio con impianto a pioggia conta solo una certa cura) sono
  tre regole in `examples/moreExamples/language/wordings/writebacks.le`.
- **Una regola che non si applica mai.** `regola disabitata non si applica.` (senza
  condizioni) toglie la regola: non dà mai una risposta. Un'appendice alla scheda che
  cancella una clausola si scrive così.
- **Il suo significato.** Una deroga dice solo che la regola che nomina non si applica.
  Non rende vero nulla. Quando una deroga dice «copriamo …», la copertura viene comunque
  dalla regola che la concede, ed è ciò che le polizze intendono con «un sinistro
  altrimenti coperto».
- **Un fatto con etichetta** che una deroga nomina diventa una regola che ha come unica
  condizione la negazione della deroga.
- **Errori.** Una deroga che non nomina nessuna regola del programma
  (`exception_unknown_rule`), deroghe che si limitano a vicenda in un ciclo
  (`exception_cycle`) e condizioni che non si leggono nella regola che limitano
  (`exception_unread`) sono errori sulla deroga.
- Il sistema registra ogni deroga come `le_exception(Regola, Deroga, Inizio, Fine)`
  nella base di conoscenza (§13), per le spiegazioni e per il writer.
- **LE per LPS.** Una deroga può nominare una legge causale o una regola reattiva con
  etichetta (`le-for-lps.md` §3.4 di LPS2). Le sue condizioni vanno dopo quelle della
  legge, come `holds(not …)` per un fluente.

Vedere `examples/moreExamples/language/wordings/writebacks.le`.

### 19.4 Espressioni di importo: `fino a`, `meno`, `il minore dei due`

Una clausola di liquidazione dice come si calcola un importo, nell'ordine in cui lo si
calcola: «il costo di riparazione o il valore di mercato, il minore dei due, meno la
franchigia, fino al limite per oggetto». Le stesse parole possono essere il valore di
una frase:

```le
regola indennizzo:
l'indennizzo di una richiesta è
    il costo di riparazione dell'oggetto o il valore di mercato dell'oggetto, il minore dei due,
    meno la franchigia,
    fino al limite per oggetto
se la richiesta riguarda un oggetto.
```

| Espressione | Significa | Il sistema scrive |
|---|---|---|
| `A, fino a L` (o `entro il limite di L`) | A, ma non più di L | `min(A, L)` |
| `A meno D` | la parte di A sopra D, e 0 quando D è più di A | `max(A - D, 0)` |
| `A o B, il minore dei due` (o `quale che sia il minore`) | il più piccolo dei due | `min(A, B)` |
| `A o B, il maggiore dei due` (o `quale che sia il maggiore`) | il più grande dei due | `max(A, B)` |
| `il minore dei seguenti:` (`il maggiore dei seguenti:`), un valore per riga | il più piccolo (il più grande) di essi | `min(A, min(B, C))` |

Ogni espressione agisce su tutto ciò che la precede, come si legge la polizza. I valori
sono numeri, costanti (§2.3), funzioni (§2.4), variabili e aritmetica
(`il numero di notti del ricovero * 100, fino a 2000`).

- **Dove.** Nel valore della testa di una regola, di un fatto e di una condizione:
  `e P è il valore di mercato dell'oggetto meno la franchigia, fino al limite per oggetto`.
  Il valore deve riempire l'ultimo spazio di una frase il cui tipo è un importo
  (`importo`, `limite`, `franchigia`, `pagamento`, `prestazione` e simili), o lo spazio
  dopo `è` quando una variabile lo precede. Altrove le parole conservano il loro
  significato comune, e `meno di` non è mai un'espressione di importo.
- **Quando si calcola l'importo.** In una testa o in un fatto, dopo le condizioni della
  regola, che nominano ciò che l'importo usa (`l'oggetto` qui sopra). La regola
  significa quindi `l'indennizzo di una richiesta è un importo AMA se la richiesta
  riguarda un oggetto e AMA = min(max(min(il costo di riparazione dell'oggetto, il
  valore di mercato dell'oggetto) - la franchigia, 0), il limite per oggetto)` (§7).
- **`meno` non dà mai un importo negativo**, perché una franchigia o uno scoperto porta
  il pagamento a zero, non sotto lo zero. Per una differenza che può essere negativa si
  scrive `A - D`.
- **Righe.** Un'espressione può continuare su più righe quando ogni riga dopo la prima
  comincia con un modificatore (`meno`, `fino a`, `il minore dei due` …).
  `il minore dei seguenti:` prende i suoi valori dalle righe sotto di sé, solo in una
  condizione, perché un `;` nella testa di una regola apre un'aggiunta (§2.1):
  ```le
      e P è il minore dei seguenti:
          il limite del fabbricato;
          il costo di ricostruzione per la richiesta; o
          la spesa sostenuta per la richiesta,
          meno la franchigia
  ```
- La preposizione articolata si scioglie anche qui (§18.1): `fino al limite` è
  `fino a il limite`.
- **LE per LPS.** Le espressioni sono anche il valore di un aggiornamento:
  `allora la riserva che è una riserva diventa riserva meno importo`.

Vedere `examples/moreExamples/language/wordings/amounts.le`.

### 19.5 Catene causali: `; catena di:`

Una clausola di copertura paga un sinistro «causato da» un evento; un'esclusione toglie
un sinistro «causato direttamente o indirettamente da» un evento. Uno scenario enuncia
le cause dirette, e «direttamente o indirettamente» è la loro catena. Un'aggiunta a un
modello (§2.1) dice che un modello è la catena di un altro:

```le
i modelli sono:
    *un evento* è causato direttamente da *un evento*.
    *un evento* è causato direttamente o indirettamente da *un evento*; catena di: *un evento* è causato direttamente da *un evento*.
```

Il sistema ha allora queste due regole, che non si scrivono:

```le
un evento è causato direttamente o indirettamente da una causa
    se l'evento è causato direttamente dalla causa.
un evento è causato direttamente o indirettamente da una causa
    se l'evento è causato direttamente da un altro evento
    e l'altro evento è causato direttamente o indirettamente dalla causa.
```

- I due modelli hanno due spazi: prima la cosa, poi la causa (o la cosa seguente nella
  catena); altrimenti l'errore è `chain_not_binary`.
- Un ciclo nei fatti (a causa b, b causa a) termina: il ragionatore non pone di nuovo
  una domanda a cui sta già cercando di rispondere.
- **«Indipendentemente da qualsiasi altra causa».** La clausola di causalità concorrente
  di una polizza («Tale sinistro è escluso indipendentemente da qualsiasi altra causa o
  evento che contribuisca al sinistro contemporaneamente o in qualsiasi sequenza») non
  richiede una costruzione. Un'esclusione in Logical English è vera quando una causa
  della catena è un evento escluso, e le altre cause non possono renderla falsa. Una
  polizza senza una clausola di questo tipo, secondo la dottrina della causa prossima
  efficiente di alcune giurisdizioni, richiede il contrario: un accertamento giudicato
  (§17.1.5) su quale causa sia stata quella efficiente.
- **LE per LPS.** Solo per modelli senza tempo. Una catena di fluenti o di eventi è una
  questione di ordine degli eventi, a cui rispondono le leggi causali di LPS
  (`chain_in_time`).

Vedere `examples/moreExamples/language/wordings/chains.le`.

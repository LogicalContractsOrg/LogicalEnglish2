# Logical English in other languages

*Kind: guide · Audience: users who write rules in Portuguese, Spanish, French, Italian or German · Status: current (checked 2026-12-08)*

You can write Logical English in six natural languages, each with its own version
of Logical English:

| Language | Name of its Logical English | First sentence of a program | How complete |
|---|---|---|---|
| English | Logical English | `the target language is: prolog.` | complete |
| Portuguese | Português Lógico | `a linguagem alvo é: prolog.` | pilot |
| Spanish | Español Lógico | `el lenguaje objetivo es: prolog.` | draft |
| French | Français Logique | `la langue cible est: prolog.` | pilot |
| Italian | Italiano Logico | `il linguaggio obiettivo è: prolog.` | draft |
| German | Logisches Deutsch | `die Zielsprache ist: prolog.` | draft |

A program means the same in every language; only the words change. The words that
change are the keywords (*if*, *and*, *it is not the case that* …), the section
headings and the built-in sentences, such as *is greater than*. The program's author
writes all the other words.

The last column follows the status that the language table (`i18n/languages.csv`)
records for each language (English is `core` there):

- *Complete*: the whole system works in the language.
- *Pilot*: the test suite runs many programs of the language's own. For Portuguese
  these are example programs and regulatory twins, and the assistants have their own
  Portuguese instructions. For French they are the Catala programs translated into
  Français Logique and a regulatory example.
- *Draft*: a machine translated the keywords first, and people are still checking
  them. The language has a few example programs.

Each of the other five languages has a short tutorial and a language reference of its own (see
[Tutorials and references in each language](#tutorials-and-references-in-each-language)).
The LE Assistant reads the reference in the program's language. Except for
Portuguese, its other instructions are in English.

## Choosing the language of a program

The first sentence of a program says which language it is written in. The editor
reads that sentence, then reads the rest of the program in that language and colours
the keywords of that language. A program without this first sentence is read as
English.

Below is the start of the classic example about British citizenship, in Español
Lógico. A *template* is the pattern of a sentence, with a slot for each thing that
changes, for example *\*una persona\**:

```
el lenguaje objetivo es: prolog.

las plantillas son:
*una persona* adquiere ciudadanía británica en *una fecha*.
*una persona* nació en *un lugar* en *una fecha*,
*una persona* es la madre de *una persona*,
*una persona* es ciudadana británica en *una fecha*.

la base de conocimiento ciudadania incluye:

una persona adquiere ciudadanía británica en una fecha
si la persona nació en el Reino Unido en la fecha
	y una otra persona es la madre de la persona
	y la otra persona es ciudadana británica en la fecha.
```

In English, the same rule is *a person acquires British citizenship on a date if
the person is born in the UK on the date and …*. A *scenario* is a named set of facts
that describes one case, and a *query* is a question to the program. The words for
"scenario" and "query" change with the language, as all keywords do:

| English | Português | Español | Français | Italiano | Deutsch |
|---|---|---|---|---|---|
| the templates are | os modelos são | las plantillas son | les modèles sont | i modelli sono | die Vorlagen sind |
| the knowledge base … includes | a base de conhecimento … inclui | la base de conocimiento … incluye | la base de connaissances … comprend | la base di conoscenza … include | die Wissensbasis … enthält |
| if | se | si | si | se | wenn, falls |
| and | e | y | et | e | und |
| or | ou | o | ou | o | oder |
| it is not the case that | não é o caso que | no es el caso que | il est faux que | non è il caso che | es ist nicht der Fall, dass |
| scenario … is | cenário … é | escenario … es | scénario … est | scenario … è | Szenario … ist |
| query … is | consulta … é | consulta … es | requête … est | interrogazione … è | Abfrage … ist |
| expects | espera | espera | attend | attende | erwartet |

The [language reference](../reference/language.md) describes each construct in
English; the next section lists the reference and the tutorial in each of the other
languages.

## Tutorials and references in each language

Each tutorial teaches a newcomer to write and run a first program, in that language.
Each reference describes every construct, with the keywords of that language.

| Language | Tutorial | Reference |
|---|---|---|
| Português Lógico | [Introdução ao Português Lógico](../tutorials/intro-pt.md) | [Referência do Português Lógico](../reference/language.pt.md) |
| Español Lógico | [Introducción al Español Lógico](../tutorials/intro-es.md) | [Referencia del Español Lógico](../reference/language.es.md) |
| Français Logique | [Introduction au Français Logique](../tutorials/intro-fr.md) | [Référence du Français Logique](../reference/language.fr.md) |
| Italiano Logico | [Introduzione all'Italiano Logico](../tutorials/intro-it.md) | [Riferimento dell'Italiano Logico](../reference/language.it.md) |
| Logisches Deutsch | [Einführung in Logisches Deutsch](../tutorials/intro-de.md) | [Referenz zu Logisches Deutsch](../reference/language.de.md) |

## German: the sentences of Logisches Deutsch

German changes the order and the endings of words more than the other five
languages. Logisches Deutsch reads many sentences as German writes them, but not all
of German. This section lists what it reads and what it does not.

Below is the rule about British nationality in Logisches Deutsch:

```
Die Zielsprache ist: prolog.

Die Vorlagen sind:
*eine Person* erwirbt zu *einem Zeitpunkt* die britische Staatsangehörigkeit,
*eine Person* wurde am *Datum* in *einem Ort* geboren,
*ein Zeitpunkt* liegt nach dem Inkrafttreten der maßgeblichen Regelung,
*eine Person* ist die Mutter *einer Person*,
*eine Person* besitzt zu *einem Zeitpunkt* die britische Staatsangehörigkeit,
*eine Person* besitzt ab *einem Zeitpunkt* die britische Staatsangehörigkeit.

Die Wissensbasis Staatsangehoerigkeit enthält:

Eine Person erwirbt zu einem Zeitpunkt die britische Staatsangehörigkeit,
wenn die Person an diesem Zeitpunkt im Vereinigten Königreich geboren wurde
    und der Zeitpunkt nach dem Inkrafttreten der maßgeblichen Regelung liegt
    und eine andere Person die Mutter der Person ist
    und diese andere Person zu diesem Zeitpunkt die britische Staatsangehörigkeit besitzt.

Eine Person besitzt zu einem Zeitpunkt die britische Staatsangehörigkeit,
wenn die Person ab einem anderen Zeitpunkt die britische Staatsangehörigkeit besitzt
    und der andere Zeitpunkt nicht nach dem Zeitpunkt liegt.

Szenario alice ist:
    John wurde am 09.10.2021 im Vereinigten Königreich geboren.
    Der 09.10.2021 liegt nach dem Inkrafttreten der maßgeblichen Regelung.
    Alice ist die Mutter von John.
    Alice besitzt ab dem 09.10.2021 die britische Staatsangehörigkeit.
```

Legal German says `zu einem Zeitpunkt` (at a point in time) where
English says *on a date*, `ab einem Zeitpunkt` (from a point in time) for the
start of a status, and `am *Datum*` (on the day) for an event such as a birth. The
second rule connects `ab` and `zu`: a person who has the nationality from a point
in time has it at every later point in time.

### What Logisches Deutsch reads

- **A template is a main clause.** Write each template with its verb in the
  second position, as in a statement: `*eine Person* wurde am *Datum* in
  *einem Ort* geboren`. A fact in a scenario has the same order.
- **A template uses the German present tense.** German has no progressive form:
  English *is smoking* and *smokes* are both `raucht`. Write the template
  `*ein Wesen* raucht`. Do not write `ist` with an adjective when you mean a
  verb: `ist rauchig` means *is smoky*.
- **Each condition of a rule starts on a new line**, as in every language of
  Logical English. Write `wenn`, `und` or `oder` at the start of the line.
- **After `wenn`, `falls` and `dass`, the verb is at the end**: `wenn die Person
  an diesem Zeitpunkt im Vereinigten Königreich geboren wurde`. Logisches Deutsch finds
  the template of such a clause. A verb in two parts is one word there, and
  Logisches Deutsch finds its template too: `wenn die Erklärung dem Empfänger
  zugeht` for the template `*eine Erklärung* geht *einem Empfänger* zu`.
- **After a word that takes the first position, the verb comes before the
  subject.** This order occurs in Logical English for LPS, after `dann` and
  `anfangs`: `dann wird das Feuer bekämpft`, `anfangs gibt es ein Feuer`.
- **A comma between clauses is permitted**: before `wenn`, `falls`, `dass`,
  `und`, `oder`, `dann`, `es sei denn`, `sofern nicht`, `in denen`, and after
  `es sei denn`.
- **The first word of a sentence can have a capital letter**: `Die Vorlagen
  sind:`, `Eine Person erwirbt …`, `Wenn …`. Write the nouns of the keywords with
  a capital letter, as the table above shows them.
- **Negation with `nicht`.** A clause with `nicht` (or `nicht mehr`) is the
  negation of the same clause without the word, when the clause without the word
  is a sentence of one of your templates: `und die Person nicht das siebente
  Lebensjahr vollendet hat`. You can also write `es ist nicht der Fall, dass …`.
  In a clause after `wenn`, the order of these words is `es nicht der Fall ist,
  dass …`.
- **Exceptions**: `es sei denn, …` (with a main clause, or with `dass` and the
  verb at the end), `sofern nicht …`, `soweit nicht …`, `wenn nicht …` and
  `außer wenn …`.
- **The article and the ending of an adjective change with the case.** `eine
  andere Person`, `die andere Person` and `der anderen Person` are the same
  variable, and so are `ein erster Zeitpunkt`, `der erste Zeitpunkt` and `dem
  ersten Zeitpunkt`. `dieser`, `diese`, `diesem` and the other forms of
  *this* are definite articles too: `diese andere Person` is `die andere
  Person`. The adjectives with this property are the
  ordinal numbers (`erste`, `zweite`, …) and `andere`, `weitere`, `neue`,
  `vorherige`, `nächste`, `aktuelle`, `letzte`, `gleiche`, `ursprüngliche`,
  `einzige` and `gegebene`.
- **A noun can have another ending in another case.** `der Kunde` and `dem
  Kunden` are the same variable, and so are `ein Betrag` and `des Betrags`. The endings that Logisches Deutsch accepts are `-n`, `-en`, `-s`,
  `-es`, `-e`, `-ses` and `-ns`.
- **The genitive.** Write a template with a genitive: `*eine Person* ist die
  Mutter *einer Person*`. A rule then says `die Mutter der Person`. Before a
  name, write `von`: `Alice ist die Mutter von John`. `der Kontostand des
  Zahlers` and `der Kontostand von Bob` fill the same template.
- **Short forms.** `am`, `im`, `zum`, `zur`, `vom`, `beim`, `ins` and `ans` are
  the same as `an dem`, `in dem`, `zu dem`, `zu der`, `von dem`, `bei dem`, `in
  das` and `an das`. Before a date or a number, the short form is only the
  preposition: `am 2021-10-09` gives the date to the template `an *einem Datum*`.
  The same is true before the place of a template: `am *Datum*` is the template
  `an *einem Datum*`. An answer shows the short form again.
- **An article before a date** is not part of the date: `Der 09.10.2021 liegt nach
  …` and `ab dem 09.10.2021` give the date to the template.
- **Thresholds.** `ist mindestens`, `ist höchstens`, `beträgt mindestens`,
  `beträgt höchstens`, `übersteigt` and `unterschreitet` compare two numbers.
- **Names.** A name is one word or more, with or without a capital letter:
  `Bob`, `Frau Adler`. A variable that you name with a letter has capital
  letters only: `eine Person X`, `ein Betrag B`, `ein Zeitpunkt T1`.

### What Logisches Deutsch does not read

When Logisches Deutsch does not read a sentence, the editor shows an error or a
warning in most cases. Always give your scenarios expected answers, so that a
sentence that is read incorrectly shows up as a failed test.

- **`kein` is not a negation.** `kein Vermieter hat die Untervermietung
  untersagt` is not read as a negation, and the editor shows a warning. Write
  `es ist nicht der Fall, dass ein Vermieter …`.
- **An adjective used as a noun changes its ending with the article**: `ein
  Beamter`, `der Beamte`; `ein Dritter`, `der Dritte`. Logisches Deutsch does
  not read the two forms as one variable, and the editor shows a warning. Name
  the variable with a letter: `Ein Beamter B ist vereidigt, wenn B einen Eid
  leistet.`
- **The name of a thing must have the same form each time.** `das Vereinigte
  Königreich` and `dem Vereinigten Königreich` are two different names. The
  example above always writes `im Vereinigten Königreich`.
- **Two values need a word between them.** The template `*ein Verkäufer*
  verkauft *einem Käufer* *eine Sache*` is not possible. Write `*ein
  Verkäufer* verkauft *eine Sache* an *einen Käufer*`.
- **`sofern` and `soweit` are not conditions.** Write `wenn` or `falls`. (`sofern
  nicht` and `soweit nicht` are exceptions, and they are read.)
- **A sentence has the order of its template, with only the verb moved.** A
  sentence that starts with another part (`durch die Geburt erwirbt ein
  Kind …`) does not match the template `*ein Kind* erwirbt durch die Geburt …`.
- **A list of conditions with commas is not read.** In `wenn die Person … geboren
  wurde,` followed by `der Zeitpunkt … liegt und …`, the condition with the comma
  is never true, and the editor shows the warning `unread_condition`. Start each
  condition with `und` or `oder`.
- **The order of the template is the order of the condition.** `wenn die Mutter
  der Person eine andere Person ist` does not match the template `*eine Person*
  ist die Mutter *einer Person*`: write `wenn eine andere Person die Mutter der
  Person ist`. The editor does not show a warning, but the tests fail.
- **A variable has no words after it.** In `zum Zeitpunkt der Geburt`, the words
  `der Geburt` make a new name, and the editor shows the warning
  `variable_with_more_words`. Write `zu diesem Zeitpunkt`.
- **Relative clauses, pronouns and plurals are not read**: `eine Person, die …`,
  `wenn sie volljährig ist`, `Anna und Bert sind Menschen`. Write one sentence
  for each fact, and repeat the noun.
- **A point ends the sentence.** Write `das achtzehnte Lebensjahr`, not `das 18.
  Lebensjahr`.

## Numbers and dates in German

- Write a number as German writes it: `1.250.000`, `10.000,50`, `1,5`. A number
  with a point as the decimal sign (`1.5`), with a space (`1 000`) or with a
  currency sign (`1.250,50 €`) is not a number for Logisches Deutsch: it is read
  as a name, and the editor shows a warning. Put the unit in the template: `…
  beträgt *einen Betrag* Euro`.
- Write a date as `2026-03-02` or as `02.03.2026`. A date with the name of the
  month (`2. März 2026`) is not read, and the editor shows a warning. An answer
  shows a date with the year first.

The three example programs of Logisches Deutsch are in the folder
`examples/de/`: `staatsangehoerigkeit`, `gluecklicher_drache` and `verguetung`.

## Numbers and dates

In Portuguese, Spanish, French, Italian and German, a comma between two digits is
the decimal comma, so `o custo é 1,5` means one and a half. A point divides the
thousands, in groups of exactly three digits: `1.234.567`. In a list, write a
space after each comma between the items, as in `[1, 5]`, so that the editor does
not read the comma as a decimal comma. Dates have the same form in each language, with
the year first: `2026-07-15`.

## Where to find the programs of each language

The editor's landing page has a line *Other languages*, with one link for each
language. Each link opens a landing page in that language, which shows only that
language's example programs. The address `/multilingual` lists the languages and
leads to the same pages.

Click an example to open it in the editor, as on the English landing page.

## The language of the menus

The language of the editor's menus, buttons and messages is separate from the
language of the program, and you choose each one yourself. A reader whose browser
uses English can edit a program in Español Lógico with the menus in English, and a
reader in Lisbon can edit an English program with the menus in Portuguese.

The first time the editor opens in a browser, it uses the browser's preferred
language, or English if Logical English does not have that language.

To change the language of the menus:

1. Open the **Misc** menu.
2. Put the mouse pointer on **Language**.
3. In the list that opens next to **Language**, select a language.

The editor loads the page again in the language that you selected, and the browser
keeps your choice for the next visit. Opening a program in another language does not
change the language of the menus, and neither do the landing pages of the other
languages.

The language of the menus also controls three other things:

- The login page and the executive view show their words in that language. The
  executive view is the page that runs a program without showing its text (see
  [the executive view](executive-view.md)).
- **File ▸ New** starts a new program with that language's first sentence, so a
  reader with Portuguese menus starts a program in Português Lógico.
- When the open program is empty, the LE Assistant answers in that language.

## The assistants

The assistants use the language of the program, not the language of the menus.
The LE Assistant, the editor's chat panel, writes in the program's language. So does
the command of the Scenario Editor and the Query Editor that turns ordinary sentences
into facts or into a query: **Write it in English…** in the English menus,
**Escreva em Português…** in the Portuguese menus. The guide
[the assistants](assistants.md) describes both.

## Improving a language

The words of each language are in a set of tables, with one column for each
language, in the `i18n` folder of Logical English 2's source code. The file
`i18n/README.md` explains how to correct a translation or add a language. A
correction to a keyword changes the text that the editor accepts, so after each
change the test programs of every language must run again.

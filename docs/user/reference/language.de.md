# Referenz zu Logisches Deutsch

*Art: Referenz · Zielgruppe: Anwenderinnen und Anwender, Entwickler, die Assistenten (von den LLM-Funktionen vollständig gelesen) · Stand: aktuell (geprüft am 2026-12-20)*

Dieses Dokument beschreibt die Sprachmittel von Logical English (LE) in seiner
deutschen Fassung, **Logisches Deutsch**. Ein Sprachmittel ist eine Satzform oder ein
Abschnitt der Sprache. Beschrieben ist, was `le_grammar.pl`, der Teil der Software, der
ein LE-Dokument liest, auf Deutsch annimmt: mit den Schlüsselwörtern aus
`i18n/keywords.csv` und den eingebauten Satzformen (Systemvorlagen) aus
`i18n/system_templates.csv`. Ein Programm nennt seine Sprache im **ersten Satz**:
`Die Zielsprache ist: prolog.`

Logisches Deutsch hat den Status *Entwurf* (`draft` in `i18n/languages.csv`): Die
Schlüsselwörter wurden zuerst maschinell übersetzt und werden seither von Menschen
geprüft, und es gibt erst wenige Beispielprogramme. Die Sprache deckt den ganzen Umfang
von Logical English ab; einige Sprachmittel funktionieren auf Deutsch noch nicht. Jeder
betroffene Abschnitt sagt das an seiner Stelle. Die Fälle sind die in englischer
Sprache geschriebenen Ressourcen, also die Bibliotheken, die Ontologien und das
Präjudizienmuster (§14, §14.2, §14.6, §17.8) und das Zeichen `#` als Kommentar (§10).

Die Abschnitte tragen dieselben Nummern wie in der englischen Referenz,
[language.md](language.md), damit ein Verweis mit „§“ in einer Meldung der Prüfung für
beide gilt. Was das Deutsche über das Englische hinaus verlangt, steht in **§18,
Deutsche Wortstellung**: das Verb am Ende eines Nebensatzes, trennbare Verben, `nicht`
als Verneinung, gebeugte Adjektive und Nomen, der Genitiv, Kurzformen wie `am`, Zahlen
und Daten in deutscher Schreibweise, und die Grenzen dessen, was Logisches Deutsch
liest. Alle Programmbeispiele in Logischem Deutsch wurden vom System geprüft; wo ein
Abschnitt auf ein englisches Beispiel verweist, sagt er es. Das zugehörige Tutorial ist
die [Einführung in Logisches Deutsch](../tutorials/intro-de.md).

Die Begriffe werden so verwendet: Eine **Vorlage** (*template*) ist ein Satzmuster; eine
**Leerstelle** (*place*) ist ein Platz für einen Wert in der Vorlage; ein **Szenario**
(*scenario*) beschreibt einen Fall; eine **Abfrage** (*query*) ist eine Frage an das
Programm; eine **Unbekannte** (*unknown*) ist ein Satz, von dem eine Antwort abhängt;
die **Prüfung** ist die Kontrolle, die der Editor bei jedem Laden des Programms
ausführt (in der Software `le_verifier.pl`). Die übrigen Begriffe sind im
[Glossar](glossary.md) erklärt.

## Inhalt
- [Referenz zu Logisches Deutsch](#referenz-zu-logisches-deutsch)
  - [Inhalt](#inhalt)
  - [1. Abschnitte eines Dokuments](#1-abschnitte-eines-dokuments)
  - [2. Vorlagen](#2-vorlagen)
    - [2.1 Zusätze zu Vorlagen (nach `;`)](#21-zusätze-zu-vorlagen-nach-)
      - [2.1.1 `; Gegenteil: <Vorlage>`](#211--gegenteil-vorlage)
      - [2.1.2 `; Synonym <Vorlage>`](#212--synonym-vorlage)
      - [2.1.3 `; präpositional`](#213--präpositional)
      - [2.1.4 `; annehmbar`](#214--annehmbar)
      - [2.1.5 `; undefiniert`](#215--undefiniert)
      - [2.1.6 `; beurteilt`](#216--beurteilt)
      - [2.1.7 `; gemerkt`](#217--gemerkt)
      - [2.1.8 `; ein Wert`](#218--ein-wert)
      - [2.1.9 `; über den Dienst <Name>`](#219--über-den-dienst-name)
      - [2.1.10 `; Bild "<Adresse>"`](#2110--bild-adresse)
      - [2.1.11 `; <Wert> als Standardwert`](#2111--wert-als-standardwert)
      - [2.1.12 `; bekannt als <Name>`](#2112--bekannt-als-name)
    - [2.2 Präpositionale Vorlagen](#22-präpositionale-vorlagen)
    - [2.3 Benannte Konstanten: `die Konstanten sind:`](#23-benannte-konstanten-die-konstanten-sind)
    - [2.4 Funktionen: `die Funktionen sind:`](#24-funktionen-die-funktionen-sind)
    - [2.5 Gemerkte Vorlagen: `; gemerkt`](#25-gemerkte-vorlagen--gemerkt)
  - [3. Regeln und Fakten](#3-regeln-und-fakten)
    - [3.1 Abschnitte von Regeln](#31-abschnitte-von-regeln)
    - [3.2 Rümpfe von Abfragen](#32-rümpfe-von-abfragen)
    - [3.3 Integritätsbedingungen: `es darf nicht sein, dass …`](#33-integritätsbedingungen-es-darf-nicht-sein-dass-)
  - [4. Logische Operatoren](#4-logische-operatoren)
  - [5. Aggregate](#5-aggregate)
  - [6. Variablen und Konstanten](#6-variablen-und-konstanten)
    - [6.0 Bestimmte Beschreibungen: Rückverweis oder globale Konstante](#60-bestimmte-beschreibungen-rückverweis-oder-globale-konstante)
    - [6.1 Namen und Typen von Variablen](#61-namen-und-typen-von-variablen)
    - [6.2 Typprüfung](#62-typprüfung)
    - [6.3 Eine Variable in einem Fakt: „jede“, nicht „eine“](#63-eine-variable-in-einem-fakt-jede-nicht-eine)
  - [7. Arithmetik und Vergleiche](#7-arithmetik-und-vergleiche)
    - [7.1 Daten und Datumsvergleiche](#71-daten-und-datumsvergleiche)
  - [8. Taxonomie (Ontologie)](#8-taxonomie-ontologie)
  - [9. Ignorierbare Wörter](#9-ignorierbare-wörter)
  - [10. Kommentare](#10-kommentare)
  - [11. Meta-Vorlagen](#11-meta-vorlagen)
  - [12. Tests und Erwartungen](#12-tests-und-erwartungen)
  - [13. Systemprädikate](#13-systemprädikate)
  - [14. Eingebundene Ressourcen](#14-eingebundene-ressourcen)
    - [14.1 Prolog-Ressourcen (`.pl`)](#141-prolog-ressourcen-pl)
    - [14.2 Mitgelieferte Bibliotheken (`lib/`)](#142-mitgelieferte-bibliotheken-lib)
    - [14.3 Szenarien aus anderen Dateien (`enthält diese Szenarien:`)](#143-szenarien-aus-anderen-dateien-enthält-diese-szenarien)
    - [14.4 Drei Arten, den Text einer anderen Datei zu nutzen](#144-drei-arten-den-text-einer-anderen-datei-zu-nutzen)
    - [14.5 Der Faktenhintergrund: `der Faktenhintergrund enthält diese Ressourcen:`](#145-der-faktenhintergrund-der-faktenhintergrund-enthält-diese-ressourcen)
    - [14.6 Veröffentlichte Ontologien (`examples/ontologies/`)](#146-veröffentlichte-ontologien-examplesontologies)
  - [15. LE-Erweiterungen](#15-le-erweiterungen)
    - [15.1 Regeln mit `nur wenn` (notwendige Bedingungen)](#151-regeln-mit-nur-wenn-notwendige-bedingungen)
    - [15.5 Regelbezeichnungen und Herkunft](#155-regelbezeichnungen-und-herkunft)
    - [15.6 Eingebettete Prolog-Ziele](#156-eingebettete-prolog-ziele)
  - [16. LE menschlich schreiben](#16-le-menschlich-schreiben)
  - [17. Konstrukte für regulatorische Entscheidungen](#17-konstrukte-für-regulatorische-entscheidungen)
    - [17.1 Herkunftsangaben und beurteilte Vorlagen](#171-herkunftsangaben-und-beurteilte-vorlagen)
      - [17.1.1 Angaben nach einem Fakt: `gemäß`, `wie angegeben in`, `weil`, `vergleiche`](#1711-angaben-nach-einem-fakt-gemäß-wie-angegeben-in-weil-vergleiche)
      - [17.1.2 Das Standarddokument eines Szenarios: `Szenario <Name> ist, wie angegeben in <Dokument>:`](#1712-das-standarddokument-eines-szenarios-szenario-name-ist-wie-angegeben-in-dokument)
      - [17.1.3 Pflicht zur Quellenangabe: `die Fakten des Szenarios erfordern eine Quellenangabe.`](#1713-pflicht-zur-quellenangabe-die-fakten-des-szenarios-erfordern-eine-quellenangabe)
      - [17.1.4 Wo ein Dokument liegt: `ist veröffentlicht unter` und `der Text von … ist unter`](#1714-wo-ein-dokument-liegt-ist-veröffentlicht-unter-und-der-text-von--ist-unter)
      - [17.1.5 Beurteilte Vorlagen: `<Vorlage>; beurteilt.`](#1715-beurteilte-vorlagen-vorlage-beurteilt)
      - [17.1.6 Die Werte, auf die die Regeln eine Leerstelle prüfen](#1716-die-werte-auf-die-die-regeln-eine-leerstelle-prüfen)
    - [17.2 Kaskaden mit `andernfalls`](#172-kaskaden-mit-andernfalls)
    - [17.3 Entscheidungstabellen](#173-entscheidungstabellen)
    - [17.4 Das Entscheidungsgerüst: Anwendbarkeit, Frage, Rechtsfolge](#174-das-entscheidungsgerüst-anwendbarkeit-frage-rechtsfolge)
    - [17.5 Beweis aus einer Quelle: `gemäß` in einer Regel](#175-beweis-aus-einer-quelle-gemäß-in-einer-regel)
    - [17.6 Dienste und semantische Prädikate über Text](#176-dienste-und-semantische-prädikate-über-text)
    - [17.7 Umkehrabfragen: welche kleinste Änderung das Ergebnis umkehrt](#177-umkehrabfragen-welche-kleinste-änderung-das-ergebnis-umkehrt)
    - [17.8 Faktoren und Präjudizien: ein Muster, keine Syntax](#178-faktoren-und-präjudizien-ein-muster-keine-syntax)
    - [17.9 Fakten aus einem Dokument](#179-fakten-aus-einem-dokument)
    - [17.10 Ansichten: wie ein Bildschirm ein Programm zeigt](#1710-ansichten-wie-ein-bildschirm-ein-programm-zeigt)
    - [17.11 Fallsuchen: alle Fälle, und Eigenschaften](#1711-fallsuchen-alle-fälle-und-eigenschaften)
  - [18. Deutsche Wortstellung](#18-deutsche-wortstellung)
    - [18.1 Die Vorlage ist ein Hauptsatz](#181-die-vorlage-ist-ein-hauptsatz)
    - [18.2 Das Verb am Ende: nach `wenn`, `falls`, `dass` und `ob`](#182-das-verb-am-ende-nach-wenn-falls-dass-und-ob)
    - [18.3 Trennbare Verben](#183-trennbare-verben)
    - [18.4 Das Verb vorn: nach `dann` und `anfangs` (LE für LPS)](#184-das-verb-vorn-nach-dann-und-anfangs-le-für-lps)
    - [18.5 Verneinung mit `nicht`](#185-verneinung-mit-nicht)
    - [18.6 Ausnahmen: `es sei denn,` und verwandte Formen](#186-ausnahmen-es-sei-denn-und-verwandte-formen)
    - [18.7 Kommas zwischen Sätzen](#187-kommas-zwischen-sätzen)
    - [18.8 Großschreibung, Namen und Kürzel](#188-großschreibung-namen-und-kürzel)
    - [18.9 Gebeugte Qualifizierer](#189-gebeugte-qualifizierer)
    - [18.10 Endungen der Nomen](#1810-endungen-der-nomen)
    - [18.11 Der Genitiv: `von` und `des`](#1811-der-genitiv-von-und-des)
    - [18.12 Kurzformen: `am`, `im`, `zum` …](#1812-kurzformen-am-im-zum-)
    - [18.13 Zahlen und Daten](#1813-zahlen-und-daten)
    - [18.14 Wie Antworten und Erklärungen geschrieben sind](#1814-wie-antworten-und-erklärungen-geschrieben-sind)
    - [18.15 Was Logisches Deutsch nicht liest](#1815-was-logisches-deutsch-nicht-liest)
  - [19. Konstrukte aus den Wortlauten von Versicherungsbedingungen und Gesetzen](#19-konstrukte-aus-den-wortlauten-von-versicherungsbedingungen-und-gesetzen)
    - [19.1 Wertelisten: `einem der folgenden:`](#191-wertelisten-einem-der-folgenden)
    - [19.2 Bedingungen eines Abschnitts: `Abschnitt … gilt wenn:`](#192-bedingungen-eines-abschnitts-abschnitt--gilt-wenn)
    - [19.3 Rückausnahmen: `Regel … gilt nicht, wenn …`](#193-rückausnahmen-regel--gilt-nicht-wenn-)
    - [19.4 Betragswendungen: `bis zu`, `abzüglich`, `der niedrigere der beiden`](#194-betragswendungen-bis-zu-abzüglich-der-niedrigere-der-beiden)
    - [19.5 Kausalketten: `; Kette von:`](#195-kausalketten--kette-von)

## 1. Abschnitte eines Dokuments
Ein Programm besteht aus Abschnitten. Die Überschrift eines Abschnitts sagt, wie das
System die folgenden Sätze liest, und endet mit einem Doppelpunkt `:`. Das erste Wort
einer Zeile darf großgeschrieben sein (`Die Vorlagen sind:`), siehe §18.8.

- **Eingebundene Ressourcen:** `die Wissensbasis <Name> enthält diese Ressourcen:` oder
  `der Vertrag <Name> enthält diese Ressourcen:` (statt `enthält` auch `umfasst`). Der
  Abschnitt holt andere LE-Dateien oder Dokumente unter einer Webadresse (URL) in das
  Programm (§14). Er steht vor der Überschrift der Wissensbasis.
- **Faktenhintergrund:** `der Faktenhintergrund enthält diese Ressourcen:`. Der
  Abschnitt nennt die Programme, die das System nur zum Lesen von Fakten aus einem Text
  verwendet (§14.5). Er steht vor dem Abschnitt der Vorlagen.
- **Eingebundene Szenarien:** `die Wissensbasis <Name> enthält diese Szenarien:`. Der
  Abschnitt holt die Szenarien und Abfragen anderer LE-Dateien mit ihren Regeln (§14.3).
  Er steht vor der Überschrift der Wissensbasis.
- **Wissensbasis:** `die Wissensbasis <Name> enthält:` (auch `umfasst:`) oder
  `der Vertrag <Name> bestimmt, dass:` (auch `legt fest, dass:`).
- **Szenario:** `Szenario <Name> ist:` (auch `Sachverhalt <Name> ist:`). Der Abschnitt
  nennt die Fakten eines Falls, meist eines Falls, der das Programm testet.
  - Ein Szenario kann Erwartungen enthalten:
    `<Abfragename> erwartet die Antworten [<Liste von Texten>] und Unbekannte [<Liste von Texten>].`
    `die Antworten` darf fehlen. Mit `und beliebige Unbekannte` prüft der Test nur die
    Antworten (§12).
- **Abfrage:** `Abfrage <Name> ist:` (auch `Fallfrage <Name> ist:`). Der Abschnitt sagt,
  was das Programm beweisen soll. Sein Rumpf ist eine **vollständige Bedingung wie der
  Rumpf einer Regel**, also nicht unbedingt ein einzelner Satz: Er kann Bedingungen mit
  `und`, `oder`, der Verneinung (`es ist nicht der Fall, dass …`) und
  `für alle Fälle, in denen …` verbinden (§3.2).
- **Ontologie:** `die Ontologie ist:`. Der Abschnitt sagt, welche Arten von Dingen
  Unterarten anderer sind (§8).
- **Vorlagen:** `die Vorlagen sind:` (auch `die Satzmuster sind:` oder
  `die Prädikate sind:`). Der Abschnitt gibt die Satzmuster des Programms an (§2).
- **Konstanten:** `die Konstanten sind:`. Benannte Werte, einer pro Zeile:
  `der Freibetrag ist 12.570.` (§2.3).
- **Funktionen:** `die Funktionen sind:`. Vorlagen der Form `… ist *ein Wert*`, deren
  Wert ohne die letzte Leerstelle geschrieben werden kann (§2.4).
- **Basen (LPS-Ziel):** LPS (Logic Production System) ist das Schwestersystem für
  Regeln über Zeit und Veränderung. `die Wissensbasis <Name> erweitert <Basis>, <Basis>.`
  übernimmt die Vorlagen, Gesetze und Integritätsbedingungen der Basen, aber nicht deren
  Instanz (`le_lps_surface.md` §1.1).
- **Dynamik:** `die Fluenten sind:` (auch `die Zustände sind:`), `die Ereignisse sind:`
  und `die Aktionen sind:` (auch `die Handlungen sind:`). Diese Abschnitte dienen dem
  Schließen über die Zeit, im LPS-Ziel. Logical English für LPS beschreibt sie
  (`le-for-lps.md` in LPS2); die deutsche Wortstellung nach `dann` und `anfangs` steht in
  §18.4.
- **Meta:** `Die Zielsprache ist: prolog.` Diese Zeile ist der erste Satz des Programms.
  Sie legt die Sprache fest (Logisches Deutsch) und das Ziel, für das das System das
  Programm übersetzt (`prolog`, `lps` oder `scasp`).

Die Wörter `Szenario`, `Sachverhalt`, `Abfrage`, `Fallfrage`, `Regel` und `Abschnitt`
dürfen auch kleingeschrieben werden.

## 2. Vorlagen
Eine **Vorlage** ist ein Satzmuster: Sie sagt, wie eine Art von Satz geschrieben wird.
In der Logik erklärt eine Vorlage ein **Prädikat**, also eine benannte Beziehung, die das
Prolog-Programm verwendet, das das System aus dem Logischen Deutsch erzeugt.

**Form.** Eine Vorlage ist eine Folge von Wörtern und **Leerstellen**. Eine Leerstelle
ist eine Wortgruppe zwischen Sternchen, etwa `*eine Person*`. Jede Leerstelle steht für
ein Ding.
- **„Leerstelle“, „Argument“, „Parameter“.** Dieses Dokument sagt *Leerstelle*. In der
  Logik und in Prolog heißt dasselbe **Argument** des Prädikats; andere Dokumente sagen
  auch *Parameter*, *Stelle* oder *Argumentstelle* (so die Meldungen der Prüfung). Die
  Wörter bedeuten hier dasselbe.
- **Die Reihenfolge der Leerstellen.** Die Leerstellen einer Vorlage sind von links
  nach rechts nummeriert. Die erste Leerstelle ist das erste Argument des Prädikats, und
  so weiter. Die Anzahl der Leerstellen ist die Stelligkeit des Prädikats:
  `*eine Person* ist die Mutter *einer Person*` hat zwei Leerstellen.
- **Der Typ einer Leerstelle.** Das **Kernnomen** der Wortgruppe zwischen den Sternchen
  ist der Typ der Leerstelle (`Person`). §6 beschreibt, wie das System Namen und Typen
  trennt.
- **Eine Vorlage ohne Leerstelle** ist ein fester Satz, etwa `der Strom ist an`. In der
  Logik ist sie eine Aussage.
- **Eine Vorlage ist ein Hauptsatz.** Das gebeugte Verb steht an zweiter Stelle, wie in
  einer Aussage: `*eine Person* wurde am *Datum* in *einem Ort* geboren`. In einem
  Nebensatz findet das System die Vorlage trotzdem (§18).
- **Mehrere Vorlagen.** Die Vorlagen eines Abschnitts enden je mit einem Punkt, oder sie
  sind durch Kommas getrennt, und nur die letzte endet mit einem Punkt.

**Ein Satz, der zu einer Vorlage passt.** Ein Satz passt zu einer Vorlage, wenn er
dieselben Wörter hat und in jeder Leerstelle etwas steht. In jeder Leerstelle steht ein
**Wert** (eine Konstante wie `Alice` oder `12570`) oder eine **Variable** (wie
`eine Person` oder `die Person`). Steht in einer Leerstelle ein Wert, sagt dieses
Dokument, der Wert **füllt** die Leerstelle. Findet ein Beweis den Wert einer Variablen,
sagen Logiker, der Beweis **bindet** die Variable.
- **Der Geltungsbereich einer Variablen.** Dieselbe Variable zweimal in einem Satz oder
  in einer Abfrage bezeichnet dasselbe Ding.
  - `welche Person ist die Mutter welcher Person` passt nur, wenn eine Person ihre
    eigene Mutter ist.
  - Für zwei verschiedene Personen schreibt man
    `welche Person ist die Mutter welcher anderen Person`.

### 2.1 Zusätze zu Vorlagen (nach `;`)
Nach einer Vorlage können ein oder mehrere **Zusätze** stehen. Jeder Zusatz beginnt mit
`;` und steht vor dem Punkt der Vorlage:
```le
Die Vorlagen sind:
der Verwendungszweck *einer Ware* ist *ein Zweck*; beurteilt.
*eine Zahlung* erfolgt für *einen Schaden*; Synonym *eine Zahlung* deckt *einen Schaden*.
```
Ein Zusatz ändert, wie das System die Sätze der Vorlage liest oder löst. Die Tabelle
nennt alle Zusätze; jeder hat einen eigenen Unterabschnitt.

| Zusatz | Synonyme | Kurz | Abschnitt |
|---|---|---|---|
| `; Gegenteil: <Vorlage>` | | Eine zweite Vorlage für die gegenteilige Aussage. | [2.1.1](#211--gegenteil-vorlage) |
| `; Synonym <Vorlage>` | | Eine zweite Formulierung derselben Beziehung. | [2.1.2](#212--synonym-vorlage) |
| `; präpositional` | `; zusammengesetzt` | Eine Vorlage mit zwei Leerstellen, die die Bedingung davor fortsetzen kann. | [2.1.3](#213--präpositional) |
| `; annehmbar` | `; unbekannt`, `; angenommen` | Ein Satz, den das Programm nicht beweisen kann, darf angenommen werden. | [2.1.4](#214--annehmbar) |
| `; undefiniert` | `; Szenarioelement` | Die Sätze kommen nur aus Szenarien. | [2.1.5](#215--undefiniert) |
| `; beurteilt` | `; wertungsbedürftig`, `; unbestimmter Rechtsbegriff` | Ein Mensch entscheidet die Sätze; Regeln berechnen sie nicht. | [2.1.6](#216--beurteilt) |
| `; gemerkt` | `; zwischengespeichert` | Die Antworten werden während einer Abfrage aufbewahrt und wiederverwendet. | [2.1.7](#217--gemerkt) |
| `; ein Wert` | `; eindeutig`, `; mit genau einem Wert` | Die letzte Leerstelle hat für jede Wahl der übrigen einen einzigen Wert. | [2.1.8](#218--ein-wert) |
| `; über den Dienst <Name>` | `; über Dienst <Name>` | Ein Dienst liefert die Antworten, wenn die Abfrage läuft. | [2.1.9](#219--über-den-dienst-name) |
| `; Bild "<Adresse>"` | | Ein Bild für den Satz in der Bento-Box. | [2.1.10](#2110--bild-adresse) |
| `; <Wert> als Standardwert` | `; <Wert> standardmäßig` | Nur LPS-Ziel: der Wert der letzten Leerstelle, wenn kein Fakt einen nennt. | [2.1.11](#2111--wert-als-standardwert) |
| `; bekannt als <Name>` | | Nur LPS-Ziel: der Name des Prädikats. | [2.1.12](#2112--bekannt-als-name) |

**Kombinationen.** Eine Vorlage kann mehrere Zusätze in beliebiger Reihenfolge haben,
mit zwei Einschränkungen:
- `; annehmbar`, `; undefiniert` und `; beurteilt` schließen einander aus. Hat eine
  Vorlage mehrere davon, wirkt nur der letzte.
- Eine Vorlage mit `; Synonym` kann keine anderen Zusätze haben (§2.1.2).

Die Schlüsselwörter der Zusätze sind die der Sprache des Programms; `i18n/keywords.csv`
enthält alle Formen. Die englischen Formen (`; judged`) gelten in einem deutschen
Programm nicht.

#### 2.1.1 `; Gegenteil: <Vorlage>`
**Form.** `<Vorlage>; Gegenteil: <zweite Vorlage>`; der Doppelpunkt darf fehlen. Die
zweite Vorlage hat dieselben Leerstellen in derselben Reihenfolge wie die erste.

**Bedeutung.** Die zweite Vorlage ist der Wortlaut der gegenteiligen Aussage. Eine Regel
kann die gegenteilige Form folgern, und eine Erklärung kann sie zeigen. In der Logik ist
die gegenteilige Form ein **eigenes Prädikat**, nicht die Verneinung des ersten: Das
System beweist die eine Form nicht aus der anderen.

**Verwendung als Bedingung.** Als Bedingung fragt die gegenteilige Form nach dem eigenen
Prädikat. Nur eine Regel, die die gegenteilige Form folgert, kann sie beweisen; eine
solche Regel ist meist eine Regel mit `nur wenn` (§15.1). Um zu prüfen, dass die erste
Form nicht wahr ist, schreibt man `es ist nicht der Fall, dass` vor die erste Form, oder
`nicht` in den Satz (§18.5).

**Prüfungen.** Die Prüfung gibt die Warnung `opposite_as_condition`, wenn eine Bedingung
eine gegenteilige Form verwendet, die nichts folgert.

**Beispiel.**
```le
*ein Antragsteller* hat ein weiteres Einkommen; Gegenteil: *ein Antragsteller* ist ohne weiteres Einkommen.
```
Die Bedingung `der Antragsteller ohne weiteres Einkommen ist` ist nur wahr, wenn ein
Fakt sie nennt oder eine Regel sie folgert. Die Bedingung
`der Antragsteller nicht ein weiteres Einkommen hat` ist wahr, wenn das Programm
`der Antragsteller hat ein weiteres Einkommen` nicht beweisen kann.

#### 2.1.2 `; Synonym <Vorlage>`
**Form.** `<Vorlage>; Synonym <zweite Vorlage>`. Eine Vorlage kann mehrere Zusätze
`; Synonym` hintereinander haben.

**Bedeutung.** Die zweite Vorlage ist eine **zweite Art, dasselbe zu sagen**. Beide
Vorlagen erklären **dasselbe Prädikat**. Ein Fakt, der Kopf einer Regel, eine Bedingung
und eine Abfrage können jede der Formen verwenden. Die Leerstellen der beiden Vorlagen
entsprechen einander **nach ihrer Reihenfolge**: die erste der ersten, und so weiter.
Beide Formen müssen ihre Leerstellen daher in derselben Reihenfolge haben.

**Anzeige.** Das System zeigt zunächst die erste Form, also die zuerst geschriebene. Eine
Erklärung zeigt jeden Schritt in der Form der Regel oder des Fakts, der ihn beweist; eine
Abfrage zeigt ihre Antworten in der Form, die sie selbst verwendet.

**Prüfungen.** Eine Vorlage mit Synonym **kann keine anderen Zusätze haben**
(`Gegenteil`, `präpositional`, `annehmbar`, `undefiniert`). Das System meldet eine
solche Vorlage als Fehler `synonym_with_other_additions`.

**Beispiel.**
```le
*eine Zahlung* erfolgt für *einen Schaden*; Synonym *eine Zahlung* deckt *einen Schaden*.
```
Der Fakt `Z1 deckt Schaden7.` ist derselbe Fakt wie `Z1 erfolgt für Schaden7.`; die
Abfrage `welche Zahlung erfolgt für welchen Schaden` antwortet
`Z1 erfolgt für Schaden7`.

#### 2.1.3 `; präpositional`
**Form.** `<Vorlage>; präpositional`; das Synonym ist `; zusammengesetzt`. Die Vorlage
hat genau zwei Leerstellen, und ihr erstes Wort ist eine Leerstelle.

**Bedeutung.** Ein Satz der Vorlage kann die Bedingung davor ohne seine erste Leerstelle
fortsetzen. §2.2 beschreibt das.

#### 2.1.4 `; annehmbar`
**Form.** `<Vorlage>; annehmbar`; die Synonyme sind `; unbekannt` und `; angenommen`.

**Bedeutung.** Kann das Programm einen Satz dieser Vorlage nicht beweisen, darf eine
Antwort von der **Annahme** abhängen, dass der Satz wahr ist. Die Antwort führt den Satz
dann als eine ihrer **Unbekannten**: Eine Unbekannte ist ein Satz, der wahr sein muss,
damit die Antwort wahr ist. In der Logik ist ein solcher Satz **abduzierbar** (englisch *abducible*), und
diese Art des Schließens heißt abduktive Logikprogrammierung.
- Beweisen die Fakten und Regeln den Satz, ist er keine Unbekannte.
- Integritätsbedingungen begrenzen die Annahmen (§3.3).

**Verneinung.** `es ist nicht der Fall, dass` vor einem annehmbaren Satz ist nur als
Annahme wahr, wenn kein Fakt sagt, ob der Satz wahr ist. Die Antwort führt den Satz dann
als falsch unter ihren Unbekannten: Sie gilt unter der Bedingung, dass der Satz falsch
ist. Dasselbe gilt, wenn Regeln den Satz nur mit einer Annahme beweisen:
1. Beweisen die Fakten und Regeln den Satz ohne Annahme, ist die Verneinung falsch.
2. Beweist keine Regel den Satz, auch nicht mit Annahmen, ist die Verneinung wahr.
3. Andernfalls ist die Verneinung unter der Bedingung wahr, dass jeder Weg, den Satz zu
   beweisen, scheitert. Für jeden solchen Weg nimmt die Antwort an, dass eine seiner
   Annahmen falsch ist.
4. Die Verneinung sieht, was ihre Antwort in den Bedingungen davor schon angenommen hat.
   Ein Beweisweg, der das Gegenteil dieser Annahmen braucht, zählt nicht: etwa zwei Werte
   einer Vorlage mit `; ein Wert` (§2.1.8) oder ein Satz, den die Antwort als falsch
   annimmt. Ein Beweisweg, dessen Annahmen die Antwort schon macht, beweist den Satz, und
   die Verneinung ist falsch.

Ein Beispiel: Eine Auffangposition eines Zolltarifs gilt, wenn keine andere Position
gilt. Gilt eine andere Position nur, wenn der Hauptverwendungszweck der Ware der Haushalt
ist, gilt die Auffangposition unter der Bedingung, dass der Hauptverwendungszweck nicht
der Haushalt ist. Eine Abfrage gibt daher eine Antwort für jede mögliche Entscheidung
(§17.1.5).

**Prüfungen.** Die Prüfung gibt die Warnung `negated_unknown` für einen annehmbaren Satz
nach `es ist nicht der Fall, dass`.

**Beispiel.**
```le
Die Vorlagen sind:
*eine Person* zahlt in *einem Land* Steuern.
*eine Person* ist in *einem Land* ansässig; annehmbar.

Die Wissensbasis Test enthält:

Eine Person zahlt in einem Land Steuern,
    wenn die Person in dem Land ansässig ist.
```
Kein Fakt sagt etwas über den Wohnsitz von Bob. Die Abfrage
`Bob zahlt in Frankreich Steuern` antwortet `Bob zahlt in Frankreich Steuern` mit der
Unbekannten `Bob ist in Frankreich ansässig`.

#### 2.1.5 `; undefiniert`
**Form.** `<Vorlage>; undefiniert`; das Synonym ist `; Szenarioelement`.

**Bedeutung.** Die Sätze dieser Vorlage kommen nur aus **Szenarien**: Sie beschreiben
einen Fall. Die Wissensbasis hat für sie weder Fakten noch Regeln. In der Logik ist das
Prädikat eine Eingabe (ein offenes Prädikat) des Programms. Der Beweis läuft wie immer:
Ein Satz, den kein Szenario nennt, ist falsch.

**Prüfungen.** Die Prüfung ändert für die Vorlage zweierlei:
- Sie gibt **keine** Warnung `undefined_predicate`, obwohl die Wissensbasis weder Regel
  noch Fakt für die Vorlage hat.
- Sie gibt die Warnung `defined_scenario_element`, wenn die Wissensbasis einen Fakt der
  Vorlage hat oder eine Regel, die sie folgert.

**Beispiel.** `*eine Person* hat die Prüfung bestanden; undefiniert.`

#### 2.1.6 `; beurteilt`
**Form.** `<Vorlage>; beurteilt`; die Synonyme sind `; wertungsbedürftig` und
`; unbestimmter Rechtsbegriff`.

**Bedeutung.** Ein Mensch **entscheidet** die Sätze dieser Vorlage; Regeln berechnen
sie nicht. Ein Satz einer solchen Vorlage ist eine **Beurteilung**. Juristen sprechen von
einem unbestimmten Rechtsbegriff. In einer Vorlage mit zwei oder mehr Leerstellen
**enthält die letzte Leerstelle die Entscheidung**, und die übrigen sagen, worüber
entschieden wird. In der Logik ist eine beurteilte Vorlage eine annehmbare Vorlage mit
einer Integritätsbedingung: eine Entscheidung für jede Kombination der Werte in den
übrigen Leerstellen.

**Prüfungen.** Eine Regel, die eine beurteilte Vorlage folgert, ist ein Fehler
(`judged_with_rules`). Eine Beurteilung in einem Szenario ohne `gemäß` oder `weil`
führt zur Warnung `judgment_without_provenance`.

§17.1.5 beschreibt den Zusatz vollständig, mit einem Beispiel.

#### 2.1.7 `; gemerkt`
**Form.** `<Vorlage>; gemerkt`; das Synonym ist `; zwischengespeichert`.

**Bedeutung.** Während einer Abfrage berechnet das System die Antworten auf jede
verschiedene Frage nach der Vorlage nur einmal und verwendet sie wieder. In der
Logikprogrammierung heißt das Verfahren Tabling oder Memoisierung. §2.5 beschreibt es
vollständig.

#### 2.1.8 `; ein Wert`
**Form.** `<Vorlage>; ein Wert`; die Synonyme sind `; eindeutig` und
`; mit genau einem Wert`.

**Bedeutung.** Die **letzte Leerstelle der Vorlage hat einen einzigen Wert** für jede
Wahl der Werte in den übrigen Leerstellen. In der Logik ist das eine funktionale
Abhängigkeit. Zwei Teile des Systems lesen den Zusatz:
- **Die Fallsuche** (§17.11) nimmt zwei Fakten einer solchen Vorlage über dieselben
  Dinge als einen Fakt. Ein Fall braucht so nie eine Person mit zwei Einkommen.
- **Eine annehmbare Vorlage** (§2.1.4) mit diesem Zusatz wird nicht mit einem neuen
  Wert angenommen, wenn die Fakten und Regeln für dieselben Dinge schon einen Wert
  beweisen. Eine Antwort nimmt auch nie zwei Werte für dieselben Dinge an. So nimmt
  `das Einkommen *einer Person* ist *ein Betrag*; ein Wert; annehmbar.` ein Einkommen nur
  für eine Person an, deren Einkommen das Programm nicht beweisen kann.

Sonst geben Abfragen mit und ohne den Zusatz dieselben Antworten. Ein Szenario, das zwei
Werte nennt, hat weiterhin beide.

**Beispiel.** `das Einkommen *einer Person* ist *ein Betrag*; ein Wert.` Eine Person
hat ein einziges Einkommen.

Der Übersetzer aus Rune, der Sprache des Common Domain Model (ein Projekt von FINOS),
markiert jedes Attribut, das in Rune nur einen Wert hat, mit diesem Zusatz (in der
englischen Form `; one value`).

#### 2.1.9 `; über den Dienst <Name>`
**Form.** `<Vorlage>; über den Dienst <Name>` (auch `; über Dienst <Name>`). `<Name>` ist
der Name eines Dienstes, den das Programm erklärt.

**Bedeutung.** Wenn eine Abfrage läuft, liefert der Dienst die Antworten auf die Sätze
dieser Vorlage; die Regeln berechnen sie nicht. §17.6 beschreibt die Dienste.

#### 2.1.10 `; Bild "<Adresse>"`
**Form.** `; Bild "<Adresse>"` nach einer Vorlage ohne Leerstelle oder nach einem
Szenariofakt ohne Variablen, vor dessen Punkt. `<Adresse>` ist eine vollständige
Webadresse in doppelten Anführungszeichen, die mit `http://` oder `https://` beginnt.

**Bedeutung.** Die **Bento-Box** zeigt das Bild an der Stelle des Satzes. Die Bento-Box
ist die Darstellung einer Erklärung als ineinander geschachtelte Kästen (siehe §12 der
englischen
[Einführung](../tutorials/intro-to-le/intro-to-le.md#12-bento-box-an-explanation-as-boxes-in-boxes)).
Das Bild ändert die Antworten nicht.
- **An einem Szenariofakt** gehört das Bild zu diesem Fakt.
- **An einer Vorlage ohne Leerstelle** gehört das Bild zu diesem Satz, überall dort, wo
  kein Fakt ein eigenes Bild hat. Beispiel:
  `der Strom ist an; Bild "https://example.org/stecker.png".`

**Prüfungen.** Die Prüfung warnt bei einem Bild an einem Fakt mit Variablen
(`image_nonground`), an einer Regel (`image_on_rule`) und an einer Vorlage mit
Leerstellen (`image_template_vars`), außerdem bei einer Adresse, die keine vollständige
Webadresse ist (`image_bad_url`). In all diesen Fällen übergeht das System das Bild.

Ein englisches Beispiel ist `examples/moreExamples/domains/other/sequencer.le`.

#### 2.1.11 `; <Wert> als Standardwert`
**Form.** `<Vorlage>; <Wert> als Standardwert` (auch `; <Wert> standardmäßig`), nach der
Vorlage eines **Fluenten** in einem Programm für das **LPS-Ziel**. Ein Fluent ist ein
Fakt, der sich mit der Zeit ändern kann.

**Bedeutung.** `<Wert>` ist der Wert der letzten Leerstelle, wenn kein Fakt einen Wert
nennt. Beispiel: `der Kontostand von *einem Konto* ist *ein Betrag*; 0 als Standardwert.`
Die LPS-Dokumentation beschreibt den Zusatz (`le_lps_surface.md` §2).

**Prüfungen.** Das System meldet einen Standardwert an einer Vorlage, die kein Fluent
des LPS-Ziels ist (`default_not_lps`).

#### 2.1.12 `; bekannt als <Name>`
**Form.** `<Vorlage>; bekannt als <Name>`, in einem Programm für das **LPS-Ziel**.

**Bedeutung.** `<Name>` ist der Name des Prädikats in dem Programm, das das System für
LPS erzeugt. Ohne den Zusatz bildet das System den Namen aus den Wörtern der Vorlage.
Beispiel: `es gibt ein Feuer; bekannt als fire.` Die LPS-Dokumentation beschreibt den
Zusatz (`le-for-lps.md` §2).

### 2.2 Präpositionale Vorlagen
Eine präpositionale Vorlage verbindet zwei Dinge und **beginnt mit einem davon**, so dass
sie die Bedingung davor fortsetzen kann. In einer Kette solcher Vorlagen darf das erste
Argument fehlen: Das System ergänzt es aus der vorigen Bedingung, mit der Variablen,
deren Typ passt.
- **Erklärung:**
  ```le
  *eine Zahlung* unter *einer Police*; präpositional.
  ```
- **Einschränkungen:** Die Vorlage hat genau zwei Leerstellen, und ihr erstes Wort ist
  eine Leerstelle. Das System meldet eine Vorlage, die das nicht erfüllt, als
  `prepositional_arity` oder `prepositional_first_arg`.
- **Verkettung** (ohne das erste Argument): Die Kette braucht `le_extensions.pl`
  ([extensions.md](extensions.md) §15.7), wie im Englischen
  (`we will make a payment under this policy in respect of a claim`). Jede präpositionale
  Vorlage der Kette wird zu einer **zusätzlichen Bedingung** der Regel, im Kopf wie in
  den Bedingungen.
- **Einzeln** passt ein Satz mit dem ersten Argument direkt zur Vorlage, etwa
  `die Zahlung unter der Police`.

### 2.3 Benannte Konstanten: `die Konstanten sind:`
Der Abschnitt nennt benannte Werte, einen pro Zeile, in der Form `<Name> ist <Wert>.`:
```le
Die Konstanten sind:
    der Freibetrag ist 12.570.
```
Der Name hat dann in jeder Regel, jedem Szenario und jeder Abfrage, die ihn verwenden,
die Bedeutung des Werts:
```le
Eine Person zahlt Steuern,
    wenn die Person ein Einkommen von einem Betrag hat
    und der Betrag > der Freibetrag.
```
Eine Erklärung zeigt den Wert als Grund.

Jede Zeile erklärt die Vorlage `der Wert von <Name> ist *ein <Typ>*`. Der Typ ist
`number`, `text` oder `thing`, je nach der Form des Werts. Die Zeile nennt auch den
einzigen Fakt dieser Vorlage: `der Wert von <Name> ist <Wert>`. Die Zeile oben erklärt
also `der Wert von der Freibetrag ist *eine Zahl*` und nennt den Fakt
`der Wert von der Freibetrag ist 12570`. Den Wert kann man daher auch in eine Variable
holen, und man kann den Namen in einer Rechnung schreiben:
```le
Eine Person zahlt einen Betrag Steuern,
    wenn die Person ein Einkommen von einem Einkommensbetrag hat
    und der Betrag = (der Einkommensbetrag - der Freibetrag) * 0,2.
```
(§2.4 sagt, wie das System die Operanden liest.)

Eine Variable einer Regel ist stärker als eine Konstante gleichen Namens. Führt eine
Regel `ein Freibetrag` als Variable ein, bezeichnet `der Freibetrag` in dieser Regel die
Variable, nicht die Konstante.

Das System bestimmt den Typ des Werts aus seiner Schreibung: eine Zahl, ein Text oder
ein Name. Enthält der Name selbst das Wort `ist`, ist der Wert der Teil nach dem letzten
`ist`. Die Prüfung meldet eine Konstante, die nichts verwendet (`unused_constant`).
`le_writer.pl`, der Teil der Software, der ein LE-Programm wieder ausschreibt, schreibt
den Abschnitt aus dem Element `constant(F, Name, Value)`.

Eine Konstante ist ein Sonderfall einer **Funktion** (§2.4): Ihr Wert ist geschrieben,
nicht berechnet. Berechnen Regeln den Wert, gehört er in den Abschnitt der Funktionen.

### 2.4 Funktionen: `die Funktionen sind:`
Eine **Funktion** ist eine gewöhnliche Vorlage der Form `… ist *ein Wert*`. Ihre letzte
Leerstelle, nach dem Wort `ist`, ist der Wert, den die Funktion liefert. Funktionen
werden in einem eigenen Abschnitt erklärt:
```le
Die Funktionen sind:
    der Preis einer Tasse mit *einer Zahl* ml ist *ein Betrag*.
```
Danach darf der Satz **ohne seine letzte Leerstelle** überall dort stehen, wo ein Wert
nötig ist. Statt zweier Bedingungen
`der Preis einer Tasse mit 200 ml ist ein Preis` und `der Preis > 10` genügt eine:
```le
Abfrage tasse ist:
    der Preis einer Tasse mit 200 ml > 10.
```
Sonst ändert sich nichts: Der vollständige Satz funktioniert weiter. Eine gewöhnliche
Regel oder ein Fakt definiert die Funktion:
```le
der Preis einer Tasse mit einer Zahl ml ist ein Betrag,
    wenn der Betrag = die Zahl / 10.
```
Eine Funktion kann auch eine Beziehung mit **mehreren Antworten** sein; dann hat auch
jeder Satz, der sie verwendet, mehrere Antworten. Verwendet ein Satz dieselbe Funktion
zweimal auf dieselbe Weise, stellt das System die Frage **einmal**, so dass die
wiederholte Wortgruppe die Antworten nicht vervielfacht.

Eine Funktion ohne eigene Leerstelle ist ein Wert mit einem Namen, etwa
`unsere Police ist *eine Police*`, verwendet als `unsere Police`. Sie ersetzt den
früheren Zusatz `; definiert global`, den es nicht mehr gibt; das System meldet ihn an
seiner Zeile (`defines_global_removed`). Ein geschriebener Wert ist eine Konstante
(§2.3), ein berechneter Wert eine Funktion.

Einzelheiten:
- **Wo die Kurzform stehen darf.** Überall, wo ein Wert nötig ist: in einem Vergleich,
  nach `ist`, in einer Leerstelle einer anderen Vorlage, oder als Wert im Kopf einer
  Regel. Ein Fakt, dessen Wert der Wert einer Funktion ist, ist eine Regel.
- **Rechnen.** Die Funktion darf Operand einer Rechnung sein (ein Operand ist ein Wert,
  auf den `+`, `-`, `*`, `/` oder `mod` wirkt):
  `ein Gesamtbetrag G = der Preis einer Tasse mit 200 ml + 5`. Dasselbe gilt für eine
  Konstante (§2.3). Dabei gilt:
  - Der Operand umfasst alle Wörter und Zahlen bis zum nächsten Operator; die Funktion
    wird also zuerst ausgewertet.
  - Um der Funktion einen berechneten Wert zu übergeben, setzt man ihn in Klammern:
    `das Doppelte von (die Gebühr + 1) - 1`.
  - Eine Funktion darf in einer Leerstelle einer anderen Funktion stehen.
  - Eine Variable der Regel ist stärker als eine Konstante oder Funktion gleichen
    Namens (§2.3).
  - Eine Variable in einer Rechnung muss ein Kürzel sein (§7).
- **Nach der Kurzform darf nichts folgen, wo der Satz mit `ist` weitergeht.**
  `der Preis einer Tasse mit 200 ml > 10` ist richtig. `der Preis … ist in [10, 20]` ist
  es nicht: Der Satz der Funktion passt von vorn und liest `in [10, 20]` als seinen Wert.
  Für solche Formen (`ist in`, `ist gleich`, `ist ein`, oder eine Vorlage, die mit der
  ausgefüllten Leerstelle beginnt) holt man den Wert in einer eigenen Bedingung in eine
  Variable.
- **Die Bedingung kommt zuerst.** Das System stellt die Frage nach dem Wert der Funktion
  vor die Bedingung, die den Wert verwendet, damit ein Vergleich rechnen kann.
- **Die Form wird geprüft.** Die Prüfung meldet eine Zeile des Abschnitts, die nicht die
  Form `… ist *ein Wert*` hat (`function_not_is_form`); die Zeile bleibt eine
  gewöhnliche Vorlage.
- **LPS.** Derselbe Abschnitt gilt mit derselben Bedeutung auch mit
  `Die Zielsprache ist: lps.` Ein Fluent, ein Ereignis oder eine Aktion behält seinen
  eigenen Abschnitt, weil dieser ihm seine Rolle in LPS gibt; den Wert eines Fluenten
  schreibt man daher vollständig.
- **Der Writer** (`le_writer.pl`) schreibt den Abschnitt aus dem Element
  `function(F, Text)` wieder aus und verwendet die Kurzform, wo das Programm einen Wert
  nach seinen Eingaben verwendet. Die Übersetzer aus anderen Systemen erzeugen diese Form
  ebenfalls.

Das ausführliche englische Beispiel ist
`examples/moreExamples/language/templates/functions.le`.

### 2.5 Gemerkte Vorlagen: `; gemerkt`
Eine Abfrage an ein großes Programm beweist oft dasselbe viele Male: Mehrere Regeln, oder
mehrere Fälle einer Regel, erreichen dieselbe Bedingung mit denselben Werten. Die
Erklärung fasst die Wiederholungen hinterher zusammen. Der Zusatz `; gemerkt` vermeidet
die wiederholte Arbeit selbst, für die gewählten Vorlagen:
```le
Die Vorlagen sind:
*ein Vorfahr* ist ein Vorfahr von *einer Person*; gemerkt.
*eine Person* ist ein Elternteil *einer Person*.
```
- **Was das System aufbewahrt.** Stellt eine Abfrage zum ersten Mal eine Frage nach der
  Vorlage, berechnet das System **alle** Antworten auf diese Frage, jede mit ihren
  Unbekannten und ihrer Erklärung. Eine spätere gleiche Frage, die sich nur in den Namen
  ihrer Variablen unterscheidet, beantwortet es aus dem Aufbewahrten. Die Frage
  `Carl ist ein Vorfahr von Emil` ist dagegen eine andere Frage als
  `welcher Vorfahr ist ein Vorfahr von Emil`. Das System erkennt eine schon beantwortete Frage an einem kurzen Code, den es
  aus der Gestalt der Frage berechnet.
- **Nur abgeschlossene Fragen werden wiederverwendet.** Das System bewahrt eine Frage
  auf, wenn es alle Antworten berechnet hat. Bricht die Kontrolle gegen endlose Schleifen
  (unten) die Arbeit an einer Frage wegen einer Frage *außerhalb* davon ab, bewahrt das
  System sie nicht auf: Ihre Antworten gelten nur dort, wo das Programm sie gestellt hat.
- **Rekursion über einen noch unbekannten Wert.** (Rekursion ist eine Regel, die sich
  selbst verwendet.) Ohne den Zusatz verhindert das System eine endlose Selbstanwendung:
  Es lehnt eine Bedingung ab, die gleich einer Bedingung ist, die es gerade beweist, in
  der Form, die diese bei Beginn ihres Beweises hatte. Eine Regel wie
  „die Frist beginnt an einem Tag, wenn die Frist an einem früheren Tag beginnt und eine
  Person an dem Tag zahlt und der Tag nach dem früheren Tag liegt“ findet so die Tage,
  die auf den ersten Tag folgen, aber nicht die Tage danach. Mit `; gemerkt` beantwortet
  das System dieselbe Frage innerhalb ihrer eigenen Arbeit aus den bisher gefundenen
  Antworten und wiederholt die Arbeit Runde um Runde, bis eine Runde nichts Neues findet.
  (Logiker nennen das Ergebnis den kleinsten Fixpunkt. Geht die Rekursion durch
  `es ist nicht der Fall, dass`, wird sie vielleicht nie stabil; das System hört dann
  nach 200 Runden auf und bewahrt die Antworten nicht auf.)
- **Dieselben Antworten, dieselben Erklärungen.** Nur in diesem Rekursionsfall findet der
  Zusatz Antworten, die die einfache Regel nicht findet. Sonst ändert er, wann das System
  arbeitet, nicht, was es folgert. Eine aus dem Aufbewahrten beantwortete Frage gibt die
  Antworten des ersten Mals in derselben Reihenfolge, mit demselben Beweis. Hat sie keine
  Antwort, übernimmt das System die Erklärung des Scheiterns. Ein Unterschied bleibt: Beim
  ersten Mal berechnet das System alle Antworten, bevor es die erste verwendet; eine
  Abfrage, die früh aufhört (mit `once` oder einem Zeitlimit), leistet diese Arbeit also
  am Anfang.
- **Lange Ketten.** Eine Kette aufbewahrter Fragen, jede aus der vorigen beantwortet,
  etwa die 360 Monatsraten eines Darlehens, ist kein Beweis ohne Kontrolle. Ein Beweis
  ohne Kontrolle hört bei 100 ineinander geschachtelten Bedingungen auf; das System
  beginnt diese Zählung in jeder aufbewahrten Frage neu. Die Grenze für solche Ketten
  sind 5.000 ineinander geschachtelte aufbewahrte Fragen.
- **Erklärungen langer Ketten.** Hat eine Erklärung höchstens 150 Schritte, bewahrt das
  System sie ganz auf, sonst ihre ersten Ebenen, so viele, wie in diese Größe passen. In
  einer Erklärung zeigt eine Liste mit mehr als 12 Elementen ihre ersten 10 und die
  Anzahl.
- **Pro Abfrage, nicht pro Sitzung.** Das System vergisst die aufbewahrten Antworten zu
  Beginn jeder Abfrage, weil sich die Fakten einer Sitzung zwischen Abfragen ändern. Ein
  Beweis innerhalb eines anderen Beweises (ein Warum-nicht-Versuch, eine Prüfung der
  Abschnitte, eine Prüfung einer Annahme gegen die Integritätsbedingungen, eine
  Umkehrung) bewahrt seine Antworten getrennt auf, ebenso ein Beweis mit `gemäß` (§17.5).
- **Wann der Zusatz nützt.** Bei einer Vorlage, nach der das Programm oft mit denselben
  Argumenten fragt und deren Beweis langsam ist: eine Zählung, die sich selbst verwendet,
  eine Einstufung, die viele Regeln brauchen, eine Beziehung, die das System schrittweise
  aus Fakten aufbaut. Eine Vorlage, die das System nur in einer Faktentabelle nachschlägt,
  gewinnt nichts. Welche Vorlagen sich lohnen, zeigen die wiederholten Erklärungen im
  Editor.
- **Warnungen.** Die Prüfung meldet:
  - `memorable_under_negation`: eine gemerkte Frage unter `es ist nicht der Fall, dass`,
    unter `es sei denn` oder in der Schranke von `andernfalls`. Eine Verneinung hört bei
    der ersten Antwort auf, eine gemerkte Frage berechnet aber alle Antworten vorher; die
    Arbeit ist verloren, wenn das Programm dieselbe Frage nicht auch außerhalb einer
    Verneinung stellt;
  - `memorable_calls_prolog`: Eine Regel der gemerkten Beziehung führt ein eingebettetes
    `prolog`-Ziel aus (§15.6), das etwas ändern kann, das das Programm nicht sieht; die
    aufbewahrten Antworten können dann veralten.
- **Nur für das Prolog-Ziel.** Die s(CASP)- und LPS-Ziele übergehen den Zusatz. Der
  Writer behält ihn.

Englische Beispiele sind in `examples/moreExamples/language/memoization/`.

## 3. Regeln und Fakten
- **Fakt:** eine einfache Aussage, die mit einem Punkt endet.
  - `Alice ist reich.`
  - Ein Fakt muss seine Individuen benennen. Eine Wortgruppe mit `ein`, `eine` oder
    `einige` in einem Fakt ist eine Variable, und der Fakt gilt dann für jeden Wert
    (§6.3).
- **Regel:** eine Aussage mit Kopf und Rumpf. Der Kopf ist die Schlussfolgerung, der
  Rumpf nennt die Bedingungen.
  - `Kopf, wenn Rumpf.` (statt `wenn` auch `falls`; das Komma vor `wenn` darf fehlen)
  - `Eine Person ist glücklich, wenn die Person reich ist.` Nach `wenn` steht das Verb am
    Ende (§18.2).
- **Unbekannter Fakt:** eine Aussage, dass ein bestimmter Satz einer Vorlage unbekannt
  ist. Sie kann in der Wissensbasis stehen, wo sie für alle Szenarien gilt, oder in
  einem einzelnen Szenario.
  - `es ist unbekannt, ob eine Zahlung für Schaden01 erfolgt.` Die Aussage setzt das
    zweite Argument auf `Schaden01` und lässt das erste offen. Eine Abfrage
    `welche Zahlung erfolgt für welchen Schaden` antwortet dann mit der Unbekannten
    `eine Zahlung erfolgt für Schaden01`. Nach `ob` steht das Verb am Ende oder in der
    Stellung der Vorlage.
- **Verneinter Fakt:** in einem Szenario die Aussage, dass ein Satz einer Vorlage *nicht*
  wahr ist: `es ist nicht der Fall, dass`, gefolgt vom Satz mit dem Verb am Ende.
  - `es ist nicht der Fall, dass Ben traurig ist.`

  Solange das Szenario geladen ist, beweist das System den Satz nicht und nimmt ihn auch
  nicht an, selbst wenn die Vorlage den Zusatz `; annehmbar` hat. So sagt ein Szenario,
  dass eine Feststellung das gegenteilige Ergebnis hatte. In der Wissensbasis
  ist ein Satz, der mit denselben Wörtern beginnt, eine Integritätsbedingung (§3.3). In
  einer Regel bleibt
  `es ist nicht der Fall, dass` eine Bedingung (§4). Die kurze Verneinung mit `nicht`
  (`Ben ist nicht traurig.`) gilt in einem Szenariofakt **nicht**: Das System liest
  `nicht traurig` als Teil eines Namens, meldet die Warnung `negation_in_name` und den
  Fehler `missing_template`.

### 3.1 Abschnitte von Regeln
Die Regeln einer Wissensbasis können in benannte **Abschnitte** gegliedert sein, müssen
es aber nicht. Eine Abschnittsmarke ist eine Zeile der Form:
```le
Abschnitt <Name> ist:
```
Jede Regel und jeder Fakt nach der Marke gehört zum Abschnitt `<Name>`, bis zur nächsten
Marke. Das System hält den Abschnitt jeder Regel in `le_source_section/2` fest (§13). Ein
Abschnittsname ist nur eine Bezeichnung: Er ändert nicht, wie die Regeln eine Abfrage
beantworten.

Konventionen:
- Hat eine Wissensbasis keine Abschnittsmarken, gehören alle Regeln zum Standardabschnitt
  **`main`**; ebenso die Regeln vor der ersten Marke.
- Die Namen **`Anwendbarkeit`** (auch `Anwendungsbereich`), **`Frage`** und
  **`Rechtsfolge`** (auch `Rechtsbehelf`) sind für das Entscheidungsgerüst reserviert
  (§17.4). Sie ändern nicht, wie das System eine Abfrage beantwortet; scheitert eine
  Abfrage, meldet das System das Scheitern aber nach diesen Namen.

Für den häufigen Abschnitt der Anhänge gibt es eine Kurzform:
`die Anhänge zum Vertrag sind:` (auch `die Anhänge zur Wissensbasis sind:`). Die Zeile
bedeutet dasselbe wie `Abschnitt annexes ist:`.

Beispiel:
```le
Die Wissensbasis Beispiel enthält:

Ein Kunde ist bevorzugt, wenn der Kunde treu ist.   % gehört zum Abschnitt 'main'

Die Anhänge zum Vertrag sind:

Regel extra:
Ein Kunde ist treu, wenn der Kunde alt ist.          % gehört zum Abschnitt 'annexes'
```

### 3.2 Rümpfe von Abfragen
Das System liest den Rumpf eines Abschnitts `Abfrage <Name> ist:` **genau wie den Rumpf
einer Regel**. Er ist eine vollständige Bedingung und kann die Operatoren von §4
verbinden:

- **Konjunktion / Disjunktion** mit `und` / `oder`. Die Bedingungen teilen ihre
  Variablen; derselbe Name bezeichnet dasselbe Individuum:
  ```le
  Abfrage beide ist:
      eine Person ist glücklich
      und die Person ist gesund.
  ```
- **Verneinung** mit `es ist nicht der Fall, dass …`. Wie im Rumpf einer Regel steht
  der verneinte Satz auf einer eigenen, eingerückten Zeile, mit dem Verb am Ende:
  ```le
  Abfrage sicher ist:
      eine Person ist glücklich
      und es ist nicht der Fall, dass
          die Person traurig ist.
  ```
- **Allaussagen** mit `für alle Fälle, in denen … gilt, dass …` (auch
  `in allen Fällen, in denen` und `immer wenn`), mit derselben eingerückten Form wie in
  Regeln (§4):
  ```le
  Abfrage alle ist:
      für alle Fälle, in denen
          eine Person ein Drache ist,
          gilt, dass
          die Person glücklich ist.
  ```

Meist ist eine Abfrage ein einzelner Satz, etwa `welcher Drache ist glücklich.` In einer
Abfrage stehen die Sätze in der Stellung der Vorlage, ein Fragewort (`welche`, `welcher`,
`wer`) an der Stelle des gesuchten Werts. Bei einer Abfrage aus mehreren Bedingungen
schreibt das System jede Antwort aus den Wörtern der Abfrage, mit den gefundenen Werten:
`Anna ist glücklich und Anna ist gesund`. Ein verneinter Teil erscheint in der Antwort
ohne Komma und in der Stellung der Vorlage:
`Anna ist glücklich und es ist nicht der Fall dass Anna ist traurig` (§18.14).

> Die Regeln für die Einrückung im Rumpf einer Regel gelten auch hier. Ein verneinter
> Satz und jeder Teil von `für alle Fälle` stehen auf einer eigenen, eingerückten Zeile.
> Steht `… und es ist nicht der Fall, dass die Person traurig ist` ganz auf einer Zeile,
> trennt das System die Verneinung **nicht** ab (Regelrümpfe haben dieselbe Grenze).

### 3.3 Integritätsbedingungen: `es darf nicht sein, dass …`
Eine **Integritätsbedingung** sagt, dass bestimmte Bedingungen nie zugleich wahr sein
dürfen; man spricht auch von einer *Negativbedingung*. Sie steht in der Wissensbasis. Sie
gleicht dem Rumpf einer Regel, aber nichts wird aus ihr gefolgert. Das Schlüsselwort ist
`es darf nicht sein, dass` (auch `es ist unzulässig, dass` und
`es darf nicht wahr sein, dass`), und derselbe Satz gilt für alle Ziele:
```le
es darf nicht sein, dass
    eine Person in einem Land ansässig ist
    und die Person in einem zweiten Land ansässig ist
    und das Land verschieden von dem zweiten Land ist.
```
Eine Integritätsbedingung kann auch mit `es ist nicht der Fall, dass` beginnen; die
Bedeutung ist dieselbe. In einem Szenario drücken diese Wörter einen verneinten Fakt aus
(§3) und stehen vor einem einzigen Satz; bei mehreren Bedingungen meldet das System den
Fehler `negated_conditions_in_scenario`.

- **Prolog-Ziel:** Eine Integritätsbedingung prüft, was eine Antwort **annimmt**, also
  Sätze der Vorlagen mit dem Zusatz `; annehmbar` (§2.1.4). Findet das System eine
  Antwort, weil es etwas annimmt, behält es die Antwort nur, wenn der Fall alle
  Integritätsbedingungen erfüllt. Für diese Prüfung nimmt das System die Annahmen als wahr
  und nichts weiter an; was weder genannt noch angenommen ist, ist falsch, so dass eine
  Integritätsbedingung `es ist nicht der Fall, dass` verwenden kann.
  - Bricht die Verneinung eines annehmbaren Satzes eine Integritätsbedingung, **repariert
    das System die Antwort mit weiteren Annahmen**. Ein Beispiel ist eine
    Integritätsbedingung, nach der eine Person mit einer zweiten verheiratet ist, ohne dass
    die zweite mit der ersten verheiratet ist: Nimmt das System an, dass Dan mit Erin
    verheiratet ist, nimmt es auch an, dass Erin mit Dan verheiratet ist, und die Antwort
    nennt beide Unbekannten.
  - In allen anderen Fällen **verwirft das System die Antwort**. Mit der
    Integritätsbedingung oben nimmt es nicht an, dass Alice, die in Spanien ansässig ist,
    in Frankreich ansässig ist: Die Abfrage `Alice zahlt in Frankreich Steuern` hat im
    Programm von §2.1.4 keine Antwort, die Abfrage `Bob zahlt in Frankreich Steuern`
    dagegen eine, mit der Unbekannten `Bob ist in Frankreich ansässig`.
  - Brechen die **Fakten** eines Falls eine Integritätsbedingung ohne Annahme, und keine
    Annahme kann den Fall reparieren, ist der Fall **widersprüchlich, und nichts folgt aus
    ihm**: Keine Abfrage hat eine Antwort. Die Erklärung der leeren Antwort ist die
    Integritätsbedingung mit dem Beweis ihrer Bedingungen.
  - Sonst ändern Integritätsbedingungen nichts: weder gewöhnliche Regeln noch Abfragen
    noch die sicheren Antworten widerspruchsfreier Fälle. Ein Programm ohne
    Integritätsbedingungen arbeitet genau wie zuvor.
- **s(CASP)-Ziel:** Das System schreibt jede Integritätsbedingung als globale Bedingung
  `false :- Conditions.`; jedes Modell muss sie erfüllen, ebenso jede Menge angenommener
  Sätze (`#abducible`). s(CASP) 1.1.4 gibt falsche Ergebnisse für eine
  Integritätsbedingung, die noch offene Variablen hat und `ist verschieden von` zusammen
  mit angenommenen Sätzen verwendet; mit festen Werten arbeitet das System richtig.
- **LPS-Ziel:** Derselbe Satz ist eine LPS-Bedingung über Aktionen und Zustände (`d_pre/1`,
  `le_lps_surface.md` §3.7). In LPS sind Aktionen und Ereignisse das Abduzierbare; die
  reaktive Engine und der Planer wählen nie eine Aktion, die eine Integritätsbedingung
  bricht.

Ein englisches Beispiel ist
`examples/moreExamples/language/unknowns/assumption_constraints.le`. Einige Übersetzer
bringen s(CASP)- und Prolog-Programme nach LE (`le_writer:prolog_to_ir/3`); sie lesen eine
Negativbedingung, `:- Body.` oder `false :- Body.`, als Integritätsbedingung dieser Art.

## 4. Logische Operatoren
- **Und:** `und` (oder eine neue Zeile mit derselben Einrückung).
- **Oder:** `oder`; gruppierte Alternativen `eine der folgenden Bedingungen`,
  `irgendeine der folgenden Bedingungen`, `alle folgenden Bedingungen`,
  `mindestens eine der folgenden Bedingungen` ([extensions.md](extensions.md) §15.4,
  nur mit `le_extensions.pl`).
- **Welcher Operator zuerst gilt:** Das System liest die Zeilen derselben Einrückung von
  oben. Das Bindewort einer Zeile verbindet sie mit allen Zeilen darüber. So bedeutet
  ```le
  Eine Person ist berechtigt,
      wenn die Person ansässig ist
      oder die Person Bürger ist
      und die Person volljährig ist.
  ```
  (ansässig oder Bürger) und volljährig: Die Zeile mit `und` gilt für beide Alternativen
  darüber. Weil man auch ansässig oder (Bürger und volljährig) lesen kann, warnt die
  Prüfung jedes Mal, wenn eine Zeile mit `und` auf eine Zeile mit `oder` derselben
  Einrückung folgt (`or_then_and`). Um die Warnung zu vermeiden, zeigt die Einrückung die
  gemeinte Bedeutung:
  - für ansässig oder (Bürger und volljährig) rückt man die Zeile mit `und` unter die
    Zeile mit `oder` ein, zu der sie gehört;
  - für (ansässig oder Bürger) und volljährig rückt man die Zeile mit `oder` unter die
    Zeile ein, zu der sie eine Alternative ist, und lässt die Zeile mit `und` stehen.

  Eine Zeile mit `oder` nach einer Zeile mit `und` führt zu keiner Warnung: `a` / `und b`
  / `oder c` bedeutet (a und b) oder c.
- **Andernfalls:** Eine Zeile, die mit `andernfalls` (auch `sonst`) beginnt, beginnt eine
  neue Alternative, die nur gilt, wenn alle früheren scheitern (§17.2).
- **Gemäß:** `<Bedingung> gemäß <Quelle>` (auch `laut`) beweist die Bedingung nur aus den
  Belegen dieser Quelle (§17.5).
- **Verneinung:** `es ist nicht der Fall, dass` (in einem Nebensatz
  `es nicht der Fall ist, dass`; weitere Synonyme: `es trifft nicht zu, dass`,
  `es gilt nicht, dass`, `nicht der Fall, dass`), oder `nicht` im Satz selbst (§18.5).
  - `und es ist nicht der Fall, dass die Person traurig ist`
  - `wenn die Person reich ist und es nicht der Fall ist, dass die Person Brokkoli mag`
  - `und das Wesen nicht raucht`
- **Bedingte Verneinung:** `es sei denn` (auch `es sei denn, dass`, `sofern nicht`,
  `soweit nicht`, `wenn nicht`, `außer wenn`).
  - `Kopf, wenn Rumpf, es sei denn, Bedingung.` bedeutet dasselbe wie
    `Kopf, wenn Rumpf und es ist nicht der Fall, dass Bedingung.` (§18.6)
- **Allquantor:**
  ```le
  für alle Fälle, in denen
      <Bedingung 1>
      <Bedingung 2>
      gilt, dass
      <Folge>
  ```
  Statt `gilt, dass` auch `ist es der Fall, dass`. Die Bedingungen und die Folge stehen
  mit dem Verb am Ende.

## 5. Aggregate
Ein Aggregat berechnet einen Wert aus der vollständigen Menge der Antworten.
- **Operatoren:** `Summe`, `Anzahl`, `Durchschnitt` (auch `Mittelwert`), `Minimum`
  (`Min`), `Maximum` (`Max`), `Liste`.
- **Form:** `<Ergebnisvariable> ist die <Operator> von jedem <Variable>, so dass <Ziel>`
  (statt `von jedem` auch `von jeder`; statt `so dass` auch `sodass` oder
  `für die gilt, dass`). Der Artikel vor dem Operator darf `die`, `der` oder `das` sein.
- **Wortstellung:** Die Aggregatbedingung steht in der Stellung der Vorlage, mit `ist`
  an zweiter Stelle, oder mit dem Verb am Ende
  (`und der Betrag die Summe von jedem Teilbetrag ist, so dass …`); die Bedingungen nach
  `so dass` stehen mit dem Verb am Ende.
- **Beispiel:**
  ```le
  Eine Person zahlt insgesamt einen Betrag,
      wenn die Person ein Kunde ist
      und der Betrag ist die Summe von jedem Teilbetrag, so dass
          die Person den Teilbetrag zahlt.
  ```
  Mit den Fakten `Bob zahlt 50.`, `Bob zahlt 20.` und `Bob zahlt 30.` antwortet die
  Abfrage `welche Person zahlt insgesamt welchen Betrag` mit
  `Bob zahlt insgesamt 100`.
- **Listen:** `die Liste ist die Liste von jedem Teilbetrag, so dass …` liefert die
  Antworten selbst als Liste, in der Reihenfolge, in der das System sie findet, also in
  der Reihenfolge der Fakten und Regeln, die sie liefern. Findet das System einen Wert
  zweimal, steht er zweimal in der Liste. Die Liste von nichts ist die leere Liste, `[]`.
  Eine Antwort zeigt eine Liste mit Kommas zwischen den Werten:
  `die Zahlungen von Bob sind [50, 20, 30]`. Ein englisches Beispiel ist
  `examples/moreExamples/language/aggregates/lists.le`.
- **Nichts zu aggregieren:** Passt keine Antwort zum Ziel, sind Summe und Anzahl 0, und
  die Liste ist `[]`. Minimum, Maximum und Durchschnitt von nichts gibt es nicht; die
  Bedingung scheitert, und die Regel gibt keine Antwort.
- **Geltungsbereich:** Die Bedingungen von `so dass` sind die Zeilen, die darunter
  eingerückt sind. Eine Zeile auf der Höhe des Aggregats selbst (`und die Zahl > 3`) ist
  eine Bedingung nach dem Aggregat. Dasselbe gilt in einer Abfrage, deren Rumpf mit einem
  Aggregat beginnen kann.
- **Zuerst das Ding nennen.** Nennt keine Bedingung vor dem Aggregat das Ding, über das
  summiert wird (im Beispiel die Person), summiert das Aggregat über alle Dinge zusammen,
  und die Regel gibt eine einzige Antwort für kein bestimmtes Ding. Darum steht im
  Beispiel zuerst `wenn die Person ein Kunde ist`. Die Prüfung warnt bei der ersten Form
  (`unbound_aggregate_variable`).
- **Antworten und Erklärungen** zeigen ein Aggregat als Satz, mit dem gefundenen Wert und
  den Bedingungen.

## 6. Variablen und Konstanten
- **Variablen:**
  - Ausdrücklich: `*meine Variable*`
  - Implizit: `eine Person`, `irgendeine Person`, `jede Person`,
    `welche Person`, und auch `die Person`, aber **nur als Rückverweis** (§6.0). Der
    Artikel und das Fragewort richten sich nach Genus und Kasus: `ein Kunde`,
    `einen Kunden`, `dem Kunden`, `welcher Kunde`, `welchen Kunden` (§18.9, §18.10).
  - Besondere Fragewörter: `wer`, `was`, `wann`, `wo`.

### 6.0 Bestimmte Beschreibungen: Rückverweis oder globale Konstante
Eine **unbestimmte** Wortgruppe (`eine Person`, `ein Betrag`, `irgendein Kaninchen`)
*beginnt* eine Variable. Eine **bestimmte** Wortgruppe (`die Person`, `das weiße
Kaninchen`) beginnt nie eine Variable. Sie ist nur dann eine Variable, wenn *derselbe
Satz* vorher eine Variable dieses Namens begonnen hat. Sonst ist sie der Name einer
**globalen Konstante**: des einen Individuums, das die Wortgruppe bezeichnet, mit seinem
Artikel geschrieben. Es ist in allen Regeln, Szenarien und Abfragen des Programms
dasselbe Individuum.

```le
Ein Kaninchen ist in Eile,
    wenn das Kaninchen zu spät zu einem Termin ist.

Eine Person fällt in den Kaninchenbau,
    wenn die Person dem weißen Kaninchen folgt
    und das weiße Kaninchen zu spät zu der Teeparty ist.
```
In der ersten Regel ist `das Kaninchen` die Variable des Kopfes. In der zweiten sind
`das weiße Kaninchen` und `der Teeparty` Konstanten: Die Regel handelt von **einem**
Kaninchen. Der Szenariofakt `das weiße Kaninchen ist zu spät zu der Teeparty.` handelt
vom selben Individuum. Achtung: Eine Konstante mit Artikel ist nur dann dasselbe
Individuum, wenn sie in derselben Form steht; `dem weißen Kaninchen` und
`das weiße Kaninchen` sind in den Leerstellen verschiedener Vorlagen jeweils in einer
festen Form verwendet. Dieselbe Konstante in zwei Kasus ist für das System ein zweiter
Name (§18.15).

Wichtige Folgen der Regel:
- Die Reihenfolge im Satz zählt, nicht nur das Vorkommen des Namens: Die Wortgruppe, die
  die Variable beginnt, muss zuerst kommen. Das System liest den Kopf einer Regel vor
  ihren Bedingungen und die Bedingungen von links nach rechts.
- Ein falsch geschriebener Rückverweis (`die Peron`) wird nicht ohne Meldung zu einer
  Variablen, die auf alles passt, sondern zu einer Konstante, die sonst nichts verwendet;
  die Regel gilt dann nie.
- Um eine bestimmte Wortgruppe als Variable zu verwenden, die nichts beginnt, schreibt
  man sie ausdrücklich: `*das weiße Kaninchen*` (§6.1).

### 6.1 Namen und Typen von Variablen
Eine Variable hat einen **Namen** und einen **Typ**, so dass mehrere Variablen einen Typ
teilen und doch verschieden sein können:
- **Typ** = das **Kernnomen** der Wortgruppe. Die ganze Wortgruppe ist der **Name** der
  Variablen. Der Name entscheidet, ob zwei Wortgruppen dasselbe Ding meinen, und das
  System zeigt ihn an.
- **Vorangestellter Qualifizierer:** eine Ordnungszahl (`erste`, `zweite`, …, `zehnte`)
  oder eines der Wörter `andere`, `weitere`, `neue`, `vorherige`, `nächste`, `aktuelle`,
  `letzte`, `gleiche`, `selbe`, `ursprüngliche`, `einzige`, `gegebene`, vor dem Nomen.
  Ein Qualifizierer kennzeichnet eine Variable desselben Typs, die von den übrigen
  verschieden ist: `eine erste Person` und `eine zweite Person` sind **zwei Variablen,
  beide vom Typ `Person`**. Der Qualifizierer darf seine Endung mit Kasus und Artikel
  ändern (`ein erster Zeitpunkt`, `der erste Zeitpunkt`, `dem ersten Zeitpunkt`; §18.9).
  - `*eine erste Person* grüßt *eine zweite Person*`: zwei Leerstellen vom Typ `Person`.
- **Kürzel am Ende:** Ein kurzer Name am Ende, ein Großbuchstabe oder ein kurzes Wort nur
  aus Großbuchstaben (auch mit Ziffern), ist der Name der Variablen; das Nomen davor ist
  der Typ. `eine Person X` und `eine Person Y` sind zwei Variablen vom Typ `Person`,
  ebenso `eine Zahl N`, `ein Betrag B` und `ein Zeitpunkt T1`. Ein kurzes Wort mit nur
  großem Anfangsbuchstaben (`Bob`, `Rad`) ist auf Deutsch kein Kürzel, sondern ein Name
  (§18.8).
- **Mehrwortige Typen** ohne Qualifizierer und ohne Kürzel bleiben ganz:
  `ein weiteres Einkommen` hat einen Qualifizierer, `ein Gesamtbetrag` ist ein Typ.
- **Höchstens fünf Wörter.** Nach dem Artikel hat eine Variable höchstens fünf Wörter,
  den Qualifizierer nicht gezählt. Eine längere Wortgruppe liest das System als Wörter,
  also als Konstante.
- Kommt *dieselbe* Wortgruppe wieder vor (`eine erste Person` … `die erste Person`),
  bezeichnet sie dasselbe Individuum.

### 6.2 Typprüfung
Das System verwendet den **Typ** einer Variablen (§6.1), um Werte eines anderen Typs
abzulehnen. Die Prüfung ist **spät**: Sie erfolgt, wenn das Argument einen Wert hat. Sie
ist **tolerant**: Sie lehnt einen Wert nur bei einem klaren Widerspruch ab und nimmt
einen Wert mit unbekanntem Typ immer an. Das System sucht `is_a`-Fakten in der
**Wissensbasis** und in den Szenariofakten der laufenden **Sitzung**.

- **Instanzwerte.** Ein Wert hat einen bekannten Typ, wenn ein `is_a`-Fakt, etwa der
  Szenariofakt `Z1 ist eine Zahlung`, ihn nennt. Das System nimmt einen solchen Wert in
  einer Leerstelle vom Typ `T` nur an, wenn der Wert ein `T` *ist*: direkt, über die
  Taxonomie, oder weil die Kernnomen gleich sind. Es lehnt also einen Wert, der als
  `Zahlung` erklärt ist, in einer Leerstelle für einen `Betrag` ab. Einen Wert ohne
  bekannten Typ nimmt es überall an.
- **Typwerte.** Ein Wert kann selbst ein *Typ* sein, wie beim Schließen über Taxonomien.
  Er muss dann ein Untertyp des Typs der Leerstelle sein, aber nur, wenn dieser Typ zur
  Ontologie gehört. Ein Platzhaltertyp, den nichts ist und der weder über noch unter
  einem anderen Typ steht, stellt keine Anforderung.
- **Universelle Typen.** `any` und die Typen `thing`, `object`, `entity`, `asset`,
  `element` nehmen alle Werte an.
- **Regeln, die dieselbe Beziehung folgern, getrennt halten.** Folgern die Köpfe zweier
  Regeln dieselbe Beziehung mit **verschiedenen Argumenttypen**, hält der Typ die Regeln
  auseinander. Das System prüft den Kopf einer Regel so **nur, wenn die Vorlagen beim Typ
  einer Leerstelle nicht übereinstimmen**. Stimmen sie überein, kann der Typ die Regeln
  nicht unterscheiden, und das System prüft den Kopf nicht.

In einer Erklärung zeigt das System eine Typprüfung als den geprüften Satz, etwa
`Z1 ist eine Zahlung`.

- **Konstanten:**
  - Namen: `Alice`, `Frau Adler`, `Posten 74`
  - Texte: `"Hallo"`
  - Zahlen in deutscher Schreibweise: `42`, `3,14`, `1.250.000` (§18.13)
  - Daten: `2023-10-27` oder `27.10.2023` (§18.13)

### 6.3 Eine Variable in einem Fakt: „jede“, nicht „eine“
Eine unbestimmte Wortgruppe (`eine Person`, `ein Betrag`, `irgendeine Person`) beginnt in
jedem Satz eine Variable. Ihre Bedeutung hängt von ihrer Stellung ab:

- **In einer Bedingung einer Regel** bedeutet eine Variable, die nicht in der
  Schlussfolgerung steht, „es gibt eine“: `eine Person ist glücklich, wenn die Person
  eine Katze besitzt` ist wahr, wenn die Person mindestens eine Katze besitzt.
- **In der Schlussfolgerung einer Regel und in einem Fakt** bedeutet eine Variable
  „jede“. Der Fakt `eine Person mag Katzen.` sagt, dass jede Person Katzen mag;
  `irgendeine Person mag Katzen.` bedeutet dasselbe.

Logical English hat keinen Fakt mit der Bedeutung „ein Individuum, dessen Name
unbekannt ist, mag Katzen“. Um zu sagen, dass ein solches Individuum existiert, gibt man
ihm einen Namen (`Person eins mag Katzen.`). Um zu sagen, dass der Satz für jedes
Individuum gilt, schreibt man eine Regel mit einer Bedingung, damit der Leser sieht,
dass der Satz allgemein ist.

Die Prüfung warnt bei einem Fakt mit einer Variablen (`single_variable_fact`), in der
Wissensbasis und in einem Szenario: „Der Fakt … führt eine Variable ein ('ein/eine ...'),
statt ein Individuum zu benennen, daher gilt er für alles“. Sie warnt auch bei einer
Regel, deren Bedingungen keine Variable der Schlussfolgerung nennen
(`unnamed_conclusion_variable`). Siehe [Warnungen](../guide/warnings.md). `irgendeine`
und `einige` in einem Fakt oder in einer Schlussfolgerung vermeidet man besser: Ein
anderes System, das LE liest, kann ihnen dort die Bedeutung „es gibt eine“ geben.

## 7. Arithmetik und Vergleiche
- **Rechnen:** `+`, `-`, `*`, `/`, `( )`, ganzzahlige Division `//` und Rest `mod`
  (`S = B // 3 + B mod 3`). Zahlen stehen in deutscher Schreibweise (`0,2`, `12.570`,
  §18.13).
- **Funktionen:** `ceiling`, `floor`, `round`, `truncate`, `integer`, `abs`, `sign` und
  `sqrt` nehmen je ein Argument in Klammern, `min` und `max` zwei (unten), etwa
  `R = M * ceiling(B / M)`. Prolog berechnet sie mit `is/2`, während die Abfrage läuft.
- **Konstanten und Funktionen als Operanden:** Der Name einer Konstanten (§2.3) und eine
  Funktion ohne ihre letzte Leerstelle (§2.4) dürfen Operanden sein.
- **Vergleiche:** `=`, `>`, `<`, `>=`, `<=`, `==`, `!=` (`==` ist `ist gleich`, `!=` ist
  `ist verschieden von`). Auf **beiden Seiten** darf eine Formel stehen:
  `die Zahl mod 3 = 0` berechnet `die Zahl mod 3` und vergleicht. Hat eine Seite noch
  keinen Wert, gibt `=` ihr den Wert der anderen Seite. Werte, die keine Formeln sind
  (Namen, Texte, Daten), vergleicht das System genau so, wie sie geschrieben sind.
- **Variablennamen in Ausdrücken:** In einem Rechenausdruck ist ein Wort nur dann eine
  Variable, wenn es ein **Kürzel** ist (ein Großbuchstabe oder ein kurzes Wort aus
  Großbuchstaben, §6.1), oder eine Wortgruppe mit Artikel, die eine Variable der Regel
  bezeichnet (`der Betrag`, `der Grundbetrag`).
- **Systemvorlagen** (in Nebensätzen mit dem Verb am Ende, §18.2):

  | Systemvorlage | Synonyme | Für |
  |---|---|---|
  | `*A* ist gleich *B*` | | alle Werte |
  | `*A* ist nicht gleich *B*` | `ist ungleich`, `ist verschieden von` | alle Werte |
  | `*A* ist größer oder gleich *B*` | `ist größer als oder gleich`, `ist mindestens`, `beträgt mindestens` | Zahlen |
  | `*A* ist kleiner oder gleich *B*` | `ist kleiner als oder gleich`, `ist höchstens`, `beträgt höchstens` | Zahlen |
  | `*A* ist größer als *B*` | `übersteigt` | Zahlen |
  | `*A* ist kleiner als *B*` | `unterschreitet` | Zahlen |
  | `*A* liegt nicht vor *B*` | `ist nach oder gleich`, `liegt nach oder auf` | Daten |
  | `*A* liegt nicht nach *B*` | `ist vor oder gleich`, `liegt vor oder auf` | Daten |
  | `*A* ist nach *B*` | `liegt nach` | Daten |
  | `*A* ist vor *B*` | `liegt vor` | Daten |
  | `*A* ist *N* Tage nach *B*` | `liegt *N* Tage nach` | Daten und Zahlen |
  | `*A* ist *N* Monate nach *B*` | `liegt *N* Monate nach` | Daten (Kalendermonate) |
  | `*A* ist bekannt` | | |
  | `*S* ist der Fall` | | ein Satz in einer Variablen |
  | `*A* ist in *L*` | `ist enthalten in` | A ist ein Element der Liste L |
  | `*T* beginnt mit *A*` | | Texte |
  | `das Minimum von *A* und *B* ist *C*` | | Zahlen |
  | `das Maximum von *A* und *B* ist *C*` | | Zahlen |
  | `*A* ist *B*` | `beträgt` | Gleichheit, Zuweisung |

- **Kalendermonate.** `*A* ist *N* Monate nach *B*`: Sind B und N bekannt, berechnet das
  System A. Es behält den Tag des Monats, wenn der spätere Monat ihn hat, sonst nimmt es
  den letzten Tag des Monats (31. August plus 6 Monate ist der 28. Februar). Sind beide
  Daten bekannt, ist N die Zahl der VOLLEN Monate dazwischen. Eine Frist schreibt man
  daher als Monate, nicht als „183 Tage“:
  ```le
  Eine Frist endet an einem Datum,
      wenn die Frist an einem ersten Datum beginnt
      und das Datum 6 Monate nach dem ersten Datum ist.
  ```
  Mit dem Fakt `F1 beginnt am 31.08.2026.` antwortet die Abfrage
  `welche Frist endet an welchem Datum` mit `F1 endet am 2027-02-28`.
- **`*S* ist der Fall`** beweist den Satz, den eine Variable enthält.
- **`min` und `max`** nehmen zwei Argumente in Klammern, durch ein Komma getrennt:
  `die Zahlung = min(der Betrag nach der Selbstbeteiligung, die Grenze)`. Sie sind
  Rechenfunktionen wie die anderen, daher dürfen ihre Argumente Rechenausdrücke,
  Funktionen (§2.4) und Konstanten (§2.3) sein, und eine darf in der anderen stehen:
  `P = min(max(R - die Selbstbeteiligung, 0), die Grenze)`. Ein Wort `min` oder `max`, auf
  das keine Klammer folgt, ist ein gewöhnliches Wort. Die Bedingungen
  `das Minimum von A und B ist C` und `das Maximum von A und B ist C` bedeuten dasselbe
  und bleiben gültig, aber LE für LPS kann sie nicht übersetzen: In einem Programm für
  LPS schreibt man `min` und `max`. Die Betragswendungen von §19.4 (`bis zu`,
  `abzüglich`, `der niedrigere der beiden`) werden als diese Funktionen geschrieben.

### 7.1 Daten und Datumsvergleiche
Logical English behandelt ein Datum als Wert eigener Art, wie eine Zahl oder einen Namen:
- **Schreibung:** `2026-03-02` oder, in Logischem Deutsch, `02.03.2026` (Tag.Monat.Jahr,
  §18.13). Das System erkennt ein Datum beim Lesen des Dokuments und bewahrt es intern
  als Term der Form `date(Jahr, Monat, Tag)` auf, etwa `date(2021, 10, 9)`.
- **Typsystem:** `Datum` ist ein gewöhnlicher Typ. Erklärt eine Vorlage eine Variable wie
  `*ein Datum*`, fügt das System den Typ den Typen des Programms hinzu (`le_type/1`, §13).
- **Vergleiche:** Die eingebauten Vorlagen vergleichen zwei Daten nach ihrer Lage in der
  Zeit:
  - `*A* liegt nach *B*` (auch `ist nach`; wird zu `le_gt`)
  - `*A* liegt vor *B*` (auch `ist vor`; wird zu `le_lt`)
  - `*A* liegt nicht vor *B*` (wird zu `le_ge`)
  - `*A* liegt nicht nach *B*` (wird zu `le_le`)

  Jede dieser Vorlagen wird zu einem der Standard-Vergleichsoperatoren von Prolog (`@>`,
  `@<`, `@>=`, `@=<`), die `date(J, M, T)`-Terme in der richtigen zeitlichen Reihenfolge
  vergleichen.
  ```le
  Ein Datum ist ein Stichtag,
      wenn das Datum nach 31.12.2025 liegt
      und das Datum vor 2027-01-01 liegt.
  ```
- **Antworten** zeigen ein Datum immer mit dem Jahr zuerst: `2027-02-28` (§18.14).

## 8. Taxonomie (Ontologie)
- **Ist-ein-Hierarchie:** `<Untertyp> ist ein <Obertyp>` oder `<Untertyp> ist eine <Obertyp>`
  (auch `ist von`), im Abschnitt `die Ontologie ist:`.
- **Beispiel:**
  ```le
  Die Ontologie ist:
      ein Student ist eine Person.
  ```
  Mit dem Szenariofakt `Clara ist ein Student.` nimmt die Typprüfung (§6.2) Clara auch
  in einer Leerstelle vom Typ `Person` an.

## 9. Ignorierbare Wörter
Beim Vergleich eines Satzes mit einer Vorlage übergeht das System einige Füllwörter,
damit man den Satz natürlich schreiben kann:
- die Artikel `ein`, `eine`, `einen`, `einem`, `einer`, `eines`, `der`, `die`, `das`,
  `den`, `dem`, `des`;
- die Hilfsverben `sind`, `war`, `waren`, `hat`, `haben`, `hatte`, `hatten`, `gewesen`,
  `worden`.

Das Wort `ist` gehört auf Deutsch nicht zu dieser Liste (im Englischen gehört `is` dazu).

## 10. Kommentare
- **Zeilenkommentare:** `%`
- **Blockkommentare:** `/* ... */`

Das Zeichen `#` ist kein Kommentar: Eine Zeile, die mit `#` beginnt, meldet das System
als unbekannten Abschnitt (`unknown_section`), und ein `#` am Ende einer Vorlage wird
Teil der Vorlage.

**Hinweise.** Ein Kommentar, der mit einem der Wörter `Copyright`, `©`, `(c)`,
`Urheberrecht`, `Lizenz`, `lizenziert unter`, `Haftungsausschluss` oder
`rechtlicher Hinweis` beginnt, ist ein **Hinweis** (Kategorie `notice` von
`i18n/keywords.csv`). Ein Hinweis reicht bis zur nächsten leeren Kommentarzeile und
wirkt nicht auf das Programm. Er nennt das Urheberrecht, die Lizenz oder einen
Haftungsausschluss:

```le
% Urheberrecht 2026 Beispiel GmbH.
% Lizenz: Apache 2.0.
%
```

Ein lesbares Dokument des Programms (**Datei → Als lesbares Dokument speichern…**) lässt
die gewöhnlichen Kommentare weg, weil sie private Notizen sein können, zeigt aber immer
die Hinweise. Siehe [Lesbare Dokumente](../guide/readable-documents.md).

## 11. Meta-Vorlagen
Eine Vorlage kann einen ganzen Satz als Argument nehmen.
- **Schlüsselwörter:** `dass`, `sagt`. Eine Vorlage mit `dass *ein Satz*` oder
  `sagt, dass *ein Satz*` ist eine Meta-Vorlage.
- **Beispiel:** `*ein Gesetz* sagt, dass *ein Satz*.` Als Bedingung, mit dem Verb am Ende
  im Satz nach `dass`:
  ```le
  Eine Person haftet,
      wenn das Gesetz sagt, dass die Person einen Schaden verursacht hat.
  ```
  Mit dem Szenariofakt `das Gesetz sagt, dass Dora den Kratzer verursacht hat.`
  antwortet die Abfrage `wer haftet` mit `Dora haftet`.
- **Es ist der Fall, dass:** Diese Wortgruppe (auch `gilt, dass`) leitet die Folge einer
  Allaussage ein oder setzt eine Aussage hinein.

Eine Erklärung zeigt den Satz nach `dass` in der Stellung der Vorlage, ohne Komma:
`Alice erklärt dass Harry ist der Vater von John` (§18.14).

## 12. Tests und Erwartungen
Ein Szenario kann die Antworten nennen, die eine Abfrage geben muss; der Testlauf prüft
sie.
- **Form:** `<Abfragename> erwartet die Antworten ["Antwort 1", "Antwort 2"] und Unbekannte ["Unbekannte 1"].`
  `und Unbekannte [...]` ist freiwillig, `die Antworten` ebenfalls.
- **Die Antworten, mit beliebigen Unbekannten:**
  `<Abfragename> erwartet die Antworten ["Antwort 1"] und beliebige Unbekannte.`
  Ohne `und Unbekannte [...]` sagt eine Erwartung auch, dass die Antworten von keiner
  Unbekannten abhängen. Mit `und beliebige Unbekannte` prüft der Test nur die Antworten.
- Die Erwartung nennt die Abfrage direkt, **ohne** das Wort `Abfrage` davor.
- **Umkehrabfragen** (§17.7) nennen ihre erwarteten kleinsten Änderungsmengen:
  `<Abfragename> erwartet die Änderungen [["hinzufügen: <Fakt>"], ["entfernen: <Fakt>"]].`
- **Wie man eine erwartete Antwort schreibt.** Genau so, wie die Antwort erscheint, mit
  den Eigenheiten von §18.14: das Datum mit dem Jahr zuerst, Zahlen ohne Tausenderpunkte
  und mit Dezimalkomma, ohne Komma vor `dass`. Eine erwartete Antwort mit
  Tausenderpunkten (`1.750.000`) besteht den Test nicht. Die Schreibung `von`/`vom` vor
  einer Zahl gleicht das System selbst an.
- **Wann die Tests laufen:** Der Testlauf (`runTests`, `runTestsFor/2`, im Editor
  **Sonstiges → Tests des Programms ausführen…**) führt alle Erwartungen aus. Auch die
  Prüfung beim Laden eines Programms führt sie aus, in begrenzter Zeit (die
  Prolog-Einstellung `le_verify_tests_seconds`, standardmäßig 5 Sekunden); die Tests, die
  nicht laufen konnten, meldet sie einmal als Warnung `tests_not_run`.
- **Zahlen mit Nachkommastellen.** Hat eine erwartete Zahl Nachkommastellen, besteht eine
  Antwort, deren Zahl auf diese Stellenzahl gerundet gleich ist:
  `"Bob hat eine Gesamtvergütung von 100000,50"` besteht, wenn die Antwort 100000,5 ist.
  Eine ganze Zahl (`2398`) vergleicht das System genau.
**Beispiel.** Das Szenario `alice` des Staatsangehörigkeitsbeispiels:

<!-- from: examples/de/staatsangehoerigkeit.le lines 45-50 -->
```le
Szenario alice ist:
    John wurde am 09.10.2021 im Vereinigten Königreich geboren.
    Der 09.10.2021 liegt nach dem Inkrafttreten der maßgeblichen Regelung.
    Alice ist die Mutter von John.
    Alice besitzt ab dem 09.10.2021 die britische Staatsangehörigkeit.
    eins erwartet die Antworten ["John erwirbt zum 2021-10-09 die britische Staatsangehörigkeit"].
```
Ein Szenario, in dem die Abfrage nichts beweisen darf, erwartet `die Antworten []`. Eine
Erwartung mit Unbekannten:
```le
    steuer erwartet die Antworten ["Bob zahlt in Frankreich Steuern"] und Unbekannte ["Bob ist in Frankreich ansässig"].
```

## 13. Systemprädikate
Logical English hat eingebaute Prädikate, also benannte Beziehungen, die das System selbst
definiert. Ein Programm verwendet sie mit `prolog` (§15.6); damit kann es auch Fragen über
sich selbst stellen. Ihre Namen sind in allen Sprachen dieselben.

- **`le_my_kb(KB)`**: der Name der laufenden Wissensbasis.
- **`le_my_id(ID)`**: der Bezeichner der Regel oder des Fakts, die das System verwendet.
- **`le_type(Type)`**: wahr, wenn `Type` ein Typ ist, den die Ontologie oder die Vorlagen
  definieren.
- **`is_a(Subtype, Supertype)`**: wahr, wenn `Subtype` in der Taxonomie unter
  `Supertype` steht.
- **`le_source_element(RuleID, Designator, Goal)`**: welche Bedingung einer
  nummerierten Regel ein Bezeichner (etwa `1.1.a`) meint.
- **`le_source_section(SectionName, RuleID)`**: der Abschnitt jeder Regel (§3.1).
- **`le_source_info(Ref, Start, End, ID)`**: die Stelle in der Quelldatei (erstes und
  letztes Zeichen) und der Bezeichner der Regel oder des Fakts.
- **`le_issue(Severity, Type, Description, Fix, Start, End)`**: ein Problem, das das
  System beim Lesen oder Prüfen gefunden hat, ein Fehler oder eine Warnung. Die Texte
  `Description` und `Fix` sind in der Sprache des Programms.
- **`le_dict(dict(FunctorArgs, NamedTypes, WordsAndVars))`**: eine Vorlage in der internen
  Form des Systems.
- **`le_kb(Name)`**: der Name, den die Quelle der Wissensbasis gibt.
- **`scenario(Name, Facts)`**: die Fakten eines benannten Szenarios.
- **`query_info(Name, Goal, Items)`**: die Daten des Systems über eine benannte Abfrage.
- **`le_expected(QueryName, ScenarioName, ExpectedAnswers)`**: die Antworten, die eine
  Abfrage in einem Szenario geben muss.
- **`ontology(Content)`**: der Abschnitt der Ontologie, wie er geschrieben ist.

## 14. Eingebundene Ressourcen
Ein Programm kann andere LE-Programme mit der Überschrift `enthält diese Ressourcen:`
einbinden.
- **Form:**
  ```le
  Die Wissensbasis Faelle enthält diese Ressourcen:
      regeln.
  ```
  Mehrere Ressourcen werden durch Kommas getrennt; der Punkt steht nach der letzten.
- **Ressourcen:** Eine Ressource ist ein Dateipfad relativ zum Programm (etwa `regeln`)
  oder eine Webadresse (`https://le2.logicalcontracts.com/source/royal_family`). Die
  Endung `.le` darf fehlen.
- **Wirkung:** Das System fügt die Regeln, Fakten, Vorlagen und die Ontologie der
  Ressource der einbindenden Wissensbasis hinzu und verwendet sie beim Beantworten einer
  Abfrage. Die Szenarien und Abfragen einer Ressource übergeht es; dafür gibt es
  `enthält diese Szenarien:` (§14.3).
- **Sprache der Ressource:** Eine Ressource wird in der Sprache des einbindenden
  Programms gelesen. **Nicht verfügbar in Logischem Deutsch:** das Einbinden einer
  englischen Ressource. `temporal` in einem deutschen Programm führt zum Fehler
  `unknown_section` an der ersten Zeile der Bibliothek („Unbekannter oder fehlerhafter
  Abschnitt, der beginnt mit: the knowledge base …“), und die Vorlagen der Ressource
  fehlen. Eine eingebundene Ressource muss also selbst in Logischem Deutsch geschrieben
  sein.
- **Verkettung:** Eine Ressource kann weitere Ressourcen einbinden, bis zu einer
  Kettenlänge, die die Prolog-Einstellung `le_include_max_depth` begrenzt (standardmäßig
  5). Wird eine Ressource zweimal eingebunden oder bilden die Einbindungen einen Kreis,
  bemerkt das System es und überspringt die Ressource. Den Pfad jeder Ressource sucht es
  **relativ zur Datei, die sie einbindet**, also zu deren Ordner auf dem Rechner oder im
  Web.
- **Beschränkung lokaler Pfade:** Eine Datei auf demselben Rechner darf man nur einbinden,
  wenn sie unter dem Ordner der einbindenden Datei liegt, oder wenn sie eine Datei ist,
  die alle Benutzer des Servers lesen dürfen (`restricted_paths`). Für eine Ressource
  unter einer `http(s)`-Adresse auf einem anderen Rechner gilt die Beschränkung nicht.
- **Stellen in der Quelle:** Jede eingebundene `.le`-Ressource hat einen eigenen Bereich
  von Zeichenpositionen (`le_grammar:resource_offset_unit/1`, `le_kbs:resource_base/2`),
  so dass das System Regeln, Bedingungen, Probleme und Herkunftsnotizen einer Ressource
  nie mit denen des einbindenden Dokuments verwechselt. Für einen Schritt einer
  Erklärung, einen Knoten des Graphen und **Definition anzeigen** öffnet der Editor die
  Ressource an der richtigen Zeile in einem neuen Tab. Die Probleme einer Ressource zeigt
  der Editor am Abschnitt `enthält diese Ressourcen:`; eine Meldung nennt Datei und
  Zeile, `(temporal.le, line 1)`.

### 14.1 Prolog-Ressourcen (`.pl`)
Eine Ressource, deren Name auf `.pl` endet (eine Datei oder eine Webadresse), ist eine
**Prolog-Ressource**. Sie gibt einer Wissensbasis eine Datei mit Prolog-Fakten und
-Prädikaten, etwa eine große Nachschlagetabelle. Das Programm verwendet die Datei über
eine *dünne Schicht*: wenige Vorlagen und Regeln, deren Bedingungen `prolog`-Ziele sind
(§15.6). Das Hauptprogramm bindet die Schicht ein, die Schicht bindet die `.pl`-Datei ein.
- **Das System speichert die Klauseln der Datei nur; es führt die Datei nie aus** (kein
  `consult`). Es legt die Klauseln in einem eigenen Modul ab, dessen Name aus dem Inhalt
  der Datei gebildet ist, und eine Sitzung importiert dieses Modul. Beim Laden befolgt das
  System nur drei Direktiven: `dynamic/1`, `discontiguous/1` und
  `use_module(library(...))`. Eine Direktive `:- module(...)` entfernt es mit einer
  Warnung und lädt die folgenden Klauseln; alle anderen Direktiven überspringt es mit
  einer Warnung. Eine `.pl`-Datei aus fremder Quelle kann also keinen Code ausführen, nur
  weil ein Programm sie einbindet.
- **Sicherheit während einer Abfrage:** `library(sandbox)` prüft jedes Ziel einer
  `prolog`-Bedingung, bevor es läuft. Die Prädikate von LE selbst dürfen laufen, weil sie
  nur lesen. Eine Installation, die ihren Programmen vertraut, schaltet die Prüfung mit
  der Prolog-Einstellung `le_sandbox_prolog` (Wert `false`) ab.
- **Einmal laden:** Das System lädt eine `.pl`-Datei neu, wenn sich ihr Änderungsdatum
  ändert, und holt eine `.pl`-Datei unter einer Webadresse einmal pro Lauf des Servers.
- Ein englisches Beispiel ist `examples/moreExamples/language/includes/prolog_resources/`
  (Postleitzahlen: Hauptprogramm → dünne Schicht → Fakten in `.pl`). Die `.pl`-Datei ist
  sprachunabhängig; nur die Schicht muss in der Sprache des Programms geschrieben sein.

### 14.2 Mitgelieferte Bibliotheken (`lib/`)
Eine Bibliothek ist eine gewöhnliche LE-Ressource in `lib/`, die das System in den Ordner
des einbindenden Programms kopiert. **Nicht verfügbar in Logischem Deutsch:** Die
Bibliotheken sind in englischer Sprache geschrieben, und ein deutsches Programm kann sie
nicht einbinden (§14). Die englische Referenz beschreibt sie:
- `lib/temporal.le` (+ `temporal.pl`): Daten, Zeiträume, Lebensalter, Kalendermonate,
  Zeitdauern nach ISO 8601, Zeitpunkte mit Uhrzeit und Sperrzeiten von Bitcoin;
- `lib/text.le` (+ `text.pl`): Texte verbinden, zerlegen und durchsuchen;
- `lib/maths.le` (+ `maths.pl`): die Potenz;
- `lib/feel.le` (+ `feel.pl`): die eingebauten Funktionen von FEEL, der Ausdruckssprache
  von DMN;
- `lib/lists.le` (+ `lists.pl`): Listen Element für Element aufbauen;
- `lib/deontic.le`: Pflichten, Erlaubnisse und Verbote;
- `lib/lomo.le` (+ `lomo.pl`): die Wörter und die Bedeutung von LOMO, der Legal
  Obligation Metadata Ontology der europäischen Institutionen.

Ein deutsches Programm erreicht die Prädikate der `.pl`-Dateien dieser Bibliotheken über
eine eigene dünne Schicht in Logischem Deutsch (§14.1, §15.6).

### 14.3 Szenarien aus anderen Dateien (`enthält diese Szenarien:`)
Ein Programm kann seine Szenarien und Abfragen aus einer anderen Datei holen, mit der
Überschrift `enthält diese Szenarien:`.
- **Form:**
  ```le
  Die Wissensbasis Haupt enthält diese Ressourcen:
      regeln.

  Die Wissensbasis Haupt enthält diese Szenarien:
      faelle.
  ```
- **Dateinamen:** wie bei `enthält diese Ressourcen:` (§14), mit denselben Pfaden, derselben
  Kettenlänge, derselben Beschränkung lokaler Pfade und derselben Endung `.le`.
- **Wirkung:** Das System liest jede Datei ganz. Es behält ihre Szenarien und Abfragen mit
  ihren Erwartungen, und alles, was `enthält diese Ressourcen:` behält: Regeln, Fakten,
  Vorlagen und Ontologie.
- **Eine Szenariodatei kann die Regeln einbinden, die sie testet.** Dann lässt sie sich
  auch allein öffnen und ausführen. Bindet das Programm dieselben Regeln ein, liest das
  System sie nur einmal.
- **Die Szenarien einer Ressource werden nicht eingebunden.** Bindet die Szenariodatei
  eine Ressource ein, übergeht das System deren Szenarien und Abfragen.
- **Reihenfolge:** zuerst die Szenarien des Programms, dann die eingebundenen. Ein Lauf
  ohne gewähltes Szenario verwendet das erste.
- **Namen müssen verschieden sein.** Haben zwei Szenarien oder zwei Abfragen denselben
  Namen, zeigt das System einen Fehler (`included_case_clash`) an der Zeile
  `enthält diese Szenarien:`, mit beiden Fundstellen.
- **Tests:** Die Tests der eingebundenen Szenarien laufen mit denen des Programms. Die
  Testsuite (`runTests`) führt eine Szenariodatei nur über das Programm aus, das sie
  einbindet.
- **Der Editor:** Die Liste der Szenarien zeigt die eingebundenen. **Definition anzeigen**
  auf einem Dateinamen öffnet die Datei.
- Englische Beispiele sind in `examples/moreExamples/language/includes/scenarios/`.

### 14.4 Drei Arten, den Text einer anderen Datei zu nutzen

| | `enthält diese Ressourcen:` | `erweitert` | Begleitdatei `.lps` |
|---|---|---|---|
| Wo verfügbar | Einfaches LE und LE für LPS. | LE für LPS; einfaches LE liest die Zeile, aber nur die LPS-Prüfungen verwenden sie. | Nur LPS2. |
| Wie ein Dokument sie anfordert | Ein Abschnitt vor der Wissensbasis. | `die Wissensbasis X erweitert B.` | Gar nicht: LPS2 verwendet `foo.lps` mit `foo.le`, weil die Dateien gleich heißen. |
| Wo die Software ist | LE2 `le_kbs.pl`, `fetch_resources/3`. | LE2 `le_kbs.pl`, `fetch_base/4`; die Prüfungen in `le_lps.pl`. | LPS2 `src/edges/lps_le.pl`. |
| Was das Dokument erhält | Vorlagen, Regeln, Ontologie und die Ressourcen der Datei; für LPS auch die Sätze mit `anfangs` und die Einstellungen. | Nur die Vereinbarung: Vorlagen, Gesetze, Integritätsbedingungen und zeitlose Regeln. | LPS- und Prolog-Klauseln. |
| Was es nicht erhält | Szenarien und Abfragen. | Szenarien, Abfragen, Sätze mit `anfangs`, Einstellungen. | — |
| Besonderes | Eine `.pl`-Ressource gibt `prolog`-Zielen Prolog-Klauseln (§14.1); nur der LE2-Beweiser verwendet sie. | `diese Kausalregel ersetzt die Kausalregel L von B.` und die Warnungen `lps_replaces` und `lps_extends_clash`. | — |

`enthält diese Szenarien:` (§14.3) ist eine vierte Art. Sie erhält alles, was
`enthält diese Ressourcen:` erhält, und dazu die Szenarien und Abfragen.

### 14.5 Der Faktenhintergrund: `der Faktenhintergrund enthält diese Ressourcen:`
Ein Text verwendet oft nicht die Wörter der Regeln: Ein Angebot nennt ein „Tee Shirt“, die
Regeln sagen „die Art des Kleidungsstücks ist T-Shirt“. Ein **Faktenhintergrund** ist das
Wissen, das die beiden Wortschätze verbindet. Das System verwendet ihn nur, wenn es Fakten
aus einem Text liest.

**Form.**
```le
Der Faktenhintergrund enthält diese Ressourcen:
    woerter.
```
- Der Abschnitt steht vor dem Abschnitt der Vorlagen. Steht er danach, liest das System
  ihn als eine weitere Vorlage (Warnung `unused_template`).
- Jeder Name ist ein gewöhnliches LE-Programm, ein **Hintergrundprogramm**, das sich
  allein öffnen, prüfen und testen lässt.
- Ein Programm erhält den Faktenhintergrund, den es nennt, und die Faktenhintergründe,
  die seine eingebundenen Programme nennen.

**Was das System damit tut.**
- **Das System schließt nicht mit einem Hintergrundprogramm.** Abfragen, Tests, Ansichten
  und Exporte geben dasselbe Ergebnis wie ohne den Abschnitt.
- **Auf Deutsch schreiben…** (im Szenario-Editor), der Assistent des Editors und die
  Werkzeuge für andere Assistenten verwenden den Faktenhintergrund so: Ein Sprachmodell
  schreibt die Fakten des Textes in den Szenariovorlagen des Programms und das, was der
  Text sagt, in den **notierten Vorlagen** des Hintergrunds; dann führt das System jedes
  Hintergrundprogramm auf diesen Fakten aus und gibt nur Fakten der Szenariovorlagen des
  Programms zurück.

**Die drei Arten von Vorlagen eines Hintergrundprogramms.**

| Art | Was sie ist | Beispiel |
|---|---|---|
| Notierte Vorlage | Was ein Leser aus einem Text schreiben kann; im Hintergrundprogramm mit `; undefiniert` markiert. | `*ein Ding* heißt *ein Name*; undefiniert.` |
| Eigenes Wissen | Fakten und Regeln des Hintergrunds. | `*ein Name* ist ein Wort für die Art *eine Art*.` |
| Gemeinsame Vorlage | Eine Vorlage des Hauptprogramms, mit denselben Wörtern; die Hintergrundregeln folgern sie. | `die Art von *einem Kleidungsstück* ist *eine Art*.` |

Die Werte eines notierten Fakts vergleicht das System in Kleinbuchstaben; die Wörter
eines Hintergrundprogramms schreibt man daher klein: `"tee shirt" ist ein Wort für die
Art T-Shirt.`

Jeder Fakt, den ein Hintergrundprogramm liefert, trägt die Herkunftsangaben von §17.1:
`gemäß` nennt das Hintergrundprogramm, `weil` die Regel, `vergleiche` die Textstelle.
Regeln, die immer gelten (Brücken), und Regeln, die gelten, wenn der Text nichts anderes
sagt (Vermutungen), haben dieselbe Syntax; Vermutungen gehören in ein eigenes
Hintergrundprogramm. Widersprechen sich Fakten, ist ein Fakt des Textes stärker als ein
Fakt einer Hintergrundregel, und zwei verschiedene Werte einer Vorlage mit einem Wert
werden zu Alternativen, aus denen das System mehrere Szenarien bildet.

Das System liest und prüft den Abschnitt (die Warnungen unten erscheinen auf Deutsch),
und ein Hintergrundprogramm in Logischem Deutsch lässt sich laden und testen. Auch der
Leseschritt funktioniert auf Deutsch: Er schickt die notierten Fakten unter einer
deutschen Szenarioüberschrift (`Szenario … ist:`) durch die Hintergrundprogramme
(`die Art von Artikel1 ist Hemd, gemäß Hinter, …`). Die vollständigen Beispiele sind
englisch, in `examples/moreExamples/language/includes/facts_background/`.

**Die Prüfung** zeigt diese Warnungen an der Zeile des Abschnitts:

| Warnung | Bedeutung |
|---|---|
| `background_missing` | Das System findet oder lädt ein Hintergrundprogramm nicht. |
| `background_decides` | Eine Hintergrundregel folgert eine Vorlage, die die Regeln des Programms folgern, etwa eine Tarifposition. Ein Hintergrund darf die Antwort nicht entscheiden. |
| `background_unread_value` | Eine Hintergrundregel folgert einen Wert, den keine Regel des Programms liest. |
| `background_unused_noted` | Keine Regel des Hintergrunds liest eine notierte Vorlage. |
| `background_shares_nothing` | Der Hintergrund folgert keine Vorlage des Programms. |
| `background_without_source` | Eine Hintergrundregel hat keine Quelle (`mit Quellenangabe`). |

### 14.6 Veröffentlichte Ontologien (`examples/ontologies/`)
Eine **Ontologie** ist eine veröffentlichte Tabelle von Wörtern und ihren Verbindungen,
vor allem „ist eine Art von“. LE2 enthält WordNet (Open English WordNet 2025,
https://en-word.net, Lizenz Creative Commons Attribution 4.0) mit der Ontologieschicht
`examples/ontologies/wordnet.le`, deren Modul `le_ontology.pl` ist. **Nicht verfügbar in
Logischem Deutsch:** WordNet ist ein Wörterbuch des Englischen, und die Schicht ist ein
englisches Programm, das ein deutsches Programm nicht einbinden kann (§14). Die englische
Referenz beschreibt die Vorlagen, das Herunterladen und den Zwischenspeicher. Die
Prädikate von `le_ontology.pl` lesen nur Tabellen; eine `prolog`-Bedingung darf sie
aufrufen (§15.6).

## 15. LE-Erweiterungen
Dieser Abschnitt betrifft Sprachmittel außerhalb des bisher beschriebenen Kerns. Drei
davon gehören zum Kern von LE und sind hier beschrieben: Regeln mit `nur wenn` (§15.1),
Regelbezeichnungen mit Herkunft (§15.5) und eingebettete `prolog`-Ziele (§15.6). Die
übrigen, nämlich Relativsätze mit `welcher` (§15.2), `es sei denn` innerhalb der
Bedingungen (§15.3), gruppierte Alternativen (§15.4), nummerierte Regelrümpfe (§15.5)
und die präpositionale Verkettung (§15.7), brauchen das proprietäre Modul
`le_extensions.pl`, das dort installiert ist, wo Logical English als gehosteter Dienst
läuft. [LE Extensions](extensions.md) beschreibt sie auf Englisch, mit denselben
Abschnittsnummern. Ihre deutschen Schlüsselwörter stehen in `i18n/keywords.csv`
(`eine der folgenden Bedingungen`, `alle folgenden Bedingungen` …); in Logischem Deutsch
sind sie nicht geprüft.

### 15.1 Regeln mit `nur wenn` (notwendige Bedingungen)
`Kopf, nur wenn Rumpf.` (auch `nur falls`) sagt, dass der Rumpf eine **notwendige**
Bedingung für den Kopf ist: die Regel in umgekehrter Richtung gelesen. Das System macht
aus dem Satz die Regel *„Gegenteil des Kopfes, wenn es nicht der Fall ist, dass Rumpf“*:
- Erklärt die Vorlage des Kopfes eine Form mit `; Gegenteil:`, folgert die abgeleitete
  Regel diese Form; das Programm kann dann direkt `ich werde Beatrix nicht heiraten`
  sagen, wenn eine Bedingung fehlt.
- Ohne erklärtes Gegenteil ist die Schlussfolgerung die einfache Verneinung des Kopfes.
```le
Die Vorlagen sind:
ich werde *eine Frau* heiraten; Gegenteil: ich werde *eine Frau* nicht heiraten.
ich liebe *eine Frau*.

Die Wissensbasis Test enthält:

ich werde eine Frau heiraten, wenn die Frau Alice ist.
ich werde eine Frau heiraten, nur wenn ich die Frau liebe.
```
Die erste Regel nennt eine hinreichende, die zweite eine notwendige Bedingung. Die
Abfrage `ich werde Beatrix nicht heiraten` antwortet `ich werde Beatrix nicht heiraten`.
Weil `nicht` hier zu den Wörtern der Vorlage gehört, liest das System es nicht als
Verneinung (§18.5). Ein englisches Beispiel ist
`examples/moreExamples/language/negation/only_if.le`.

### 15.5 Regelbezeichnungen und Herkunft
Eine Regel kann eine Bezeichnung haben: `Regel <Name>: Kopf, wenn …`. Die Bezeichnung
wird zum Bezeichner der Regel, den `le_source_element/3` und `le_source_info/4` zeigen
(§13). Eine Bezeichnung kann auch die Herkunft der Regel nennen; das gehört zum Kern von
LE. Die Bezeichnung nennt ein Dokument und, wenn möglich, eine Stelle darin:
```le
Regel zoll_hinweis mit Quellenangabe Zolltarif Kapitel 39,
        vergleiche "Waren des Haushalts":
Ein Antrag betrifft einen Schaden,
    wenn der Schaden plötzlich eingetreten ist.
```
Man schreibt `mit Quellenangabe <Dokument>` (auch `mit Herkunft`). Das Dokument ist ein
Name oder ein Text in Anführungszeichen, etwa eine Webadresse. Nach dem Dokument kann
`bei <Fundstelle>` (auch `unter`) stehen, oder `, vergleiche "<Textstelle>"` (auch
`siehe`), ein Zitat aus dem Dokument (§17.1). Das System nimmt hier auch die
Herkunftsangaben eines Fakts an (`gemäß`, `wie angegeben in`, `weil`). Es hält die
Herkunft als `le_rule_provenance(ID, Prov)` fest. Die Herkunft ändert den Beweis nicht;
Erklärungen und Editor zeigen sie (§17.1.4). Die Überschrift einer Entscheidungstabelle
nimmt denselben Zusatz an: `die Tabelle gewebe ist, mit erstem Treffer, mit Quellenangabe
Zolltarif:`. Das System hält ihn mit dem Bezeichner der Tabelle fest, `table_<Name>`.

Eine Bezeichnung braucht eine Regel: Ein Fakt mit Bezeichnung wird abgelehnt. Die
Bezeichnung endet mit `:`.

### 15.6 Eingebettete Prolog-Ziele
Eine Bedingung der Form `prolog <Ziel>` führt ein Ziel aus, das direkt in Prolog
geschrieben ist. Mehrere Ziele stehen in Klammern: `prolog (g1, g2)`. Im Ziel schreibt
man eine LE-Variable als Wortgruppe mit bestimmtem Artikel (`der Text`, `die Zahl`), als
`*ein Name*` oder als Kürzel aus Großbuchstaben; die Variable erhält dann den Wert, den das
Ziel für sie findet. Solche Ziele verwenden oft die eingebauten Prädikate von §13; auch
eine Prolog-Ressource (§14.1) wird so verwendet:
```le
die Länge der Beschreibung von einem Gegenstand ist eine Zahl,
    wenn die Beschreibung von dem Gegenstand ein Text ist
    und prolog string_length(der Text, die Zahl).
```
Mit dem Fakt `die Beschreibung von y ist "eine reife Banane".` antwortet die Abfrage
`die Länge der Beschreibung von welchem Gegenstand ist welche Zahl` unter anderem mit
`die Länge der Beschreibung von y ist 17`.
- **Sicherheit:** `library(sandbox)` prüft jedes `prolog`-Ziel, bevor es läuft (§14.1);
  lehnt die Prüfung ein Ziel ab, hält die Abfrage mit einem Fehler an.
- **Erklärungen** zeigen das Ziel als eingebauten Schritt. Die anderen Ziele führen ein
  solches Ziel nicht aus; s(CASP) meldet es als nicht unterstützt
  ([scasp.md](scasp.md)).
- **Aufbewahrte Antworten:** Die Prüfung meldet eine gemerkte Vorlage (§2.5), deren Regeln
  ein `prolog`-Ziel verwenden (`memorable_calls_prolog`).

Englische Beispiele: `examples/moreExamples/language/prolog/prolog_call.le`,
`language/includes/prolog_resources/` und `language/rules/rule_id_test.le`.

## 16. LE menschlich schreiben
Juristen und andere Fachleute lesen LE-Programme öfter, als sie sie schreiben. Diese
Hinweise verwenden die Sprachmittel oben, damit ein Programm gewöhnlichem Text nahe
bleibt:

- **`nur wenn` für notwendige Bedingungen.** Steht in den Bedingungen einer Police „wir
  zahlen nur, wenn die Prämie gezahlt wurde“, schreibt man genau das und erklärt die
  natürliche Form mit `; Gegenteil:`, damit die abgeleitete negative Schlussfolgerung die
  Worte des Textes hat (`wir werden nicht zahlen …`).
- **Präpositionale Zusätze für eine Kette in einem Satz** (§2.2), statt dreier Sätze, die
  das Subjekt wiederholen.
- **`es sei denn` für Ausnahmen.** Nennt der Text eine Bedingung als Ausnahme, liest sich
  `es sei denn, die Erklärung wird rechtzeitig widerrufen` viel leichter als
  `und es ist nicht der Fall, dass die Erklärung rechtzeitig widerrufen wird`.
- **`nicht` statt der langen Verneinung**, wo der Satz es erlaubt:
  `und das Wesen nicht raucht` (§18.5).
- **Die Gliederung der Quelle übernehmen:** Jede Regel mit `Regel <Bezeichnung>:` nach
  der Vorschrift benennen, die sie umsetzt; Regeln mit `Abschnitt … ist:` oder der
  Überschrift der Anhänge gruppieren; die Vorschrift in einem `%`-Kommentar zitieren.
- **Synonyme erklären** (`; Synonym`), damit ein Fakt, ein Szenario und eine Abfrage je die
  natürlichsten Worte verwenden können.
- **Die Wörter der Vorlagen nahe am Quelltext halten.** Die ignorierbaren Wörter (§9)
  tragen die Grammatik. Mehrere kurze Vorlagen sind besser als eine, die einen ganzen
  Satz lang ist und die Logik in sich versteckt.
- **Sagen, woher das Programm jede Aussage kennt:** `; annehmbar` für eine Sache des
  fachlichen Urteils, `; beurteilt` für die Entscheidung eines Menschen, `; undefiniert`
  für die Daten eines Falls.
- **Individuen sprechende Namen geben**, ohne Artikel, wo die Leerstelle im Genitiv steht
  (`Posten 74`, `Frau Adler`, `Vereinigtes Königreich` in einer festen Form). Diese Namen
  erscheinen genau so in Antworten und Erklärungen.

## 17. Konstrukte für regulatorische Entscheidungen
Dieser Abschnitt betrifft Programme, die geschriebene Regeln auf festgehaltene Fälle
anwenden. Ein solches Programm hat die Gestalt einer behördlichen oder gerichtlichen
Entscheidung: Ist die Vorschrift anwendbar? Wie lautet die Antwort auf die eine
streitige Frage? Was folgt daraus? Jeder Fakt hat eine Quelle, und ein Mensch entscheidet
die streitige Frage. Die englischen Beispiele sind in `examples/regulatory/`;
`eu261_integration.le` verwendet alle diese Konstrukte zusammen. Zwei größere Anwendungen
sind dort ebenfalls, `customs/` (Einreihung von Waren in den Zolltarif) und `medicare/`
(Kostenübernahme für medizinische Hilfsmittel); sie werden „wie besehen“ und nicht als
Beratung bereitgestellt.

### 17.1 Herkunftsangaben und beurteilte Vorlagen
Die **Herkunft** eines Fakts sagt, woher er stammt: wer ihn feststellt, in welchem
Dokument und warum.

| Unterabschnitt | Konstrukt |
|---|---|
| 17.1.1 | `<Fakt>, gemäß …, wie angegeben in … bei …, weil "…", vergleiche "…"` |
| 17.1.2 | `Szenario <Name> ist, wie angegeben in <Dokument>:` |
| 17.1.3 | `die Fakten des Szenarios erfordern eine Quellenangabe.` |
| 17.1.4 | `<Dokument> ist veröffentlicht unter "<Adresse>"` und `der Text von <Dokument> ist unter "<Adresse>"` |
| 17.1.5 | `<Vorlage>; beurteilt.` |
| 17.1.6 | Die Werte, auf die die Regeln eine Leerstelle prüfen, und die Warnung `unread_value` |

#### 17.1.1 Angaben nach einem Fakt: `gemäß`, `wie angegeben in`, `weil`, `vergleiche`
**Form.**
```
<Fakt>, <Angabe>, <Angabe>, … .
```
Eine **Herkunftsangabe** ist eine der vier Formen der Tabelle. Jede steht nach einem
Komma, in beliebiger Reihenfolge. Ein Fakt eines Szenarios und ein Fakt der Wissensbasis
können Herkunftsangaben haben.

| Angabe | Synonyme | Bedeutung |
|---|---|---|
| `gemäß <Quelle>` | `laut` | Wer den Fakt feststellt: eine Partei, ein Zeuge, eine Dokumentart, ein Dienst, ein Gericht. `<Quelle>` ist eine gewöhnliche Konstante. |
| `wie angegeben in <Dokument> bei <Fundstelle>` | `wie festgestellt in`; `unter` statt `bei` | Wo der Fakt geschrieben steht. `bei <Fundstelle>` ist freiwillig. |
| `weil "<Text>"` | `denn`, `da` | Der Grund für den Fakt. |
| `vergleiche "<Textstelle>"` | `siehe` | Ein Zitat der Stelle des Dokuments, die den Fakt feststellt: aus dem Dokument von `wie angegeben in` oder aus dem Standarddokument des Szenarios (17.1.2). |

- Die Angaben können auf der Zeile des Fakts beginnen oder auf der nächsten; im zweiten
  Fall endet die Zeile des Fakts mit dem Komma.
- Ein Komma, auf das *kein* Schlüsselwort einer Angabe folgt, bleibt Teil des Fakts.
- Hat ein Fakt kein `gemäß`, ist seine Quelle sein Dokument.
- Die Quelle ist eine Konstante: `gemäß dem Zollamt` und `gemäß Zollamt` sind zwei
  verschiedene Quellen. Wo eine Quelle auch in einem anderen Satz steht (§17.5), schreibt
  man sie ohne Artikel.

**Bedeutung.** Die Angaben **ändern den Beweis nicht**: Ein Fakt mit Angaben wirkt auf
die Antworten wie derselbe Fakt ohne sie. Das System bewahrt die Angaben mit dem Fakt auf,
und eine **Erklärung** zeigt einen bewiesenen Fakt mit seinen Angaben. (Für Programmierer:
Die Prolog-Form ist `le_provenance(Fact, Source, Document, Locator, Rationale)`, mit `none`
für einen Teil, den der Fakt nicht nennt.)

**Beispiel.**
```le
Szenario entschieden ist:
    Posten 74 ist eingeführt, wie angegeben in der Zollanmeldung bei Feld 2.
    der Verwendungszweck von Posten 74 ist Haushaltsgebrauch,
        gemäß dem Zollamt, wie angegeben in Bescheid Z-17 bei Seite 3,
        weil "der Posten wird in der Küche verwendet".
```
Eine Erklärung, die den zweiten Fakt verwendet, zeigt
`der Verwendungszweck Posten 74 ist Haushaltsgebrauch, gemäß dem Zollamt, wie angegeben in Bescheid Z-17 bei Seite 3, weil "der Posten wird in der Küche verwendet"`
(ohne `von`, §18.14).

#### 17.1.2 Das Standarddokument eines Szenarios: `Szenario <Name> ist, wie angegeben in <Dokument>:`
**Form.**
```
Szenario <Name> ist, wie angegeben in <Dokument>:
```
**Bedeutung.** `<Dokument>` ist das **Standarddokument** des Szenarios:
- Ein Fakt ohne Angaben hat das Standarddokument.
- Ein Fakt, dessen Angaben kein Dokument nennen (`vergleiche`, `gemäß`, `weil`), hat das
  Standarddokument.
- Ein Fakt mit eigenem `wie angegeben in` hat sein eigenes Dokument.

**Beispiel.** Meist stammen alle Fakten eines Szenarios aus einem Dokument. Die Überschrift
nennt es einmal, und jeder Fakt verweist nur auf seine Textstelle:
```le
Szenario urteil ist, wie angegeben in Urteil 12/2026:
    Posten 74 ist eingeführt, vergleiche "der Posten wurde eingeführt".
    der Verwendungszweck von Posten 74 ist Industriegebrauch, gemäß dem Gericht.
```

#### 17.1.3 Pflicht zur Quellenangabe: `die Fakten des Szenarios erfordern eine Quellenangabe.`
**Form.** `die Fakten des Szenarios erfordern eine Quellenangabe.` (auch
`die Tatsachen des Sachverhalts erfordern eine Quellenangabe.`). Die Aussage betrifft das
ganze Programm und steht nach der Zeile mit der Zielsprache.

**Bedeutung.** Jeder Szenariofakt ohne Angabe führt zur Warnung `fact_without_provenance`.
Ein Fakt in einem Szenario mit Standarddokument (17.1.2) hat eine Angabe. Die Antworten
ändern sich nicht.

#### 17.1.4 Wo ein Dokument liegt: `ist veröffentlicht unter` und `der Text von … ist unter`
**Form.** Ein Dokument, das ein Fakt zitiert, ist eine gewöhnliche Konstante
(`Bescheid Z-17`) oder ein Text in Anführungszeichen, etwa eine Webadresse. Zwei
eingebaute Vorlagen nennen den Ort eines Dokuments:
```
<Dokument> ist veröffentlicht unter "<Adresse>".
der Text von <Dokument> ist unter "<Adresse>".
```
**Bedeutung.**
- `ist veröffentlicht unter` nennt die Seite, die ein Leser öffnet.
- `der Text von … ist unter` nennt den reinen Text des Dokuments: eine Datei im Ordner
  des Programms oder eine Webadresse. Das System sucht die Datei nur im Ordner des
  Programms. Unter einer Webadresse nimmt es das Feld `text` einer Antwort in JSON (einem
  üblichen Datenformat zwischen Programmen), bei einer Webseite deren Text; eine
  PDF-Datei kann es nicht verwenden.
- Die beiden Fakten brauchen keine eigene Herkunft.

**Beispiel.**
```le
Bescheid Z-17 ist veröffentlicht unter "https://example.org/bescheid-z17".
der Text von Bescheid Z-17 ist unter "quellen/bescheid.txt".
```

**Wirkungen.** Mit den beiden Fakten:
- **Die Prüfung kontrolliert jedes Zitat.** Sie sucht die Textstelle einer Angabe
  `vergleiche` im Text des Dokuments, wenn dieser eine Datei im Ordner des Programms oder
  darunter ist. Unterschiede bei Leerraum, geschützten Leerzeichen, Groß- und
  Kleinschreibung und bei typografischen und geraden Anführungszeichen und Apostrophen
  übergeht sie. Sie warnt mit `quote_not_found`, wenn sie die Stelle nicht findet, und mit
  `text_not_read`, wenn sie die Datei nicht lesen kann, etwa weil die Adresse den Ordner
  des Programms verlässt (`../quellen/gesetz.txt`). Eine Fundstelle in Anführungszeichen,
  etwa `bei "Absatz 4 Buchstabe a"`, ist eine Stelle, kein Zitat.
- **Erklärungen zeigen die Quelle.** Jeder Schritt, den ein zitierter Fakt oder eine
  bezeichnete Regel beweist, hat seine Herkunft. Der Editor markiert den Schritt mit einem
  **§**-Abzeichen; ein Klick öffnet die Quellenansicht mit dem Text des Dokuments und der
  hervorgehobenen Textstelle. **Original öffnen** öffnet die veröffentlichte Adresse an
  der Textstelle. Die Kurzansicht listet die zitierten Schritte einer Antwort mit ihren
  Fundstellen. (Für Programmierer: Der Schritt hat das Feld
  `provenance: {source, document, locator, quote, rationale, url, text}`; die Operation
  `documentText` des Servers liefert den Text eines Dokuments.)
- **Der Editor öffnet die Quelle aus dem Programm.** Das Kontextmenü hat auf jeder Zeile,
  die ein Dokument mit Adresse zitiert, den Eintrag **Originaltext anzeigen**: bei einem
  Fakt mit Herkunft, bei der Bezeichnung `mit Quellenangabe` einer Regel oder Tabelle,
  bei einem Szenario mit Standarddokument und bei einer Aussage mit
  `ist veröffentlicht unter` oder `der Text von … ist unter`. (Für Programmierer: Die
  Antwort beim Laden listet diese Zeilen in `citations`; die Operation `provenanceAt`
  liefert das Dokument der Zeile am Cursor.)

#### 17.1.5 Beurteilte Vorlagen: `<Vorlage>; beurteilt.`
**Form.** `<Vorlage>; beurteilt.` Die Synonyme sind `; wertungsbedürftig` und
`; unbestimmter Rechtsbegriff`.

**Begriffe.**
- Ein Satz einer beurteilten Vorlage ist eine **Beurteilung**.
- In einer Vorlage mit zwei oder mehr Leerstellen **enthält die letzte Leerstelle die
  Entscheidung**. Die Werte der übrigen sagen, worüber entschieden wird: den
  **Gegenstand** der Entscheidung. Zwei Beurteilungen mit demselben Gegenstand und
  verschiedener Entscheidung sind zwei verschiedene Entscheidungen über denselben
  Gegenstand.
- In einer Vorlage mit einer Leerstelle ist der ganze Satz die Beurteilung; es gibt keine
  eigene Leerstelle für die Entscheidung.

**Bedeutung.** Ein Mensch entscheidet die Beurteilungen; Regeln berechnen sie nicht.
1. Eine Beurteilung ist wahr, wenn ein Fakt sie nennt, meist in einem Szenario und mit
   Herkunft (17.1.1).
2. Eine Beurteilung, die kein Fakt nennt, kann eine **Annahme** einer Antwort sein, wie
   bei einer annehmbaren Vorlage (§2.1.4). Die Antwort führt sie als Unbekannte. Eine
   Erklärung zeigt sie mit dem Zusatz *(Beurteilung erforderlich)*.
3. Ausnahme von Punkt 2: Nennt ein Fakt eine Entscheidung zu einem Gegenstand, kann eine
   andere Entscheidung zu demselben Gegenstand keine Annahme sein.
4. Eine angenommene Beurteilung hat immer die Entscheidung, die eine Bedingung einer
   Regel nennt.
5. Eine Antwort nimmt höchstens eine Entscheidung pro Gegenstand an. Eine Antwort, die
   zwei verschiedene Entscheidungen zu demselben Gegenstand braucht, gibt es nicht.
6. `es ist nicht der Fall, dass` vor einer Beurteilung, die niemand getroffen hat, ist
   unter der Bedingung wahr, dass die Beurteilung falsch ist (§2.1.4, *Verneinung*).
7. Eine Tabelle mit `erstem Treffer`, die eine nicht getroffene Beurteilung liest, gibt
   für jede Zeile eine Antwort; jede nimmt eine Entscheidung an, die die Zeile nennt.

**Prüfungen.**
- Eine Regel, die eine beurteilte Vorlage folgert, ist ein **Fehler**
  (`judged_with_rules`): Ein Mensch entscheidet die Sache, eine Regel darf sie nicht
  berechnen.
- Eine Beurteilung in einem Szenario ohne `gemäß` oder `weil` führt zur Warnung
  `judgment_without_provenance`: Eine festgehaltene Entscheidung muss sagen, wer sie
  getroffen hat oder warum.

**Beispiel.** Ein Zollbeamter entscheidet den Verwendungszweck einer Ware.
```le
Die Vorlagen sind:
*eine Ware* wird mit *einem Satz* verzollt.
*eine Ware* ist eingeführt; undefiniert.
der Verwendungszweck *einer Ware* ist *ein Zweck*; beurteilt.

Die Wissensbasis Zoll enthält:

Eine Ware wird mit 5 verzollt,
    wenn die Ware eingeführt ist
    und der Verwendungszweck der Ware Haushaltsgebrauch ist.

Eine Ware wird mit 10 verzollt,
    wenn die Ware eingeführt ist
    und der Verwendungszweck der Ware Industriegebrauch ist.
```
Der Gegenstand der Entscheidung ist eine Ware, die Entscheidung ein Zweck.
1. **Ein Mensch hat entschieden.** Das Szenario `entschieden` (17.1.1) nennt den
   Verwendungszweck von Posten 74 gemäß dem Zollamt. Die Abfrage
   `welche Ware wird mit welchem Satz verzollt` antwortet `Posten 74 wird mit 5 verzollt`.
   Der Satz 10 ist keine Antwort, wegen Punkt 3.
2. **Noch niemand hat entschieden.** In einem Szenario, das nur
   `Posten 74 ist eingeführt.` nennt, gibt es zwei Antworten:
   `Posten 74 wird mit 5 verzollt` und `Posten 74 wird mit 10 verzollt`. Jede nennt die
   Beurteilung, von der sie abhängt, als Unbekannte, und die Erklärung der ersten zeigt
   `der Verwendungszweck Posten 74 ist Haushaltsgebrauch (Beurteilung erforderlich)`.

**Die Entscheidung in die letzte Leerstelle.** Nur die letzte Leerstelle ist die
Entscheidung. Die Vorlage `*eine Ware* ist *eine Art*; beurteilt.` ist daher meist
falsch: Die Beurteilung `der Eimer ist ein Behälter` würde `der Eimer ist ein
Kunststofferzeugnis` unmöglich machen. Eine Ware kann mehreren Arten angehören, und über
jede wird gesondert entschieden. Die Entscheidung erhält dann eine eigene Leerstelle:
`die Einreihung *einer Ware* als *eine Art* ist *eine Entscheidung*; beurteilt.` (mit den
Entscheidungen etwa `angenommen` oder `abgelehnt`).

**`; beurteilt` und `; annehmbar`.** In der Logik ist eine beurteilte Vorlage eine
annehmbare Vorlage (§2.1.4) mit einer Integritätsbedingung (§3.3): eine Entscheidung pro
Gegenstand. Für das Beispiel hat diese Integritätsbedingung dieselbe Wirkung:
```le
es darf nicht sein, dass
    der Verwendungszweck einer Ware ein Zweck ist
    und der Verwendungszweck der Ware ein zweiter Zweck ist
    und der Zweck verschieden von dem zweiten Zweck ist.
```
`; beurteilt` beweist also nicht mehr: Er zeigt dem Leser, dass ein Mensch entscheidet,
und fügt die beiden Prüfungen oben, den Zusatz *Beurteilung erforderlich* in Erklärungen
und die getrennte Darstellung der Beurteilungen in Ansichten (§17.10) hinzu.

#### 17.1.6 Die Werte, auf die die Regeln eine Leerstelle prüfen
**Begriff.** Für jede Leerstelle einer Szenariovorlage sind die **erwarteten Werte** die
Werte, auf die die Regeln des Programms diese Leerstelle prüfen:
- eine Konstante, die eine Bedingung in die Leerstelle schreibt (auch die Zellen einer
  Spalte einer Entscheidungstabelle);
- die Fakten einer zweiten Beziehung, die eine Bedingung über eine gemeinsame Variable
  mit der Leerstelle verbindet;
- die Elemente einer Liste, mit der eine Bedingung die Leerstelle vergleicht
  (`ist in [...]`);
- die erwarteten Werte einer Leerstelle der Schlussfolgerung einer Regel, wenn die Regel
  ihr den Wert der Leerstelle weitergibt.

**Wirkungen.**
- Die Faktenformulare des Editors (im Szenario-Editor und in den **Szenariovarianten**)
  schlagen die erwarteten Werte vor; auch die Anweisung, die Fakten aus einem Dokument
  holt, nennt sie.
- Die Prüfung warnt mit **`unread_value`**, wenn ein Szenariofakt in einer Leerstelle
  einen Wert hat, den keine Regel, kein Fakt und keine Tabellenzeile verwendet, und ein
  erwarteter Wert ihm ähnlich ist. Einen Wert, der keinem erwarteten Wert ähnelt, meldet
  sie nicht.

**Beispiel.** Eine Regel prüft `die Person in dem Vereinigten Königreich lebt`. Der
Szenariofakt `Ann lebt in das Vereinigte Königreich.` führt zur Warnung `unread_value`:
„Keine Regel des Programms verwendet "das Vereinigte Königreich" …: An dieser Stelle
prüfen die Regeln auf dem Vereinigten Königreich.“ Die Warnung zeigt auch, dass ein Name
in einem anderen Kasus ein anderer Name ist (§18.15).

### 17.2 Kaskaden mit `andernfalls`
Eine Bedingungszeile, die mit `andernfalls` (auch `sonst`) **beginnt**, beginnt eine neue
Alternative. `andernfalls` bindet schwächer als `und` und `oder`; der ganze Text davor im
selben Block ist die vorige Alternative.
```le
der Rabatt für einen Kunden ist ein Satz,
    wenn der Kunde Mitglied ist und der Satz 20 ist
    andernfalls der Kunde Student ist und der Satz 10 ist
    andernfalls der Satz 0 ist.
```
`A andernfalls B` bedeutet `A`, oder sonst `B`, aber nur, wenn `A` scheitert. Das System
macht aus dem Paar `A oder (es ist nicht der Fall, dass A, und B)`. Das Scheitern aller
früheren Alternativen ist also die Schranke jeder Alternative, und genau eine Alternative
gilt. Mit den Fakten `Ann ist Mitglied.` und einem Kunden Cy ohne weitere Fakten gibt die
Regel `der Rabatt für Ann ist 20` und `der Rabatt für Cy ist 0`. Einzelheiten:
- **Die Schranke sind die Bedingungen der früheren Alternative.** Eine Bedingung, die nur
  ein Ergebnis setzt, etwa `und der Satz 20 ist`, gehört nicht zur Schranke; die Frage
  „ist der Rabatt für Ann 10?“ besteht die Schranke also nicht schon deshalb, weil 10
  nicht 20 ist. Das System entscheidet das nach den Wörtern: Eine Variable ist ein
  Ergebnis, wenn keine andere Bedingung der Alternative sie verwendet. Endet eine
  Alternative mit einer Prüfung einer solchen Variablen, schreibt man die Konstante
  zuerst (`"X" ist gleich dem Code`), damit die Schranke die Prüfung behält.
- **Einen Fall nach dem anderen entscheiden.** Die Schranke wirkt, wenn das System etwas
  nicht beweisen kann; ihre Variablen müssen daher Werte haben, bevor das System die
  Kaskade erreicht. Man bestimmt das Individuum zuerst, etwa in der Regel, die diese
  verwendet (`wenn der Kunde ein Kunde ist und der Rabatt für den Kunden der Satz ist`).
- **Gestaltung.** Nur eine Zeile, die mit dem Schlüsselwort *beginnt*, ist eine Zeile der
  Kaskade. Passt eine Zeile wie `der Kunde Mitglied ist und der Satz 20 ist` als Ganzes
  nur zu einem allgemeinen Muster (`… ist …` oder ein Vergleich), und passt jeder Teil
  für sich, teilt das System sie am `und`. Eine einzeilige Alternative bedeutet so
  dasselbe wie dieselbe Alternative auf zwei Zeilen.
- **Erklärungen** zeigen eine gescheiterte Schranke als Verneinung, die auf die Zeile mit
  `andernfalls` verweist.

Ein englisches Beispiel ist `examples/regulatory/otherwise_table.le`.

### 17.3 Entscheidungstabellen
Eine **Entscheidungstabelle** schreibt eine Beziehung als Raster, mit einer Spalte pro
Argument und einer Zeile pro Fall. Eine Tabelle gehört zu der EINEN Vorlage, deren Wörter
den Namen der Tabelle enthalten: Die Vorlage enthält die Wörter `Tabelle <Name>`, die
Tabelle beginnt mit `die Tabelle <Name> ist`:

```le
Die Vorlagen sind:
die Versandkosten für *eine Zahl* kg betragen *einen Betrag* nach Tabelle versand.

Die Tabelle versand ist, mit erstem Treffer:
    Stufe | Gewicht kg      | Betrag
    s     | <= 1            | 5
    m     | > 1 und <= 10   | 12
    l     | > 10            | 30
```

Eine Zeile liest sich als Regel. Die Zeile `m` sagt: *Die Versandkosten für ein Gewicht
betragen 12, wenn das Gewicht > 1 und <= 10 ist.* Das System macht aus der Zeile auch
diese Regel, so dass Abfragen, Erklärungen und die Prüfung gewöhnliche Regeln sehen. Das
Raster fügt hinzu, was Regeln nicht an einer Stelle sagen können: die Reihenfolge, in der
das System die Zeilen versucht, und was geschieht, wenn mehrere Zeilen passen (die
**Trefferregel**, unten). Die Abfrage
`die Versandkosten für 4 kg betragen welchen Betrag nach Tabelle versand` antwortet
`die Versandkosten für 4 kg betragen 12 nach Tabelle versand`.

**Wo eine Tabelle steht.** Überall, wo eine Regel stehen kann: als eigener Abschnitt wie
oben, zwischen den Regeln einer Wissensbasis, oder zwischen den Fakten eines Szenarios,
mit deren Einrückung. Die Tabelle endet an der ersten Zeile ohne `|`.

Eine Tabelle in einem **Szenario** gehört zu diesem Szenario wie seine Fakten. Sie
antwortet nur, solange das Szenario geladen ist, und **ersetzt** eine gleichnamige
Tabelle anderswo; so bringt ein Fall seine eigenen Sätze oder Preise mit:

```le
Szenario jahr2025 ist:
    Die Tabelle saetze ist, mit erstem Treffer:
        Stufe   | Einkommen  | Satz
        niedrig | <= 10.000  | 5
        hoch    | > 10.000   | 30
```

Nur eine **eingerückte** Tabelle gehört zum Szenario. Eine Tabelle am Rand nach einem
Szenario ist ein eigener Abschnitt für das ganze Programm. Eine Tabelle mit **einer
Spalte** hat kein `|`; ihre Zeilen sind von gewöhnlichen Sätzen nicht zu unterscheiden,
und sie steht daher als eigener Abschnitt.

**Die Tabelle befragen.** `nach Tabelle versand` gehört zu den Wörtern der Vorlage; eine
Regel oder Abfrage, die die Tabelle verwendet, schreibt diese Wörter mit. Das Wort vor
`Tabelle` wählt man frei; `laut` ist ungeeignet, weil es ein Schlüsselwort ist (§17.1.1).

**Die Kopfzeile.** Nach `die Tabelle <Name> ist` folgen diese Teile, jeder freiwillig, in
dieser Reihenfolge:

| Geschrieben | Bedeutung |
|---|---|
| `geladen aus <Datei>.csv` (auch `geladen von`) | Die Zeilen stehen in einer CSV-Datei (durch Kommas getrennte Werte), nicht im Abschnitt (*Zeilen in einer Datei*, unten). |
| `, mit erstem Treffer` / `, mit eindeutigem Treffer` / `, mit allen Treffern` | Die Trefferregel. Ohne Angabe gilt `mit eindeutigem Treffer`. |
| `, mit Quellenangabe <Dokument>` | Das Dokument, das die Tabelle umsetzt, wie bei einer bezeichneten Regel (§15.5); auch das Dokument der Textstellen einer Spalte `vergleiche`. |

Dann folgt `:`.

**Spalten und Argumente.** Die Spalten sind die Argumente der Vorlage, **in ihrer
Reihenfolge**. Die Tabelle folgert die **letzte** Spalte; die Spalten davor sind ihre
Eingaben. Zwei Spalten sind keine Argumente:
- **Ein Zeilenname** in einer zusätzlichen ersten Spalte. Eine Erklärung zitiert die Zeile
  dann mit diesem Namen, sonst mit ihrer Nummer.
- **Eine Zitatspalte** an beliebiger Stelle (*Zitate pro Zeile*, unten).

Stimmen die übrigen Spalten nicht mit den Argumenten der Vorlage überein, meldet das
System `table_arity_mismatch`.

**Was eine Zelle sagen kann.** Eine Zelle einer **Eingabespalte** sagt, was das Argument
sein muss:

| Zelle | Passt auf |
|---|---|
| ein Wert: `Seide`, `5`, `"Aus Seide"`, `31.08.2026` | diesen Wert, gelesen wie dieselben Wörter in einem Szenario |
| nichts, `-` oder `beliebig` (auch `beliebige`, `beliebiger`, `beliebiges`) | alle Werte |
| `Seide oder Wolle oder Baumwolle` | einen dieser Werte |
| `> 1 und <= 10` | eine Bedingung mit `<`, `<=`, `>`, `>=`, `=`, `!=` (auch `=<` und `==`), verbunden mit `und` / `oder` |

Eine Zelle ist nur dann eine Bedingung, wenn *jeder* Teil eine Bedingung ist; ein Wert,
der selbst `und` oder `oder` enthält, bleibt dieser Wert. Eine Zelle der **letzten**
Spalte ist die Antwort, kein Test: ein Wert oder mehrere mit `oder` verbundene Werte, die
nacheinander antworten. Alles andere meldet das System als `table_bad_output`. Ist die
Zelle einer Eingabe eine **Bedingung**, muss die Eingabe einen Wert haben, bevor das
System die Tabelle verwendet; sonst hält die Abfrage mit einem Fehler an, der die Spalte
nennt.

**Trefferregeln.** Das System versucht die Zeilen von oben.

| Trefferregel | Wenn mehrere Zeilen passen | Für |
|---|---|---|
| `mit erstem Treffer` | antwortet die erste; die übrigen versucht das System nicht | Stufen und Kaskaden, bei denen die letzten Zeilen der allgemeine Fall sind |
| `mit eindeutigem Treffer` (Standard) | ein Fehler zur Laufzeit, der die Zeilen nennt | Tabellen, deren Zeilen sich nicht überschneiden dürfen |
| `mit allen Treffern` | gibt jede passende Zeile eine Antwort | eine Beziehung, keine Funktion, etwa eine Codeliste |

**Zeilen in einer Datei.** Eine lange Tabelle kann in einer CSV-Datei im Ordner des
Programms oder darunter stehen; der Abschnitt enthält dann nur die Kopfzeile und die
Spaltenüberschriften:

```le
Die Tabelle versand ist geladen aus versand.csv, mit erstem Treffer:
    Stufe | Gewicht kg | Betrag
```

Die Datei `versand.csv` enthält die Zeilen `Stufe,Gewicht kg,Betrag`, `s,<= 1,5`,
`m,> 1 und <= 10,12` und `l,> 10,30`; Bedingungen in den Zellen schreibt man mit `und`
und `oder`. Das System liest die Zellen wie oben, mit zwei Unterschieden: Die
Ausgabezelle einer CSV-Zeile ist immer ein Wert, auch wenn ihr Text `oder` oder `und`
enthält; und **Codes behalten ihre Gestalt** (`012` bleibt dieser Code und wird nicht die
Zahl 12). Wiederholt die erste Zeile nur die Spaltenüberschriften, überspringt das System
sie; sonst ist sie eine Datenzeile. Es hält die Zeilen im Speicher und liest sie neu,
wenn sich die Datei ändert. Fehlt die Datei, meldet es `table_csv_missing`.

**Zitate pro Zeile.** In einer Tabelle, die im Programm steht, kann eine Spalte Zeile für
Zeile die Textstelle zitieren, die die Zeile umsetzt. Ihre Überschrift ist `vergleiche`,
für Stellen des Dokuments von `mit Quellenangabe`, oder `wie angegeben in <Dokument>`,
für Stellen eines anderen Dokuments. Jede Zelle ist eine Stelle in Anführungszeichen oder
leer:

```le
Die Tabelle gewebe ist, mit erstem Treffer, mit Quellenangabe Zolltarif:
    Zeile | Material | Satz | vergleiche
    g1    | Seide    | 3    | "Waren des Haushalts"
    g2    | beliebig | 8    |
```

Das System entfernt die Zitatspalte, bevor es die übrigen Spalten den Argumenten
zuordnet. Die Textstelle jeder Zeile wird zur Herkunft dieser Zeile, wie bei einem Fakt
(§17.1); ihr **§**-Abzeichen in der Erklärung öffnet sie, und die Prüfung kontrolliert das
Zitat gegen den Text des Dokuments (`quote_not_found`).

**Was das System aus einer Tabelle macht.** Eine Regel für die Vorlage,
`Head :- le_table(Name, Args)`, und einen Eintrag pro Zeile (`le_table/6`,
`le_table_row/6`), unter dem Namen der Tabelle oder, bei einer Tabelle in einem Szenario,
unter `in_scenario(<Szenario>, <Name>)`. Welche Tabelle antwortet, entscheidet das System
zur Laufzeit nach dem geladenen Szenario. Beim Laden meldet es `table_without_template`
(keine Vorlage enthält `Tabelle <Name>`), `table_arity_mismatch`, `table_row_width` (eine
Zeile mit falscher Zahl von Zellen), `table_bad_cell`, `table_bad_output` und
`table_csv_missing`.

Englische Beispiele sind `examples/regulatory/otherwise_table.le`, `loaded_table.le`
(+ `shipping.csv`) und `scenario_table.le`.

### 17.4 Das Entscheidungsgerüst: Anwendbarkeit, Frage, Rechtsfolge
Das Entscheidungsgerüst braucht kein neues Schlüsselwort. Die große Gestalt einer
Entscheidung lautet: *Ist die Vorschrift anwendbar, wie lautet die Antwort auf die Frage,
was folgt?* Man schreibt sie mit den gewöhnlichen Abschnittsmarken (§3.1) und drei
reservierten Namen, auf Deutsch `Anwendbarkeit` (auch `Anwendungsbereich`), `Frage` und
`Rechtsfolge` (auch `Rechtsbehelf`):
```le
Abschnitt Anwendbarkeit ist:

Eine Person ist anspruchsberechtigt,
    wenn die Person ansässig ist.

Abschnitt Frage ist:

Eine Person erhält Mietzuschuss,
    wenn die Person anspruchsberechtigt ist
    und die Person ein geringes Einkommen hat,
    es sei denn, die Person erhält andere Leistungen.
```
Das System beantwortet eine Abfrage wie immer. Die drei Namen fügen eine Lesart für eine
Abfrage hinzu, die **scheitert**:
- **`die Abfrage scheitert im Abschnitt *ein Abschnitt*`** (auch
  `die Abfrage scheitert bei *ein Abschnitt*`) ist eine eingebaute Vorlage. Sie ist wahr,
  wenn die erste Abfrage des Programms, „die Abfrage“, keine Antwort hat, und nennt den
  Abschnitt, in dem sie scheitert: den ersten in der Reihenfolge Anwendbarkeit, Frage,
  Rechtsfolge und dann der übrigen benannten Abschnitte, der eine Regel für etwas enthält,
  das der Beweisversuch nicht beweisen konnte.
  `die Abfrage *ein Name* scheitert im Abschnitt *ein Abschnitt*` tut dasselbe für eine
  benannte Abfrage.
  ```le
  Abfrage stufe ist:
      die Abfrage scheitert bei welchem Abschnitt.
  ```
  Ist die erste Abfrage `Eva erhält Mietzuschuss` und ist Eva nicht ansässig, antwortet
  diese Abfrage `die Abfrage scheitert bei Anwendbarkeit`.
- **Die Erklärung eines Scheiterns beginnt mit der Prüfliste:**
  `Prüfliste der Abschnitte: Anwendbarkeit bestanden, Frage fehlgeschlagen, Rechtsfolge nicht erreicht`.
  An einem Programm ohne die reservierten Namen ändert das nichts.

Ein englisches Beispiel ist `examples/regulatory/sections_benefit.le`.

### 17.5 Beweis aus einer Quelle: `gemäß` in einer Regel
In den Bedingungen einer Regel oder Abfrage beschränkt `gemäß <Quelle>` (auch `laut`) den
Beweis der Bedingungen davor auf die Belege einer Quelle. So schreibt man die Beweislast:
```le
Ein Mieter schuldet die Verspätungsgebühr,
    wenn die Miete des Mieters überfällig ist
    und die Mahnung dem Mieter zugestellt wurde
        gemäß Vermieter.

Kurier ist zulässig nach Vermieter.
```
`G gemäß S` ist nur wahr, wenn das System G aus diesen Daten beweisen kann: den Regeln und
Fakten des Programms und nur den **Szenariofakten**, deren Quelle **nach S zulässig** ist.
Die Quelle eines Fakts ist die, die sein `gemäß` nennt, sonst das Dokument seines
`wie angegeben in` (§17.1). Ein Szenariofakt ohne Herkunft ist in einem solchen Beweis nie
zulässig. Die Fakten der Wissensbasis sind immer zulässig, weil sie Regeln sind, keine
Belege. Mit den Szenariofakten
`die Mahnung wurde Ted zugestellt, gemäß Kurier.` und
`die Mahnung wurde Uli zugestellt, gemäß Uli.` (und beiden Mieten überfällig) schuldet nur
Ted die Gebühr.
- **Gestaltung.** Auf einer eigenen Zeile unter eine Bedingung eingerückt, gilt
  `gemäß <Quelle>` für diese Bedingung. Auf einer Zeile nach mehreren Bedingungen
  derselben Ebene gilt es für alle. Es kann auch am Ende der Zeile der Bedingung stehen.
- **Zulässigkeit** ist die eingebaute Vorlage `*eine Quelle* ist zulässig nach *ein Bereich*`
  (auch `ist zulässig gemäß`). Ohne weitere Fakten ist sie nur wahr, wenn Quelle und
  Bereich gleich sind; ein Programm erweitert sie mit Fakten oder Regeln.
- **Der Bereich** ist ein gewöhnlicher Wert: eine Konstante, eine Variable, die die Regel
  vorher begonnen hat, oder eine neue Variable (`gemäß einer Partei` nennt die Partei,
  deren Belege die Bedingung beweisen).
- **Namen ohne Artikel.** Quelle und Bereich sind Konstanten und müssen überall in
  derselben Form stehen. `gemäß dem Kurier` und `der Kurier ist zulässig nach dem
  Vermieter` nennen zwei verschiedene Quellen (`dem Kurier`, `der Kurier`); man schreibt
  sie daher ohne Artikel.
- **Vermutungen** brauchen keine eigene Syntax:
  `G, wenn es nicht der Fall ist, dass <nicht-G> gemäß <die andere Seite>`.
- **Erklärungen** zeigen `die Mahnung wurde Ted zugestellt gemäß Vermieter` und darunter
  den verwendeten Fakt mit seiner Quelle. Ein gescheiterter Beweis listet die Belege, die
  er nicht verwenden durfte.
- Die s(CASP)-Engine hat dieses Konstrukt nicht.

Ein englisches Beispiel ist `examples/regulatory/scoped_notice.le`.

### 17.6 Dienste und semantische Prädikate über Text
Manche Fragen können Regeln nicht entscheiden, weil ihre Argumente freier Text sind: „Ist
diese Beschreibung ein Fahrzeug?“ Ein Programm kann **Dienste** erklären und sie solche
Vorlagen beantworten lassen:
```le
Die Wissensbasis Abgleich enthält diese Dienste:
    abgleicher unter stub:matcher als ein semantischer Abgleich.

Die Vorlagen sind:
    die beste Übereinstimmung von *einem Text* unter *einer Liste* ist *eine Kategorie*; über den Dienst abgleicher.
```
- **Erklärung:** `die Wissensbasis <Name> enthält diese Dienste:` (auch `umfasst`), dann
  für jeden Dienst `<Name> unter <Adresse> als <Art>` (auch `bei`; `als ein`,
  `als eine` oder `als`), durch Kommas getrennt, mit einem Punkt am Ende. Der Name eines
  Dienstes ist ein Wort. Eine Adresse hat eine von vier Formen:
  - `http(s)://...`: Das System schickt die Frage als JSON an diese Adresse; die Antwort
    ist `{"answers": [[arg, ...], ...], "rationale": "..."}`.
  - `llm:<Modell>`: Das System fragt ein großes Sprachmodell über `llm/llm_client.pl`,
    etwa `llm:openai/gpt-oss-120b` bei Groq mit `GROQ_API_KEY`, mit der Vorlage und den
    bekannten Argumenten.
  - `stub:matcher` oder `stub:judge`: ein Ersatzdienst für Tests, der immer dieselbe
    Antwort gibt; der LE-Server bietet ihn unter `/test_services/<Name>` an. Der Ersatz
    `stub:matcher` kennt nur englische Wörter und vergleicht in Kleinbuchstaben: Eine
    Kandidatenliste `[obst, fahrzeug, werkzeug]` findet `fahrzeug` in
    `"ein rotes Fahrzeug mit Korb"`, eine großgeschriebene Liste
    `[Obst, Fahrzeug, Werkzeug]` findet nichts.
  - `sheet:<Arbeitsmappe>`: Das System fragt eine Tabellenkalkulation im Ordner des
    Programms (*Eine Arbeitsmappe als Dienst*, unten).
- **`; über den Dienst <Name>`** (§2.1.9): Dieser Dienst beantwortet die Fragen nach der
  Vorlage. Das **letzte** Argument darf unbekannt sein; der Dienst liefert dann seinen
  Wert. Alle übrigen Argumente müssen einen Wert haben, wenn das System die Frage
  erreicht, sonst hält die Abfrage mit einem Fehler an. Sind alle bekannt, antwortet der
  Dienst mit ja oder nein.
- **Eingebaute semantische Vorlagen.** Der erste Dienst des Programms, der
  `als ein semantischer Abgleich` erklärt ist, beantwortet
  `*A* ist semantisch ähnlich zu *B*`,
  `die beste Übereinstimmung von *A* unter *L* ist *E*` und
  `*A* erfüllt die Beschreibung *B*`.
- **Einmal fragen, die Antwort behalten.** Das System schickt jede verschiedene Anfrage
  **einmal pro Sitzung**. Zwei Anfragen sind verschieden, wenn der Dienst, die Vorlage,
  die Eingaben (in einer Normalform), die Version des Dienstes (Adresse oder Modell) oder
  die Version des Anfrageformats verschieden ist. Nennt die Prolog-Einstellung
  `le_service_cache_dir` einen Ordner, bewahrt das System die Antworten auch dort auf und
  verwendet sie in späteren Sitzungen und anderen Programmen wieder.
- **Zuschreibung.** Eine Antwort geht mit dem Dienst als Quelle in den Beweis ein. Ihre
  Erklärung lautet etwa
  `die beste Übereinstimmung von ein rotes Fahrzeug mit Korb unter [obst, fahrzeug, werkzeug] ist fahrzeug, gemäß Dienst abgleicher, weil "fahrzeug names a kind of fahrzeug"`
  (die Begründung schreibt der Dienst, hier der englische Ersatz). Ein Beweis mit `gemäß`
  (§17.5) nimmt die Antwort nur unter `gemäß Dienst abgleicher` an, oder unter einem
  Bereich, nach dem der Dienst zulässig ist.
- **Wortstellung.** Die Frage an den Dienst darf als Bedingung mit dem Verb am Ende
  stehen, auch mit einer Liste in eckigen Klammern
  (`und die beste Übereinstimmung von dem Text unter [obst, fahrzeug] die Kategorie ist`),
  oder in der Stellung der Vorlage (§18.15).
- **Ein Dienst, den das System nicht erreicht:** Gibt es keine früher aufbewahrte Antwort,
  wird die Frage zur Unbekannten; die Abfrage antwortet weiter, mit dieser Bedingung.
- **Die Antworten als Fakten schreiben:**
  `le_services:service_materialise(Session, KB, Lines)` schreibt die Antworten, die eine
  Sitzung verwendet hat, als gewöhnliche Szenariofakten. Ein Programm mit diesen Fakten
  läuft ohne den Dienst, so dass sich ein Lauf mit demselben Ergebnis wiederholen lässt.
- **Eine Arbeitsmappe als Dienst.** Eine Arbeitsmappe (eine Excel-Datei `.xlsx` oder
  `.xlsm`) im Ordner des Programms kann eine Vorlage ohne Übersetzung beantworten, etwa
  der Rechner einer Behörde. Ein Abschnitt `die Zellen des Dienstes <Name> sind:` sagt,
  welche Zellen jede Vorlage beantworten. Jeder Satz des Abschnitts ist ein Satz einer
  Vorlage, die der Dienst beantwortet, mit einem Zellbezug in doppelten Anführungszeichen
  in jeder Leerstelle. Das System schreibt die Werte der ersten Leerstellen in diese
  Zellen, berechnet die Arbeitsmappe und liest die Antwort aus der Zelle der letzten
  Leerstelle:
  ```le
  Die Wissensbasis Tabellen enthält diese Dienste:
      bmi unter sheet:quellen/bmi.xlsx als ein Rechner.

  Die Vorlagen sind:
  der ICD-Code des BMI von *einer Zahl* kg und *einer Zahl* cm ist *ein Code*; über den Dienst bmi.

  Die Zellen des Dienstes bmi sind:
      das Blatt ist "BMI".
      der ICD-Code des BMI von "B1" kg und "B2" cm ist "B4".
  ```
  Der Abschnitt kann zwei weitere Sätze enthalten: `das Blatt ist "<Name>"` nennt das
  Blatt der Zellen, die kein eigenes Blatt nennen (eine Zelle eines anderen Blatts
  schreibt man wie in Excel, `"'Sätze 2026'!B4"`); `die Zelle "<Zelle>" ist <Wert>.` gibt
  einer Zelle für alle Fragen denselben Text oder dieselbe Zahl. Alle übrigen Zellen
  behalten den gespeicherten Wert. Die Erklärung nennt die Arbeitsmappe als Quelle. Eine
  geänderte Arbeitsmappe ist eine neue Version. Um eine Arbeitsmappe zu fragen, braucht
  der Server Node und die Pakete der Rechenmaschine (`npm ci` in `services/sheet`); ohne
  sie, und in den Ausgaben, die im Browser laufen, wird die Frage zur Unbekannten.

  Die Prüfung meldet diese Fehler: einen Satz des Abschnitts, den sie nicht lesen kann
  (`cells_unknown_sentence`); einen Satz über eine Vorlage, die der Dienst nicht
  beantwortet (`cells_not_backed`); eine Leerstelle ohne Zellbezug (`cells_not_a_cell`);
  zwei Sätze für eine Vorlage (`cells_twice`); einen Abschnitt für einen Dienst, der keine
  Arbeitsmappe ist (`cells_unknown_service`); eine Vorlage, die eine Arbeitsmappe
  beantwortet, ohne Satz (`cells_missing`); eine Adresse mit `#` (`sheet_address_port`).
  Sie warnt bei einer Arbeitsmappe, die nicht an der Adresse liegt
  (`sheet_no_workbook`). Siehe
  [Spreadsheets](../integrations/spreadsheets.md#asking-a-workbook-instead) (auf
  Englisch).
- Die Prüfung meldet den Fehler `service_undeclared`, wenn `; über den Dienst X` einen
  Dienst nennt, den das Programm nicht erklärt, und wenn ein Programm eine eingebaute
  semantische Vorlage verwendet, aber keinen semantischen Abgleich erklärt.

Englische Beispiele sind `examples/regulatory/semantic_match.le` und `semantic_llm.le`.

### 17.7 Umkehrabfragen: welche kleinste Änderung das Ergebnis umkehrt
```le
Abfrage umkehr ist:
    welche minimale Änderung des Szenarios bewirkt, dass
        es ist nicht der Fall, dass Bob Mietzuschuss erhält.
```
(auch `welche minimalen Änderungen des Szenarios bewirken, dass`). Die Antworten sind die
**kleinsten Mengen von Änderungen**, die das Ergebnis herbeiführen: die kleinste Zahl von
Änderungen, und jede Menge dieser Größe, die wirkt. Nach einer solchen Menge ist das Ziel
direkt wahr, ohne Annahmen; bei `es ist nicht der Fall, dass G` hat G dann keinen Beweis.
Eine Änderung **fügt** einen Fakt einer Szenariovorlage **hinzu** oder **entfernt** ihn;
Szenariovorlagen sind die Vorlagen mit `; undefiniert` oder `; beurteilt` (§17.1). In
einem Programm ohne solche Markierungen kann eine Änderung jede Vorlage betreffen, die
keine Regel folgert. Eine Umkehrung ändert nie, was die Regeln berechnen.
- Das System schreibt eine Antwort als ihre Änderungen:
  `hinzufügen: Bob erhält andere Leistungen`, `entfernen: Bob ist ansässig`. Mehrere
  Änderungen verbindet `und`. Ist das Ziel schon wahr, lautet die Antwort
  `keine Änderung ist nötig`. Der Beweis im geänderten Szenario erklärt die Antwort.
- Eine nicht getroffene Beurteilung ist eine Änderung in einem Schritt wie jede andere.
- **Erwartungen** (die Reihenfolge zählt nicht):
  ```le
      umkehr erwartet die Änderungen [["entfernen: Bob hat ein geringes Einkommen"], ["entfernen: Bob ist ansässig"], ["hinzufügen: Bob erhält andere Leistungen"]].
  ```
- **Wie die Suche arbeitet.** Die Erklärung leitet die Suche, und das System prüft jede
  vorgeschlagene Antwort. Es untersucht nur Änderungen, die aus dem stammen, was ein
  Beweisversuch verwendet hat: einen Satz einer Szenariovorlage, nach dem der Versuch
  gefragt und den er nicht als Fakt gefunden hat (hinzufügbar), oder einen Szenariofakt,
  den der Versuch verwendet hat (entfernbar). Hat der gefragte Satz eine offene Leerstelle,
  setzt das System jedes Individuum vom Typ der Leerstelle ein, das das Szenario nennt; es
  erfindet nie ein neues Individuum und füllt nie eine Leerstelle für eine Zahl, ein
  Datum, eine Liste oder einen Text. Eine Änderungsmenge wächst um je eine Änderung; zwei
  Prolog-Einstellungen begrenzen die Suche: `le_flip_max_changes` (standardmäßig 3) und
  `le_flip_max_evaluations` (400).
- **Festgehaltene Fakten:** Eine Anfrage kann Vorlagen nennen, die die Umkehrung nicht
  ändern darf (das Feld `keep` von `answeringQuery`, und `die Umkehrung behält …` in einer
  Ansicht, §17.10).
- **Ohne geschriebene Abfrage:** Das Feld für eigene Abfragen im Editor nimmt den Satz an
  wie jeden Abfragerumpf. Die Schaltfläche **Umkehren…** neben **Abfrage** schreibt ihn
  für die gewählte Antwort; man kann ihn vor dem Lauf bearbeiten.

Ein englisches Beispiel ist `examples/regulatory/flip_housing.le`.

### 17.8 Faktoren und Präjudizien: ein Muster, keine Syntax
Um eine offene Frage (eine mit `; beurteilt` markierte) aus früheren Entscheidungen zu
beantworten, braucht es kein eigenes Konstrukt. Die Methode ist das *Ergebnismodell* der
präjudiziellen Bindung nach Horty; `examples/regulatory/precedent.le` ist eine Bibliothek
in einfachem LE, die ein Programm als Ressource einbindet und mit Faktoren, deren Richtung,
den entschiedenen Fällen (mit Herkunftsangaben) und einer Kaskade mit `andernfalls` um die
beurteilte Vorlage ergänzt. **Nicht verfügbar in Logischem Deutsch:** Die Bibliothek ist
englisch geschrieben und lässt sich in ein deutsches Programm nicht einbinden (§14). Die
englische Referenz beschreibt das Muster; das englische Beispiel ist
`examples/regulatory/precedent_pattern.le`.

### 17.9 Fakten aus einem Dokument
Der Dialog **Auf Deutsch schreiben…** des Szenario-Editors kann Fakten auch aus einem
Dokument holen. Unter **Aus einem Dokument** gibt man den Namen des Dokuments an, also die
Konstante, die die neuen Fakten zitieren, und wahlweise die Adresse seines Textes (eine
Webadresse oder eine Datei im Ordner des Programms). **Text abrufen** lädt den Text; man
fügt ihn ein oder ruft ihn ab und klickt dann auf **Erzeugen**.
- Jeder Fakt, den das System schreibt, ist ein Satz einer Vorlage des Programms
  (einschließlich der eingebundenen Ressourcen) und zitiert die Stelle, die ihn
  feststellt: `<Fakt>, vergleiche "<aus dem Text kopierte Stelle>"`, unter einem
  Szenario, dessen Überschrift das Dokument nennt.
- Markiert das Programm seine Szenariovorlagen mit `; undefiniert` oder `; beurteilt`,
  bietet das System nur diese an, jede mit den Werten, auf die die Regeln jede
  Leerstelle prüfen (§17.1.6), höchstens 200. Das Sprachmodell schreibt dann die Wörter
  der Regeln, keine Beinahe-Synonyme.
- Das System bittet das Modell um wenig Nachdenken (`reasoning(minimal)`) und erlaubt
  lange Antworten (`max_tokens(16384)`). Ein `%` außerhalb einer zitierten Stelle wird zum
  Wort `percent`, weil `%` in LE einen Kommentar beginnt.
- Berichtet der Text die Entscheidung eines Menschen, oder nennt der Verfasser des Textes
  den Wert ausdrücklich, schreibt das System eine beurteilte Vorlage mit `gemäß <wer>`.
  Einen Wert, den der Text nur nahelegt, schreibt es nicht. Eine Vorlage, die die Regeln
  folgern, schreibt es nie.
- Das System prüft jede Stelle gegen den Text und warnt mit `quote_not_in_text`, wenn das
  Modell die Stelle umformuliert hat; dann prüft es die Fakten gegen das Programm.
- Wurde eine Adresse angegeben, fügt es auch die Fakten hinzu, die sagen, wo das Dokument
  liegt (§17.1.4).

Der Name **Auf Deutsch schreiben…** ist der des Menüs in deutscher Sprache; die Fakten
schreibt das System in der Sprache des Programms. In der Software ist die Funktion
`nl_to_le:english_to_le/8` mit den Optionen `document(Name)` und `base(Dir)`.

### 17.10 Ansichten: wie ein Bildschirm ein Programm zeigt
Eine **Ansicht** sagt, wie ein Bildschirm, der das Programm ausführt, für seine Benutzer
aussieht: welche Fakten ein Fall nennt, wie der Bildschirm sie gruppiert, welche Abfrage
das Ergebnis liefert und was neben dem Ergebnis steht. Eine Ansicht ist ein Abschnitt aus
festen Sätzen, im Programm oder in einer eingebundenen Ressource. Mit diesen Sätzen wird
nicht geschlossen:
```le
Die Ansicht Mietschalter ist:
    der Titel ist "Schalter für Mietzuschuss".
    der Fall ist ein Szenario, mit den Dokumenten in denen es angegeben ist.
    die Fakten über "die Person" sind
        eine Person ist ansässig,
        eine Person hat ein Einkommen von einem Betrag.
    die Beurteilungen sind
        eine Person ist bedürftig.
    jeder Fakt zeigt wer ihn angibt.
    das Ergebnis ist die Antwort auf die Abfrage zuschuss, überschrieben mit dem Betrag, in Euro.
    das Ergebnis zeigt seine Gründe.
    das Ergebnis zeigt die Stufe die es erreicht.
    das Ergebnis wird verglichen mit Szenario eva.
    das Ergebnis kann umgekehrt werden.
    die Umkehrung behält eine Person hat ein Einkommen von einem Betrag.
    der Abschnitt Anwendbarkeit lautet "Voraussetzungen".
    die Zahlen werden angezeigt mit 2 Dezimalstellen.
    der Entwurf lautet "Bescheid: {the result}".
```
Die Kurzansicht (`/executive?program=<Programm>&view=<Name>`, im Editor **Kurzansicht
öffnen**) zeigt die Ansicht mit fertigen Bausteinen. Hat ein Programm Ansichten, listet die
Kurzansicht sie auf. Die Fakten, Fragen und Ergebnisse, die eine Ansicht nennt, sind
**Sätze der Vorlagen des Programms**, geschrieben in der Stellung der Vorlage. Die Sätze
einer Ansicht stehen in der Kategorie `view` von `i18n/keywords.csv`. Vor `wer` und vor
`die` steht in diesen Sätzen kein Komma: `jeder Fakt zeigt, wer ihn angibt` meldet die
Prüfung als `view_unknown_sentence`. Ein Komma vor `in denen` ist erlaubt (§18.7).

| Satz | Was der Bildschirm zeigt |
|---|---|
| `der Titel ist "<Text>"` | den Titel des Bildschirms |
| `der Fall ist ein Szenario[, mit den Dokumenten in denen es angegeben ist]` | eine Liste, aus der man ein Szenario des Programms (oder einen neuen Fall) wählt; die Dokumente, die seine Fakten zitieren |
| `der Fall betrifft <Konstante>` | den Gegenstand der Fakten, die die Antworten einer Befragung nennen |
| `die Fakten über "<Titel>" sind <Satz>, <Satz>, …` (auch `die Tatsachen über`) | eine Gruppe bearbeitbarer Faktenzeilen, jede mit ihrem Zitat; ein Klick nennt einen fehlenden Fakt |
| `die Beurteilungen sind <Satz>, …` (auch `die Wertungen sind`) | die Fakten mit `; beurteilt`, getrennt |
| `die anderen Fakten können hinzugefügt werden` / `… können nicht hinzugefügt werden` | ob der Fall Fakten anderer Vorlagen nennen darf |
| `jeder Fakt zeigt wer ihn angibt` | das `gemäß` jedes Fakts |
| `das Ergebnis ist die Antwort auf die Abfrage <Name>[, überschrieben mit <Wort>][, in <Einheit>]` | die Antworten der Abfrage; der Wert ihres `welche …` in großer Schrift |
| `das Ergebnis ist ob <Satz>` | ein Ja/Nein-Ergebnis, für die Abfrage, die die Ansicht schreibt |
| `das Ergebnis lautet "<Text>" wenn es zutrifft` / `… wenn es nicht zutrifft` | das Ergebnis in den Worten der Ansicht |
| `das Ergebnis zeigt seine Fundstellen` (auch `seine Zitate`) | die zitierten Schritte des Beweises; jeder öffnet seine Textstelle |
| `das Ergebnis zeigt seine Gründe` | die Fakten, von denen das Ergebnis abhängt; bei einem SCHEITERNDEN Ergebnis **Warum nicht**, die nicht erfüllten Bedingungen (unten) |
| `das Ergebnis zeigt die Stufe die es erreicht` | die Prüfliste der Abschnitte Anwendbarkeit / Frage / Rechtsfolge (§17.4) |
| `das Ergebnis fragt was fehlt` | die Fakten des Falls, nach denen der gescheiterte Beweis gesucht hat; ein Klick nennt jeden |
| `die Fakten werden einzeln abgefragt` | eine Befragung: Der Bildschirm stellt jede Frage nur, solange die Antwort noch davon abhängen kann |
| `die Frage für <Satz> ist "<Text>"` | die Frage nach einem Fakt (und seine Worte in den Gründen und der Umkehrung) |
| `das Ergebnis kann umgekehrt werden[, als "<Text>"]` | die kleinsten Änderungen, die das Ergebnis umkehren (§17.7) |
| `die Umkehrung behält <Satz>, <Satz>, …` | Fakten, die die Umkehrung nie hinzufügt, entfernt oder ändert |
| `der Abschnitt <Name> lautet "<Text>"` | die Prüfliste und „scheitert bei“ in den Worten der Ansicht |
| `die Antworten auf "<Abfragerumpf>" werden aufgelistet als "<Titel>"` | eine Tabelle der Antworten einer anderen Abfrage, mit einer Spalte pro `welche …` |
| `das Ergebnis wird verglichen mit Szenario <Name>` | das Ergebnis eines anderen Szenarios, und wo es scheitert |
| `die Dokumente des Falls werden neben den Fakten angezeigt` | die zitierten Dokumente, offen, mit markierten Textstellen |
| `die Fälle werden mit ihren Ergebnissen aufgelistet` | alle Szenarien, jedes mit Ergebnis und Erwartung, nacheinander ausgeführt |
| `der Fall wird markiert als "<Bezeichnung>" wenn "<Abfragerumpf>"` / `… wenn die Abfrage <Name> eine Antwort hat` | ein Banner über allen Teilen, wenn die Abfrage für den Fall eine Antwort hat (eine Ablehnung, eine Verweisung) |
| `die Zahlen werden angezeigt mit <N> Dezimalstellen` | die Zahlen des Bildschirms mit N Nachkommastellen |
| `der Entwurf lautet "<Text mit {the result}, {the answer}, {the answers}, {the facts}, {the citations}, {the reasons}, {the missing}, {the case}>"` | ein Text aus dem Ergebnis, zum Kopieren |
| `der Entwurf lautet "<Text>" wenn es zutrifft` / `… wenn es nicht zutrifft` | ein Text für jeden Ausgang: Bewilligung und Ablehnung |

Die Platzhalter eines Entwurfs (`{the result}`, `{the reasons}` …) behalten ihre englische
Form, auch in einer deutschen Ansicht; der Text um sie herum ist frei.

- **Die Prüfung kontrolliert die Ansicht.** Fehler sind: ein Satz, der zu keiner Form
  passt (`view_unknown_sentence`); ein Satz keiner Vorlage (`view_unknown_template`); eine
  Abfrage oder ein Szenario, die das Programm nicht hat (`view_unknown_query`,
  `view_unknown_scenario`); eine Frage nach einer Tabelle, die keine Abfrage ist
  (`view_bad_question`); zwei Ansichten mit einem Namen (`view_duplicate_name`).
  Warnungen sind: eine Beurteilung ohne `; beurteilt` (`view_not_judged`); ein Fakt, den
  der Fall nennen darf, den aber auch Regeln folgern (`view_derived_fact`); kein Ergebnis
  (`view_no_result`); ein doppelter Satz (`view_said_twice`); eine Überschrift, nach der
  die Abfrage nicht fragt (`view_headed_by_unknown`); die Prüfliste in einem Programm ohne
  die reservierten Abschnitte (`view_stage_without_sections`); Zitate oder Dokumente in
  einem Programm, das nichts zitiert (`view_nothing_cited`); ein Abschnitt, den das
  Programm nicht hat (`view_unknown_section`); ein festgehaltener Fakt, den die Regeln
  folgern (`view_keeps_derived`).
- **Warum nicht.** Scheitert ein Ergebnis, listet das Feld der Gründe die
  **Bedingungen, die der Fall nicht erfüllt hat** (`le_why_not.pl`). Das System liest sie
  aus der Erklärung des Scheiterns und folgt nur den Versuchen, die am NÄCHSTEN kamen: denen,
  in denen die meisten Bedingungen vor der gescheiterten wahr waren. Jede Bedingung ist
  entweder **nicht angegeben** (ein Fakt, den der Fall nennen könnte, aber nicht nennt)
  oder **nicht erfüllt** (ein falscher Vergleich, eine Verneinung, deren Gegenstand wahr
  ist, ein Fakt mit einem anderen Wert, eine gegenteilig festgehaltene Beurteilung, oder
  etwas, das keine Regel folgert). Der Bildschirm zeigt jede Bedingung mit der Regel, die
  nach ihr fragt, deren Herkunft und den verglichenen Fakten.
- **Den Fall bearbeiten.** Ändert man einen Fakt, veralten die Ergebnisse, und die
  Schaltfläche **Neu auswerten** erscheint; die Eingabetaste wirkt ebenso. Das Feld
  **automatisch** wertet nach jeder Änderung neu aus. Danach hebt der Editor geänderte
  Antworten hervor und streicht weggefallene durch. Einen Wert, den die Regeln an seiner
  Stelle nicht verwenden können (eine Zahl in Anführungszeichen, ein als Zahl
  geschriebener Text, ein Wert, der einem geprüften Wert fast gleicht), meldet der Editor
  über dem Ergebnis; dieselbe Prüfung auf den Szenarien eines Programms ergibt die Warnung
  `mistyped_value`.
- **Die automatische Ansicht.** Erklärt ein Programm keine eigene Ansicht, bietet die
  Kurzansicht eine an (`view=*`), die das System erst beim Öffnen berechnet
  (`le_views:automatic_view/3`).
- **LE-Ansicht erzeugen** im LE-Assistenten fügt eine erste Ansicht hinzu, aus dem
  Programm selbst gebildet, und schlägt dann eine Anfrage vor, um sie zu verbessern.

Ein Tutorial, das eine Ansicht Schritt für Schritt aufbaut, ist
[IntroducingLEViews](../tutorials/views.md) (auf Englisch). Englische Beispiele sind die
Ansichten von `examples/regulatory/eu261_integration.le`, `flip_housing.le`,
`judged_damage.le` und `sections_benefit.le`.

### 17.11 Fallsuchen: alle Fälle, und Eigenschaften
```le
Abfrage faelle ist:
    welche Fälle bewirken, dass
        eine Person Mietzuschuss erhält.

Abfrage eigenschaft ist:
    gibt es einen Fall, in dem
        eine Person Mietzuschuss erhält
        und die Person andere Leistungen erhält.
```
Ein **Fall** ist das, was ein Szenario sagen muss, damit ein Ziel wahr wird: die Fakten,
die das Szenario nennt, die Fakten, die es nicht nennen darf, und die Werte, die diese
Fakten haben müssen. Ein Szenario testet einen Fall; eine Fallsuche untersucht alle
Fälle, die ein Programm zulässt, ohne Szenario. Die Sätze nach `bewirken, dass` und
`in dem` stehen mit dem Verb am Ende.

- **`welche Fälle bewirken, dass G`** (auch `welcher Fall bewirkt, dass`) listet jeden
  Fall, in dem G wahr ist. Jede Antwort ist ein Fall in allgemeinen Worten, und nennt die
  Szenarien des Programms, die ihn erfüllen, oder sagt, dass keines ihn abdeckt. Ein Fall,
  den kein Szenario abdeckt, ist ein Fall, den die Tests des Programms nie versucht haben.
  Für die Fälle, in denen G scheitert, fragt man nach `es ist nicht der Fall, dass G`.
- **`gibt es einen Fall, in dem G`** (auch `kann es der Fall sein, dass`) sucht einen Fall,
  der eine Eigenschaft verletzt. G ist die Lage, die nie eintreten darf. Gibt es keinen
  solchen Fall, sagt die eine Antwort das, und ob die Suche alle Fälle untersucht hat
  (`es gibt keinen solchen Fall: die Suche hat jeden Fall erfasst`) oder an einer Grenze
  angehalten hat (`innerhalb der Grenzen der Suche wurde kein solcher Fall gefunden`). Ein
  Szenario kann diese Antwort erwarten, und die Eigenschaft wird so zu einem Test des
  Programms:
  ```le
      eigenschaft erwartet die Antworten ["es gibt keinen solchen Fall: die Suche hat jeden Fall erfasst"].
  ```
- **Im Editor.** **Sonstiges → Fälle suchen** stellt eine der beiden Suchen über die
  gewählte Abfrage, in einem Dialog, in dem man den Satz bearbeiten kann.
- **Ein fertiges Szenario.** Zu jedem Fall gehört ein Szenario, das ihn erfüllt; die
  Suche wählt die Individuen (`person_1`) und die Werte. Ein Fall, den kein Szenario
  abdeckt, hat im Editor die Schaltfläche **Als Szenario hinzufügen**, die das Szenario
  mit dem Namen `fall_2` (oder dem nächsten freien) einfügt.
- **Welche Fakten ein Fall nennen kann.** Fakten der Szenariovorlagen, wie bei einer
  Umkehrung (§17.7): der Vorlagen mit `; undefiniert` oder `; beurteilt`, sonst der
  Vorlagen, die keine Regel folgert. Nennt das Programm selbst die Fakten einer Vorlage
  (etwa eine Tabelle von Sätzen), liest die Suche die Vorlage aus diesen Fakten. Die
  Integritätsbedingungen des Programms (§3.3) entfernen die Fälle, die sie verbieten.
- **Wie die Suche arbeitet.** Die Suche ist das Schließen von Logical English selbst, auf
  einem leeren Szenario: Braucht es einen Fakt einer Szenariovorlage, nimmt es ihn an;
  braucht es die Abwesenheit eines Fakts, merkt es sich jeden Weg, auf dem er wahr werden
  könnte, und stellt am Ende sicher, dass keiner wahr ist. Ein Vergleich auf einer noch
  unbekannten Zahl wird zu einer Bedingung über diese Zahl, die ein Constraint-Löser
  (`library(clpq)` von SWI-Prolog) verwaltet; Datumsvergleiche löst die Suche ebenso, in
  Tagen. Zwei Fakten einer Vorlage, deren letzte Leerstelle einen Wert hat, oder einer
  Vorlage mit `; ein Wert` (§2.1.8), liest die Suche als einen Fakt.
- **Was die Suche nicht genau tut**, sagt jede Antwort in einem Hinweis: eine Summe oder
  Anzahl über angenommene Fakten, ein `für alle Fälle` über angenommene Fakten, eine
  Bedingung, die sie nicht lösen konnte, oder eine erreichte Grenze. Vier
  Prolog-Einstellungen setzen die Grenzen: `le_cases_max` (200 Fälle),
  `le_cases_seconds` (60 Sekunden), `le_cases_max_negation_proofs` (40) und
  `le_cases_max_denials` (64).
- **Die Wörter der Antwort.** Eine Antwort der Fallsuche beschreibt die Individuen mit
  dem Artikel, den die Vorlagen ihrem Typ geben:
  `Fall 1 von 1: eine Person ist ansässig und die Person hat ein geringes Einkommen;
  abgedeckt durch Szenario rui` (§18.14).
- **Ohne geschriebene Abfrage:** Wie jeden Abfragerumpf kann man eine Fallsuche auch in
  das Feld für eigene Abfragen des Editors tippen.

Englische Beispiele sind `examples/regulatory/case_search.le` und die Abfrage `rn cases`
von `examples/regulatory/medicare/aeds_cases.le`.

## 18. Deutsche Wortstellung
Dieser Abschnitt hat in der englischen Referenz keine Entsprechung. Er beschreibt, wie
Logisches Deutsch die Wortstellung und die Formen des Deutschen liest: Was es liest, wie
es Antworten schreibt, und was es nicht liest. Die Einstellungen dazu sind die
Sprachspalten von `i18n/languages.csv` (`word_order`, `separable_prefixes`,
`negation_words`, `clause_commas`, `inflection_endings`, `noun_endings`,
`genitive_preposition`, `contractions`, `value_contractions`, `sentence_capitals`,
`dotted_dates`), beschrieben in `i18n/README.md`. Die Regressionstests sind
`testing/test_multilingual_de.pl`. Die Beispiele dieses Abschnitts stammen aus
`examples/de/` und aus diesen Tests.

### 18.1 Die Vorlage ist ein Hauptsatz
**Form.** Jede Vorlage steht als Aussagesatz, mit dem gebeugten Verb an zweiter Stelle:

<!-- from: examples/de/staatsangehoerigkeit.le lines 6-17 -->
```le
Die Vorlagen sind:
*eine Person* erwirbt zu *einem Zeitpunkt* die britische Staatsangehörigkeit,
*eine Person* wurde am *Datum* in *einem Ort* geboren,
*ein Zeitpunkt* liegt nach dem Inkrafttreten der maßgeblichen Regelung,
*eine Person* ist die Mutter *einer Person*,
*eine Person* ist der Vater *einer Person*,
*eine Person* besitzt zu *einem Zeitpunkt* die britische Staatsangehörigkeit,
*eine Person* besitzt ab *einem Zeitpunkt* die britische Staatsangehörigkeit,
*eine Person* ist zu *einem Zeitpunkt* im Vereinigten Königreich niedergelassen,
*eine Person* ist ab *einem Zeitpunkt* im Vereinigten Königreich niedergelassen,
*eine Person* erklärt, dass *ein Satz*,
*eine Person* ist zur Feststellung der Vaterschaft befugt.
```

**Bedeutung.** Die Stellung der Vorlage ist die Grundform. Ein Fakt in einem Szenario,
der Kopf einer Regel und eine Abfrage stehen in dieser Stellung. Die Artikel der
Leerstellen (`*einem Zeitpunkt*`, `*einer Person*`) stehen im Kasus, den der Satz
verlangt; für das System bedeuten `*ein Zeitpunkt*` und `*einem Zeitpunkt*` dieselbe
Leerstelle vom Typ `Zeitpunkt`. Eine Leerstelle darf auch ohne Artikel nach einer
Kurzform stehen: `am *Datum*` ist dieselbe Leerstelle wie `an *einem Datum*` (§18.12).
Feste Wörter mit Artikel (`nach dem Inkrafttreten der maßgeblichen Regelung`, `im
Vereinigten Königreich`) gehören zur Vorlage und lauten in jedem Satz genau so.

**Zeitangaben in der Rechtssprache.** Für einen Zeitpunkt schreibt die Rechtssprache
`zu einem Zeitpunkt`, für den Beginn eines Zustands `ab einem Zeitpunkt` und für einen
Tag `am *Datum*`. Das Beispiel hat dafür verschiedene Vorlagen und verbindet sie mit
einer Regel: Wer ab einem Zeitpunkt die Staatsangehörigkeit besitzt, besitzt sie zu
jedem späteren Zeitpunkt.

**Das Verb im Präsens.** Das Englische unterscheidet die einfache Form und die
Verlaufsform (*smokes*, *is smoking*); das Deutsche nicht. Beide werden zu `raucht`:
`*ein Wesen* raucht`. Schreiben Sie keine Vorlage mit `ist` und einem Adjektiv, wenn
ein Verb gemeint ist: `*ein Wesen* ist rauchig` beschreibt eine Eigenschaft (nach Rauch riechend), nicht das Rauchen.

### 18.2 Das Verb am Ende: nach `wenn`, `falls`, `dass` und `ob`
**Form.** In einem Nebensatz steht das gebeugte Verb am Ende, wie im Deutschen:
nach `wenn` und `falls`, nach `und` und `oder` innerhalb der Bedingungen, nach `dass`,
`ob`, `so dass` und `in denen`, und in `es nicht der Fall ist, dass`.

**Bedeutung.** Passt ein Satz, so wie er steht, zu keiner Vorlage, versucht das System
ihn noch einmal mit seinem letzten Wort an einer früheren Stelle. So wird
`die Person an diesem Zeitpunkt im Vereinigten Königreich geboren wurde` zu
`die Person wurde an diesem Zeitpunkt im Vereinigten Königreich geboren`. Das Verb rückt dabei
nie in eine Wortgruppe mit Artikel hinein. Ein Satz in der Stellung der Vorlage ist nach
`wenn` ebenfalls richtig (`falls die Person ist reich`); das System liest beide Formen.

**Beispiel.** Die Regel des Staatsangehörigkeitsbeispiels, mit dem Verb am Ende jeder
Bedingung:

<!-- from: examples/de/staatsangehoerigkeit.le lines 21-27 -->
```le
Eine Person erwirbt zu einem Zeitpunkt die britische Staatsangehörigkeit,
wenn die Person an diesem Zeitpunkt im Vereinigten Königreich geboren wurde
    und der Zeitpunkt nach dem Inkrafttreten der maßgeblichen Regelung liegt
    und eine andere Person die Mutter der Person ist
        oder die andere Person der Vater der Person ist
    und diese andere Person zu diesem Zeitpunkt die britische Staatsangehörigkeit besitzt
        oder diese andere Person zu diesem Zeitpunkt im Vereinigten Königreich niedergelassen ist.
```

Nach `dass` gilt dasselbe, auch in einer Meta-Vorlage (§11), und ebenso in einer
Allaussage:

<!-- from: examples/de/gluecklicher_drache.le lines 23-28 -->
```le
Ein Wesen ist glücklich,
    wenn das Wesen ein Drache ist
    und für alle Fälle, in denen
        das Wesen ein Elternteil eines anderen Wesens ist,
        gilt, dass
        das andere Wesen gesund ist.
```

Auch die Systemvorlagen (§7) stehen in einem Nebensatz mit dem Verb am Ende:
`und der Betrag mindestens 1.000 ist`, `und der andere Zeitpunkt nicht nach dem Zeitpunkt liegt`,
`wenn das Minimum von dem Betrag und dem zweiten Betrag der dritte Betrag ist`.

**Grenzen.**
- Eine Abfrage und ein Fakt stehen in der Stellung der Vorlage.

### 18.3 Trennbare Verben
**Form.** Eine Vorlage mit einem trennbaren Verb steht als Hauptsatz, mit dem Präfix am
Ende: `*eine Erklärung* geht *einem Empfänger* zu`,
`*ein Empfänger* weist *eine Erklärung* zurück`. Im Nebensatz schreibt man das Verb als
ein Wort: `wenn die Erklärung einem Empfänger zugeht`.

**Bedeutung.** Steht am Ende eines Nebensatzes ein Wort, das mit einem der Präfixe von
`separable_prefixes` beginnt, versucht das System es als Verb und, getrennt, sein Präfix
am Ende (`zugeht` → `geht … zu`). Die Präfixe sind `zurück`, `zusammen`, `entgegen`,
`wieder`, `durch`, `statt`, `unter`, `über`, `fest`, `fort`, `nach`, `teil`, `frei`,
`bei`, `auf`, `aus`, `ein`, `mit`, `vor`, `weg`, `her`, `hin`, `ab`, `an`, `um` und `zu`.

**Beispiel.**

<!-- from: testing/test_multilingual_de.pl lines 265-267 -->
```le
Eine Erklärung wird an einem Datum wirksam,
    wenn die Erklärung einem Empfänger an dem Datum zugeht,
    es sei denn, der Empfänger weist die Erklärung zurück.
```
Mit den Fakten `Kündigung1 geht Meier am 02.03.2026 zu.`,
`Kündigung2 geht Schulz am 03.03.2026 zu.` und `Schulz weist Kündigung2 zurück.` antwortet
die Abfrage `welche Erklärung wird an welchem Datum wirksam` mit
`Kündigung1 wird am 2026-03-02 wirksam`. Mit `es sei denn, dass der Empfänger die
Erklärung zurückweist` gilt dasselbe.

### 18.4 Das Verb vorn: nach `dann` und `anfangs` (LE für LPS)
**Form.** In Logical English für LPS steht nach einem Wort, das die erste Stelle
einnimmt, das Verb vor dem Subjekt: `dann wird das Feuer bekämpft`,
`Anfangs gibt es ein Feuer.` Eine Zeitangabe darf vor den letzten Wörtern stehen.

**Bedeutung.** Passt ein Satz, so wie er steht, zu keiner Vorlage, versucht das System
auch, sein erstes Wort an eine spätere Stelle zu rücken.

**Beispiel.** Aus `examples/de/feuer.le` in LPS2:
```le
Anfangs gibt es ein Feuer.

Wenn es zu einem ersten Zeitpunkt ein Feuer gibt,
dann wird das Feuer vom ersten Zeitpunkt bis zu einem zweiten Zeitpunkt bekämpft.
```
Die Vorlagen sind `das Feuer wird bekämpft` und `es gibt ein Feuer`. Logical English für
LPS beschreibt die Zeiten (`le-for-lps.md` in LPS2).

### 18.5 Verneinung mit `nicht`
**Form.** Ein Satz mit `nicht` (oder `nicht mehr`) in einer Bedingung:
`und die Person nicht das siebente Lebensjahr vollendet hat`, `und das Wesen nicht raucht`.

**Bedeutung.** Der Satz ist die Verneinung desselben Satzes ohne das Wort, wenn der Satz
ohne das Wort ein Satz einer Vorlage ist und das Wort nicht selbst zur Vorlage gehört. Er
bedeutet dasselbe wie `es ist nicht der Fall, dass …`: Der Satz ist aus den Regeln und
Fakten des Programms nicht beweisbar. Gehört `nicht` zu den Wörtern einer Vorlage (etwa
in einer Vorlage mit `; Gegenteil:`, §15.1), ist es ein gewöhnliches Wort.

**Beispiel.**

<!-- from: testing/test_multilingual_de.pl lines 261-263 -->
```le
Eine Person ist geschäftsunfähig,
    wenn die Person ein Mensch ist
    und die Person nicht das siebente Lebensjahr vollendet hat.
```
Mit den Fakten `Max ist ein Mensch.`, `Otto ist ein Mensch.` und
`Otto hat das siebente Lebensjahr vollendet.` antwortet die Abfrage
`welche Person ist geschäftsunfähig` mit `Max ist geschäftsunfähig`.

**Prüfungen und Grenzen.**
- `nicht` verneint nur in Bedingungen. Ein Szenariofakt `Ben ist nicht traurig.` ist keine
  Verneinung; man schreibt `es ist nicht der Fall, dass Ben traurig ist.` (§3).
- **`kein` ist keine Verneinung.** In `kein Vermieter dem Mieter die Untervermietung
  untersagt hat` wird `kein` Teil eines Namens; die Prüfung meldet `negation_in_name`
  („Der Name 'kein' enthält das Wort 'kein': Der Satz wurde nicht als Verneinung
  gelesen …“). Man schreibt `es ist nicht der Fall, dass ein Vermieter dem Mieter die
  Untervermietung untersagt hat`.
- Dieselbe Warnung erscheint für die übrigen Wörter der Klasse `negation_word` in einem
  Namen: `keine`, `weder`, `niemals`, `nie`, `niemand`, und `nicht`, wo das System es
  nicht als Verneinung lesen konnte.

### 18.6 Ausnahmen: `es sei denn,` und verwandte Formen
**Form.** `Kopf, wenn Bedingungen, es sei denn, Ausnahme.` Nach `es sei denn,` steht ein
Hauptsatz (`es sei denn, der Empfänger weist die Erklärung zurück`) oder ein Nebensatz mit
`dass` und dem Verb am Ende (`es sei denn, dass die Erklärung rechtzeitig widerrufen
wird`). Gleichbedeutend sind `sofern nicht`, `soweit nicht`, `wenn nicht` und
`außer wenn`, jeweils mit dem Verb am Ende: `…, sofern nicht der Antrag verspätet ist`.
Weitere Ausnahmen schließen sich mit `und es sei denn` (usw.) an.

**Bedeutung.** Die Ausnahme ist eine verneinte Bedingung: Der Kopf gilt, wenn die
Bedingungen gelten und die Ausnahme nicht bewiesen ist (§4).

**Beispiel.** Siehe §18.3 und, mit `dass`, die Regel der
[Einführung](../tutorials/intro-de.md#ausnahmen-mit-es-sei-denn).

### 18.7 Kommas zwischen Sätzen
**Form.** Ein Komma, das im Deutschen nur Sätze trennt, ist erlaubt: vor `wenn`, `falls`,
`nur`, `sofern`, `soweit`, `außer`, `und`, `oder`, `dass`, `ob`, `dann`, `so`,
`andernfalls`, `sonst`, `weil`, `sobald`, `gilt`, `in denen`, `in dem`, `in der`,
`für den`, `für die`, `für das` und `es sei denn`, und nach `es sei denn`.

**Bedeutung.** Das System entfernt diese Kommas beim Lesen. Ein Komma vor einem anderen
Wort bleibt: Es gehört zum Satz oder trennt Herkunftsangaben (§17.1.1) und Listenelemente.
In einer Liste steht nach jedem Komma ein Leerzeichen (`[1, 5]`), weil ein Komma zwischen
zwei Ziffern das Dezimalkomma ist (§18.13). In den festen Sätzen einer Ansicht steht vor
`wer` und `die` kein Komma (§17.10).

### 18.8 Großschreibung, Namen und Kürzel
**Form.** Das erste Wort einer Zeile darf großgeschrieben sein, wo es das erste Wort eines
Schlüsselworts ist (`Die Vorlagen sind:`, `Wenn …`) oder einen Satz beginnt
(`Eine Person erwirbt …`, `Die Kündigung geht Frau Berg zu.`). Die Nomen der
Schlüsselwörter schreibt man groß, wie in den Tabellen dieses Dokuments
(`Szenario`, `Abfrage`, `Wissensbasis`).

**Bedeutung.**
- Ein großgeschriebener Artikel am Satzanfang ist derselbe Artikel: `Die Kündigung` und
  `die Kündigung` sind derselbe Name.
- **Ein Name** ist ein Wort oder mehrere, groß oder klein geschrieben: `Bob`,
  `Frau Adler`, `Posten 74`. Ein kurzes großgeschriebenes Wort (`Bob`, `Rad`) ist auf
  Deutsch ein Name, keine Variable.
- **Ein Kürzel** für eine Variable besteht nur aus Großbuchstaben, auch mit Ziffern:
  `eine Person X`, `ein Betrag B`, `ein Zeitpunkt T1` (§6.1).

### 18.9 Gebeugte Qualifizierer
**Form.** Ein Qualifizierer (§6.1) ändert seine Endung mit Artikel und Kasus:
`eine andere Person`, `die andere Person`, `der anderen Person`; `ein erster Zeitpunkt`,
`der erste Zeitpunkt`, `dem ersten Zeitpunkt`.

**Bedeutung.** Alle Formen mit den Endungen `-e`, `-er`, `-es`, `-en` und `-em`
bezeichnen dieselbe Variable. Die Qualifizierer sind die Ordnungszahlen `erste` bis
`zehnte` und `andere`, `weitere`, `neue`, `vorherige`, `nächste`, `aktuelle`, `letzte`,
`gleiche`, `selbe`, `ursprüngliche`, `einzige` und `gegebene` (Klasse `qualifier` von
`i18n/keywords.csv`, mit allen Formen).

**Hinweisende Artikel.** `dieser`, `diese`, `dieses`, `diesem` und `diesen` sind für das
System bestimmte Artikel: `diese andere Person` ist dieselbe Variable wie `die andere
Person`, und `zu diesem Zeitpunkt` ist `zu dem Zeitpunkt`.

**Beispiel.**

<!-- from: examples/de/staatsangehoerigkeit.le lines 37-40 -->
```le
Eine Person ist der Vater einer anderen Person,
wenn eine dritte Person erklärt,
    dass die Person der Vater der anderen Person ist
    und die dritte Person zur Feststellung der Vaterschaft befugt ist.
```

### 18.10 Endungen der Nomen
**Form.** Das Nomen einer Variablen darf in einem anderen Kasus eine Endung hinzufügen:
`ein Kunde` … `den Kunden`; `ein Betrag` … `des Betrags`; `ein Mieter` …
`des Mieters`.

**Bedeutung.** Eine Wortgruppe bezeichnet eine schon eingeführte Variable, wenn sich ihr
Nomen nur um eine der Endungen `-n`, `-en`, `-s`, `-es`, `-e`, `-ses` oder `-ns` vom
Nomen der Variablen unterscheidet. Das gilt nur für Variablen, nicht für Namen (§18.15).

**Beispiel.**

<!-- from: testing/test_multilingual_de.pl lines 160-161 -->
```le
ein Kunde hat einen Betrag erhalten,
    wenn eine Person den Betrag an den Kunden zahlt.
```
Die Vorlage lautet `*eine Person* zahlt *einen Betrag* an *einen Kunden*`. Mit dem Fakt
`alice zahlt 5 an carl.` antwortet die Abfrage `welcher Kunde hat welchen Betrag erhalten`
mit `carl hat 5 erhalten`.

**Grenze.** Ein substantiviertes Adjektiv ändert seine Endung mit dem Artikel (`ein
Beamter`, `der Beamte`; `ein Dritter`, `der Dritte`), und das System erkennt die Formen
nicht als dieselbe Variable. Die Prüfung meldet `near_variable_name` („'der Beamte' wird
als Name gelesen, aber die Regel hat die Variable 'Beamter', die sich davon nur in der
Endung unterscheidet“). Man gibt der Variablen ein Kürzel:
```le
Ein Beamter B ist vereidigt, wenn B einen Eid leistet.
```

### 18.11 Der Genitiv: `von` und `des`
**Form.** Eine Vorlage darf eine Leerstelle im Genitiv haben:
`*eine Person* ist die Mutter *einer Person*`, `die Bestellung *eines Kunden* ist wirksam`.
Eine Regel schreibt die Variable im Genitiv (`die Mutter der Person`,
`die Bestellung des Kunden`). Vor einem Namen steht `von` oder `des`:
`Alice ist die Mutter von John.`, `die Bestellung von Kunz ist wirksam.`,
`die Bestellung des Lang ist wirksam.`

**Bedeutung.** Ein Wert, der mit `von` oder `des` beginnt (`genitive_preposition`), ist
in einer solchen Leerstelle der Wert ohne dieses Wort: `von Kunz` füllt die Leerstelle
mit `Kunz`. Ein Artikel bleibt stehen, wo die Wortgruppe eine Variable der Regel ist
(`des Kunden`).

**Beispiel.**

<!-- from: testing/test_multilingual_de.pl lines 269-272 -->
```le
Ein Kunde ist ein Großkunde,
    wenn die Bestellung des Kunden wirksam ist
    und der Kunde einen Betrag schuldet
    und der Betrag mindestens 1.000 ist.
```
Mit `die Bestellung von Kunz ist wirksam.`, `Kunz schuldet 1.250,50.`,
`die Bestellung des Lang ist wirksam.` und `Lang schuldet 999,99.` antwortet die Abfrage
`welcher Kunde ist ein Großkunde` mit `Kunz ist ein Großkunde`.

**Grenzen.**
- Ein Name mit Artikel lässt sich in einer Genitiv-Leerstelle nicht verwenden: `des
  Eimers` ist für das System `Eimers`, nicht der Name `der Eimer`. In einer
  Genitiv-Leerstelle verwendet man Namen ohne Artikel, mit `von` (`der Verwendungszweck
  von Posten 74`).

### 18.12 Kurzformen: `am`, `im`, `zum` …
**Form.** `am`, `im`, `zum`, `zur`, `vom`, `beim`, `ins` und `ans` stehen für `an dem`,
`in dem`, `zu dem`, `zu der`, `von dem`, `bei dem`, `in das` und `an das` (`contractions`).

**Bedeutung.** Eine Vorlage mit `an *einem Datum*` passt zu `an dem Datum` in einer
Regel und zu `am 09.10.2021` in einem Fakt. Vor einer Zahl oder einem Datum steht die
Kurzform nur für die Präposition (`am 2021-10-09` ist `an 2021-10-09`;
`value_contractions`). Dasselbe gilt vor einer Leerstelle in einer Vorlage: `am *Datum*`
ist `an *einem Datum*`. Ein bestimmter Artikel direkt vor einem Datum gehört nicht zum
Wert: `Der 09.10.2021 liegt nach …` und `ab dem 09.10.2021` geben der Leerstelle das
Datum. Eine Antwort schreibt vor einem Datum wieder die Kurzform:
`John erwirbt zum 2021-10-09 die britische Staatsangehörigkeit`. Das gilt nur vor einem
Datum: Vor einer Zahl schreibt eine Antwort die Präposition allein
(`Alice hat ein Gehalt von 1250000`).

### 18.13 Zahlen und Daten
**Form.**
- Zahlen in deutscher Schreibweise: Punkt als Tausendertrennzeichen in Dreiergruppen,
  Komma vor den Nachkommastellen: `1.250.000`, `10.000,50`, `1,5`, `0,2`.
- In einer Liste steht nach jedem Komma ein Leerzeichen: `[1, 5]`.
- Daten als `2026-03-02` oder als `02.03.2026` (Tag.Monat.Jahr).
- Die Einheit gehört in die Vorlage: `… beträgt *einen Betrag* Euro`.

**Prüfungen.** Eine Zahl mit Punkt als Dezimalzeichen (`1.5`), mit Leerzeichen
(`1 000`), mit Währungszeichen (`1.250,50 €`) und ein Datum mit Monatsnamen
(`2. März 2026`) sind für Logisches Deutsch keine Zahlen oder Daten: Das System liest sie
als Namen, und die Prüfung warnt mit `name_like_number` („'1.5' sieht aus wie eine Zahl,
ein Betrag oder ein Datum, wird aber als Name gelesen …“). Ein Punkt beendet den Satz:
`das 18. Lebensjahr` zerbricht den Satz (Fehler `missing_template`); man schreibt
`das achtzehnte Lebensjahr`.

**Beispiel.**

<!-- from: examples/de/verguetung.le lines 13-20 -->
```le
Eine Person hat eine Gesamtvergütung von einem Betrag,
    wenn die Person ein Gehalt von einem Grundbetrag hat
    und die Person einen Bonus von einem Bonusbetrag hat
    und der Betrag = der Grundbetrag + der Bonusbetrag.

Eine Person ist ein Spitzenverdiener,
    wenn die Person eine Gesamtvergütung von einem Betrag hat
    und der Betrag mindestens 1.000.000 ist.
```

### 18.14 Wie Antworten und Erklärungen geschrieben sind
Eine Antwort und eine Erklärung schreiben jeden Satz aus seiner Vorlage, mit den
gefundenen Werten. Daraus folgen diese Eigenheiten; eine Erwartung (§12) schreibt die
Antwort genau so.

| Eigenheit | Programm | Antwort oder Erklärung |
|---|---|---|
| Jeder Satz in der Stellung der Vorlage, auch eine Bedingung | `wenn Herr Adler Bello hält` | `Herr Adler hält Bello` |
| Ein Satz nach `dass` in der Stellung der Vorlage, ohne Komma | `Alice erklärt, dass Harry der Vater von John ist.` | `Alice erklärt dass Harry ist der Vater von John` |
| Eine verneinte Bedingung einer Abfrage ebenso | `und es ist nicht der Fall, dass die Person traurig ist` | `… und es ist nicht der Fall dass Anna ist traurig` |
| Zahlen ohne Tausenderpunkte, mit Dezimalkomma | `Bob hat einen Bonus von 10.000,50.` | `Bob hat eine Gesamtvergütung von 100000,5` |
| Daten mit dem Jahr zuerst, mit Kurzform | `John wurde am 09.10.2021 … geboren.` | `John wurde am 2021-10-09 … geboren` |
| Eine offene Leerstelle mit dem Artikel ihrer Vorlage | `wenn die Person ab einem anderen Zeitpunkt die … besitzt` | `Bea besitzt ab einem Zeitpunkt die …` |
| Rechenschritte einer Erklärung mit Dezimalpunkt | `der Betrag = der Grundbetrag + der Bonusbetrag` | `100000,5 = 90000+10000.5` |

In einer Erwartung:
- ist eine Antwort mit Genitiv-Leerstelle mit oder ohne `von` gleich
  (`"das Einkommen von Carla ist 30000"` und `"das Einkommen Carla ist 30000"`
  bestehen);
- schreibt man Zahlen ohne Tausenderpunkte: `"… von 1.750.000"` besteht nicht;
- schreibt man Daten mit dem Jahr zuerst.

Die Programme selbst sind von diesen Eigenheiten nicht betroffen; sie betreffen nur den
Wortlaut der Ausgabe.

### 18.15 Was Logisches Deutsch nicht liest
Logisches Deutsch liest viele deutsche Sätze, aber nicht alle. Die Tabelle nennt, was
nicht gelesen wird, was dann geschieht, und was man stattdessen schreibt. Weil einige
Fälle **ohne Meldung** zu einer falschen oder leeren Antwort führen, gehört zu jedem
Szenario eine Erwartung (§12): Ein falsch gelesener Satz zeigt sich dann als
fehlgeschlagener Test.

| Nicht gelesen | Was geschieht | Stattdessen |
|---|---|---|
| `kein` als Verneinung: `wenn kein Vermieter … untersagt hat` | Warnung `negation_in_name` | `wenn es nicht der Fall ist, dass ein Vermieter … untersagt hat` |
| `nicht` in einem Szenariofakt: `Ben ist nicht traurig.` | Warnung `negation_in_name`, Fehler `missing_template` | `es ist nicht der Fall, dass Ben traurig ist.` |
| Ein substantiviertes Adjektiv in zwei Formen: `ein Beamter` … `der Beamte` | Warnung `near_variable_name` | Ein Kürzel: `Ein Beamter B ist vereidigt, wenn B …` |
| Ein Name in zwei Kasus: `das Vereinigte Königreich`, `dem Vereinigten Königreich` | Zwei verschiedene Namen; manchmal Warnung `unread_value` | Den Namen immer in derselben Form schreiben, oder als feste Wörter der Vorlage (`im Vereinigten Königreich`) |
| Ein Name mit Artikel in einer Genitiv-Leerstelle: `des Eimers` | Ein anderer Name (`Eimers`); keine Meldung | Ein Name ohne Artikel, mit `von`: `von Posten 74` |
| Zwei Leerstellen ohne Wort dazwischen: `*ein Verkäufer* verkauft *einem Käufer* *eine Sache*` | Warnung `adjacent_places`; kein Satz passt | `*ein Verkäufer* verkauft *eine Sache* an *einen Käufer*` |
| `sofern` und `soweit` als Bedingung: `…, sofern die Person volljährig ist` | Die Regel wird ein Fakt mit Variablen (Warnungen `single_variable_fact`, `unmarked_meta_template`); keine Antwort | `wenn` oder `falls`. (`sofern nicht` und `soweit nicht` sind Ausnahmen und werden gelesen, §18.6.) |
| Ein Satz, der mit einem anderen Satzglied beginnt: `Durch die Geburt erwirbt ein Kind …` | Fehler `missing_template` | Die Stellung der Vorlage: `Ein Kind erwirbt durch die Geburt …` |
| Ein Relativsatz: `Eine Person, die in Berlin wohnt, ist geschäftsfähig, wenn …` | **Keine Meldung** zur Regel; sie gibt keine Antwort | Eine Bedingung: `Eine Person ist geschäftsfähig, wenn die Person in Berlin wohnt und …` |
| Ein Pronomen: `wenn sie volljährig ist` | Warnung `unnamed_conclusion_variable`; `sie` ist ein Name | Das Nomen wiederholen: `wenn die Person volljährig ist` |
| Ein Plural: `Anna und Bert sind volljährig.` | Fehler `missing_template` | Ein Fakt pro Individuum |
| Eine Aufzählung von Bedingungen mit Kommas: `wenn die Person … geboren wurde,` / `der Zeitpunkt … liegt und …` | Warnung `unread_condition`; die Bedingung mit dem Komma ist nie wahr | `und` (oder `oder`) am Anfang jeder Bedingung |
| Das Prädikativ zuerst: `wenn die Mutter der Person eine andere Person ist` | Gelesen als `ist ein`; keine eigene Meldung, nur fehlgeschlagene Tests | Die Stellung der Vorlage: `wenn eine andere Person die Mutter der Person ist` |
| Weitere Wörter nach einer Variablen: `zum Zeitpunkt der Geburt` | Ein Name, keine Variable; Warnung `variable_with_more_words` | `zu diesem Zeitpunkt`, wenn der Zeitpunkt schon genannt ist |
| Ein Punkt nach einer Ordnungszahl: `das 18. Lebensjahr` | Der Satz endet am Punkt; Fehler `missing_template` | `das achtzehnte Lebensjahr` |
| Eine Zahl `1.5`, `1 000`, `1.250,50 €`; ein Datum `2. März 2026` | Ein Name; Warnung `name_like_number` | `1,5`, `1.000`, `1.250,50` (Einheit in der Vorlage), `02.03.2026` |
| Eine englische Ressource oder Bibliothek | Fehler `unknown_section` in der Ressource | Eine eigene Ressource in Logischem Deutsch (§14, §14.2) |
| Ein Komma vor `wer` oder `die` in einem Satz einer Ansicht | Fehler `view_unknown_sentence` | Ohne Komma (§17.10) |

## 19. Konstrukte aus den Wortlauten von Versicherungsbedingungen und Gesetzen
Versicherungsbedingungen, Versicherungsscheine und viele Gesetze sagen manches in einer
festen Form: eine Liste nach „einem der folgenden:“, Bedingungen für einen ganzen
Abschnitt, eine Ausnahme, die die Klausel nennt, die sie einschränkt („dieser
Ausschluss gilt nicht für …“), Beträge mit Grenzen und Selbstbeteiligungen, und
Ursachen, die „unmittelbar oder mittelbar“ wirken. Mit den Konstrukten dieses
Abschnitts sagt ein Programm diese Dinge in derselben Form. Jedes ist eine Kurzform von
gewöhnlichem Logical English: Das System verwandelt es in die Bedingungen, die §3 bis §7
beschreiben, und Antworten, Erklärungen und Tests sind die der langen Form. Die
Konstrukte gehören zum Kern von Logical English, und LE für LPS liest sie ebenfalls,
außer wo ein Unterabschnitt etwas anderes sagt. Die Beispiele dieses Abschnitts wurden
auf Deutsch geprüft; die Beispielprogramme in `examples/moreExamples/language/wordings/`
sind englisch.

### 19.1 Wertelisten: `einem der folgenden:`
Eine Bedingung, die mit `einem der folgenden:` endet, ist ein **Stamm**. Jede Zeile
darunter nennt einen Wert, der den Satz vervollständigt:

```le
Regel versicherte_risiken:
wir zahlen für einen Schaden,
    wenn der Schaden beruht auf einem der folgenden:
        Feuer;
        Blitzschlag;
        Sturm;
        Hochwasser; oder
        Leitungswasser
    und es ist nicht der Fall, dass
        der Schaden ausgeschlossen ist.
```

Die Vorlage ist `*ein Schaden* beruht auf *einer Ursache*`. Die Werte füllen die letzte
Leerstelle des Satzes. Der Stamm steht deshalb in der Stellung der Vorlage, mit dem
Verb vorn (`der Schaden beruht auf`), was nach `wenn` ebenfalls richtig ist (§18.2), und
die Leerstelle für die Werte muss die letzte der Vorlage sein. Das System liest die
Bedingung als einen Satz mit einer Variablen in dieser Leerstelle und einer Liste:
`der Schaden beruht auf einer Ursache und die Ursache ist in [Feuer, Blitzschlag, Sturm,
Hochwasser, Leitungswasser]` (§7, `*V1* ist in *V2*`).

- `keinem der folgenden:` sagt, dass der Satz für keinen Wert der Liste wahr ist:
  `es ist nicht der Fall, dass` die beiden Bedingungen oben.
- `allen folgenden:` (auch `alle folgenden:` oder `jedem der folgenden:`) verlangt jeden
  Wert: eine Bedingung für jeden Wert, mit `und` verbunden, etwa
  `der Antragsteller ist im Besitz von allen folgenden:`.
- Die Formen stehen in dem Kasus, den der Satz verlangt; `i18n/keywords.csv` nennt sie
  alle (`einer der folgenden`, `eines der folgenden`, `eine der folgenden`). Die
  Beispiele hier verwenden Vorlagen, die den Dativ verlangen.
- **Eine Liste mit Namen.** Eine Liste, die mehrere Regeln verwenden, kann eine
  Konstante sein (§2.3), und eine Bedingung nennt sie dann mit `einem von` oder
  `keinem von`:
  ```le
  Die Konstanten sind:
      den versicherten Risiken ist [Feuer, Blitzschlag, Sturm, Hochwasser, Leitungswasser].
  ...
  Ein Schaden ist ungewöhnlich,
      wenn der Schaden auf einer Ursache beruht
      und der Schaden beruht auf keinem von den versicherten Risiken.
  ```
  Das System beugt Namen nicht (§18.15). Der Name der Konstanten steht daher so, wie die
  Bedingung ihn schreibt, hier im Dativ nach `von`.
- **Die Stellung von `keinem`.** Eine Bedingung mit `keinem von` oder
  `keinem der folgenden` ist eine Verneinung (§4): Sie steht nach einer Bedingung, die das
  Ding schon nennt (oben `der Schaden auf einer Ursache beruht`). Als erste Bedingung einer
  Regel, die nach `welcher Schaden` gefragt wird, fragt sie, ob der Satz für irgendeinen
  Schaden wahr ist, und gibt keine Antwort, sobald ein Schaden auf einem der Werte beruht.
- **Die Einträge.** Jeder Eintrag ist eine Zeile. Das System entfernt ein `;`, ein `,`,
  ein `; oder` oder ein `; und` am Ende der Zeile und eine Markierung `(a)`, `(1)`,
  `(iv)` oder `a)` am Anfang. (Eine Markierung mit Punkt, etwa `a.`, ist nicht möglich,
  weil ein Punkt einen Satz von Logical English beendet.) Das System teilt einen Eintrag
  nicht an seinen Kommas oder an seinem *oder*, weil die Wörter eines Eintrags sie
  enthalten können: `Grund und Boden, Rasen, Bäume oder Tiere` ist ein Wert, und ein
  Szenario muss genau diesen Wert nennen. Sollen die Werte getrennt sein, steht jeder auf
  einer eigenen Zeile. Ein Wert aus mehreren Wörtern ist ein Wert.
- **Einträge, die keine Werte sind.** Füllen die Einträge nicht dieselbe Leerstelle
  eines Satzes (etwa weil sie Satzteile sind: `sie dauert unbegrenzt an; sie ist nicht
  heilbar`), liest das System die vervollständigten Sätze, mit `oder` verbunden (mit
  `und` bei `allen folgenden`), und gibt den Hinweis `value_list_sentences`. So sieht
  eine Autorin, die eine Werteliste meinte, dass die Werte keine gemeinsame Leerstelle
  füllten.
- Vor der Wendung muss ein Stamm stehen: Eine Zeile, die mit `mindestens eine der
  folgenden Bedingungen` und nichts davor beginnt, ist der gruppierte Block der
  InsurLE-Erweiterungen ([extensions.md](extensions.md) §15.4), der auf seinen Zeilen
  ganze Sätze hat.

Englisches Beispiel: `examples/moreExamples/language/wordings/lists.le`.

### 19.2 Bedingungen eines Abschnitts: `Abschnitt … gilt wenn:`
Versicherungsbedingungen sagen oft einmal, was für eine ganze Gruppe von Klauseln gilt:
„Die folgenden Ausschlüsse gelten für Deckung A“, „Diese Begriffe gelten in diesem
Abschnitt“. Eine Abschnittsmarke (§3.1) kann solche Bedingungen tragen. Sie gelten für
jede Regel des Abschnitts, bis zur nächsten Abschnittsmarke:

```le
Abschnitt Gebäude gilt wenn:
    ein Schaden eine Sache betrifft
    und die Sache zu den Gebäuden gehört
    und der Schaden während der Versicherungsdauer eintritt.

Regel verschleiss:
Ein Schaden ist ausgeschlossen, wenn der Schaden allmählich entsteht.

Regel unbewohnt:
Ein Schaden ist ausgeschlossen,
    wenn die Sache seit mehr als 60 aufeinanderfolgenden Tagen unbewohnt ist
    und der Schaden beruht auf einem der folgenden:
        Leitungswasser; oder
        Diebstahl.
```

Die Bedingungen des Abschnitts stehen wie nach `wenn`, mit dem Verb am Ende (§18.2);
`Abschnitt Gebäude gilt, wenn:` mit Komma liest das System ebenso. Es liest die
Bedingungen des Abschnitts nach dem Kopf jeder Regel und vor den eigenen Bedingungen der
Regel. `Regel verschleiss` bedeutet also: `Ein Schaden ist ausgeschlossen, wenn der
Schaden eine Sache betrifft und die Sache zu den Gebäuden gehört und der Schaden während
der Versicherungsdauer eintritt und der Schaden allmählich entsteht`.

- **Die Dinge des Kopfes.** In den Bedingungen des Abschnitts bezeichnet eine Wortgruppe
  `ein <Ding>` oder `eine <Ding>`, die ein Ding aus dem Kopf der Regel nennt, dieses
  Ding: `ein Schaden` oben ist der Schaden aus dem Kopf jeder Regel. Die anderen
  Wortgruppen mit unbestimmtem Artikel nennen neue Dinge, die die Regeln dann mit dem
  bestimmten Artikel nennen, wie `Regel unbewohnt` `die Sache` nennt.
- **Fakten.** Ein Fakt im Abschnitt wird zu einer Regel mit den Bedingungen des
  Abschnitts: `Ein Schaden ist ein Gebäudeschaden.` bedeutet dort `Ein Schaden ist ein
  Gebäudeschaden, wenn` die drei Bedingungen gelten.
- **Rückausnahmen** (§19.3) im Abschnitt erhalten dessen Bedingungen nicht: Das System
  liest sie in der Regel, die sie einschränken, und die hat sie schon.
- Der Name des Abschnitts wird wie bei jedem Abschnitt festgehalten (§3.1), und die
  Marke `Abschnitt <Name> ist:` (ohne Bedingungen) beendet die Bedingungen des
  Abschnitts davor.
- **LE für LPS.** In einem Kausalgesetz (`wenn … dann …`) stehen die Bedingungen des
  Abschnitts nach den eigenen Bedingungen des Gesetzes, damit das Ereignis, das das
  Gesetz auslöst, sein einziges Ereignis bleibt. Eine Bedingung des Abschnitts, die ein
  Ereignis oder eine Aktion ist, ist ein Fehler (`section_conditions_event`): Sie gäbe
  jedem Gesetz einen zweiten Auslöser.
- Eine Bedingung des Abschnitts, die das System nicht lesen kann, ist ein Fehler an der
  Abschnittsmarke (`section_conditions_unread`), und das System liest die Regeln ohne die
  Bedingungen des Abschnitts.

Englisches Beispiel: `examples/moreExamples/language/wordings/sections.le`.

### 19.3 Rückausnahmen: `Regel … gilt nicht, wenn …`
Auf einen Ausschluss in Versicherungsbedingungen folgt oft eine Ausnahme davon: „Dieser
Ausschluss gilt jedoch nicht für …“. Versicherer nennen das eine **Rückausnahme**
(englisch *write-back*). Eine Rückausnahme ist eine eigene Regel, die die Regel, die sie
einschränkt, mit ihrer Bezeichnung (§15.5) nennt und sagt, wann diese Regel nicht gilt:

```le
Regel selbstfahrende_fahrzeuge mit Quellenangabe die Police bei Artikel IV.5,
    vergleiche "Selbstfahrende Fahrzeuge oder Maschinen einschließlich ihrer Teile und Ausrüstung.":
Ein Anspruchsteil ist ausgeschlossen,
    wenn der Anspruchsteil eine Sache betrifft
    und die Sache ein selbstfahrendes Fahrzeug ist.

Regel nicht_zugelassene_fahrzeuge mit Quellenangabe die Police bei Artikel IV.5,
    vergleiche "Wir decken jedoch selbstfahrende Fahrzeuge oder Maschinen, die nicht für öffentliche Straßen zugelassen sind":
Regel selbstfahrende_fahrzeuge gilt nicht,
    wenn es nicht der Fall ist, dass die Sache für öffentliche Straßen zugelassen ist
    und die Sache hauptsächlich der Versorgung des beschriebenen Grundstücks dient.
```

Das System fügt `und es ist nicht der Fall, dass` und die Bedingungen der Rückausnahme
der Regel hinzu, die sie nennt. `Regel selbstfahrende_fahrzeuge` gibt daher keine Antwort
für eine Sache, die nicht für öffentliche Straßen zugelassen ist und das Grundstück
versorgt.

- **Die Dinge der Regel.** Das System liest die Bedingungen der Rückausnahme in der
  Regel, die sie einschränkt; `die Sache` ist also die Sache dieser Regel. Eine
  Wortgruppe mit unbestimmtem Artikel nennt ein neues Ding, wie in jeder Bedingung.
- **Ausnahmen von Ausnahmen.** Eine Rückausnahme kann eine Bezeichnung haben, und eine
  andere Rückausnahme kann sie nennen. Das System wendet die innerste zuerst an: Die
  Bedingungen der inneren Rückausnahme kommen in die Verneinung, die die äußere hinzufügt.
  Die drei Stufen der Frostklausel einer Wohngebäudeversicherung (Frost; außer bei
  angemessener Sorgfalt; aber bei einem Gebäude mit Sprinkleranlage zählt nur eine
  bestimmte Sorgfalt) sind drei Regeln in
  `examples/moreExamples/language/wordings/writebacks.le`.
- **Eine Regel, die nie gilt.** `Regel unbewohnt gilt nicht.` (ohne Bedingungen)
  entfernt die Regel: Sie gibt nie eine Antwort. So schreibt man einen Nachtrag zum
  Versicherungsschein, der eine Klausel streicht.
- **Ihre Bedeutung.** Eine Rückausnahme sagt nur, dass die Regel, die sie nennt, nicht
  gilt. Sie macht nichts wahr. Sagt eine Rückausnahme „wir decken jedoch …“, kommt die
  Deckung weiter aus der Regel, die sie gewährt; das meinen die Bedingungen mit „ein
  sonst gedeckter Anspruch“.
- **Ein Fakt mit Bezeichnung**, den eine Rückausnahme nennt, wird zu einer Regel, deren
  einzige Bedingung die Verneinung der Rückausnahme ist.
- **Fehler.** Eine Rückausnahme, die keine Regel des Programms nennt
  (`exception_unknown_rule`), Rückausnahmen, die einander im Kreis einschränken
  (`exception_cycle`), und Bedingungen, die das System in der eingeschränkten Regel nicht
  lesen kann (`exception_unread`), sind Fehler an der Rückausnahme.
- Das System hält jede Rückausnahme als `le_exception(Rule, WriteBack, Start, End)` in der
  Wissensbasis fest (§13), für Erklärungen und für den Writer.
- **LE für LPS.** Eine Rückausnahme kann ein Kausalgesetz oder eine reaktive Regel mit
  Bezeichnung nennen (`le-for-lps.md` §3.4 in LPS2). Ihre Bedingungen stehen nach den
  eigenen Bedingungen des Gesetzes, als `holds(not …)` bei einem Fluenten.

Englisches Beispiel: `examples/moreExamples/language/wordings/writebacks.le`.

### 19.4 Betragswendungen: `bis zu`, `abzüglich`, `der niedrigere der beiden`
Eine Regulierungsklausel sagt, wie ein Betrag berechnet wird, in der Reihenfolge der
Berechnung: „der Reparaturaufwand oder der Marktwert, der niedrigere der beiden,
abzüglich der Selbstbeteiligung, bis zur Einzelstückgrenze“. Dieselben Wörter können
der Wert eines Satzes sein:

```le
Regel abrechnung:
die Entschädigung für einen Anspruch ist
    der Reparaturaufwand des Gegenstands oder der Marktwert des Gegenstands, der niedrigere der beiden,
    abzüglich der Selbstbeteiligung,
    bis zur Einzelstückgrenze,
wenn der Anspruch einen Gegenstand betrifft.
```

Hier sind `der Reparaturaufwand *eines Gegenstands* ist *ein Betrag*`, `die
Selbstbeteiligung ist *ein Betrag*` und die anderen Beträge Funktionen (§2.4).

| Wendung | Bedeutung | Das System schreibt |
|---|---|---|
| `A, bis zu L` (auch `höchstens L`) | A, aber nicht mehr als L | `min(A, L)` |
| `A abzüglich D` | der Teil von A über D, und 0, wenn D größer als A ist | `max(A - D, 0)` |
| `A oder B, der niedrigere der beiden` (auch `der kleinere der beiden`) | der kleinere der beiden Werte | `min(A, B)` |
| `A oder B, der höhere der beiden` (auch `der größere der beiden`) | der größere der beiden Werte | `max(A, B)` |
| `der niedrigste der folgenden:` (`der höchste der folgenden:`), ein Wert pro Zeile | der kleinste (größte) der Werte | `min(A, min(B, C))` |

Jede Wendung wirkt auf alles, was vor ihr steht, so wie man die Bedingungen liest. Die
Werte sind Zahlen, Konstanten (§2.3), Funktionen (§2.4), Variablen und Rechenausdrücke
(`die Zahl der Nächte des Aufenthalts * 100, bis zu 2000`).

- **Wo.** Im Wert des Kopfes einer Regel, eines Fakts und einer Bedingung:
  `und P ist der Marktwert des Gegenstands abzüglich der Selbstbeteiligung, bis zur
  Einzelstückgrenze`. Der Wert muss die letzte Leerstelle eines Satzes füllen, deren Typ
  ein Betrag ist (`Betrag`, `Grenze`, `Selbstbehalt`, `Leistung`, `Entschädigung` und
  ähnliche, Klassen `value_kind`, `money_type` und `amount_kind` von
  `i18n/keywords.csv`), oder die Stelle nach `ist`, wenn davor eine Variable steht. Eine
  solche Bedingung steht in der Stellung der Vorlage (`und P ist …`). Anderswo behalten
  die Wörter ihre gewöhnliche Bedeutung.
- **Wann der Betrag berechnet wird.** In einem Kopf oder einem Fakt nach den eigenen
  Bedingungen der Regel, die nennen, was der Betrag verwendet (oben `den Gegenstand`).
  Die Regel bedeutet dann `die Entschädigung für einen Anspruch ist ein Betrag AMA, wenn
  der Anspruch einen Gegenstand betrifft und AMA = min(max(min(der Reparaturaufwand des
  Gegenstands, der Marktwert des Gegenstands) - die Selbstbeteiligung, 0), die
  Einzelstückgrenze)` (§7).
- **`abzüglich` gibt nie einen negativen Betrag**, weil eine Selbstbeteiligung die
  Zahlung auf null bringt, nicht darunter. Für eine Differenz, die negativ sein darf,
  schreibt man `A - D`.
- **Namen nach der Wendung.** Das System beugt Namen nicht (§18.15). Eine Funktion,
  deren Artikel sich nach `abzüglich` ändert (`der Selbstbehalt`, `des Selbstbehalts`),
  findet es nicht; `die Selbstbeteiligung` nach `abzüglich der` und `die
  Einzelstückgrenze` nach `bis zur` (§18.12) findet es.
- **Zeilen.** Eine Wendung kann über mehrere Zeilen gehen, wenn jede Zeile nach der
  ersten mit einer Wendung beginnt (`abzüglich`, `bis zu`, `der niedrigere der beiden`
  …). `der niedrigste der folgenden:` nimmt seine Werte aus den Zeilen darunter, nur in
  einer Bedingung, weil ein `;` im Kopf einer Regel einen Zusatz beginnt (§2.1):
  ```le
      und P ist der niedrigste der folgenden:
          die Gebäudegrenze;
          der Wiederherstellungswert des Anspruchs; oder
          der Aufwand des Anspruchs,
          abzüglich der Selbstbeteiligung
  ```
- **LE für LPS.** Die Wendungen sind auch der Wert einer Änderung mit `wird zu`
  (`le-for-lps.md` in LPS2).

Englisches Beispiel: `examples/moreExamples/language/wordings/amounts.le`.

### 19.5 Kausalketten: `; Kette von:`
Eine Deckungsklausel zahlt für einen Schaden, der durch eine Gefahr „verursacht“ ist;
ein Ausschluss nimmt einen Schaden aus, der „unmittelbar oder mittelbar“ durch eine
Gefahr verursacht ist. Ein Szenario nennt die unmittelbaren Ursachen, und „unmittelbar
oder mittelbar“ ist ihre Kette. Ein Zusatz zur Vorlage (§2.1) sagt, dass eine Vorlage
die Kette einer anderen ist:

```le
Die Vorlagen sind:
    *ein Ereignis* wird unmittelbar verursacht durch *ein Ereignis*.
    *ein Ereignis* wird unmittelbar oder mittelbar verursacht durch *ein Ereignis*; Kette von: *ein Ereignis* wird unmittelbar verursacht durch *ein Ereignis*.
```

Das System hat dann diese beiden Regeln, die man nicht schreibt:

```le
Ein Ereignis wird unmittelbar oder mittelbar verursacht durch eine Ursache,
    wenn das Ereignis unmittelbar verursacht durch die Ursache wird.
Ein Ereignis wird unmittelbar oder mittelbar verursacht durch eine Ursache,
    wenn das Ereignis unmittelbar verursacht durch ein anderes Ereignis wird
    und das andere Ereignis unmittelbar oder mittelbar verursacht durch die Ursache wird.
```

- Beide Vorlagen haben zwei Leerstellen: zuerst das Ding, an zweiter Stelle die Ursache
  (oder das nächste Ding der Kette); sonst meldet das System `chain_not_binary`.
- Ein Kreis in den Fakten (a verursacht b, b verursacht a) endet: Das System stellt
  dieselbe Frage nicht noch einmal in sich selbst.
- **„Ungeachtet jeder anderen Ursache.“** Die Klausel gegen mitwirkende Ursachen
  („Ein solcher Schaden ist ausgeschlossen, ungeachtet jeder anderen Ursache oder jedes
  anderen Ereignisses, die gleichzeitig oder in beliebiger Reihenfolge zum Schaden
  beitragen“) braucht kein Konstrukt. Ein Ausschluss in Logical English ist wahr, wenn
  eine Ursache in der Kette eine ausgeschlossene Gefahr ist, und die anderen Ursachen
  können ihn nicht falsch machen. Bedingungen ohne eine solche Klausel brauchen in
  manchen Rechtsordnungen, nach der Lehre von der wirksamen nächsten Ursache (*efficient
  proximate cause*), das Gegenteil: eine beurteilte Feststellung (§17.1.5), welche
  Ursache die wirksame war.
- **LE für LPS.** Nur für zeitlose Vorlagen. Eine Kette von Fluenten oder Ereignissen ist
  eine Frage der Reihenfolge von Ereignissen, die die Kausalgesetze von LPS beantworten
  (`chain_in_time`).

Englisches Beispiel: `examples/moreExamples/language/wordings/chains.le`.

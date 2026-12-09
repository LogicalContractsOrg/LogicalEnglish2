# Einführung in Logisches Deutsch

*Art: Tutorial · Zielgruppe: Juristinnen und Juristen, Verwaltungsfachleute und andere Einsteiger ohne Programmiererfahrung · Stand: aktuell (geprüft am 2026-12-08)*

Logical English ist eine Sprache, in der man Regeln so aufschreibt, wie sie in einem
Gesetz, einer Verordnung oder einem Vertrag stehen könnten, und die ein Computer
trotzdem ausführen kann. Logisches Deutsch ist die deutsche Fassung dieser Sprache.
Sie schreiben Regeln und Sachverhalte in deutschen Sätzen, stellen eine Frage, und
das System antwortet. Zu jeder Antwort zeigt es, aus welcher Regel und aus welchen
Tatsachen sie folgt.

Dieses Tutorial führt Sie in etwa einer Stunde vom ersten Satz eines Programms bis
zu einem eigenen Szenario mit Test. Sie arbeiten dabei im Editor, der Webseite, auf
der Sie Programme schreiben und ausführen. Sie brauchen nichts zu installieren:
Alle Beispiele laufen im Browser unter **<https://le2.logicalcontracts.com>**.

Logisches Deutsch hat den Status eines Entwurfs. Die Schlüsselwörter wurden
zunächst maschinell übersetzt und werden seither von Menschen geprüft, es gibt erst
drei Beispielprogramme, und die Assistenten des Editors arbeiten mit ihren
englischen Anweisungen. Was Logisches Deutsch heute liest und was nicht, steht in
Abschnitt 8.

## Inhalt

1. [Den Editor auf Deutsch einstellen](#1-den-editor-auf-deutsch-einstellen)
2. [Ein erstes Programm](#2-ein-erstes-programm)
3. [Die Abfrage ausführen und die Erklärung lesen](#3-die-abfrage-ausführen-und-die-erklärung-lesen)
4. [Ein Test: die erwartete Antwort festhalten](#4-ein-test-die-erwartete-antwort-festhalten)
5. [Die Staatsangehörigkeit: deutsche Wortstellung](#5-die-staatsangehörigkeit-deutsche-wortstellung)
6. [Ein eigenes Szenario mit Test](#6-ein-eigenes-szenario-mit-test)
7. [Verneinung, Ausnahmen und Zahlen](#7-verneinung-ausnahmen-und-zahlen)
8. [Was Logisches Deutsch nicht liest](#8-was-logisches-deutsch-nicht-liest)
9. [Wie es weitergeht](#9-wie-es-weitergeht)

---

## 1. Den Editor auf Deutsch einstellen

Der Editor hat zwei Sprachen, die nichts miteinander zu tun haben: die Sprache der
Menüs und die Sprache des Programms. Die Sprache des Programms legt der erste Satz
des Programms fest (Abschnitt 2). Die Sprache der Menüs wählen Sie im Editor selbst.
Beim ersten Besuch übernimmt der Editor die bevorzugte Sprache Ihres Browsers; ist
Ihr Browser auf Deutsch eingestellt, sind die Menüs schon deutsch, und Sie können
diesen Abschnitt überspringen.

So stellen Sie die Menüs auf Deutsch um:

1. Öffnen Sie <https://le2.logicalcontracts.com> und klicken Sie auf ein beliebiges
   Beispiel, damit der Editor erscheint.
2. Öffnen Sie in der Menüleiste das Menü **Misc**.
3. Zeigen Sie mit der Maus auf **Language**.
4. Wählen Sie in der Liste daneben **Deutsch**.

Der Editor lädt die Seite neu, und die Menüs heißen jetzt **Datei**, **Bearbeiten**,
**Sonstiges** und **Hilfe**. Der Browser merkt sich die Wahl für den nächsten
Besuch. Zurück auf Englisch geht es über **Sonstiges → Sprache → English**.

Die Menünamen in diesem Tutorial sind die der deutschen Menüs. Steht ein Begriff
nicht in den Menüs, sondern im Programmtext, ist er in `Schreibmaschinenschrift`
gesetzt.

---

## 2. Ein erstes Programm

Das erste Programm ist klein und hat mit dem Recht nur entfernt zu tun: Wer ein
Tier hält, haftet für den Schaden, den das Tier verursacht hat. (Das Programm
vereinfacht § 833 BGB stark; es geht hier um die Sprache, nicht um das
Haftungsrecht.)

1. Wählen Sie **Datei → Neu**.

   Der Editor öffnet einen neuen Tab, in dem schon ein Satz steht:

   ```
   die Zielsprache ist: prolog.
   ```

   Dieser Satz sagt dem Editor, dass das Programm in Logischem Deutsch geschrieben
   ist. Jedes Programm in Logischem Deutsch beginnt so. Fehlt der Satz, liest der
   Editor das Programm als Englisch. (Mit deutschen Menüs schreibt **Datei → Neu**
   den deutschen Satz; mit englischen Menüs bleibt der neue Tab leer.)

2. Ersetzen Sie den Inhalt des Tabs durch das folgende Programm. Sie können es
   kopieren und einfügen.

```
die Zielsprache ist: prolog.

Die Vorlagen sind:
*eine Person* hält *ein Tier*.
*ein Tier* hat *einen Schaden* verursacht.
*eine Person* haftet für *einen Schaden*.

Die Wissensbasis Tierhalter enthält:

Eine Person haftet für einen Schaden,
wenn die Person ein Tier hält
    und das Tier den Schaden verursacht hat.

Szenario Parkplatz ist:
    Herr Adler hält Bello.
    Bello hat den Kratzer am Auto verursacht.

Abfrage Haftung ist:
    welche Person haftet für welchen Schaden.
```

Das Programm hat vier Teile. Jeder beginnt mit einer Überschrift, die mit einem
Doppelpunkt endet.

**Die Vorlagen.** Unter `Die Vorlagen sind:` steht jedes Satzmuster, das das
Programm verwendet. Eine *Vorlage* ist ein Satz mit Leerstellen; jede Leerstelle
steht zwischen Sternchen. In `*eine Person* hält *ein Tier*` sind `eine Person` und
`ein Tier` die Leerstellen, und `hält` ist das feste Wort, an dem das System den
Satz wiedererkennt. Das Hauptwort einer Leerstelle (`Person`, `Tier`, `Schaden`)
nennt die Art von Ding, die dort stehen kann. Eine Vorlage ist immer ein Hauptsatz:
Das Verb steht an zweiter Stelle, wie in einer Aussage. Bei einem zusammengesetzten
Verb steht der zweite Teil am Ende: `*ein Tier* hat *einen Schaden* verursacht`.
Statt `Die Vorlagen sind:` dürfen Sie auch `Die Satzmuster sind:` schreiben.

**Die Wissensbasis.** Unter `Die Wissensbasis Tierhalter enthält:` stehen die Regeln.
`Tierhalter` ist der Name, den Sie der Wissensbasis geben. Eine *Regel* besteht aus
einer Schlussfolgerung und den Bedingungen, unter denen sie gilt. Die
Schlussfolgerung ist ein Hauptsatz (`Eine Person haftet für einen Schaden`), danach
folgen ein Komma und die Bedingungen, eingeleitet mit `wenn` (oder `falls`). Jede
Bedingung beginnt auf einer neuen Zeile; die weiteren beginnen mit `und`.

Hier zeigt sich das Besondere an Logischem Deutsch: Nach `wenn` steht das Verb am
Ende, wie im Deutschen üblich. Die Vorlage heißt `*eine Person* hält *ein Tier*`,
die Bedingung aber `wenn die Person ein Tier hält`. Das System erkennt beide als
denselben Satz. Ebenso wird aus `*ein Tier* hat *einen Schaden* verursacht` die
Bedingung `und das Tier den Schaden verursacht hat`.

Auch die Artikel tragen Bedeutung. `eine Person` führt eine *Variable* ein, also
einen Platzhalter für eine beliebige Person. `die Person` meint danach dieselbe
Person. Ebenso ist `das Tier` das Tier aus `ein Tier`, und `den Schaden` ist der
Schaden aus der Schlussfolgerung. Dass der Artikel dabei seinen Fall wechselt
(`einen Schaden`, `den Schaden`), stört das System nicht.

**Das Szenario.** Ein *Szenario* ist ein Sachverhalt mit einem Namen, hier
`Parkplatz`. Jede Zeile darin ist ein *Fakt*: ein Satz nach einer der Vorlagen, in
dem statt der Leerstellen bestimmte Dinge stehen. `Herr Adler`, `Bello` und `den
Kratzer am Auto` sind Namen. Ein Name darf aus mehreren Wörtern bestehen, mit oder
ohne Großbuchstaben, solange er in jedem Satz genau gleich geschrieben ist. Wer
lieber in der Sprache des Gutachtens schreibt, kann statt `Szenario` auch
`Sachverhalt` verwenden.

**Die Abfrage.** Eine *Abfrage* ist die Frage an das Programm, ebenfalls mit einem
Namen (`Haftung`). `welche Person` und `welchen Schaden` sind die Lücken, die das
Programm füllen soll. Statt `Abfrage` geht auch `Fallfrage`.

---

## 3. Die Abfrage ausführen und die Erklärung lesen

Unten im Editor liegt der Bereich **Abfrage**. Dort führen Sie das Programm aus.

1. Wählen Sie in der Liste **Szenario:** den Eintrag `Parkplatz`.
2. Wählen Sie in der Liste **Abfrage:** den Eintrag mit `Haftung`.
3. Klicken Sie auf die Schaltfläche **Abfrage**.

Unter **Antworten** erscheint:

> Herr Adler haftet für den Kratzer am Auto

Bleibt die Schaltfläche **Abfrage** grau, enthält das Programm einen Fehler. Suchen
Sie dann im Text nach einer roten Wellenlinie und zeigen Sie mit der Maus darauf;
der Editor erklärt den Fehler auf Deutsch.

Klicken Sie nun auf die Antwort. Rechts erscheint unter **Erklärung** ein Baum:

```
Herr Adler haftet für den Kratzer am Auto
    Herr Adler hält Bello
    Bello hat den Kratzer am Auto verursacht
```

Die oberste Zeile ist die Antwort, die Zeilen darunter sind die Bedingungen der
Regel, so wie sie in diesem Fall erfüllt sind. Grün bedeutet, dass das System die
Zeile beweisen konnte, rot, dass es sie nicht beweisen konnte. Klicken Sie auf
eine Zeile des Baums, springt der Editor zu der Regel oder dem Fakt, aus dem die
Zeile stammt. Mit **Erklärung kopieren** im Kontextmenü (rechte Maustaste) können
Sie die Erklärung in ein Schreiben übernehmen.

Beachten Sie, dass die Erklärung jeden Satz in der Wortstellung seiner Vorlage
schreibt, also als Hauptsatz: „Herr Adler hält Bello“, nicht „… Bello hält“.

---

## 4. Ein Test: die erwartete Antwort festhalten

Sobald eine Antwort stimmt, sollten Sie sie festhalten. Ändern Sie später eine
Regel und die Antwort ändert sich unbemerkt, meldet der Editor es Ihnen.

1. Setzen Sie den Cursor an das Ende der Zeile `Bello hat den Kratzer am Auto
   verursacht.`
2. Drücken Sie die Eingabetaste und schreiben Sie, mit derselben Einrückung, die
   letzte Zeile des folgenden Szenarios:

```
Szenario Parkplatz ist:
    Herr Adler hält Bello.
    Bello hat den Kratzer am Auto verursacht.
    Haftung erwartet die Antworten ["Herr Adler haftet für den Kratzer am Auto"].
```

Diese Zeile ist ein *Test*. Sie nennt die Abfrage (`Haftung`, ohne das Wort
`Abfrage`) und in eckigen Klammern alle Antworten, die die Abfrage in diesem
Szenario geben muss, jede in Anführungszeichen und durch Kommas getrennt. Jede
Antwort ist genau so geschrieben, wie der Editor sie unter **Antworten** zeigt.

3. Wählen Sie **Sonstiges → Tests des Programms ausführen…**.

Das Fenster **Tests von** listet jeden Test mit Szenario, Abfrage, der erwarteten
Antwort (**Erwartet**) und der erhaltenen (**Erhalten**). Ein grünes Häkchen
bedeutet bestanden, ein rotes Kreuz fehlgeschlagen. Ein Klick auf eine Zeile wählt
deren Szenario und Abfrage im Bereich **Abfrage** aus. Mit **Schließen** kehren Sie
zum Programm zurück.

Der Editor führt die Tests außerdem jedes Mal aus, wenn er das Programm prüft. Schlägt
einer fehl, unterstreicht er die Testzeile und meldet zum Beispiel „Test
fehlgeschlagen für die Abfrage 'Haftung' im Szenario 'Parkplatz'“, mit den
erwarteten und den erhaltenen Antworten.

Speichern Sie das Programm mit **Datei → Speichern unter...**, wenn Sie es behalten
möchten.

---

## 5. Die Staatsangehörigkeit: deutsche Wortstellung

Das zweite Programm ist das klassische Beispiel der Rechtsinformatik: der Erwerb
der britischen Staatsangehörigkeit durch Geburt nach dem British Nationality Act
1981.

1. Öffnen Sie die Beispiele in deutscher Sprache unter
   <https://le2.logicalcontracts.com/multilingual?lang=de>. (Im Editor geht es auch
   über **Datei → Beispiel vom Server öffnen...** und dort den Ordner `de`.)
2. Klicken Sie auf `staatsangehoerigkeit`.

Die Vorlagen des Programms zeigen mehr von der deutschen Grammatik als das erste
Beispiel:

<!-- from: examples/de/staatsangehoerigkeit.le lines 6-17 -->
```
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

Die Vorlagen dürfen durch Kommas statt durch Punkte getrennt sein; der Punkt steht
dann nur nach der letzten. Vier Dinge sind neu:

- **Der Genitiv.** `*eine Person* ist die Mutter *einer Person*` hat eine Leerstelle
  im Genitiv. In einer Regel heißt es dann `die Mutter der Person`, in einem Fakt
  mit einem Namen `die Mutter von John`.
- **Ein Satz über einen Satz.** In `*eine Person* erklärt, dass *ein Satz*` steht in
  der zweiten Leerstelle kein Ding, sondern ein ganzer Satz: was die Person erklärt.
- **Feste Wörter mit Artikel.** `nach dem Inkrafttreten der maßgeblichen Regelung`
  und `im Vereinigten Königreich` gehören zur Vorlage. Sie müssen in jedem Satz genau
  so lauten.
- **Zeitangaben wie in der Rechtssprache.** `zu *einem Zeitpunkt*` steht für einen
  Zeitpunkt, `ab *einem Zeitpunkt*` für den Beginn eines Zustands und `am *Datum*`
  für einen Tag. `am *Datum*` ist für das System dasselbe wie `an *einem Datum*`.

Die Hauptregel verbindet `und` mit `oder`:

<!-- from: examples/de/staatsangehoerigkeit.le lines 21-27 -->
```
Eine Person erwirbt zu einem Zeitpunkt die britische Staatsangehörigkeit,
wenn die Person an diesem Zeitpunkt im Vereinigten Königreich geboren wurde
    und der Zeitpunkt nach dem Inkrafttreten der maßgeblichen Regelung liegt
    und eine andere Person die Mutter der Person ist
        oder die andere Person der Vater der Person ist
    und diese andere Person zu diesem Zeitpunkt die britische Staatsangehörigkeit besitzt
        oder diese andere Person zu diesem Zeitpunkt im Vereinigten Königreich niedergelassen ist.
```

Lesen Sie die Bedingungen nach `wenn` Zeile für Zeile neben den Vorlagen:

| Vorlage (Hauptsatz) | Bedingung (Nebensatz, Verb am Ende) |
|---|---|
| `*eine Person* wurde am *Datum* in *einem Ort* geboren` | `die Person an diesem Zeitpunkt im Vereinigten Königreich geboren wurde` |
| `*ein Zeitpunkt* liegt nach dem Inkrafttreten der …` | `der Zeitpunkt nach dem Inkrafttreten der … liegt` |
| `*eine Person* ist die Mutter *einer Person*` | `eine andere Person die Mutter der Person ist` |
| `*eine Person* besitzt zu *einem Zeitpunkt* die …` | `diese andere Person zu diesem Zeitpunkt die … besitzt` |

Das System sucht in jeder Bedingung die Vorlage, deren Wörter in derselben
Reihenfolge vorkommen, wobei nur das gebeugte Verb ans Ende gerückt ist. Bei einem
zweiteiligen Verb wie `wurde … geboren` rückt das `wurde` hinter das `geboren`.

Weitere Einzelheiten:

- **`eine andere Person`** ist eine zweite Variable, die nicht dieselbe Person ist
  wie `die Person`. Danach heißt sie `die andere Person`. Das Adjektiv darf seine
  Endung mit dem Fall ändern (`eine andere Person`, `der anderen Person`); das gilt
  für die Ordnungszahlen (`erste`, `zweite`, `dritte` …) und für Wörter wie
  `andere`, `weitere`, `neue` und `letzte`.
- **`an dem` und `am`** sind dasselbe. `am`, `im`, `zum`, `zur`, `vom`, `beim`,
  `ins` und `ans` dürfen überall dort stehen, wo die Vorlage `an dem`, `in dem`,
  `zu dem` usw. hat.
- **`diese` und `die`.** `diese andere Person` ist dieselbe Variable wie `die andere
  Person`, und `zu diesem Zeitpunkt` ist `zu dem Zeitpunkt`.
- **Von `ab` zu `zu`.** Eine zweite Regel verbindet die beiden Vorlagen mit
  `besitzt`: Wer ab einem Zeitpunkt die Staatsangehörigkeit besitzt, besitzt sie zu
  jedem Zeitpunkt, der nicht davor liegt.

<!-- from: examples/de/staatsangehoerigkeit.le lines 29-31 -->
```
Eine Person besitzt zu einem Zeitpunkt die britische Staatsangehörigkeit,
wenn die Person ab einem anderen Zeitpunkt die britische Staatsangehörigkeit besitzt
    und der andere Zeitpunkt nicht nach dem Zeitpunkt liegt.
```
- **Einrückung und `oder`.** Ein `oder`, das weiter eingerückt ist als die `und`
  davor, gehört zu der Bedingung direkt darüber. Die Regel verlangt also: Mutter
  *oder* Vater, und dieser Elternteil besitzt die Staatsangehörigkeit *oder* ist
  niedergelassen. Die Einrückung ist deshalb Teil der Bedeutung.

Das Szenario `alice` beschreibt einen Fall:

<!-- from: examples/de/staatsangehoerigkeit.le lines 45-50 -->
```
Szenario alice ist:
    John wurde am 09.10.2021 im Vereinigten Königreich geboren.
    Der 09.10.2021 liegt nach dem Inkrafttreten der maßgeblichen Regelung.
    Alice ist die Mutter von John.
    Alice besitzt ab dem 09.10.2021 die britische Staatsangehörigkeit.
    eins erwartet die Antworten ["John erwirbt zum 2021-10-09 die britische Staatsangehörigkeit"].
```

Ein Datum schreiben Sie als `09.10.2021` oder als `2021-10-09`; beide Schreibweisen
bezeichnen denselben Tag. In Antworten und Erklärungen steht das Datum immer mit
dem Jahr zuerst. `am` vor einem Datum ist hier die Kurzform von `an dem`. Ein
Artikel direkt vor einem Datum gehört nicht zum Wert: `Der 09.10.2021 liegt …` und
`ab dem 09.10.2021` geben der Vorlage das Datum.

Die Abfrage fragt nach Person und Zeitpunkt:

<!-- from: examples/de/staatsangehoerigkeit.le lines 75-76 -->
```
Abfrage eins ist:
    welche Person erwirbt zu welchem Zeitpunkt die britische Staatsangehörigkeit.
```

1. Wählen Sie unter **Szenario:** den Eintrag `alice` und unter **Abfrage:** den
   Eintrag mit `eins`.
2. Klicken Sie auf **Abfrage**.
3. Klicken Sie auf die Antwort „John erwirbt zum 2021-10-09 die britische
   Staatsangehörigkeit“.

Alle vier Zeilen unter der Antwort sind grün: John wurde nach dem Inkrafttreten im
Vereinigten Königreich geboren, Alice ist seine Mutter, und Alice besitzt die
britische Staatsangehörigkeit.

Wählen Sie dann das Szenario `alice_harry` und klicken Sie erneut auf **Abfrage**.
Dort erklärt Alice, dass Harry der Vater ist, und Alice ist zur Feststellung der
Vaterschaft befugt; Harry ist niedergelassen. Die Antwort ist dieselbe, aber die
Erklärung hat eine Ebene mehr: Unter „Harry ist der Vater …“ stehen die beiden
Fakten, aus denen die Vaterschaft folgt.

An dieser Erklärung sehen Sie eine Schwäche der heutigen deutschen Ausgabe: Ein
Satz nach `dass` erscheint in der Wortstellung der Vorlage: „Alice erklärt dass
Harry ist der Vater von John“. Das Programm selbst ist davon nicht betroffen; nur
die Erklärung liest sich holprig.

---

## 6. Ein eigenes Szenario mit Test

Jetzt beschreiben Sie einen eigenen Fall: Maria wird am 1. März 2022 im Vereinigten
Königreich geboren, ihre Mutter Bea ist dort niedergelassen. Dazu ein zweiter Fall,
in dem Bea weder Staatsangehörige noch niedergelassen ist.

1. Setzen Sie den Cursor in die leere Zeile vor `Abfrage eins ist:`.
2. Schreiben Sie die beiden Szenarien:

```
Szenario maria ist:
    Maria wurde am 01.03.2022 im Vereinigten Königreich geboren.
    Der 01.03.2022 liegt nach dem Inkrafttreten der maßgeblichen Regelung.
    Bea ist die Mutter von Maria.
    Bea ist ab dem 01.03.2022 im Vereinigten Königreich niedergelassen.
    eins erwartet die Antworten ["Maria erwirbt zum 2022-03-01 die britische Staatsangehörigkeit"].

Szenario maria_ohne ist:
    Maria wurde am 01.03.2022 im Vereinigten Königreich geboren.
    Der 01.03.2022 liegt nach dem Inkrafttreten der maßgeblichen Regelung.
    Bea ist die Mutter von Maria.
    eins erwartet die Antworten [].
```

3. Warten Sie einen Augenblick, bis der Editor das Programm geprüft hat. Die beiden
   neuen Szenarien erscheinen dann in der Liste **Szenario:**.
4. Wählen Sie `maria` und die Abfrage `eins`, und klicken Sie auf **Abfrage**.

Die Antwort lautet „Maria erwirbt zum 2022-03-01 die britische
Staatsangehörigkeit“. Die Erklärung zeigt, dass diesmal der zweite Teil des `oder`
greift: Bea ist niedergelassen.

5. Wählen Sie `maria_ohne` und klicken Sie auf **Abfrage**.

Statt einer Antwort steht dort **Keine Antworten (falsch)**: Das Programm kann den
Erwerb nicht ableiten. Die Erklärung zeigt jetzt, woran es scheitert: Rot sind
unter anderem die Zeilen „Bea besitzt ab einem Zeitpunkt die britische
Staatsangehörigkeit“ und „Bea ist ab einem Zeitpunkt im Vereinigten Königreich
niedergelassen“. Der Test
`eins erwartet die Antworten [].` hält genau dieses Ergebnis fest: Die leeren
eckigen Klammern bedeuten „keine Antwort“.

6. Wählen Sie **Sonstiges → Tests des Programms ausführen…**.

Das Fenster zeigt sechs bestandene Tests: die vier des Beispiels und Ihre zwei.

Um zu sehen, wie ein fehlgeschlagener Test aussieht, ändern Sie im Szenario `maria`
die erwartete Antwort auf `zum 2022-03-02` und führen Sie die Tests erneut aus. Der
Test von `maria` hat jetzt ein rotes Kreuz; unter **Erwartet** steht „Maria erwirbt
zum 2022-03-02 die britische Staatsangehörigkeit“, unter **Erhalten** „Maria erwirbt
zum 2022-03-01 die britische Staatsangehörigkeit“. Stellen Sie das Datum danach
wieder richtig.

---

## 7. Verneinung, Ausnahmen und Zahlen

Die beiden anderen Beispiele des Ordners `de` zeigen weitere Satzformen. Öffnen
Sie sie wie in Abschnitt 5.

### Verneinung mit `nicht` und „für alle Fälle“

Das Programm `gluecklicher_drache` handelt von Drachen, die rauchen oder gesund
sind:

<!-- from: examples/de/gluecklicher_drache.le lines 19-28 -->
```
Ein Wesen ist gesund,
    wenn das Wesen ein Drache ist
    und das Wesen nicht raucht.

Ein Wesen ist glücklich,
    wenn das Wesen ein Drache ist
    und für alle Fälle, in denen
        das Wesen ein Elternteil eines anderen Wesens ist,
        gilt, dass
        das andere Wesen gesund ist.
```

`und das Wesen nicht raucht` ist die Verneinung von `das Wesen raucht`, einem Satz
nach der Vorlage `*ein Wesen* raucht`. Das System liest `nicht` als Verneinung, wenn
der Satz ohne `nicht` zu einer Vorlage passt. „Nicht“ heißt dabei: aus den Regeln
und Fakten des Programms nicht beweisbar. Gleichwertig ist die längere Form `es ist
nicht der Fall, dass …`; in einem Nebensatz nach `wenn` lautet sie `es nicht der
Fall ist, dass …`.

Die zweite Regel verlangt, dass *jedes* Kind des Drachen gesund ist. Ein Drache
ohne Kinder ist deshalb ebenfalls glücklich. Im Szenario `bob_und_alice` mit der Abfrage
`gluecklich` sind Bob und Alice glücklich; die Erklärung für Alice zeigt unter
„für alle Fälle, in denen …“ den einen Fall, ihr Kind Bob, und darunter, warum Bob
gesund ist.

### Ausnahmen mit `es sei denn`

Juristische Regeln haben oft eine Ausnahme. Das folgende kleine Programm ist kein
Beispiel des Servers; fügen Sie es in einen neuen Tab ein (**Datei → Neu**). Es
zeigt außerdem ein trennbares Verb (`zugehen`):

```
Die Zielsprache ist: prolog.

Die Vorlagen sind:
*eine Erklärung* geht *einem Empfänger* zu.
*eine Erklärung* wird rechtzeitig widerrufen.
*eine Erklärung* wird gegenüber *einem Empfänger* wirksam.

Die Wissensbasis Zugang enthält:

Eine Erklärung wird gegenüber einem Empfänger wirksam,
wenn die Erklärung dem Empfänger zugeht,
es sei denn, dass die Erklärung rechtzeitig widerrufen wird.

Szenario zugegangen ist:
    Die Kündigung geht Frau Berg zu.
    wirksam erwartet die Antworten ["die Kündigung wird gegenüber Frau Berg wirksam"].

Szenario widerrufen ist:
    Die Kündigung geht Frau Berg zu.
    die Kündigung wird rechtzeitig widerrufen.
    wirksam erwartet die Antworten [].

Abfrage wirksam ist:
    welche Erklärung wird gegenüber welchem Empfänger wirksam.
```

Die Vorlage `*eine Erklärung* geht *einem Empfänger* zu` hat das Verb `geht … zu`.
Im Nebensatz wird daraus ein Wort, `zugeht`, und das System erkennt die Vorlage
trotzdem. Nach `es sei denn,` darf ein Nebensatz mit `dass` und dem Verb am Ende
stehen, wie hier, oder ein Hauptsatz: `es sei denn, die Erklärung wird rechtzeitig
widerrufen.` Beide Tests bestehen. Ebenso lesen sich `sofern nicht`, `soweit nicht`,
`wenn nicht` und `außer wenn` als Ausnahme.

Der Großbuchstabe am Satzanfang ändert nichts: `Die Kündigung` und `die Kündigung`
sind derselbe Name.

### Zahlen

Das Programm `verguetung` rechnet:

<!-- from: examples/de/verguetung.le lines 13-20 -->
```
Eine Person hat eine Gesamtvergütung von einem Betrag,
    wenn die Person ein Gehalt von einem Grundbetrag hat
    und die Person einen Bonus von einem Bonusbetrag hat
    und der Betrag = der Grundbetrag + der Bonusbetrag.

Eine Person ist ein Spitzenverdiener,
    wenn die Person eine Gesamtvergütung von einem Betrag hat
    und der Betrag mindestens 1.000.000 ist.
```

Zahlen schreiben Sie in deutscher Schreibweise: Punkt als Tausendertrennzeichen,
Komma vor den Dezimalstellen (`1.250.000`, `10.000,50`). `mindestens` und
`höchstens` vergleichen zwei Zahlen. In der Antwort steht eine Zahl ohne
Tausenderpunkte: Im Szenario `eins` gibt die Abfrage `gesamt` die Antworten „Alice
hat eine Gesamtvergütung von 1750000“ und „Bob hat eine Gesamtvergütung von
100000,5“. Ein Eurozeichen gehört nicht zur Zahl; schreiben Sie die Einheit in die
Vorlage, etwa `… beträgt *einen Betrag* Euro`.

---

## 8. Was Logisches Deutsch nicht liest

Logisches Deutsch liest viele, aber nicht alle deutschen Sätze. Die häufigsten
Stolpersteine:

- `kein` ist keine Verneinung. Schreiben Sie `es ist nicht der Fall, dass ein
  Vermieter …` statt `kein Vermieter …`. Der Editor warnt in diesem Fall.
- Ein Satz muss die Reihenfolge seiner Vorlage haben; nur das Verb darf wandern.
  `durch die Geburt erwirbt ein Kind …` passt nicht zur Vorlage `*ein Kind* erwirbt
  durch die Geburt …`.
- Relativsätze, Pronomen und Plural werden nicht gelesen (`eine Person, die …`,
  `wenn sie volljährig ist`, `Anna und Bert sind …`). Schreiben Sie einen Satz pro
  Fakt und wiederholen Sie das Hauptwort.
- Ein substantiviertes Adjektiv (`ein Beamter`, `der Beamte`) ändert seine Form so,
  dass das System die beiden Formen nicht als dieselbe Variable erkennt. Geben Sie
  der Variablen einen Buchstaben: `ein Beamter B`, danach `B`.
- Ein Name hat in jedem Satz genau dieselbe Form. `das Vereinigte Königreich` und
  `dem Vereinigten Königreich` wären zwei verschiedene Namen.
- Zwei Leerstellen brauchen ein Wort dazwischen: Statt `*ein Verkäufer* verkauft
  *einem Käufer* *eine Sache*` schreiben Sie `*ein Verkäufer* verkauft *eine Sache*
  an *einen Käufer*`.
- Ein Punkt beendet den Satz. Schreiben Sie `das achtzehnte Lebensjahr`, nicht `das
  18. Lebensjahr`, und ein Datum als `02.03.2026` oder `2026-03-02`, nicht als
  `2. März 2026`.

Geben Sie Ihren Szenarien deshalb immer erwartete Antworten. Liest das System einen
Satz anders, als Sie ihn meinen, zeigt sich das als fehlgeschlagener Test. Die
vollständige Liste steht, auf Englisch, im Abschnitt „German: the sentences of
Logisches Deutsch“ von
[Logical English in other languages](../guide/languages.md#german-the-sentences-of-logisches-deutsch).

---

## 9. Wie es weitergeht

Sie kennen jetzt die Bausteine eines Programms in Logischem Deutsch: Vorlagen,
Fakten und Regeln in der Wissensbasis, Szenarien, Abfragen, Erklärungen und Tests.
Für den nächsten Schritt:

- Die drei Beispielprogramme und eine Kurzübersicht der deutschen Grammatik stehen
  im Ordner [`examples/de/`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/examples/de/README.md).
- Die englische Einführung
  [A Gentle Introduction to Logical English 2](intro-to-le/intro-to-le.md) zeigt die
  übrigen Werkzeuge des Editors: **Szenariovarianten** („was wäre, wenn“),
  **Umkehren…** (welche kleinste Änderung das Ergebnis kippt), die Erklärung, warum
  etwas *nicht* gilt, den **Ablauf verfolgen** und das **Beweisspiel**. Alle diese
  Werkzeuge funktionieren auch mit Programmen in Logischem Deutsch.
- Die [Sprachreferenz](../reference/language.md) (auf Englisch) beschreibt jedes
  Sprachmittel. Die deutschen Schlüsselwörter zu den englischen stehen in der
  Tabelle von [Logical English in other languages](../guide/languages.md).
- Über **Hilfe** im Editor erreichen Sie die gesamte Dokumentation. Klicken Sie im
  Programm mit der rechten Maustaste auf ein Wort und wählen Sie **Dokumentation
  dazu**, um die passende Stelle zu öffnen.

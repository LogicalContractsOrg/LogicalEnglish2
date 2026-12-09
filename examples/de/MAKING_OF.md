# Wie die Beispiele dieses Ordners entstanden sind / How the examples in this folder were made

The three programs of this folder were translated from English by an AI agent,
when German Logical English (Logisches Deutsch) was built.

| File | Made by | How |
|---|---|---|
| `staatsangehoerigkeit.le` | AI agent (Claude Fable 5.2, in Claude Code), 2026-11-25, at Miguel Calejo's request | Translated from `../moreExamples/citizenship.le` (British citizenship). The sentences are written as German is written: the verb at the end of a clause after `wenn` or `dass`, commas between clauses, `am` and `im`. |
| `gluecklicher_drache.le` | Same | Translated from `../moreExamples/happy_dragon.le`. |
| `verguetung.le` | Same | Translated from `../moreExamples/numbers.le`. The variables `salary` and `bonus` of the English rule are `Grundbetrag` and `Bonusbetrag`, and Bob's bonus has a decimal part, to show the German number format. |
| `README.md` | Same | |

## The record
- Revised on 9 December 2026 by an AI agent (Claude Opus 5.5, in Claude Code), after comments from a German reader: `staatsangehoerigkeit.le` says `zu einem Zeitpunkt` as legal German does (the rule's wording as the reader proposed it, with `und` before each condition), `am *Datum*` in the template of a birth, `Der 09.10.2021 liegt nach dem Inkrafttreten der maßgeblichen Regelung` and `besitzt ab dem 09.10.2021`, with a rule from `ab` to `zu`. The scenario `rauchig` of `gluecklicher_drache.le` became `bob_und_alice`: `rauchig` means *smoky*, not *smoking*. The engine reads `am *Datum*` in a template, `dieser`/`diese` as a definite article and an article before a date.
- Revised on 25 November 2026 after a review in the role of a German professor of law: the legal term (`Staatsangehörigkeit`), the genitive, capitals at the start of a sentence, names with a capital, German dates, negation with `nicht`, and `mindestens`. The file `staatsbuergerschaft.le` became `staatsangehoerigkeit.le`.
- Written on 25 November 2026 with the changes to the engine that German needs: the columns `inflection_endings`, `noun_endings`, `word_order`, `clause_commas` and `value_contractions` of `i18n/languages.csv`.

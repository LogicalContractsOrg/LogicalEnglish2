# The UK statutory residence test, in Logical English

*Kind: example · Audience: readers of tax law and tax advisers · Status: written 31 December 2026*

Whether a person is **resident** in the United Kingdom for a tax year decides
what they pay tax on. Since April 2013 the answer has come from Schedule 45 to
the Finance Act 2013: automatic tests on days, homes and work, and, when none
of those is met, a count of the person's ties to the country set against the
days spent in it. This folder holds Parts 1 and 2 of the Schedule, written as
rules in English that a computer runs. Each answer comes with its reasons, and
the rules that state the Schedule cite its paragraphs.

## Start here

- [amara_visits_the_uk](statutory_residence_test.le?scenario=amara_visits_the_uk&query=residence) — a person who left the UK and comes back for visits: 87 days, 2 ties, not resident.
- [the residence desk](statutory_residence_test.le?view=residence%20desk&scenario=amara_visits_the_uk) — the same case as a screen, with the facts, the days, the ties and what the case leaves out.
- [mayling_hours_in_italy](statutory_residence_test.le?scenario=mayling_hours_in_italy&query=net%20hours) — HMRC's example of the arithmetic of full-time work abroad.

## Try this

1. Open [amara_visits_the_uk](statutory_residence_test.le?scenario=amara_visits_the_uk&query=residence) and press **Query**: *the residence of amara for tax year 2025 is decided by no test met*. Run [days](statutory_residence_test.le?scenario=amara_visits_the_uk&query=days): 87, because a storm kept her here for 2 of the 89 nights.
2. Run [ties needed](statutory_residence_test.le?scenario=amara_visits_the_uk&query=ties%20needed) and [ties](statutory_residence_test.le?scenario=amara_visits_the_uk&query=ties). With 87 days she needs 3 ties, and she has 2.
3. Choose [amara_stays_four_more_days](statutory_residence_test.le?scenario=amara_stays_four_more_days&query=residence). At 91 days 2 ties are enough, and the sufficient ties test makes her resident. Click the answer for its reasons.
4. Open [mira_and_theo](statutory_residence_test.le?scenario=mira_and_theo&query=not%20resident). Each of the couple would be resident if the other were. The Schedule leaves out each one's tie with the other when it decides about that other, so neither is. In [mira_and_theo_who_works](statutory_residence_test.le?scenario=mira_and_theo_who_works&query=resident) his work in the UK makes him resident by himself, and then her too.
5. Open [nora_over_four_years](statutory_residence_test.le?scenario=nora_over_four_years&query=residence): the answer for each year is a fact for the next.
6. Run [cases of a couple](statutory_residence_test.le?scenario=mira_and_theo&query=cases%20of%20a%20couple). It needs no scenario: it lists the ways in which two people count as a couple, and the scenarios here that test each.

## What the program covers

| Part of Schedule 45 | In the program |
|---|---|
| the basic rule, the automatic residence test, the sufficient ties test (paragraphs 3 to 5, 17 to 20) | whole, with the shorter limits for a year of death |
| the four automatic UK tests (6 to 10) | whole; for the third, the case names the periods of 365 days to be tried |
| the five automatic overseas tests (11 to 16) | whole |
| days spent in the UK: midnights, passengers in transit, exceptional circumstances, the deeming rule (22, 23) | whole |
| homes (25) | whether a place is a home is a fact of the case; letting, moving out and holiday homes are rules |
| work, its location, relevant jobs on board vehicles, aircraft and ships (26, 27, 30) | whole |
| sufficient hours, reference periods, significant breaks (9, 14, 28, 29) | whole; what leave is reasonable is a fact of the case |
| the five UK ties (31 to 38) | whole |
| split years (Part 3), anti-avoidance (Part 4) | not here; that an earlier year was split is a fact of the case |

## Compared with the British Nationality Act

The [British Nationality Act 1981](../bna.le?scenario=birth_in_uk&query=british_citizen)
was written as a logic program in the 1980s, and that program is in the folder
above, in Logical English. The two laws look alike, since each says when a
person has a status, but they need different programs. Notes marked `[BNA]` in the
program make each point beside the rule concerned.

| | British Nationality Act (`bna.le`) | Statutory residence test |
|---|---|---|
| What the status depends on | an event, such as a birth, whose effect lasts until another event ends it | counts of days and hours, made again for each tax year |
| The question | is Peter a citizen on this date? | is Amara resident for this tax year? |
| Recursion | through the parents, back in time | through the person's own earlier years, and through the family in the same year |
| Can it go round in a circle? | no, a parent is born before the child | yes, husband to wife to husband; paragraph 33(2) cuts the circle |
| What "it is not the case that" is for | keeping apart the ways to become a citizen | the order of the tests: one automatic overseas test defeats every automatic UK test |
| Arithmetic | dates and ages, and absences stated as a number | most of the rules: midnights, hours, reference periods, limits reduced after a death |
| Left to a person | ordinary residence, sound mind, the discretion of the Secretary of State | what is a home, what is exceptional, what leave is reasonable |
| A fact the case leaves out | listed as a condition of the answer | counted as false, and reported by the query `missing` |
| How the program was tested | cases written for the program | HMRC's own examples, random cases, and cases written for the program |

They meet at **ordinary residence**. The 1981 Act asks about it without
defining it, and `bna.le` takes it as a bare fact. Tax law asked the same
question until 2013, when this Schedule replaced it by the rules written here.

## How it was checked

The program was written by hand, with an AI agent, from the text of the
Schedule.

- **HMRC's examples used while writing.** The 22 scenarios marked *as stated in
  the HMRC manual* are examples of the Residence and FIG Regime Manual. The
  program gives the manual's outcome for all of them.
- **HMRC's examples set aside.** Another 42 examples of the manual, with 63
  questions, were set aside until the rules were finished, then stated as facts
  without looking at the outcomes and run once. The program gave 61 of the 63
  outcomes. The two misses were one mistake: two equal periods of leave, stated
  in the same words, counted as one. Periods now have dates, and all 63 agree.
  Not all of them were unseen: for about 20 of the 42, the outcome or a remark
  about it had been met earlier, mostly on manual pages read for the other
  examples. The two misses were among those 20.
- **A second reading, in Python.** The Schedule was written again as two Python
  programs: one for the tests, ties and limits, compared on 300 random cases
  (900 answers), and one for dates, nights and homes, compared on 200 (800
  answers). All agree. The same author wrote both readings, so a shared
  misunderstanding of the law would not show.
- **The quotations.** Of the 136 rules, 71 quote the words they state and 6 only
  cite the paragraph. The other 59 count, convert dates or bring results
  together. The editor checks each quoted passage against the texts in
  `sources/`.

In the examples, as in life, somebody first decides whether a place is a home,
whether circumstances are exceptional, or whether an evening at the theatre is
unrelated to a journey. The scenarios state those findings as facts, so the
agreement with HMRC is about what follows from them.

**Where the count differs from the manual.** In the example of Yok Lin
(RFIG20540) the manual counts 14 days in the UK outside term-time, and the
dates it gives make 15 nights. Both are under the limit of 21, so the outcome is
the same.

## Limits

- **No tax adviser has reviewed it**, and neither has HMRC.
- **Split years (Part 3) and anti-avoidance (Part 4)** are left out. Of Part 5,
  only the definitions in paragraphs 145 to 147 are used.
- **Disregarded days.** Paragraph 28 leaves out the hours, and the leave, of
  days on which a person works more than 3 hours on the other side. The case
  must state its hours and leave without those days.
- **Missing facts count as false.** The query `missing` and a banner on the
  residence desk report the gaps the program knows how to look for: the days in
  the UK, an earlier year's residence, days at an overseas home, midnights in
  other countries, days with a child, and working days in the UK.
- **A verifier warning remains**, `non_stratified`: residence depends on *not*
  being resident in an earlier year, or on a relative's residence. It does no harm here, because
  each such step goes to an earlier year or leaves out one of the two people,
  so the reasoning always ends.
- **A search for the smallest change that flips the outcome** is possible (the
  **Flip…** button), but it took about a minute and a half on Amara's case.

## The files

| File | What it is |
|---|---|
| `statutory_residence_test.le` | the rules, the residence desk, the scenarios with their expected answers |
| `sources/finance_act_2013_schedule_45.txt` | Parts 1 and 2 of the Schedule and paragraphs 145 to 147, as in force from 1 April 2026 |
| `sources/hmrc_residence_manual_examples.txt` | the 22 examples of the manual used while writing |

Published at [legislation.gov.uk](https://www.legislation.gov.uk/ukpga/2013/29/schedule/45)
and in [HMRC's manual](https://www.gov.uk/hmrc-internal-manuals/residence-and-fig-regime-manual).

## Licence and disclaimer

Contains public sector information licensed under the
[Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
The program is an adaptation of that information. It is not published or
endorsed by HM Revenue and Customs. It is provided "as is", without warranty of
any kind, and is not tax advice.

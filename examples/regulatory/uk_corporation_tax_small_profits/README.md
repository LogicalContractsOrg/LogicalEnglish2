# UK corporation tax: the small profits rate and marginal relief, in Logical English

*Kind: example · Audience: readers of tax law and tax advisers · Status: written 23 December 2026*

A company resident in the United Kingdom pays corporation tax at 19 per cent
when its profits are at most £50,000, at 25 per cent when they are over
£250,000, and at 25 per cent less a deduction, called **marginal relief**, in
between. The two limits are divided among the company and its **associated
companies**: the companies that control it, that it controls, or that the same
people control. This folder holds the law that says so, Part 3A of the
Corporation Tax Act 2010 (sections 18A to 18N) with the rules of control in
sections 450 and 451, written as rules in English that a computer runs. Each
answer comes with its reasons, and each reason quotes the section it rests on.

## Start here

- [harbour_bakery](corporation_tax_small_profits.le?scenario=harbour_bakery&query=tax) — a family with five companies: which of them reduce the bakery's limits, and what that costs.
- [the adviser's screen](corporation_tax_small_profits.le?view=tax%20desk&scenario=harbour_bakery) — the same case as a screen, with the facts, the tax, its citations and what would change it.
- [ctm03925_marginal_relief](corporation_tax_small_profits.le?scenario=ctm03925_marginal_relief&query=tax) — the first worked example of HMRC's manual.

## Try this

1. Open [harbour_bakery](corporation_tax_small_profits.le?scenario=harbour_bakery&query=tax) and press **Query**: *the corporation tax of harbour bakery is 24625*. Click the answer for its reasons.
2. Run [cost of association](corporation_tax_small_profits.le?scenario=harbour_bakery&query=cost%20of%20association): *the associated companies of harbour bakery cost it 1875*.
3. Run [ignored companies](corporation_tax_small_profits.le?scenario=harbour_bakery&query=ignored%20companies): one company is dormant (section 18E(3)), another only holds shares (section 18F). [associated companies](corporation_tax_small_profits.le?scenario=harbour_bakery&query=associated%20companies) gives the reason for each link: the proof for the cafés goes through the holding company to Anna.
4. Choose [harbour_bakery_linked](corporation_tax_small_profits.le?scenario=harbour_bakery_linked&query=counted%20companies). The husband's garage now lends to the bakery and services its vans, so it counts too, and the tax is 25000.
5. On the same scenario, run [flip to marginal relief](corporation_tax_small_profits.le?scenario=harbour_bakery_linked&query=flip%20to%20marginal%20relief): each answer is one change to the facts that would bring the relief back. The search takes about ten seconds. On the adviser's screen, **Find the smallest changes** does the same for the tax, and takes about half a minute.
6. Run [cases of uncommercial letting](corporation_tax_small_profits.le?scenario=letting_company&query=cases%20of%20uncommercial%20letting). It needs no scenario. It lists the two ways in which letting land is not commercial, and says that no scenario here tests the first. **Add as scenario** writes one.
7. Run [controlling groups](corporation_tax_small_profits.le?scenario=ctm03941_two_companies&query=controlling%20groups): the smallest groups of shareholders that control each of two companies.

## What the program covers

| Part of the law | In the program |
|---|---|
| the small profits rate, marginal relief, the main rate (sections 3, 18A, 18B) | whole, for profits that are not ring fence profits |
| the limits, divided and reduced for a short period (section 18D) | whole |
| associated companies, dormant and passive holding companies left out (sections 18E, 18F) | whole |
| relatives' and partners' rights, which count only between businesses that are commercially interdependent (section 18G) | whole; the finding is a fact of the case, with who made it and why |
| preference shares, loans and trusts that do not associate companies (sections 18H, 18I, 18J) | the main conditions |
| augmented profits, with dividends from subsidiaries and consortium companies left out (sections 18L, 18M) | direct holdings |
| close investment-holding companies, which never get the lower rate (section 18N) | whole; the purpose of a company is a fact of the case |
| control: shares, votes, income, assets on winding up; nominees, controlled companies, relatives (sections 450, 451) | see *Limits* |
| rates for the financial years 2022 to 2027 | each cites its Finance Act |

## How it was checked

The program was written by hand, with an AI agent, from the text of the Act.
Three checks do not depend on the reading of whoever wrote it:

- **HMRC's own examples.** The scenarios named `ctm…` are the worked examples
  of the Company Taxation Manual, CTM03925 to CTM03958. `ghelanis_superstore`
  is the tribunal case the manual reports (TC03251); the manual gives the
  percentages held by groups, and the individual holdings are the ones that
  give those percentages.
- **HMRC's online calculator.** HMRC publishes the source of its marginal
  relief calculator. Its method was written again in Python, and the two were
  compared on 300 random companies, with short periods, periods across
  1 April, exempt dividends and changing numbers of associated companies. Four
  differed by a penny, on exact half pennies; with that rounding corrected, all
  300 agree. The scenario `calculator_test_six_months` is one of the
  calculator's own tests.
- **The quotations.** The program checks each passage it quotes against the
  texts in `sources/`.

The other scenarios were written for this program. Their expected taxes come
from the Python calculation, and their other answers were worked out from the
Act before the program ran.

**Where the answers differ from the manual.** The manual rounds in the middle
of its sums, so three examples differ by pennies: CTM03925 (£20,406, here
20406.12), CTM03930 (£11,762.50, by months; here 11762.49, by days, as the
page itself says is strictly right) and CTM03955 (£41,160.94, here 41160.96).
In CTM03958 the difference is £1.20 (£21,055.56, here 21056.76). That page
divides the days of the financial year 2031 by 365. The year has 366 days, and
CTM03955 says to use the days of the financial year, as the calculator does.

## Limits

- **Ring fence profits** (oil and gas) have their own rules in Part 8 of the
  Act. For them the program gives no answer.
- **Groups of persons** control a company together through the shares they hold
  themselves. The shares of a member's relatives, nominees or companies are
  added for one person who controls alone, not for a member of a group. The
  rights left out by sections 18H to 18J are also not left out for groups.
- **Rights a person is only entitled to acquire** (section 451(2)), such as
  options, must be stated as holdings.
- **Holdings do not change during the period.** A company that is associated for
  part of it is stated with its dates (*are under common control from … to …*).
- **Subsidiaries** are recognised through direct holdings only.
- **Missing findings.** Until the finding on commercial interdependence is
  recorded, the relative's company is left out, and the query `findings needed`
  and a banner on the adviser's screen say so.
- Marginal relief is given whenever the conditions hold. Claims, payment dates
  and the rules for unit trusts and real estate investment trusts are not here.

## The files

| File | What it is |
|---|---|
| `corporation_tax_small_profits.le` | the rules, the adviser's screen, the scenarios with their expected answers |
| `groups.pl` | a few lines of Prolog that list the groups that a set of shareholders can form |
| `sources/` | the text of the Act, the Finance Act sections, the regulations and the manual pages, as published on 23 December 2026 |

Published at [legislation.gov.uk](https://www.legislation.gov.uk/ukpga/2010/4/part/3A),
in [HMRC's manual](https://www.gov.uk/hmrc-internal-manuals/company-taxation-manual/ctm03900) and
in the [calculator's source](https://github.com/hmrc/marginal-relief-calculator-frontend) (commit `de14666f`).

## Licence and disclaimer

Contains public sector information licensed under the
[Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
The program is an adaptation of that information. It is not published or
endorsed by HM Revenue and Customs. It is provided "as is", without warranty of
any kind, and is not tax advice.

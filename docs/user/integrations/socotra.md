# Socotra and Logical English

*Kind: migration guide · Audience: Socotra product configurators and developers (classic JSON and Liquid configurations) · Status: current (checked 2026-12-08)*

This guide is for you if you configure Socotra products in the classic
format, with Liquid premium calculations and underwriting guidelines. The
translator reads such a product configuration and writes a Logical English
(LE) program, its *twin* (the words *twin*, *ledger*, *residue block* and
*pending* are defined in [the ideas you will
meet](index.md#the-ideas-you-will-meet)). Your fields become the facts of a
quote, your Liquid scripts become rules that cite the passage they come
from, your rate tables become decision tables, and generated quotes, priced
by your own Liquid, become the twin's tests. The translator does not read
configurations of the current Socotra Insurance Suite, the JavaScript Rating
Plugin that replaced the Liquid premium calculations, or anything outside
rating, taxes, fees and underwriting, and there is no way back to Socotra.
On the hosted service a translation has no quotes, because the service lacks
the Liquid interpreter that prices them (`python-liquid`); you can still
write quotes yourself, or translate on your own installation.

## Contents

- [At a glance](#at-a-glance)
- [A small example](#a-small-example)
- [Try it](#try-it)
- [How Socotra maps to Logical English](#how-socotra-maps-to-logical-english)
- [Differences in meaning](#differences-in-meaning)
- [What is not translated](#what-is-not-translated)
- [How the translation was checked](#how-the-translation-was-checked)
- [The published twins](#the-published-twins)
- [See also](#see-also)

## At a glance

| | |
|---|---|
| Reads | a classic product configuration as a zip file: the product library's layout (`<Product>/policy/...`) or a configuration's (`products/<name>/policy/...`). A lone `policy.json` or `exposure.json` gives its fields only |
| Writes | one LE program per product, with generated quotes as scenarios, a *quote desk* view, a ledger, and your files unchanged in `sources/<Product>/` |
| Back to Socotra | none |
| Needs | Python 3 with `python-liquid` 2.x to price the generated quotes; not installed on the hosted service |
| Checked against | your product's own Liquid, run by `python-liquid` with Socotra's filters imitated. Nothing was compared with a Socotra tenant |
| Result | the 17 products of Socotra's public product library: 992 of 992 expected values that can run, and 100 pending behind four residue blocks. See [How the translation was checked](#how-the-translation-was-checked) |
| Twins | `examples/migration/socotra/miniature/`, a small product of our own; the product library's twins are private |
| Licence of the twins | the miniature: Apache-2.0. The product library states no licence, so its twins are not published |

## A small example

The example is bicycle theft insurance that we wrote in Socotra's format:
one policy field, one exposure, one peril (`theft`, with no fields of its
own) and two scripts.

<!-- from: examples/migration/socotra/miniature/sources/Bicycle/policy/policy.json -->
```json
{
  "fields": [
    {
      "name": "channel",
      "title": "Sales Channel",
      "type": "select",
      "values": ["Direct", "Agent"]
    }
  ]
}
```

<!-- from: examples/migration/socotra/miniature/sources/Bicycle/policy/exposures/Bicycle/exposure.json -->
```json
{
  "name": "Bicycle",
  "displayName": "Tell us about your bicycle",
  "fields": [
    {
      "name": "bicycle_type",
      "title": "Type of bicycle",
      "type": "select",
      "values": ["Road", "Mountain", "Electric", "Cargo"]
    },
    {
      "name": "bicycle_price",
      "title": "What did the bicycle cost?",
      "type": "number"
    },
    {
      "name": "stored_indoors",
      "title": "Is the bicycle kept indoors at night?",
      "type": "select",
      "values": ["Yes", "No"]
    }
  ]
}
```

<!-- from: examples/migration/socotra/miniature/sources/Bicycle/policy/exposures/Bicycle/perils/theft.premium.liquid -->
```liquid
{% comment %}
	Written by Logical Contracts as an illustration, in the file format of Socotra.
	It is not taken from Socotra's products, documentation or customers. Apache-2.0.
{% endcomment %}
{% assign policy_v = data.policy_characteristics.field_values %}
{% assign exp_v = data.exposure_characteristics.field_values %}

{% assign premium = exp_v.bicycle_price | times: 0.05 %}
{% if exp_v.bicycle_type == 'Electric' %}
	{% assign premium = premium | plus: 20 %}
{% endif %}
{% if exp_v.stored_indoors == 'Yes' %}
	{% assign premium = premium | times: 0.8 %}
{% endif %}
{% if policy_v.channel == 'Agent' %}
	{{ premium | times: 0.1 | round: 2 | add_year_commission: "Agent" }}
{% endif %}

{{ premium | round: 2 | set_year_premium }}
```

<!-- from: examples/migration/socotra/miniature/sources/Bicycle/policy/underwriting.guidelines.liquid -->
```liquid
{% comment %}
	Written by Logical Contracts as an illustration, in the file format of Socotra.
	It is not taken from Socotra's products, documentation or customers. Apache-2.0.
{% endcomment %}
{% assign exposure_v = data.policy.exposures[0].characteristics[0].field_values %}

{{ "accept" | set_underwriting_decision }}

{% if exposure_v.bicycle_price > 6000 %}
	{{ "reject" | set_underwriting_decision }}
	{{ "The bicycle cost more than 6000, the most this product insures" | add_underwriting_note }}
{% endif %}

{% if exposure_v.bicycle_type == "Cargo" and exposure_v.stored_indoors == "No" %}
	{{ "reject" | set_underwriting_decision }}
	{{ "A cargo bicycle must be kept indoors at night" | add_underwriting_note }}
{% endif %}
```

The rules part of the twin (the header comment and disclaimer omitted):

<!-- from: examples/migration/socotra/miniature/bicycle.le lines 14-105 -->
```le
the target language is: prolog.

the functions are:
    the yearly premium for *a peril* on *an exposure* is *an amount*.
    the theft premium for *a bicycle* is *a number*.
    the stored indoors of *a bicycle* is *a value*; scenario element.
    the theft premium at step two for *a bicycle* is *a number*.
    the bicycle type of *a bicycle* is *a value*; scenario element.
    the bicycle price of *a bicycle* is *a number*; scenario element.
    the yearly commission to *a recipient* for *a peril* on *an exposure* is *an amount*.
    the channel of *a policy* is *a value*; scenario element.
    the underwriting decision for *a policy* is *a decision*.
    the provisional underwriting decision for *a policy* is *a decision*.
    the provisional underwriting decision at step two for *a policy* is *a decision*.

the templates are:
    *an exposure* is insured under *a policy*; scenario element.
    *an exposure* is covered for *a peril*; scenario element.
    the underwriting notes for *a policy* include *a note*.

the knowledge base bicycle includes:

the text of "Bicycle/policy/exposures/Bicycle/perils/theft.premium.liquid" is at "sources/Bicycle/policy/exposures/Bicycle/perils/theft.premium.liquid".

the text of "Bicycle/policy/underwriting.guidelines.liquid" is at "sources/Bicycle/policy/underwriting.guidelines.liquid".

the text of Bicycle rating quotes is at "quotes.json".

rule theft_premium_2 with provenance "Bicycle/policy/exposures/Bicycle/perils/theft.premium.liquid",
        confer "{% assign premium = exp_v.bicycle_price | times: 0.05 %} {% if exp_v.bicycle_type == 'Electric' %} {% assign premium = premium | plus: 20 %} {% endif %}":
the theft premium at step two for a bicycle is a number N if
    the bicycle price of the bicycle is a number M
    and the bicycle type of the bicycle is "Electric"
        and N = M * 0.05 + 20
        otherwise N = M * 0.05.

rule theft_premium_1 with provenance "Bicycle/policy/exposures/Bicycle/perils/theft.premium.liquid",
        confer "{% if exp_v.stored_indoors == 'Yes' %} {% assign premium = premium | times: 0.8 %} {% endif %}":
the theft premium for a bicycle is a number N if
    the theft premium at step two for the bicycle is a number M
    and the stored indoors of the bicycle is "Yes"
        and N = M * 0.8
        otherwise N is equal to M.

rule theft_yearly_premium_final with provenance "Bicycle/policy/exposures/Bicycle/perils/theft.premium.liquid",
        confer "{{ premium | round: 2 | set_year_premium }}":
the yearly premium for theft on an exposure is an amount N if
    the exposure is covered for theft
    and N = round(the theft premium for the exposure * 100) / 100.0.

rule theft_year_commission_one_final with provenance "Bicycle/policy/exposures/Bicycle/perils/theft.premium.liquid" at line 16:
the yearly commission to "Agent" for theft on an exposure is an amount N if
    the exposure is covered for theft
    and the exposure is insured under a policy
    and the channel of the policy is "Agent"
    and N = round(the theft premium for the exposure * 0.1 * 100) / 100.0.

rule underwriting_underwriting_decision_2 with provenance "Bicycle/policy/underwriting.guidelines.liquid" at lines 7 to 17:
the provisional underwriting decision at step two for a policy is a decision if
    an exposure is insured under the policy
    and the bicycle price of the exposure is a number N
    and N > 6000
    and the decision is equal to "reject"
    otherwise the decision is equal to "accept".

rule underwriting_underwriting_decision_1 with provenance "Bicycle/policy/underwriting.guidelines.liquid" at lines 7 to 17:
the provisional underwriting decision for a policy is a decision if
    an exposure is insured under the policy
    and the bicycle type of the exposure is "Cargo"
    and a second exposure is insured under the policy
    and the stored indoors of the second exposure is "No"
    and the decision is equal to "reject"
    otherwise the provisional underwriting decision at step two for the policy is a second decision
    and the decision is equal to the second decision.

rule underwriting_underwriting_decision_final with provenance "Bicycle/policy/underwriting.guidelines.liquid" at lines 7 to 15:
the underwriting decision for a policy is the provisional underwriting decision for the policy if
    the policy is a policy.

rule underwriting_note_one_final with provenance "Bicycle/policy/underwriting.guidelines.liquid" at line 11:
the underwriting notes for a policy include "The bicycle cost more than 6000, the most this product insures" if
    the policy is a policy
    and an exposure is insured under the policy
    and the bicycle price of the exposure > 6000.

rule underwriting_note_two_final with provenance "Bicycle/policy/underwriting.guidelines.liquid" at line 16:
the underwriting notes for a policy include "A cargo bicycle must be kept indoors at night" if
    the policy is a policy
    and an exposure is insured under the policy
    and the bicycle type of the exposure is "Cargo"
    and a second exposure is insured under the policy
    and the stored indoors of the second exposure is "No".
```

How to read it:

1. **Templates and types.** Each field is a *template*, a sentence with
   places, marked `scenario element` because a quote states it and no rule
   concludes it. The word in a place is its type: *a number* holds a
   number, *an amount* a sum of money, *a value* text or a number, *a
   decision* the text that `set_underwriting_decision` receives. The
   templates under `the functions are:` have one value for given arguments,
   so a rule can use `the theft premium for the exposure` inside a formula
   ([language reference §2.4](../reference/language.md#sec-2.4)). The
   exposure `Bicycle` became the type *a bicycle*.
2. **Text in quotes.** A rule writes a text value in double quotes
   (`"reject"`); an answer prints it without them (*the underwriting
   decision for policy 1 is reject*).
3. **`otherwise`.** Each `assign` that an `if` can change became a quantity
   of its own, defined by an `otherwise` cascade. A line that starts with
   `otherwise` is the alternative that applies when the conditions above it,
   in the same indented block, fail ([§17.2](../reference/language.md#sec-17.2)).
   In `theft_premium_2` the cascade covers the type test only: the price
   condition comes before it, so a bicycle with no price has no premium.
   The quantities are numbered from the last value back: `the theft premium`
   is the final `premium`, `the theft premium at step two` the value before
   the indoor discount.
4. **Output filters.** `set_year_premium` became the conclusion *the yearly
   premium for theft on an exposure*, under `the exposure is covered for
   theft`; `add_year_commission: "Agent"` concludes a commission to "Agent"
   under the condition of its `if`.
5. **Underwriting.** A later `set_underwriting_decision` replaces an earlier
   one, so the cascade tries your last `if` first (cargo), then the one
   before it (price), then `accept`. Notes add up, so each
   `add_underwriting_note` is a rule of its own. `the policy is a policy`
   only names the policy that the rule is about; a quote states it.
6. **`exposures[0]`.** Your script reads both fields from one exposure,
   `data.policy.exposures[0]`. The twin has no "first exposure", so each
   condition reads *an* exposure of the policy, and the second condition
   names its exposure afresh (*a second exposure*). With one bicycle per
   policy the two are the same; the ledger marks the reading
   *approximated*, and [Differences in meaning](#differences-in-meaning)
   says what happens with two.
7. **Citations.** A short passage is quoted after `confer`; a longer one is
   given by line numbers. The two decision rules both cite lines 7 to 17,
   the whole decision logic, rather than their own `if`.

Each generated quote is a scenario. This one changes the base quote's
bicycle type to Electric:

<!-- from: examples/migration/socotra/miniature/bicycle.le lines 152-165 -->
```le
scenario quote_exposure_Bicycle_bicycle_type_Electric is, as stated in Bicycle rating quotes at quote exposure_Bicycle_bicycle_type_Electric:
    policy 1 is a policy.
    the channel of policy 1 is "Direct".
    bicycle 1 is a bicycle.
    bicycle 1 is an exposure.
    bicycle 1 is insured under policy 1.
    the bicycle type of bicycle 1 is "Electric".
    the bicycle price of bicycle 1 is 1000.
    the stored indoors of bicycle 1 is "Yes".
    bicycle 1 is covered for theft.
    underwriting_decision expects answers ["the underwriting decision for policy 1 is accept"].
    underwriting_notes expects answers [].
    yearly_commissions expects answers [].
    yearly_premiums expects answers ["the yearly premium for theft on bicycle 1 is 56.0"].
```

The expected answers are what your Liquid computed for the same quote. The
query `yearly_premiums` on this scenario answers *the yearly premium for
theft on bicycle 1 is 56.0*. Its explanation, in outline (the editor shows
the same steps as a tree, with each rule's cited passage):

```
the yearly premium for theft on bicycle 1 is 56.0          (rule theft_yearly_premium_final)
    bicycle 1 is covered for theft, as stated in Bicycle rating quotes at quote exposure_Bicycle_bicycle_type_Electric
    the theft premium for bicycle 1 is 56.0                 (rule theft_premium_1)
        the theft premium at step two for bicycle 1 is 70.0 (rule theft_premium_2)
            the bicycle price of bicycle 1 is 1000, as stated in Bicycle rating quotes at quote …
            the bicycle type of bicycle 1 is Electric, as stated in Bicycle rating quotes at quote …
            70.0 = 1000*0.05+20
        the stored indoors of bicycle 1 is Yes, as stated in Bicycle rating quotes at quote …
        56.0 = 70.0*0.8
    56.0 = round(56.0*100)/100.0
```

The seven quotes are a base quote (Direct, a Road bicycle that cost 1000,
kept indoors) and six that each change one field: the channel to Agent, the
type to Mountain, Electric or Cargo, the price to 12000 (twice the 6000 that
the script compares it with), and indoors to No. Because each quote changes
one field, none has a cargo bicycle kept outdoors, and the cargo rule is not
tested by the generated quotes; [Try it](#try-it) shows how to test it.

## Try it

On the hosted service the translators are available to every signed-in
visitor (see [the sign-in](index.md#the-ideas-you-will-meet)).

To run the example:

1. Open
   [`https://le2.logicalcontracts.com/editor/index.html?example=migration/socotra/miniature/bicycle`](https://le2.logicalcontracts.com/editor/index.html?example=migration/socotra/miniature/bicycle),
   or select **File ▸ Open example from server…** and choose
   `migration/socotra/miniature/bicycle`.
2. In the **Query** tab, select the scenario
   `quote_exposure_Bicycle_bicycle_type_Electric` and the query
   `yearly_premiums` (see [Running queries](../guide/editor.md#running-queries)).
3. Click **Query**. The answer is *the yearly premium for theft on bicycle 1
   is 56.0*. Click the answer to see its explanation.
4. Select **Misc ▸ Run the Program's Tests…** to run the expected answers of
   all seven quotes.

To test the cargo rule:

1. In the program text, copy the scenario
   `quote_exposure_Bicycle_bicycle_type_Cargo` and paste the copy after it.
2. In the copy, change the name to `cargo_outdoors`, change `the stored
   indoors of bicycle 1 is "Yes"` to `"No"`, and delete the four
   `expects answers` lines.
3. Run the query `underwriting_decision` on `cargo_outdoors`. The answer is
   *the underwriting decision for policy 1 is reject*; `underwriting_notes`
   gives the cargo note, and `yearly_premiums` gives 50.0, as your Liquid
   does.

The **quote desk** view shows a quote as an underwriter reads it, with a red
banner when the decision is `reject`. Select **Misc ▸ Open Executive View**
to open it (see [the executive view](../guide/executive-view.md)).

To translate one of your own products:

1. Zip the product folder, the one that holds `policy/policy.json`.
2. Select **File ▸ Open…** (or **File ▸ Import from Another System…**) and
   select the zip.
3. Read the note below the menu bar. For the example it reads "Bicycle: 16
   ledger elements encoded, 1 approximated, no residue; 0 writer errors",
   then "The quotes' expectations: 28 pass, 0 fail, 0 errors". A ledger
   element is one thing the translator accounted for: a field, a peril, a
   script, an `if` that sets a variable, an output filter, or a data access
   such as `exposures[0]`. *Writer errors* count what could not be written
   as program text; there should be none.
4. Select **File ▸ Save As…** to keep the program: the server keeps an
   upload and its translation for one day.

Where `python-liquid` is missing, the note and the program's first comment
say "Quote scenarios skipped" with the reason, and the rest of the twin is
the same. Write a quote as a scenario, as in the cargo steps above, and run
the queries on it. If the zip holds several products, the translator takes
the first in alphabetical order and names the others in the note.

On your own installation, the expected answers of a twin run from the
command line in the root of the repository:

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/socotra/miniature/bicycle.le', R), print_test_result(R), halt."
```

The translator's README, [`migration/socotra/README.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/socotra/README.md),
says how to translate a product from the command line.

## How Socotra maps to Logical English

The translator reads the Liquid without running it: it follows every
branch, and writes a rule for each value that an output filter receives.

| Socotra | Logical English | Note |
|---|---|---|
| policy field | `the channel of *a policy* is *a value*; scenario element.` | a field that no script reads is not declared; the ledger lists it |
| exposure and its fields | a type named after the exposure, and its templates: `the bicycle price of *a bicycle* is *a number*` | a quote states both `bicycle 1 is a bicycle.` and `bicycle 1 is an exposure.` |
| peril and its characteristics | `*an exposure* is covered for *a peril*`, `the deductible for *a peril* on *an exposure* is *an amount*` | |
| `select` value | a text, or a number when it reads as one | |
| `assign` changed in a branch | one quantity per step, defined by an `otherwise` cascade | |
| `if` / `elsif` / `else` / `unless`, `case` / `when` | an `otherwise` cascade | |
| `plus`, `minus`, `times`, `divided_by` | arithmetic | `divided_by` on two whole numbers is `//` |
| `round`, `round: 2` | `round(M)`, `round(M * 100) / 100.0` | |
| `set_year_premium`, `set_year_technical_premium`, `set_month_premium`, `add_year_commission`, … | `the yearly premium for theft on an exposure is an amount N`, and similar, under `the exposure is covered for theft` | |
| `taxes/<tax>.premium.liquid` | `the sales tax for *a peril* on *an exposure* is *an amount*` | |
| `set_underwriting_decision` | `the underwriting decision for *a policy* is *a decision*`, last setting first | the decision is the text your script sets: `accept`, `reject`, `none` |
| `add_underwriting_note` | `the underwriting notes for *a policy* include *a note*`, one rule per note | |
| `add_fee` in `policy.calculations.liquid`, with `fees.json` | `the transaction fee for *a policy* is *an amount*` and its description | |
| `gross_premium`, `gross_taxes` | the sum of the perils' yearly premiums, or taxes | |
| `"table" \| lookup: key` | an LE decision table with unique match, loaded from your CSV file, read through `the <table> lookup of *a key* is *a value*` | a key with no row gives 0 |
| `data.policy.exposures[0]` | an exposure of the policy | approximated |
| `for` over exposures or perils | a condition about some exposure or peril, or a `sum` for an accumulator | |
| `timestamp_millis_print: "YYYY"` of a date | `the year of *a date* is *a number*` | from `lib/temporal`, copied next to the twin |
| anything else | a residue block | see [What is not translated](#what-is-not-translated) |
| document templates (`*.template.liquid`) | not read | listed in the ledger |

The quotes are generated. The base quote takes the first value of each
`select`, a typical number for each number field (chosen by its name: a
price of 1000, an age of 40, and so on), and the first key of the table for
a field that a script looks up. Each further quote changes one field that a
script reads: another `select` value, another table key, or twice a
threshold that a script compares the field with. At most ten quotes are
kept.

## Differences in meaning

- **How a quote reaches your Liquid.** The reference run gives each field
  one plain value: a `select` as text, a number field as a number
  (`"bicycle_price": 1000`), as Socotra's own `premium_test` request in
  `socotra/public` does and as the product library's scripts assume when
  they compare `field_values.sales >= 5000000`. The platform's API holds
  field values as lists of texts; whether your tenant hands a number field
  to Liquid as a number or as text was not checked, and a comparison such
  as `bicycle_price > 6000` depends on it. Each quote has one set of
  characteristics, so `characteristics[0]` is the only set; after an
  endorsement a policy has several, and the twin does not model that
  history.
- **Yearly figures.** `the yearly premium` is the value your script passes
  to `set_year_premium`, for a whole year. Neither the reference run nor
  the twin prorates it over a policy term. Gross premium and taxes are sums
  over one quote, without endorsements or term changes.
- **A field the quote does not state.** Your Liquid reads nil; the twin has
  no fact, so a rule that reads the field does not apply and the query may
  have no answer (in the example, a bicycle with no price has no premium,
  where Liquid would charge 16). A table key with no row gives 0 in both.
  The ledger marks each lookup *approximated*, and lists every variable
  that a script reads but no script assigns.
- **`exposures[0]`.** The twin reads any exposure, and two conditions on
  `exposures[0]` can read two different exposures. A policy with a cargo
  bicycle kept indoors and a road bicycle kept outdoors is rejected by the
  twin; your Liquid accepts it when the cargo bicycle is first.
- **Loops.** A decision made inside a loop is read as "made when some item
  meets the condition"; which item the loop saw last is not recorded.
- **Numbers.** The reference run uses the arithmetic of Shopify's Liquid
  (whole numbers stay whole, other numbers are binary floating point,
  rounding half away from zero) in place of python-liquid's own decimal
  arithmetic, and the twin computes the same way, with no rounding of its
  own: an expected answer can read `0.8500000000000001`. Whether Socotra's
  engine rounds the same way was not checked. Where the translator cannot
  know that both sides of a `divided_by` are whole, it writes `/`, and the
  ledger marks the division *approximated*.
- **Values.** A value that reads as a number is a number (`0005` is 5), and
  a value that starts with a comparison sign is written in words (`<50%` is
  `under 50%`), in the rules, the quotes and the copied table alike, because
  LE reads a table cell that starts with `<` as a condition. In a quote you
  write by hand, write such values as the twin does: `"2"` does not match a
  rule that compares with the number 2.

## What is not translated

Besides what the opening lists, these become a residue block, with the
whole script kept as Liquid comments:

- a filter that is neither Liquid arithmetic nor one of Socotra's output
  filters (for example `get_30_360_day_count`);
- arithmetic on dates or times;
- a variable assigned inside a loop and read after it;
- a loop over a repeatable field group;
- a Liquid tag the translator does not know.

The block says why the script was not translated, what the missing rules
must conclude, and which fields the script reads. The expected answers that
depend on it are pending. Translate the block by hand, or with the
[Contract Assistant](../guide/assistants.md#the-contract-assistant) in
residue mode, and restore the pending answers.

## How the translation was checked

A configuration has no rating tests, and the harness of `socotra/public`
prices a peril on a live tenant without expected results. The expected
answers therefore come from a *reference run*: the translator's `oracle.py`
runs your product's own Liquid in `python-liquid`, with Socotra's filters
(`set_year_premium`, `lookup`, `set_underwriting_decision` and the others)
imitated, on the generated quotes. The unit is the *expected value*: one
output of one query on one quote.

| Products | Engine | Expected values reproduced |
|---|---|---|
| The miniature (Bicycle), 7 quotes | python-liquid 2.3.7, 8 December 2026 | 28 of 28 |
| Socotra's product library, 17 products, 140 quotes | python-liquid 2.3.1, 26 October 2026 | 992 of 992 that can run; 100 pending |

In the product library, 14 of the 17 products reproduce every quote. The 100
pending values depend on four residue blocks in three products: Homeowners
(20, an underwriting script that reads a loop variable after the loop),
Product Liability (50, a loop over a repeatable field group) and Travel
Multi Trip (30, date arithmetic and `get_30_360_day_count`, which the
reference run cannot execute either). The ledgers count 1,265 elements
encoded, 76 approximated and 4 residue.

No result was compared with a Socotra tenant. To compare one quote:

1. On a test tenant, create a policy with the scenario's field values (the
   policy fields, one exposure with its fields, the perils it is covered
   for), with a term of one year.
2. Price it, and compare each peril's yearly premium and the underwriting
   result with the scenario's expected answers.
3. If they differ, run the twin's query on the scenario and read the
   explanation: each step names the rule and the passage of your Liquid it
   comes from.

## The published twins

`examples/migration/socotra/miniature/` holds the Bicycle product: its
configuration in `sources/Bicycle/`, the twin `bicycle.le`, its ledger and
the reference run (`quotes.json`), under the Apache-2.0 licence, with a
disclaimer in its README.

The twins of the 17 products of `socotra/product-library` are not
published: that repository states no licence, and each twin carries a copy
of its product's files.

## See also

- [Other systems: importing and exporting](index.md) and [the gallery](gallery.md)
- In the language reference: [functions](../reference/language.md#sec-2.4),
  [`otherwise` cascades](../reference/language.md#sec-17.2),
  [decision tables](../reference/language.md#sec-17.3),
  [aggregates](../reference/language.md#sec-5),
  [rule labels and provenance](../reference/language.md#sec-15.5),
  [views](../reference/language.md#sec-17.10)
- Socotra: [documentation](https://docs.socotra.com),
  [Premium Calculations (Legacy)](https://ccdocs.socotra.com/financials/premium-legacy.html),
  [socotra/product-library](https://github.com/socotra/product-library),
  [socotra/public](https://github.com/socotra/public)
- [Liquid](https://shopify.github.io/liquid/) and [python-liquid](https://jg-rp.github.io/liquid/)

Socotra is a trademark of Socotra, Inc. Socotra did not make this translator
and did not take part in this work.

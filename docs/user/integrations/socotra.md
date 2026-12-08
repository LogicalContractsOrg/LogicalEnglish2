# Socotra and Logical English

*Kind: migration guide · Audience: Socotra product configurators and developers (classic JSON and Liquid configurations) · Status: current (checked 2026-12-08)*

This guide is for you if you configure Socotra products in the classic
format: `policy.json`, exposures and perils, Liquid scripts for rating,
taxes, fees and underwriting, and CSV rate tables. The translator reads such
a product configuration and writes a Logical English (LE) program, its
*twin* (see [the ideas you will meet](index.md#the-ideas-you-will-meet)): your
fields become the facts of a quote, your Liquid scripts become rules that
cite the file and the passage they come from, and your rate tables become
decision tables. Because a configuration has no rating tests, the translator
makes its own quotes, prices them with your Liquid, and keeps them in the
twin as scenarios. It reads the Liquid premium calculations that Socotra's
documentation now marks as legacy, not the JavaScript Rating Plugin, and it
goes in one direction only. What it leaves out is in [What is not
translated](#what-is-not-translated).

Socotra did not make this translator and did not review it.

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
| Reads | a classic product configuration, as a zip file or a folder: the product library's layout (`<Product>/policy/...`) or a configuration's (`products/<name>/policy/...`), found up to three folders down. A lone `policy.json` or `exposure.json` gives its fields only |
| Writes | one LE program per product: templates for the fields, rules for the scripts, the rate tables, generated quotes as scenarios, a *quote desk* view, a ledger, and the product's files unchanged in `sources/<Product>/` |
| Back to Socotra | none |
| Needs | Python 3 with `python-liquid` 2.x to price the generated quotes. Without it the twin has no scenarios. The hosted service does not have `python-liquid` at present |
| Checked against | your product's own Liquid, run by `python-liquid` with Socotra's filters imitated. Socotra's platform was not run |
| Result | the 17 products of Socotra's public product library: 992 of 992 expected values that can run, and 100 more pending behind four residue blocks (ledgers of 26 October 2026). See [How the translation was checked](#how-the-translation-was-checked) |
| Twins | `examples/migration/socotra/miniature/`, a small product of our own. The twins of the product library are private |
| Licence of the twins | the miniature: Apache-2.0. The product library states no licence, so its twins are not published |

## A small example

The example is a product that we wrote for this guide, in Socotra's format:
bicycle theft insurance with one policy field, one exposure with three
fields, one peril and two scripts. It is not taken from Socotra's products,
documentation or customers. The policy has one field, the sales channel:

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

The exposure, a bicycle:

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

The peril `theft` (`theft.json`) has no fields, an aggregate indemnity of
8000 and a deductible of 50; no script reads them. Its rating script charges
5 percent of the bicycle's price, 20 more for an electric bicycle, 20 percent
less when the bicycle is kept indoors, and pays an agent 10 percent:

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

The underwriting script accepts by default, and rejects a bicycle that cost
more than 6000 or a cargo bicycle that is not kept indoors, each with a note:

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
	{{ "The bicycle cost more than 6000: refer it to an underwriter" | add_underwriting_note }}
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
the underwriting notes for a policy include "The bicycle cost more than 6000: refer it to an underwriter" if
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

What the translator made of each part:

1. Each field is a *template*, a sentence pattern with places, marked
   `scenario element` because a quote states it and no rule concludes it.
   Most templates are *functions* (`… is *a number*`), so that a rule can use
   `the theft premium for the exposure` as a value inside a formula
   ([language reference §2.4](../reference/language.md#sec-2.4)). The exposure
   kind `Bicycle` became the type *a bicycle*.
2. The rating script reassigns `premium` twice, and each reassignment inside
   an `if` became a quantity of its own, defined by an `otherwise` cascade
   ([§17.2](../reference/language.md#sec-17.2)). The translator numbers the
   quantities from the last value back: `the theft premium` is the final
   value, `the theft premium at step two` the value before the indoor
   discount.
3. Each output filter became the conclusion of a rule: `set_year_premium`
   is `the yearly premium for theft on an exposure`, and
   `add_year_commission: "Agent"` is a commission to "Agent", under the
   condition of its `if`. `round: 2` is `round(x * 100) / 100.0`.
4. In the underwriting script a later `set_underwriting_decision` replaces
   an earlier one, so the cascade tries the last `if` first: the cargo rule,
   then the price rule, then `accept`. Notes are added, not replaced, so each
   `add_underwriting_note` is a rule of its own.
5. `data.policy.exposures[0]` became "an exposure insured under the policy".
   The ledger marks this reading *approximated*; see [Differences in
   meaning](#differences-in-meaning).
6. Every rule cites its file and its passage: a short passage is quoted
   after `confer`, a longer one is given by line numbers. The lines
   `the text of … is at …` point to the copies in `sources/`, which the
   editor's source viewer opens.

The quotes are scenarios. This is the quote that changes the base quote's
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

The expected answers are what your Liquid computed for this quote in the
reference run (see [How the translation was checked](#how-the-translation-was-checked)).
The query `yearly_premiums` on this scenario answers *the yearly premium for
theft on bicycle 1 is 56.0*. Its explanation, in outline (the editor shows
the same steps as a tree, and each rule's cited passage):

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

The twin's seven quotes are a base quote (Direct, a Road bicycle that cost
1000, kept indoors) and six quotes that each change one field: the channel
to Agent, the type to Mountain, Electric or Cargo, the price to 12000 (twice
the threshold 6000 that the script compares it with), and indoors to No.
Because each quote changes one field, none has a cargo bicycle kept
outdoors: the second underwriting rule is translated but not tested by the
generated quotes. A quote with that combination, written by hand on
8 December 2026, was rejected with the cargo note, and its premium was 50.0,
by both the twin and the reference run.

## Try it

On the hosted service the translators are available to every signed-in
visitor (see [the sign-in](index.md#the-ideas-you-will-meet)). The editor is
at `https://le2.logicalcontracts.com/editor/index.html`.

To run the example:

1. Open
   [`https://le2.logicalcontracts.com/editor/index.html?example=migration/socotra/miniature/bicycle`](https://le2.logicalcontracts.com/editor/index.html?example=migration/socotra/miniature/bicycle),
   or select **File ▸ Open example from server…** in the editor and choose
   `migration/socotra/miniature/bicycle`.
2. In the **Query** tab, select the scenario
   `quote_exposure_Bicycle_bicycle_type_Electric` and the query
   `yearly_premiums` (see [Running queries](../guide/editor.md#running-queries)).
3. Click **Query**. The answer is *the yearly premium for theft on bicycle 1
   is 56.0*.
4. Click the answer to see its explanation.
5. Select **Misc ▸ Run the Program's Tests…** to run the expected answers of
   all seven quotes.
6. Select **File ▸ Show the Original…** to see the product's files next to
   the twin.

To try the cargo rule, copy the base quote in the [Scenario
Editor](../guide/editor.md#the-scenario-editor), set the bicycle type to
"Cargo" and indoors to "No", and run `underwriting_decision`.

The **quote desk** view shows a quote as an underwriter would read it: the
policy, the bicycle and the coverage, the yearly premium with its reasons
and citations, the commissions, and the underwriting decision and notes,
with a red banner "Declined by underwriting: this policy cannot be bound"
when the decision is `reject`. To open it, select **Misc ▸ Open Executive
View**, which runs the program for its users without showing its text (see
[the executive view](../guide/executive-view.md)).

To translate one of your own products:

1. Zip the product folder, the one that holds `policy/policy.json`.
2. Select **File ▸ Open…** (or **File ▸ Import from Another System…**) and
   select the zip.
3. Read the note that the editor shows below the menu bar. For the example
   it reads "Bicycle: 16 ledger elements encoded, 1 approximated, no
   residue; 0 writer errors", then "The quotes' expectations: 28 pass, 0
   fail, 0 errors". *Writer errors* count the places where the
   translation could not be written as program text; there should be none.
4. Select **File ▸ Save As…** to keep the program: the server keeps an
   upload and its translation for one day.

If the zip holds several products, the translator translates the first in
alphabetical order and the note names the others; zip each one on its own.
A lone `policy.json` or `exposure.json` gives a program that declares its
fields as the facts of a quote, with no rules, queries or view.

Where `python-liquid` is not installed, as on the hosted service at present,
the program has no scenarios, and its note and first comment say "Quote
scenarios skipped" with the reason. Everything else is the same. Write a
quote in the Scenario Editor, preferably one whose price you know from your
tenant, and run the queries on it.

On your own installation, the expected answers of a twin run from the
command line in the root of the repository:

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/socotra/miniature/bicycle.le', R), print_test_result(R), halt."
```

The translator's README, [`migration/socotra/README.md`](../../../migration/socotra/README.md),
says how to translate a product from the command line.

## How Socotra maps to Logical English

The translator reads `policy/policy.json`, each `exposures/<exposure>/exposure.json`,
the perils' JSON, each `<peril>.premium.liquid`, `taxes/`,
`underwriting.guidelines.liquid`, `policy.calculations.liquid` with
`fees.json`, and `tables/<table>.csv`. It reads the Liquid statically: it
follows every branch of a script and writes a rule for each value an output
filter receives, without running the script on numbers.

| Socotra | Logical English | Note |
|---|---|---|
| a policy field | `the channel of *a policy* is *a value*; scenario element.` | a field that no script reads is not declared; the ledger says so |
| an exposure and its fields | a type named after the exposure, and its templates: `the bicycle price of *a bicycle* is *a number*; scenario element.` | a quote states both `bicycle 1 is a bicycle.` and `bicycle 1 is an exposure.` |
| a peril and its characteristics | `*an exposure* is covered for *a peril*`, `the deductible for *a peril* on *an exposure* is *an amount*` | |
| `select` values | texts, or numbers when they read as numbers | see [Differences in meaning](#differences-in-meaning) |
| `assign` | a quantity, `the theft premium for *a bicycle* is *a number*`; one per step when a variable is reassigned in a branch | *a value* when one of its branches gives it a text |
| `if` / `elsif` / `else` / `unless`, `case` / `when` | an `otherwise` cascade: the first branch whose conditions hold | |
| `plus`, `minus`, `times`, `divided_by` | arithmetic | `divided_by` on two whole numbers is `//` |
| `round`, `round: 2` | `round(M)`, `round(M * 100) / 100.0` | half away from zero |
| `set_year_premium`, `set_year_technical_premium`, `set_month_premium`, `add_year_commission`, … | the conclusion `the yearly premium for theft on an exposure is an amount N`, and similar, guarded by `the exposure is covered for theft` | |
| `taxes/<tax>.premium.liquid` | `the sales tax for *a peril* on *an exposure* is *an amount*` | the peril's premium is read as its yearly premium |
| `set_underwriting_decision` | `the underwriting decision for *a policy* is *a decision*`, through provisional decisions, last setting first | |
| `add_underwriting_note` | `the underwriting notes for *a policy* include *a note*`, one rule per note | |
| `add_fee` in `policy.calculations.liquid`, `fees.json` | `the transaction fee for *a policy* is *an amount*` and its description | |
| `gross_premium`, `gross_taxes` | the sum of the perils' yearly premiums, or taxes | the platform computes these; see [Differences in meaning](#differences-in-meaning) |
| `"table" \| lookup: key` | a decision table loaded from your CSV, read through `the <table> lookup of *a key* is *a value*` | a missing key gives 0, as nil does in Liquid arithmetic |
| `data.policy.exposures[0]` | an exposure of the policy | approximated |
| `for` over exposures or perils | a condition about some exposure or peril, or a `sum` for an accumulator | |
| `timestamp_millis_print: "YYYY"` of a date | `the year of *a date* is *a number*` | from `lib/temporal`, copied next to the twin |
| anything else | a residue block with the Liquid unchanged | see [What is not translated](#what-is-not-translated) |
| document templates (`schedule.template.liquid`, …) | not read | they lay out documents and decide nothing; the ledger lists them |

### Rate tables

A table that a script looks up becomes an LE decision table with unique
match ([§17.3](../reference/language.md#sec-17.3)), loaded from the CSV file,
which the translator copies next to the twin. These lines are from the twin
of the product library's Pet product, which is private:

```le
the table pet_base_rates_table is loaded from pet_base_rates_table.csv, with unique match:
    key | value

rule lookup_pet_base_rates_table with provenance "Pet/policy/tables/pet_base_rates_table.csv":
the pet base rates table lookup of a key is a value if
    the pet base rates table entry for the key is the value under table pet_base_rates_table
    otherwise the value is equal to 0.
```

### Loops over exposures and perils

A loop that decides something when one item meets a condition becomes a
condition about some exposure or peril. A loop that adds values becomes an
aggregate ([§5](../reference/language.md#sec-5)). The gross premium, which
the platform computes rather than a script, is written the same way:

```le
rule gross_premium:
the gross premium of a policy is an amount N if
    the policy is a policy
    and N is the sum of each M such that
        an exposure is insured under the policy
        and the exposure is covered for a peril
        and the yearly premium for the peril on the exposure is an amount M.
```

### Generated quotes

The translator builds a base quote from the first value of each `select`,
a typical number for each number field (chosen by its name: an age of 40, a
year of 2015, and so on), and the first key of the table for a field that a
script looks up. It then adds quotes that each change one field: another
`select` value, another table key, or a number at twice a threshold that a
script compares the field with. Only fields that some script reads are
varied, and at most ten quotes are kept. Each output of your scripts for a
quote (premiums, technical premiums, commissions, taxes, fees, the
underwriting decision and notes) becomes an expected answer of that quote's
scenario.

## Differences in meaning

- **A field that a quote does not state.** In Liquid the field is nil, which
  counts as 0 in arithmetic and makes a comparison false. In the twin there
  is no fact, so a rule that reads the field does not apply and the query
  may have no answer. A missing table key is the exception: it gives 0 in
  both. The ledger marks each lookup *approximated*, and lists every
  variable that a script reads but no script assigns; the twin copies such
  a fault of the source as it is.
- **`exposures[0]`.** Liquid reads the policy's first exposure; the twin
  reads any exposure of the policy. The two agree when the policy has one
  exposure of that kind. With several, the twin can also read two different
  exposures for two conditions on the same `exposures[0]`: in the example,
  a policy with a cargo bicycle kept indoors and a road bicycle kept
  outdoors is rejected by the twin and, when the cargo bicycle is first,
  accepted by the Liquid.
- **Loops.** A decision made inside a loop is read as "made when some item
  meets the condition". The twin does not record which item the loop saw
  last.
- **Numbers.** The twin computes as the reference run does: whole numbers
  stay whole, other numbers are binary floating point, and the twin does no
  rounding of its own, so an expected answer can read `0.8500000000000001`
  or `686.0`. `round: 2` gives a decimal (`70.0`). The quote desk shows 2
  decimals.
- **`divided_by`.** On two whole numbers Liquid drops the remainder, and the
  twin writes `//`. Where the translator cannot know that both are whole,
  it writes `/`, and the ledger marks the division *approximated*.
- **Values.** A `select` value or table key that reads as a number is a
  number (`0005` is 5), and a value that starts with a comparison sign is
  written in words (`<50%` is `under 50%`), in the rules, the quotes and the
  copied table alike, because LE reads a table cell that starts with `<` as
  a condition. When you write a quote by hand, write such values as the twin
  does: `the atfault claims past five years of policy 1 is "2"` does not
  match a rule that compares with the number 2.
- **Gross premium and taxes.** On the platform these also reflect
  endorsements and term changes; a single quote has none, so the sums agree
  for a quote and not beyond it.

## What is not translated

The translator reads the Liquid rating, tax, fee and underwriting scripts,
the JSON configuration and the rate tables. It does not read plugins (the
Rating Plugin included), document templates, claims forms or permissions,
and a configuration holds no claims logic to translate. Inside a script,
these become a residue block, with the whole script kept as Liquid:

- a filter that is neither Liquid arithmetic nor one of Socotra's output
  filters (for example `get_30_360_day_count`);
- arithmetic on dates or times;
- a variable assigned inside a loop and read after it;
- a loop over a repeatable group of fields;
- a Liquid tag the translator does not know.

The block says why the script was not translated, what the missing rules
must conclude, and which fields the script reads. This one is from the
private twin of the product library's Homeowners product:

```le
% RESIDUE r1 BEGIN: Homeowners/policy/underwriting.guidelines.liquid
% TODO: translate the fragment below by hand, or with the Contract Assistant (residue mode); it was not translated automatically
%   source: Homeowners/policy/underwriting.guidelines.liquid
% Not translated: the variable dwelling_c is assigned inside a loop and read after it (Liquid keeps the last item's value).
% Conclude: the underwriting decision for *a policy* is *a decision*; the underwriting notes for *a policy* include *a note*.
```

The expected answers that depend on the block are kept as *pending* in their
scenarios. Translate the block by hand, or with the [Contract
Assistant](../guide/assistants.md#the-contract-assistant) in residue mode,
and put the pending answers back.

## How the translation was checked

Socotra's product library has no rating tests, and the test harness of
`socotra/public` prices a peril on a live tenant without expected results,
so the expected answers come from a *reference run*: the translator's
`oracle.py` runs your product's own Liquid with `python-liquid`, with
Socotra's filters (`set_year_premium`, `lookup`, `set_underwriting_decision`
and the others) imitated, on the generated quotes. Socotra's platform was not
run, and the reference run was not compared with it.

The unit is the *expected value*: one output of one query on one quote.

| Products | Engine | Date | Expected values reproduced |
|---|---|---|---|
| The miniature (Bicycle), 7 quotes | python-liquid 2.3.7 | 8 December 2026 | 28 of 28 |
| Socotra's product library, 17 products (commit `df4a7f8`), 140 quotes | python-liquid 2.3.1 | ledgers of 26 October 2026 | 992 of 992 that can run; 100 more pending |

In the product library, 14 of the 17 products reproduce every quote. The 100
pending values depend on four residue blocks in three products:

| Product | Script | Why it is residue | Pending values |
|---|---|---|---|
| Homeowners | `underwriting.guidelines.liquid` | a variable assigned inside the loop over the exposures and read after it | 20 |
| Product Liability | `Explosion_Mobile.premium.liquid` | a loop over a repeatable field group, and a looked-up text split into an array | 50 (with the taxes, gross premium and fees built on it) |
| Travel Multi Trip | `benefit.premium.liquid`, `medical.premium.liquid` | coverage timestamps, and the filter `get_30_360_day_count`, which the reference run cannot execute either | 30 |

The ledgers count 1,265 elements encoded, 76 approximated and 4 residue
across the 17 twins, which have 519 rules and load without errors.

## The published twins

`examples/migration/socotra/miniature/` holds the Bicycle product: its
configuration in `sources/Bicycle/`, the twin `bicycle.le`, its ledger
(`bicycle.ledger.md`, `.ledger.json`) and the reference run (`quotes.json`),
under the Apache-2.0 licence, with a disclaimer in its README.

The twins of the 17 products of `socotra/product-library` are not
published: that repository states no licence, and each twin carries a copy
of its product's files. `socotra/public`, which is MIT-licensed (Copyright
(c) 2022 Socotra), has the same Pet rating files in
`product_examples/pet`.

## See also

- [Other systems: importing and exporting](index.md) and [the gallery](gallery.md)
- In the language reference: [functions](../reference/language.md#sec-2.4),
  [`otherwise` cascades](../reference/language.md#sec-17.2),
  [decision tables](../reference/language.md#sec-17.3),
  [aggregates](../reference/language.md#sec-5),
  [rule labels and provenance](../reference/language.md#sec-15.5),
  [views](../reference/language.md#sec-17.10)
- [The editor](../guide/editor.md), for the Scenario Editor and explanations
- Socotra: [documentation](https://docs.socotra.com),
  [Premium Calculations (Legacy)](https://ccdocs.socotra.com/financials/premium-legacy.html),
  [socotra/product-library](https://github.com/socotra/product-library),
  [socotra/public](https://github.com/socotra/public)
- [Liquid](https://shopify.github.io/liquid/) and [python-liquid](https://jg-rp.github.io/liquid/)

Socotra is a trademark of Socotra, Inc. Socotra did not take part in this
work.

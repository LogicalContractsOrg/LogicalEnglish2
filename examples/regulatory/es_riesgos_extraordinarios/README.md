# Insurer or Consorcio? Spain's insurance of extraordinary risks, in Español Lógico

*Kind: example · Audience: insurance brokers and claims handlers, companies that build software agents for them · Status: written 6 December 2026*

**Resumen.** Este programa escribe en Español Lógico — la versión española
del Logical English — el seguro de riesgos extraordinarios: qué es un
acontecimiento extraordinario, qué bienes y qué pólizas quedan amparados, el
plazo de carencia de siete días y los daños excluidos (Reglamento aprobado
por el Real Decreto 300/2004, artículos 1 a 9). Cada regla cita el artículo,
el apartado y la letra de donde viene. Es una demostración, que se entrega
"tal cual": no es asesoramiento jurídico, y ningún jurista la ha revisado.

## What this is

In Spain, the damage of an extraordinary event (a flood, a very strong wind,
an earthquake, terrorism) is not paid by the insurer of the policy. A public
body pays: the *Consorcio de Compensación de Seguros*. The rules are in a
regulation, Real Decreto 300/2004.

This folder holds articles 1 to 9 of that regulation as a **twin**: the same
sentences, written as rules that a computer runs, in **Español Lógico**, the
Spanish version of Logical English. The program is
[quien_paga.le](quien_paga.le). The text of the nine articles is beside it,
in
[real_decreto_300_2004_articulos_1_a_9.txt](real_decreto_300_2004_articulos_1_a_9.txt).

The use that the program has in mind: after a storm, a broker, or a software
agent that works for a broker, receives the notice of a claim. Before the
claim is filed, the agent asks the program where the claim goes. The program
answers. Each answer names the article that it rests on.

A few words used below:

- A **rule** is one sentence of the regulation. Its label names the article,
  and quotes its words. The system checks each quotation against the text
  file when it loads the program.
- A **scenario** (*escenario*) is a named set of facts that describes one
  claim: the cause, the date, the thing damaged and its policy.
- A **query** (*consulta*) is a question put to the program.
- A **view** (*vista*) is a screen that shows the same program to the person
  who uses the rules.

## What the program answers

| Query | The question |
|---|---|
| `quien_paga` | What is the answer for the claim: the Consorcio, the insurer, or no payment by the Consorcio? |
| `exclusiones` | Why does the Consorcio not pay? |
| `consorcio` | Which claim does the Consorcio pay, under which policy? |
| `vehiculos` | For which vehicle does the Consorcio guarantee the value? |

The scenarios (the flood is the one of 29 October 2024; the people and the
policies are invented):

| Scenario | The case | The answer |
|---|---|---|
| `garaje_anegado` | a ravine overflows into a garage insured since 2023 | claim from the Consorcio |
| `coche_a_terceros` | the flood carries away a van with third-party cover only | the Consorcio, which guarantees the value of the van (article 5.4.b) |
| `poliza_reciente` | a shop insured four days before the flood | the Consorcio does not pay: waiting period |
| `poliza_que_reemplaza` | the same policy, which replaced another policy without a gap | claim from the Consorcio |
| `gotera` | rain comes in through the roof | not an extraordinary flood: the insurer, under the ordinary policy |
| `vendaval` | gusts of 112 km an hour | below the limit of 120: the insurer |
| `vendaval_extraordinario` | gusts of 131 km an hour | claim from the Consorcio |
| `cosecha` | a crop with combined agricultural insurance | the Consorcio does not pay: that policy carries no surcharge |

The view `mesa de siniestros` shows a claim as a screen. You can change a
fact (the speed of the gusts, a date) and evaluate again.

## What is not in the program

- Insurance of persons, loss of profits (article 3), underinsurance
  (article 5, section 3) and complementary expenses (article 7).
- The deductible (article 9). A ministerial order sets it.
- Exclusions a), d), e), f), h), i) and l) of article 6.
- The ordinary policy. When an event is not extraordinary, the program says
  that the claim goes to the insurer. Whether the insurer pays depends on
  the policy, which the program does not read.

## Run the tests

```
./myswipl.sh -g "use_module(le_kbs), runTestsFor('examples/regulatory/es_riesgos_extraordinarios/quien_paga.le', R), print_test_result(R), halt."
```

Fourteen expected answers, all pass.

## Source

Real Decreto 300/2004, de 20 de febrero, consolidated text of the Boletín
Oficial del Estado: <https://www.boe.es/buscar/act.php?id=BOE-A-2004-3373>.

# The duties of a Portuguese insurance broker before a contract, in Português Lógico

*Kind: example · Audience: insurance brokers, companies that build software agents for brokers, compliance officers · Status: written 6 December 2026*

**Resumo.** Este programa escreve em Português Lógico — a versão portuguesa
do Logical English — os deveres do mediador de seguros antes de celebrar um
contrato: o que tem de dizer ao cliente, as exigências e necessidades, o
documento de informação sobre o produto, o suporte da informação, e a
concordância do tomador antes de qualquer ato (Lei n.º 7/2019, anexo I,
artigos 30.º a 33.º). Cada regra cita o artigo, o número e a alínea de onde
vem. É uma demonstração, fornecida "tal como está": não é aconselhamento
jurídico, e nenhum jurista a reviu.

## What this is

Lei 7/2019 is the Portuguese law of insurance distribution. It puts the
European Insurance Distribution Directive into Portuguese law. Articles 30
to 33 of its annex say what an insurance broker (*mediador de seguros*) must
do for a client before a contract is concluded.

This folder holds those four articles as a **twin**: the same duties,
written as rules that a computer runs, in **Português Lógico**, the
Portuguese version of Logical English. The program is
[deveres_do_mediador.le](deveres_do_mediador.le). The text of the four
articles is beside it, in
[lei_7_2019_artigos_30_a_33.txt](lei_7_2019_artigos_30_a_33.txt).

The use that the program has in mind: a broker, or a software agent that
works for a broker, prepares a proposal. Before the proposal goes to the
client, the agent asks the program one question: is this proposal ready?
The program answers. Each answer names the article, the number and the
paragraph that it rests on.

A few words used below:

- A **rule** is one duty of the law. Its label names the article, and
  quotes the words of the article. The system checks each quotation against
  the text file when it loads the program.
- A **scenario** (*cenário*) is a named set of facts that describes one
  case: one proposal, and what the broker told the client.
- A **query** (*consulta*) is a question put to the program.
- A **view** (*vista*) is a screen that shows the same program to the
  person who uses the rules.

## What the program answers

| Query | The question |
|---|---|
| `pronta` | Which proposal is ready for the contract to be concluded? |
| `faltas` | What does a proposal lack? |
| `por_cobrir` | Which risk that the client asked for does the product not cover? |
| `atos` | Which act on an existing policy can the broker do? |
| `vedados` | Which act can the broker not do? |

The scenarios:

| Scenario | The case | The answer |
|---|---|---|
| `proposta_completa` | all information given, sent by email, which the client chose | ready |
| `proposta_apressada` | a proposal prepared in a hurry by a software agent | four things are missing |
| `grandes_riscos` | an insurance of large risks | ready: the law exempts large risks |
| `atos_no_contrato` | an increase of capital that the policyholder agreed to, and a cancellation that the policyholder did not agree to | the first can be done, the second cannot |

The view `balcão de mediação` shows a case as a screen: the facts on the
left, the result in the centre, the list of what is missing on the right.

## What is not in the program

- Paragraphs c), d), i) and k) of article 31, number 1. They apply only when
  the broker holds a share of an insurer, when the client pays a fee, or
  when the contract has other payments.
- Article 31, numbers 3, 5 and 8, article 32, number 3 (information on a
  website) and number 6 (distance selling), and article 30, number 2
  (investment products).
- The text is the publication of 16 January 2019. The amendments made to
  the law after that date are not checked.
- Whether a product "covers" a risk is a fact that the scenario states. The
  program does not read the policy wording.

## Run the tests

```
./myswipl.sh -g "use_module(le_kbs), runTestsFor('examples/regulatory/pt_distribuicao_seguros/deveres_do_mediador.le', R), print_test_result(R), halt."
```

Nine expected answers, all pass.

## Source

Lei n.º 7/2019, de 16 de janeiro, Diário da República, 1.ª série, n.º 11:
<https://diariodarepublica.pt/dr/detalhe/lei/7-2019-117821873>.

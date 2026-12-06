# The AI Act and the AI agents of an insurance broker, in Français Logique

*Kind: example · Audience: companies that supply or use AI agents in insurance, compliance officers · Status: written 6 December 2026*

**Résumé.** Ce programme écrit en Français Logique — la version française
du Logical English — les articles du règlement européen sur l'intelligence
artificielle qui comptent pour les agents d'IA d'un courtier en assurance :
quel agent est un système à haut risque, quelles obligations pèsent sur son
fournisseur et sur l'entreprise qui l'utilise, et à partir de quelle date
(règlement (UE) 2024/1689, avec les dates du règlement (UE) 2026/1744).
Chaque règle cite l'article, le paragraphe et le point d'où elle vient.
C'est une démonstration, donnée « telle quelle » : ce n'est pas un conseil
juridique, et aucun juriste ne l'a relue.

## What this is

The European regulation on artificial intelligence (the AI Act, Regulation
(EU) 2024/1689) puts duties on the company that supplies an AI system (the
**provider**, *fournisseur*) and on the company that uses it (the
**deployer**, *déployeur*). The duties depend on what the system does. A
system that assesses risk and sets a price for natural persons in life or
health insurance is a **high-risk** system (Annex III, point 5 c).

In July 2026 a second regulation, (EU) 2026/1744, changed some dates. The
rules for the high-risk systems of Annex III now apply from 2 December 2027.

This folder holds the articles that matter for insurance agents as a
**twin**: the same provisions, written as rules that a computer runs, in
**Français Logique**, the French version of Logical English. The program is
[agents_de_courtage.le](agents_de_courtage.le). The text of the provisions
is beside it, in
[reglement_ue_2024_1689_extraits.txt](reglement_ue_2024_1689_extraits.txt).

The use that the program has in mind: a company supplies software agents to
brokers. Before it puts an agent on a new market, it asks the program what
the regulation requires for that agent. The program answers. Each answer
names the article that it rests on.

## What the program answers

| Query | The question |
|---|---|
| `classement` | What is the class of each system: high risk, in Annex III without high risk, or outside Annex III? |
| `obligations` | Who must do what for which system, and from which date? |
| `maintenant` | Which duties apply on the current date of the scenario? |
| `plus_tard` | Which duties start later? |
| `explications` | Which deployer must explain its decisions (article 86)? |

The scenarios (the companies are invented; the current date is 6 December
2026):

| Scenario | The system | The answer |
|---|---|---|
| `agent_de_devis` | asks insurers for motor and home quotes, and writes to clients | outside Annex III; AI literacy, telling people that they talk to an AI, marking of generated content |
| `poste_de_souscription` | assesses risk and proposes a price in health insurance | high risk; the deployer's duties start on 2 December 2027 |
| `tri_des_demandes` | sorts life insurance applications, a preparatory task | Annex III without high risk; the provider documents the assessment and registers the system |
| `tri_avec_profilage` | the same, but it profiles persons | high risk |

The view `tableau de conformité` shows a system as a screen: its class, the
duties that apply today, and all duties with their dates.

## Where the reading had to choose

- **Article 86 has no date in the program.** The right to an explanation is
  in Chapter IX, which applies from 2 August 2026. But it is about high-risk
  systems, whose classification rules apply from 2 December 2027. The
  program says who must explain, and gives no date. Ask a lawyer.
- **The registration of a system that uses the derogation** (article 49,
  paragraph 2) has the date of the high-risk rules, 2 December 2027. Article
  49 is in section 5 of Chapter III, and the amended article 113 moves only
  sections 1, 2 and 3. But the duty comes from article 6, paragraph 4, which
  is in section 1, and nobody can use the derogation before article 6
  applies. The program follows article 6. Ask a lawyer.
- **The marking of generated content** (article 50, paragraph 2) applies
  from 2 August 2026. For a system that was on the market before that date,
  the program gives 2 December 2026 (article 111, paragraph 4).
- **"Assesses risk and sets a price"** is a fact that the scenario states.
  An agent that only collects the prices of insurers is described without
  that fact. Whether a real agent does more than collect is a question for
  the people who know the agent.

## What is not in the program

- The prohibited practices (article 5).
- The detailed requirements of a high-risk system (articles 8 to 15). The
  program has one line for them (article 16, point a).
- Points b) and c) of the derogation of article 6, paragraph 3.
- The other areas of Annex III, general-purpose AI models, and penalties.
- National law. France had not finished naming its supervising authorities
  when this was written.

## Run the tests

```
./myswipl.sh -g "use_module(le_kbs), runTestsFor('examples/regulatory/fr_reglement_ia/agents_de_courtage.le', R), print_test_result(R), halt."
```

Sixteen expected answers, all pass.

## Sources

- Regulation (EU) 2024/1689, Official Journal of 12 July 2024:
  <https://eur-lex.europa.eu/eli/reg/2024/1689/oj?locale=fr>.
- Regulation (EU) 2026/1744, Official Journal of 24 July 2026:
  <https://eur-lex.europa.eu/legal-content/FR/TXT/HTML/?uri=OJ:L_202601744>.

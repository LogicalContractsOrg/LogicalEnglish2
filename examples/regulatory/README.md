# Regulatory decisions: provenance, tables, sections, views

Programs that apply written rules to recorded cases, as an office decides
them: every fact cites the document that states it, someone decides the
contested question, and the answer can be shown on a screen made for the
person who uses it (a *view*). Each small program shows one construct of the
language reference, §17; two large models apply them all to real regulation.

## Start here

- [eu261_integration.le](eu261_integration.le?scenario=new_claim&query=claim) — everything together: compensation for a cancelled flight under EU Regulation 261/2004, decided by precedent.
- [sections_benefit.le, the rent decision](sections_benefit.le?view=rent%20decision&scenario=not_eligible) — a decision in three sections (does the rule apply, the question, the remedy), shown as a view with a draft letter.
- [customs/](customs/) — customs classification of goods under the US tariff, on published rulings.
- [medicare/](medicare/) — Medicare coverage of medical equipment, on claims and appeal decisions.
- [dfe_funding/](dfe_funding/) — the funding rules of England's Department for Education for students aged 16 to 19, all of them, written from the rule documents of its Oracle Intelligent Advisor rulebase as the Department publishes them, and checked against a second, independent reading.
- [medicaid_community_engagement/](medicaid_community_engagement/medicaid_community_engagement.le?scenario=renewal_short&query=decision) — the US Medicaid work requirement of 1 January 2027 (42 CFR 435.551–560), each rule citing its paragraph, with a caseworker's screen.
- [uk_civil_legal_aid_means/](uk_civil_legal_aid_means/civil_legal_aid_means.le?scenario=pensioner_disregard&query=result) — the civil legal aid means test of England and Wales as in force in October 2026, from the regulations, the Lord Chancellor's guidance and the threshold card.
- [uk_corporation_tax_small_profits/](uk_corporation_tax_small_profits/corporation_tax_small_profits.le?scenario=harbour_bakery&query=tax) — the small profits rate and marginal relief of UK corporation tax (Corporation Tax Act 2010, Part 3A) and the associated companies that reduce it, checked against HMRC's worked examples and its online calculator.
- [uk_statutory_residence/](uk_statutory_residence/statutory_residence_test.le?scenario=amara_visits_the_uk&query=residence) — the UK statutory residence test (Finance Act 2013, Schedule 45, Parts 1 and 2): is a person resident for tax, from days, homes, work and ties. Tested on HMRC's own examples, and compared with [the British Nationality Act](bna.le?scenario=birth_in_uk&query=british_citizen).
- [pt_prestacao_social_unica/](pt_prestacao_social_unica/prestacao_social_unica.le?scenario=casal_com_filhos&query=montante) — Portugal's single social benefit (Decreto-Lei 166/2026), its means test and amounts, in Português Lógico.
- [pt_distribuicao_seguros/](pt_distribuicao_seguros/deveres_do_mediador.le?scenario=proposta_apressada&query=faltas) — the duties of a Portuguese insurance broker before a contract (Lei 7/2019, articles 30 to 33), in Português Lógico: is a proposal ready, what is missing, and the article that says so.
- [es_riesgos_extraordinarios/](es_riesgos_extraordinarios/quien_paga.le?scenario=poliza_reciente&query=exclusiones) — who pays a claim after a flood or a storm in Spain, the insurer or the Consorcio de Compensación de Seguros (Real Decreto 300/2004, articles 1 to 9), in Español Lógico.
- [fr_reglement_ia/](fr_reglement_ia/agents_de_courtage.le?scenario=poste_de_souscription&query=obligations) — the European regulation on artificial intelligence applied to the AI agents of an insurance broker (Regulation (EU) 2024/1689, with the dates of July 2026), in Français Logique.
- [fema/](fema/) — an experiment: the US flood insurance policy for dwellings, drafted by the LE Contract Assistant from its web address, three schedules and seventeen claims, with the one rule we wrote by hand.

## Try this

1. Open [eu261_integration.le](eu261_integration.le?scenario=new_claim&query=claim) and press **Query**. The answer is *anna is entitled to compensation of 250 for flight AZ123*.
2. Click the answer. The explanation shows why the technical problem is not an extraordinary circumstance: it is like the problem in the Wallentin-Hermann judgment, a precedent the program cites.
3. Choose the scenario **bird_strike** and run **claim** again. There is no answer: a bird strike is beyond the carrier's control, so it owes nothing.
4. Choose **outside_the_eu** and run the query **stage**. The answer, *the query fails at applicability*, says the regulation does not apply at all.
5. Back on **new_claim**, run the query **flip**. Each answer is a smallest change to the facts that would take the compensation away.
6. Open [the claim desk](eu261_integration.le?view=claim%20desk&scenario=new_claim): the same decision as a claims handler's screen, with who states each fact.

## The other programs

- [judged_damage.le](judged_damage.le) — facts with their sources, and questions someone must decide (§17.1).
- [otherwise_table.le](otherwise_table.le), [loaded_table.le](loaded_table.le), [scenario_table.le](scenario_table.le) — `otherwise` and decision tables (§17.2, §17.3).
- [scoped_notice.le](scoped_notice.le) — a proof that may use only one party's evidence (§17.5).
- [semantic_match.le](semantic_match.le), [semantic_llm.le](semantic_llm.le) — services and semantic matching (§17.6).
- [flip_housing.le](flip_housing.le?scenario=bob&query=flip_bob) — flip queries: what would change the answer (§17.7).
- [case_search.le](case_search.le?scenario=ana&query=both%20eligible%20and%20excluded) — case searches: every case in which a goal holds, which scenarios cover each one, and a case that breaks a property (§17.11).
- [precedent.le](precedent.le), [precedent_pattern.le](precedent_pattern.le) — factors and precedent (§17.8).
- [dmn_export/](dmn_export/README.md) — a program written in Logical English and exported to DMN 1.6, its scenarios as DMN test cases.

## More

- The manual: [the language reference, §17](/docs/user/reference/language), [LE Views](/docs/user/tutorials/views) and [the executive view](/docs/user/guide/executive-view).
- The regulation: [EU Regulation 261/2004](https://eur-lex.europa.eu/eli/reg/2004/261/oj) and the [Wallentin-Hermann judgment (C-549/07)](https://curia.europa.eu/juris/liste.jsf?num=C-549/07).
- The two large models are examples provided "as is", without warranty, and are not advice: each folder's README says so in full.

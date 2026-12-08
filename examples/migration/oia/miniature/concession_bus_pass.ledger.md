# Migration ledger: Concession Bus Pass

Source: Oracle Intelligent Advisor (Oracle Policy Automation) — sources/Rules/Concession Bus Pass Rules.docx, sources/projectDataModel.xml, sources/Concession Bus Pass Tests.xlsx
Translator: LE2 migration/oia (oia_reader.pl, oia_ir.pl)
Source licence: written by Logical Contracts as an illustration in the file format of Oracle Intelligent Advisor, not taken from Oracle; Apache-2.0 (README.md)

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 8 |
| approximated | 0 |
| residue | 0 |
| **total** | 8 |

Fidelity: **10 of 10** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| the applicant is eligible for a concession bus pass | attribute | encoded | boolean attribute -> template | template "the applicant is eligible for a concession bus pass" |  |
| the annual pass fee | attribute | encoded | currency attribute -> value template | template "the annual pass fee is *a fee*" |  |
| the applicant lives in the city | attribute | encoded | boolean attribute -> template | template "the applicant lives in the city" |  |
| the applicant's age | attribute | encoded | number attribute -> value template | template "the applicant's age is *a number*" |  |
| the applicant is registered disabled | attribute | encoded | boolean attribute -> template | template "the applicant is registered disabled" |  |
| Concession Bus Pass Rules.docx rule 1: applicant is eligible for a concession bus pass | rule | encoded | conclusion if conditions -> rule | concession_bus_pass_rules_r1 |  |
| Concession Bus Pass Rules.docx rule 2: annual pass fee | rule | encoded | rule table -> otherwise cascade | concession_bus_pass_rules_r2 |  |
| Concession Bus Pass Tests.xlsx | test file | encoded | Excel test cases -> scenarios with expectations | scenarios | 5 case(s) |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| concession_bus_pass_tests_aged_70_in_city | q_annual_pass_fee | pass |  |
| concession_bus_pass_tests_aged_70_in_city | q_applicant_eligible_for_concession_bus_pass | pass |  |
| concession_bus_pass_tests_disabled_in_city | q_annual_pass_fee | pass |  |
| concession_bus_pass_tests_disabled_in_city | q_applicant_eligible_for_concession_bus_pass | pass |  |
| concession_bus_pass_tests_aged_70_outside_city | q_annual_pass_fee | pass |  |
| concession_bus_pass_tests_aged_70_outside_city | q_applicant_eligible_for_concession_bus_pass | pass |  |
| concession_bus_pass_tests_aged_30_in_city | q_annual_pass_fee | pass |  |
| concession_bus_pass_tests_aged_30_in_city | q_applicant_eligible_for_concession_bus_pass | pass |  |
| concession_bus_pass_tests_disabled_outside_city | q_annual_pass_fee | pass |  |
| concession_bus_pass_tests_disabled_outside_city | q_applicant_eligible_for_concession_bus_pass | pass |  |


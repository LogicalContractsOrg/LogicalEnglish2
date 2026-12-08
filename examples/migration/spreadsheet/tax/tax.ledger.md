# Migration ledger: tax

Source: Spreadsheet (Excel) — tax.xlsx
Translator: LE2 migration/spreadsheet
Date: 2026-12-08
Source licence: as the workbook's publisher states

## Summary

| Verdict | Source elements |
|---|---|
| encoded | 5 |
| approximated | 2 |
| residue | 0 |
| **total** | 7 |

Fidelity: **24 of 24** source test expectation(s) reproduced (100%).

A source element is **encoded** when a documented mapping rule translated it with its meaning unchanged, **approximated** when the mapping changes its meaning in a documented way (see the note), and **residue** when it was not translated: it is marked in the program (`% RESIDUE <id> BEGIN ... END`) for the LE Contract Assistant or a person.

## Source elements

| Source element | Kind | Verdict | Mapping | In the program | Note |
|---|---|---|---|---|---|
| Calc!B1 | input | encoded | a cell the user fills in | the income is *a number* | unlocked on a protected sheet |
| Calc!B4 | input | encoded | a cell the user fills in | the answer to is taxpayer resident is *a text* | unlocked on a protected sheet |
| Brackets A2 to B4 | table | encoded | 3 rows, with first match | rate |  |
| Calc!B2 | formula | encoded | =VLOOKUP(B1,Brackets!A2:B4,2,TRUE) | the rate is *a number* |  |
| Calc!B3 | formula | encoded | =IF(B1<12000,0,ROUND(B1*B2,2)) | the tax is *a number* |  |
| Calc!B5 | formula | approximated | =IF(B4="y",B3,"not resident") | the tax due is *a value* | text compared as LE compares it: exactly (Excel ignores the case of letters) |
| Calc!B6 | formula | approximated | =IF(OR(B1>100000,B4="n"),250,0)+0 | the surcharge is *a number* | the text IF(OR(B1>100000,B4="n"),"$250.00",0)+0 in the file is read as the number it stands for (Excel reads it so in arithmetic) |

## Source tests

| Source test | Query | Result | Detail |
|---|---|---|---|
| case_1 | q_tax_due | pass |  |
| case_1 | q_surcharge | pass |  |
| case_2 | q_tax_due | pass |  |
| case_2 | q_surcharge | pass |  |
| case_3 | q_tax_due | pass |  |
| case_3 | q_surcharge | pass |  |
| case_4 | q_tax_due | pass |  |
| case_4 | q_surcharge | pass |  |
| case_5 | q_tax_due | pass |  |
| case_5 | q_surcharge | pass |  |
| case_6 | q_tax_due | pass |  |
| case_6 | q_surcharge | pass |  |
| case_7 | q_tax_due | pass |  |
| case_7 | q_surcharge | pass |  |
| case_8 | q_tax_due | pass |  |
| case_8 | q_surcharge | pass |  |
| case_9 | q_tax_due | pass |  |
| case_9 | q_surcharge | pass |  |
| case_10 | q_tax_due | pass |  |
| case_10 | q_surcharge | pass |  |
| case_11 | q_tax_due | pass |  |
| case_11 | q_surcharge | pass |  |
| case_12 | q_tax_due | pass |  |
| case_12 | q_surcharge | pass |  |


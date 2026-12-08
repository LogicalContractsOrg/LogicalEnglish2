# RegelRecht twins (Dutch rules as code)

Twins of law files of RegelRecht (`NederlandseDigitaleDienst/regelrecht`, EUPL-1.2): the
Dutch government's project that keeps each article's text beside the logic that runs it.
Each twin is an unofficial translation, provided "as is"; RegelRecht's files are the reference.

- [burgerlijk_wetboek_boek_5/erfgrens_2024-01-01.le](burgerlijk_wetboek_boek_5/erfgrens_2024-01-01.le):
  article 5:42 of the Dutch Civil Code (the distance between trees or hedges and the
  neighbour's boundary), with the Amsterdam ordinance that sets a smaller distance. Its 21
  scenarios are the ones of RegelRecht's own `erfgrensbeplanting.feature`.
  Beside it, the same program written back as a RegelRecht law file:
  `erfgrens_exported.yaml` and `.feature` by the exporter, `erfgrens_from_le.yaml` by hand.
  Both pass the 21 scenarios on RegelRecht's engine.

Written by the translator (`migration/regelrecht/rr_twin.pl`), each with its ledger and,
under `sources/`, the law file, its scenarios and what the translator lowered them to. A
twin of a law that reads another law (the personal records of `wet_brp`, say) holds the
rules of both. Every expectation that these twins state passes (188 in all), and written back
as RegelRecht law files they give the same values on RegelRecht's engine:

| Twin | What it decides | Expectations |
|---|---|---|
| `besluit_kerninstallaties` | the administrative requirements of the Nuclear Installations Decree | 29 |
| `zvw_werkgeversbijdrage` | the employer's contribution under the Health Insurance Act, 2024 | 20 |
| `wet_op_de_accijns_accijnsplicht_alcohol` | excise duty on alcohol | 19 |
| `wet_adviescollege_ict_toetsing` | whether an ICT project must be reviewed by the Adviescollege | 16 |
| `verordening_precariobelasting` | Rotterdam's tax on the use of public ground | 16 |
| `pensioenwet` | a pension payment | 14 |
| `afstemmingsverordening_participatiewet_diemen` | Diemen's reduction of social assistance | 12 |
| `wet_inkomstenbelasting_toetsingsinkomen` | the income test of the Income Tax Act | 11 |
| `warenwet_haccp` | whether a food business needs a HACCP system | 11 |
| `archiefwet_overbrenging` | when archives must be transferred | 6 |
| `werkloosheidswet` | unemployment benefit | 5 |
| `omgevingswet_energiebesparing_informatieplicht` | the duty to report energy savings | 5 |
| `alcoholwet_vergunning` | the licence under the Alcohol Act | 4 |
| `archiefwet_openbaarheid` | when archives become public | 4 |
| `omgevingswet_werkgebonden_personenmobiliteit` | the duty to report work-related mobility | 4 |
| `algemene_ouderdomswet_leeftijdsbepaling` | the state pension age | 3 |
| `wet_bibob` | the Bibob integrity advice | 3 |
| `wet_brp_laa` | doubts about a registered address | 3 |
| `handelsregisterwet_jaarrekening` | the duty to file annual accounts | 2 |
| `zorgverzekeringswet_bijdrage` | the income-related contribution, 2026 | 1 |
| `algemene_ouderdomswet_gegevens` | the state pension age by year (its 3 expectations pending: the year of a date is not translated yet) | 0 |

The files of the laws a twin cites are under its `sources/cited/`.

The law files and their scenarios are © Staat der Nederlanden (Ministerie van Binnenlandse
Zaken en Koninkrijksrelaties), under the EUPL-1.2 ([LICENSE](LICENSE)); the twins, as
translations of them, are under the same licence.

The translator and its state are described in LE2 `migration/regelrecht/README.md`.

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

Written by the translator (`migration/regelrecht/rr_twin.pl`), one twin per law, each with
its ledger. RegelRecht's repository has two test corpora, which its engine never loads
together, and the twins keep them apart:

- **the demo corpus** (`corpus/demo/regulation`): demo encodings that RegelRecht's tests
  use, several with data bindings invented for the demo. They are not RegelRecht's law
  corpus. 70 twins, in [demo/](demo/).
- **the central test corpus** (`corpus/regulation`): 5 twins, in this folder. The table
  below says, for each of its 29 law files, whether it has a twin and why not.

Each twin's header names its corpus, the commit, the law file's path and its sha256. Under
`sources/<law>/` are the law file and its scenarios, and under `sources/rr/` what the
translator lowered them to (one file per version). A law reads other laws, and is versioned,
only within its own corpus: a law that reads another law (the personal records of `wet_brp`,
say) includes that law's twin (`includes these resources:`), and a lock file beside it
(`<twin>.includes.lock`) holds the sha256 of the text of each twin it includes, as it was
when it was built. A law that only other laws read has a twin without scenarios. The twins
that state expectations pass all of them: 327, in 40 twins (9 December 2026). An
expectation that reads residue, in the twin or in a twin it includes, is a pending comment
that names the residue; each ledger ends with a count of what became of every expectation
of the law's feature files. `temporal.le` and `text.le` in `demo/` are LE2's `lib/`
libraries, copied once for the twins that use them.

The central test corpus at commit 9a4d7c79:

| law file | valid from | twin |
|---|---|---|
| `corpus/regulation/nl/amvb/besluit_administratieve_bepalingen_inzake_het_wegverkeer_babw/2026-01-01.yaml` | 2026-01-01 | not twinned: no scenarios folder, and no twinned law reads it |
| `corpus/regulation/nl/gemeentelijke_verordening/amsterdam/apv_erfgrens/2024-01-01.yaml` | 2024-01-01 | not twinned: no scenarios folder, and no twinned law reads it |
| `corpus/regulation/nl/gemeentelijke_verordening/diemen/afstemmingsverordening_participatiewet/2015-01-01.yaml` | 2015-01-01 | twinned (`afstemmingsverordening_participatiewet_diemen_2015-01-01.le`) |
| `corpus/regulation/nl/ministeriele_regeling/regeling_gehandicaptenparkeerkaart/2013-01-01.yaml` | 2013-01-01 | refused: a law it reads is refused (corpus/regulation/nl/ministeriele_regeling/regeling_gehandicaptenparkeerkaart/2013-01-01.yaml): a law it reads reads it in turn (corpus/regulation/nl/ministeriele_regeling/r |
| `corpus/regulation/nl/ministeriele_regeling/regeling_standaardpremie/2024-01-01.yaml` | 2024-01-01 | twinned (`regeling_standaardpremie_2024-01-01.le`) |
| `corpus/regulation/nl/ministeriele_regeling/regeling_standaardpremie/2025-01-01.yaml` | 2025-01-01 | not twinned: no scenarios folder, and no twinned law reads it |
| `corpus/regulation/nl/ministeriele_regeling/regeling_vaststelling_schoolvakanties_20252030/2025-08-01.yaml` | 2025-08-01 | refused: a law it reads is refused (corpus/regulation/nl/ministeriele_regeling/regeling_vaststelling_schoolvakanties_20252030/2025-08-01.yaml): a law it reads reads it in turn (corpus/regulation/nl/ministeriel |
| `corpus/regulation/nl/ministeriele_regeling/subsidieregeling_bekostiging_plafond_energietarieven_kleinverbruikers_2023/2022-12-15.yaml` | 2022-12-15 | not twinned: no scenarios folder, and no twinned law reads it |
| `corpus/regulation/nl/wet/algemene_wet_bestuursrecht/2026-01-01.yaml` | 2026-01-01 | refused: a law it reads is refused (corpus/regulation/nl/wet/algemene_wet_bestuursrecht/2026-01-01.yaml): a law it reads reads it in turn (corpus/regulation/nl/wet/algemene_wet_bestuursrecht/2026-01-01.yaml) |
| `corpus/regulation/nl/wet/algemene_wet_inkomensafhankelijke_regelingen/2025-01-01.yaml` | 2025-01-01 | refused: a law it reads is refused (corpus/regulation/nl/wet/algemene_wet_inzake_rijksbelastingen/2025-01-01.yaml): a law it reads is refused (corpus/regulation/nl/wet/wet_inkomstenbelasting_2001/2025-01-01.ya |
| `corpus/regulation/nl/wet/algemene_wet_inzake_rijksbelastingen/2024-01-01.yaml` | 2024-01-01 | not twinned: no scenarios folder, and no twinned law reads it |
| `corpus/regulation/nl/wet/algemene_wet_inzake_rijksbelastingen/2025-01-01.yaml` | 2025-01-01 | refused: a law it reads is refused (corpus/regulation/nl/wet/wet_inkomstenbelasting_2001/2025-01-01.yaml): a law it reads reads it in turn (corpus/regulation/nl/wet/wet_inkomstenbelasting_2001/2025-01-01.yaml) |
| `corpus/regulation/nl/wet/burgerlijk_wetboek_boek_5/2024-01-01.yaml` | 2024-01-01 | refused: no scenario the lowering takes |
| `corpus/regulation/nl/wet/kieswet/2025-01-01.yaml` | 2025-01-01 | not twinned: no scenarios folder, and no twinned law reads it |
| `corpus/regulation/nl/wet/leerplichtwet_1969/2026-08-01.yaml` | 2026-08-01 | not twinned: no scenarios folder, and no twinned law reads it |
| `corpus/regulation/nl/wet/participatiewet/2022-03-15.yaml` | 2022-03-15 | refused: no scenario the lowering takes |
| `corpus/regulation/nl/wet/participatiewet/2022-04-01.yaml` | 2022-04-01 | twinned (`participatiewet_2022-04-01.le`) |
| `corpus/regulation/nl/wet/penitentiaire_beginselenwet/2025-01-01.yaml` | 2025-01-01 | not twinned: no scenarios folder, and no twinned law reads it |
| `corpus/regulation/nl/wet/vreemdelingenwet_2000/2000-11-23.yaml` | 2000-11-23 | refused: no scenario the lowering takes |
| `corpus/regulation/nl/wet/wet_basisregistratie_personen/2025-02-12.yaml` | 2025-02-12 | not twinned: no scenarios folder, and no twinned law reads it |
| `corpus/regulation/nl/wet/wet_forensische_zorg/2019-01-01.yaml` | 2019-01-01 | not twinned: no scenarios folder, and no twinned law reads it |
| `corpus/regulation/nl/wet/wet_inkomstenbelasting_2001/2024-01-01.yaml` | 2024-01-01 | refused: a law it reads reads it in turn (corpus/regulation/nl/wet/wet_inkomstenbelasting_2001/2024-01-01.yaml) |
| `corpus/regulation/nl/wet/wet_inkomstenbelasting_2001/2025-01-01.yaml` | 2025-01-01 | refused: a law it reads reads it in turn (corpus/regulation/nl/wet/wet_inkomstenbelasting_2001/2025-01-01.yaml) |
| `corpus/regulation/nl/wet/wet_langdurige_zorg/2025-07-05.yaml` | 2025-07-05 | not twinned: no scenarios folder, and no twinned law reads it |
| `corpus/regulation/nl/wet/wet_op_de_zorgtoeslag/2024-01-01.yaml` | 2024-01-01 | refused: a law it reads is refused (corpus/regulation/nl/wet/algemene_wet_inkomensafhankelijke_regelingen/2025-01-01.yaml): a law it reads is refused (corpus/regulation/nl/wet/algemene_wet_inzake_rijksbelastin |
| `corpus/regulation/nl/wet/wet_op_de_zorgtoeslag/2025-01-01.yaml` | 2025-01-01 | refused: a law it reads is refused (corpus/regulation/nl/wet/algemene_wet_inkomensafhankelijke_regelingen/2025-01-01.yaml): a law it reads is refused (corpus/regulation/nl/wet/algemene_wet_inzake_rijksbelastin |
| `corpus/regulation/nl/wet/wet_op_het_primair_onderwijs/2026-08-01.yaml` | 2026-08-01 | not twinned: no scenarios folder, and no twinned law reads it |
| `corpus/regulation/nl/wet/wet_open_overheid/2025-02-12.yaml` | 2025-02-12 | twinned (`wet_open_overheid_2025-02-12.le`) |
| `corpus/regulation/nl/wet/zorgverzekeringswet/2025-01-01.yaml` | 2025-01-01 | twinned (`zorgverzekeringswet_2025-01-01.le`) |

The law files and their scenarios are © Staat der Nederlanden (Ministerie van Binnenlandse
Zaken en Koninkrijksrelaties), under the EUPL-1.2 ([LICENSE](LICENSE)); the twins, as
translations of them, are under the same licence.

The translator and its state are described in LE2 `migration/regelrecht/README.md`.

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

Written by the translator (`migration/regelrecht/rr_twin.pl`): one twin per law, side by
side, each with its ledger; under `sources/<law>/` the law file and its scenarios, and under
`sources/rr/` what the translator lowered them to. A law that reads another law (the personal
records of `wet_brp`, say) includes that law's twin (`includes these resources:`), and a lock
file beside it (`<twin>.includes.lock`) holds the sha256 of the text of each twin it includes,
as it was when it was built. A law that only other laws read has a twin without scenarios. The
twins that state expectations pass all of them (294). `temporal.le` and `text.le` are LE2's
`lib/` libraries, copied once for the twins that use them.

The law files and their scenarios are © Staat der Nederlanden (Ministerie van Binnenlandse
Zaken en Koninkrijksrelaties), under the EUPL-1.2 ([LICENSE](LICENSE)); the twins, as
translations of them, are under the same licence.

The translator and its state are described in LE2 `migration/regelrecht/README.md`.

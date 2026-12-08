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
under `sources/`, the law file, its scenarios and what the translator lowered them to:

- [zvw_werkgeversbijdrage](zvw_werkgeversbijdrage/zvw_werkgeversbijdrage_2024-01-01.le):
  the employer's contribution under the Health Insurance Act (Zorgverzekeringswet), 2024;
  20 of 20 expectations.
- [besluit_kerninstallaties](besluit_kerninstallaties/besluit_kerninstallaties_2024-01-01.le):
  the administrative requirements of the Nuclear Installations Decree; 29 of 29.
- [alcoholwet_vergunning](alcoholwet_vergunning/alcoholwet_vergunning_2024-01-01.le):
  the licence under the Alcohol Act; 4 of 4.

The law files and their scenarios are © Staat der Nederlanden (Ministerie van Binnenlandse
Zaken en Koninkrijksrelaties), under the EUPL-1.2 ([LICENSE](LICENSE)); the twins, as
translations of them, are under the same licence.

The translator and its state are described in LE2 `migration/regelrecht/README.md`.

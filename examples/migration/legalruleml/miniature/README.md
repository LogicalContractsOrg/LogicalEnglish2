# Section 29 in miniature

The small example of the guide [LegalRuleML and Logical English](/docs/user/integrations/legalruleml):
the prohibition of section 29(1) of Australia's National Consumer Credit
Protection Act 2009 and the permission of a licensee that overrides it, as a
LegalRuleML document (`sources/section29.lrml`), its twin (`section29.le`),
and the document that **File ▸ Export to Another System…** writes for the
twin (`exported/section29.lrml`).

- [Open the twin](section29.le?scenario=unlicensed&query=violated_prohibitions): Alice engages in a credit activity without a licence, and violates the prohibition.

Unlike the other folders here, this document is not an example of the
specification: it was written for the guide, after the specification's
example ex5, and it is under the Apache License 2.0, like this repository.
The scenarios were written for it; the answers they expect are SPINdle's.
How to rebuild the twin is in `migration/legalruleml/README.md`.

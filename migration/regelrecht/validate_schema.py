"""Validate RegelRecht law files (YAML) against RegelRecht's JSON schema.

    python3 validate_schema.py SCHEMA.json LAW.yaml [...]

Prints one line per file: "ok FILE" or "N error(s) FILE", then the errors
(path: message). Exit status 1 when a file has an error. Used by
test_regelrecht.pl (guru review, recommendation 6).
"""
import json
import sys

import jsonschema
import yaml


def main(argv):
    schema = json.load(open(argv[1], encoding="utf-8"))
    validator = jsonschema.Draft202012Validator(schema) if "2020-12" in schema.get("$schema", "") \
        else jsonschema.Draft7Validator(schema)
    bad = 0
    for f in argv[2:]:
        doc = yaml.safe_load(open(f, encoding="utf-8"))
        # dates are strings in the schema; YAML reads 2024-01-01 as a date
        doc = json.loads(json.dumps(doc, default=str))
        errs = sorted(validator.iter_errors(doc), key=lambda e: list(e.path))
        if errs:
            bad += 1
            print(f"{len(errs)} error(s) {f}")
            for e in errs:
                print("  " + "/".join(str(p) for p in e.path) + ": " + e.message[:300])
        else:
            print(f"ok {f}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))

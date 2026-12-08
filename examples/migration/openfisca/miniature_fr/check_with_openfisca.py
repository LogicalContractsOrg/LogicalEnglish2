"""Passe les tests de l'exemple (sources/tests/prime_rentree.yaml) sur le moteur d'OpenFisca.

    python3 check_with_openfisca.py sources

Il faut openfisca-core (pip install openfisca-core). L'exemple apporte ses
propres entités (sources/entities.py) : le paquet openfisca-france n'est pas
nécessaire. Écrit par Logical Contracts pour cet exemple. Apache-2.0.
"""
import os
import sys

sys.dont_write_bytecode = True
os.environ.setdefault("PYTEST_ADDOPTS", "-p no:cacheprovider")

from openfisca_core.taxbenefitsystems import TaxBenefitSystem
from openfisca_core.tools.test_runner import run_tests

src = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else "sources")
sys.path.insert(0, src)            # prime_rentree.py imports its entities as `entities`
import entities                    # noqa: E402

system = TaxBenefitSystem(entities.entities)
system.add_variables_from_file(os.path.join(src, "prime_rentree.py"))
system.load_parameters(os.path.join(src, "parameters"))
sys.exit(run_tests(system, [os.path.join(src, "tests", "prime_rentree.yaml")], {}))

"""Run the miniature's OpenFisca tests (sources/tests/flat_tax.yaml) on OpenFisca's own engine.

    python3 check_with_openfisca.py sources

Needs openfisca-core and openfisca-country-template (pip install
openfisca-country-template): the miniature's variables use the template's
Person entity. Written by Logical Contracts for this example. Apache-2.0.
"""
import importlib.util
import os
import sys

sys.dont_write_bytecode = True
os.environ.setdefault("PYTEST_ADDOPTS", "-p no:cacheprovider")

from openfisca_core.parameters import load_parameter_file
from openfisca_core.tools.test_runner import run_tests
from openfisca_core.variables import Variable
from openfisca_country_template import CountryTaxBenefitSystem

src = sys.argv[1] if len(sys.argv) > 1 else "sources"
system = CountryTaxBenefitSystem()
spec = importlib.util.spec_from_file_location("flat_tax_miniature", os.path.join(src, "flat_tax.py"))
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)
for v in vars(module).values():
    if isinstance(v, type) and issubclass(v, Variable) and v.__module__ == module.__name__:
        system.update_variable(v)   # the country template has a salary of its own: the miniature's replaces it
rate = load_parameter_file(os.path.join(src, "parameters/taxes/flat_tax_rate.yaml"), name="flat_tax_rate")
system.parameters.taxes.add_child("flat_tax_rate", rate)
sys.exit(run_tests(system, [os.path.join(src, "tests/flat_tax.yaml")], {}))

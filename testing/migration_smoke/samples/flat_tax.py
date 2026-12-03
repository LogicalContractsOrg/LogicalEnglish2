# A small OpenFisca model written for the migration smoke test (testing/migration_smoke).
# It is not taken from any OpenFisca package.
from openfisca_core.model_api import *
from openfisca_country_template.entities import Person


class salary(Variable):
    value_type = float
    entity = Person
    definition_period = MONTH
    label = "Salary"


class flat_tax(Variable):
    value_type = float
    entity = Person
    definition_period = MONTH
    label = "Flat tax on the salary"

    def formula(person, period, parameters):
        return person("salary", period) * 0.2

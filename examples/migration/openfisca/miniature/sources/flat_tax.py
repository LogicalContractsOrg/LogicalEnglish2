# Written by Logical Contracts as an illustration, in the file format of OpenFisca
# (a country package's variables). It is not taken from OpenFisca's packages,
# documentation or users. Apache-2.0, like the repository it is published in.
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
        return person("salary", period) * parameters(period).taxes.flat_tax_rate

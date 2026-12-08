# Écrit par Logical Contracts pour illustrer le format d'OpenFisca-France.
# La prime de rentrée est imaginaire : elle n'existe dans aucune loi, et ce
# fichier n'est pas tiré d'OpenFisca-France. Apache-2.0.
from openfisca_core.model_api import *
from entities import FoyerFiscal, Individu


class age(Variable):
    value_type = int
    entity = Individu
    definition_period = MONTH
    label = "Âge de l'individu"


class revenu_activite(Variable):
    value_type = float
    entity = Individu
    definition_period = YEAR
    label = "Revenus d'activité de l'année"


class prime_rentree(Variable):
    value_type = float
    entity = FoyerFiscal
    definition_period = MONTH
    label = "Prime de rentrée : un montant par personne à charge de moins de 18 ans, sous plafond de ressources"

    def formula(foyer_fiscal, period, parameters):
        P = parameters(period)
        ressources = foyer_fiscal.sum(foyer_fiscal.members('revenu_activite', period.n_2), role = FoyerFiscal.DECLARANT)
        montants = (foyer_fiscal.members('age', period) < 18) * P.montant_prime_rentree
        return (ressources <= P.plafond_prime_rentree) * foyer_fiscal.sum(montants, role = FoyerFiscal.PERSONNE_A_CHARGE)

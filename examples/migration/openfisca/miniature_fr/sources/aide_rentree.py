# Écrit par Logical Contracts pour illustrer le format d'OpenFisca-France.
# L'aide de rentrée est imaginaire : elle n'existe dans aucune loi, et ce
# fichier n'est pas tiré d'OpenFisca-France. Apache-2.0.
from openfisca_core.model_api import *
from entities import Famille, Individu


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


class aide_rentree(Variable):
    value_type = float
    entity = Famille
    definition_period = MONTH
    label = "Aide de rentrée : un montant par enfant de moins de 18 ans, sous plafond de ressources"

    def formula(famille, period, parameters):
        p = parameters(period).prestations.aide_rentree
        ressources = famille.sum(famille.members('revenu_activite', period.n_2), role = Famille.PARENT)
        enfants = famille.sum(famille.members('age', period) < 18, role = Famille.ENFANT)
        return (ressources <= p.plafond_ressources) * enfants * p.montant_par_enfant

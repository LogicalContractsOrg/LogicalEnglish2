# Écrit par Logical Contracts pour illustrer le format d'OpenFisca-France :
# les quatre entités d'OpenFisca-France et leurs rôles, réduits à ce que
# l'exemple utilise. Ce fichier n'est pas tiré d'OpenFisca-France. Apache-2.0.
from openfisca_core.entities import build_entity

Individu = build_entity(key = 'individu', plural = 'individus', label = 'Individu', is_person = True)

Famille = build_entity(key = 'famille', plural = 'familles', label = 'Famille', roles = [
    {'key': 'parent', 'plural': 'parents', 'label': 'Parents', 'subroles': ['demandeur', 'conjoint']},
    {'key': 'enfant', 'plural': 'enfants', 'label': 'Enfants'},
    ])

FoyerFiscal = build_entity(key = 'foyer_fiscal', plural = 'foyers_fiscaux', label = 'Foyer fiscal', roles = [
    {'key': 'declarant', 'plural': 'declarants', 'label': 'Déclarants', 'subroles': ['declarant_principal', 'conjoint']},
    {'key': 'personne_a_charge', 'plural': 'personnes_a_charge', 'label': 'Personnes à charge'},
    ])

Menage = build_entity(key = 'menage', plural = 'menages', label = 'Ménage', roles = [
    {'key': 'personne_de_reference', 'label': 'Personne de référence', 'max': 1},
    {'key': 'conjoint', 'label': 'Conjoint', 'max': 1},
    {'key': 'enfant', 'plural': 'enfants', 'label': 'Enfants'},
    {'key': 'autre', 'plural': 'autres', 'label': 'Autres'},
    ])

entities = [Individu, Famille, FoyerFiscal, Menage]

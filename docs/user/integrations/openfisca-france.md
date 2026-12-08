# OpenFisca-France et Français Logique

*Type : guide de migration · Public : développeurs d'OpenFisca-France · État : à jour (vérifié le 2026-12-08) · English: [OpenFisca, PolicyEngine and Logical English](openfisca.md)*

Ce guide s'adresse à celles et ceux qui écrivent ou maintiennent des
variables d'OpenFisca-France : des classes `Variable` rattachées à
l'individu, à la famille, au foyer fiscal ou au ménage, des formules datées,
des paramètres YAML et des tests YAML. Le traducteur lit des fichiers
d'OpenFisca-France sans installer le paquet ni exécuter son code, et écrit
un programme en Français Logique, la forme française de Logical English :
c'est le *jumeau* du code lu (voir [les notions
communes](index.md#the-ideas-you-will-meet), en anglais). Chaque variable y
devient une règle qui cite son libellé, chaque paramètre des règles datées,
et chaque test un *scénario*, c'est-à-dire les faits d'un cas avec les
valeurs que le test attend. Ce guide décrit ce qui est propre à
OpenFisca-France : les périodes, les rôles, les valeurs données par un test.
Ce qui vaut pour tout paquet OpenFisca ou PolicyEngine (la table complète des
correspondances, la traduction inverse) est dans le [guide en
anglais](openfisca.md) ; ce que le traducteur ne sait pas lire est dans [Ce
qui n'est pas traduit](#ce-qui-nest-pas-traduit).

## Sommaire

- [En bref](#en-bref)
- [Un petit exemple](#un-petit-exemple)
- [Essayer](#essayer)
- [Ce qui est propre à OpenFisca-France](#ce-qui-est-propre-à-openfisca-france)
- [Différences de sens](#différences-de-sens)
- [Ce qui n'est pas traduit](#ce-qui-nest-pas-traduit)
- [Retour vers OpenFisca](#retour-vers-openfisca)
- [Ce que les jumeaux vérifient](#ce-que-les-jumeaux-vérifient)
- [Deux formalisations des aides au logement comparées](#deux-formalisations-des-aides-au-logement-comparées)
- [Les jumeaux publiés](#les-jumeaux-publiés)
- [Voir aussi](#voir-aussi)

Quelques mots de Logical English reviennent dans ce guide. Un *modèle*
(*template* en anglais) est la forme d'une phrase, avec des places pour les
valeurs : `le revenu activité d'*un individu* pour *une période* est *un
montant*`. Dans ce guide, le mot *modèle* ne désigne que cela ; le code
d'OpenFisca-France est appelé *le paquet*. Le *registre* (*ledger*) est la
liste de ce que chaque élément du paquet est devenu. Un *bloc de résidu* est
une formule que le traducteur n'a pas su écrire, gardée en Python dans le
programme avec sa raison, et une *réponse en suspens* (*pending answer*) est
une valeur attendue par un test que le jumeau ne vérifie pas encore, parce
qu'elle dépend d'un bloc de résidu.

## En bref

| | |
|---|---|
| Lit | des fichiers de variables (`.py`), avec l'`entities.py` d'OpenFisca-France, le dossier `parameters/` et des tests YAML, dans une archive zip. Le traducteur reconnaît OpenFisca-France à son entité `foyer_fiscal` |
| Écrit | un programme en Français Logique, son registre, et les fichiers lus dans `sources/` |
| Nécessite | Python 3 et PyYAML sur le serveur ; ni OpenFisca ni le paquet |
| Vérifié par | le moteur d'OpenFisca-France 176.1.2 (OpenFisca-Core 44.7.1) sur les tests du paquet, en octobre 2026 |
| Résultat | 2 639 réponses attendues sur 2 655 en accord avec le moteur, dans six programmes, dont 2 286 sur 2 302 pour l'impôt sur le revenu ; 58 autres en suspens ; le petit exemple, 3 sur 3. Voir [Ce que les jumeaux vérifient](#ce-que-les-jumeaux-vérifient) |
| Jumeaux publiés | le petit exemple seulement, dans `examples/migration/openfisca/miniature_fr/` |
| Licence | celle du petit exemple : Apache-2.0. Les jumeaux d'OpenFisca-France ne sont pas publiés (voir [Les jumeaux publiés](#les-jumeaux-publiés)) |

## Un petit exemple

L'exemple est un petit paquet que nous avons écrit pour ce guide, dans le
style d'OpenFisca-France ; il n'en est pas tiré. Il définit une *aide de
rentrée* imaginaire : un montant par enfant de moins de 18 ans, versé à la
famille si les revenus d'activité de ses parents, deux ans plus tôt, ne
dépassent pas un plafond. Il réunit les trois traits qui font l'objet de ce
guide : une période (l'année N-2), un rôle (parent, enfant) et un paramètre
daté. Les variables :

<!-- from: examples/migration/openfisca/miniature_fr/sources/aide_rentree.py -->
```python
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
```

Les deux paramètres ; le montant change le 1er août 2025 :

<!-- from: examples/migration/openfisca/miniature_fr/sources/parameters/prestations/aide_rentree/montant_par_enfant.yaml -->
```yaml
# Écrit par Logical Contracts pour illustrer le format d'OpenFisca-France. Apache-2.0.
description: Montant de l'aide de rentrée par enfant
metadata:
  unit: currency-EUR
values:
  2024-08-01:
    value: 400
  2025-08-01:
    value: 410
```

<!-- from: examples/migration/openfisca/miniature_fr/sources/parameters/prestations/aide_rentree/plafond_ressources.yaml -->
```yaml
# Écrit par Logical Contracts pour illustrer le format d'OpenFisca-France. Apache-2.0.
description: Plafond des ressources de l'année N-2 pour l'aide de rentrée
metadata:
  unit: currency-EUR
values:
  2024-08-01:
    value: 30000
```

Pour que l'exemple tienne seul, il apporte ses entités, réduites à celles
d'OpenFisca-France et à leurs rôles :

<!-- from: examples/migration/openfisca/miniature_fr/sources/entities.py -->
```python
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
```

Trois tests : un parent seul en 2024, un couple sous le plafond en 2025,
dont un enfant a passé l'âge, et le même couple au-dessus du plafond :

<!-- from: examples/migration/openfisca/miniature_fr/sources/tests/aide_rentree.yaml -->
```yaml
# Écrit par Logical Contracts pour illustrer le format d'OpenFisca-France. Apache-2.0.
- name: Un parent seul avec un enfant, en septembre 2024
  period: 2024-09
  input:
    individus:
      parent1:
        age: 35
        revenu_activite:
          2022: 21000
      enfant1:
        age: 9
    familles:
      famille_1:
        parents: [parent1]
        enfants: [enfant1]
  output:
    aide_rentree: 400

- name: Un couple avec deux enfants, dont un de 19 ans, en septembre 2025
  period: 2025-09
  input:
    individus:
      parent1:
        age: 41
        revenu_activite:
          2023: 18000
      parent2:
        age: 39
        revenu_activite:
          2023: 9000
      enfant1:
        age: 12
      enfant2:
        age: 19
    familles:
      famille_1:
        parents: [parent1, parent2]
        enfants: [enfant1, enfant2]
  output:
    aide_rentree: 410

- name: Le même couple au-dessus du plafond, en septembre 2025
  period: 2025-09
  input:
    individus:
      parent1:
        age: 41
        revenu_activite:
          2023: 24000
      parent2:
        age: 39
        revenu_activite:
          2023: 9000
      enfant1:
        age: 12
      enfant2:
        age: 19
    familles:
      famille_1:
        parents: [parent1, parent2]
        enfants: [enfant1, enfant2]
  output:
    aide_rentree: 0
```

Les trois tests passent sur OpenFisca-Core 46.1.1 comme sur 44.7.1, la
version qu'utilise OpenFisca-France 176.1.2 (`check_with_openfisca.py`, dans
le dossier de l'exemple, les lance). Ouvert dans Logical English, le dossier
devient le jumeau suivant. Les onze premières lignes (un commentaire
d'en-tête et un avertissement) sont omises, ainsi que les deux premiers
scénarios, de même forme que le troisième :

<!-- from: examples/migration/openfisca/miniature_fr/aide_rentree.le lines 12-128 -->
```le
la langue cible est: prolog.

les modèles sont:
    la période de calcul est *une période*; élément de scénario.
    *une période* est *un nombre* années avant *une période*; élément de scénario.
    la date de calcul est *une date*; élément de scénario.
    *un individu* est membre d'*une famille*; élément de scénario.
    *un individu* est enfant dans la famille; élément de scénario.
    *un individu* est parent dans la famille; élément de scénario.
    le revenu activité d'*un individu* pour *une période* est *un montant*; élément de scénario.
    l'age d'*un individu* est *un montant*; mémorisable.
    les prestations aide rentrée plafond ressources est *un nombre*.
    les prestations aide rentrée montant par enfant est *un nombre*.
    *un individu* remplit la condition age below 18; mémorisable.
    l'aide rentrée d'*une famille* est *un montant*; mémorisable.
    *un individu* remplit la condition counts for aide rentrée 3; mémorisable.
    le member part of aide rentrée d'*un individu* est *un montant*; mémorisable.
    le member part of aide rentrée 2 d'*un individu* est *un montant*; mémorisable.
    l'age donné d'*un individu* est *un montant*; élément de scénario.

la base de connaissances of_aide_rentree comprend:


% aide_rentree (an upload of openfisca-france) — of:aide_rentree
le texte de "a person given the role enfant in the famille (the tests' enfants: lists)" est à "sources/of/aide_rentree.yaml".

le texte de "a person given the role parent in the famille (the tests' parents: lists)" est à "sources/of/aide_rentree.yaml".

le texte de "Revenus d'activité de l'année" est à "sources/of/aide_rentree.yaml".

le texte de "Âge de l'individu — the package's default, where the case states no value" est à "sources/of/aide_rentree.yaml".

le texte de "Plafond des ressources de l'année N-2 pour l'aide de rentrée" est à "sources/of/aide_rentree.yaml".

le texte de "Montant de l'aide de rentrée par enfant" est à "sources/of/aide_rentree.yaml".

le texte de "each member: age < 18" est à "sources/of/aide_rentree.yaml".

le texte de "Aide de rentrée : un montant par enfant de moins de 18 ans, sous plafond de ressources" est à "sources/of/aide_rentree.yaml".

le texte de "each member: (is_enfant_in_famille and age_below_18)" est à "sources/of/aide_rentree.yaml".

le texte de "each member: at_period(revenu_activite, years_before(period, 2))" est à "sources/of/aide_rentree.yaml".

le texte de "each member: (if is_parent_in_famille: member_part_of_aide_rentree else: 0)" est à "sources/of/aide_rentree.yaml".

règle age avec pour source "Âge de l'individu — the package's default, where the case states no value":
l'age d'un individu est un montant M si
    l'age donné de l'individu est M
    sinon l'individu est un individu
    et M = 0.

règle prestations_aide_rentree_plafond_ressources avec pour source "Plafond des ressources de l'année N-2 pour l'aide de rentrée":
les prestations aide rentrée plafond ressources est 30000 si
    la date de calcul est une date D
    et 2024-08-01 <= D.

règle prestations_aide_rentree_montant_par_enfant avec pour source "Montant de l'aide de rentrée par enfant":
les prestations aide rentrée montant par enfant est 400 si
    la date de calcul est une date D
    et 2024-08-01 <= D
    et D <= 2025-07-31.

règle prestations_aide_rentree_montant_par_enfant avec pour source "Montant de l'aide de rentrée par enfant":
les prestations aide rentrée montant par enfant est 410 si
    la date de calcul est une date D
    et 2025-08-01 <= D.

règle age_below_18 avec pour source "each member: age < 18":
un individu remplit la condition age below 18 si
    l'age de l'individu est un montant M
    et M < 18.

règle aide_rentree avec pour source "Aide de rentrée : un montant par enfant de moins de 18 ans, sous plafond de ressources":
l'aide rentrée d'une famille est un montant M si
    la famille est un famille
    et les prestations aide rentrée plafond ressources est un nombre P
        et un nombre K est la somme de chaque N tel que
            un individu est membre de la famille
            et le member part of aide rentrée 2 de l'individu est un montant N
        et K <= P
        et un nombre R est la nombre de chaque Q tel que
            un individu Q est membre de la famille
        et un nombre T est la nombre de chaque S tel que
            un individu S est membre de la famille
            et il n'est pas vrai que S remplit la condition counts for aide rentrée 3
        et une chose C = R - T
        sinon une chose C = 0
    et les prestations aide rentrée montant par enfant est un nombre U
    et M = C * U.

règle counts_for_aide_rentree_3 avec pour source "each member: (is_enfant_in_famille and age_below_18)":
un individu remplit la condition counts for aide rentrée 3 si
    l'individu est enfant dans la famille
    et l'individu remplit la condition age below 18.

règle member_part_of_aide_rentree avec pour source "each member: at_period(revenu_activite, years_before(period, 2))":
le member part of aide rentrée d'un individu est un montant si
    la période de calcul est une période
    et une deuxième période est 2 années avant la période
    et le revenu activité de l'individu pour la deuxième période est le montant.

règle member_part_of_aide_rentree_2 avec pour source "each member: (if is_parent_in_famille: member_part_of_aide_rentree else: 0)":
le member part of aide rentrée 2 d'un individu est un montant M si
    l'individu est parent dans la famille
    et le member part of aide rentrée de l'individu est M
    sinon l'individu est un individu
    et M = 0.

% Le jumeau ne garde que les valeurs des paramètres du 2024-01-01 au 2025-12-31 : un cas daté d'un autre jour est refusé.
il ne doit pas être vrai que
    la date de calcul est une date D
    et D < 2024-01-01.

il ne doit pas être vrai que
    la date de calcul est une date D
    et 2025-12-31 < D.
```

<!-- from: examples/migration/openfisca/miniature_fr/aide_rentree.le lines 174-202 -->
```le
scénario Le_même_couple_au_dessus_du_plafond_en_septembre_2025 est, comme indiqué dans "sources/of/aide_rentree.test.yaml" à cas 3:
    famille_1 est un famille.
    la date de calcul est 2025-09-01.
    la période de calcul est 2025-09.
    2023-09 est 2 années avant 2025-09.
    individu_1 est un individu.
    individu_1 est membre de famille_1.
    le revenu activité d'individu_1 pour "2023" est 24000.
    le revenu activité d'individu_1 pour 2023-09 est 24000.
    l'age donné d'individu_1 est 41.
    individu_1 est parent dans la famille.
    individu_2 est un individu.
    individu_2 est membre de famille_1.
    le revenu activité d'individu_2 pour "2023" est 9000.
    le revenu activité d'individu_2 pour 2023-09 est 9000.
    l'age donné d'individu_2 est 39.
    individu_2 est parent dans la famille.
    individu_3 est un individu.
    individu_3 est membre de famille_1.
    l'age donné d'individu_3 est 12.
    individu_3 est enfant dans la famille.
    individu_4 est un individu.
    individu_4 est membre de famille_1.
    l'age donné d'individu_4 est 19.
    individu_4 est enfant dans la famille.
    q_aide_rentree attend les réponses ["la aide rentrée de famille_1 est 0"].

requête q_aide_rentree est:
    l'aide rentrée de quelle famille est quel montant.
```

Ce que le traducteur a fait de chaque partie :

1. `les modèles sont:` déclare un modèle par variable et par paramètre, plus
   ceux des faits que le scénario énonce (l'appartenance à la famille, les
   rôles, les périodes). `; élément de scénario` marque une valeur que seul
   un scénario donne ; `; mémorisable` demande au moteur de garder chaque
   réponse une fois calculée.
2. `revenu_activite` est lu deux ans avant la période du calcul. Son modèle a
   donc une place pour la période, et la règle `member_part_of_aide_rentree`
   lit la valeur à la période qui est « 2 années avant » la période de
   calcul. Le scénario nomme ces périodes et dit comment elles se suivent
   (`2023-09 est 2 années avant 2025-09`).
3. Les rôles sont des faits du scénario : `individu_3 est enfant dans la
   famille`. `famille.sum(…, role = Famille.PARENT)` devient une somme sur
   les membres, où la part d'un membre qui n'est pas parent vaut 0 (règle
   `member_part_of_aide_rentree_2`).
4. Le décompte des enfants de moins de 18 ans est écrit comme le nombre des
   membres, moins ceux qui ne remplissent pas la condition
   `counts for aide rentrée 3`, d'où le `R - T` de la règle `aide_rentree`.
5. Chaque paramètre devient une règle par valeur datée, qui teste `la date de
   calcul` : le premier jour de la période du test, l'instant où
   `parameters(period)` lit ses valeurs.
6. `age` n'a pas de formule : le jumeau lit la valeur que donne le test
   (`l'age donné`), et sinon la valeur par défaut, 0.
7. Les deux phrases `il ne doit pas être vrai que` sont des *contraintes
   d'intégrité* : le jumeau ne garde les paramètres que pour les années de
   ses tests, et refuse un cas daté d'une autre année plutôt que de répondre
   avec des valeurs qu'il n'a pas.

On voit aussi ce qui reste imparfait dans le français des jumeaux : l'accord
(*la aide rentrée* dans la réponse attendue, *famille_1 est un famille*),
des mots du traducteur restés en anglais (*member part of*, *counts for*,
*below*), et des citations qui décrivent la formule en anglais (*each member:
age < 18*). Les accents viennent des libellés : *rentrée* et *activité* en
ont, *age* n'en a pas, parce que le traducteur ne reprend pas l'accent d'un
mot de moins de quatre lettres.

La requête `q_aide_rentree` donne, pour le scénario du couple sous le
plafond, *l'aide rentrée de famille_1 est 410*. Son explication, que
l'éditeur présente en arbre, se lit ainsi une fois mise à plat (en abrégé :
les lignes du second parent et de deux des enfants sont omises) :

```
l'aide rentrée de famille 1 est 410   (règle aide_rentree)
    les prestations aide rentrée plafond ressources est 30000   (règle prestations_aide_rentree_plafond_ressources)
        la date de calcul est 2025-09-01, comme indiqué dans "sources/of/aide_rentree.test.yaml" à cas 2
        2024-08-01 est antérieur ou égal à 2025-09-01
    27000 est la somme de chaque N tel qu'un individu est membre de famille 1 et le member part of aide rentrée 2 d'un individu est N
        le member part of aide rentrée 2 d'individu 1 est 18000   (règle member_part_of_aide_rentree_2)
            individu 1 est parent dans la famille, comme indiqué dans "sources/of/aide_rentree.test.yaml" à cas 2
            le member part of aide rentrée d'individu 1 est 18000   (règle member_part_of_aide_rentree)
                la période de calcul est 2025-9, comme indiqué dans "sources/of/aide_rentree.test.yaml" à cas 2
                2023-9 est 2 années avant 2025-9, comme indiqué dans "sources/of/aide_rentree.test.yaml" à cas 2
                le revenu activité d'individu 1 pour 2023-9 est 18000, comme indiqué dans "sources/of/aide_rentree.test.yaml" à cas 2
    27000 est inférieur ou égal à 30000
    4 est la nombre de chaque Q tel que Q est membre de famille 1
    3 est la nombre de chaque S tel que S est membre de famille 1 et il n'est pas vrai que S remplit la condition counts for aide rentrée 3
        individu 4 est membre de famille 1, comme indiqué dans "sources/of/aide_rentree.test.yaml" à cas 2
        il n'est pas vrai qu'individu 4 remplit la condition counts for aide rentrée 3
            individu 4 remplit la condition counts for aide rentrée 3
                individu 4 remplit la condition age below 18
                    l'age d'individu 4 est 19
                    19 est inférieur à 18
    1 = 4-3
    les prestations aide rentrée montant par enfant est 410   (règle prestations_aide_rentree_montant_par_enfant)
        la date de calcul est 2025-09-01, comme indiqué dans "sources/of/aide_rentree.test.yaml" à cas 2
        2025-08-01 est antérieur ou égal à 2025-09-01
    410 = 1*410
```

Sous « il n'est pas vrai que », l'explication montre la preuve qui échoue :
l'individu 4 a 19 ans. Une explication écrit les noms avec des espaces là où
le programme a des soulignés (`famille 1`) et un mois sans son zéro initial
(`2025-9`). Dans le
scénario du même couple au-dessus du plafond, les ressources font 33 000 €
et la réponse est 0 : c'est le test qui montre que le jumeau lit bien les
revenus de 2023, et non ceux de 2025.

## Essayer

Pour ouvrir l'exemple, suivez
[`https://le2.logicalcontracts.com/editor/index.html?example=migration/openfisca/miniature_fr/aide_rentree`](https://le2.logicalcontracts.com/editor/index.html?example=migration/openfisca/miniature_fr/aide_rentree),
ou choisissez **Fichier ▸ Ouvrir un exemple du serveur...** puis
`migration/openfisca/miniature_fr/aide_rentree`, et passez à l'étape 4. Un
jumeau publié s'ouvre sans traducteur. Pour traduire vos propres fichiers, il
faut le traducteur : sur le service hébergé, les traducteurs sont ouverts à
toute personne connectée (voir [la connexion](index.md#the-ideas-you-will-meet),
en anglais).

1. Réunissez dans une archive zip les fichiers de variables, l'`entities.py`
   d'OpenFisca-France, le dossier `parameters/` et les tests YAML.
2. Choisissez **Fichier ▸ Ouvrir...** (ou **Fichier ▸ Importer depuis un
   autre système…**), puis l'archive.
3. Lisez la note qui s'ouvre avec le jumeau. Pour l'exemple, elle commence
   par « aide_rentree: 3 variables (1 translated, 0 residue, 2 inputs), 2
   parameters, 3 test cases » et compte les cas de test qui passent.
4. Dans les listes **Scénario** et **Requête** au-dessus du programme,
   choisissez un scénario et une requête, puis cliquez sur **Requête** (voir
   [le guide de l'éditeur](../guide/editor.md#running-queries), en anglais).
5. Cliquez sur une réponse pour ouvrir son explication.
6. Choisissez **Fichier ▸ Afficher l'original…** pour voir les fichiers
   Python et YAML à côté du jumeau, ou **Fichier ▸ Afficher le registre…**
   pour voir ce qu'est devenue chaque variable.

Le traducteur part des variables qu'aucune autre variable de l'archive ne
lit, et suit celles que leurs formules lisent ; une variable lue mais non
définie devient une donnée que chaque scénario énonce. Sur votre propre
installation, les scénarios de l'exemple se lancent depuis la racine du
dépôt LE2 :

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/openfisca/miniature_fr/aide_rentree.le', R), print_test_result(R), halt."
```

La commande qui refait la traduction est dans le
[README](../../../examples/migration/openfisca/miniature_fr/README.md) de
l'exemple.

## Ce qui est propre à OpenFisca-France

La table générale des correspondances est dans le [guide en
anglais](openfisca.md#how-openfisca-maps-to-logical-english). S'y ajoutent,
pour OpenFisca-France :

| OpenFisca-France | Français Logique |
|---|---|
| les entités `individu`, `famille`, `foyer_fiscal`, `menage` | la première place de chaque modèle : `*un individu*`, `*une famille*`, `*un foyer fiscal*`, `*un ménage*` |
| les rôles (`parents`, `enfants`, `declarants`, `personnes_a_charge`) | des faits du scénario : `individu_1 est parent dans la famille` |
| les sous-rôles `demandeur`, `conjoint`, `declarant_principal` | la place dans la liste du test : le premier parent est le demandeur, le second le conjoint |
| `famille.demandeur('x', period)` | la valeur du seul membre qui a ce rôle |
| `period.n_2`, `period.last_year`, `period.last_month`, `period.last_3_months` | une place pour la période dans le modèle de la variable lue, et des faits qui relient les périodes |
| un test sans liste d'individus ni de groupes | une seule personne, qui tient dans chaque groupe le premier rôle, comme OpenFisca construit le cas |
| une variable calculée dont le test donne la valeur | la valeur donnée d'abord (`le rfr donné`), la règle sinon |
| une valeur par défaut `True` (une condition remplie par défaut) | la phrase contraire, avec les mots négatifs du français : `l'individu remplit la condition non rempli obligation scolaire` |

### Les périodes

Une prestation française lit souvent une valeur d'une autre période : les
ressources de l'année N-2, le mois précédent, les trois mois qui précèdent
la demande. Seule une variable lue à une autre période reçoit une place pour
la période ; les autres sont lues à la période du cas. Une période porte pour
nom son texte : `2024` pour une année, `2024-03` pour un mois, `2023-12_3m`
pour les trois mois qui commencent en décembre 2023. Chaque scénario dit
comment ses périodes se suivent : `2023-09 est 2 années avant 2025-09`,
`2024-01 est un mois de 2023-12_3m`.

Pour OpenFisca, `period.n_2` d'un mois est l'année N-2 tout entière ; le
jumeau la nomme par le mois correspondant (`2023-09`). Une valeur annuelle
qu'un test donne pour 2023 est donc énoncée aussi pour `2023-09`, sauf si le
test donne une valeur propre à ce mois.

### Une table par commune

Les aides au logement dépendent de la zone de la commune du logement (zone
1, 2 ou 3), qu'une table donne pour chacune des 36 682 communes, par son code
INSEE. Le jumeau garde cette table dans un fichier CSV à côté du programme
(`zone_apl_by_depcom.csv`) et la lit par une table de Logical English : *la
table zone_apl_by_depcom est chargée depuis zone_apl_by_depcom.csv, avec
première correspondance*. Comme dans le paquet, la dernière ligne donne la
zone 2 à toute commune que la table ne connaît pas.

### Les paramètres lus à une autre date

Une formule lit parfois ses paramètres à une autre date que la date du
calcul, par exemple au 31 décembre de l'année N-2 ou au dernier 1er juillet.
Le jumeau écrit alors des règles datées dont les bornes sont décalées
d'autant. Une date que la formule calcule elle-même n'est pas traduite.

## Différences de sens

Les différences qui valent pour tout paquet (les années couvertes par un
jumeau, les valeurs par défaut des booléens, les marges d'erreur des tests,
les arrondis de NumPy) sont décrites dans le [guide en
anglais](openfisca.md#differences-in-meaning). Pour OpenFisca-France, une
conséquence mérite d'être connue : un test qui donne un salaire annuel le
voit réparti sur douze mois par le moteur, puis additionné, et la somme
tombe un rien en dessous en virgule flottante (89 999,99999999999 € pour
90 000 €). Un impôt de 4 791,50 € s'arrondit alors à 4 791 € dans le moteur
et à 4 792 € dans le jumeau, qui compte juste. Les tests du paquet acceptent
ici un écart d'un euro (`absolute_error_margin: 1`) : le paquet les passe
avec l'un ou l'autre montant.

## Ce qui n'est pas traduit

Le traducteur laisse en bloc de résidu, avec le code Python et la raison,
une formule qui utilise par exemple :

- une fonction utilitaire du paquet qu'il ne sait pas lire, comme
  `apply_bareme` des fiches de paie (40 blocs de résidu de `cotisations_sociales`) ;
- un paramètre lu à une date que la formule calcule, ou un instant employé
  comme une valeur ;
- un paramètre que le paquet n'a plus, comme celui que lit la formule
  d'avant juin 2009 du montant forfaitaire du RSA (`rsa_socle`) ;
- une boucle sur une liste calculée.

Chaque réponse attendue qui dépend d'un bloc de résidu est en suspens : le
scénario la garde en commentaire avec le nom du bloc, et le registre la
compte à part. Traduisez le bloc à la main, ou avec le Contract Assistant,
et la réponse est de nouveau vérifiée.

## Retour vers OpenFisca

**Fichier ▸ Exporter vers un autre système… ▸ OpenFisca** écrit un module
Python pour OpenFisca-Core (voir le [guide en
anglais](openfisca.md#back-to-openfisca)). L'exportation refuse un programme
qui lit une valeur à une autre période, parce qu'un modèle à trois places
(un individu, une période, un montant) n'a pas de forme dans le module
exporté : le jumeau de l'exemple est refusé pour cette raison.

## Ce que les jumeaux vérifient

Les jumeaux d'OpenFisca-France ont été produits du 9 au 13 octobre 2026 à
partir du paquet installé, OpenFisca-France 176.1.2 sur OpenFisca-Core
44.7.1. Les paramètres y ont donc les valeurs que charge le moteur. Chaque
test du paquet a d'abord été rejoué sur le moteur, en double précision, par
le programme du traducteur (`of_oracle.py`, et non le lanceur de tests
d'OpenFisca) ; un test que ce programme ne reproduit pas est écarté. Là où
le moteur calcule une variable que le jumeau ne traduit pas, sa valeur est
énoncée dans le scénario.

L'unité est la *réponse attendue* : une valeur de sortie d'un cas de test.
Les chiffres sont ceux du registre de chaque jumeau (13 octobre 2026, le 12
pour le RSA) :

| Jumeau | Ce qu'il couvre | Réponses attendues en accord | En suspens |
|---|---|---|---|
| `impot_revenu` | l'impôt sur le revenu : parts, revenu brut global, revenu net imposable, revenu fiscal de référence, impôt, réductions et crédits | 2 286 sur 2 302 | 0 |
| `aides_logement` | les aides au logement (APL, ALF, ALS) : loyer plafond, charges, participation personnelle, montant | 50 sur 50 | 0 |
| `aides_logement_croise` | les mêmes règles, sur 36 situations écrites pour la comparaison avec Catala ; les valeurs attendues sont celles du moteur | 216 sur 216 | 0 |
| `prestations_familiales` | les allocations familiales, le complément familial, la PAJE, l'ASF | 55 sur 55 | 0 |
| `rsa` | le revenu de solidarité active (RSA) et la prime d'activité | 28 sur 28 | 12 |
| `cotisations_sociales` | les cotisations salariales et patronales, le salaire net | 4 sur 4 | 46 |

Pour l'impôt sur le revenu, les tests sont ceux du dossier
`tests/calculateur_impots/yaml` (des cas comparés au simulateur de
l'administration fiscale) et ceux de `tests/impot_revenu` : 434 cas, dont le
moteur reproduit 432, qui sont les 432 scénarios du jumeau. Par valeur
demandée :

| Valeur demandée | Accord | Désaccord |
|---|---|---|
| le nombre de parts (`nbptr`) | 363 | 0 |
| le revenu fiscal de référence (`rfr`) | 352 | 0 |
| le revenu brut global (`rbg`) | 321 | 0 |
| le revenu net imposable (`rni`) | 251 | 0 |
| l'impôt avant crédits (`iai`) | 293 | 3 |
| l'impôt restant à payer (`impot_revenu_restant_a_payer`) | 341 | 9 |
| les réductions d'impôt (`reductions`) | 141 | 2 |
| 28 autres valeurs (crédits et réductions un à un, décote, contribution exceptionnelle sur les hauts revenus…) | 224 | 2 |
| **total** | **2 286** | **16** |

Sur les 16 désaccords, 10 sont l'écart d'un euro décrit sous [Différences de
sens](#différences-de-sens), que les tests du paquet tolèrent. Les 6 autres
sont des cas où le jumeau ne donne pas de réponse : l'impôt restant à payer
dans cinq cas et un crédit d'impôt dans un.

Pour le RSA, les tests du paquet comptent 207 cas. Le jumeau en reprend 28,
dont les 28 réponses attendues sont en accord ; 12 autres réponses attendues
de ces cas sont en suspens, parce qu'elles dépendent de blocs de résidu (le
forfait logement de la prime d'activité, notamment). Les 179 autres cas sont
écartés, presque tous parce que le montant forfaitaire du RSA lit, dans sa
formule d'avant juin 2009, un paramètre que le paquet n'a plus.

Le petit exemple a été vérifié le 8 décembre 2026 : ses trois tests passent
sur OpenFisca-Core, et le jumeau donne les trois réponses attendues.

Le README du traducteur décrit les scripts, les environnements Python et
l'historique des travaux :
[`migration/openfisca/README.md`](../../../migration/openfisca/README.md).

## Deux formalisations des aides au logement comparées

Les aides au logement sont formalisées deux fois : dans OpenFisca-France, et
dans l'exemple `aides_logement` de `catala-examples`, écrit par l'équipe de
Catala (voir [Catala and Logical English](catala.md)). Le traducteur écrit les
deux en Français Logique, ce qui permet de poser les mêmes 36 situations aux
deux jumeaux : une personne seule ou un couple, avec 0, 1 ou 3 enfants,
locataire en zone 1, 2 ou 3, de 2022 à 2024, avec un loyer et des
ressources. Le contrôle compare cinq valeurs que les deux formalisations
nomment :

| Valeur | Les deux jumeaux d'accord | Désaccord |
|---|---|---|
| le loyer plafond | 36 | 0 |
| le forfait de charges | 36 | 0 |
| le taux de composition familiale | 36 | 0 |
| la participation minimale (P0) | 19 | 17 |
| la participation personnelle | 0 | 36 |

Tous les désaccords ont la même cause, qui est dans les sources : le
programme Catala arrondit au centime la participation minimale, et chacun des
deux termes de la participation personnelle avant de les additionner ;
OpenFisca-France 176.1.2 ne fait pas ces arrondis et arrondit le montant de
l'aide. Pour un couple avec trois enfants, en zone 2, avec un loyer de
450 € en février 2022, la participation minimale vaut 45,99265 € dans
OpenFisca-France et 45,99 € dans le programme Catala, et la participation
personnelle 402,1425 € et 402,14 €. Chaque jumeau donne la valeur de sa
source. Le contrôle ne compare pas le montant final de l'aide, et ne dit pas
laquelle des deux formalisations suit le texte sur ce point. Le rapport
complet est `migration/openfisca/runs/croise/report.md`.

## Les jumeaux publiés

`examples/migration/openfisca/miniature_fr/` contient le petit exemple de ce
guide, sous licence Apache-2.0, avec ses sources, son registre et le script
qui lance ses tests sur OpenFisca.

OpenFisca-France est publié sous la licence publique générale GNU Affero,
version 3 (AGPL-3.0). Un jumeau est une traduction du paquet : l'AGPL-3.0
s'y applique aussi. Ce dépôt est sous licence Apache 2.0 et ne peut pas la
porter ; aucun jumeau d'OpenFisca-France n'y est donc publié. Sur votre
installation, le traducteur les écrit dans un dossier privé, celui que
désigne le réglage `LE_PRIVATE_TWINS_DIR`, ou `build/private/`. Si vous
transmettez un jumeau, transmettez-le sous AGPL-3.0, avec les mentions du
paquet. Sur le service hébergé, les jumeaux mesurés ci-dessus font partie
des exemples privés, que seules voient les personnes titulaires de la
licence Contract Assistant ([Signing in, and what a licence
adds](../guide/accounts.md), en anglais).

## Voir aussi

- OpenFisca-France : [github.com/openfisca/openfisca-france](https://github.com/openfisca/openfisca-france)
- [OpenFisca, PolicyEngine and Logical English](openfisca.md), le guide
  général, en anglais
- [Introduction au Français Logique](../tutorials/intro-fr.md)
- [Catala and Logical English](catala.md), pour l'exemple des aides au
  logement de Catala

OpenFisca et OpenFisca-France sont les noms de leurs projets, qui n'ont pas
pris part à ce travail.

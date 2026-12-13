# OpenFisca-France et Français Logique

*Type : guide de migration · Public : développeurs d'OpenFisca-France · État : à jour (vérifié le 2026-12-08) · English: [OpenFisca, PolicyEngine and Logical English](openfisca.md)*

Ce guide s'adresse aux développeurs d'OpenFisca-France. Le traducteur lit
des fichiers du paquet (variables, `entities.py`, paramètres, tests YAML)
sans l'installer ni exécuter son code, et écrit un programme en Français
Logique, la forme française de Logical English : c'est le *jumeau* du code
lu. Chaque variable y devient une règle qui cite son libellé, chaque
paramètre des règles datées, et chaque test un *scénario*, c'est-à-dire les
faits d'un cas avec les valeurs que le test attend. Ce guide décrit ce qui
est propre à OpenFisca-France : les périodes, les rôles, les valeurs données
par un test. La table complète des correspondances, valable pour tout paquet
OpenFisca ou PolicyEngine, et la traduction inverse sont dans le [guide en
anglais](openfisca.md).

## Sommaire

- [En bref](#en-bref)
- [Un petit exemple](#un-petit-exemple)
- [Essayer](#essayer)
- [Ce qui est propre à OpenFisca-France](#ce-qui-est-propre-à-openfisca-france)
- [Différences de sens](#différences-de-sens)
- [Ce qui n'est pas traduit](#ce-qui-nest-pas-traduit)
- [Retour vers OpenFisca](#retour-vers-openfisca)
- [Ce qui a été vérifié](#ce-qui-a-été-vérifié)
- [Deux formalisations des aides au logement comparées](#deux-formalisations-des-aides-au-logement-comparées)
- [Les jumeaux publiés](#les-jumeaux-publiés)
- [Voir aussi](#voir-aussi)

Quelques mots de Logical English reviennent dans ce guide (ils sont définis,
en anglais, dans [les notions communes](index.md#the-ideas-you-will-meet)).
Un *modèle* (*template*) est la forme d'une phrase, avec des places pour les
valeurs : `le revenu activité d'*un individu* pour *une période* est *un
montant*`. Dans ce guide, le mot *modèle* ne désigne que cela ; le code
d'OpenFisca-France est appelé *le paquet*. Le *registre* (*ledger*) est la
liste de ce que chaque élément du paquet est devenu. Un *bloc de résidu* est
une formule que le traducteur n'a pas su écrire, gardée en Python dans le
programme avec sa raison. Une *réponse en suspens* (*pending answer*) est
une valeur attendue par un test que le jumeau ne vérifie pas encore, parce
qu'elle dépend d'un bloc de résidu.

## En bref

| | |
|---|---|
| Lit | des fichiers de variables (`.py`), avec l'`entities.py` d'OpenFisca-France, le dossier `parameters/` et des tests YAML, dans une archive zip. Le traducteur reconnaît OpenFisca-France à son entité `foyer_fiscal` |
| Écrit | un programme en Français Logique, son registre, et les fichiers lus dans `sources/` |
| Nécessite | Python 3 et PyYAML sur le serveur ; ni OpenFisca ni le paquet |
| Vérifié par | le moteur d'OpenFisca-France 176.1.2 (OpenFisca-Core 44.7.1) sur les tests du paquet, en octobre 2026 |
| Résultat | sur les réponses attendues que les jumeaux vérifient, 2 639 sur 2 655 sont en accord avec le moteur, dont 2 286 sur 2 302 pour l'impôt sur le revenu ; beaucoup de cas de test ne sont pas vérifiés. Voir [Ce qui a été vérifié](#ce-qui-a-été-vérifié) |
| Jumeaux publiés | le petit exemple seulement, dans `examples/migration/openfisca/miniature_fr/` |
| Licence | celle du petit exemple : Apache-2.0. Les jumeaux d'OpenFisca-France ne sont pas publiés (voir [Les jumeaux publiés](#les-jumeaux-publiés)) |

## Un petit exemple

L'exemple est un petit paquet que nous avons écrit pour ce guide, dans le
style d'OpenFisca-France ; il n'en est pas tiré. Il définit une *prime de
rentrée* imaginaire, versée au foyer fiscal : un montant par personne à
charge de moins de 18 ans, si les revenus d'activité des déclarants, deux
ans plus tôt, ne dépassent pas un plafond. Il réunit les trois traits qui
font l'objet de ce guide : une période (l'année N-2), des rôles (déclarant,
personne à charge) et un paramètre daté. Les variables :

<!-- from: examples/migration/openfisca/miniature_fr/sources/prime_rentree.py -->
```python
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
```

Le montant par enfant change le 1er août 2025 ; le plafond ne change pas :

<!-- from: examples/migration/openfisca/miniature_fr/sources/parameters/montant_prime_rentree.yaml -->
```yaml
# Écrit par Logical Contracts pour illustrer le format d'OpenFisca-France. Apache-2.0.
description: Montant de la prime de rentrée par enfant à charge de moins de 18 ans
metadata:
  unit: currency-EUR
values:
  2024-08-01:
    value: 400
  2025-08-01:
    value: 410
```

<!-- from: examples/migration/openfisca/miniature_fr/sources/parameters/plafond_prime_rentree.yaml -->
```yaml
# Écrit par Logical Contracts pour illustrer le format d'OpenFisca-France. Apache-2.0.
description: Plafond des ressources de l'année N-2 pour la prime de rentrée
metadata:
  unit: currency-EUR
values:
  2024-08-01:
    value: 30000
```

Pour que l'exemple soit autonome, il apporte ses entités : celles
d'OpenFisca-France et leurs rôles, réduits au nécessaire.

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

Trois tests : un parent seul en 2024 ; un couple sous le plafond en 2025,
dont un enfant a dépassé la limite d'âge ; le même couple au-dessus du
plafond.

<!-- from: examples/migration/openfisca/miniature_fr/sources/tests/prime_rentree.yaml -->
```yaml
# Écrit par Logical Contracts pour illustrer le format d'OpenFisca-France. Apache-2.0.
- name: Un parent seul avec un enfant à charge, en septembre 2024
  period: 2024-09
  input:
    individus:
      parent1:
        age: 35
        revenu_activite:
          2022: 21000
      enfant1:
        age: 9
    foyers_fiscaux:
      foyer_fiscal_1:
        declarants: [parent1]
        personnes_a_charge: [enfant1]
  output:
    prime_rentree: 400

- name: Un couple avec deux enfants à charge, dont un de 19 ans, en septembre 2025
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
    foyers_fiscaux:
      foyer_fiscal_1:
        declarants: [parent1, parent2]
        personnes_a_charge: [enfant1, enfant2]
  output:
    prime_rentree: 410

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
    foyers_fiscaux:
      foyer_fiscal_1:
        declarants: [parent1, parent2]
        personnes_a_charge: [enfant1, enfant2]
  output:
    prime_rentree: 0
```

Ouvert dans Logical English, le dossier devient le jumeau suivant. Les onze
premières lignes (un commentaire d'en-tête et un avertissement) sont omises,
ainsi que les deux premiers scénarios, de même forme que le troisième :

<!-- from: examples/migration/openfisca/miniature_fr/prime_rentree.le lines 12-136 -->
```le
la langue cible est: prolog.

les modèles sont:
    la période de calcul est *une période*; élément de scénario.
    *une période* est *un nombre* années avant *une période*; élément de scénario.
    la date de calcul est *une date*; élément de scénario.
    *un individu* est membre d'*un foyer fiscal*; élément de scénario.
    *un individu* est declarant dans le foyer fiscal; élément de scénario.
    *un individu* est personne à charge dans le foyer fiscal; élément de scénario.
    le revenu activité d'*un individu* pour *une période* est *un montant*; élément de scénario.
    l'âge d'*un individu* est *un nombre*; mémorisable.
    le montant prime rentrée est *un nombre*.
    le plafond prime rentrée est *un nombre*.
    *un individu* remplit la condition âge moins de 18; mémorisable.
    la contribution du membre pour prime rentrée d'*un individu* est *un montant*; mémorisable.
    la contribution du membre pour prime rentrée 2 d'*un individu* est *un montant*; mémorisable.
    la contribution du membre pour prime rentrée 3 d'*un individu* est *un montant*; mémorisable.
    la contribution du membre pour prime rentrée 4 d'*un individu* est *un montant*; mémorisable.
    la prime rentrée d'*un foyer fiscal* est *un montant*; mémorisable.
    l'âge donné d'*un individu* est *un nombre*; élément de scénario.

la base de connaissances of_prime_rentree comprend:


% prime_rentree (an upload of openfisca-france) — of:prime_rentree
le texte de "une personne qui a le rôle declarant dans le groupe foyer_fiscal (les listes declarants: des tests)" est à "sources/of/prime_rentree.yaml".

le texte de "une personne qui a le rôle personne_a_charge dans le groupe foyer_fiscal (les listes personnes_a_charge: des tests)" est à "sources/of/prime_rentree.yaml".

le texte de "Revenus d'activité de l'année" est à "sources/of/prime_rentree.yaml".

le texte de "Âge de l'individu — la valeur par défaut du paquet, quand le cas n'en donne pas" est à "sources/of/prime_rentree.yaml".

le texte de "Montant de la prime de rentrée par enfant à charge de moins de 18 ans" est à "sources/of/prime_rentree.yaml".

le texte de "Plafond des ressources de l'année N-2 pour la prime de rentrée" est à "sources/of/prime_rentree.yaml".

le texte de "chaque membre : age < 18" est à "sources/of/prime_rentree.yaml".

le texte de "chaque membre : at_period(revenu_activite, years_before(period, 2))" est à "sources/of/prime_rentree.yaml".

le texte de "chaque membre : (if is_declarant_in_foyer_fiscal: contribution_du_membre_pour_prime_rentree else: 0)" est à "sources/of/prime_rentree.yaml".

le texte de "chaque membre : (if age_moins_de_18: montant_prime_rentree else: 0)" est à "sources/of/prime_rentree.yaml".

le texte de "chaque membre : (if is_personne_a_charge_in_foyer_fiscal: contribution_du_membre_pour_prime_rentree_3 else: 0)" est à "sources/of/prime_rentree.yaml".

le texte de "Prime de rentrée : un montant par personne à charge de moins de 18 ans, sous plafond de ressources" est à "sources/of/prime_rentree.yaml".

règle age avec pour source "Âge de l'individu — la valeur par défaut du paquet, quand le cas n'en donne pas":
l'âge d'un individu est un nombre N si
    l'âge donné de l'individu est N
    sinon l'individu est un individu
    et N = 0.

règle montant_prime_rentree avec pour source "Montant de la prime de rentrée par enfant à charge de moins de 18 ans":
le montant prime rentrée est 400 si
    la date de calcul est une date D
    et 2024-08-01 <= D
    et D <= 2025-07-31.

règle montant_prime_rentree avec pour source "Montant de la prime de rentrée par enfant à charge de moins de 18 ans":
le montant prime rentrée est 410 si
    la date de calcul est une date D
    et 2025-08-01 <= D.

règle plafond_prime_rentree avec pour source "Plafond des ressources de l'année N-2 pour la prime de rentrée":
le plafond prime rentrée est 30000 si
    la date de calcul est une date D
    et 2024-08-01 <= D.

règle age_moins_de_18 avec pour source "chaque membre : age < 18":
un individu remplit la condition âge moins de 18 si
    l'âge de l'individu est un nombre N
    et N < 18.

règle contribution_du_membre_pour_prime_rentree avec pour source "chaque membre : at_period(revenu_activite, years_before(period, 2))":
la contribution du membre pour prime rentrée d'un individu est un montant si
    la période de calcul est une période
    et une deuxième période est 2 années avant la période
    et le revenu activité de l'individu pour la deuxième période est le montant.

règle contribution_du_membre_pour_prime_rentree_2 avec pour source "chaque membre : (if is_declarant_in_foyer_fiscal: contribution_du_membre_pour_prime_rentree else: 0)":
la contribution du membre pour prime rentrée 2 d'un individu est un montant M si
    l'individu est declarant dans le foyer fiscal
    et la contribution du membre pour prime rentrée de l'individu est M
    sinon l'individu est un individu
    et M = 0.

règle contribution_du_membre_pour_prime_rentree_3 avec pour source "chaque membre : (if age_moins_de_18: montant_prime_rentree else: 0)":
la contribution du membre pour prime rentrée 3 d'un individu est un montant M si
    l'individu remplit la condition âge moins de 18
    et le montant prime rentrée est M
    sinon l'individu est un individu
    et M = 0.

règle contribution_du_membre_pour_prime_rentree_4 avec pour source "chaque membre : (if is_personne_a_charge_in_foyer_fiscal: contribution_du_membre_pour_prime_rentree_3 else: 0)":
la contribution du membre pour prime rentrée 4 d'un individu est un montant M si
    l'individu est personne à charge dans le foyer fiscal
    et la contribution du membre pour prime rentrée 3 de l'individu est M
    sinon l'individu est un individu
    et M = 0.

règle prime_rentree avec pour source "Prime de rentrée : un montant par personne à charge de moins de 18 ans, sous plafond de ressources":
la prime rentrée d'un foyer fiscal est un montant M si
    le foyer fiscal est un foyer_fiscal
    et un nombre K est la somme de chaque N tel que
        un individu est membre du foyer fiscal
        et la contribution du membre pour prime rentrée 2 de l'individu est un montant N
    et le plafond prime rentrée est un nombre P
    et K <= P
    et M est la somme de chaque Q tel que
        un deuxième individu est membre du foyer fiscal
        et la contribution du membre pour prime rentrée 4 du deuxième individu est un montant Q
    sinon le foyer fiscal est un foyer_fiscal
    et M = 0.

% Le jumeau ne garde que les valeurs des paramètres du 2024-01-01 au 2025-12-31 : un cas daté d'un autre jour est refusé.
il ne doit pas être vrai que
    la date de calcul est une date D
    et D < 2024-01-01.

il ne doit pas être vrai que
    la date de calcul est une date D
    et 2025-12-31 < D.
```

<!-- from: examples/migration/openfisca/miniature_fr/prime_rentree.le lines 182-210 -->
```le
scénario Le_même_couple_au_dessus_du_plafond_en_septembre_2025 est, comme indiqué dans "sources/of/prime_rentree.test.yaml" à cas 3:
    foyer_fiscal_1 est un foyer_fiscal.
    la date de calcul est 2025-09-01.
    la période de calcul est 2025-09.
    2023-09 est 2 années avant 2025-09.
    individu_1 est un individu.
    individu_1 est membre de foyer_fiscal_1.
    le revenu activité d'individu_1 pour "2023" est 24000.
    le revenu activité d'individu_1 pour 2023-09 est 24000.
    l'âge donné d'individu_1 est 41.
    individu_1 est declarant dans le foyer fiscal.
    individu_2 est un individu.
    individu_2 est membre de foyer_fiscal_1.
    le revenu activité d'individu_2 pour "2023" est 9000.
    le revenu activité d'individu_2 pour 2023-09 est 9000.
    l'âge donné d'individu_2 est 39.
    individu_2 est declarant dans le foyer fiscal.
    individu_3 est un individu.
    individu_3 est membre de foyer_fiscal_1.
    l'âge donné d'individu_3 est 12.
    individu_3 est personne à charge dans le foyer fiscal.
    individu_4 est un individu.
    individu_4 est membre de foyer_fiscal_1.
    l'âge donné d'individu_4 est 19.
    individu_4 est personne à charge dans le foyer fiscal.
    q_prime_rentree attend les réponses ["la prime rentrée de foyer_fiscal_1 est 0"].

requête q_prime_rentree est:
    la prime rentrée de quel foyer fiscal est quel montant.
```

Ce que le traducteur a fait de chaque partie :

1. `les modèles sont:` déclare un modèle par variable et par paramètre, plus
   ceux des faits que le scénario énonce (l'appartenance au foyer fiscal,
   les rôles, les périodes). `; élément de scénario` marque une valeur que
   seul un scénario donne ; `; mémorisable` demande à Logical English de
   garder chaque réponse une fois calculée.
2. Une majuscule seule (`D`, `M`, `N`) est une variable logique, et un nom
   précédé de *un*, *une*, *un deuxième*, *une deuxième* en introduit une
   nouvelle : *une deuxième période* est une autre période que *la période*
   déjà nommée, pas « la deuxième ».
3. `revenu_activite` est lu deux ans avant la période du calcul : son modèle
   a une place pour la période, et la règle
   `contribution_du_membre_pour_prime_rentree` lit la valeur à la période
   qui est « 2 années avant » la période de calcul. Le scénario énonce la
   valeur deux fois : à la clé que donne le test (`pour "2023"`), et à la
   période que lit la formule (`pour 2023-09`, voir [Les
   périodes](#les-périodes)).
4. Chaque `foyer_fiscal.sum(…, role = …)` devient une somme sur les membres
   du foyer, où la part d'un membre qui n'a pas le rôle vaut 0 (les règles
   `…_2` et `…_4`). `(age < 18) * montant` devient une règle par membre
   (`…_3`) : le montant si la condition est remplie, 0 sinon.
5. Dans la règle `prime_rentree`, `sinon` sépare deux cas, au niveau
   d'indentation où il est écrit : le montant si les ressources ne dépassent
   pas le plafond, 0 sinon.
6. Chaque paramètre devient une règle par valeur datée, qui teste `la date de
   calcul` : le premier jour de la période du test, l'instant où
   `parameters(period)` lit ses valeurs.
7. `age` n'a pas de formule : le jumeau lit la valeur que donne le test
   (`l'âge donné`), et sinon la valeur par défaut, 0.
8. Les deux phrases `il ne doit pas être vrai que` sont des *contraintes
   d'intégrité* : le jumeau ne garde les paramètres que pour les années de
   ses tests, et refuse un cas daté d'une autre année.

Les mots des phrases viennent des noms des variables et des rôles. Un
accent est rétabli quand les libellés du paquet l'écrivent (*âge*,
*rentrée*), et pas autrement : d'où *declarant*.

La requête `q_prime_rentree` donne, pour le scénario du couple sous le
plafond, *la prime rentrée de foyer_fiscal_1 est 410*. Son explication, que
l'éditeur présente en arbre, se lit ainsi une fois mise à plat (en abrégé :
seules les lignes d'un déclarant et des deux enfants sont gardées) :

```
la prime rentrée de foyer fiscal 1 est 410   (règle prime_rentree)
    27000 est la somme de chaque N tel qu'un individu est membre de foyer fiscal 1 et la contribution du membre pour prime rentrée 2 d'un individu est N
        la contribution du membre pour prime rentrée 2 d'individu 1 est 18000   (règle contribution_du_membre_pour_prime_rentree_2)
            individu 1 est declarant dans le foyer fiscal, comme indiqué dans "sources/of/prime_rentree.test.yaml" à cas 2
            la contribution du membre pour prime rentrée d'individu 1 est 18000   (règle contribution_du_membre_pour_prime_rentree)
                la période de calcul est 2025-9, comme indiqué dans "sources/of/prime_rentree.test.yaml" à cas 2
                2023-9 est 2 années avant 2025-9, comme indiqué dans "sources/of/prime_rentree.test.yaml" à cas 2
                le revenu activité d'individu 1 pour 2023-9 est 18000, comme indiqué dans "sources/of/prime_rentree.test.yaml" à cas 2
    le plafond prime rentrée est 30000   (règle plafond_prime_rentree)
        la date de calcul est 2025-09-01, comme indiqué dans "sources/of/prime_rentree.test.yaml" à cas 2
        2024-08-01 est antérieur ou égal à 2025-09-01
    27000 est inférieur ou égal à 30000
    410 est la somme de chaque Q tel qu'un individu est membre de foyer fiscal 1 et la contribution du membre pour prime rentrée 4 d'un individu est Q
        la contribution du membre pour prime rentrée 4 d'individu 3 est 410   (règle contribution_du_membre_pour_prime_rentree_4)
            individu 3 est personne à charge dans le foyer fiscal, comme indiqué dans "sources/of/prime_rentree.test.yaml" à cas 2
            la contribution du membre pour prime rentrée 3 d'individu 3 est 410   (règle contribution_du_membre_pour_prime_rentree_3)
                individu 3 remplit la condition âge moins de 18   (règle age_moins_de_18)
                    l'âge d'individu 3 est 12   (règle age)
                    12 est inférieur à 18
                le montant prime rentrée est 410   (règle montant_prime_rentree)
                    la date de calcul est 2025-09-01, comme indiqué dans "sources/of/prime_rentree.test.yaml" à cas 2
                    2025-08-01 est antérieur ou égal à 2025-09-01
        la contribution du membre pour prime rentrée 4 d'individu 4 est 0   (règle contribution_du_membre_pour_prime_rentree_4)
            individu 4 est personne à charge dans le foyer fiscal, comme indiqué dans "sources/of/prime_rentree.test.yaml" à cas 2
            la contribution du membre pour prime rentrée 3 d'individu 4 est 0   (règle contribution_du_membre_pour_prime_rentree_3)
                il n'est pas vrai qu'individu 4 remplit la condition âge moins de 18 et le montant prime rentrée est 0
                    individu 4 remplit la condition âge moins de 18
                        l'âge d'individu 4 est 19
                        19 est inférieur à 18
                0 = 0
```

Sous « il n'est pas vrai que », l'explication montre la preuve qui échoue :
l'individu 4 a 19 ans. Une explication écrit les noms avec des espaces à la
place des tirets bas (`foyer fiscal 1`) et un mois sans son zéro initial
(`2025-9`). Dans le scénario du même couple au-dessus du plafond, les
ressources de 2023 font 33 000 € et la réponse est 0 : c'est le test qui
montre que le jumeau lit bien les revenus de 2023, et non ceux de 2025.

## Essayer

Pour ouvrir l'exemple, suivez
[`https://le2.logicalcontracts.com/editor/index.html?example=migration/openfisca/miniature_fr/prime_rentree`](https://le2.logicalcontracts.com/editor/index.html?example=migration/openfisca/miniature_fr/prime_rentree),
ou choisissez **Fichier ▸ Ouvrir un exemple du serveur...** puis
`migration/openfisca/miniature_fr/prime_rentree`, et passez à l'étape 4. Un
jumeau publié s'ouvre sans traducteur. Pour traduire vos propres fichiers, il
faut le traducteur, que le service hébergé ouvre à toute personne connectée.

1. Réunissez dans une archive zip les fichiers de variables, l'`entities.py`
   d'OpenFisca-France, le dossier `parameters/` et les tests YAML. Le
   traducteur ne suit pas les imports : un fichier qui commence par `from
   openfisca_france.model.base import *` se lit comme un autre.
2. Choisissez **Fichier ▸ Ouvrir...** (ou **Fichier ▸ Importer depuis un
   autre système…**), puis l'archive.
3. Lisez la note qui s'ouvre avec le jumeau. Pour l'exemple, elle commence
   par « prime_rentree: 3 variables (1 translated, 0 residue, 2 inputs), 2
   parameters, 3 test cases » et compte les cas de test qui passent.
4. Dans les listes **Scénario** et **Requête** au-dessus du programme,
   choisissez un scénario et une requête, puis cliquez sur **Requête** (voir
   [le guide de l'éditeur](../guide/editor.md#running-queries)).
5. Cliquez sur une réponse pour ouvrir son explication.
6. Choisissez **Fichier ▸ Afficher l'original…** pour voir les fichiers
   Python et YAML à côté du jumeau, ou **Fichier ▸ Afficher le registre…**
   pour voir ce qu'est devenue chaque variable.

Les noms de menus sont écrits comme l'éditeur les écrit. Sur votre propre
installation, les scénarios de l'exemple se lancent depuis la racine du
dépôt LE2 :

```sh
swipl -g "use_module(le_kbs), runTestsFor('examples/migration/openfisca/miniature_fr/prime_rentree.le', R), print_test_result(R), halt."
```

et ses tests YAML, sur le moteur d'OpenFisca :

```sh
pip install openfisca-core
cd examples/migration/openfisca/miniature_fr
python3 check_with_openfisca.py sources
```

L'exemple n'est pas un paquet installable : le script construit le système
socio-fiscal à partir de `sources/entities.py`, y ajoute les variables et les
paramètres, puis appelle `run_tests`, la fonction d'OpenFisca qui sert à
`openfisca test`. Le 8 décembre 2026, les trois tests passaient sur
OpenFisca-Core 46.1.1 comme sur 44.7.1, la version qu'utilise
OpenFisca-France 176.1.2 ; le paquet openfisca-france n'est pas nécessaire.
La commande qui refait la traduction est dans le
[README](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/examples/migration/openfisca/miniature_fr/README.md) de
l'exemple.

## Ce qui est propre à OpenFisca-France

La table générale est dans le [guide en
anglais](openfisca.md#how-openfisca-maps-to-logical-english). S'y ajoutent,
pour OpenFisca-France :

| OpenFisca-France | Français Logique |
|---|---|
| les entités `individu`, `famille`, `foyer_fiscal`, `menage` | la première place de chaque modèle : `*un individu*`, `*une famille*`, `*un foyer fiscal*`, `*un ménage*` |
| les rôles (`parents`, `enfants`, `declarants`, `personnes_a_charge`) | des faits du scénario : `individu_1 est declarant dans le foyer fiscal`. Dans OpenFisca, un individu appartient à un seul groupe de chaque entité ; le rôle est celui qu'il tient dans ce groupe |
| les sous-rôles `demandeur`, `conjoint`, `declarant_principal` | la place dans la liste du test : le premier parent est le demandeur, le second le conjoint |
| `famille.demandeur('x', period)` | la valeur du seul membre qui a ce rôle |
| `individu.foyer_fiscal('x', period)` | la valeur du foyer fiscal dont l'individu est membre |
| `period.n_2`, `period.last_year`, `period.last_month`, `period.last_3_months` | une place pour la période dans le modèle de la variable lue, et des faits qui relient les périodes |
| un test sans liste d'individus ni de groupes | une seule personne, qui tient dans chaque groupe le premier rôle, comme OpenFisca construit le cas |
| une variable calculée dont le test donne la valeur | la valeur donnée d'abord (`le rfr donné`), la règle sinon |
| une valeur par défaut `True` (une condition remplie par défaut) | la phrase contraire, avec les mots négatifs du français : `l'individu remplit la condition non rempli obligation scolaire` |
| une table par commune (la zone des aides au logement, par code INSEE) | un fichier CSV à côté du programme, lu par une table de Logical English |
| un barème à taux marginaux et son `calc` (le barème de l'impôt sur le revenu, les cotisations) | une table de décision avec toutes les correspondances, une ligne par tranche et par date (`seuil`, `plafond`, `en vigueur`, `taux`), et une somme : pour chaque ligne en vigueur à la date de calcul, le taux fois la part de la base entre le seuil et le plafond (multipliés par le facteur, le plafond de la sécurité sociale, quand `calc` en a un). Depuis le 13 décembre 2026 ; avant, chaque tranche était écrite à part |
| les références d'un paramètre datées (`reference: 2018-01-01: {title: …, href: …}`) | la source de la règle est le titre de la plus récente (`Article 197, I.3. du Code général des impôts`), et son adresse un `est publié à` (depuis le 12 décembre 2026 ; avant, le chemin du paramètre). Dans le jumeau de l'impôt sur le revenu, 202 documents ont ainsi leur adresse |

### Les périodes

Une prestation française lit souvent une valeur d'une autre période : les
ressources de l'année N-2, le mois précédent, les trois mois qui précèdent
la demande. Seule une variable lue à une autre période reçoit une place pour
la période ; les autres sont lues à la période du cas. Le jumeau nomme une
période par son texte : `2024` pour une année, `2024-03` pour un mois,
`2023-12_3m` pour les trois mois qui commencent en décembre 2023 (le
`month:2023-12:3` d'OpenFisca). Chaque scénario dit comment ses périodes se
suivent : `2023-09 est 2 années avant 2025-09`, `2024-01 est un mois de
2023-12_3m`.

Pour OpenFisca, `period.n_2` d'un mois est l'année N-2 tout entière ; le
jumeau la nomme par le mois correspondant (`2023-09`). Une valeur annuelle
qu'un test donne pour 2023 est donc énoncée aussi pour `2023-09`, sauf si le
test donne une valeur propre à ce mois.

Une formule lit parfois ses paramètres à une autre date que la date du
calcul, par exemple au 31 décembre de l'année N-2 ou au dernier 1er juillet.
Le jumeau écrit alors des règles datées dont les bornes sont décalées
d'autant. Une date que la formule calcule elle-même n'est pas traduite.

## Différences de sens

Les différences qui valent pour tout paquet sont décrites dans le [guide en
anglais](openfisca.md#differences-in-meaning) : les années couvertes par un
jumeau, les valeurs par défaut des booléens, les marges d'erreur des tests,
les arrondis de NumPy. L'une d'elles se voit souvent dans OpenFisca-France.
Un test qui donne un salaire annuel le voit réparti sur douze mois par le
moteur (`set_input_divide_by_period`), puis additionné, et la somme tombe un
rien en dessous en virgule flottante : 89 999,99999999999 € pour 90 000 €,
mesuré sur le moteur réglé en double précision, comme pour toutes les
vérifications de ce guide. Un impôt de 4 791,50 € s'arrondit alors à 4 791 €
dans le moteur et à 4 792 € dans le jumeau, dont la somme tombe juste. Les
tests du paquet acceptent ici un écart d'un euro (`absolute_error_margin:
1`) : le paquet les passe avec l'un ou l'autre montant.

## Ce qui n'est pas traduit

Le traducteur laisse en bloc de résidu, avec le code Python et la raison,
une formule qui utilise par exemple :

- une fonction utilitaire du paquet qu'il ne sait pas lire, comme
  `apply_bareme` des fiches de paie (40 blocs de résidu de `cotisations_sociales`) ;
- un paramètre lu à une date que la formule calcule, ou un instant employé
  comme une valeur ;
- un paramètre que le paquet n'a pas (voir le RSA ci-dessous) ;
- une boucle sur une liste calculée.

Si l'une des formules datées d'une variable est en résidu, la variable
entière l'est. Chaque réponse attendue qui dépend d'un bloc de résidu est en
suspens : le scénario la garde en commentaire avec le nom du bloc, et le
registre la compte à part. Un cas de test dont toutes les réponses attendues
sont en suspens est retiré du jumeau. Traduisez le bloc à la main, ou avec
le Contract Assistant, et les réponses sont de nouveau vérifiées.

## Retour vers OpenFisca

**Fichier ▸ Exporter vers un autre système… ▸ OpenFisca** écrit un module
Python pour OpenFisca-Core (voir le [guide en
anglais](openfisca.md#back-to-openfisca)). L'exportation refuse un programme
qui lit une valeur à une autre période, parce qu'un modèle à trois places
(un individu, une période, un montant) n'a pas de forme dans le module
exporté : le jumeau de l'exemple est refusé pour cette raison.

## Ce qui a été vérifié

Les jumeaux d'OpenFisca-France ont été produits du 9 au 13 octobre 2026 à
partir du paquet installé, OpenFisca-France 176.1.2 sur OpenFisca-Core
44.7.1. Les paramètres y ont donc les valeurs que charge le moteur. Chaque
test du paquet a d'abord été rejoué sur le moteur, réglé en double
précision, par le programme du traducteur (`of_oracle.py`, et non le lanceur
de tests d'OpenFisca), qui construit chaque cas avec `SimulationBuilder`. Là
où le moteur calcule une variable que le jumeau ne traduit pas, sa valeur
est énoncée dans le scénario.

L'unité est la *réponse attendue* : une valeur de sortie d'un cas de test.
Un cas de test du paquet peut être perdu à trois endroits, que le tableau
compte (registres du 12 décembre 2026) :

| Jumeau | Ce qu'il couvre | Cas dans les tests | Reproduits par le moteur | Scénarios du jumeau | Réponses attendues en accord | En suspens |
|---|---|---|---|---|---|---|
| `impot_revenu` | l'impôt sur le revenu : parts, revenus, revenu fiscal de référence, impôt, réductions et crédits | 434 | 432 | 432 | 2 290 sur 2 302 | 0 |
| `aides_logement` | les aides au logement (APL, ALF, ALS) | 53 | 50 | 41 | 50 sur 50 | 0 |
| `aides_logement_croise` | les mêmes règles, sur 36 situations écrites pour la comparaison avec Catala, avec les valeurs du moteur pour réponses attendues | 36 | 36 | 36 | 216 sur 216 | 0 |
| `prestations_familiales` | les allocations familiales, le complément familial, la PAJE, l'ASF | 113 | 71 | 54 | 55 sur 55 | 0 |
| `rsa` | le revenu de solidarité active (RSA) et la prime d'activité | 207 | 157 | 102 | 117 sur 117 | 24 |
| `cotisations_sociales` | les cotisations salariales et patronales, le salaire net | 9 | 1 | 1 | 4 sur 4 | 46 |

1. *Non reproduits par le moteur.* Presque tous attendent une valeur à une
   marge près (`absolute_error_margin: 0.005`, par exemple), alors que le
   moteur donne une valeur qui n'est pas un nombre entier de centimes : le
   jumeau devrait la retrouver exactement, et le cas est écarté avec sa
   raison. Un cas écarté ici n'est pas un test que le paquet échoue.
2. *Non repris dans le jumeau.* Un cas dont toutes les réponses attendues
   dépendent d'un bloc de résidu est retiré.
3. *En suspens.* Dans les scénarios gardés, les réponses attendues qui
   dépendent d'un bloc de résidu sont en commentaire, comptées ni comme des
   accords ni comme des écarts.

Pour l'impôt sur le revenu, les tests sont ceux de
`tests/calculateur_impots/yaml` (des cas comparés au simulateur de
l'administration fiscale) et de `tests/impot_revenu`. Par valeur demandée :

| Valeur demandée | Accord | Désaccord |
|---|---|---|
| le nombre de parts (`nbptr`) | 363 | 0 |
| le revenu fiscal de référence (`rfr`) | 352 | 0 |
| le revenu brut global (`rbg`) | 321 | 0 |
| le revenu net imposable (`rni`) | 251 | 0 |
| l'impôt avant crédits (`iai`) | 293 | 3 |
| l'impôt restant à payer (`impot_revenu_restant_a_payer`) | 344 | 6 |
| les réductions d'impôt (`reductions`) | 141 | 2 |
| 28 autres valeurs (crédits et réductions un à un, décote, contribution exceptionnelle sur les hauts revenus…) | 225 | 1 |
| **total** | **2 290** | **12** |

Sur les 12 désaccords, 10 sont l'écart d'un euro décrit sous [Différences de
sens](#différences-de-sens), que les tests du paquet tolèrent. Dans les 2
autres, le jumeau ne donne pas l'impôt restant à payer (deux cas de
cotisations syndicales avant 2012).

Pour le RSA, 55 des 157 cas reproduits sont retirés du jumeau, et 24
réponses attendues restent en suspens : elles dépendent des 8 blocs de
résidu du jumeau. Pour les cotisations
sociales, 4 réponses attendues sont vérifiées sur 50 : les 46 autres
attendent la traduction d'`apply_bareme`.

Le petit exemple a été vérifié le 8 décembre 2026 : ses trois tests passent
sur OpenFisca-Core, et le jumeau donne les trois réponses attendues.

Le README du traducteur décrit les scripts, les environnements Python et
l'historique des travaux :
[`migration/openfisca/README.md`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/migration/openfisca/README.md).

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
adds](../guide/accounts.md)).

## Voir aussi

- OpenFisca-France : [github.com/openfisca/openfisca-france](https://github.com/openfisca/openfisca-france)
- [OpenFisca, PolicyEngine and Logical English](openfisca.md), le guide
  général
- [Introduction au Français Logique](../tutorials/intro-fr.md)
- [Catala and Logical English](catala.md), pour l'exemple des aides au
  logement de Catala

Les projets OpenFisca et OpenFisca-France n'ont pas pris part à ce travail
et ne l'approuvent pas formellement.

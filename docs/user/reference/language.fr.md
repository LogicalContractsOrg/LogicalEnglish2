# Référence du Français Logique

*Type : référence · Public : utilisateurs, développeurs, assistants (lue en entier par les fonctions qui utilisent un modèle de langage) · État : à jour (vérifié le 2026-12-20)*

Ce document décrit les constructions de Logical English (LE) dans sa version
française, le **Français Logique**. Une construction est une forme de phrase ou de
section de la langue. La liste est celle des constructions que `le_grammar.pl`, la
partie du logiciel qui lit un programme LE, accepte en français, avec les mots de
`i18n/keywords.csv` (les mots-clés) et de `i18n/system_templates.csv` (les modèles du
système). Un programme déclare sa langue dans sa **première phrase** :
`la langue cible est : prolog.`

Le Français Logique a le statut de *pilote* (`i18n/languages.csv`) : il couvre toute
la langue, et les suites de tests du système exécutent régulièrement des programmes
écrits en français (les jumeaux des programmes Catala de `examples/migration/catala/`
et l'exemple réglementaire `examples/regulatory/fr_reglement_ia/`). Quelques
constructions ne fonctionnent pas encore en français ; chaque section concernée le dit
en une phrase, sous la forme « Pas encore disponible en Français Logique : … ». Ce sont
les ressources écrites dans une autre langue, dont les
bibliothèques et les ontologies (§14, §14.2, §14.6, §17.8), et le commentaire `#` placé avant la première phrase
(§10).

Les sections de ce document portent les mêmes numéros que celles de la référence
anglaise, [language.md](language.md) : un renvoi « § » d'un message du vérificateur
vaut pour les deux. Ce qui est propre au français (élisions, contractions, accord des
mots fixes, négation, nombres, dates, articles dans les noms) est réuni à la fin, au
§18, qui n'a pas d'équivalent en anglais. Les exemples ont été vérifiés par le
système : chaque programme complet se charge sans erreur, et les réponses indiquées
sont celles qu'il donne. Le tutoriel correspondant est
l'[introduction au Français Logique](../tutorials/intro-fr.md) ; le
[glossaire](glossary.md) (en anglais) donne la définition de chaque terme.

**Vocabulaire.** Ce document emploie *modèle* pour *template*, *trou* pour *place*
(l'emplacement entre astérisques d'un modèle ; en logique, un *argument*), *requête*
pour *query*, *scénario* pour *scenario*, *base de connaissances* pour *knowledge
base*, *inconnue* pour *unknown* (une phrase dont une réponse dépend sans que le
programme la prouve), *jugement* pour *judgment*, *vérificateur* pour *verifier* (la
partie du système qui contrôle un programme à chaque chargement).

## Sommaire
- [1. Sections du document](#1-sections-du-document)
- [2. Modèles](#2-modèles)
  - [2.1 Ajouts aux modèles (après `;`)](#21-ajouts-aux-modèles-après-)
    - [2.1.1 `; opposé : <modèle>`](#211--opposé--modèle)
    - [2.1.2 `; synonyme <modèle>`](#212--synonyme-modèle)
    - [2.1.3 `; prépositionnel`](#213--prépositionnel)
    - [2.1.4 `; supposable`](#214--supposable)
    - [2.1.5 `; indéfini`](#215--indéfini)
    - [2.1.6 `; jugé`](#216--jugé)
    - [2.1.7 `; mémorisable`](#217--mémorisable)
    - [2.1.8 `; une valeur`](#218--une-valeur)
    - [2.1.9 `; via le service <nom>`](#219--via-le-service-nom)
    - [2.1.10 `; image "<adresse>"`](#2110--image-adresse)
    - [2.1.11 `; <valeur> par défaut`](#2111--valeur-par-défaut)
    - [2.1.12 `; connu comme <nom>`](#2112--connu-comme-nom)
  - [2.2 Modèles prépositionnels](#22-modèles-prépositionnels)
  - [2.3 Constantes nommées : `les constantes sont :`](#23-constantes-nommées--les-constantes-sont-)
  - [2.4 Fonctions : `les fonctions sont :`](#24-fonctions--les-fonctions-sont-)
  - [2.5 Modèles mémorisables : `; mémorisable`](#25-modèles-mémorisables---mémorisable)
- [3. Règles et faits](#3-règles-et-faits)
  - [3.1 Sections de règles](#31-sections-de-règles)
  - [3.2 Corps de requête](#32-corps-de-requête)
  - [3.3 Contraintes d'intégrité : `il ne doit pas être vrai que …`](#33-contraintes-dintégrité--il-ne-doit-pas-être-vrai-que-)
- [4. Opérateurs logiques](#4-opérateurs-logiques)
- [5. Agrégats](#5-agrégats)
- [6. Variables et constantes](#6-variables-et-constantes)
  - [6.0 Groupes définis : reprise ou constante globale](#60-groupes-définis--reprise-ou-constante-globale)
  - [6.1 Noms et types des variables](#61-noms-et-types-des-variables)
  - [6.2 Contrôle des types](#62-contrôle-des-types)
  - [6.3 Une variable dans un fait : « chaque », non « un certain »](#63-une-variable-dans-un-fait---chaque--non--un-certain-)
- [7. Calculs et comparaisons](#7-calculs-et-comparaisons)
  - [7.1 Dates et comparaisons de dates](#71-dates-et-comparaisons-de-dates)
- [8. Taxonomie (ontologie)](#8-taxonomie-ontologie)
- [9. Mots ignorables](#9-mots-ignorables)
- [10. Commentaires](#10-commentaires)
- [11. Méta-modèles](#11-méta-modèles)
- [12. Tests et réponses attendues](#12-tests-et-réponses-attendues)
- [13. Prédicats du système](#13-prédicats-du-système)
- [14. Ressources incluses](#14-ressources-incluses)
  - [14.1 Ressources Prolog (`.pl`)](#141-ressources-prolog-pl)
  - [14.2 Bibliothèques fournies (`lib/`)](#142-bibliothèques-fournies-lib)
  - [14.3 Scénarios d'autres fichiers (`comprend ces scénarios :`)](#143-scénarios-dautres-fichiers-comprend-ces-scénarios-)
  - [14.4 Trois façons d'utiliser le texte d'un autre fichier](#144-trois-façons-dutiliser-le-texte-dun-autre-fichier)
  - [14.5 Le contexte des faits : `le contexte des faits comprend ces ressources :`](#145-le-contexte-des-faits--le-contexte-des-faits-comprend-ces-ressources-)
  - [14.6 Ontologies publiées (`examples/ontologies/`)](#146-ontologies-publiées-examplesontologies)
- [15. Extensions de LE](#15-extensions-de-le)
  - [15.1 Règles `seulement si` (conditions nécessaires)](#151-règles-seulement-si-conditions-nécessaires)
  - [15.5 Étiquettes de règle et provenance](#155-étiquettes-de-règle-et-provenance)
  - [15.6 Buts Prolog intégrés](#156-buts-prolog-intégrés)
- [16. Humaniser LE](#16-humaniser-le)
- [17. Constructions pour les décisions réglementaires](#17-constructions-pour-les-décisions-réglementaires)
  - [17.1 Compléments de provenance et modèles jugés](#171-compléments-de-provenance-et-modèles-jugés)
    - [17.1.1 Compléments après un fait : `selon`, `comme indiqué dans`, `au motif que`, `confer`](#1711-compléments-après-un-fait--selon-comme-indiqué-dans-au-motif-que-confer)
    - [17.1.2 Le document par défaut d'un scénario : `scénario <nom> est, comme indiqué dans <document> :`](#1712-le-document-par-défaut-dun-scénario--scénario-nom-est-comme-indiqué-dans-document-)
    - [17.1.3 Provenance obligatoire : `les faits du scénario exigent une provenance.`](#1713-provenance-obligatoire--les-faits-du-scénario-exigent-une-provenance)
    - [17.1.4 Où se trouve un document : `est publié à` et `le texte de … est à`](#1714-où-se-trouve-un-document--est-publié-à-et-le-texte-de--est-à)
    - [17.1.5 Modèles jugés : `<modèle>; jugé.`](#1715-modèles-jugés--modèle-jugé)
    - [17.1.6 Les valeurs que les règles testent dans un trou](#1716-les-valeurs-que-les-règles-testent-dans-un-trou)
  - [17.2 Cascades `sinon`](#172-cascades-sinon)
  - [17.3 Tables de décision](#173-tables-de-décision)
  - [17.4 Le squelette de décision : applicabilité, question, conséquences](#174-le-squelette-de-décision--applicabilité-question-conséquences)
  - [17.5 Preuve restreinte à une source : `selon` dans une règle](#175-preuve-restreinte-à-une-source--selon-dans-une-règle)
  - [17.6 Services et prédicats sémantiques sur du texte](#176-services-et-prédicats-sémantiques-sur-du-texte)
  - [17.7 Requêtes d'inversion : quel changement minimal renverse le résultat](#177-requêtes-dinversion--quel-changement-minimal-renverse-le-résultat)
  - [17.8 Facteurs et précédents : un schéma, pas une syntaxe](#178-facteurs-et-précédents--un-schéma-pas-une-syntaxe)
  - [17.9 Faits tirés d'un document](#179-faits-tirés-dun-document)
  - [17.10 Vues : comment un écran montre un programme](#1710-vues--comment-un-écran-montre-un-programme)
  - [17.11 Recherches de cas : tous les cas, et des propriétés](#1711-recherches-de-cas--tous-les-cas-et-des-propriétés)
- [18. Particularités du français](#18-particularités-du-français)
  - [18.1 Élisions](#181-élisions)
  - [18.2 Contractions](#182-contractions)
  - [18.3 Accord des mots fixes](#183-accord-des-mots-fixes)
  - [18.4 Négation](#184-négation)
  - [18.5 Nombres](#185-nombres)
  - [18.6 Dates](#186-dates)
  - [18.7 Noms, articles et traits d'union](#187-noms-articles-et-traits-dunion)
  - [18.8 Ordre des mots et formes non lues](#188-ordre-des-mots-et-formes-non-lues)
- [19. Constructions tirées du libellé des contrats et des lois](#19-constructions-tirées-du-libellé-des-contrats-et-des-lois)
  - [19.1 Listes de valeurs : `un des suivants :`](#191-listes-de-valeurs--un-des-suivants-)
  - [19.2 Conditions d'une section : `section … s'applique lorsque :`](#192-conditions-dune-section--section--sapplique-lorsque-)
  - [19.3 Exceptions aux exclusions : `règle … ne s'applique pas si …`](#193-exceptions-aux-exclusions--règle--ne-sapplique-pas-si-)
  - [19.4 Expressions de montant : `à concurrence de`, `moins`, `le moins élevé des deux`](#194-expressions-de-montant--à-concurrence-de-moins-le-moins-élevé-des-deux)
  - [19.5 Chaînes de causes : `; chaîne de :`](#195-chaînes-de-causes---chaîne-de-)

## 1. Sections du document
Un programme s'écrit en sections. L'en-tête de chaque section dit comment le système
lit les phrases qui le suivent ; il se termine par un deux-points. L'espace avant le
deux-points est facultative : `les modèles sont :` et `les modèles sont:` sont lus de
la même façon.

| Section | En-tête | Rôle |
|---|---|---|
| Ressources incluses | `la base de connaissances <nom> comprend ces ressources :` (aussi `inclut ces ressources`), ou `le contrat <nom> comprend ces ressources :` | Fait entrer d'autres fichiers LE, désignés par un chemin ou une adresse web (§14). S'écrit avant l'en-tête principal de la base de connaissances. |
| Contexte des faits | `le contexte des faits comprend ces ressources :` | Nomme les programmes dont le système se sert seulement pour lire des faits dans un texte (§14.5). |
| Scénarios inclus | `la base de connaissances <nom> comprend ces scénarios :` | Fait entrer les scénarios et les requêtes d'autres fichiers, avec leurs règles (§14.3). S'écrit avant l'en-tête principal. |
| Services | `la base de connaissances <nom> comprend ces services :` | Déclare les services qui répondent à certains modèles (§17.6). |
| Base de connaissances | `la base de connaissances <nom> comprend :` (aussi `inclut :`), ou `le contrat <nom> stipule que :` | Les règles et les faits du programme. |
| Scénario | `scénario <nom> est :` | Les faits d'un cas, en général d'un cas qui teste le programme. Un scénario peut contenir des tests : `<requête> attend les réponses [...]` (§12). |
| Requête | `requête <nom> est :` | Ce que le programme doit chercher à prouver. Le corps est une **condition complète, comme le corps d'une règle** : il peut relier des conditions par `et`, `ou`, la négation (`il n'est pas vrai que …`) et `pour tous les cas où …` (§3.2). |
| Ontologie | `la taxonomie est :` ou `l'ontologie est :` | Quelles sortes de choses sont des sortes d'autres choses (§8). |
| Modèles | `les modèles sont :` ou `les prédicats sont :` | Les formes de phrase du programme (§2). |
| Constantes | `les constantes sont :` | Des valeurs nommées, une par ligne : `le droit fixe est 5.` (§2.3). |
| Fonctions | `les fonctions sont :` | Des modèles de la forme `... est *une valeur*`, dont on peut écrire la valeur sans le dernier trou (§2.4). |
| Bases (cible LPS) | `la base de connaissances <nom> étend <base>, <base>.` | LPS (*Logic Production System*) est le système frère, pour les règles sur le temps et le changement. Cette phrase fait entrer les modèles, les lois et les contraintes des bases, sans leur instance (`le_lps_surface.md` §1.1). |
| Dynamique (cible LPS) | `les fluents sont :`, `les événements sont :`, `les actions sont :` | Le raisonnement sur le temps, avec `quand … alors`, `initialement` et `il ne doit pas être vrai que` (`le_lps_surface.md` §3). |
| Méta | `la langue cible est : prolog.` | La première phrase. Elle fixe aussi la langue du programme. |

## 2. Modèles
Un **modèle** est une forme de phrase : il dit comment écrire une sorte de phrase. En
logique, un modèle déclare un **prédicat**, c'est-à-dire une relation nommée, que le
programme Prolog produit à partir du Français Logique utilise.

**Forme.** Un modèle est une suite de mots et de **trous**. Un trou est un groupe de
mots placé entre astérisques, comme `*une personne*`, et tient la place d'une chose.
- **Trou, argument, paramètre.** Ce document dit *trou*. En logique et en Prolog, la
  même chose est un **argument** du prédicat ; d'autres documents disent *place*,
  *paramètre* ou *slot*. Les mots ont ici le même sens.
- **L'ordre des trous.** Les trous sont numérotés de gauche à droite : le premier
  trou est le premier argument du prédicat, et ainsi de suite. Leur nombre est
  l'arité du prédicat. `*une personne* est l'amie de *une autre personne*` a deux
  trous.
- **Le type d'un trou.** Le **nom principal** du groupe entre astérisques est le type
  du trou (`personne`). Le §6 dit comment le système distingue les noms des types.
- **Un modèle sans trou** est une phrase fixe, comme `le voyant est allumé`. En
  logique, c'est une proposition.
- **Les mots fixes** (ceux qui ne sont pas dans un trou) sont comparés lettre à
  lettre, après le traitement des élisions et des contractions (§18). Ils ne
  s'accordent pas : `est importé` et `est importée` sont deux modèles différents
  (§18.3). Devant un trou, écrivez la préposition en entier (`de *un animal*`) ;
  la forme élidée (`d'*un enfant*`) est lue elle aussi.

**Phrase qui correspond à un modèle.** Une phrase correspond à un modèle quand elle a
les mêmes mots fixes et quelque chose dans chaque trou. Dans chaque trou, la phrase a
une **valeur** (une constante, comme `Alice` ou `12570`) ou une **variable** (comme
`une personne` ou `la personne`). Quand une preuve trouve la valeur d'une variable, on
dit qu'elle **lie** la variable.
- **La portée d'une variable.** Une même variable écrite deux fois dans une phrase, ou
  dans une requête, désigne la même chose : `quelle personne est le père de quelle
  personne` ne répond que pour une personne qui serait son propre père. Écrivez
  `quelle personne est le père de quelle autre personne` pour deux personnes.

### 2.1 Ajouts aux modèles (après `;`)
Après un modèle, on peut écrire un ou plusieurs **ajouts**. Chacun commence par `;`
et précède le point final du modèle :
```le
les modèles sont :
    *un dommage* est accidentel; jugé.
    *un paiement* se rapporte à *une demande*; synonyme *un paiement* couvre *une demande*.
```
Un ajout change la façon dont le système lit ou résout les phrases du modèle.

| Ajout | Synonymes | En bref | Section |
|---|---|---|---|
| `; opposé : <modèle>` | | Un second modèle pour l'énoncé contraire. | 2.1.1 |
| `; synonyme <modèle>` | | Une seconde formulation de la même relation. | 2.1.2 |
| `; prépositionnel` | `; prépositionnelle`, `; composé`, `; composée` | Un modèle à deux trous qui prolonge la condition précédente. | 2.1.3 |
| `; supposable` | `; inconnu`, `; inconnue`, `; supposé`, `; supposée`, `; présumé`, `; présumée` | Une phrase que le programme ne prouve pas peut être supposée. | 2.1.4 |
| `; indéfini` | `; indéfinie`, `; élément de scénario` | Les phrases viennent seulement des scénarios. | 2.1.5 |
| `; jugé` | `; jugée`, `; évaluatif`, `; évaluative`, `; apprécié`, `; appréciée` | Une personne décide ; les règles ne calculent pas. | 2.1.6 |
| `; mémorisable` | `; mémorisé`, `; mémorisée` | Les réponses sont gardées et réutilisées pendant une requête. | 2.1.7 |
| `; une valeur` | `; valeur unique` | Le dernier trou a une seule valeur pour chaque choix des autres. | 2.1.8 |
| `; via le service <nom>` | `; via service <nom>` | Un service donne les réponses pendant la requête. | 2.1.9 |
| `; image "<adresse>"` | | Une image pour la phrase dans la Bento Box. | 2.1.10 |
| `; <valeur> par défaut` | | Cible LPS seulement : la valeur du dernier trou quand aucun fait n'en donne. | 2.1.11 |
| `; connu comme <nom>` | | Cible LPS seulement : le nom du prédicat. | 2.1.12 |

Les variantes au masculin et au féminin d'un même ajout ont le même effet ; l'ajout
ne s'accorde avec rien.

**Combinaisons.** Un modèle peut porter plusieurs ajouts, dans n'importe quel ordre,
avec deux limites :
- `; supposable`, `; indéfini` et `; jugé` s'excluent : si un modèle en porte
  plusieurs, seul le dernier compte.
- Un modèle qui porte `; synonyme` ne peut pas porter d'autre ajout (§2.1.2).

#### 2.1.1 `; opposé : <modèle>`
**Forme.** `<modèle>; opposé : <second modèle>`. Le second modèle a les mêmes trous que
le premier, dans le même ordre.

**Sens.** Le second modèle est la formulation de l'énoncé contraire. Une règle peut
conclure la forme contraire, et une explication peut la montrer. En logique, la forme
contraire est un **prédicat distinct** : ce n'est pas la négation du premier, et le
système ne déduit pas l'une de l'autre.

**Comme condition.** Une condition à la forme contraire interroge ce prédicat
distinct ; seule une règle qui conclut la forme contraire peut la prouver, en général
une règle `seulement si` (§15.1). Pour tester que la première forme n'est pas vraie,
écrivez `il n'est pas vrai que` devant elle.

**Contrôles.** Le vérificateur avertit (`opposite_as_condition`) quand une condition
utilise une forme contraire que rien ne conclut.

**Exemple.**
```le
*un demandeur* a un autre revenu; opposé : *un demandeur* n'a pas d'autre revenu.
```
La condition `le demandeur n'a pas d'autre revenu` n'est vraie que si une règle la
conclut. La condition `il n'est pas vrai que le demandeur a un autre revenu` est vraie
quand le programme ne peut pas prouver `le demandeur a un autre revenu`. Le modèle
contraire est le seul endroit où `ne … pas` peut figurer : il y est fait de mots fixes,
pas d'une négation (§18.4).

#### 2.1.2 `; synonyme <modèle>`
**Forme.** `<modèle>; synonyme <second modèle>`. Un modèle peut avoir plusieurs ajouts
`; synonyme`, l'un après l'autre.

**Sens.** Le second modèle est une **autre façon de dire la même chose** : les deux
déclarent le **même prédicat**. Un fait, la conclusion d'une règle, une condition et
une requête peuvent s'écrire dans l'une ou l'autre forme. Les trous se correspondent
**dans l'ordre** : le premier au premier, et ainsi de suite.

**Affichage.** Par défaut, le système montre la première forme écrite. Une explication
montre chaque étape dans la forme de la règle ou du fait qui la prouve ; une requête
montre ses réponses dans la forme qu'elle emploie.

**Contrôles.** Un modèle à synonyme **ne peut pas porter d'autre ajout** (`opposé`,
`prépositionnel`, `supposable`, `indéfini`) : le système le signale comme une erreur
`synonym_with_other_additions`.

**Exemple.**
```le
*un paiement* se rapporte à *une demande*; synonyme *un paiement* couvre *une demande*.
```
Le fait `p1 couvre d1` est le même fait que `p1 se rapporte à d1` : la requête
`quel paiement se rapporte à quelle demande` répond `p1 se rapporte à d1`.

#### 2.1.3 `; prépositionnel`
**Forme.** `<modèle>; prépositionnel`. Synonymes : `; prépositionnelle`, `; composé`,
`; composée`. Le modèle a exactement deux trous, et son premier mot est un trou.

**Sens.** Une phrase de ce modèle peut prolonger la condition qui la précède, sans son
premier trou. Le §2.2 donne la description complète.

#### 2.1.4 `; supposable`
**Forme.** `<modèle>; supposable`. Synonymes : `; inconnu`, `; inconnue`, `; supposé`,
`; supposée`, `; présumé`, `; présumée`.

**Sens.** Quand le programme ne peut pas prouver une phrase de ce modèle, une réponse
peut dépendre de l'**hypothèse** que la phrase est vraie. La réponse la range alors
parmi ses **inconnues** : une inconnue est une phrase qui doit être vraie pour que la
réponse le soit. En logique, une telle phrase est *abductible*, et ce raisonnement est
la programmation logique abductive.
- Quand les faits et les règles prouvent la phrase, elle n'est pas aussi une inconnue.
- Les contraintes d'intégrité limitent les hypothèses (§3.3).

**Négation.** `il n'est pas vrai que` devant une phrase supposable n'est vrai qu'à
titre d'hypothèse, quand aucun fait ne dit si la phrase est vraie : la réponse range
alors la phrase, comme fausse, parmi ses inconnues. Il en va de même quand la phrase
est prouvée par des règles qui ont besoin d'une hypothèse :
1. Si les faits et les règles prouvent la phrase sans hypothèse, la négation est fausse.
2. Si aucune règle ne prouve la phrase, même avec des hypothèses, la négation est vraie.
3. Sinon, la négation est vraie à condition que chaque manière de prouver la phrase
   échoue : pour chacune, la réponse suppose qu'une de ses hypothèses est fausse.
4. La négation voit ce que sa réponse a déjà supposé dans les conditions qui la
   précèdent. Une manière de prouver la phrase qui exige le contraire de ces hypothèses
   ne compte pas (par exemple deux valeurs d'un modèle `; une valeur`, §2.1.8, ou une
   phrase que la réponse suppose fausse). Une manière dont la réponse fait déjà toutes
   les hypothèses prouve la phrase, et la négation est fausse.

Ainsi, la position résiduelle d'un tarif s'applique si aucune autre position ne
s'applique. Si une autre position ne s'applique que lorsque l'usage principal du bien
est ménager, la position résiduelle s'applique à condition que l'usage principal ne
soit pas ménager : une requête donne alors une réponse pour chaque décision possible
(§17.1.5).

**Contrôles.** Le vérificateur avertit (`negated_unknown`) pour une phrase supposable
placée après `il n'est pas vrai que`.

**Exemple.**
```le
les modèles sont :
    *une personne* paie l'impôt en *un pays*.
    *une personne* réside en *un pays*; supposable.

la base de connaissances impots comprend :

une personne paie l'impôt en un pays si la personne réside en le pays.
```
Sans fait sur la résidence, la requête `quelle personne paie l'impôt en quel pays`
répond par une réponse générale qui a pour inconnue `une personne réside en un pays`.

#### 2.1.5 `; indéfini`
**Forme.** `<modèle>; indéfini`. Synonymes : `; indéfinie`, `; élément de scénario`.

**Sens.** Les phrases de ce modèle viennent seulement des **scénarios** : elles
décrivent un cas. La base de connaissances n'a ni fait ni règle pour elles. En logique,
le prédicat est une entrée (un prédicat ouvert) du programme. La preuve est ordinaire :
une phrase qu'aucun scénario n'énonce est fausse.

**Contrôles.** Le vérificateur change ses contrôles de deux façons :
- il ne signale **pas** `undefined_predicate`, bien que la base de connaissances n'ait
  ni règle ni fait pour le modèle ;
- il avertit (`defined_scenario_element`) quand la base de connaissances contient un
  fait de ce modèle, ou une règle qui le conclut.

**Exemple.** `*un fournisseur* met sur le marché *un système*; indéfini.` — voir
`examples/regulatory/fr_reglement_ia/agents_de_courtage.le`, dont tous les modèles de
données sont ainsi marqués.

#### 2.1.6 `; jugé`
**Forme.** `<modèle>; jugé`. Synonymes : `; jugée`, `; évaluatif`, `; évaluative`,
`; apprécié`, `; appréciée`.

**Sens.** Une personne **décide** des phrases de ce modèle ; les règles ne les
calculent pas. Une telle phrase est un **jugement** (les juristes parlent de notion à
*texture ouverte*). Dans un modèle à deux trous ou plus, le **dernier trou porte la
décision**, et les autres disent sur quoi elle porte. En logique, un modèle jugé est un
modèle supposable muni d'une contrainte d'intégrité : une seule décision pour chaque
combinaison des autres trous.

**Contrôles.** Une règle qui conclut un modèle jugé est une erreur
(`judged_with_rules`). Un jugement de scénario sans `selon` ni `au motif que` provoque
l'avertissement `judgment_without_provenance`.

Le §17.1.5 donne la description complète et un exemple.

#### 2.1.7 `; mémorisable`
**Forme.** `<modèle>; mémorisable`. Synonymes : `; mémorisé`, `; mémorisée`.

**Sens.** Pendant une requête, le système calcule une seule fois les réponses à
chaque question distincte du modèle, puis les réutilise. En programmation logique,
cette méthode s'appelle la tabulation, ou mémoïsation. Le §2.5 donne la description
complète.

#### 2.1.8 `; une valeur`
**Forme.** `<modèle>; une valeur`. Synonyme : `; valeur unique`.

**Sens.** Le **dernier trou a une seule valeur** pour chaque choix des valeurs des
autres trous (en logique, une dépendance fonctionnelle). Deux parties du système
lisent cet ajout :
- **La recherche de cas** (§17.11) tient deux faits de ce modèle sur les mêmes choses
  pour un seul fait : un cas n'a jamais besoin d'une personne à deux revenus.
- **Un modèle supposable** (§2.1.4) qui porte cet ajout n'est pas supposé avec une
  nouvelle valeur quand les faits et les règles en prouvent déjà une pour les mêmes
  choses, et une réponse ne suppose jamais deux valeurs pour les mêmes choses :
  `le revenu de *une personne* est *un montant*; une valeur; supposable.` ne suppose
  un revenu que pour une personne dont le programme ne prouve pas le revenu.

Pour le reste, les requêtes donnent les mêmes réponses avec ou sans l'ajout ; un
scénario qui énonce deux valeurs garde les deux.

**Exemple.** `le revenu de *une personne* est *un montant*; une valeur.` Une personne a
un seul revenu.

Le traducteur depuis Rune, la langue du Common Domain Model (un projet FINOS), marque
de `; une valeur` chaque attribut qui n'a qu'une valeur en Rune.

#### 2.1.9 `; via le service <nom>`
**Forme.** `<modèle>; via le service <nom>` (aussi `; via service <nom>`). `<nom>` est
le nom d'un service que le programme déclare.

**Sens.** Pendant une requête, le service donne les réponses aux phrases de ce modèle ;
les règles ne les calculent pas. Le §17.6 décrit les services.

#### 2.1.10 `; image "<adresse>"`
**Forme.** `; image "<adresse>"` après un modèle sans trou, ou après un fait de scénario
sans variable, avant le point final. `<adresse>` est une adresse web complète entre
guillemets droits, qui commence par `http://` ou `https://`.

**Sens.** La **Bento Box** montre l'image à l'endroit de la phrase. La Bento Box est
l'affichage d'une explication en boîtes emboîtées dans l'éditeur (voir le §12 de
l'[introduction anglaise](../tutorials/intro-to-le/intro-to-le.md#12-bento-box-an-explanation-as-boxes-in-boxes)).
L'image ne change aucune réponse.
- **Sur un fait de scénario** : l'image vaut pour ce fait.
- **Sur un modèle sans trou** : l'image vaut pour la phrase partout où aucun fait n'a
  sa propre image. Exemple : `le voyant est allumé; image "https://example.org/voyant.png".`

**Contrôles.** Le vérificateur avertit pour une image sur un fait à variables
(`image_nonground`), sur une règle (`image_on_rule`), sur un modèle à trous
(`image_template_vars`) et pour une adresse qui n'est pas une adresse web complète
(`image_bad_url`). Dans chacun de ces cas, le système ignore l'image.

Voir `examples/moreExamples/domains/other/sequencer.le` (en anglais).

#### 2.1.11 `; <valeur> par défaut`
**Forme.** `<modèle>; <valeur> par défaut`, après le modèle d'un **fluent** dans un
programme pour la **cible LPS**. Un fluent est un fait qui peut changer avec le temps.

**Sens.** `<valeur>` est la valeur du dernier trou quand aucun fait n'en donne :
`le solde de *un compte* est *un montant*; 0 par défaut`. La documentation de LPS la
décrit (`le_lps_surface.md` §2).

**Contrôles.** Le système signale une valeur par défaut sur un modèle qui n'est pas un
fluent de la cible LPS (`default_not_lps`).

#### 2.1.12 `; connu comme <nom>`
**Forme.** `<modèle>; connu comme <nom>`, dans un programme pour la **cible LPS**.

**Sens.** `<nom>` est le nom du prédicat dans le programme que le système produit pour
LPS. Sans cet ajout, le système forme le nom à partir des mots du modèle. La
documentation de LPS le décrit (`le-for-lps.md` §2).

### 2.2 Modèles prépositionnels
Un modèle prépositionnel relie deux choses et **commence par l'une d'elles**, si bien
qu'il peut prolonger la condition qui le précède. Dans une chaîne de tels modèles, on
peut omettre le premier argument : le système le reprend de la condition précédente,
dans la variable dont le type concorde.
- **Déclaration :**
  ```le
  *un paiement* au titre de *une police*; prépositionnel.
  ```
- **Contraintes :** le modèle a exactement deux trous, et son premier mot est un trou.
  Sinon, le système signale `prepositional_arity` ou `prepositional_first_arg`.
- **Chaîne** (sans le premier argument) : la chaîne demande `le_extensions.pl`
  ([extensions.md](extensions.md) §15.7). Une condition comme
  `nous effectuons un paiement au titre de cette police` devient alors
  `nous effectuons un paiement et le paiement au titre de cette police` ; chaque
  modèle prépositionnel devient une **condition de plus** de la règle, que la chaîne
  soit dans la conclusion ou dans les conditions.
- **Emploi isolé** : en écrivant le premier argument (`le paiement au titre de cette
  police`), la phrase correspond directement au modèle, sans extension.

### 2.3 Constantes nommées : `les constantes sont :`
Cette section donne des valeurs nommées, une par ligne, sous la forme
`<nom> est <valeur>.` Le verbe est toujours `est`, même pour un nom pluriel :
`les frais sont 5.` n'est pas lu, et le vérificateur signale une section inconnue.
```le
les constantes sont :
    l'abattement est 12570.
    le droit fixe est 5.
```
Le nom a alors le sens de la valeur dans chaque règle, scénario ou requête qui
l'emploie, par exemple dans `et le revenu > l'abattement`. Une explication montre la
valeur comme une raison.

Chaque ligne déclare le modèle `la valeur de <nom> est *un <type>*`, dont le type est
`number`, `text` ou `thing` selon la forme de la valeur, et énonce l'unique fait de ce
modèle : la première ligne déclare `la valeur de l'abattement est *un nombre*` et énonce
`la valeur de l'abattement est 12570`. On peut donc aussi mettre la valeur dans une
variable (`la valeur de l'abattement est quel nombre` répond
`la valeur de l'abattement est 12570`), ou écrire le nom dans un calcul :
`la personne gagne un revenu R et le montant = (R - l'abattement) * 0,2` (le §2.4 dit
comment le système lit les opérandes).

Une variable d'une règle l'emporte sur une constante du même nom. Dans une règle
`un lapin est heureux si le lapin a des petits`, `le lapin` est le lapin qu'introduit
`un lapin`, même si une constante s'appelle `le lapin`. Le nom n'a le sens de la
constante que dans une règle qui n'introduit pas de variable de ce nom.

Le système déduit le type de la valeur de sa forme : un nombre, un texte ou un nom.
Quand le nom contient lui-même le mot `est`, la valeur est ce qui suit le dernier
`est`. Le vérificateur signale une constante que rien n'utilise (`unused_constant`).
`le_writer.pl`, la partie du logiciel qui réécrit un programme LE, écrit la section à
partir de l'élément `constant(F, Name, Value)`.

Une constante est un cas particulier de **fonction** (§2.4) : sa valeur est écrite,
non calculée. Quand les règles calculent la valeur, employez la section des fonctions.

### 2.4 Fonctions : `les fonctions sont :`
Une **fonction** est un modèle ordinaire de la forme `... est *une valeur*`. Son
dernier trou, après `est`, est la valeur que donne la fonction. Elle se déclare dans
sa propre section :
```le
les fonctions sont :
    le prix d'une tasse de *un nombre* ml est *un montant*.
```
Une fois la fonction déclarée, on peut écrire la phrase **sans son dernier trou**
partout où une valeur est attendue. Ces deux conditions

```le
    et le prix d'une tasse de la contenance ml est un prix
    et le prix > 10
```

peuvent devenir une seule :

```le
    et le prix d'une tasse de la contenance ml > 10
```

La phrase complète reste valable. Une règle ou un fait ordinaire définit la fonction :
`le prix d'une tasse de un nombre ml est un montant si le montant = le nombre / 10.`
Une fonction peut aussi être une relation à **plusieurs réponses** ; chaque phrase qui
l'emploie a alors plusieurs réponses. Quand une phrase emploie deux fois la même
fonction de la même façon, le système ne pose la question **qu'une fois**.

Une fonction sans trou propre est une valeur nommée, par exemple
`notre police est *une police*`, employée comme `notre police`. Elle remplace l'ajout
`; définit global`, que le système n'a plus ; un programme qui l'emploie encore reçoit
l'erreur `defines_global_removed` à cette ligne. Une valeur écrite est une constante
(§2.3) ; une valeur que les règles calculent est une fonction.

Points importants :
- **Où l'écrire.** Partout où une valeur est attendue : une comparaison, un `est`, un
  trou d'un autre modèle, ou la valeur de la conclusion d'une règle. Un fait dont la
  valeur est celle d'une fonction est une règle.
- **Calculs.** La fonction peut être un opérande d'un calcul (un opérande est une
  valeur sur laquelle agit `+`, `-`, `*`, `/` ou `mod`), comme dans
  `un total T = le prix d'une tasse de 200 ml + le droit fixe`, et une constante de
  même. Règles de lecture :
  - L'opérande est formé de tous les mots et nombres jusqu'à l'opérateur suivant :
    `le double du prix de la tasse + le droit fixe` est le double du prix, plus le
    droit fixe.
  - Pour donner à la fonction une valeur calculée, mettez celle-ci entre
    parenthèses : `le double de (le droit fixe + 1) - 1`.
  - Une fonction peut être la valeur d'un trou d'une autre fonction.
  - Une variable de la règle l'emporte sur une constante ou une fonction du même nom.
  - Une variable dans un calcul doit rester un identifiant (§7).
- **Rien ne peut suivre la phrase là où elle continue par `est`.**
  `le prix de la tasse > 10` est correct, mais `le prix de la tasse est dans [10, 20]`
  ne l'est pas : la phrase de la fonction se lit depuis le début et prend
  `dans [10, 20]` pour sa valeur. Pour ces formes (`est dans`, `est égal à`,
  `est un`, ou un modèle qui commence par le trou à remplir), mettez la valeur dans une
  variable, dans une condition séparée.
- **La condition vient d'abord.** Le système place la question qui demande la valeur
  de la fonction avant la condition qui l'utilise, pour que la comparaison puisse se
  faire.
- **Le système contrôle la forme.** Le vérificateur signale une ligne de la section
  qui n'a pas la forme `... est *une valeur*` (`function_not_is_form`) ; elle reste un
  modèle ordinaire.
- **LPS.** La même section, avec le même sens, existe avec
  `la langue cible est : lps.` Un fluent, un événement ou une action garde sa propre
  section de déclaration ; la valeur d'un fluent s'écrit donc en entier.
- **Le rédacteur** (`le_writer.pl`) réécrit la section à partir de l'élément
  `function(F, Text)` et emploie la forme courte quand le programme utilise une valeur
  après que ses entrées sont connues. Les traducteurs depuis d'autres systèmes la
  produisent aussi.

L'exemple complet, en anglais, est `examples/moreExamples/language/templates/functions.le`.

### 2.5 Modèles mémorisables : `; mémorisable`
Une requête sur un gros programme prouve souvent plusieurs fois la même chose :
plusieurs règles, ou plusieurs cas d'une règle, atteignent la même condition avec les
mêmes valeurs. L'ajout `; mémorisable` évite ce travail répété pour les modèles choisis :
```le
les modèles sont :
    *un ancêtre* est un ancêtre de *une personne*; mémorisable.
```
- **Ce que le système garde.** La première fois qu'une requête pose une question du
  modèle, le système calcule **toutes** les réponses à cette question, chacune avec
  ses inconnues et son explication. Une question ultérieure identique, aux noms de
  variables près (`quel ancêtre est un ancêtre de Carla` une seconde fois), reçoit les
  réponses gardées ; `Anne est un ancêtre de Carla` est une autre question. Le système
  reconnaît une question déjà posée à un code court calculé sur sa forme.
- **Seules les questions achevées sont réutilisées.** Le système garde une question
  quand il en a calculé toutes les réponses. Quand le contrôle des boucles sans fin
  arrête le travail sur une question à cause d'une question *extérieure*, il ne la
  garde pas : ses réponses ne valent qu'à l'endroit où elle a été posée.
- **Récursion sur une valeur pas encore connue.** (Une récursion est une règle qui
  s'emploie elle-même.) Sans l'ajout, le système empêche une règle de s'appeler sans
  fin : il refuse une condition identique à une condition qu'il est en train de
  prouver, dans la forme qu'elle avait au début de sa preuve. Une règle comme
  ```le
  l'obligation commence un jour
      si l'obligation commence un jour antérieur
      et une personne paie le jour
      et le jour > le jour antérieur.
  ```
  trouve alors les jours qui suivent le premier jour de l'obligation, mais pas ceux
  qui suivent ces jours-là. Avec `; mémorisable`, le système répond à la même question,
  à l'intérieur de son propre travail, avec les réponses trouvées jusque-là, et
  recommence tour après tour jusqu'à ce qu'un tour n'apporte plus rien : la question a
  alors toutes ses réponses (les logiciens parlent du plus petit point fixe). Quand la
  récursion passe par `il n'est pas vrai que`, les tours peuvent ne jamais se
  stabiliser ; le système s'arrête alors après 200 tours et ne garde pas les réponses.
- **Mêmes réponses, mêmes explications.** La récursion ci-dessus est le seul cas où
  l'ajout trouve des réponses que la règle seule ne trouve pas. Ailleurs, l'ajout
  change le moment où le système travaille, pas ce qu'il conclut : une question
  servie par la mémoire donne les réponses de la première fois, dans le même ordre, avec
  la même explication. Pour une question sans réponse, le système reprend de la
  première fois l'explication de l'échec. Une seule différence : la première fois, le
  système calcule toutes les réponses avant d'utiliser la première, si bien qu'une
  requête qui s'arrête tôt (avec une limite de temps) fait tout ce travail au début.
- **Longues chaînes.** Une chaîne de questions gardées, chacune servie par la
  précédente (les 360 mensualités d'un prêt, dont chaque solde vient du solde du mois
  précédent), n'est pas une preuve sans contrôle : le système prouve chaque maillon
  une fois. Une preuve ordinaire s'arrête à 100 conditions emboîtées ; ce compte
  repart de zéro dans chaque question gardée, et la limite des chaînes est de 5 000
  questions gardées emboîtées.
- **Explications des longues chaînes.** Une explication d'au plus 150 étapes est
  gardée en entier ; au-delà, le système garde ses premiers niveaux, autant qu'en
  permet cette taille. Dans une explication, une liste de plus de 12 éléments montre
  ses 10 premiers et leur nombre.
- **Par requête, non par session.** Le système oublie les réponses gardées au début
  de chaque requête, car les faits d'une session changent entre deux requêtes. Dans
  une requête, certaines preuves en contiennent d'autres (une tentative « pourquoi
  pas », le contrôle d'une section, le contrôle d'une hypothèse par une contrainte, une
  inversion) ; chacune garde ses réponses à part, de même qu'une preuve restreinte à
  une source (`selon`, §17.5).
- **Quand l'employer.** Pour un modèle que le programme interroge souvent avec les
  mêmes arguments et dont la preuve est lente : un décompte récursif, une
  classification que beaucoup de règles utilisent, une relation construite pas à pas.
  Un modèle qui ne se trouve que dans une table de faits n'y gagne rien. Pour choisir,
  regardez les explications répétées que montre l'éditeur.
- **Avertissements.** Le vérificateur signale :
  - `memorable_under_negation` : une question mémorisable posée sous
    `il n'est pas vrai que`, sous `sauf si` ou dans la garde de `sinon`. Une négation
    s'arrête à la première réponse, alors qu'une question mémorisable calcule toutes
    les réponses d'abord : le travail est perdu, sauf si le programme pose aussi la
    question hors négation ;
  - `memorable_calls_prolog` : une règle de la relation mémorisable exécute un but
    `prolog` (§15.6), qui peut changer quelque chose que le programme ne voit pas.
- **Cible Prolog seulement.** Les cibles s(CASP) et LPS ignorent l'ajout ; le
  rédacteur le conserve.

La requête `quel ancêtre est un ancêtre de Carla`, sur les faits `Anne est le parent de
Bruno` et `Bruno est le parent de Carla` et les deux règles habituelles de l'ancêtre,
répond `Anne est un ancêtre de Carla` et `Bruno est un ancêtre de Carla`. Voir aussi
`examples/moreExamples/language/memoization/` (en anglais).

## 3. Règles et faits
- **Fait** : un énoncé simple, terminé par un point. `Alice est la mère de John.` Un
  fait nomme ses individus : un groupe introduit par `un`, `une` ou `quelque` dans un
  fait est une variable, et le fait vaut alors pour chaque valeur (§6.3).
- **Règle** : une conclusion, puis `si`, puis les conditions.
  `une personne a droit à un préavis si la personne travaille pour une entreprise.`
  Chaque condition peut commencer une nouvelle ligne ; les suivantes commencent par
  `et` ou `ou` (§4).
- **Fait inconnu** : `il est inconnu si <phrase>.` (en anglais `it is unknown whether
  …`) dit qu'une phrase d'un modèle est inconnue. Le système lit cette forme avant de
  chercher une règle : le `si` n'en fait pas une règle.
  `il est inconnu si ana est résidente.`
- **Fait nié** : dans une section `scénario`, un énoncé qui dit qu'une phrase n'est
  *pas* vraie : `il n'est pas vrai que`, suivi de la phrase.
  ```le
  scénario s est :
      il n'est pas vrai que Paul est en période d'essai.
  ```
  Tant que le scénario est chargé, le système ne prouve pas la phrase et ne la
  suppose pas, même quand son modèle est supposable. Un scénario dit ainsi qu'une
  constatation a eu le résultat contraire. Dans la base de connaissances, une phrase qui
  commence par les mêmes mots est une contrainte d'intégrité (§3.3) ; dans une règle,
  `il n'est pas vrai que` reste une condition (§4).

### 3.1 Sections de règles
Les règles d'une base de connaissances peuvent être rangées en **sections** nommées,
sans obligation. Un marqueur de section est une ligne de cette forme :
```le
section <nom> est :
```
Chaque règle et chaque fait qui suivent le marqueur appartiennent à la section
`<nom>`, jusqu'au marqueur suivant. Le système enregistre la section de chaque règle
dans `le_source_section/2` (§13). Un nom de section n'est qu'une étiquette : il ne
change pas la façon dont les règles répondent à une requête.

Conventions :
- Une base sans marqueur range toutes ses règles dans la section par défaut **`main`**,
  de même que les règles qui précèdent le premier marqueur.
- Les noms **`applicabilité`**, **`question`** et **`conséquences`** (aussi `remède`
  et `réparation`) sont réservés au squelette de décision (§17.4). Ils ne changent pas
  les réponses ; quand une requête échoue, le système rapporte l'échec selon ces noms.

Une forme courte existe pour une section souvent employée, les annexes :
```le
les annexes au contrat sont :
```
Cette ligne équivaut exactement à `section annexes est :`. Les formes
`les annexes du contrat sont :` et `les annexes à la base de connaissances sont :`
ont le même sens.

### 3.2 Corps de requête
Le système lit le corps d'une section `requête <nom> est :` **exactement comme le
corps d'une règle** : c'est une condition complète, pas nécessairement une seule
phrase. Le corps peut relier des conditions par les opérateurs du §4 :

- **Conjonction et disjonction**, avec `et` et `ou`. Les conditions partagent leurs
  variables :
  ```le
  requête les_deux est :
      une personne est heureuse
      et la personne est en bonne santé.
  ```
- **Négation**, avec `il n'est pas vrai que …`. Comme dans une règle, la phrase niée
  va sur une ligne à part, en retrait :
  ```le
  requête sur est :
      une personne est heureuse
      et il n'est pas vrai que
          la personne est triste.
  ```
- **Universelle**, avec `pour tous les cas où … il est avéré que …`, dans la même
  disposition que dans une règle :
  ```le
  requête tous est :
      pour tous les cas où
          une personne est un dragon
          il est avéré que
          la personne est heureuse.
  ```

D'ordinaire, une requête est une seule phrase, comme `quelle personne est heureuse.` Pour
une requête de plusieurs conditions, le système écrit chaque réponse avec les mots de
la requête et les valeurs trouvées : avec les faits `Bob est un dragon`, `Bob est en
bonne santé`, `Léa est un dragon` et `Léa est triste`, et la règle `une personne est
heureuse si la personne est un dragon`, la requête `sur` répond
`"Bob est heureuse et il n'est pas vrai que Bob est triste"`. La réponse affichée garde
les mots du modèle (`heureuse`) : ils ne s'accordent pas avec la valeur (§18.3).

> La disposition du corps d'une règle vaut ici aussi. Une phrase niée, et chaque partie
> d'un `pour tous les cas où`, se met sur une ligne à part, en retrait. Écrit sur une
> seule ligne (`… et il n'est pas vrai que la personne est triste`), le corps ne
> sépare pas la négation : mettez la phrase niée sur la ligne suivante.

### 3.3 Contraintes d'intégrité : `il ne doit pas être vrai que …`
Une **contrainte d'intégrité** dit que certaines conditions ne doivent jamais être
vraies ensemble ; on dit aussi un *déni*. Elle s'écrit dans la base de connaissances,
comme le corps d'une règle dont rien n'est conclu. La même phrase vaut pour toutes les
cibles :
```le
il ne doit pas être vrai que
    une personne réside en un pays
    et la personne réside en un deuxième pays
    et le pays est différent du deuxième pays.
```
Une contrainte peut aussi commencer par `il n'est pas vrai que`, avec le même sens. Dans
un scénario, ces mots énoncent un fait nié (§3) et n'acceptent qu'une phrase ; avec
plusieurs conditions, le système signale l'erreur `negated_conditions_in_scenario`.

- **Cible Prolog** : une contrainte contrôle ce qu'une réponse **suppose**, c'est-à-dire
  les phrases des modèles `; supposable` (§2.1.4). Quand le système trouve une réponse
  parce qu'il suppose quelque chose, il ne la garde que si le cas respecte toutes les
  contraintes. Pour ce contrôle, il tient les hypothèses pour vraies et ne suppose rien
  d'autre ; ce qui n'est ni énoncé ni supposé est faux, si bien qu'une contrainte peut
  employer `il n'est pas vrai que`.
  - Quand la négation d'une phrase supposable viole une contrainte, le système
    **répare la réponse par d'autres hypothèses**. Avec la contrainte
    ```le
    il ne doit pas être vrai que
        une personne est mariée à une deuxième personne
        et il n'est pas vrai que
            la deuxième personne est mariée à la personne.
    ```
    la requête `dan est mariée à erin` répond `dan est mariée à erin`, avec les
    inconnues `dan est mariée à erin` et `erin est mariée à dan`.
  - Dans les autres cas, le système **rejette la réponse**. Avec la première
    contrainte, le système ne peut pas supposer qu'Alice, qui réside en Espagne,
    réside aussi en France.
  - Quand les **faits** d'un cas violent une contrainte sans hypothèse, et qu'aucune
    hypothèse ne peut réparer le cas, le cas est **incohérent et rien n'en découle** :
    aucune requête n'a de réponse. L'explication de la réponse vide est la contrainte,
    avec la preuve de ses conditions.
  - Les contraintes ne changent rien d'autre : ni les règles `si`, ni les requêtes, ni
    les réponses certaines des cas cohérents. Un programme sans contrainte fonctionne
    comme avant.
- **Cible s(CASP)** : le système écrit chaque contrainte comme une contrainte globale,
  `false :- Conditions.`, que chaque modèle et chaque ensemble de phrases supposées
  (`#abducible`) doivent respecter. s(CASP) 1.1.4 donne des résultats faux pour une
  contrainte qui garde des variables ouvertes et emploie `est différent de` avec des
  phrases supposées ; une contrainte dont toutes les valeurs sont fixées fonctionne.
- **Cible LPS** : la même phrase est une contrainte LPS sur les actions et les états
  (`d_pre/1`, `le_lps_surface.md` §3.7). Le moteur réactif et le planificateur ne
  choisissent jamais une action qui la viole.

Voir `examples/moreExamples/language/unknowns/assumption_constraints.le` (en anglais).
Les traducteurs qui amènent des programmes s(CASP) et Prolog en LE
(`le_writer:prolog_to_ir/3`) lisent un déni, `:- Corps.` ou `false :- Corps.`, comme
une contrainte de ce type.

## 4. Opérateurs logiques
- **Et** : `et`, ou une nouvelle ligne au même retrait.
- **Ou** : `ou` ; les alternatives groupées (`une des conditions suivantes`,
  `l'une quelconque des conditions suivantes`, `toutes les conditions suivantes`,
  `au moins une des conditions suivantes`) demandent l'extension
  ([extensions.md](extensions.md) §15.4).
- **Quel opérateur s'applique d'abord.** Le système lit de haut en bas les lignes de
  même retrait ; le connecteur d'une ligne la relie à toutes les lignes au-dessus. Ainsi
  ```le
  une personne est éligible
      si la personne réside en France
      ou la personne a la nationalité française
      et la personne a atteint la majorité.
  ```
  veut dire (résidence ou nationalité) et majorité. Comme un lecteur peut comprendre
  résidence ou (nationalité et majorité), le vérificateur avertit (`or_then_and`)
  chaque fois qu'une ligne `et` suit une ligne `ou` au même retrait. Pour faire taire
  l'avertissement, montrez le sens voulu par le retrait :
  - pour résidence ou (nationalité et majorité), mettez la ligne `et` en retrait sous
    la ligne `ou` dont elle fait partie ;
  - pour (résidence ou nationalité) et majorité, mettez la ligne `ou` en retrait sous
    la ligne dont elle est l'alternative, sans déplacer la ligne `et`.

  Une ligne `ou` qui suit une ligne `et` ne provoque pas d'avertissement : `a` / `et b`
  / `ou c` veut dire (a et b) ou c. La règle principale de `examples/fr/citoyennete.le`
  emploie ce retrait pour ses deux `ou`.
- **Sinon** : une ligne qui commence par `sinon` (ou `autrement`) ouvre une nouvelle
  alternative, qui ne vaut que si toutes les précédentes échouent (§17.2).
- **Selon** : `<condition> selon <source>` ne prouve la condition qu'avec les
  éléments de cette source (§17.5).
- **Négation** : `il n'est pas vrai que`, `il est faux que` ou `il est exclu que`,
  suivi d'une phrase complète : `il est exclu que l'article est soldé`. La phrase
  niée reste à l'indicatif, dans l'ordre de son modèle. La négation française
  `ne … pas` n'est pas lue comme une négation (§18.4).
- **Négation conditionnelle** : `sauf si`. `Conclusion si Conditions sauf si
  Exception.` équivaut à `Conclusion si Conditions et il n'est pas vrai que
  Exception.` :
  ```le
  une personne a droit à un préavis
  si la personne travaille pour une entreprise
      et il n'est pas vrai que la personne est en période d'essai
  sauf si la personne a commis une faute grave.
  ```
- **Quantification universelle** :
  ```
  pour tous les cas où
      <condition 1>
      <condition 2>
  il est avéré que
      <conséquence>
  ```
  `dans tous les cas où` est un synonyme de `pour tous les cas où`.

## 5. Agrégats
Un agrégat calcule une valeur à partir de l'ensemble complet des réponses à une
condition.
- **Opérateurs** : `somme`, `nombre` (aussi `compte`), `moyenne`, `minimum` (aussi
  `min`), `maximum` (aussi `max`), `liste`.
- **Forme** : `<variable> est la <opérateur> de chaque <variable> tel que <condition>`
  (`est le` pour un opérateur masculin ; `tel que`, `telle que`, `tels que` et
  `telles que` sont lus de la même façon).
- **Exemple** :
  ```le
  requête total est :
      un nombre N est la somme de chaque I tel que
          une personne verse I
      et N > 12.
  ```
  Avec les faits `Bob verse 10`, `Bob verse 5` et `Léa verse 20`, la réponse est
  `35 est la somme de chaque I tel que une personne verse I et 35 est supérieur à 12`.
  Les autres opérateurs donnent, sur les mêmes faits,
  `3 est le nombre de chaque I tel que une personne verse I`,
  `20 est le maximum de chaque I tel que une personne verse I` et
  `11,666666666666666 est la moyenne de chaque I tel que une personne verse I`.
- **Listes** : `une liste L est la liste de chaque I tel que une personne verse I`
  donne les réponses elles-mêmes, en liste, dans l'ordre où le système les trouve
  (l'ordre des faits et des règles qui les donnent) ; une valeur trouvée deux fois y
  figure deux fois. Sur les mêmes faits, la réponse est
  `[10, 5, 20] est la liste de chaque I tel que une personne verse I`. La liste de rien
  est la liste vide, `[]`. Voir `examples/moreExamples/language/aggregates/lists.le`
  (en anglais).
- **Rien à agréger** : quand aucune réponse ne satisfait la condition, la somme et le
  nombre valent 0, et la liste est `[]`. Le minimum, le maximum et la moyenne de rien
  n'existent pas : la condition échoue, et la règle ne donne pas de réponse.
- **Portée** : les conditions de `tel que` sont les lignes en retrait sous lui. Une
  ligne au niveau de l'agrégat lui-même (`et N > 12`) est une condition qui vient
  après l'agrégat. Il en va de même quand l'agrégat est la première condition, sur la
  ligne de l'en-tête, et dans une section de requête, dont le corps peut commencer par
  un agrégat (exemple ci-dessus).
- **Nommer la chose d'abord.** Dans
  `le plafond pour une composante est un montant P si P est le maximum de chaque V tel que la prestation de la composante est V`,
  aucune condition avant l'agrégat ne dit de quelle composante il s'agit : l'agrégat
  prend les prestations de toutes les composantes ensemble, et la règle donne une
  seule réponse, pour aucune composante précise. Nommez la composante d'abord
  (`si une demande a la composante et P est le maximum de chaque V tel que …`). Le
  vérificateur avertit pour la première forme (`unbound_aggregate_variable`).
- **Réponses et explications** montrent un agrégat comme une phrase, avec la valeur
  trouvée et les conditions, comme dans les exemples ci-dessus. La phrase garde les
  formes non contractées (`tel que une personne`, voir §18.2).

## 6. Variables et constantes
- **Variables** :
  - explicite : `*ma variable*` ;
  - implicite : `une personne`, `un montant`, `quelque personne`, `chaque personne`,
    `quelle personne` (aussi `quel`, `quels`, `quelles`), et aussi `la personne`
    (`le`, `la`, `les`, `l'`), mais **seulement comme reprise** (§6.0) ;
  - spéciales : `qui`, `quoi`, `quand`, `où`. La requête `qui est coupable.` demande
    une personne.
- **Constantes** :
  - noms propres et noms communs : `Alice`, `la société Dupont`, `le dégât des eaux` ;
  - textes : `"Bonjour"`, entre guillemets droits ;
  - nombres : `42`, `3,14`, `1.234,5` (virgule décimale, point des milliers, §18.5) ;
  - dates : `2023-10-27` (année, mois, jour, §7.1).

### 6.0 Groupes définis : reprise ou constante globale
Un groupe **indéfini** (`une personne`, `un montant`, `quelque lapin`) *ouvre* une
variable. Un groupe **défini** (`la personne`, `le lapin blanc`) n'en ouvre jamais :
il n'est une variable que si la *même phrase* a ouvert auparavant une variable de ce
nom. Sinon, c'est le nom d'une **constante globale** : l'individu
unique que désigne le groupe, écrit avec son article (`le lapin blanc`), le même dans
toutes les règles, tous les scénarios et toutes les requêtes du programme.

```le
un lapin est pressé
    si le lapin est en retard à une réunion.

une personne tombe dans le terrier
    si la personne suit le lapin blanc
    et le lapin blanc est en retard pour le goûter.
```
Dans la première règle, `le lapin` est la variable de la conclusion. La seconde règle
parle d'**un seul** lapin : `le lapin blanc` et `le goûter` sont des constantes. Le fait
de scénario `le lapin blanc est en retard pour le goûter` porte sur le même individu ;
avec `Alice suit le lapin blanc`, la requête `qui tombe dans le terrier` répond
`Alice tombe dans le terrier`.

Conséquences de cette règle :
- L'ordre compte, et pas seulement la présence du nom : le groupe qui ouvre la variable
  doit venir d'abord. Le système lit la conclusion d'une règle avant ses conditions,
  et les conditions de gauche à droite.
- Une reprise mal orthographiée (`la peronne`) ne devient pas une variable qui
  correspond à tout : c'est une constante que rien d'autre n'emploie, et la règle ne
  s'applique jamais.
- Pour employer un groupe défini comme variable sans que rien ne l'ouvre, nommez-le
  explicitement : `*le lapin blanc*` (§6.1).

### 6.1 Noms et types des variables
Un groupe variable a un **nom** et un **type**, si bien que plusieurs variables
peuvent partager un type tout en restant distinctes :
- **Type** = le **nom principal** du groupe ; le groupe entier est le **nom** de la
  variable. Le nom décide si deux groupes désignent la même chose, et le système
  l'affiche.
- **Qualificatif initial** : un ordinal (`premier`, `première`, `deuxième`, `second`,
  `seconde`, `troisième` … `dixième`) ou l'un des mots `autre`, `nouveau`, `nouvel`,
  `nouvelle`, `précédent`, `précédente`, `prochain`, `prochaine`, `suivant`,
  `suivante`, `actuel`, `actuelle`, `dernier`, `dernière`, `même`, `original`,
  `originale`, `unique`, `donné`, `donnée`, placé avant le nom. Un qualificatif marque
  une variable de même type mais distincte : `une première personne` et
  `une deuxième personne` sont **deux variables, toutes deux de type `personne`**. On
  la reprend avec le même qualificatif (`l'autre personne`, `la deuxième personne`).
  Les qualificatifs se placent avant le nom ; un adjectif placé après
  (`un jour antérieur`) fait partie du nom de la variable, dont le type devient
  `jour antérieur`.
- **Identifiant en capitales** : un nom court à la fin, une capitale seule ou un mot
  court en capitales, est le nom de la variable, et le ou les mots qui précèdent sont
  le type. `une personne X` et `une personne Y` sont deux variables de type `personne` ;
  de même `un nombre N` et `une date D`.
- **Types de plusieurs mots** (sans qualificatif initial ni identifiant final) : ils
  restent entiers. `une blessure corporelle` a le type `blessure corporelle`.
- **Cinq mots au plus.** Après l'article, un groupe variable a au plus cinq mots, sans
  compter un qualificatif initial. Le système lit un groupe plus long comme des mots,
  c'est-à-dire comme une constante.
- **Pas de trait d'union dans un trou.** Un nom composé avec trait d'union entre
  astérisques (`*un rendez-vous*`) n'est pas lu comme un trou : le modèle ne sert à
  rien, et le vérificateur signale les phrases qui devaient lui correspondre.
  Choisissez un nom sans trait d'union (`*une réunion*`).
- Quand le *même* groupe revient (`une première personne` … `la première personne`), il
  désigne le même individu.

### 6.2 Contrôle des types
Le système se sert du **type** d'une variable (§6.1) pour rejeter des valeurs qui ne
sont pas de ce type. Le contrôle est **tardif** : il a lieu quand l'argument a une
valeur. Il est **tolérant** : il ne rejette une valeur qu'en cas de conflit clair, et
accepte toujours une valeur de type inconnu. Le système cherche les faits `est un` de
la **base de connaissances** et ceux des scénarios de la **session** en cours.

- **Valeurs individuelles.** Une valeur a un type connu quand un fait `est un`, comme
  `ce paiement est un paiement`, le lui donne. Le système n'accepte une telle valeur dans
  un trou de type `T` que si la valeur *est un* `T` : directement, par la taxonomie, ou
  parce que les noms principaux sont les mêmes. Il **rejette** une valeur déclarée
  `paiement` dans un trou de type `montant`, et accepte partout une valeur sans type
  connu.
- **Valeurs qui sont des types.** Une valeur peut être elle-même un *type*, comme dans
  le raisonnement taxonomique. Elle doit alors être un sous-type du type du trou, mais
  seulement si ce type fait partie de l'ontologie.
- **Types universels.** `any` et les types universels `thing`, `object`, `entity`,
  `asset`, `element` acceptent toutes les valeurs. Ces noms sont anglais : en Français
  Logique, `*une chose*` est un type ordinaire, que la tolérance du contrôle rend
  rarement gênant.
- **Séparer les règles qui concluent la même relation.** Quand les conclusions de
  deux règles concluent une relation mais déclarent des **types d'arguments
  différents**, le type sépare les règles : une règle pour un `paiement` ne s'applique
  pas à une valeur déclarée `montant`. Le système ne contrôle ainsi la conclusion d'une
  règle **que si les modèles ne s'accordent pas** sur le type d'un trou.

Dans une explication, le système montre un contrôle de type comme la phrase qu'il
vérifie, par exemple `ce paiement est un paiement`.

### 6.3 Une variable dans un fait : « chaque », non « un certain »
Un groupe indéfini (`une personne`, `un montant`, `quelque personne`) ouvre une
variable dans toutes les phrases. Le sens de la variable dépend de sa position :

- **Dans une condition**, une variable absente de la conclusion veut dire « il en
  existe un » : `une personne est heureuse si la personne possède un chat` est vrai
  quand la personne possède au moins un chat.
- **Dans la conclusion d'une règle, et dans un fait**, elle veut dire « chaque ». Le
  fait `une personne aime les chats.` dit que chaque personne aime les chats ;
  `quelque personne aime les chats.` a le même sens, bien que « quelque » ne veuille
  pas dire « chaque ». La requête `42 aime les chats` réussit avec l'un ou l'autre fait.

LE n'a pas de fait qui veuille dire « un individu, dont on ignore le nom, aime les
chats ». Pour dire qu'un tel individu existe, donnez-lui un nom (`Marie aime les
chats.`). Pour dire que la phrase est vraie de chacun, écrivez une règle avec une
condition, afin que le lecteur voie qu'elle est générale :

```le
une personne aime les chats
    si la personne est résidente du village.
```

Le vérificateur avertit pour un fait à variable (`single_variable_fact`), dans la base
de connaissances comme dans un scénario, et pour une règle dont aucune condition ne
nomme une variable de la conclusion (`unnamed_conclusion_variable`). Voir le guide
[Warnings](../guide/warnings.md) (en anglais). `toute personne` n'est pas une
variable : le système lit les deux mots comme le nom d'un individu.

N'employez pas `quelque` dans un fait ou dans la conclusion d'une règle : un autre
système qui lit LE peut lui donner le sens « il en existe un », et le même programme
donnerait alors des réponses différentes dans les deux systèmes.

## 7. Calculs et comparaisons
- **Opérations** : `+`, `-`, `*`, `/`, `( )`, la division entière `//` et le reste
  `mod` (`S = B // 3 + B mod 3`). Le code des contrats qui garde un nombre fixe de
  décimales emploie ces opérations.
- **Fonctions arithmétiques** : `ceiling`, `floor`, `round`, `truncate`, `integer`,
  `abs`, `sign` et `sqrt`, chacune avec un argument entre parenthèses, et `min` et
  `max`, avec deux (voir plus bas) : `M = round(N * 0,55 * 100) / 100`. Ces noms
  restent anglais. Prolog les calcule avec `is/2` pendant la requête.
- **Nombres** : virgule décimale et point des milliers (`0,55`, `1.234,5`) ; dans une
  liste, une espace après chaque virgule (`[1, 5, 9]`), pour que la virgule ne soit
  pas lue comme décimale (§18.5).
- **Constantes et fonctions comme opérandes** : le nom d'une constante (§2.3) et une
  fonction sans son dernier trou (§2.4) peuvent être des opérandes, comme dans
  `un total T = le prix d'une tasse de 200 ml + le droit fixe`.
- **Comparaison** : `=`, `>`, `<`, `>=`, `<=`, `==`, `!=` (`==` est `est égal à`,
  `!=` est `est différent de`). Une formule peut figurer **de chaque côté** :
  `N mod 3 = 2`, `2 = N mod 3` et `N mod 3 est égal à 2` calculent tous `N mod 3`. Quand
  un côté n'a pas encore de valeur, `=` lui donne la valeur de l'autre, comme dans
  `R = N mod 3`. Le système compare tels qu'ils sont écrits les valeurs qui ne sont pas
  des formules (noms, textes, dates).
- **Noms de variables dans les calculs** : dans une expression arithmétique, le
  système ne prend un mot pour une variable que si c'est un **identifiant** (une
  capitale seule ou un mot court en capitales, §6.1), comme dans `M = R * 0,2`. Un mot
  en minuscules (`montant`) fait partie d'un *type*, pas d'un nom de variable. Employez
  des identifiants pour les variables des calculs.
- **Modèles du système** (chacun existe au masculin et au féminin, quand il en a un ;
  les deux formes ont le même sens) :

  | Modèle | Pour |
  |---|---|
  | `*V1* est égal à *V2*` / `est égale à` | toutes les valeurs |
  | `*V1* est différent de *V2*` / `est différente de` | toutes les valeurs |
  | `*V1* est supérieur ou égal à *V2*` / `est supérieure ou égale à` | les nombres |
  | `*V1* est inférieur ou égal à *V2*` / `est inférieure ou égale à` | les nombres |
  | `*V1* est supérieur à *V2*` / `est supérieure à` | les nombres |
  | `*V1* est inférieur à *V2*` / `est inférieure à` | les nombres |
  | `*V1* est postérieur ou égal à *V2*` / `est postérieure ou égale à` | les dates |
  | `*V1* est antérieur ou égal à *V2*` / `est antérieure ou égale à` | les dates |
  | `*V1* est postérieur à *V2*` / `est postérieure à` | les dates |
  | `*V1* est antérieur à *V2*` / `est antérieure à` | les dates |
  | `*V1* est *V2* jours après *V3*` | les dates et les nombres |
  | `*V1* est *V2* mois après *V3*` | les dates (mois civils) |
  | `*V1* est connu` / `est connue` | toutes les valeurs |
  | `*V1* est le cas` | une phrase |
  | `*V1* est dans *V2*` / `figure dans` | un élément d'une liste |
  | `*V1* commence par *V2*` | les textes |
  | `le minimum de *V1* et *V2* est *V3*` | les nombres |
  | `le maximum de *V1* et *V2* est *V3*` | les nombres |

  - **`mois après`** : quand V3 et V2 sont connus, le système calcule V1 en gardant le
    jour du mois si le mois d'arrivée l'a, et sinon le dernier jour du mois :
    `une date D est 6 mois après le jour` donne 2001-02-28 pour le 2000-08-31. Quand les
    deux dates sont connues, V2 est le nombre de mois PLEINS qui les séparent. Écrivez
    un délai comme
    `une limite est 6 mois après la date et l'autre date est antérieure ou égale à la limite`,
    et non comme « 183 jours ».
  - **`est le cas`** prouve la phrase que contient une variable : `la phrase est le cas`.
  - **`est dans`** : `5 est dans [1, 5, 9]` est vrai.
- **`min` et `max`** prennent deux arguments entre parenthèses, séparés par une
  virgule : `le paiement = min(le montant après franchise, le plafond)`. Ce sont aussi
  des fonctions arithmétiques : leurs arguments peuvent être des calculs, des fonctions
  (§2.4) et des constantes (§2.3), et l'une peut figurer dans l'autre :
  `P = min(max(R - la franchise, 0), le plafond)`. Un mot `min` ou `max` qui n'est pas
  suivi d'une parenthèse est un mot ordinaire. Les conditions
  `le minimum de A et B est C` et `le maximum de A et B est C` ont le même sens et
  restent valides, mais LE pour LPS ne sait pas les traduire : dans un programme pour
  LPS, écrivez `min` et `max`. Les expressions de montant du §19.4
  (`à concurrence de`, `moins`, `le moins élevé des deux`) s'écrivent avec ces
  fonctions.

### 7.1 Dates et comparaisons de dates
Le Français Logique traite une date comme une valeur à part entière, comme un nombre ou
un nom :
- **Écriture** : année, mois, jour, avec des tirets : `2021-10-09` est le 9 octobre
  2021. Les formes `09/10/2021` et `9 octobre 2021` ne sont pas des dates (§18.6).
  Les réponses montrent une date sous la même forme.
- **Représentation** : le système reconnaît une date en lisant le document et la garde
  sous la forme `date(Année, Mois, Jour)`, par exemple `date(2021, 10, 9)`.
- **Type** : `date` est un type ordinaire. Quand un modèle déclare une variable comme
  `*une date*`, le système ajoute le type `date` aux types du programme
  (`le_type/1`, §13).
- **Comparaisons** : les modèles du système `est postérieur à` (`le_gt`),
  `est antérieur à` (`le_lt`), `est postérieur ou égal à` (`le_ge`) et
  `est antérieur ou égal à` (`le_le`), au masculin ou au féminin, comparent deux dates
  dans l'ordre du temps. Chacun devient un opérateur de comparaison standard de Prolog
  (`@>`, `@<`, `@>=`, `@=<`), qui ordonne correctement les termes `date(A, M, J)`.
  `2001-07-31 est postérieure à 2000-01-31` est vrai. Les opérateurs `>`, `<`, `>=` et
  `<=` comparent aussi des dates, comme dans `et D >= 2019-04-01`.

## 8. Taxonomie (ontologie)
- **Hiérarchie** : `<sous-type> est un <super-type>` ou `<sous-type> est une <super-type>`,
  dans une section `la taxonomie est :` (ou `l'ontologie est :`).
- **Exemple** :
  ```le
  la taxonomie est :
      un étudiant est une personne.
      un chat est un animal.
  ```

## 9. Mots ignorables
Quand il compare une phrase à un modèle, le système ignore certains mots de remplissage,
pour qu'on puisse écrire la phrase naturellement :
- les articles `un`, `une`, `le`, `la`, `les` ;
- les formes de *être* `sont`, `était`, `étaient`, `fut`, `furent`, `été` ;
- les formes d'*avoir* `a`, `ont`, `avait`, `avaient`.

`est` n'est pas ignorable : c'est le mot central des phrases `... est ...` (§2.4, §7).

## 10. Commentaires
- **Commentaire de ligne** : `%` ou `#`. Pas encore disponible en Français Logique :
  `#` avant la première phrase (`la langue cible est : prolog.`) ; le programme entier
  est alors lu comme de l'anglais et refusé. Après la première phrase, `#` fonctionne ;
  `%` fonctionne partout.
- **Commentaire de bloc** : `/* ... */`.

**Mentions.** Un commentaire qui commence par l'un des mots `Copyright`, `©`, `(c)`,
`Licence`, `Avertissement`, `Avis juridique` ou `Mentions légales` (catégorie
`notice` de `i18n/keywords.csv`) est une **mention**. Une mention continue jusqu'à la
ligne de commentaire vide suivante et n'a aucun effet sur le programme. Elle sert au
droit d'auteur, à la licence ou à un avertissement :

```le
% Copyright 2026 Exemple SARL. Tous droits réservés.
% Licence Apache, version 2.0.
%
% Un commentaire ordinaire.
```

Un document lisible du programme (**Fichier → Enregistrer comme document lisible…**)
omet les commentaires ordinaires, qui peuvent être des notes privées de l'auteur, mais
montre toujours les mentions. Voir
[Readable documents](../guide/readable-documents.md) (en anglais).

## 11. Méta-modèles
Un modèle peut prendre une phrase entière comme argument.
- **Mots-clés** : `dit`, `que`.
- **Exemple** : le modèle `*une personne* dit que *une phrase*` et la règle
  ```le
  une personne est coupable
      si une autre personne dit que la personne est coupable
      et l'autre personne est fiable.
  ```
  Avec `Léa dit que Bob est coupable` et `Léa est fiable`, la requête
  `qui est coupable` répond `Bob est coupable`.
- **Il est avéré que** : ouvre la conséquence d'une quantification universelle (§4).

## 12. Tests et réponses attendues
Un scénario peut énoncer les réponses qu'une requête doit donner ; le lanceur de tests
les contrôle.
- **Forme** : `<requête> attend les réponses ["Réponse 1", "Réponse 2"] et les inconnues ["Inconnue 1"].`
  La partie `et les inconnues [...]` est facultative (aussi `et inconnues`). Les mots
  `les réponses` le sont aussi : `pair attend ["4 est pair"].`
- **Les réponses, quelles que soient les inconnues** :
  `<requête> attend les réponses ["Réponse 1"] et quelles que soient les inconnues.`
  (aussi `et toutes inconnues`). Sans partie sur les inconnues, un test dit aussi que
  les réponses ne dépendent d'aucune inconnue. Avec `et quelles que soient les
  inconnues`, le test ne contrôle que les réponses : une réponse qui dépend
  d'inconnues réussit, quelles qu'elles soient. Cette forme sert quand on attend un
  changement de ce dont dépend une réponse, mais pas de la réponse, par exemple dans un
  programme dont toutes les conditions ne sont pas encore des règles.
- Le test nomme directement la requête, **sans** le mot `requête` devant. (Le système
  signale un mot de section en tête comme un test mal placé.)
- **Requêtes d'inversion** (§17.7) : elles énoncent leurs ensembles minimaux de
  changements attendus :
  `<requête> attend les changements [["ajouter : <fait>"], ["retirer : <fait>", "ajouter : <fait>"]].`
- **Écriture des réponses attendues.** Chaque réponse s'écrit comme l'éditeur
  l'affiche. Les contractions et les élisions peuvent s'écrire sous la forme du
  français (`naît au Royaume-Uni`, `il n'est pas vrai que`) ou sous la forme non
  contractée des réponses (`naît à le Royaume-Uni`) : les deux réussissent (§18.2). Un
  nombre s'écrit avec la virgule décimale, sans séparateur de milliers (`2400,5`).
- **Quand ils s'exécutent** : le lanceur de tests (`runTests`, `runTestsFor/2`)
  exécute tous les tests. La vérification, que l'éditeur fait à chaque chargement,
  les exécute aussi, dans un temps limité (le réglage Prolog
  `le_verify_tests_seconds`, 5 secondes par défaut). Quand le temps est écoulé, le
  système arrête le test en cours et signale une fois, par un avertissement
  `tests_not_run`, les tests qui n'ont pas tourné ; un programme à nombreux scénarios
  s'ouvre ainsi rapidement. Le lanceur exécute tous les tests en entier.
- **Nombres à décimales.** Quand un nombre attendu a des décimales, une réponse réussit
  si son nombre, arrondi à ce nombre de décimales, est le nombre attendu :
  `["le remboursement mensuel minimal est 2398,20"]` réussit quand la réponse est
  2398,2021006110276. On écrit ainsi un montant au centime, comme les tests d'autres
  systèmes de règles. Les calculs du système gardent tous les chiffres ; un nombre
  entier (`2398`) se compare exactement.
- **Exemple** :
  ```le
  scénario alice est :
      John naît au Royaume-Uni à 2021-10-09.
      2021-10-09 est postérieure à l'entrée en vigueur.
      Alice est la mère de John.
      Alice possède la citoyenneté britannique à 2021-10-09.
      un attend les réponses ["John acquiert la citoyenneté britannique à 2021-10-09"].
  ```

## 13. Prédicats du système
Le Français Logique fournit plusieurs prédicats intégrés, c'est-à-dire des relations que
le système définit lui-même. Un programme les emploie par le mot-clé `prolog` (§15.6) ;
ils lui permettent aussi de s'interroger sur lui-même. Leurs noms sont ceux de Prolog,
dans toutes les langues.

- **`le_my_kb(KB)`** : le nom de la base de connaissances en cours.
- **`le_my_id(ID)`** : l'identifiant de la règle ou du fait que le système emploie.
- **`le_type(Type)`** : vrai quand `Type` est un type que l'ontologie ou les modèles
  définissent.
- **`is_a(Sous-type, Super-type)`** : vrai quand le premier est sous le second dans la
  taxonomie.
- **`le_source_element(RuleID, Designator, Goal)`** : la condition d'une règle numérotée
  que désigne chaque repère (comme `1.1.a`).
- **`le_source_section(SectionName, RuleID)`** : la section de chaque règle (§3.1) ; une
  règle sans marqueur au-dessus d'elle est dans `main`.
- **`le_source_info(Ref, Start, End, ID)`** : l'emplacement dans le fichier source
  (premier et dernier caractère) et l'identifiant de la règle ou du fait.
- **`le_issue(Severity, Type, Description, Fix, Start, End)`** : un problème, erreur
  ou avertissement, que le système a trouvé en lisant ou en contrôlant le programme.
- **`le_dict(dict(FunctorArgs, NamedTypes, WordsAndVars))`** : un modèle dans la forme
  interne du système.
- **`le_kb(Name)`** : le nom que la source donne à la base de connaissances.
- **`scenario(Name, Facts)`** : les faits d'un scénario nommé.
- **`query_info(Name, Goal, Items)`** : ce que le système sait d'une requête nommée.
- **`le_expected(QueryName, ScenarioName, ExpectedAnswers)`** : les réponses qu'une
  requête doit donner dans un scénario.
- **`ontology(Content)`** : la section d'ontologie telle qu'elle est écrite.

## 14. Ressources incluses
Un programme peut inclure d'autres programmes LE avec un en-tête
`comprend ces ressources :`.
- **Forme** :
  ```le
  la base de connaissances frais comprend ces ressources :
      regles_frais, regles_communes.
  ```
- **Ressources** : un chemin de fichier relatif au programme (`regles_frais`) ou une
  adresse web (`https://le2.logicalcontracts.com/source/royal_family`). L'extension
  `.le` est facultative.
- **Effet** : le système ajoute les règles, les faits, les modèles et l'ontologie
  inclus à la base de connaissances qui les inclut, et s'en sert pour répondre. Il
  ignore les scénarios et les requêtes d'une ressource incluse ; pour les obtenir,
  employez `comprend ces scénarios :` (§14.3).
- **Langue** : une ressource se lit dans sa propre langue, celle de sa première
  phrase, et ses modèles doivent correspondre aux phrases du programme qui l'emploie.
  Pas encore disponible en Français Logique : l'inclusion d'une ressource écrite dans
  une autre langue ; un programme français qui inclut un fichier anglais reçoit une
  erreur `unknown_section` sur ce fichier.
- **Transitivité** : une ressource incluse peut en inclure d'autres. La longueur de la
  chaîne est limitée (le réglage Prolog `le_include_max_depth`, 5 par défaut). Une
  ressource incluse deux fois, ou un cercle d'inclusions, est détecté, et la ressource
  est sautée. Le chemin de chaque ressource se lit **par rapport au fichier qui
  l'inclut** (son dossier, ou son dossier sur le web).
- **Restriction des chemins locaux** : un fichier du même ordinateur ne peut être inclus
  que s'il est sous le dossier du fichier qui l'inclut, ou s'il est lisible par tous
  sur le serveur, comme le permet `restricted_paths` ; sinon, le système signale
  `restricted_resource`. La restriction ne vaut pas pour une ressource à une adresse
  `http(s)` d'un autre ordinateur.
- **Positions dans le source** : chaque ressource `.le` incluse a sa propre plage de
  positions de caractères (un multiple de `le_grammar:resource_offset_unit/1`,
  `le_kbs:resource_base/2`), si bien que le système ne confond jamais les
  enregistrements d'une ressource (début et fin d'une règle, identifiants, problèmes,
  origine d'un fait) avec ceux du document qui l'inclut. Chaque réponse de l'adresse
  `/leapi` du serveur marque une plage de ressource par `resource`, `resourceExample`,
  `resourceLine`, `resourceStart` et `resourceEnd`
  (`le_kbs:annotate_resource_ranges/2`). Pour une étape d'explication, un nœud du graphe
  et **Afficher la définition**, l'éditeur ouvre alors la ressource à cette ligne dans
  un nouvel onglet. L'éditeur montre les problèmes d'une ressource sur la section
  `comprend ces ressources :`, et un message imprimé donne le fichier et la ligne :
  `(temporal.le, line 1)`.

### 14.1 Ressources Prolog (`.pl`)
Une ressource dont le nom se termine par `.pl` (fichier ou adresse web) est une
**ressource Prolog**. Elle donne à une base de connaissances un fichier de faits et de
prédicats Prolog, par exemple une grande table de correspondance. Le programme LE s'en
sert à travers une *couche mince* : quelques modèles, et des règles dont les
conditions sont des buts `prolog` (§15.6). Le programme principal inclut la couche, et
la couche inclut le fichier `.pl`. Avec un fichier `codes_postaux.pl` qui contient
`code_region(69001, 'Auvergne-Rhône-Alpes').` :
```le
la langue cible est : prolog.

la base de connaissances couche comprend ces ressources :
    codes_postaux.pl.

les modèles sont :
    *un code postal* se trouve dans *une région*.

la base de connaissances couche comprend :
    un code postal se trouve dans une région si
        prolog code_region(le code postal, la région).
```
La requête `69001 se trouve dans quelle région` répond
`69001 se trouve dans Auvergne-Rhône-Alpes`.
- **Le système stocke les clauses du fichier sans jamais l'exécuter** (jamais de
  `consult`). Il les range dans un module à part, nommé d'après le contenu du fichier,
  qu'une session de raisonnement importe. Au chargement, il n'obéit qu'à trois
  directives : `dynamic/1`, `discontiguous/1` et `use_module(library(...))`. Il retire
  une directive `:- module(...)`, avec un avertissement, et charge les clauses qui
  suivent ; il saute toutes les autres directives, avec un avertissement. Un fichier
  `.pl` venu d'ailleurs ne peut donc pas exécuter de code du seul fait qu'un programme
  l'inclut.
- **Sécurité pendant une requête** : `library(sandbox)` contrôle chaque but d'une
  condition `prolog` avant son exécution. Les prédicats de LE lui-même passent, parce
  qu'ils ne font que lire. Une installation qui fait confiance à ses programmes peut
  arrêter ce contrôle en mettant le réglage Prolog `le_sandbox_prolog` à `false`.
- **Un seul chargement** : le système recharge un fichier `.pl` quand sa date de
  modification est plus récente, et ne télécharge un `.pl` à une adresse web qu'une
  fois par exécution du serveur.
- Voir `examples/moreExamples/language/includes/prolog_resources/` (en anglais).

### 14.2 Bibliothèques fournies (`lib/`)
Une bibliothèque est une ressource LE ordinaire du dossier `lib/`, que le système
copie dans le dossier du programme qui l'inclut (`le_migration:copy_library/2` fait la
copie pour les traducteurs).

Pas encore disponible en Français Logique : les bibliothèques sont écrites en anglais,
et un programme français ne peut pas les inclure (§14). Ce sont :
- **`lib/temporal.le`** (+ `temporal.pl`) : dates, périodes, âges, mois civils, durées
  ISO 8601 (`"P12M"`), moments (`"2026-03-01T14:30"`), rythmes, et heures de
  verrouillage Bitcoin ;
- **`lib/text.le`** (+ `text.pl`) : textes (joindre, longueur, contient, se termine
  par, découper) ;
- **`lib/maths.le`** (+ `maths.pl`) : la puissance (`the power of *a number* to *an exponent* is *a result*`) ;
- **`lib/feel.le`** (+ `feel.pl`) : les fonctions intégrées de FEEL, la langue
  d'expressions de DMN ;
- **`lib/lists.le`** (+ `lists.pl`) : construire une liste élément par élément ;
- **`lib/deontic.le`** : obligations, permissions, interdictions et droits ;
- **`lib/lomo.le`** (+ `lomo.pl`) : les mots de LOMO, l'ontologie des obligations
  juridiques des institutions européennes.

La référence anglaise ([language.md](language.md) §14.2) donne les modèles de chacune.
Dans un programme français, les calculs de dates courants se font avec les modèles du
système `est … jours après` et `est … mois après` (§7), et les autres avec un but
`prolog` (§15.6).

### 14.3 Scénarios d'autres fichiers (`comprend ces scénarios :`)
Un programme peut prendre ses scénarios et ses requêtes dans un autre fichier, avec un
en-tête `comprend ces scénarios :` (aussi `inclut ces scénarios :`).
- **Forme** :
  ```le
  la base de connaissances frais comprend ces scénarios :
      cas_frais.
  ```
- **Noms de fichiers** : comme pour `comprend ces ressources :` (§14), avec les mêmes
  chemins, la même limite de chaîne, la même restriction des chemins locaux et la même
  extension `.le` facultative.
- **Effet** : le système lit chaque fichier en entier. Il garde ses scénarios et ses
  requêtes, avec leurs lignes `attend`, et tout ce que garde `comprend ces
  ressources :` (règles, faits, modèles, ontologie).
- **Un fichier de scénarios peut inclure les règles qu'il teste.** Écrivez
  `comprend ces ressources :` dans le fichier de scénarios ; on peut alors aussi
  l'ouvrir et l'exécuter seul. Quand le programme inclut les mêmes règles, le système
  ne les lit qu'une fois. Par exemple, le fichier `cas_frais.le` :
  ```le
  la langue cible est : prolog.

  la base de connaissances cas_frais comprend ces ressources :
      regles_frais.

  scénario urgent est :
      le dossier A est urgent.
      frais attend les réponses ["les frais de le dossier A sont 50"].

  requête frais est :
      les frais de quel dossier sont quel montant.
  ```
  (La réponse attendue garde la forme non contractée `de le dossier A`, celle que
  montre une réponse, §18.2.)
- **Les scénarios d'une ressource ne sont pas inclus.** Quand le fichier de scénarios
  inclut une ressource, le système ignore les scénarios et les requêtes de cette
  ressource ; quand il a sa propre ligne `comprend ces scénarios :`, le système garde
  aussi ceux-là.
- **Ordre** : les scénarios du programme d'abord, puis les scénarios inclus. Une
  exécution qui ne choisit pas de scénario prend le premier.
- **Les noms doivent différer.** Deux scénarios, ou deux requêtes, de même nom
  provoquent l'erreur `included_case_clash` sur la ligne `comprend ces scénarios :`,
  avec les deux emplacements.
- **Tests** : les tests des scénarios inclus s'exécutent avec ceux du programme. La
  suite de tests (`runTests`) n'exécute un fichier de scénarios qu'à travers le
  programme qui l'inclut, quand ce programme est dans le même dossier ou au-dessus.
- **L'éditeur** : la liste des scénarios montre les scénarios inclus ;
  **Afficher la définition** sur un nom de fichier ouvre le fichier ; les problèmes
  d'un fichier de scénarios apparaissent sur la ligne `comprend ces scénarios :`.
- Voir `examples/moreExamples/language/includes/scenarios/` (en anglais) et
  `testing/test_include_scenarios.pl`.

### 14.4 Trois façons d'utiliser le texte d'un autre fichier
Un document peut employer le texte d'un autre fichier de trois façons :

| | `comprend ces ressources :` | `étend` | Fichier `.lps` compagnon |
|---|---|---|---|
| Où | LE ordinaire et LE pour LPS | LE pour LPS ; le LE ordinaire lit la ligne, mais seuls les contrôles LPS s'en servent | LPS2 seulement |
| Comment le document le demande | Une section avant la base de connaissances | `la base de connaissances X étend B.` | Il ne le demande pas : LPS2 emploie `foo.lps` avec `foo.le` parce que les deux fichiers ont le même nom |
| Où est le logiciel | LE2 `le_kbs.pl`, `fetch_resources/3` | LE2 `le_kbs.pl`, `fetch_base/4` ; contrôles dans `le_lps.pl` | LPS2 `src/edges/lps_le.pl` |
| Ce que le document reçoit | Les modèles, les règles, l'ontologie et les ressources du fichier ; pour LPS, aussi les phrases `initialement` et les réglages | Seulement l'accord : modèles, lois, contraintes et règles intemporelles | Des clauses LPS et Prolog : `display/2`, `findall`, les réglages du moteur |
| Ce qu'il ne reçoit pas | Les scénarios et les requêtes | Les scénarios, les requêtes, les phrases `initialement` et les réglages | — |
| Particularités | Une ressource `.pl` donne des clauses Prolog aux buts `prolog` (§14.1), pour le raisonneur de LE2 seulement | `cette loi remplace la loi L de B.`, et les avertissements `lps_replaces` et `lps_extends_clash` | — |

`comprend ces scénarios :` (§14.3) est une quatrième façon : elle reçoit tout ce que
reçoit `comprend ces ressources :`, plus les scénarios et les requêtes (et, pour LPS,
les phrases `initialement` du fichier, qui décrivent un cas).

### 14.5 Le contexte des faits : `le contexte des faits comprend ces ressources :`
Un texte n'emploie souvent pas les mots des règles : une annonce de boutique dit
« Tee shirt », là où les règles disent « la sorte du vêtement est T-shirt ». Le
**contexte des faits** est la connaissance qui relie les deux vocabulaires. Le système
ne s'en sert que pour lire des faits dans un texte.

**Forme.**
```le
le contexte des faits comprend ces ressources :
    fond/mots.
```
- Les noms s'écrivent comme pour `comprend ces ressources :` (§14).
- Chaque nom est un programme LE ordinaire, un **programme de contexte**, que l'on peut
  ouvrir, vérifier et tester seul.
- Un programme reçoit le contexte des faits qu'il nomme et celui que nomment les
  programmes qu'il inclut.

**Ce que le système en fait.**
- **Le système ne raisonne pas avec un programme de contexte.** Une requête, un test,
  une vue et une exportation donnent le même résultat qu'en l'absence de la section.
- **Écrivez-le en français…** (dans l'**Éditeur de scénarios**), l'assistant de
  l'éditeur et les outils pour d'autres assistants s'en servent ainsi :
  1. Ils donnent au lecteur (un modèle de langage) les modèles de scénario du
     programme et les **modèles de relevé** du contexte.
  2. Le lecteur écrit chaque fait que le texte énonce dans un modèle de scénario du
     programme, puis écrit aussi, dans les modèles de relevé, ce que dit le texte, en
     mots proches de ceux du texte. Il ne devine pas de faits que le texte n'énonce pas
     et ne choisit pas entre deux valeurs que le texte donne.
  3. Le système exécute chaque programme de contexte sur ces faits, dans l'ordre de la
     section ; chacun reçoit aussi les faits qu'ont donnés les précédents.
  4. Le système ne renvoie que des faits des modèles de scénario du programme, jamais
     les faits de relevé.

Ce document a vérifié en français la lecture de la section et les contrôles du
vérificateur, pas le passage de lecture par un modèle de langage.

**Les trois sortes de modèles d'un programme de contexte.**

| Sorte | Ce que c'est | Exemple |
|---|---|---|
| Modèle de relevé | Ce qu'un lecteur peut écrire à partir d'un texte ; marqué `; indéfini` dans le programme de contexte | `*un article* est appelé *un nom*; indéfini.` |
| Connaissance propre | Faits et règles du contexte | `*un nom* désigne la sorte *une sorte*.` |
| Modèle partagé | Un modèle du programme principal, avec les mêmes mots, que les règles du contexte concluent | `la sorte de *un article* est *une sorte*.` |

Les valeurs d'un fait de relevé se comparent en minuscules : écrivez en minuscules les
mots d'un programme de contexte (`"tee shirt" désigne la sorte T-shirt.`).

**L'origine de chaque fait.** Chaque fait qu'un programme de contexte donne porte les
compléments du §17.1 : `selon` donne le nom de la base de connaissances du programme
de contexte, `au motif que` le nom de la règle, et `confer` le passage du texte que
cite le fait de relevé.

**Présomptions.** Une règle toujours vraie est un **pont** (« le PVC est du
polychlorure de vinyle ») ; une règle vraie tant que le texte ne dit pas le contraire
est une **présomption** (« un T-shirt est d'un tissu léger »). Les deux s'écrivent de
la même façon. Mettez les présomptions dans un programme de contexte à part : chaque
fait dit alors quelle sorte de règle l'a donné, et la preuve restreinte à une source du
§17.5 donne deux lectures, sans et avec présomptions.

**Quand les faits divergent.** L'étape de lecture applique ces règles, sans changer le
raisonneur :
- **Un fait que le texte énonce l'emporte sur un fait qu'une règle de contexte donne.**
  Pour un modèle à une valeur (un modèle de `les fonctions sont :`, §2.4), le système
  ne renvoie pas la valeur d'une règle de contexte quand le texte en énonce une autre ;
  il montre une note.
- **Deux règles de contexte qui donnent deux valeurs** d'un modèle à une valeur
  donnent des **alternatives** : le système ne choisit pas, garde chaque valeur à part
  avec les faits qui en dépendent, et pose une question à la personne qui relit les
  faits.
- **Deux valeurs énoncées par le texte** d'un modèle à une valeur donnent aussi des
  alternatives, avec le passage de chacune.
- **Les alternatives donnent plusieurs scénarios**, chacun avec une valeur de chaque
  alternative. Si tous donnent la même réponse, c'est la réponse ; sinon, chaque
  réponse repose sur sa valeur, et l'explication le montre. L'opération
  `applyFactsBackground` donne les alternatives.
- Pour faire passer une règle de contexte avant une autre, écrivez l'ordre dans le
  programme de contexte : une cascade `sinon` (§17.2) ou une condition sur les faits de
  relevé.

**Le vérificateur** montre ces avertissements sur la ligne de la section :

| Avertissement | Sens |
|---|---|
| `background_missing` | Le système ne trouve pas ou ne peut pas charger un programme de contexte. |
| `background_decides` | Une règle de contexte conclut un modèle que concluent les règles du programme. Un contexte ne doit pas décider la réponse. |
| `background_unread_value` | Une règle de contexte conclut une valeur qu'aucune règle du programme ne lit. |
| `background_unused_noted` | Aucune règle du contexte ne lit un modèle de relevé. |
| `background_shares_nothing` | Le contexte ne conclut aucun modèle du programme. |
| `background_without_source` | Une règle de contexte n'a pas de source (`avec pour source`, §15.5). |

Voir `examples/moreExamples/language/includes/facts_background/` (en anglais).

### 14.6 Ontologies publiées (`examples/ontologies/`)
Une **ontologie** est une table publiée de mots et de leurs liens, dont le principal
est « est une sorte de ». LE2 fournit **WordNet** (Open English WordNet 2025), un
dictionnaire de l'anglais, à travers `examples/ontologies/wordnet.le`. Le module est
`le_ontology.pl`, dont les prédicats ne font que lire les tables.

Pas encore disponible en Français Logique : WordNet est un dictionnaire anglais, et
`wordnet.le` est écrit en anglais, si bien qu'un programme français ne peut pas
l'inclure (§14). Un but `prolog` (§15.6) peut appeler les prédicats de
`le_ontology.pl` ; la référence anglaise ([language.md](language.md) §14.6) décrit les
modèles, le téléchargement et le cache.

## 15. Extensions de LE
Cette section porte sur des fonctions qui ne sont pas parmi les constructions de base
décrites plus haut. Trois d'entre elles font partie du LE de base et sont décrites
ici : les règles `seulement si` (§15.1), les étiquettes de règle avec leur provenance
(§15.5) et les buts `prolog` intégrés (§15.6). Les autres constructions de cette section
sont les relatives (§15.2), `sauf si` à l'intérieur des conditions (§15.3), les
alternatives groupées `une des conditions suivantes :` / `l'une quelconque des
conditions suivantes :` / `au moins une des conditions suivantes :` / `toutes les
conditions suivantes :` (§15.4), les corps de règle numérotés (§15.5) et
l'enchaînement prépositionnel (§15.7). Elles demandent le module propriétaire
`le_extensions.pl`, installé là où Logical English est proposé comme service hébergé ;
sans lui, elles ne sont pas disponibles. [LE Extensions](extensions.md) (en anglais) les
décrit, avec les mêmes numéros de section.

### 15.1 Règles `seulement si` (conditions nécessaires)
`Conclusion seulement si Conditions.` (aussi `uniquement si`) dit que les conditions
sont **nécessaires** à la conclusion. C'est la règle lue dans l'autre sens : le système
change la phrase en la règle « contraire-de-la-conclusion si il n'est pas vrai que
Conditions ».
- Quand le modèle de la conclusion déclare une forme `; opposé :`, la règle dérivée
  conclut cette forme : le programme peut dire directement `nous ne paierons pas X`
  quand une condition du paiement manque.
- Sans forme contraire déclarée, la conclusion est la simple négation de la conclusion.
```le
les modèles sont :
    *une personne* épousera *une personne*; opposé : *une personne* n'épousera pas *une personne*.
    *une personne* aime *une personne*.

la base de connaissances mariage comprend :

une personne épousera une autre personne si l'autre personne est "Alice".
une personne épousera une autre personne seulement si la personne aime l'autre personne.
```
La première règle donne une condition suffisante, la seconde une condition nécessaire.
Dans un scénario où Paul aime Alice, la requête `Jean n'épousera pas Alice` répond
`Jean n'épousera pas Alice`. Une règle `si` ordinaire donne une condition suffisante ;
une règle `seulement si` agit comme une contrainte et produit des conclusions
négatives. Voir `examples/moreExamples/language/negation/only_if.le` (en anglais).

### 15.5 Étiquettes de règle et provenance
Une règle peut avoir une étiquette : `règle <nom> : Conclusion si …`. L'étiquette
devient l'identifiant de la règle, que montrent `le_source_element/3` et
`le_source_info/4` (§13). Une étiquette peut aussi donner l'origine de la règle ; cela
fait partie du LE de base, sans extension. L'étiquette nomme un document et, si
possible, un endroit de ce document :
<!-- from: examples/regulatory/fr_reglement_ia/agents_de_courtage.le lines 101-106 -->
```le
règle haut_risque avec pour source le règlement IA à "article 6, paragraphes 2 et 3",
    confer "les systèmes d'IA visés à l'annexe III sont considérés comme étant à haut risque" :
un système est à haut risque
    si le système relève de l'annexe III
    et il n'est pas vrai que
        le système bénéficie de la dérogation.
```
Écrivez `avec pour source <document>` (aussi `avec provenance`). Le document est un
nom, ou un texte entre guillemets comme une adresse web. Après le document, on peut
écrire `à <repère>` (`à "article 6, paragraphes 2 et 3"`) et `, confer "<passage>"`
(aussi `, voir "<passage>"`), une citation du document (§17.1). Le système accepte
aussi ici les compléments d'un fait (`selon`, `comme indiqué dans`, `au motif que`). Il
enregistre la provenance sous la forme `le_rule_provenance(ID, Prov)`, de même forme que
pour un fait. La provenance ne change rien à la preuve ; les explications et l'éditeur
la montrent (§17.1.4). L'en-tête d'une table de décision accepte le même ajout :
`la table tarifs est, avec première correspondance, avec pour source ... :`, enregistré
avec l'identifiant de la table, `table_<nom>`.

Sans provenance, l'étiquette s'écrit `règle <nom> :` sur sa propre ligne, avant la
règle ; elle a besoin d'une règle, car un fait étiqueté est refusé.

### 15.6 Buts Prolog intégrés
Une condition de la forme `prolog <but>` exécute un but écrit directement en Prolog.
Mettez deux buts ou plus entre parenthèses : `prolog (g1, g2)`. Dans le but, écrivez une
variable LE sous la forme d'un groupe défini (`le nom`, `la région`), d'un repère
`*un nom*` ou d'un identifiant en capitales ; la variable prend la valeur que le but
trouve pour elle. L'article est celui du français : `le code postal`, et non
`the code postal`, qui ferait perdre la condition. Ces buts emploient souvent les
prédicats du §13 ; un programme emploie aussi une ressource Prolog (§14.1) de cette
façon :
```le
la base courante est un nom
    si prolog le_my_kb(le nom).

un code postal se trouve dans une région si
    prolog code_region(le code postal, la région).
```
- **Sécurité** : `library(sandbox)` contrôle chaque but `prolog` avant son exécution
  (§14.1) ; quand le contrôle rejette un but, la requête s'arrête sur une erreur.
- **Explications** : elles montrent le but comme une étape intégrée. Les autres cibles
  n'exécutent pas un tel but ; s(CASP) le signale comme non pris en charge
  ([scasp.md](scasp.md)).
- **Réponses gardées** : le vérificateur signale un modèle mémorisable (§2.5) dont les
  règles emploient un but `prolog` (`memorable_calls_prolog`).

Voir `examples/moreExamples/language/prolog/prolog_call.le` (en anglais).

## 16. Humaniser LE
Les juristes et les autres experts d'un domaine lisent les programmes LE plus souvent
qu'ils ne les écrivent. Les conseils suivants emploient les constructions ci-dessus
pour garder un programme proche d'un texte ordinaire :

- **Employez `seulement si` pour les conditions nécessaires.** Un texte dit « nous ne
  paierons que si la prime a été payée » : écrivez-le ainsi, et déclarez la forme
  `; opposé :` naturelle, pour que la conclusion négative dérivée ait les mots que
  l'auteur du texte emploierait (`nous ne paierons pas …`).
- **Employez les modèles prépositionnels pour une chaîne en une phrase.** Avec
  `; prépositionnel`, une condition peut être `nous effectuons un paiement au titre de
  cette police` plutôt que trois phrases qui répètent le sujet.
- **Employez `sauf si` pour les exceptions.** Quand le texte source formule une
  condition comme une exception, `sauf si la personne a commis une faute grave` se lit
  bien mieux que `et il n'est pas vrai que la personne a commis une faute grave`.
- **Employez les blocs d'alternatives** pour les listes d'alternatives, plutôt que des
  lignes `ou` sur plusieurs niveaux, surtout quand le texte source est lui-même une liste.
- **Reprenez la structure du document source** : nommez chaque règle d'après la
  disposition qu'elle traduit (`règle <étiquette> :`), regroupez les règles avec
  `section … est :` ou l'en-tête des annexes, citez la disposition avec `avec pour
  source`. Quand un lecteur retrouve l'origine de chaque règle, le programme se lit
  mieux.
- **Déclarez des formes `; synonyme`**, pour qu'un fait, une ligne de scénario et une
  requête emploient chacun les mots les plus naturels à leur place.
- **Gardez les mots des modèles près du texte source**, et laissez les mots ignorables
  (`un`, `le`, `sont` …) porter la grammaire. Préférez plusieurs modèles courts, aux
  parties bien visibles, à un modèle aussi long qu'une phrase entière, qui cache la
  logique. Choisissez des mots fixes sans accord (`travaille pour` plutôt que
  `est salariée de`), pour qu'une même phrase convienne à toutes les valeurs (§18.3).
- **Dites comment le programme sait chaque énoncé** : `; supposable` pour une question
  d'appréciation d'expert, `; indéfini` pour les données d'un cas, `; jugé` pour une
  décision d'une personne. Le lecteur voit alors tout de suite ce qui est preuve, ce
  qui est décision et ce que les règles calculent.
- **Donnez aux individus des noms parlants** : `la demande un`, `le dégât des eaux`,
  `le Royaume-Uni`. Ces noms figurent tels quels dans les réponses et les explications.

## 17. Constructions pour les décisions réglementaires
Cette section porte sur les constructions des programmes qui appliquent des règles
écrites à des cas enregistrés. Un tel programme a la forme d'une décision
réglementaire : la règle est-elle applicable ? quelle est la réponse à la question
disputée ? qu'en découle-t-il ? Chaque fait a une source, et une personne tranche la
question disputée. L'exemple français est
`examples/regulatory/fr_reglement_ia/agents_de_courtage.le` : les agents
d'intelligence artificielle d'un courtier en assurance et le règlement européen sur
l'IA, où chaque règle cite l'article dont elle vient. Les autres exemples de
`examples/regulatory/` sont en anglais (et, pour certains, en portugais, en espagnol ou
en italien) ; `eu261_integration.le` emploie toutes ces constructions ensemble. Ces
programmes sont des exemples, fournis « tels quels », et ne sont pas des conseils.

### 17.1 Compléments de provenance et modèles jugés
La **provenance** d'un fait dit d'où il vient : qui l'affirme, dans quel document, et
pourquoi. Cette section donne les constructions qui l'enregistrent, et l'ajout
`; jugé` pour les questions qu'une personne tranche :

| Sous-section | Construction |
|---|---|
| 17.1.1 | `<fait>, selon …, comme indiqué dans … à …, au motif que "…", confer "…"` |
| 17.1.2 | `scénario <nom> est, comme indiqué dans <document> :` |
| 17.1.3 | `les faits du scénario exigent une provenance.` |
| 17.1.4 | `<document> est publié à "<adresse>"` et `le texte de <document> est à "<adresse>"` |
| 17.1.5 | `<modèle>; jugé.` |
| 17.1.6 | Les valeurs que les règles testent dans un trou, et l'avertissement `unread_value` |

#### 17.1.1 Compléments après un fait : `selon`, `comme indiqué dans`, `au motif que`, `confer`
**Forme.**
```
<fait>, <complément>, <complément>, … .
```
Un **complément** est l'une des quatre formes du tableau. Chacun suit une virgule, dans
n'importe quel ordre. Un fait de scénario et un fait de la base de connaissances
peuvent en porter.

| Complément | Synonymes | Sens |
|---|---|---|
| `selon <source>` | | Qui affirme le fait : une partie, un témoin, un type de document, un service, une juridiction. `<source>` est une constante ordinaire. |
| `comme indiqué dans <document> à <repère>` | | Où le fait est écrit. `à <repère>` est facultatif. |
| `au motif que "<texte>"` | `parce que`, `car` | La raison du fait. |
| `confer "<passage>"` | `voir` | Une citation du passage du document qui énonce le fait : le document de `comme indiqué dans`, ou le document par défaut du scénario (§17.1.2). |

- Les compléments peuvent commencer sur la ligne du fait ou sur la ligne suivante ;
  dans le second cas, la ligne du fait se termine par la virgule.
- Une virgule qui n'est *pas* suivie d'un mot de complément reste dans le fait.
- Un fait sans `selon` a pour source son document.

**Sens.** Les compléments **ne changent pas la preuve** : un fait avec compléments a le
même effet sur les réponses que le même fait sans eux. Le système les garde avec le
fait, et une **explication** montre un fait prouvé avec ses compléments, tels qu'ils
sont écrits. (Pour les programmeurs : la forme Prolog de cet enregistrement est
`le_provenance(Fact, Source, Document, Locator, Rationale)`, avec `none` pour une partie
absente.)

**Exemple.**
```le
scénario decide est, comme indiqué dans le rapport d'expertise :
    la demande un porte sur le dégât des eaux, confer "La demande porte sur le dégât des eaux".
    le dégât des eaux est accidentel,
        selon l'expert, comme indiqué dans le rapport d'expertise à page 3,
        au motif que "aucune corrosion n'était visible".
```
Une explication qui emploie le second fait le montre avec `selon l'expert`, le
document, la page et le motif.

#### 17.1.2 Le document par défaut d'un scénario : `scénario <nom> est, comme indiqué dans <document> :`
**Forme.**
```
scénario <nom> est, comme indiqué dans <document> :
```
**Sens.** `<document>` est le **document par défaut** du scénario :
- un fait sans complément a le document par défaut ;
- un fait dont les compléments ne nomment pas de document (`confer`, `selon`,
  `au motif que`) a le document par défaut ;
- un fait qui a son propre `comme indiqué dans` a son propre document.

**Exemple.** Les jumeaux Catala nomment ainsi le fichier de tests d'où vient chaque
cas :
<!-- from: examples/migration/catala/bmaf/bmaf.le lines 51-53 -->
```le
scénario Gen1 est, comme indiqué dans "sources/cat/bmaf.test.yaml" à cas 1:
    la date courante est 2019-06-15.
    q_montant attend les réponses ["le montant est 413,16"].
```

#### 17.1.3 Provenance obligatoire : `les faits du scénario exigent une provenance.`
**Forme.** `les faits du scénario exigent une provenance.` Cette phrase vaut pour tout
le programme ; écrivez-la après la phrase de la langue cible.

**Sens.** Chaque fait de scénario sans complément provoque l'avertissement
`fact_without_provenance`. Les réponses ne changent pas.

#### 17.1.4 Où se trouve un document : `est publié à` et `le texte de … est à`
**Forme.** Un document qu'un fait cite est une constante ordinaire (`le règlement IA`,
`le rapport d'expertise`) ou un texte entre guillemets, comme une adresse web. Deux
modèles du système donnent l'emplacement d'un document :
```
<document> est publié à "<adresse>".
le texte de <document> est à "<adresse>".
```
`est publiée à` est la forme féminine du premier.

**Sens.**
- `est publié à` donne la page qu'un lecteur ouvre.
- `le texte de … est à` donne le texte brut du document : un fichier du dossier du
  programme, ou une adresse web. Le système ne cherche le fichier que dans le dossier
  du programme. À une adresse web, il prend le champ `text` d'une réponse JSON (un
  format courant d'échange de données entre programmes), ou le texte de la page. Il
  ne lit pas les PDF.
- Ces deux faits n'ont pas besoin de provenance propre.

**Exemple.**
<!-- from: examples/regulatory/fr_reglement_ia/agents_de_courtage.le lines 66-67 -->
```le
le règlement IA est publié à "https://eur-lex.europa.eu/eli/reg/2024/1689/oj?locale=fr".
le texte du règlement IA est à "reglement_ue_2024_1689_extraits.txt".
```

**Effets.** Avec ces deux faits :
- **Le vérificateur contrôle chaque citation.** Il cherche le passage d'un complément
  `confer` dans le texte du document, quand ce texte est un fichier du dossier du
  programme ou d'un dossier en dessous. Il ignore les différences d'espaces, d'espaces
  insécables, de casse, et de guillemets et apostrophes typographiques ou droits (’ et
  '). Il avertit `quote_not_found` quand il ne trouve pas le passage, et
  `text_not_read` quand il ne peut pas lire le fichier (par exemple parce que
  l'adresse sort du dossier du programme, `../sources/loi.txt`). Un repère entre
  guillemets, comme `à "article 6, paragraphe 3, point a)"`, est un emplacement, pas
  une citation, et le vérificateur ne le cherche pas.
- **Les explications montrent la source.** Chaque étape d'une explication qu'un fait
  cité ou une règle étiquetée prouve porte sa provenance. L'éditeur la marque d'un
  badge **§** ; un clic sur le badge ouvre la visionneuse de sources, qui montre le
  texte du document avec le passage cité surligné. **Ouvrir l'original** ouvre
  l'adresse publiée, à la citation. La vue exécutive liste les étapes citées d'une
  réponse. (Pour les programmeurs : l'étape a le champ
  `provenance: {source, document, locator, quote, rationale, url, text}`, plus `rule`
  pour une règle et `plain`, sa phrase sans les compléments ; l'opération
  `documentText` du serveur donne le texte d'un document.)
- **L'éditeur ouvre la source depuis le programme.** Le menu contextuel de l'éditeur
  a l'élément **Afficher le texte original** sur chaque ligne qui cite un document doté
  d'une adresse : un fait avec provenance, l'étiquette `avec pour source` d'une règle
  ou d'une table et les lignes qui la suivent, un scénario « comme indiqué dans » un
  document, et une phrase `est publié à` ou `le texte de … est à`. (Pour les
  programmeurs : la réponse qui charge le programme liste ces lignes dans
  `citations` ; l'opération `provenanceAt` donne le document de la ligne du curseur.)

#### 17.1.5 Modèles jugés : `<modèle>; jugé.`
**Forme.** `<modèle>; jugé.` Synonymes : `; jugée`, `; évaluatif`, `; évaluative`,
`; apprécié`, `; appréciée`.

**Définitions.**
- Une phrase d'un modèle jugé est un **jugement**.
- Dans un modèle à deux trous ou plus, le **dernier trou porte la décision** ; les
  valeurs des autres trous disent sur quoi elle porte, son **objet**. Deux jugements de
  même objet et de décisions différentes sont deux décisions différentes sur le même
  objet.
- Dans un modèle à un trou, la phrase entière est le jugement.

**Sens.** Une personne rend les jugements ; les règles ne les calculent pas.
1. Un jugement est vrai quand un fait l'énonce, d'ordinaire dans un scénario, avec sa
   provenance (§17.1.1).
2. Un jugement qu'aucun fait n'énonce peut être une **hypothèse** d'une réponse, comme
   pour un modèle supposable (§2.1.4). La réponse le range alors parmi ses inconnues,
   et une explication le montre suivi de *(jugement nécessaire)*.
3. Exception à la règle 2 : quand un fait énonce une décision pour un objet, une autre
   décision pour le même objet ne peut pas être une hypothèse.
4. Un jugement supposé a toujours la décision que nomme une condition d'une règle.
5. Une réponse suppose au plus une décision par objet ; une réponse qui exigerait deux
   décisions différentes sur le même objet n'est pas donnée.
6. Une condition `il n'est pas vrai que` sur un jugement que personne n'a rendu est
   vraie à condition que le jugement soit faux (§2.1.4, *Négation*).
7. Une table `avec première correspondance` qui lit un jugement que personne n'a rendu
   donne une réponse par ligne, chacune supposant la décision que nomme la ligne. Une
   ligne `quelconque` suppose une décision que les lignes précédentes ne nomment pas.

**Contrôles.**
- Une règle qui conclut un modèle jugé est une **erreur** (`judged_with_rules`).
- Un jugement de scénario sans `selon` ni `au motif que` provoque l'avertissement
  `judgment_without_provenance` : une décision enregistrée doit dire qui l'a prise, ou
  pourquoi.

**Exemple.** Un agent des douanes décide de l'usage principal d'un bien.
```le
les modèles sont :
    le droit sur *un bien* est *un taux*.
    *un bien* est importé; indéfini.
    l'usage principal de *un bien* est *un usage*; jugé.

la base de connaissances tarif comprend :

le droit sur un bien est 5
    si le bien est importé
    et l'usage principal du bien est usage ménager.

le droit sur un bien est 10
    si le bien est importé
    et l'usage principal du bien est usage industriel.
```
L'objet de la décision est un bien ; la décision est un usage.
1. **Une personne a enregistré la décision.** Avec les faits `le seau est importé.` et
   `l'usage principal du seau est usage ménager, selon la douane.`, la requête
   `le droit sur quel bien est quel taux` répond seulement `le droit sur le seau est 5`
   (règle 3).
2. **Personne n'a encore décidé.** Avec le seul fait `le seau est importé.`, il y a deux
   réponses, `le droit sur le seau est 5` et `le droit sur le seau est 10`, chacune avec
   pour inconnue le jugement dont elle dépend. L'explication de la première montre
   `l'usage principal du seau est usage ménager (jugement nécessaire)`.

**Mettez la décision dans le dernier trou.** Seul le dernier trou est la décision : le
modèle `*un bien* est *une sorte*; jugé.` est donc rarement juste, car le jugement
`le seau est un récipient` rendrait impossible le jugement `le seau est un article en
plastique`. Un bien peut être de plusieurs sortes, et chacune se décide à part. Donnez
à la décision un trou propre, après le bien et la sorte :
```le
    le classement de *un bien* comme *une sorte* est *une décision*; jugé.
```
L'objet de chaque décision est alors une combinaison d'un bien et d'une sorte, et la
décision vaut par exemple `accepté` ou `refusé`.

**`; jugé` et `; supposable`.** En logique, un modèle jugé est un modèle supposable
(§2.1.4) muni d'une contrainte d'intégrité (§3.3) : une décision par objet. Pour
l'exemple ci-dessus, cette contrainte a le même effet sur les réponses :
```le
il ne doit pas être vrai que
    l'usage principal d'un bien est un usage
    et l'usage principal du bien est un deuxième usage
    et l'usage est différent du deuxième usage.
```
`; jugé` ne permet donc pas de prouver davantage : il montre au lecteur qu'une personne
décide, ajoute les deux contrôles ci-dessus et la mention *jugement nécessaire*, et les
vues (§17.10) montrent les jugements à part des autres faits.

#### 17.1.6 Les valeurs que les règles testent dans un trou
**Définition.** Pour chaque trou d'un modèle de scénario, les **valeurs attendues**
sont celles que les règles testent dans ce trou. Le système les trouve dans les
conditions des règles qui emploient le modèle :
- une constante qu'une condition écrit dans le trou (les cellules d'une colonne de
  table de décision en sont) ;
- les faits d'une autre relation qu'une condition relie au trou par une variable
  partagée ;
- les éléments d'une liste à laquelle une condition compare le trou (`est dans [...]`) ;
- les valeurs testées dans un trou de la conclusion d'une règle, quand la règle donne
  la valeur du trou à cette conclusion.

**Effets.**
- Les formulaires de faits de l'éditeur (**Éditeur de scénarios**, **Variations de
  scénario**) proposent les valeurs attendues du trou ; la consigne qui tire des faits
  d'un document les liste aussi.
- Le vérificateur avertit **`unread_value`** quand un fait de scénario a, dans un trou,
  une valeur qu'aucune règle, aucun fait ni aucune ligne de table n'emploie, et qu'une
  valeur attendue de ce trou lui ressemble. Il ne signale pas une valeur qui ne
  ressemble à aucune valeur attendue, comme une description libre ou un nom.

**Exemple.** Les règles testent le mode de fabrication d'un modèle de vêtement pour les
valeurs `tricoté` et `tissé`. Le fait de scénario
`le mode de fabrication du modèle A est tricot` provoque l'avertissement
`unread_value`, avec la question « Vouliez-vous dire tricoté ? ».

Voir `examples/regulatory/fr_reglement_ia/agents_de_courtage.le`, et
`examples/regulatory/judged_damage.le` (en anglais).

### 17.2 Cascades `sinon`
Une ligne de conditions qui **commence** par `sinon` (ou `autrement`) ouvre une
nouvelle alternative. `sinon` lie moins fort que `et` et `ou` : tout le texte qui le
précède, dans le même bloc, est l'alternative précédente.
```le
le taux de remise de un client est un taux
    si le client est membre et le taux est 20
    sinon le client est étudiant et le taux est 10
    sinon le taux est 0.
```
`A sinon B` veut dire `A`, ou bien `B`, mais seulement si `A` échoue. Le système change
la paire en `A ou (il n'est pas vrai que A, et B)` : l'échec de toutes les alternatives
précédentes est la garde de chacune, et une seule s'applique. Avec `Ann est membre.`,
la requête `le taux de remise de Ann est quel taux` répond
`le taux de remise de Ann est 20`. Détails :
- **La garde est faite des conditions de l'alternative précédente.** Certaines
  conditions ne font que fixer un résultat, comme `et le taux est 20`, qui donne une
  valeur à une variable qu'aucune autre condition de l'alternative n'emploie. Le
  système ne met pas une telle condition dans la garde, pour que la question « le taux
  de remise d'Ann est-il 10 ? » ne passe pas la garde du seul fait que 10 n'est pas
  20. Il en décide d'après les mots seuls : une variable est un résultat chaque fois
  qu'aucune autre condition de l'alternative ne l'emploie, même si la règle lui a donné
  une valeur *avant* la cascade. Quand une alternative se termine par un test d'une
  telle variable (`… et le code est égal à "X"`), écrivez la constante d'abord
  (`"X" est égal au code`) pour que la garde garde le test.
- **Décidez un cas à la fois.** La garde agit quand le système échoue à prouver
  quelque chose ; ses variables doivent donc avoir une valeur avant la cascade. Trouvez
  d'abord l'individu, par exemple dans la règle qui emploie celle-ci, puis laissez la
  cascade décider. La requête `le taux de remise de quel client est quel taux`, qui ne
  nomme pas le client, ne passe pas par la troisième alternative.
- **Disposition.** Seule une ligne qui *commence* par le mot-clé est une ligne de
  cascade : `la demande est sinon couverte` est une phrase ordinaire. Dans un bloc
  emboîté (par exemple sous `il n'est pas vrai que`), le retrait limite la cascade,
  comme pour toutes les conditions. Une ligne comme
  `le client est membre et le taux est 20` est coupée à son `et` quand la ligne entière
  ne correspond qu'à une forme générale (`... est un ...`, `... est ...`, ou une
  comparaison) et que chaque partie correspond séparément ; une alternative sur une
  ligne a ainsi le même sens que sur deux lignes.
- **Explications** : elles montrent une garde qui a échoué comme une négation qui
  renvoie à la ligne `sinon` : `il n'est pas vrai que Cy est membre`.

Les jumeaux Catala en Français Logique emploient des cascades `sinon` pour les
barèmes qui changent avec la date :
<!-- from: examples/migration/catala/bmaf/bmaf.le lines 26-36 -->
```le
le montant est un montant M si
    la date courante est une date D
    et D >= 2019-04-01
    et la date courante est une date N
    et N < 2020-04-01
    et M = 413,16
    sinon la date courante est une date K
    et K >= 2020-04-01
    et la date courante est une date P
    et P < 2021-04-01
    et M = 414,4
```

Voir aussi `examples/regulatory/otherwise_table.le` (en anglais).

### 17.3 Tables de décision
Une **table de décision** écrit une relation sous forme de grille : une colonne par
argument, une ligne par cas. Une table sert le SEUL modèle dont les mots contiennent
`table <nom>`. Le modèle dit `… table <nom>` (par exemple `dans la table <nom>`), et la
table dit `la table <nom> est` :

```le
les modèles sont :
    le coût d'expédition pour un poids de *un nombre* kg est *un coût* dans la table expédition.

la table expédition est, avec première correspondance :
    tranche | poids kg       | coût
    p       | <= 1           | 5
    m       | > 1 et <= 10   | 12
    g       | > 10           | 30
```

Lisez une ligne comme une règle. La ligne `m` dit *le coût d'expédition pour un poids
de un poids kg est 12 si le poids > 1 et le poids <= 10*. Le système change aussi la
ligne en cette règle, si bien qu'une requête, une explication et le vérificateur voient
des règles ordinaires. La grille ajoute ce que des règles ne peuvent dire en un seul
endroit : l'ordre dans lequel le système essaie les lignes, et que faire quand
plusieurs lignes s'appliquent (la **règle de correspondance**, plus bas). La requête
`le coût d'expédition pour un poids de 5 kg est quel coût dans la table expédition`
répond
`le coût d'expédition pour un poids de 5 kg est 12 dans la table expédition`.

**Où écrire une table.** Partout où l'on peut écrire une règle : dans une section à
part, comme ci-dessus, entre les règles d'une base de connaissances, ou entre les faits
d'un scénario, au même retrait que les faits. La table se termine à la première ligne
qui n'est pas une ligne de table, c'est-à-dire la première ligne sans `|`.

Une table dans un **scénario** fait partie de ce scénario, comme ses faits : elle ne
répond que tant que ce scénario est en vigueur, et **remplace** une table de même nom
définie ailleurs. Un cas peut ainsi apporter ses propres taux :

```le
scénario annee_bis est :
    Ann gagne 20000.
    la table taux est, avec première correspondance :
        tranche | revenu     | taux
        unique  | quelconque | 7
    taux attend les réponses ["le taux de Ann est 7"].
```

Seule une table **en retrait**, au retrait des faits, fait partie d'un scénario ; une
table à la marge après un scénario est une section à part, pour tout le programme.

Une table d'**une seule colonne** fait exception : elle n'a pas de `|`, si bien que le
système ne distingue pas ses lignes de phrases ordinaires. Écrivez-la en section à part.

**Interroger la table.** `dans la table expédition` fait partie des mots du modèle :
une règle ou une requête qui emploie la table écrit aussi ces mots, comme
`et le taux du montant est le taux dans la table taux`.

**La ligne d'en-tête.** Écrivez `la table <nom> est`, puis ces parties, chacune
facultative, dans cet ordre :

| Écrit | Sens |
|---|---|
| `chargée depuis <fichier>.csv` (aussi `chargée de`) | les lignes sont dans un fichier CSV (valeurs séparées par des virgules), pas dans la section (*Lignes dans un fichier*, plus bas) |
| `, avec première correspondance` / `, avec correspondance unique` / `, avec toutes les correspondances` | la règle de correspondance ; par défaut, `avec correspondance unique` |
| `, avec pour source <document>` | le document que la table traduit, comme pour une règle étiquetée (§15.5), et le document des passages d'une colonne `confer` |

Puis écrivez `:`. La provenance peut donner le passage que la table entière traduit :
`, avec pour source <document>, confer "<passage>"`.

**Colonnes et arguments.** Les colonnes sont les arguments du modèle, **dans l'ordre**.
La table conclut la **dernière** colonne ; les précédentes sont les données qu'elle
reçoit. Deux colonnes ne sont pas des arguments :
- **un nom de ligne**, dans une colonne de plus en tête ; une explication cite alors la
  ligne par ce nom (sans elle, par son numéro) ;
- **une colonne de citation**, n'importe où (*Citer un passage par ligne*, plus bas).

Le système signale `table_arity_mismatch` quand les autres colonnes ne s'accordent pas
avec les arguments du modèle.

**Ce que dit une cellule.** Une cellule d'une colonne d'**entrée** dit ce que doit être
cet argument :

| Cellule | Correspond à |
|---|---|
| une valeur : `soie`, `5`, `"En soie"`, `2026-08-31` | cette valeur, lue exactement comme les mêmes mots dans un scénario |
| rien, `-` ou `quelconque` | toutes les valeurs : la colonne ne pose pas de condition pour cette ligne |
| `soie ou laine ou coton` | l'une de ces valeurs |
| `> 1 et <= 10` | une condition : `<`, `<=`, `>`, `>=`, `=`, `!=` (aussi `=<` et `==`), reliées par `et` / `ou` |

Une cellule n'est une condition que si *chacune* de ses parties en est une : une valeur
dont les mots contiennent `et` ou `ou` reste cette valeur.

Une cellule de la **dernière** colonne est la réponse, pas un test : une valeur, ou
plusieurs valeurs reliées par `ou`, qui répondent une à une. Le système signale
`table_bad_output` pour tout autre contenu.

Quand la cellule d'une entrée est une **condition**, cette entrée doit avoir une valeur
avant que le système emploie la table : une condition se vérifie sur une valeur, mais
ne la crée pas. Sinon, la requête s'arrête sur une erreur qui nomme la colonne.

**Règles de correspondance.** Le système essaie les lignes à partir du haut.

| Règle | Quand plusieurs lignes s'appliquent | Pour |
|---|---|---|
| `avec première correspondance` | la première ligne répond, et le système n'essaie pas les autres | les tranches et les cascades, où les dernières lignes sont le cas général |
| `avec correspondance unique` (par défaut) | une erreur à l'exécution, qui nomme les lignes : la table affirmait que le cas n'avait qu'une ligne possible | les tables dont les lignes ne doivent pas se chevaucher |
| `avec toutes les correspondances` | chaque ligne qui s'applique donne une réponse | une relation, pas une fonction : une liste de codes, une table de paires |

Avec la table
```le
la table taux est, avec toutes les correspondances :
    tranche | revenu     | taux
    bas     | <= 10000   | 5
    haut    | > 10000    | 30
    tous    | quelconque | 1
```
un revenu de 20000 donne deux réponses, 30 et 1. `avec correspondance unique` ne
produit une erreur que pour un cas que la requête a réellement posé à la table.

**Lignes dans un fichier.** Une longue table peut se mettre dans un fichier CSV du
dossier du programme, ou d'un dossier en dessous ; la section ne garde que la ligne
d'en-tête et les titres des colonnes :

```le
la table régions est chargée depuis codes.csv, avec correspondance unique :
    code | région
```

Les cellules se lisent comme plus haut, avec deux différences importantes pour les
données :
- **la cellule de sortie d'une ligne CSV est toujours une valeur**, même quand son texte
  contient `ou` ou `et` ;
- **les codes gardent leur forme** : le système remet des guillemets autour d'une
  cellule de texte, si bien que `012` ou `G71.01` reste ce code et ne devient pas le
  nombre 12.

Quand la première ligne du fichier ne fait que répéter les titres des colonnes, le
système la saute. Il garde les lignes en mémoire et les relit quand le fichier change.
Une table chargée d'un fichier n'a pas de colonne de citation. Le système signale
`table_csv_missing` quand le fichier manque. Une table de scénario peut aussi venir
d'un fichier.

**Citer un passage par ligne.** Dans une table écrite dans le programme, une colonne
peut citer, ligne par ligne, le passage que chaque ligne traduit. Son titre est
`confer`, pour des passages du document que nomme `avec pour source`, ou
`comme indiqué dans <document>`, pour un autre document. Chaque cellule est un passage
entre guillemets, ou vide. Le système retire cette colonne avant de faire
correspondre les autres aux arguments du modèle. Le passage de chaque ligne devient sa
provenance, comme celui d'un fait (§17.1) : l'étape de l'explication porte le badge
**§**, **Voir le texte original** sur la ligne trouve le passage, et le vérificateur
contrôle la citation (`quote_not_found`).

**Ce que le système fait d'une table.** Il écrit une règle pour le modèle,
`Head :- le_table(Name, Args)`, et un enregistrement par ligne (`le_table/6`,
`le_table_row/6`), sous le nom de la table, ou sous `in_scenario(<scénario>, <nom>)`
pour une table de scénario : un même nom peut ainsi avoir des lignes différentes dans
différents scénarios. Le système décide pendant la requête quelle table répond, d'après
le scénario chargé. Une explication cite la ligne qui a répondu.

Le système signale au chargement `table_without_template` (aucun modèle ne contient
`table <nom>`), `table_arity_mismatch`, `table_row_width` (une ligne qui n'a pas le bon
nombre de cellules), `table_bad_cell`, `table_bad_output` et `table_csv_missing`.

Voir `examples/regulatory/otherwise_table.le`, `loaded_table.le` et
`scenario_table.le` (en anglais), et le §16 de
l'[introduction anglaise](../tutorials/intro-to-le/intro-to-le.md#a-decision-table).

### 17.4 Le squelette de décision : applicabilité, question, conséquences
Le squelette de décision n'a pas de mot-clé propre. La grande forme d'une décision est :
*la règle est-elle applicable, quelle est la réponse à la question, qu'en découle-t-il*.
On l'écrit avec les marqueurs de section ordinaires (§3.1) et trois noms réservés, qui
sont en français `applicabilité`, `question` et `conséquences` (aussi `remède` ou
`réparation`) :
```le
section applicabilité est :
une personne entre dans le champ si la personne réside en France.

section question est :
une personne est éligible à l'aide
    si la personne entre dans le champ
    et la personne a un faible revenu.

section conséquences est :
l'aide pour une personne est 100 si la personne est éligible à l'aide.
```
Le système répond à une requête comme d'habitude. Les trois noms ajoutent une façon de
lire une requête qui **échoue** :
- **`la requête échoue à la section *une section*`** (aussi
  `la requête échoue à *une section*`) est un modèle du système. Il est vrai quand la
  première requête du programme, « la requête », n'a pas de réponse, et nomme la
  section où elle échoue. L'ordre de contrôle est applicabilité, question,
  conséquences, puis les autres sections nommées dans l'ordre du programme ; la section
  où la requête échoue est la première, dans cet ordre, qui contient une règle pour
  quelque chose que la tentative a voulu prouver sans y parvenir.
  `la requête *un nom* échoue à la section *une section*` fait de même pour une requête
  nommée.
  ```le
  requête stade est :
      la requête échoue à quelle section.
  ```
  Pour une personne qui ne réside pas en France (le scénario dit seulement
  `Bob a un faible revenu.`), cette requête répond `la requête échoue à applicabilité`,
  quand la requête de l'aide est la première du programme.
- **L'explication d'un échec commence par l'état des sections** :
  `état des sections : applicabilité : succès, question : échec, conséquences : sans examen`.
  Cela ne change rien à un programme qui n'emploie pas les noms réservés.

Voir `examples/regulatory/sections_benefit.le` (en anglais).

### 17.5 Preuve restreinte à une source : `selon` dans une règle
Dans les conditions d'une règle ou d'une requête, `selon <portée>` limite la preuve des
conditions qui le précèdent aux éléments d'une seule source. Cette construction écrit la
charge de la preuve :
```le
un locataire doit la pénalité de retard
    si le loyer du locataire est en retard
    et l'avis a été remis au locataire
        selon le bailleur.

le coursier est admissible selon le bailleur.
```
`G selon S` n'est vrai que si le système peut prouver G avec : les règles et les faits
du programme, et seulement les **faits de scénario** dont la source est **admissible
selon S**. La source d'un fait est celle que nomme son `selon`, ou, à défaut, le
document de son `comme indiqué dans` (§17.1). Un fait de scénario sans provenance n'est
jamais admissible dans une preuve restreinte ; les faits de la base de connaissances le
sont toujours, parce que ce sont des règles, pas des éléments de preuve. Avec le fait
`l'avis a été remis à Ann, selon le coursier.`, Ann doit la pénalité ; avec
`l'avis a été remis à Ann, selon Ann.`, elle ne la doit pas.
- **Disposition.** Sur une ligne à part, en retrait sous une condition, `selon <portée>`
  s'applique à cette condition. Sur une ligne qui suit plusieurs conditions de même
  niveau, il s'applique à toutes, par exemple aux conditions d'un bloc
  `il n'est pas vrai que`. On peut aussi l'écrire à la fin de la ligne de la condition.
- **Admissibilité** : le modèle du système `*une source* est admissible selon *une portée*`
  (aussi `est recevable selon`). Seul, il n'est vrai que quand la source et la portée
  sont la même. Un programme peut ajouter des faits ou des règles pour l'étendre
  (`le coursier est admissible selon le bailleur.`).
- **La portée** est une valeur ordinaire : une constante (`le bailleur`), une variable
  ouverte plus tôt dans la règle, ou une nouvelle variable ; `selon une partie` donne la
  partie dont les éléments prouvent la condition.
- **Présomptions** : sans syntaxe particulière,
  `G si il n'est pas vrai que <non-G> selon <l'autre partie>`.
- **Explications** : elles montrent `l'avis a été remis à Ann selon le bailleur`. Une
  preuve restreinte qui échoue liste les éléments qu'elle n'a pas pu employer, sous la
  forme `<fait>, selon <source>, n'est pas admissible selon <portée>`.
- Le moteur s(CASP) n'a pas cette construction.

Voir `examples/regulatory/scoped_notice.le` (en anglais).

### 17.6 Services et prédicats sémantiques sur du texte
Les règles ne peuvent pas trancher certaines questions, parce que leurs arguments sont
du texte libre : « cette description est-elle un véhicule ? ». Un programme peut déclarer
des **services** et les laisser répondre à de tels modèles :
```le
la base de connaissances logement comprend ces services :
    comparateur à stub:matcher comme un comparateur sémantique.

les modèles sont :
    la catégorie de *un article* est *une catégorie*.
    la description de *un article* est *un texte*; indéfini.
    la meilleure correspondance de *un texte* parmi *une liste* est *une catégorie*; via le service comparateur.
```
- **Déclaration** : `la base de connaissances <nom> comprend ces services :`, puis
  `<nom> à <adresse> comme un <sorte>` pour chaque service, séparés par des virgules,
  avec un point à la fin. Le nom d'un service est un seul mot. Une adresse a l'une de
  quatre formes :
  - `http(s)://...` : le système envoie la question à cette adresse en JSON ; la
    réponse est `{"answers": [[arg, ...], ...], "rationale": "..."}` ;
  - `llm:<modèle>` : le système interroge un grand modèle de langage par
    `llm/llm_client.pl` (par exemple `llm:openai/gpt-oss-120b` sur Groq, avec
    `GROQ_API_KEY`), en lui donnant le modèle et les arguments connus ;
  - `stub:matcher` ou `stub:judge` : un service de remplacement pour les tests, qui
    donne toujours la même réponse ; le serveur LE l'offre aussi à
    `/test_services/<nom>`. Son vocabulaire est anglais, mais il reconnaît aussi une
    catégorie dont le nom figure dans le texte ;
  - `sheet:<classeur>` : un tableur du dossier du programme (*Un tableur comme
    service*, plus bas).
- **`; via le service <nom>`** (§2.1.9) : ce service répond aux questions sur le
  modèle. Le **dernier** argument peut être inconnu, et le service en donne la valeur ;
  tous les autres doivent avoir une valeur quand le système arrive à la question, sinon
  la requête s'arrête sur une erreur. Quand tous les arguments sont connus, le service
  répond oui ou non.
- **Modèles sémantiques du système.** Le premier service déclaré
  `comme un comparateur sémantique` répond à ces modèles :
  `*un texte* est sémantiquement similaire à *un second texte*`,
  `la meilleure correspondance de *un texte* parmi *une liste* est *un élément*`,
  `*un texte* satisfait la description *une description*`.
- **Demander une fois, garder la réponse.** Le système envoie chaque demande distincte
  **une fois par session**. Deux demandes sont distinctes quand l'un de ces éléments
  diffère : le service ; le modèle ; les entrées, écrites sous une forme standard ; la
  version du service (adresse ou modèle) ; la version du format. Quand le réglage
  Prolog `le_service_cache_dir` nomme un dossier, le système y garde aussi les réponses,
  avec la demande elle-même, et les réutilise dans d'autres sessions et d'autres
  programmes ; il refuse une réponse gardée pour un autre modèle ou une autre version.
- **Attribution.** Une réponse entre dans la preuve avec le service pour source ; son
  explication porte `selon service comparateur` et le motif que le service a donné. Une
  preuve restreinte (§17.5) ne l'accepte que sous `selon service comparateur`, ou sous
  une portée selon laquelle le service est admissible.
- **Un service injoignable** : sans réponse gardée, la question devient une inconnue ;
  la requête donne quand même des réponses, avec cette condition.
- **Écrire les réponses comme des faits** :
  `le_services:service_materialise(Session, KB, Lines)` écrit les réponses employées par
  une session comme des faits de scénario ordinaires ; un programme qui a ces faits
  fonctionne sans le service.
- **Un tableur comme service.** Un classeur (un fichier Excel `.xlsx` ou `.xlsm`) du
  dossier du programme peut répondre à un modèle sans traduction, par exemple le
  calculateur d'une administration. Une section du programme,
  `les cellules du service <nom> sont :`, dit quelles cellules répondent à chaque
  modèle : chaque phrase de la section est une phrase d'un modèle que le service sert,
  avec une référence de cellule entre guillemets dans chaque trou. Le système écrit dans
  ces cellules les valeurs des premiers trous, recalcule le classeur, et lit la
  réponse dans la cellule du dernier trou :
  ```le
  la base de connaissances imc comprend ces services :
      imc à sheet:sources/imc.xlsx comme une calculatrice.

  les modèles sont :
      le code CIM10 de l'IMC de *un nombre* kg et *un nombre* cm est *un code*; via le service imc.

  les cellules du service imc sont :
      la feuille est "IMC".
      le code CIM10 de l'IMC de "B1" kg et "B2" cm est "B4".
  ```
  La section peut avoir deux autres phrases :
  - `la feuille est "<nom>"` nomme la feuille des cellules qui ne nomment pas la leur
    (une cellule d'une autre feuille s'écrit comme dans Excel, `"'Taux 2026'!B4"`) ;
    sans elle, les cellules sont sur la première feuille ;
  - `la cellule "<cellule>" est <valeur>.` donne à une cellule le même texte ou le même
    nombre pour toutes les questions.

  Les autres cellules gardent la valeur enregistrée dans le classeur. L'explication
  donne le classeur pour source. Un classeur modifié est une nouvelle version, dont le
  système ne réutilise pas les anciennes réponses. Pour interroger un tableur, le
  serveur doit disposer de Node et des paquets du moteur de calcul (`npm ci` dans
  `services/sheet`) ; sinon, et dans les éditions qui fonctionnent dans le navigateur,
  la question devient une inconnue.

  Le vérificateur signale ces erreurs : une phrase de la section qu'il ne sait pas lire
  (`cells_unknown_sentence`) ; une phrase sur un modèle que le service ne sert pas
  (`cells_not_backed`) ; un trou qui n'est pas une référence de cellule
  (`cells_not_a_cell`) ; deux phrases pour un modèle (`cells_twice`) ; une section pour
  un service qui n'est pas un classeur (`cells_unknown_service`) ; un modèle servi par
  un classeur mais sans phrase (`cells_missing`) ; une adresse avec `#`
  (`sheet_address_port`). Il avertit pour un classeur absent de l'adresse
  (`sheet_no_workbook`). Voir `examples/regulatory/medicare/vitamin_d_bmi.le` (en
  anglais) et [Spreadsheets](../integrations/spreadsheets.md#asking-a-workbook-instead).
- Le vérificateur signale `service_undeclared` comme une erreur quand
  `; via le service X` nomme un service que le programme ne déclare pas, et quand un
  programme emploie un modèle sémantique du système sans déclarer de comparateur
  sémantique.

Avec la règle
`la catégorie de un article est une catégorie si la description de l'article est un texte et la meilleure correspondance du texte parmi [fruit, véhicule, outil] est la catégorie`
et les faits `la description de x est "un véhicule rouge avec un panier"` et
`la description de z est "un fruit mûr"`, la requête
`la catégorie de quel article est quelle catégorie` répond
`la catégorie de x est véhicule` et `la catégorie de z est fruit`. Voir
`examples/regulatory/semantic_match.le` et `semantic_llm.le` (en anglais).

### 17.7 Requêtes d'inversion : quel changement minimal renverse le résultat
```le
requête inversion_riche est :
    quel changement minimal du scénario fait que
        Rich reçoit une aide au logement.

requête inversion_bob est :
    quel changement minimal du scénario fait que
        il n'est pas vrai que Bob reçoit une aide au logement.
```
`quels changements minimaux du scénario font que` est la forme au pluriel. Les réponses
sont les **plus petits ensembles de changements** qui donnent le résultat : le plus
petit nombre de changements, et chaque ensemble de cette taille qui convient. Après un
tel ensemble, le but est vrai directement, sans hypothèse ; pour
`il n'est pas vrai que G`, G n'a alors plus de preuve. Un changement **ajoute** ou
**retire** un fait d'un modèle d'élément de scénario, c'est-à-dire d'un modèle marqué
`; indéfini` ou `; jugé` (§17.1). Dans un programme qui ne marque aucun modèle, un
changement peut porter sur chaque modèle qu'aucune règle ne conclut. Une inversion ne
change jamais ce que les règles calculent.
- Le système écrit une réponse comme ses changements : `ajouter : Rich a un faible
  revenu`, `retirer : Bob touche d'autres prestations`. Le mot `et` relie plusieurs
  changements. Quand le but est déjà vrai, la réponse est
  `aucun changement n'est nécessaire`. La preuve du scénario modifié explique la
  réponse.
- Une instance non tranchée d'un modèle jugé est un changement d'une étape, comme les
  autres : c'est un jugement (`ajouter : le dégât des eaux est accidentel`).
- **Tests** :
  `inversion_bob attend les changements [["retirer : Bob a un faible revenu"], ["retirer : Bob touche d'autres prestations"]].`
  L'ordre ne compte pas, ni dans un ensemble ni entre les ensembles. Les mots
  `ajouter :` et `retirer :` sont ceux du français ; `add:` et `remove:` ne
  correspondent pas.
- **Comment la recherche procède.** L'explication guide la recherche, et le système
  contrôle chaque réponse qu'il propose. Il n'examine que des changements tirés de ce
  qu'une tentative de prouver le but a employé : une phrase d'élément de scénario que
  la tentative a demandée sans la trouver (le système peut l'ajouter), ou un fait de
  scénario que la tentative a employé (il peut le retirer). Quand la phrase demandée a
  un trou ouvert, et que le scénario n'y répond pas, le système met dans le trou
  chaque individu du type du trou que nomme le scénario. Il n'invente jamais de nouvel
  individu, ne remplit jamais un trou de nombre, de date, de liste ou de texte, ignore
  une phrase à plus de deux trous ouverts, et ne remplit pas une phrase à laquelle le
  scénario répond déjà. Un ensemble de changements grandit d'un changement à la fois :
  le système applique chaque ensemble à une copie de la session et résout de nouveau le
  but, et la tentative de chaque ensemble donne les changements suivants à examiner.
  Deux réglages Prolog limitent la recherche : `le_flip_max_changes` (3 par défaut) et
  `le_flip_max_evaluations` (400).
- **Faits gardés** : une demande peut nommer des modèles que l'inversion ne doit pas
  changer (le champ `keep` de `answeringQuery`, et `l'inversion garde …` dans une vue,
  §17.10). Ce sont les faits qui définissent le cas.
- **Sans requête écrite** : on peut aussi poser une inversion comme sa propre requête,
  dans le champ de requête libre de l'éditeur ou par le `customQuery` de
  `answeringQuery`. Le bouton **Inverser…** de l'éditeur, à côté de **Requête**, écrit la
  phrase : le but est la négation de la réponse choisie, ou la requête elle-même quand
  elle n'a pas de réponse. On peut modifier la phrase avant de l'exécuter.

Dans un programme où l'aide au logement dépend d'autres prestations ou du travail à
temps partiel, et de l'absence d'inéligibilité (un faible revenu), Rich, qui travaille à
temps partiel, a pour seule inversion `ajouter : Rich a un faible revenu`. Voir
`examples/regulatory/flip_housing.le` (en anglais).

### 17.8 Facteurs et précédents : un schéma, pas une syntaxe
Pour trancher une question à texture ouverte (une question marquée `; jugé`) à partir
de décisions antérieures, aucune construction particulière n'est nécessaire. La méthode
est le *modèle de résultat* de la contrainte des précédents de Horty.
`examples/regulatory/precedent.le` est une bibliothèque en LE ordinaire qu'un programme
inclut comme ressource ; le programme donne les **facteurs** (des règles qui les
nomment, et le sens de chacun), la **base de cas** (des faits sur chaque cas décidé,
cités avec des compléments, §17.1) et le **lien avec les règles**, une cascade `sinon`
(§17.2) autour du modèle jugé. Un cas décidé *impose* sa décision à une nouvelle
situation qui a au moins ses facteurs favorables et au plus ses facteurs défavorables ;
l'explication est alors l'analogie elle-même.

Pas encore disponible en Français Logique : `precedent.le` est écrit en anglais, et un
programme français ne peut pas l'inclure (§14). La référence anglaise
([language.md](language.md) §17.8) et `examples/regulatory/precedent_pattern.le`
décrivent le schéma ; un programme français peut l'écrire avec ses propres modèles.

### 17.9 Faits tirés d'un document
La boîte de dialogue **Écrivez-le en français…** de l'**Éditeur de scénarios** peut
aussi tirer des faits d'un document. Sous **À partir d'un document**, donnez le nom du
document, c'est-à-dire la constante que les nouveaux faits citeront, et, si vous le
voulez, l'adresse de son texte (une adresse web ou un fichier du dossier du
programme). **Récupérer le texte** charge le texte. Collez ou récupérez le texte, puis
cliquez sur **Générer**. La fonction ne se limite à aucune sorte de document ni de
programme :
- chaque fait écrit est une phrase de l'un des modèles du programme (y compris ceux
  des ressources incluses), et cite le passage qui l'énonce :
  `<fait>, confer "<passage copié du texte>"`, sous un scénario dont l'en-tête nomme le
  document (ou `comme indiqué dans <document>, confer "..."`) ;
- quand le programme marque ses modèles de scénario `; indéfini` ou `; jugé`, le
  système ne propose que ceux-là, avec les valeurs que les règles testent dans chaque
  trou (§17.1.6), au plus 200 ; le modèle de langage écrit alors les mots des règles,
  et non des quasi-synonymes qu'aucune règle n'emploie. Sans marque, le système propose
  tous les modèles ;
- le système demande peu de raisonnement au modèle (`reasoning(minimal)`) et lui permet
  de longues réponses (`max_tokens(16384)`). Dans la réponse, il change un `%` hors
  d'un passage cité en le mot `percent`, parce qu'en LE `%` ouvre un commentaire, et
  déplace après le complément un point placé avant lui ;
- le système écrit un modèle `; jugé` quand le texte rapporte la décision d'une
  personne (`selon <qui>`, `au motif que "..."`), ou quand l'auteur du texte énonce la
  valeur en clair ; une valeur que le texte ne fait que suggérer n'est pas écrite, et le
  programme répond alors sous condition (§2.1.4). Il n'écrit jamais un modèle que les
  règles concluent ;
- le système contrôle chaque passage par rapport au texte, et avertit
  `quote_not_in_text` quand le modèle a reformulé le passage au lieu de le copier ;
  puis il contrôle les faits par rapport au programme, comme tout résultat de
  **Écrivez-le en français…** ;
- quand une adresse est donnée, le système ajoute aussi les faits qui disent où est le
  document (§17.1.4).

L'éditeur garde la provenance de chaque fait avec sa ligne. Dans le logiciel, la
fonction est `nl_to_le:english_to_le/8`, avec les options `document(Name)` et
`base(Dir)`.

### 17.10 Vues : comment un écran montre un programme
Une **vue** dit comment se présente, pour la personne qui l'emploie, un écran qui
exécute le programme : quels faits un cas énonce, comment l'écran les regroupe, quelle
requête donne le résultat, et ce que l'écran montre à côté. Une vue est une section de
phrases fixes, dans le programme ou dans une ressource incluse ; rien ne raisonne avec
ces phrases. La vue de l'exemple français :
<!-- from: examples/regulatory/fr_reglement_ia/agents_de_courtage.le lines 366-387 -->
```le
la vue tableau de conformité est :
    le titre est "Règlement sur l'IA : ce que chaque agent exige".
    le cas est un scénario.
    les faits concernant "le système" sont
        un fournisseur met sur le marché un système,
        un déployeur utilise un système,
        un système est sur le marché depuis une date,
        la date courante est une date.
    les faits concernant "ce que fait le système" sont
        un système sert à évaluer les risques et à tarifer en une branche,
        un système porte sur des personnes physiques,
        un système accomplit seulement une tâche procédurale étroite,
        un système exécute seulement une tâche préparatoire,
        un système effectue un profilage de personnes physiques,
        un système interagit directement avec des personnes physiques,
        un système génère des contenus de synthèse,
        un déployeur prend des décisions sur des personnes physiques avec un système.
    les autres faits peuvent être ajoutés.
    le résultat est la réponse à la requête classement, mené par le classement.
    les réponses à "quel opérateur doit dès maintenant assurer quelle obligation pour quel système" sont listées comme "Obligations déjà applicables".
    les réponses à "quel opérateur doit assurer quelle obligation pour quel système à compter de quelle date" sont listées comme "Toutes les obligations, avec leur date".
    le résultat montre ses citations.
```
La vue exécutive (`/executive?program=<programme>&view=<nom>`) montre la vue avec des
éléments d'écran tout faits ; quand un programme a des vues, elle les liste. Les faits,
les questions et les résultats qu'une vue nomme sont des **phrases des modèles du
programme**, écrites comme les conditions d'une règle. Les phrases d'une vue sont dans
la catégorie `view` de `i18n/keywords.csv` :

| Phrase | Ce que l'écran montre |
|---|---|
| `le titre est "<texte>"` | le titre de l'écran |
| `le cas est un scénario[, avec les documents où il est énoncé]` | une liste pour choisir un des scénarios du programme (ou un nouveau cas) ; les documents que ses faits citent |
| `le cas porte sur <constante>` | le sujet des faits qu'énoncent les réponses d'un entretien |
| `les faits concernant "<titre>" sont <phrase>, <phrase>, …` | un groupe de lignes de faits modifiables, chacune avec sa citation ; un clic énonce chaque fait du groupe que le cas n'énonce pas |
| `les jugements sont <phrase>, …` | les faits `; jugé`, à part |
| `les autres faits peuvent être ajoutés` / `les autres faits ne peuvent pas être ajoutés` | si le cas peut énoncer des faits d'autres modèles |
| `chaque fait montre qui le déclare` | le `selon` de chaque fait |
| `le résultat est la réponse à la requête <nom>[, mené par <le mot>][, en <unité>]` | les réponses de la requête ; la valeur de son `quel <mot>` en gros caractères |
| `le résultat indique si <phrase>` (aussi `le résultat est si`) | un résultat oui/non, pour la requête que la vue écrit |
| `le résultat dit "<texte>" quand il est vrai` / `… quand il est faux` | le résultat dans les mots de la vue |
| `le résultat montre ses citations` | les étapes citées de la preuve, qui ouvrent chacune leur passage |
| `le résultat montre ses raisons` | les faits dont le résultat dépend ; pour un résultat qui ÉCHOUE, le « pourquoi pas » (plus bas) |
| `le résultat montre le stade atteint` | l'état des sections applicabilité / question / conséquences (§17.4) |
| `le résultat demande ce qui manque` | les faits du cas que la preuve qui a échoué cherchait ; un clic énonce chacun |
| `les faits sont demandés un par un` | un entretien : l'écran ne pose chaque question que tant que la réponse peut en dépendre |
| `la question pour <phrase> est "<texte>"` | la question pour un fait (et ses mots dans les raisons et l'inversion) |
| `le résultat peut être inversé[, comme "<texte>"]` | les changements minimaux qui renversent le résultat (§17.7) |
| `l'inversion garde <phrase>, <phrase>, …` | des faits que l'inversion n'ajoute, ne retire ni ne change jamais |
| `la section <nom> dit "<texte>"` | l'état des sections et « échoue à » dans les mots de la vue |
| `les réponses à "<corps de requête>" sont listées comme "<titre>"` | une table des réponses d'une autre requête, une colonne par `quel` |
| `le résultat est comparé au scénario <nom>` | le résultat d'un autre scénario, et où il échoue |
| `les documents du cas sont montrés à côté des faits` | les documents cités, ouverts, avec leurs passages marqués |
| `les cas sont listés avec leurs résultats` | tous les scénarios, chacun avec son résultat et son test, exécutés l'un après l'autre |
| `le cas est signalé comme "<libellé>" quand "<corps de requête>"` / `… quand la requête <nom> a une réponse` | un bandeau au-dessus de tout le reste chaque fois que la requête a une réponse pour le cas (un refus, un renvoi) ; la seconde forme sert pour une requête à valeurs de texte |
| `les nombres sont affichés avec <N> décimales` | les nombres de l'écran avec N décimales ; sans cette phrase, l'écran n'enlève que le bruit de la virgule flottante |
| `le projet dit "<texte avec {the result}, {the answer}, {the answers}, {the facts}, {the citations}, {the reasons}, {the missing}, {the case}>"` (aussi `le brouillon dit`) | un texte rempli à partir du résultat, à copier ; les repères entre accolades restent en anglais |
| `le projet dit "<texte>" quand il est vrai` / `… quand il est faux` | un texte pour chaque issue : une acceptation et un refus |

- **Le vérificateur contrôle la vue.** Erreurs : une phrase qui ne correspond à aucune
  forme de vue (`view_unknown_sentence`) ; une phrase d'aucun modèle
  (`view_unknown_template`) ; une requête ou un scénario que le programme n'a pas
  (`view_unknown_query`, `view_unknown_scenario`) ; une question pour une table qui
  n'est pas une requête (`view_bad_question`) ; deux vues de même nom
  (`view_duplicate_name`). Avertissements : un jugement dont le modèle n'est pas
  `; jugé` (`view_not_judged`) ; un fait que le cas peut énoncer mais que les règles
  concluent aussi (`view_derived_fact`) ; pas de résultat (`view_no_result`) ; une
  phrase écrite deux fois (`view_said_twice`) ; un titre de colonne que la requête ne
  demande pas (`view_headed_by_unknown`) ; l'état des sections dans un programme sans
  sections réservées (`view_stage_without_sections`) ; des citations ou des documents
  dans un programme qui ne cite rien (`view_nothing_cited`) ; une section que le
  programme n'a pas (`view_unknown_section`) ; un fait gardé que les règles concluent
  (`view_keeps_derived`).
- **Pourquoi pas.** Quand un résultat échoue, le panneau des raisons liste les
  **conditions que le cas n'a pas remplies** (`le_why_not.pl` ; `answeringQuery` avec
  `whyNot: true` répond `unmet`). Le système les lit dans l'explication de l'échec, une
  règle par tentative, et ne suit que les tentatives qui sont allées le PLUS LOIN (le
  plus de conditions vraies avant celle qui a échoué). Chaque condition de la liste est
  de l'une de deux sortes : *non énoncée* (un fait que le cas pourrait énoncer mais
  n'énonce pas) ou *non remplie* (une comparaison fausse pour les valeurs du cas, une
  négation dont l'objet est vrai, un fait énoncé avec une autre valeur, un jugement
  rendu dans l'autre sens, ou une chose qu'aucune règle ne conclut). L'écran montre
  chaque condition avec la règle qui la demande, la provenance de cette règle et les
  faits comparés. Un projet les nomme `{the reasons}` (toutes) et `{the missing}` (les
  faits à demander) ; `\n` dans un projet ouvre une nouvelle ligne.
- **Modifier le cas.** Quand on change un fait, les résultats deviennent périmés et un
  bouton **Réévaluer** apparaît ; la touche Entrée dans un champ fait de même. Une case
  **automatiquement** réévalue après chaque changement. Après la nouvelle évaluation,
  l'éditeur surligne les réponses qui ont changé et barre celles qui ont disparu. Les
  règles ne peuvent pas employer certaines valeurs à leur place : un nombre entre
  guillemets là où les règles le comparent à un nombre, un texte écrit comme un nombre,
  ou une valeur presque identique à une valeur que les règles testent. L'éditeur
  signale une telle valeur au-dessus du résultat (`answeringQuery` répond
  `valueWarnings` ; le même contrôle sur les scénarios d'un programme donne
  l'avertissement `mistyped_value`).
- **Au chargement d'un programme**, la réponse contient chaque vue, prête à l'emploi
  (`views`, `le_views:program_views/2`). L'opération `answeringQuery` ajoute la section
  `checklist`, et `unmet` avec elle ; `openQuestions` donne les faits qu'une preuve qui
  a échoué cherchait ; `draftView` fait un projet de vue.
- **La vue automatique.** Quand un programme ne déclare aucune vue, la vue exécutive en
  propose une (`view=*`), calculée à l'ouverture (l'opération `automaticView`,
  `le_views:automatic_view/3`). Une vue déclarée la remplace.
- **Générer une vue LE**, dans l'assistant LE, ajoute une première vue tirée du
  programme lui-même, puis propose une demande pour l'améliorer.

Un tutoriel en anglais construit une vue pas à pas : [LE Views](../tutorials/views.md).
Voir aussi les vues de `examples/regulatory/eu261_integration.le`,
`flip_housing.le` (un entretien) et `sections_benefit.le` (en anglais).

### 17.11 Recherches de cas : tous les cas, et des propriétés
```le
requête cas est :
    quels cas font que
        une personne reçoit une aide au logement.

requête propriete est :
    il y a un cas où
        une personne reçoit une aide au logement
        et la personne est inéligible.
```
Un **cas** est ce qu'un scénario doit dire pour rendre un but vrai : les faits qu'il
énonce, les faits qu'il ne doit pas énoncer, et les valeurs que ces faits doivent avoir.
Un scénario teste un cas ; une recherche de cas examine tous les cas qu'un programme
permet, sans scénario.

- **`quels cas font que G`** (aussi `quel cas fait que G`) liste chaque cas où G est
  vrai. Chaque réponse est un cas, en termes généraux, et nomme les scénarios du
  programme qui le remplissent, ou dit qu'aucun ne le couvre ; un cas qu'aucun scénario
  ne couvre est un cas que les tests du programme n'ont jamais essayé. Sur le
  programme du §17.7, la seconde réponse est
  `cas 2 sur 2 : une personne travaille à temps partiel et la personne a un faible revenu et il ne est pas vrai que la personne est inéligible ; aucun scénario ne le couvre`.
  Les articles de ces descriptions ont le genre que les modèles donnent au type, mais
  les formes ne sont pas élidées : c'est un défaut d'affichage connu (§18.2). Pour lister les cas où G échoue, demandez `il n'est pas vrai que G`.
- **`il y a un cas où G`** (aussi `peut-il être vrai que G`) cherche un cas qui viole
  une propriété. Écrivez G comme la situation qui ne doit jamais se produire. Chaque
  réponse est un cas où elle se produit. Quand il n'y en a pas, l'unique réponse le dit,
  et dit si la recherche a couvert tous les cas
  (`il n'y a pas de tel cas : la recherche a couvert tous les cas`) ou s'est arrêtée à
  une limite. Un scénario peut attendre cette réponse
  (`propriete attend les réponses ["il n'y a pas de tel cas : la recherche a couvert tous les cas"].`),
  ce qui fait de la propriété un test du programme.
- **Dans l'éditeur.** **Divers → Chercher des cas** pose l'une ou l'autre recherche sur
  la requête choisie, dans une boîte de dialogue où l'on peut modifier la phrase.
- **Un scénario tout fait.** Chaque cas vient avec un scénario qui le remplit : la
  recherche choisit les individus et les valeurs (`personne_1`, un revenu entre deux
  limites, une date qui respecte les comparaisons). Dans l'éditeur, un cas qu'aucun
  scénario ne couvre a le bouton **Ajouter comme scénario**, qui ajoute ce scénario au
  programme sous le nom `cas_2` (ou le prochain nom libre).
- **Quels faits un cas peut énoncer.** Ceux des modèles d'élément de scénario, comme
  pour une inversion (§17.7) : les modèles `; indéfini` ou `; jugé`, ou, dans un
  programme qui n'en marque aucun, les modèles qu'aucune règle ne conclut. Quand le
  programme énonce lui-même les faits d'un modèle (une table de taux), la recherche lit
  ces faits et ne les suppose jamais. Elle peut aussi supposer un modèle `; supposable`.
  Les contraintes d'intégrité (§3.3) retirent les cas qu'elles interdisent.
- **Comment la recherche procède.** C'est le raisonnement de Logical English lui-même,
  sur un scénario vide. Chaque fois qu'il a besoin d'un fait d'un modèle d'élément de
  scénario, il le suppose ; quand il a besoin qu'un fait soit absent, il note chaque
  manière dont le fait pourrait être vrai et vérifie, une fois le cas complet, qu'aucune
  ne l'est. Une comparaison sur un nombre encore inconnu devient une contrainte sur ce
  nombre, que garde un solveur de contraintes (la `library(clpq)` de SWI-Prolog) ; les
  comparaisons de dates se résolvent de la même façon, en jours. Deux faits d'un modèle
  dont le dernier trou porte une valeur, ou d'un modèle `; une valeur` (§2.1.8), se
  lisent comme un seul fait. Un cas qu'un cas plus petit contient déjà n'est pas listé.
- **Totaux et listes de faits supposés.** Un décompte de faits supposés vaut *au moins*
  le nombre de faits que le cas montre ; une note le dit. Un total est la somme des
  valeurs que le cas montre, gardée comme contrainte.
- **Ce que la recherche ne fait pas exactement** : chaque réponse le dit dans une note
  (un total ou un décompte, ou un `pour tous les cas où`, sur des faits supposés ; une
  condition gardée telle quelle ; une limite atteinte). Quatre réglages Prolog fixent
  les limites : `le_cases_max` (200 cas), `le_cases_seconds` (60 secondes),
  `le_cases_max_negation_proofs` (40) et `le_cases_max_denials` (64).
- **Sans requête écrite** : on peut aussi taper une recherche de cas dans le champ de
  requête libre de l'éditeur.

Voir `examples/regulatory/case_search.le` et la requête `rn cases` de
`examples/regulatory/medicare/aeds_cases.le` (en anglais).

## 18. Particularités du français
Cette section n'a pas d'équivalent dans la référence anglaise. Elle réunit ce qui tient
à la langue française : la façon dont le système lit les élisions, les contractions,
l'accord, la négation, les nombres, les dates et les noms, et ce qu'il affiche. Les
réglages correspondants sont dans la ligne `fr` de `i18n/languages.csv`.

### 18.1 Élisions
Le système lit une élision comme le mot entier : `l'` comme `le`, `d'` comme `de`,
`qu'` comme `que`, `n'` comme `ne`, `s'` comme `se`, `j'` comme `je`, `c'` comme `ce`,
`m'` comme `me`, `t'` comme `te`, `jusqu'` comme `jusque`, `lorsqu'` comme `lorsque`,
`puisqu'` comme `puisque`, `quoiqu'` comme `quoique` et `quelqu'` comme `quelque`.
L'apostrophe droite (') et l'apostrophe typographique (’) sont lues de la même façon.

Écrivez donc chaque phrase comme le français l'exige : le modèle
`*une personne* est propriétaire de *un animal*` accepte la condition
`la personne est propriétaire d'un animal`, et `l'animal` reprend la variable
`un animal`. Dans un modèle, écrivez de préférence la forme pleine devant un trou
(`de *un animal*`), puisque le mot qui le remplira n'est pas connu ; la forme élidée
(`la date de naissance d'*un enfant*`) est lue elle aussi, comme le montrent les jumeaux
Catala.

Le vérificateur, dans ses messages, cite parfois les phrases sous la forme pleine
(`… est en période de essai`).

### 18.2 Contractions
Le système lit `au` comme `à le`, `aux` comme `à les`, `du` comme `de le`, `s'il`
comme `si il` et `s'ils` comme `si ils`. Avec le modèle
`*une personne* naît à *un lieu* à *une date*`, la condition
`la personne naît au Royaume-Uni à la date` remplit le trou du lieu avec
`le Royaume-Uni`.

Le système lit aussi `des` comme `de les` : avec le modèle
`*une personne* est propriétaire de *un animal*`, le fait
`Ann est propriétaire des chats.` remplit le trou de l'animal avec `les chats`.

**Ce qui s'affiche.**
- Les **explications** rétablissent les contractions et les élisions :
  `l'usage principal du seau est usage ménager (jugement nécessaire)`.
- Les **réponses** et les **inconnues** s'affichent sans contraction ni élision :
  `Marie naît à le Royaume-Uni à 2022-03-01`,
  `le usage principal de le seau est usage ménager`,
  `Bob est heureuse et il ne est pas vrai que Bob est triste`.
- Dans un **test**, la réponse attendue peut s'écrire sous l'une ou l'autre forme
  (§12) : `naissance attend les réponses ["Marie naît au Royaume-Uni à 2022-03-01"].`
  réussit.
- Les **descriptions de cas** d'une recherche de cas (§17.11) s'affichent sans
  élision.

Pour que les réponses se lisent bien, rédigez les modèles de sorte qu'aucun trou dont
la valeur commence par `le` ou `les` ne suive directement `à` ou `de`, et nommez les
individus sans article quand c'est naturel (`Ann`, `la société Dupont` plutôt que
`le magasin`).

### 18.3 Accord des mots fixes
Les mots fixes d'un modèle sont comparés lettre à lettre ; ils ne s'accordent pas avec
la valeur d'un trou. Avec le modèle `*une personne* est salariée de *une entreprise*` :
- le fait de scénario `Paul est salarié de la société Dupont.` ne correspond à aucun
  modèle, et le vérificateur signale une erreur `missing_template` ;
- la condition de règle `si la personne est salarié d'une entreprise` est lue comme la
  forme générale `… est …`, avec l'avertissement `suspicious_is`, et la règle ne
  s'applique jamais comme prévu.

Une phrase mal accordée qui correspond par hasard à un autre modèle peut passer sans message.
Ce qui s'accorde, en revanche :
- les **modèles du système** existent au masculin et au féminin (`est égal à` et
  `est égale à`, `est postérieur à` et `est postérieure à`, §7) ;
- les **ajouts** aux modèles ont leurs variantes (`; jugé`, `; jugée`, §2.1) ;
- les **articles et les qualificatifs** des variables (`un`/`une`, `le`/`la`,
  `quel`/`quelle`, `premier`/`première`) se choisissent librement ; le type d'une
  variable est son nom, pas son genre.

Choisissez donc des tournures sans accord (`*une personne* travaille pour *une
entreprise*`), ou écrivez chaque fait avec exactement la forme du modèle, quitte à lire
`la poubelle est importé`. Une réponse garde les mots du modèle : avec le modèle
`*une personne* est heureuse`, Bob est `heureuse`.

### 18.4 Négation
La négation française `ne … pas` n'est pas une négation pour le système. La condition
`la personne n'est pas en période d'essai` est lue comme la forme générale `… est …`,
avec l'avertissement `suspicious_is` ; `la personne ne travaille pas pour une
entreprise` ne correspond à aucun modèle (`missing_template`). Écrivez la négation
devant une phrase affirmative complète :
- `il n'est pas vrai que la personne est en période d'essai` ;
- `il est faux que …` et `il est exclu que …`, qui ont le même sens ;
- `sauf si …` pour une exception (§4).

La phrase qui suit reste à l'indicatif. `ne … pas` n'a sa place que dans les mots fixes
d'un modèle, en particulier d'un modèle contraire (`; opposé : *un demandeur* n'a pas
d'autre revenu`, §2.1.1), où il n'est pas une négation mais une partie du nom de la
relation.

### 18.5 Nombres
- La virgule est le séparateur décimal, et le point sépare les milliers, par groupes
  d'exactement trois chiffres : `0,55`, `2.400,50`, `1.000.000`.
- Dans une liste, mettez une espace après chaque virgule (`[1, 5, 9]`), pour que la
  virgule ne soit pas lue comme décimale.
- Une réponse montre un nombre avec la virgule décimale, sans séparateur de milliers et
  sans zéro final : `2400,5`, `6001,25`. Écrivez ainsi les réponses attendues.
- Dans une explication, la ligne d'un calcul garde le point décimal :
  `6001,25 = 2400.5*10/4`. C'est un défaut d'affichage ; le résultat est juste.
- Le symbole d'une monnaie ne fait pas partie du nombre : mettez l'unité dans le modèle
  (`… de *un montant* euros`).
- `02/03/2026` n'est pas une date : c'est le calcul 2 / 3 / 2026, lu sans avertissement.

### 18.6 Dates
Une date s'écrit année, mois, jour : `2026-03-02`. Les formes `02/03/2026` (§18.5) et
`2 mars 2026` ne sont pas des dates ; la seconde est lue comme un nom, avec
l'avertissement `name_like_number`, dont le texte est encore en anglais. Une réponse
montre une date sous la forme `2026-03-02`. Le modèle choisit librement la préposition
devant une date : `*une personne* naît à *un lieu* le *une date*` donne le fait
`Marie naît à Lyon le 2000-03-01`.

### 18.7 Noms, articles et traits d'union
- **Un nom garde la même forme partout.** `la société Dupont` et `société Dupont` sont
  deux individus différents. Un nom défini (`le lapin blanc`) est une constante globale
  (§6.0).
- **Les traits d'union** sont permis dans les mots fixes (`au Royaume-Uni`) et dans les
  valeurs, mais pas dans un trou (§6.1). Dans une explication, le trait d'union d'un mot
  fixe s'affiche entouré d'espaces (`Royaume - Uni`) ; le programme n'en est pas
  affecté.
- **Un nom propre en tête d'une requête.** Au début du corps d'une requête, un mot à
  majuscule initiale est lu comme une variable : `Ann est membre.` répond aussi pour
  les autres membres. Commencez la requête par un nom en minuscules, ou posez la
  question avec `quel` (`quel client est membre.`). Ce comportement existe dans toutes
  les langues.

### 18.8 Ordre des mots et formes non lues
- Une phrase suit l'ordre des mots de son modèle. `à 2021-10-09, John naît au
  Royaume-Uni` ne correspond pas au modèle `*une personne* naît à *un lieu* à *une
  date*`.
- Les pronoms (`si elle réside …`), les relatives (`une personne qui réside …`) et les
  sujets coordonnés au pluriel (`Paul et Léa travaillent …`) ne sont pas lus. Écrivez
  un fait par phrase et répétez le nom.
- Deux trous doivent être séparés par au moins un mot :
  `*une personne* doit *un montant* à *une personne*`, et non
  `*une personne* doit *un montant* *une personne*`. L'éditeur le signale, pour
  l'instant en anglais.
- Une condition par ligne : deux conditions reliées par `et` sur une même ligne
  peuvent être lues comme une seule phrase dont un trou contient `et`.

## 19. Constructions tirées du libellé des contrats et des lois
Les contrats d'assurance, leurs conditions particulières et beaucoup de lois disent
certaines choses d'une manière fixe : une liste après « l'un des suivants : », des
conditions qui valent pour toute une section, une exception qui nomme la clause
qu'elle limite (« cette exclusion ne s'applique pas à … »), des montants avec des
plafonds et des franchises, et des causes qui agissent « directement ou
indirectement ». Les constructions de cette section permettent à un programme de dire
ces choses de la même manière. Chacune est une forme courte du Français Logique
ordinaire : le système la change en conditions décrites aux §3 à §7, et les réponses,
les explications et les tests sont ceux de la forme longue. Elles font partie du LE de
base, et LE pour LPS les lit aussi, sauf quand une sous-section dit le contraire. Les
exemples de cette section ont été vérifiés en français ; les programmes d'exemple
cités sont en anglais.

### 19.1 Listes de valeurs : `un des suivants :`
Une condition qui se termine par `un des suivants :` est une **amorce**. Chaque ligne
qui la suit donne une valeur qui complète la phrase :

```le
règle périls_couverts :
nous payons un sinistre si
    le sinistre est causé par un des suivants :
        incendie ;
        foudre ;
        tempête ;
        inondation ; ou
        dégât des eaux
    et il n'est pas vrai que
        le sinistre est exclu.
```

Les valeurs remplissent le dernier trou de la phrase. Le système lit donc la condition
comme une seule phrase, avec une variable dans ce trou, et une liste :
`le sinistre est causé par une cause et la cause est dans [incendie, foudre, tempête,
inondation, dégât des eaux]` (§7, `est dans`).

- `aucun des suivants :` dit que la phrase n'est vraie pour aucune valeur de la liste :
  `il n'est pas vrai que` suivi des deux conditions ci-dessus.
- `tous les suivants :` (ou `chacun des suivants :`) demande chaque valeur à son tour :
  une condition par valeur, reliées par `et`.
- **Une liste nommée.** Une liste dont plusieurs règles se servent peut être une
  constante (§2.3), qu'une condition nomme alors avec `un de` ou `aucun de` :
  ```le
  les constantes sont :
      les périls couverts est [incendie, foudre, tempête, inondation, dégât des eaux].
  ...
      et le sinistre est causé par un des périls couverts
  ```
  (`des` se lit `de les`, §18.2 : la condition est `un de` suivi du nom de la
  constante, `les périls couverts`.)
- **Les éléments.** Chaque élément tient sur une ligne. Le système retire un `;`, une
  `,`, un `; ou` ou un `; et` à la fin de la ligne, et une marque `(a)`, `(1)`, `(iv)`
  ou `a)` à son début. (Une marque suivie d'un point, comme `a.`, n'est pas possible,
  car un point termine une phrase du Français Logique.) Le système ne coupe pas un
  élément à ses virgules ni à son *ou*, parce que les mots d'un élément peuvent en
  contenir : `terrains, pelouses, arbres ou récoltes sur pied` est une seule valeur, et
  un scénario doit donner exactement cette valeur. Écrivez une valeur par ligne quand
  chaque valeur doit être distincte. Une valeur de plusieurs mots, comme
  `dégât des eaux`, est une seule valeur.
- **Des éléments qui ne sont pas des valeurs.** Quand les éléments ne remplissent pas
  le même trou d'une même phrase (par exemple quand ce sont des morceaux de phrases :
  `elle dure indéfiniment ; elle n'a pas de traitement connu`), le système lit les
  phrases complétées, reliées par `ou` (`et` pour `tous les suivants`), et donne la
  note `value_list_sentences`. L'auteur qui voulait une liste de valeurs voit ainsi que
  les valeurs n'ont pas rempli un même trou.
- Les mots qui précèdent l'expression doivent former une amorce : une ligne qui
  commence par `l'une quelconque des conditions suivantes :`, sans rien devant, est le
  bloc groupé des extensions InsurLE (§15.4), dont les lignes sont des phrases
  complètes.

Voir `examples/moreExamples/language/wordings/lists.le`.

### 19.2 Conditions d'une section : `section … s'applique lorsque :`
Un contrat dit souvent une seule fois ce qui vaut pour tout un groupe de clauses :
« Les exclusions suivantes s'appliquent à la garantie A », « Ces définitions
s'appliquent dans la présente section ». Un marqueur de section (§3.1) peut porter de
telles conditions. Elles s'appliquent à chaque règle de la section, jusqu'au marqueur
de section suivant :

```le
section bâtiments s'applique lorsque :
    un sinistre touche un bien
    et le bien fait partie des bâtiments
    et le sinistre survient pendant la période d'assurance.

règle usure :
un sinistre est exclu si le sinistre est causé progressivement.

règle inoccupation :
un sinistre est exclu si
    le bien est inoccupé depuis plus de 60 jours consécutifs
    et le sinistre est causé par un des suivants :
        dégât des eaux ; ou
        vol.
```

Le système lit les conditions de la section après la conclusion de chaque règle et
avant les conditions propres à la règle. La `règle usure` signifie donc :
`un sinistre est exclu si le sinistre touche un bien et le bien fait partie des
bâtiments et le sinistre survient pendant la période d'assurance et le sinistre est
causé progressivement`.

- **Les choses de la conclusion.** Dans les conditions de la section, une expression
  `un <chose>` ou `une <chose>` qui nomme une chose de la conclusion de la règle
  désigne cette chose : `un sinistre`, ci-dessus, est le sinistre de la conclusion de
  chaque règle. Toute autre expression avec `un` ou `une` nomme une nouvelle chose,
  que les règles nomment ensuite avec `le` ou `la`, comme `règle inoccupation` nomme
  `le bien`.
- **Les faits.** Un fait de la section devient une règle dont les conditions sont
  celles de la section : `un sinistre est un sinistre bâtiment.` y signifie
  `un sinistre est un sinistre bâtiment si` les trois conditions.
- **Les exceptions aux exclusions** (§19.3) de la section ne prennent pas ses
  conditions : elles sont lues dans la règle qu'elles limitent, qui les a déjà.
- Le nom de la section est enregistré comme pour toute section (§3.1), et le marqueur
  `section <nom> est :` (sans conditions) termine les conditions de la section qui le
  précède.
- **LE pour LPS.** Dans une loi causale (`quand … alors …`), les conditions de la
  section viennent après les conditions propres à la loi, pour que l'événement qui
  déclenche la loi reste son seul événement. Une condition de la section qui est un
  événement ou une action est une erreur (`section_conditions_event`) : elle donnerait
  à chaque loi un second déclencheur.
- Une condition de la section qui ne peut pas être lue est une erreur à la section
  (`section_conditions_unread`), et les règles sont lues sans les conditions de la
  section.

Voir `examples/moreExamples/language/wordings/sections.le`.

### 19.3 Exceptions aux exclusions : `règle … ne s'applique pas si …`
Une exclusion d'un contrat est souvent suivie d'une exception : « Toutefois, cette
exclusion ne s'applique pas à … ». Les assureurs anglophones l'appellent un
*write-back*. Une telle exception est une règle à part entière qui nomme, par son
étiquette (§15.5), la règle qu'elle limite, et dit quand cette règle ne s'applique
pas :

```le
règle véhicules avec pour source la police à "article IV.5",
    confer "Les véhicules ou engins automoteurs, y compris leurs pièces et équipements." :
un élément est exclu si
    l'élément concerne un bien
    et le bien est un véhicule automoteur.

règle véhicules_de_service avec pour source la police à "article IV.5",
    confer "Toutefois, nous couvrons les véhicules ou engins automoteurs non autorisés à circuler sur la voie publique" :
règle véhicules ne s'applique pas si
    il n'est pas vrai que le bien est autorisé à circuler sur la voie publique
    et le bien sert surtout à l'entretien du lieu assuré.
```

Le système ajoute `et il n'est pas vrai que` et les conditions de l'exception à la
règle qu'elle nomme. La `règle véhicules` ne donne donc aucune réponse pour un bien qui
n'est pas autorisé à circuler sur la voie publique et qui sert à l'entretien du lieu.

- **Les choses de la règle.** Les conditions de l'exception sont lues dans la règle
  qu'elle limite : `le bien` est donc le bien de cette règle. Une expression avec `un`
  ou `une` nomme une nouvelle chose, comme dans toute condition.
- **Les exceptions aux exceptions.** Une exception peut avoir une étiquette, et une
  autre exception peut la nommer. Le système applique d'abord la plus intérieure : les
  conditions de l'exception intérieure vont dans la négation qu'ajoute l'exception
  extérieure. Les trois niveaux de la clause de gel d'un contrat habitation américain
  (le gel ; sauf si l'assuré a pris des précautions raisonnables ; mais, pour un
  bâtiment équipé d'extincteurs automatiques, seules certaines précautions comptent)
  sont trois règles dans `examples/moreExamples/language/wordings/writebacks.le`.
- **Une règle qui ne s'applique jamais.** `règle inoccupation ne s'applique pas.`
  (sans conditions) supprime la règle : elle ne donne jamais de réponse. Un avenant aux
  conditions particulières qui supprime une clause s'écrit ainsi.
- **Son sens.** Une exception dit seulement que la règle qu'elle nomme ne s'applique
  pas. Elle ne rend rien vrai. Quand une exception dit « nous couvrons … », la garantie
  vient toujours de la règle qui l'accorde ; c'est ce que les contrats veulent dire par
  « tout sinistre par ailleurs couvert ».
- **Un fait étiqueté** que nomme une exception devient une règle dont la seule
  condition est la négation qu'apporte l'exception.
- **Erreurs.** Une exception qui ne nomme aucune règle du programme
  (`exception_unknown_rule`), des exceptions qui se limitent l'une l'autre en cycle
  (`exception_cycle`) et des conditions qui ne peuvent pas être lues dans la règle
  qu'elles limitent (`exception_unread`) sont des erreurs signalées à l'exception.
- Le système enregistre chaque exception sous la forme
  `le_exception(Règle, Exception, Début, Fin)` dans la base de connaissances (§13),
  pour les explications et pour le rédacteur (`le_writer.pl`).
- **LE pour LPS.** Une exception peut nommer une loi causale ou une règle réactive
  étiquetée (`le-for-lps.md` §3.4 de LPS2). Ses conditions viennent après celles de la
  loi, sous la forme `holds(not …)` pour un fluent.

Voir `examples/moreExamples/language/wordings/writebacks.le`.

### 19.4 Expressions de montant : `à concurrence de`, `moins`, `le moins élevé des deux`
Une clause d'indemnisation dit comment un montant se calcule, dans l'ordre du calcul :
« le coût de la réparation ou la valeur vénale, le moins élevé des deux, moins la
franchise, à concurrence du plafond par objet ». Les mêmes mots peuvent être la valeur
d'une phrase :

```le
règle indemnité :
l'indemnité d'une demande est
    le coût de réparation de l'objet ou la valeur vénale de l'objet, le moins élevé des deux,
    moins la franchise,
    à concurrence du plafond par objet
si la demande porte sur un objet.
```

| Expression | Sens | Le système écrit |
|---|---|---|
| `A, à concurrence de L` (ou `dans la limite de L`, `jusqu'à L`) | A, mais pas plus que L | `min(A, L)` |
| `A moins D` (ou `déduction faite de D`) | la part de A au-dessus de D, et 0 quand D dépasse A | `max(A - D, 0)` |
| `A ou B, le moins élevé des deux` (`le plus petit des deux`) | le plus petit des deux | `min(A, B)` |
| `A ou B, le plus élevé des deux` (`le plus grand des deux`) | le plus grand des deux | `max(A, B)` |
| `le plus petit des suivants :` (`le plus grand des suivants :`), une valeur par ligne | le plus petit (le plus grand) d'entre eux | `min(A, min(B, C))` |

Chaque expression porte sur tout ce qui la précède, dans l'ordre où on lit le contrat.
Les valeurs sont des nombres, des constantes (§2.3), des fonctions (§2.4), des
variables et des calculs (`le nombre de nuits du séjour * 100, à concurrence de 2000`).

- **Où.** Dans la valeur de la conclusion d'une règle, d'un fait et d'une condition :
  `et P est la valeur vénale de l'objet moins la franchise, à concurrence du plafond
  par objet`. La valeur doit remplir le dernier trou d'une phrase dont le type est un
  montant (`montant`, `plafond`, `franchise`, `indemnité`, `prestation`, `valeur` et
  autres), ou le trou après `est` quand une variable le précède. Ailleurs, les mots
  gardent leur sens ordinaire, et `moins que` ou `moins de` n'est jamais une
  expression de montant.
- **Quand le montant se calcule.** Dans une conclusion ou un fait, après les conditions
  propres à la règle, qui nomment ce dont le montant se sert (`l'objet` ci-dessus). La
  règle signifie alors `l'indemnité d'une demande est un montant AMA si la demande
  porte sur un objet et AMA = min(max(min(le coût de réparation de l'objet, la valeur
  vénale de l'objet) - la franchise, 0), le plafond par objet)` (§7).
- **`moins` ne donne jamais un montant négatif**, parce qu'une franchise ramène
  l'indemnité à zéro, pas en dessous. Écrivez `A - D` pour une différence qui peut être
  négative.
- **Les lignes.** Une expression peut continuer sur plusieurs lignes quand chaque ligne
  après la première commence par un modificateur (`moins`, `à concurrence de`,
  `le moins élevé des deux` …). `le plus petit des suivants :` prend ses valeurs dans
  les lignes qui le suivent, dans une condition seulement, parce qu'un `;` dans la
  conclusion d'une règle commence un ajout (§2.1) :
  ```le
      et P est le plus petit des suivants :
          le plafond bâtiment ;
          le coût de remplacement de la demande ; ou
          la dépense engagée de la demande,
          moins la franchise
  ```
- **LE pour LPS.** Les expressions sont aussi la valeur d'une mise à jour :
  `alors la réserve qui est une réserve devient réserve moins montant`.

Voir `examples/moreExamples/language/wordings/amounts.le`.

### 19.5 Chaînes de causes : `; chaîne de :`
Une clause de garantie paie un sinistre « causé par » un péril ; une exclusion retire
un sinistre « causé directement ou indirectement par » un péril. Un scénario énonce les
causes directes, et « directement ou indirectement » est leur chaîne. Un ajout de
modèle (§2.1) dit qu'un modèle est la chaîne d'un autre :

```le
les modèles sont :
    *un événement* est causé directement par *un événement*.
    *un événement* est causé directement ou indirectement par *un événement* ; chaîne de : *un événement* est causé directement par *un événement*.
```

Le système a alors ces deux règles, que vous n'écrivez pas :

```le
un événement est causé directement ou indirectement par une cause
    si l'événement est causé directement par la cause.
un événement est causé directement ou indirectement par une cause
    si l'événement est causé directement par un autre événement
    et l'autre événement est causé directement ou indirectement par la cause.
```

- Les deux modèles ont deux trous : la chose d'abord, la cause (ou la chose suivante
  de la chaîne) ensuite (sinon `chain_not_binary`).
- Un cycle dans les faits (a cause b, b cause a) se termine : le raisonneur ne se
  repose pas la même question à l'intérieur d'elle-même.
- **« Quelle que soit toute autre cause. »** La clause de causalité concurrente d'un
  contrat (« ce sinistre est exclu quelle que soit toute autre cause ou tout autre
  événement qui y contribue simultanément ou dans n'importe quel ordre ») n'a besoin
  d'aucune construction. Une exclusion en Français Logique est vraie quand une cause de
  la chaîne est un péril exclu, et les autres causes ne peuvent pas la rendre fausse.
  Un contrat sans une telle clause, sous la doctrine de la cause efficiente (*efficient
  proximate cause*) de certaines juridictions, demande le contraire : une constatation
  jugée (§17.1.5) de la cause qui a été la cause efficiente.
- **LE pour LPS.** Pour les modèles intemporels seulement. Une chaîne de fluents ou
  d'événements est une question d'ordre des événements, à laquelle répondent les lois
  causales de LPS (`chain_in_time`).

Voir `examples/moreExamples/language/wordings/chains.le`.

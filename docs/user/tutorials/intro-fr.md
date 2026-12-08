# Introduction au Français Logique

*Type : tutoriel · Public : juristes, agents publics et autres débutants qui n'ont jamais programmé · État : à jour (vérifié le 2026-12-08)*

Logical English est une langue dans laquelle on écrit des règles à peu près comme
elles figurent dans une loi, un règlement ou un contrat, et qu'un ordinateur sait
pourtant appliquer. Le Français Logique en est la version française. Vous écrivez
des règles et des faits en phrases françaises, vous posez une question, et le
système répond. Pour chaque réponse, il montre de quelle règle et de quels faits
elle découle.

Ce tutoriel vous conduit, en une heure environ, de la première phrase d'un
programme jusqu'à un scénario de votre cru, accompagné d'un test. Vous travaillez
dans l'éditeur, la page web où l'on écrit et exécute les programmes. Rien n'est à
installer : tous les exemples fonctionnent dans le navigateur, à l'adresse
<https://le2.logicalcontracts.com>.

Le Français Logique est encore au stade de pilote. Les suites de tests du système
exécutent régulièrement des programmes écrits en Français Logique (les jumeaux des
programmes Catala et un exemple réglementaire), mais le dossier des exemples
français ne contient encore qu'un seul programme, et les assistants de l'éditeur
travaillent avec des instructions rédigées en anglais. La section 8 dit ce que le
Français Logique ne lit pas aujourd'hui.

## Sommaire

1. [Mettre l'éditeur en français](#1-mettre-léditeur-en-français)
2. [Un premier programme](#2-un-premier-programme)
3. [Exécuter la requête et lire l'explication](#3-exécuter-la-requête-et-lire-lexplication)
4. [Un test pour noter la réponse attendue](#4-un-test-pour-noter-la-réponse-attendue)
5. [La citoyenneté britannique, ses contractions et ses alternatives](#5-la-citoyenneté-britannique-ses-contractions-et-ses-alternatives)
6. [Votre propre scénario, avec son test](#6-votre-propre-scénario-avec-son-test)
7. [Négation, exceptions et nombres](#7-négation-exceptions-et-nombres)
8. [Ce que le Français Logique ne lit pas](#8-ce-que-le-français-logique-ne-lit-pas)
9. [Pour aller plus loin](#9-pour-aller-plus-loin)

---

## 1. Mettre l'éditeur en français

L'éditeur a deux langues, indépendantes l'une de l'autre : celle des menus et celle
du programme. La langue du programme est fixée par la première phrase du programme
(section 2). La langue des menus se choisit dans l'éditeur. À la première visite,
l'éditeur reprend la langue préférée de votre navigateur : si celui-ci est réglé en
français, les menus sont déjà en français et vous pouvez passer à la section 2.

Pour mettre les menus en français :

1. Ouvrez <https://le2.logicalcontracts.com> et cliquez sur n'importe quel exemple
   pour faire apparaître l'éditeur.
2. Dans la barre de menus, ouvrez le menu **Misc**.
3. Placez le pointeur de la souris sur **Language**.
4. Dans la liste qui s'ouvre à côté, choisissez **Français**.

L'éditeur recharge la page, et les menus s'appellent désormais **Fichier**,
**Modifier**, **Divers** et **Aide**. Le navigateur retient ce choix pour la visite
suivante. Pour revenir à l'anglais, passez par **Divers → Langue → English**.

Dans la suite, les noms en gras sont ceux des menus et des boutons français de
l'éditeur. Ce qui s'écrit dans le programme est en `police à chasse fixe`.

---

## 2. Un premier programme

Le premier programme est court. Il s'inspire de l'article 1243 du Code civil : le
propriétaire d'un animal répond du dommage que l'animal a causé. (Le programme
simplifie beaucoup l'article ; il s'agit ici d'apprendre la langue, non le droit de
la responsabilité.)

1. Choisissez **Fichier → Nouveau**.

   L'éditeur ouvre un nouvel onglet, qui contient déjà une phrase :

   ```
   la langue cible est: prolog.
   ```

   Cette phrase indique à l'éditeur que le programme est écrit en Français
   Logique. Tout programme en Français Logique commence ainsi ; sans elle,
   l'éditeur lit le programme comme de l'anglais. (Avec les menus en français,
   **Fichier → Nouveau** écrit la phrase française ; avec les menus en anglais,
   le nouvel onglet est vide et vous la tapez vous-même.)

2. Remplacez le contenu de l'onglet par le programme suivant. Vous pouvez le copier
   et le coller.

```
la langue cible est: prolog.

les modèles sont :
*une personne* est propriétaire de *un animal*.
*un animal* a causé *un dommage*.
*une personne* est responsable de *un dommage*.

la base de connaissances animaux comprend :

une personne est responsable d'un dommage
si la personne est propriétaire d'un animal
    et l'animal a causé le dommage.

scénario promenade est :
    Madame Martin est propriétaire de Médor.
    Médor a causé la rayure sur la portière.

requête responsabilité est :
    quelle personne est responsable de quel dommage.
```

Le programme compte quatre parties, chacune introduite par un intitulé qui se
termine par un deux-points.

**Les modèles.** Sous `les modèles sont :` figure chaque forme de phrase que le
programme utilise. Un *modèle* est une phrase à trous ; chaque trou est placé entre
astérisques. Dans `*une personne* est propriétaire de *un animal*`, les trous sont
`une personne` et `un animal`, et les mots fixes `est propriétaire de` permettent au
système de reconnaître la phrase. Le nom à l'intérieur du trou (`personne`,
`animal`, `dommage`) dit quelle sorte de chose peut y figurer.

**La base de connaissances.** Sous `la base de connaissances animaux comprend :`
figurent les règles ; `animaux` est le nom que vous donnez à la base. Une *règle*
se compose d'une conclusion et des conditions auxquelles elle est vraie. La
conclusion vient d'abord (`une personne est responsable d'un dommage`), puis `si`
et les conditions. Chaque condition commence une nouvelle ligne ; les suivantes
commencent par `et`.

Les articles portent un sens. `une personne` introduit une *variable*, c'est-à-dire
une place pour n'importe quelle personne ; `la personne` désigne ensuite la même
personne. De même, `l'animal` est l'animal introduit par `un animal`, et `le
dommage` est le dommage de la conclusion.

Vous voyez aussi ici la première particularité du Français Logique : les
*élisions*. Le modèle dit `est propriétaire de *un animal*`, et la règle dit `est
propriétaire d'un animal`. Le système lit `d'` comme `de`, `l'` comme `le`,
`qu'` comme `que`, `n'` comme `ne`, et ainsi de suite. Écrivez donc chaque phrase
comme le français l'exige, et le système la rapproche du modèle. Dans un modèle,
gardez la forme pleine devant un trou (`de *un animal*`), puisque le mot qui suivra
n'est pas encore connu.

**Le scénario.** Un *scénario* est un ensemble de faits qui décrit un cas, sous un
nom, ici `promenade`. Chaque ligne en est un *fait* : une phrase construite sur un
des modèles, où des choses précises remplacent les trous. `Madame Martin`, `Médor`
et `la rayure sur la portière` sont des noms. Un nom peut compter plusieurs mots,
avec ou sans majuscules, pourvu qu'il soit écrit exactement de la même façon dans
chaque phrase.

**La requête.** Une *requête* est la question posée au programme, elle aussi sous
un nom (`responsabilité`). `quelle personne` et `quel dommage` sont les trous que
le programme doit remplir.

---

## 3. Exécuter la requête et lire l'explication

Le bas de l'éditeur est la zone où l'on exécute le programme.

1. Dans la liste **Scénario :**, choisissez `promenade`.
2. Dans la liste **Requête :**, choisissez la ligne qui contient `responsabilité`.
3. Cliquez sur le bouton **Requête**.

Sous **Réponses** s'affiche :

> Madame Martin est responsable de la rayure sur la portière

Si le bouton **Requête** reste grisé, le programme contient une erreur. Cherchez
alors un soulignement ondulé rouge dans le texte et placez le pointeur de la
souris dessus : l'éditeur explique l'erreur en français.

Cliquez maintenant sur la réponse. Un arbre apparaît à droite, sous
**Explication** :

```
Madame Martin est responsable de la rayure sur la portière
    Madame Martin est propriétaire de Médor
    Médor a causé la rayure sur la portière
```

La première ligne est la réponse ; les lignes en dessous sont les conditions de la
règle, telles qu'elles sont remplies dans ce cas. Une ligne verte est une
condition que le système a pu établir, une ligne rouge une condition qu'il n'a pas
pu établir. Un clic sur une ligne de l'arbre amène l'éditeur à la règle ou au fait
dont elle provient. Avec **Copier l'explication**, dans le menu du clic droit, vous
pouvez reprendre l'explication dans un courrier ou une note.

---

## 4. Un test pour noter la réponse attendue

Dès qu'une réponse est juste, notez-la dans le programme. Si, plus tard, vous
modifiez une règle et que la réponse change sans que vous l'ayez voulu, l'éditeur
vous le signale.

1. Placez le curseur à la fin de la ligne `Médor a causé la rayure sur la
   portière.`
2. Appuyez sur Entrée et tapez, avec le même retrait, la dernière ligne du scénario
   ci-dessous :

```
scénario promenade est :
    Madame Martin est propriétaire de Médor.
    Médor a causé la rayure sur la portière.
    responsabilité attend les réponses ["Madame Martin est responsable de la rayure sur la portière"].
```

Cette ligne est un *test*. Elle nomme la requête (`responsabilité`, sans le mot
`requête`) et donne, entre crochets, toutes les réponses que la requête doit
produire dans ce scénario, chacune entre guillemets droits et séparées par des
virgules. Chaque réponse s'écrit exactement comme l'éditeur l'affiche sous
**Réponses**.

3. Choisissez **Divers → Exécuter les Tests du Programme…**.

La fenêtre **Tests de** énumère les tests avec, pour chacun, le scénario, la
requête, la réponse attendue (**Attendu**) et la réponse obtenue (**Obtenu**). Une
coche verte signale un test réussi, une croix rouge un échec. Un clic sur une ligne
choisit son scénario et sa requête dans la zone du bas. **Fermer** vous ramène au
programme.

L'éditeur exécute aussi les tests chaque fois qu'il vérifie le programme. Si l'un
d'eux échoue, il souligne la ligne du test et affiche par exemple « Échec du test
pour la requête 'responsabilité' dans le scénario 'promenade' », suivi des réponses
attendues et obtenues.

Pour garder le programme, enregistrez-le avec **Fichier → Enregistrer sous...**.

---

## 5. La citoyenneté britannique, ses contractions et ses alternatives

Le deuxième programme est l'exemple classique de l'informatique juridique :
l'acquisition de la citoyenneté britannique par la naissance, selon le British
Nationality Act de 1981.

1. Ouvrez la page des exemples en français :
   <https://le2.logicalcontracts.com/multilingual?lang=fr>. (Depuis l'éditeur,
   **Fichier → Ouvrir un exemple du serveur...**, dossier `fr`, mène au même
   programme.)
2. Cliquez sur `citoyennete`.

Les modèles de ce programme montrent davantage de la grammaire française que le
premier exemple :

<!-- from: examples/fr/citoyennete.le lines 4-13 -->
```
les modèles sont :
*une personne* acquiert la citoyenneté britannique à *une date*,
*une personne* naît à *un lieu* à *une date*,
*une date* est postérieure à l'entrée en vigueur,
*une personne* est la mère de *une personne*,
*une personne* est le père de *une personne*,
*une personne* possède la citoyenneté britannique à *une date*,
*une personne* réside durablement au Royaume-Uni à *une date*,
*une personne* déclare que *une phrase*,
*une personne* a qualité pour établir la paternité.
```

Les modèles peuvent être séparés par des virgules au lieu de points ; le point ne
termine alors que le dernier. Trois choses sont nouvelles :

- **Les mots fixes peuvent contenir des élisions et des contractions.** `à
  l'entrée en vigueur` et `au Royaume-Uni` font partie des modèles et doivent
  figurer tels quels dans chaque phrase.
- **Une phrase sur une phrase.** Dans `*une personne* déclare que *une phrase*`, le
  second trou ne reçoit pas une chose mais une phrase entière : ce que la personne
  déclare.
- **L'accord.** `*une date* est postérieure à …` est au féminin parce que le trou
  est une date. Les mots fixes ne s'accordent pas d'eux-mêmes : la section 8 y
  revient.

La règle principale combine `et` et `ou` :

<!-- from: examples/fr/citoyennete.le lines 17-23 -->
```
une personne acquiert la citoyenneté britannique à une date
si la personne naît au Royaume-Uni à la date
    et la date est postérieure à l'entrée en vigueur
    et une autre personne est la mère de la personne
        ou l'autre personne est le père de la personne
    et l'autre personne possède la citoyenneté britannique à la date
        ou l'autre personne réside durablement au Royaume-Uni à la date.
```

Comparez la première condition à son modèle. Le modèle est `*une personne* naît à
*un lieu* à *une date*`, et la condition dit `la personne naît au Royaume-Uni à la
date`. Le système lit `au` comme `à le`, si bien que `le Royaume-Uni` remplit le
trou du lieu. Les *contractions* reconnues sont `au` (`à le`), `aux` (`à les`) et
`du` (`de le`), ainsi que `s'il` (`si il`). Vous écrivez le français normal ; le
système retrouve les mots du modèle.

Quelques autres détails :

- **`une autre personne`** introduit une seconde variable, distincte de `la
  personne` ; on la reprend ensuite par `l'autre personne`. Les ordinaux
  (`deuxième`, `troisième` …) et des mots comme `autre`, `nouvelle` ou `dernière`
  jouent le même rôle. La seconde règle du programme utilise `une troisième
  personne`.
- **Le retrait de `ou`.** Un `ou` placé plus à droite que les `et` qui le précèdent
  se rattache à la condition juste au-dessus. La règle exige donc : la mère *ou* le
  père, et ce parent possède la citoyenneté *ou* réside durablement au
  Royaume-Uni. Le retrait fait donc partie du sens.

Le scénario `alice` décrit un cas :

<!-- from: examples/fr/citoyennete.le lines 30-35 -->
```
scénario alice est :
    John naît au Royaume-Uni à 2021-10-09.
    2021-10-09 est postérieure à l'entrée en vigueur.
    Alice est la mère de John.
    Alice possède la citoyenneté britannique à 2021-10-09.
    un attend les réponses ["John acquiert la citoyenneté britannique à 2021-10-09"].
```

Une date s'écrit année, mois, jour : `2021-10-09` est le 9 octobre 2021. Les auteurs
de l'exemple ont choisi `à` devant la date ; un modèle peut tout aussi bien dire
`*une personne* naît à *un lieu* le *une date*`, et le fait devient alors `Marie
naît à Lyon le 2000-03-01`.

La requête demande la personne et la date :

<!-- from: examples/fr/citoyennete.le lines 45-46 -->
```
requête un est :
    quelle personne acquiert la citoyenneté britannique à quelle date.
```

1. Choisissez `alice` dans **Scénario :** et la ligne de `un` dans **Requête :**.
2. Cliquez sur **Requête**.
3. Cliquez sur la réponse « John acquiert la citoyenneté britannique à
   2021-10-09 ».

Les quatre lignes sous la réponse sont vertes : John est né au Royaume-Uni après
l'entrée en vigueur, Alice est sa mère, et Alice possède la citoyenneté britannique.

Choisissez ensuite le scénario `harry` et cliquez de nouveau sur **Requête**. Harry
y déclare qu'il est le père de John, et il a qualité pour établir la paternité ; il
réside durablement au Royaume-Uni. La réponse est la même, mais l'explication
compte un niveau de plus : sous « Harry est le père de John » figurent les deux
faits dont la paternité découle.

Cette explication montre une imperfection de la version actuelle. La dernière
ligne s'affiche « Harry réside durablement au Royaume - Uni à 2021-10-09 » : le
trait d'union d'un mot fixe du modèle est entouré d'espaces. Le programme n'en est
pas affecté ; seule la lecture de l'explication l'est.

---

## 6. Votre propre scénario, avec son test

Décrivez maintenant un cas à vous : Marie naît le 1er mars 2022 au Royaume-Uni, et
sa mère, Béa, y réside durablement. Ajoutez un second cas, où Béa n'est ni
citoyenne britannique ni résidente.

1. Placez le curseur sur la ligne vide qui précède `requête un est :`.
2. Tapez les deux scénarios :

```
scénario marie est :
    Marie naît au Royaume-Uni à 2022-03-01.
    2022-03-01 est postérieure à l'entrée en vigueur.
    Béa est la mère de Marie.
    Béa réside durablement au Royaume-Uni à 2022-03-01.
    un attend les réponses ["Marie acquiert la citoyenneté britannique à 2022-03-01"].

scénario marie_sans est :
    Marie naît au Royaume-Uni à 2022-03-01.
    2022-03-01 est postérieure à l'entrée en vigueur.
    Béa est la mère de Marie.
    un attend les réponses [].
```

3. Attendez un instant que l'éditeur ait vérifié le programme : les deux nouveaux
   scénarios apparaissent alors dans la liste **Scénario :**.
4. Choisissez `marie` et la requête `un`, puis cliquez sur **Requête**.

La réponse est « Marie acquiert la citoyenneté britannique à 2022-03-01 ».
L'explication montre que, cette fois, c'est la seconde branche du `ou` qui
s'applique : Béa réside durablement au Royaume-Uni.

5. Choisissez `marie_sans` et cliquez sur **Requête**.

Au lieu d'une réponse, l'éditeur affiche **Pas de réponses (faux)** : le programme
ne peut pas établir l'acquisition de la citoyenneté. L'explication montre où cela
échoue : parmi les lignes rouges figurent « Béa possède la citoyenneté britannique
à 2022-03-01 » et « Béa réside durablement au Royaume - Uni à 2022-03-01 ». Le test
`un attend les réponses [].` consigne exactement ce résultat : les crochets vides
signifient « aucune réponse ».

6. Choisissez **Divers → Exécuter les Tests du Programme…**.

La fenêtre affiche quatre tests réussis : les deux de l'exemple et les deux vôtres.

Pour voir à quoi ressemble un échec, remplacez dans le scénario `marie` la date de
la réponse attendue par `2022-03-02`, puis relancez les tests. Le test de `marie`
porte maintenant une croix rouge ; sous **Attendu** figure « Marie acquiert la
citoyenneté britannique à 2022-03-02 », sous **Obtenu** « Marie acquiert la
citoyenneté britannique à 2022-03-01 ». Remettez ensuite la bonne date.

### Les contractions dans les réponses

Une réponse est affichée sans contraction, alors qu'une explication les rétablit.
Pour le constater, ajoutez cette requête à la fin du programme :

```
requête naissance est :
    quelle personne naît à quel lieu à quelle date.
```

Avec le scénario `marie`, la réponse s'affiche « Marie naît à le Royaume-Uni à
2022-03-01 », et l'explication « Marie naît au Royaume-Uni à 2022-03-01 ». Dans un
test, vous pouvez écrire la réponse attendue sous l'une ou l'autre forme ; la ligne
suivante, ajoutée au scénario `marie`, est un test qui réussit :

```
    naissance attend les réponses ["Marie naît au Royaume-Uni à 2022-03-01"].
```

Pour que les réponses se lisent bien, rédigez les modèles de sorte qu'aucun trou dont
la valeur commence par `le` ou `les` ne suive directement `à` ou `de`.

---

## 7. Négation, exceptions et nombres

Le programme suivant n'est pas un exemple du serveur ; collez-le dans un nouvel
onglet (**Fichier → Nouveau**). Il s'inspire, en le simplifiant beaucoup, du droit
du licenciement : le salarié a droit à un préavis sauf faute grave, et l'indemnité
légale vaut un quart de mois de salaire par année d'ancienneté (pour les dix
premières années, ce que le programme ne vérifie pas).

```
la langue cible est: prolog.

les modèles sont :
*une personne* travaille pour *une entreprise*.
*une personne* est en période d'essai.
*une personne* a commis une faute grave.
*une personne* a droit à un préavis.
*une personne* perçoit un salaire mensuel de *un montant*.
*une personne* a une ancienneté de *un nombre* années.
*une personne* a droit à une indemnité de *un montant*.

la base de connaissances licenciement comprend :

une personne a droit à un préavis
si la personne travaille pour une entreprise
    et il n'est pas vrai que la personne est en période d'essai
sauf si la personne a commis une faute grave.

une personne a droit à une indemnité d'un montant
si la personne a droit à un préavis
    et la personne perçoit un salaire mensuel d'un salaire
    et la personne a une ancienneté d'un nombre années
    et le nombre est supérieur ou égal à 1
    et le montant = le salaire * le nombre / 4.

scénario atelier est :
    Paul travaille pour la société Dupont.
    Paul perçoit un salaire mensuel de 2.400,50.
    Paul a une ancienneté de 10 années.
    Léa travaille pour la société Dupont.
    Léa est en période d'essai.
    Hugo travaille pour la société Dupont.
    Hugo a commis une faute grave.
    préavis attend les réponses ["Paul a droit à un préavis"].
    indemnité attend les réponses ["Paul a droit à une indemnité de 6001,25"].

requête préavis est :
    quelle personne a droit à un préavis.

requête indemnité est :
    quelle personne a droit à une indemnité de quel montant.
```

**La négation.** `il n'est pas vrai que la personne est en période d'essai` est
vraie lorsque le système ne peut pas établir `la personne est en période d'essai`
à partir des règles et des faits du programme. Vous pouvez aussi écrire `il est
faux que` ou `il est exclu que`. Le `n'` de `il n'est pas vrai que` est une
élision comme les autres.

**L'exception.** `sauf si` introduit une exception à la règle : la règle vaut si
ses conditions sont remplies, sauf si la condition qui suit `sauf si` est établie.
C'est la même chose qu'une condition `et il n'est pas vrai que …`, mais la lecture
est plus proche d'un texte juridique. Dans le scénario `atelier`, la requête
`préavis` répond seulement « Paul a droit à un préavis » : Léa est en période
d'essai, et Hugo a commis une faute grave. L'explication de Paul montre, en vert,
« il n'est pas vrai que Paul est en période d'essai » et « il n'est pas vrai que
Paul a commis une faute grave », avec chacune, en rouge en dessous, la phrase que
le système n'a pas pu établir.

**Les nombres.** Les nombres s'écrivent à la française : la virgule avant les
décimales, le point entre les milliers (`2.400,50`, `1.000.000`). `est supérieur ou
égal à`, `est inférieur à` et leurs semblables comparent deux nombres ; ils
existent au masculin et au féminin (`est supérieure ou égale à`). Le signe `=`
calcule : `le montant = le salaire * le nombre / 4`. La requête `indemnité` répond
« Paul a droit à une indemnité de 6001,25 ». La réponse n'a pas de séparateur de
milliers. Le symbole de l'euro ne fait pas partie du nombre : si vous voulez
l'unité, mettez-la dans le modèle, par exemple `… de *un montant* euros`.

Dans l'explication de cette réponse, le calcul s'affiche « 6001,25 = 2400.5*10/4 » :
les nombres du calcul gardent le point décimal. C'est une imperfection de
l'affichage, pas du résultat.

---

## 8. Ce que le Français Logique ne lit pas

Le Français Logique lit beaucoup de phrases françaises, mais pas toutes. Voici les
écueils les plus fréquents.

- **L'accord des mots fixes.** Le système compare les mots fixes lettre à lettre.
  Avec le modèle `*une personne* est salariée de *une entreprise*`, le fait `Paul
  est salarié de la société Dupont` ne correspond à aucun modèle : dans un scénario, l'éditeur le signale comme une
  erreur, dans une règle par un avertissement ; seule une phrase qui correspond par
  hasard à un autre modèle passe sans message. Choisissez des tournures sans
  accord (`*une personne* travaille pour *une entreprise*`), ou écrivez chaque fait
  avec exactement la forme du modèle.
- **`ne … pas` n'est pas une négation.** `la personne n'est pas en période
  d'essai` ne correspond à aucun modèle ; l'éditeur l'avertit. Écrivez `il n'est
  pas vrai que la personne est en période d'essai`.
- **Une phrase suit l'ordre de son modèle.** `à 2021-10-09, John naît au
  Royaume-Uni` ne correspond pas au modèle `*une personne* naît à *un lieu* à *une
  date*`, et l'éditeur signale un modèle manquant. Seuls les mots `au`, `du`, `d'`,
  `l'` et leurs semblables changent de forme.
- **Pas de pronoms, de relatives ni de pluriels.** `une personne qui réside …`,
  `si elle réside …`, `Paul et Léa travaillent …` ne sont pas lus. Écrivez un fait
  par phrase et répétez le nom.
- **Un nom garde la même forme partout.** `la société Dupont` et `société Dupont`
  sont deux noms différents ; l'éditeur le signale.
- **Deux trous doivent être séparés par un mot.** Au lieu de `*une personne* doit
  *un montant* *une personne*`, écrivez `*une personne* doit *un montant* à *une
  personne*`. (L'éditeur le signale, pour l'instant en anglais.)
- **Les dates s'écrivent `2026-03-02`**, et non `02/03/2026` ni `2 mars 2026`.

Donnez donc toujours des réponses attendues à vos scénarios. Si le système lit une
phrase autrement que vous ne l'entendez, un test échoue, et vous le voyez.

---

## 9. Pour aller plus loin

Vous connaissez maintenant les pièces d'un programme en Français Logique : les
modèles, les faits et les règles de la base de connaissances, les scénarios, les
requêtes, les explications et les tests. Pour la suite :

- La [référence du Français Logique](../reference/language.fr.md) décrit chaque
  construction de la langue, avec ses mots-clés français.
- Le guide [Logical English in other languages](../guide/languages.md) (en
  anglais) compare les six langues et dit comment régler la langue des menus.
- Le dossier [`examples/fr/`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/examples/fr/README.md) contient l'exemple de
  la citoyenneté. Un exemple plus important, le règlement européen sur
  l'intelligence artificielle appliqué aux agents d'un courtier en assurance, se
  trouve dans
  [`examples/regulatory/fr_reglement_ia/`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/examples/regulatory/fr_reglement_ia/README.md) ;
  chaque règle y cite l'article dont elle vient.
- Si vous connaissez Catala, les programmes Catala de la législation sociale
  française (allocations familiales, aides au logement, SMIC) ont des jumeaux en
  Français Logique dans `examples/migration/catala/`, par exemple
  [`bmaf`](https://github.com/LogicalContractsOrg/LogicalEnglish2/blob/main/examples/migration/catala/bmaf/bmaf.le) ; le guide
  [Catala and Logical English](../integrations/catala.md) les présente.
- L'introduction anglaise,
  [A Gentle Introduction to Logical English 2](intro-to-le/intro-to-le.md), montre
  les autres outils de l'éditeur : **Variations de scénario** (« et si… »),
  **Inverser…** (le plus petit changement qui renverse le résultat), l'explication
  de ce qui *n'est pas* établi, **Tracer** et le **Jeu de la preuve**. Ces outils
  fonctionnent aussi avec les programmes en Français Logique.
- Le menu **Aide** de l'éditeur mène à toute la documentation. Un clic droit sur un
  mot du programme, puis **Documentation sur ceci**, ouvre la page qui en parle.

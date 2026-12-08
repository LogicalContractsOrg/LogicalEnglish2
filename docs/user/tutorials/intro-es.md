# Introducción al Español Lógico

*Tipo: tutorial · Público: recién llegados, a menudo juristas o funcionarios · Estado: actual (comprobado el 2026-12-08)*

El **Español Lógico** es la versión española del Logical English (LE). Es
español corriente, pero con un repertorio pequeño de formas de frase. Con
esas frases se escribe una regla tal como aparece en una ley o en un
contrato, y después se le pregunta al sistema qué dice esa regla sobre un
caso concreto. El sistema responde y, para cada respuesta, muestra por qué.

Este tutorial recorre un programa corto, un fragmento de la ley británica de
nacionalidad, desde su primera frase hasta su primera prueba. Por el camino
veremos qué son una plantilla, un hecho, una regla, un escenario y una
consulta, cómo se lee la explicación de una respuesta, cómo se escribe un
caso propio y cómo se le pide al sistema que compruebe, cada vez que el
programa cambia, que las respuestas siguen siendo las esperadas. Un segundo
programa, sobre exámenes, muestra la negación. No hace falta saber programar.

El Español Lógico es, por ahora, un **borrador**. Sus palabras clave se
tradujeron cuando se construyó, en julio de 2026, y desde entonces un autor
de habla hispana, Jacinto Dávila, ha escrito con ellas varios de los
ejemplos; aun así, quedan frases españolas que el sistema todavía no lee
como un lector esperaría (la sección 9 reúne las que conocemos), y los
asistentes del editor trabajan con instrucciones en inglés. La versión inglesa sigue siendo la de
referencia: la mayor parte de la documentación y de los ejemplos está en
inglés.

Todo se hace en el navegador, en **<https://le2.logicalcontracts.com>**, sin
instalar nada.

## Índice

- [1. Poner los menús en español](#1-poner-los-menús-en-español)
- [2. Abrir el programa `ciudadania`](#2-abrir-el-programa-ciudadania)
- [3. Leer el programa](#3-leer-el-programa)
- [4. Hacer una consulta](#4-hacer-una-consulta)
- [5. Leer la explicación](#5-leer-la-explicación)
- [6. Un escenario propio](#6-un-escenario-propio)
- [7. Pruebas: decir qué se espera](#7-pruebas-decir-qué-se-espera)
- [8. La negación: una evaluación justa](#8-la-negación-una-evaluación-justa)
- [9. Precauciones con el español](#9-precauciones-con-el-español)
- [10. Adónde ir después](#10-adónde-ir-después)

---

## 1. Poner los menús en español

El editor maneja dos idiomas independientes: el de los menús, botones y
mensajes, y el del programa abierto. El idioma del programa lo fija la primera
frase del propio programa (sección 3); el de los menús se elige en el editor.

La primera vez que se abre, el editor usa el idioma preferido del navegador.
Si su navegador ya está en español, los menús aparecen en español y puede
pasar a la sección 2. Si no:

1. Abra el editor en <https://le2.logicalcontracts.com>.
2. Abra el menú **Misc**.
3. Sitúe el puntero del ratón sobre **Language**.
4. En la lista que se despliega al lado, seleccione **Español**.

La página se vuelve a cargar con los menús en español: **Archivo**,
**Editar**, **Varios** y **Ayuda**. El navegador recuerda la elección para la
próxima visita. Para cambiarla otra vez, el camino es **Varios ▸ Idioma**.

Con los menús en español, **Archivo ▸ Nuevo** empieza un programa nuevo que
ya trae la primera frase del Español Lógico.

## 2. Abrir el programa `ciudadania`

El servidor guarda muchos programas de ejemplo. Los de Español Lógico están
en la carpeta `es`. Para abrir el primero:

1. Abra el menú **Archivo**.
2. Seleccione **Abrir ejemplo del servidor...**.
3. En la ventana que aparece, escriba `ciudadania` en el cuadro de búsqueda.
4. Seleccione `es/ciudadania` y ábralo.

El programa aparece en el centro del editor, con las palabras clave en color.
Lo que se abre es una copia: los cambios que haga no modifican el archivo del
servidor.

Hay otro camino, cómodo si solo le interesan los programas en español: la
página <https://le2.logicalcontracts.com/multilingual?lang=es> muestra
únicamente los ejemplos de Español Lógico, y un clic en cualquiera de ellos lo
abre en el editor. La página de inicio del editor tiene una línea **Otros
idiomas** que lleva hasta allí.

## 3. Leer el programa

Este es el programa completo. Es la versión española del ejemplo clásico de
Logical English sobre la adquisición de la ciudadanía británica por
nacimiento:

<!-- from: examples/es/ciudadania.le -->
```le
% Traducción española del ejemplo clásico de ciudadanía británica (Español Lógico).
el lenguaje objetivo es: prolog.

las plantillas son:
*una persona* adquiere ciudadanía británica en *una fecha*.
*una persona* nació en *un lugar* en *una fecha*,
*una fecha* es posterior al inicio de vigencia,
*una persona* es la madre de *una persona*,
*una persona* es el padre de *una persona*,
*una persona* es ciudadana británica en *una fecha*,
*una persona* es residente en el Reino Unido en *una fecha*,
*una persona* dice que *una frase*,
*una persona* está calificada para determinar paternidad.

la base de conocimiento ciudadania incluye:

una persona adquiere ciudadanía británica en una fecha
si la persona nació en el Reino Unido en la fecha
	y la fecha es posterior al inicio de vigencia
	y una otra persona es la madre de la persona
    	o la otra persona es el padre de la persona
	y la otra persona es ciudadana británica en la fecha
    	o la otra persona es residente en el Reino Unido en la fecha.

una persona es el padre de una otra persona
si una tercera persona dice
    que la persona es el padre de la otra persona
    y la tercera persona está calificada para determinar paternidad.

escenario alicia es:
    John nació en el Reino Unido en 2021-10-09.
	2021-10-09 es posterior al inicio de vigencia.
	Alicia es la madre de John.
	Alicia es ciudadana británica en 2021-10-09.
    uno espera respuestas ["John adquiere ciudadanía británica en 2021-10-09"].

escenario harry es:
	John nació en el Reino Unido en 2021-10-09.
	2021-10-09 es posterior al inicio de vigencia.
	Harry dice que Harry es el padre de John.
	Harry está calificada para determinar paternidad.
	Harry es residente en el Reino Unido en 2021-10-09.
    uno espera respuestas ["John adquiere ciudadanía británica en 2021-10-09"].

consulta uno es:
    cuál persona adquiere ciudadanía británica en cuál fecha.
```

Las líneas que empiezan por `%` son comentarios, y el sistema las ignora.
Veamos el resto por partes.

### La primera frase

`el lenguaje objetivo es: prolog.` le dice al editor que el programa está
escrito en Español Lógico (eso lo indican las palabras `el lenguaje objetivo
es`) y que debe ejecutarlo el motor de razonamiento habitual (`prolog`). Sin
esta frase, el editor leería el programa como si estuviera en inglés, y nada
de lo demás tendría sentido.

### Plantillas

Antes de usar una frase, el programa declara su forma. Cada forma se llama
**plantilla**, y las plantillas van después de `las plantillas son:`:

<!-- from: examples/es/ciudadania.le lines 5-8 -->
```le
*una persona* adquiere ciudadanía británica en *una fecha*.
*una persona* nació en *un lugar* en *una fecha*,
*una fecha* es posterior al inicio de vigencia,
*una persona* es la madre de *una persona*,
```

Las partes entre asteriscos son los huecos que cambian de una frase a otra; el
sustantivo de cada hueco (`persona`, `lugar`, `fecha`) dice qué clase de cosa
cabe en él. Las demás palabras (`adquiere ciudadanía británica en`, `es la
madre de`) son fijas, y por ellas reconoce el sistema a qué plantilla
pertenece cada frase. Con la plantilla `*una persona* es la madre de *una
persona*`, el sistema acepta la frase `Alicia es la madre de John` y también
la pregunta `cuál persona es la madre de cuál persona`.

La plantilla `*una persona* dice que *una frase*` tiene un hueco para una
frase entera, no para una cosa: permite escribir `Harry dice que Harry es el
padre de John`.

### Hechos

Un **hecho** es una frase que sigue una plantilla y termina en punto. Los
hechos de este programa están en los escenarios:

<!-- from: examples/es/ciudadania.le lines 31-34 -->
```le
    John nació en el Reino Unido en 2021-10-09.
	2021-10-09 es posterior al inicio de vigencia.
	Alicia es la madre de John.
	Alicia es ciudadana británica en 2021-10-09.
```

`John`, `Alicia` y `el Reino Unido` son **constantes**, es decir, nombres de
cosas concretas. Las fechas se escriben con el año delante: `2021-10-09` es el
9 de octubre de 2021.

### Reglas

Una **regla** dice que una conclusión es verdadera si lo son ciertas
condiciones. Primero va la conclusión y, después de `si`, las condiciones:

<!-- from: examples/es/ciudadania.le lines 17-23 -->
```le
una persona adquiere ciudadanía británica en una fecha
si la persona nació en el Reino Unido en la fecha
	y la fecha es posterior al inicio de vigencia
	y una otra persona es la madre de la persona
    	o la otra persona es el padre de la persona
	y la otra persona es ciudadana británica en la fecha
    	o la otra persona es residente en el Reino Unido en la fecha.
```

Fíjese en los artículos. `una persona` introduce una **variable**, un lugar
que puede ocupar cualquier persona, y `la persona`, más adelante, se refiere a
esa misma persona. `una otra persona` introduce una segunda variable, y `la
otra persona` vuelve a ella. (`una otra persona` no es buen español; la
sección 9 explica por qué hace falta el `una` y qué alternativas hay.) A lo
largo de toda la regla, las mismas palabras designan la misma cosa.

La sangría de las líneas forma parte del significado. Cada línea que empieza
por `o` está más sangrada que la anterior y es una alternativa a ella: la otra
persona tiene que ser la madre *o* el padre, y tiene que ser ciudadana
británica *o* residente en el Reino Unido. Leída en voz alta, la regla dice:
una persona adquiere la ciudadanía británica en una fecha si nació en el Reino
Unido en esa fecha, si la fecha es posterior al inicio de vigencia de la ley,
y si su madre o su padre es ciudadano británico o residente en el Reino Unido
en esa fecha.

La segunda regla dice cuándo alguien es el padre de alguien: cuando una
tercera persona, calificada para determinar la paternidad, lo dice.

<!-- from: examples/es/ciudadania.le lines 25-28 -->
```le
una persona es el padre de una otra persona
si una tercera persona dice
    que la persona es el padre de la otra persona
    y la tercera persona está calificada para determinar paternidad.
```

Las reglas van después de `la base de conocimiento ciudadania incluye:`. La
**base de conocimiento** es el conjunto de las reglas del programa, y
`ciudadania` es su nombre.

### Escenarios y consultas

Un **escenario** es un conjunto de hechos con nombre, que describe un caso.
Este programa tiene dos escenarios, `alicia` y `harry`, que difieren en cómo
se vincula John con un progenitor británico o residente. Una **consulta** es
la pregunta que se le hace al programa:

<!-- from: examples/es/ciudadania.le lines 45-46 -->
```le
consulta uno es:
    cuál persona adquiere ciudadanía británica en cuál fecha.
```

`cuál persona` y `cuál fecha` son los huecos que el sistema va a rellenar.
También puede escribirse `qué persona … en qué fecha`, que suena más natural
y da las mismas respuestas. La última línea de cada escenario, la que empieza
por `uno espera respuestas`, es una prueba; la veremos en la sección 7.

## 4. Hacer una consulta

Las consultas se hacen en la pestaña **Consulta**, en la parte inferior del
editor.

1. En la lista **Escenario**, seleccione `alicia`.
2. En la lista **Consulta**, seleccione `cuál persona adquiere ciudadanía
   británica en cuál fecha (uno)`.
3. Haga clic en el botón **Consulta**.

A la izquierda, bajo **RESPUESTAS**, aparece una respuesta:

- *John adquiere ciudadanía británica en 2021-10-09*

Pruebe también el escenario `harry`: da la misma respuesta, pero por otro
camino. Aquí la madre no aparece; es el padre quien está en el Reino Unido, y
la paternidad se establece porque alguien calificado la afirma.

Si el programa tiene un error, el botón **Consulta** no funciona: busque
primero las líneas subrayadas en rojo en el texto. Si una consulta tarda
demasiado, aparece un botón **Interrumpir** que la detiene.

La dirección que muestra el navegador pasa a incluir el ejemplo, el escenario
y la consulta. Quien reciba esa dirección verá la misma consulta.

## 5. Leer la explicación

Tras una consulta, la primera respuesta queda seleccionada y el panel
**EXPLICACIÓN**, a la derecha, muestra por qué es verdadera. En el escenario
`alicia`, la explicación es un árbol con la respuesta arriba y, debajo, las
cuatro condiciones de la regla que se cumplieron:

- *John adquiere ciudadanía británica en 2021-10-09*
  - *John nació en el Reino Unido en 2021-10-09*
  - *2021-10-09 es posterior al inicio de vigencia*
  - *Alicia es la madre de John*
  - *Alicia es ciudadana británica en 2021-10-09*

Cada línea corresponde a una condición, y su color indica qué concluyó el
sistema sobre ella: verde si la demostró, rojo si no pudo demostrarla y ámbar
si tuvo que suponerla. Aquí todas las líneas están en verde. De las
alternativas unidas por `o`, el árbol muestra solo la que se cumplió: la
madre, y no el padre; la ciudadanía, y no la residencia.

Para ver de dónde sale una línea:

1. Haga clic en una línea del árbol.

El editor salta a la regla o al hecho que la produjo y lo resalta. Los botones
`−` y `+` pliegan y despliegan las ramas del árbol. Un clic con el botón
derecho del ratón sobre el árbol ofrece **Copiar explicación**, que copia la
explicación como texto, lista para pegarla en un documento.

Merece la pena mirar también la explicación del escenario `harry`, que tiene
dos pisos. Harry es el padre de John porque alguien calificado para
determinarlo lo dice, y John adquiere la ciudadanía porque su padre es
residente en el Reino Unido:

- *John adquiere ciudadanía británica en 2021-10-09*
  - *John nació en el Reino Unido en 2021-10-09*
  - *2021-10-09 es posterior al inicio de vigencia*
  - *Harry es el padre de John*
    - *Harry dice que Harry es el padre de John*
    - *Harry está calificada para determinar paternidad*
  - *Harry es residente en el Reino Unido en 2021-10-09*

En este escenario, la tercera persona de la regla es el propio Harry: nada
impide que la misma persona ocupe dos variables distintas. Observe también
*Harry está calificada*: la palabra `calificada` es fija en la plantilla, de
modo que la concordancia de género no cambia con la persona (sección 9).

## 6. Un escenario propio

Hasta ahora hemos usado los casos que traía el programa. Ahora vamos a
escribir dos: el de Lucía, cuya madre, Carmen, reside en el Reino Unido, y el
mismo caso sin esa residencia.

1. En el editor, sitúe el cursor en la línea en blanco que hay antes de
   `consulta uno es:`.
2. Escriba los dos escenarios siguientes.
3. En la pestaña **Consulta**, abra la lista **Escenario**, que ahora incluye
   `carmen` y `sin_vínculo`.
4. Seleccione `carmen` y haga clic en **Consulta**.

```le
escenario carmen es:
    Lucía nació en el Reino Unido en 2023-05-02.
    2023-05-02 es posterior al inicio de vigencia.
    Carmen es la madre de Lucía.
    Carmen es residente en el Reino Unido en 2023-05-02.
    uno espera respuestas ["Lucía adquiere ciudadanía británica en 2023-05-02"].

escenario sin_vínculo es:
    Lucía nació en el Reino Unido en 2023-05-02.
    2023-05-02 es posterior al inicio de vigencia.
    Carmen es la madre de Lucía.
    uno espera respuestas [].
```

El escenario `carmen` da la respuesta *Lucía adquiere ciudadanía británica en
2023-05-02*, y la explicación muestra, en verde, que Lucía nació en el Reino
Unido, que Carmen es su madre y que Carmen es residente en el Reino Unido en
esa fecha.

Ahora seleccione `sin_vínculo` y vuelva a hacer clic en **Consulta**. En este
escenario Carmen es la madre de Lucía, pero no es ciudadana británica ni
residente en el Reino Unido, y nada dice quién es el padre. La lista de
respuestas muestra **Sin respuestas (falso)**, y el panel **EXPLICACIÓN**
muestra entonces por qué falló la consulta: en verde, las condiciones que se
cumplieron (Lucía nació en el Reino Unido, Carmen es la madre de Lucía); en
rojo, las que faltaron (*Carmen es ciudadana británica en 2023-05-02*,
*Carmen es residente en el Reino Unido en 2023-05-02* y *una persona es el
padre de Lucía*).

Un escenario es la manera más sencilla de preguntar "¿y si…?": se copia un
escenario, se cambia un hecho y se compara la respuesta.

## 7. Pruebas: decir qué se espera

Los dos escenarios de la sección anterior terminan con una línea como esta:

```le
    uno espera respuestas ["Lucía adquiere ciudadanía británica en 2023-05-02"].
```

Esa línea es una **prueba**. Dice que, en este escenario, la consulta `uno`
debe dar exactamente estas respuestas, escritas entre comillas y separadas
por comas dentro de los corchetes. `uno espera respuestas []` dice que la
consulta no debe dar ninguna respuesta, como en el escenario `sin_vínculo`.

Para ejecutar de una vez todas las pruebas del programa:

1. Abra el menú **Varios**.
2. Seleccione **Ejecutar las Pruebas del Programa…**.

Se abre una ventana titulada **Pruebas de** seguido del nombre del archivo. La
primera línea dice cuántas pruebas se superaron y cuántas fallaron; con sus
dos escenarios nuevos, el programa tiene cuatro pruebas, y las cuatro se
superan. Debajo, una tabla tiene una fila por prueba, con las columnas
**Escenario**, **Consulta**, **Esperado** y **Obtenido**, y una ✓ verde a la
izquierda de cada prueba superada.

Para ver una prueba que falla, cambie en el escenario `carmen` la fecha
esperada de `2023-05-02` a `2023-05-03` y vuelva a ejecutar las pruebas. La
fila de `carmen` aparece ahora con una ✗ roja: en **Esperado** está la fecha
que usted escribió, y en **Obtenido**, la que dio el programa. Un clic en esa
fila selecciona el escenario y la consulta en la pestaña **Consulta**, para
que pueda ver la explicación. Al terminar, vuelva a poner la fecha correcta.

Las pruebas son lo que permite cambiar un programa con tranquilidad. Cuando
se corrige una regla, basta con ejecutar las pruebas para saber si algún caso
que ya estaba bien ha dejado de estarlo.

## 8. La negación: una evaluación justa

Muchas normas dicen que algo vale *salvo que* ocurra otra cosa. El programa
`es/justa`, escrito por Jacinto Dávila, dice cuándo un examen es una
evaluación justa. Ábralo como en la sección 2, buscando `justa`. Estas son
sus dos reglas:

<!-- from: examples/es/justa.le lines 14-23 -->
```le
una evaluación es una evaluación justa si 
    la evaluación corresponde con los contenidos correctos
    y la evaluación se realiza en el momento correcto
    y no es el caso que
        la evaluación ofrece ventajas a un participante. 

una evaluación ofrece ventajas a un participante si
    el participante recibe ayuda indebida para responder la evaluación
    o el participante ocupa más tiempo del previsto para realizar la evaluación 
    o el participante se copia de fuentes no autorizadas en la evaluación.
```

La primera regla usa `no es el caso que`: un examen es justo si corresponde
con los contenidos correctos, si se realiza en el momento correcto y si *no*
ofrece ventajas a ningún participante. La segunda regla dice qué significa
ofrecer ventajas, con tres alternativas unidas por `o`.

El escenario `probable` describe dos exámenes parciales. En el primero, tres
estudiantes recibieron alguna ventaja; en el segundo, ninguno. Con ese
escenario, la consulta `justa` da una sola respuesta:

- *el segundo parcial es una evaluación justa*

La explicación de esa respuesta termina en una línea que empieza por *no es
el caso que*. Al desplegarla se ven, en rojo, las tres maneras de ofrecer
ventajas que el sistema intentó demostrar sin conseguirlo. En una negación,
ese rojo es justamente lo que hace verdadera la respuesta. Para el primer
parcial, la consulta `participante` responde con quién obtuvo la ventaja:
*el primer parcial ofrece ventajas a fulano*, *… a mengano* y *… a zutano*.

Este programa no trae ninguna prueba. Añada usted la primera: escriba esta
línea al final del escenario `probable`, justo después de *el segundo parcial
se realiza en el momento correcto.*, y ejecute las pruebas como en la sección
7.

```le
justa espera respuestas ["el segundo parcial es una evaluación justa"].
```

La ventana de pruebas muestra una prueba, superada.

## 9. Precauciones con el español

El Español Lógico lee español, pero con algunas limitaciones que conviene
conocer desde el principio.

- **`otra` sin artículo.** `una otra persona` introduce una variable nueva;
  `otra persona`, sin `una`, no: el sistema la lee como el nombre de alguien
  llamado "otra persona", y la regla deja de dar respuestas (el editor avisa
  de que *la otra persona* y *otra persona* solo se diferencian en el
  artículo). Si `una otra persona` le suena mal, escriba `alguna otra
  persona`, o `una segunda persona` y después `la segunda persona`: las dos
  formas funcionan.
- **Contracciones.** `del` y `al` se leen como `de el` y `a el`, y puede
  escribir cualquiera de las dos formas. La explicación muestra la forma
  contraída, pero la lista de respuestas puede mostrar la forma separada: con
  la plantilla `*una persona* es nacional de *un país*` y el hecho `Ana es
  nacional del Perú.`, la respuesta dice *Ana es nacional de el Perú*. Para
  que las respuestas se lean bien, evite que una contracción caiga entre una
  palabra fija de la plantilla y un nombre con artículo.
- **Género.** Las palabras fijas de una plantilla no concuerdan con la
  persona: `*una persona* está calificada para determinar paternidad` produce
  *Harry está calificada*. Si necesita las dos formas, hacen falta dos
  plantillas; el ejemplo `dragon_feliz` declara `está sana` y `está sano` por
  separado.
- **Números.** La coma es el separador decimal y el punto separa los miles:
  `1.234,5` es mil doscientos treinta y cuatro con cinco. En una lista,
  escriba un espacio después de cada coma, `[1, 5]`, para que el editor no la
  tome por una coma decimal.
- **Fechas.** Se escriben siempre con el año delante: `2026-12-08`.
- **Dos huecos seguidos** en una plantilla no se aceptan, en español ni en
  ningún otro idioma: entre `*una persona*` y `*una cosa*` tiene que haber al
  menos una palabra fija.

## 10. Adónde ir después

Los otros programas de la carpeta `es` muestran construcciones que este
tutorial no ha usado:

- `dragon_feliz` usa `para todos los casos en que … es el caso que` para una
  condición que tiene que cumplirse en todos los casos (un dragón es feliz si
  todos sus hijos están sanos);
- `conjuntos` define cuándo un conjunto es subconjunto de otro, y llama a
  Prolog desde una regla;
- `alicia` marca una plantilla como `asumible`, de modo que el sistema puede
  responder con suposiciones: *Alicia es feliz*, suponiendo que *a lógica le
  gusta Alicia*;
- `angeldelsol`, sobre biología de las aves, encadena varias reglas y una
  negación para razonar sobre el dimorfismo sexual de los colibríes.

Un programa mayor aplica el Español Lógico a la legislación española: el
seguro de riesgos extraordinarios del Real Decreto 300/2004, que decide si un
siniestro lo paga la aseguradora o el Consorcio de Compensación de Seguros
(`regulatory/es_riesgos_extraordinarios/quien_paga`). Cada regla cita el
artículo, el apartado y la letra de donde procede, y sus ocho escenarios
(un garaje anegado, un vendaval, una gotera…) traen sus propias pruebas.
También se abre con **Archivo ▸ Abrir ejemplo del servidor...**.

Para consultar una construcción concreta, la [Referencia del Español
Lógico](../reference/language.es.md) las describe una a una, con las mismas
secciones numeradas que la referencia inglesa. La guía [Logical English in
other languages](../guide/languages.md) compara las palabras clave de los
seis idiomas. Y el tutorial inglés, [A Gentle Introduction to Logical English
2](intro-to-le/intro-to-le.md), llega mucho más lejos: el "¿y si…?" con
**Variaciones de escenario**, las suposiciones, la pregunta "¿por qué no?",
las citas de las fuentes, el depurador y las pantallas para los usuarios de
un programa. Todo lo que se muestra allí funciona también en un programa en
español, con las palabras clave del Español Lógico.

Los programas en español están también en el repositorio público, en
[`examples/es/`](https://github.com/LogicalContractsOrg/LogicalEnglish2/tree/main/examples/es).

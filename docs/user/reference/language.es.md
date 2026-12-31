# Referencia del Español Lógico (LE)

*Tipo: referencia · Público: usuarios, programadores y los asistentes (las funciones de LLM la leen entera) · Estado: actual (comprobado el 2026-12-20)*

Este documento describe las construcciones del Logical English (LE) en su variante
española, el **Español Lógico**. Una construcción es una forma de frase o de sección
del lenguaje. La lista es la de las construcciones que acepta en español
`le_grammar.pl`, la parte del software que lee un documento LE, con las palabras de
`i18n/keywords.csv` (las palabras clave) y de `i18n/system_templates.csv` (las
plantillas del sistema). Un programa declara su idioma en su **primera frase**:
`el lenguaje objetivo es: prolog.`

El Español Lógico tiene el estado de *borrador* (`draft` en `i18n/languages.csv`):
sus palabras clave cubren el lenguaje entero, pero algunas construcciones todavía no
funcionan en español, y la versión inglesa sigue siendo la de referencia. Cada sección
afectada lo dice en su lugar. Los casos conocidos son el
carácter `#` como comentario (§10) y los recursos escritos en inglés: las bibliotecas,
la ontología publicada y la biblioteca de precedentes (§14, §14.2, §14.6, §17.8). Lo
que es propio del español (las contracciones `del` y `al`, el género de las palabras
fijas, los artículos de los nombres, la coma decimal) está reunido en la §18, que la
referencia inglesa no tiene.

Las secciones 1 a 17 llevan los mismos números que las de la referencia inglesa,
[language.md](language.md), de modo que una cita "§" de los mensajes del verificador
vale para las dos. Los ejemplos en Español Lógico se han comprobado con el sistema;
cuando una sección remite a un ejemplo en inglés, lo dice. La
[Introducción al Español Lógico](../tutorials/intro-es.md) es el tutorial
correspondiente.

## Índice
- [Referencia del Español Lógico (LE)](#referencia-del-español-lógico-le)
  - [Índice](#índice)
  - [1. Secciones del documento](#1-secciones-del-documento)
  - [2. Plantillas](#2-plantillas)
    - [2.1 Añadidos a una plantilla (después de `;`)](#21-añadidos-a-una-plantilla-después-de-)
      - [2.1.1 `; opuesto: <plantilla>`](#211--opuesto-plantilla)
      - [2.1.2 `; sinónimo <plantilla>`](#212--sinónimo-plantilla)
      - [2.1.3 `; preposicional`](#213--preposicional)
      - [2.1.4 `; asumible`](#214--asumible)
      - [2.1.5 `; indefinido`](#215--indefinido)
      - [2.1.6 `; juzgado`](#216--juzgado)
      - [2.1.7 `; memorable`](#217--memorable)
      - [2.1.8 `; un valor`](#218--un-valor)
      - [2.1.9 `; vía servicio <nombre>`](#219--vía-servicio-nombre)
      - [2.1.10 `; imagen "<dirección>"`](#2110--imagen-dirección)
      - [2.1.11 `; <valor> por defecto`](#2111--valor-por-defecto)
      - [2.1.12 `; conocido como <nombre>`](#2112--conocido-como-nombre)
    - [2.2 Plantillas preposicionales](#22-plantillas-preposicionales)
    - [2.3 Constantes con nombre: `las constantes son:`](#23-constantes-con-nombre-las-constantes-son)
    - [2.4 Funciones: `las funciones son:`](#24-funciones-las-funciones-son)
    - [2.5 Plantillas memorables: `; memorable`](#25-plantillas-memorables--memorable)
  - [3. Reglas y hechos](#3-reglas-y-hechos)
    - [3.1 Secciones de reglas](#31-secciones-de-reglas)
    - [3.2 Cuerpos de consultas](#32-cuerpos-de-consultas)
    - [3.3 Restricciones de integridad: `no puede ser cierto que …`](#33-restricciones-de-integridad-no-puede-ser-cierto-que-)
  - [4. Operadores lógicos](#4-operadores-lógicos)
  - [5. Agregados](#5-agregados)
  - [6. Variables y constantes](#6-variables-y-constantes)
    - [6.0 Expresiones definidas: referencia anterior o constante global](#60-expresiones-definidas-referencia-anterior-o-constante-global)
    - [6.1 Nombres y tipos de las variables](#61-nombres-y-tipos-de-las-variables)
    - [6.2 Comprobación de tipos](#62-comprobación-de-tipos)
    - [6.3 Una variable en un hecho: "cada", no "algún"](#63-una-variable-en-un-hecho-cada-no-algún)
  - [7. Aritmética y comparaciones](#7-aritmética-y-comparaciones)
    - [7.1 Fechas y comparaciones de fechas](#71-fechas-y-comparaciones-de-fechas)
  - [8. Taxonomía (ontología)](#8-taxonomía-ontología)
  - [9. Palabras ignorables](#9-palabras-ignorables)
  - [10. Comentarios](#10-comentarios)
  - [11. Metaplantillas](#11-metaplantillas)
  - [12. Pruebas y expectativas](#12-pruebas-y-expectativas)
  - [13. Predicados del sistema](#13-predicados-del-sistema)
  - [14. Recursos incluidos](#14-recursos-incluidos)
    - [14.1 Recursos Prolog (`.pl`)](#141-recursos-prolog-pl)
    - [14.2 Bibliotecas incluidas (`lib/`)](#142-bibliotecas-incluidas-lib)
    - [14.3 Escenarios de otros archivos (`incluye estos escenarios:`)](#143-escenarios-de-otros-archivos-incluye-estos-escenarios)
    - [14.4 Tres maneras de usar el texto de otro archivo](#144-tres-maneras-de-usar-el-texto-de-otro-archivo)
    - [14.5 El contexto de los hechos: `el contexto de los hechos incluye estos recursos:`](#145-el-contexto-de-los-hechos-el-contexto-de-los-hechos-incluye-estos-recursos)
    - [14.6 Ontologías publicadas (`examples/ontologies/`)](#146-ontologías-publicadas-examplesontologies)
  - [15. Extensiones del LE](#15-extensiones-del-le)
    - [15.1 Reglas `solo si` (condiciones necesarias)](#151-reglas-solo-si-condiciones-necesarias)
    - [15.5 Etiquetas de regla y procedencia](#155-etiquetas-de-regla-y-procedencia)
    - [15.6 Objetivos Prolog incrustados](#156-objetivos-prolog-incrustados)
  - [16. Humanizar el LE](#16-humanizar-el-le)
  - [17. Construcciones para decisiones regulatorias](#17-construcciones-para-decisiones-regulatorias)
    - [17.1 Apéndices de procedencia y plantillas juzgadas](#171-apéndices-de-procedencia-y-plantillas-juzgadas)
      - [17.1.1 Apéndices después de un hecho: `según`, `como consta en`, `porque`, `véase`](#1711-apéndices-después-de-un-hecho-según-como-consta-en-porque-véase)
      - [17.1.2 El documento por defecto de un escenario: `escenario <nombre> es, como consta en <documento>:`](#1712-el-documento-por-defecto-de-un-escenario-escenario-nombre-es-como-consta-en-documento)
      - [17.1.3 Procedencia obligatoria: `los hechos del escenario requieren procedencia.`](#1713-procedencia-obligatoria-los-hechos-del-escenario-requieren-procedencia)
      - [17.1.4 Dónde está un documento: `está publicado en` y `el texto de … está en`](#1714-dónde-está-un-documento-está-publicado-en-y-el-texto-de--está-en)
      - [17.1.5 Plantillas juzgadas: `<plantilla>; juzgado.`](#1715-plantillas-juzgadas-plantilla-juzgado)
      - [17.1.6 Los valores que las reglas comprueban en un hueco](#1716-los-valores-que-las-reglas-comprueban-en-un-hueco)
    - [17.2 Cascadas `de lo contrario`](#172-cascadas-de-lo-contrario)
    - [17.3 Tablas de decisión](#173-tablas-de-decisión)
    - [17.4 El esqueleto de decisión: aplicabilidad, cuestión, remedio](#174-el-esqueleto-de-decisión-aplicabilidad-cuestión-remedio)
    - [17.5 Demostración limitada a una fuente: `según` en una regla](#175-demostración-limitada-a-una-fuente-según-en-una-regla)
    - [17.6 Servicios y predicados semánticos sobre textos](#176-servicios-y-predicados-semánticos-sobre-textos)
    - [17.7 Consultas de inversión: qué cambio mínimo invierte el resultado](#177-consultas-de-inversión-qué-cambio-mínimo-invierte-el-resultado)
    - [17.8 Factores y precedentes: un patrón, no una sintaxis](#178-factores-y-precedentes-un-patrón-no-una-sintaxis)
    - [17.9 Hechos a partir de un documento](#179-hechos-a-partir-de-un-documento)
    - [17.10 Vistas: cómo muestra una pantalla un programa](#1710-vistas-cómo-muestra-una-pantalla-un-programa)
    - [17.11 Búsquedas de casos: todos los casos, y propiedades](#1711-búsquedas-de-casos-todos-los-casos-y-propiedades)
  - [18. Particularidades del español](#18-particularidades-del-español)
    - [18.1 Contracciones y concordancia](#181-contracciones-y-concordancia)
    - [18.2 Artículos y calificativos: `una otra persona`](#182-artículos-y-calificativos-una-otra-persona)
    - [18.3 Números](#183-números)
    - [18.4 Fechas](#184-fechas)
    - [18.5 Otras precauciones](#185-otras-precauciones)
  - [19. Construcciones de la redacción de pólizas y leyes](#19-construcciones-de-la-redacción-de-pólizas-y-leyes)
    - [19.1 Listas de valores: `cualquiera de los siguientes:`](#191-listas-de-valores-cualquiera-de-los-siguientes)
    - [19.2 Condiciones de una sección: `sección … se aplica cuando:`](#192-condiciones-de-una-sección-sección--se-aplica-cuando)
    - [19.3 Excepciones a una regla: `regla … no se aplica si …`](#193-excepciones-a-una-regla-regla--no-se-aplica-si-)
    - [19.4 Frases de importes: `hasta`, `menos`, `el que sea menor`](#194-frases-de-importes-hasta-menos-el-que-sea-menor)
    - [19.5 Cadenas causales: `; cadena de:`](#195-cadenas-causales--cadena-de)

## 1. Secciones del documento
Un programa se escribe por secciones. El encabezado de cada sección dice cómo lee el
sistema las frases que lo siguen, y termina con dos puntos `:`.

- **Recursos incluidos:** `la base de conocimiento <nombre> incluye estos recursos:` o
  `el contrato <nombre> incluye estos recursos:`. Trae al programa otros archivos LE,
  indicados por una ruta o por una dirección web (URL). Se escribe antes del
  encabezado principal de la base de conocimiento (§14).
- **Contexto de los hechos:** `el contexto de los hechos incluye estos recursos:`.
  Nombra los programas que el sistema usa solo para leer hechos de un texto (§14.5).
- **Escenarios incluidos:** `la base de conocimiento <nombre> incluye estos escenarios:`.
  Trae los escenarios y las consultas de otros archivos LE, con sus reglas (§14.3). Se
  escribe antes del encabezado principal de la base de conocimiento.
- **Base de conocimiento:** `la base de conocimiento <nombre> incluye:` o
  `el contrato <nombre> establece que:`.
- **Escenario:** `escenario <nombre> es:`. Enuncia los hechos de un caso, por lo
  general un caso que pone a prueba el programa.
  - Un escenario puede contener expectativas:
    `<NombreDeConsulta> espera respuestas [<lista de textos>] y desconocidos [<lista de textos>].`
    La palabra `respuestas` puede omitirse. Con `y cualesquiera desconocidos`, la
    prueba comprueba solo las respuestas (§12).
- **Consulta:** `consulta <nombre> es:`. Dice lo que el programa tiene que intentar
  demostrar. El cuerpo de una consulta es una **condición completa, igual que el
  cuerpo de una regla**, y no necesariamente una sola frase: puede unir condiciones con
  `y`, `o`, la negación (`no es el caso que …`) y `para todos los casos en que …`
  (§3.2).
- **Ontología:** `la ontología es:`. Dice qué clases de cosas son clases de otras
  cosas (§8).
- **Plantillas:** `los predicados son:` o `las plantillas son:`. Da las formas de
  frase del programa (§2).
- **Constantes:** `las constantes son:`. Da valores con nombre, uno por línea:
  `la tasa es 5.` (§2.3).
- **Funciones:** `las funciones son:`. Da plantillas de la forma `... es *un valor*`,
  cuyo valor puede escribirse sin el último hueco (§2.4).
- **Bases (destino LPS):** LPS (*Logic Production System*) es el sistema hermano para
  las reglas sobre el tiempo y el cambio.
  `la base de conocimiento <nombre> extiende <base>, <base>.` trae las plantillas, las
  leyes y las restricciones de las bases, sin su instancia (`le_lps_surface.md` §1.1).
- **Dinámica:** `los fluentes son:`, `los eventos son:` o `las acciones son:`. Estas
  secciones sirven para razonar sobre el tiempo. En el destino LPS, una frase solo
  necesita tiempos donde relaciona dos momentos (`le_lps_surface.md` §3.1). Las
  palabras de LPS en español (`cuando`, `entonces`, `inicialmente`, `iniciar`,
  `terminar`, `se convierte en`…) están en la categoría `lps` de
  `i18n/keywords.csv`.
- **Meta:** `el lenguaje objetivo es: prolog.` Es la primera frase del programa:
  declara el idioma del programa y hace falta para que el sistema produzca Prolog.

## 2. Plantillas
Una **plantilla** es una forma de frase: dice cómo se escribe una clase de frase. En
lógica, una plantilla declara un **predicado**, es decir, una relación con nombre, que
usa el programa Prolog que el sistema produce a partir del Español Lógico.

**Forma.** Una plantilla es una sucesión de palabras y de **huecos**. Un hueco es una
expresión entre asteriscos, como `*una persona*`, y representa una cosa.
- **Hueco, argumento, parámetro.** Este documento dice *hueco*. En lógica y en Prolog,
  lo mismo es un **argumento** del predicado; otros documentos dicen también
  *parámetro* o *lugar*. Las cuatro palabras significan aquí lo mismo.
- **El orden de los huecos.** Los huecos se numeran de izquierda a derecha: el primer
  hueco es el primer argumento del predicado, y así sucesivamente. El número de huecos
  es la aridad del predicado. `*una persona* es amiga de *una otra persona*` tiene dos
  huecos, y su predicado tiene dos argumentos.
- **El tipo de un hueco.** El **sustantivo principal** de la expresión entre
  asteriscos es el tipo del hueco (`persona`). La §6 explica cómo separa el sistema
  nombres y tipos.
- **Una plantilla sin huecos** es una frase fija, como `la luz está encendida`. En
  lógica, es una proposición.

**Una frase que corresponde a una plantilla.** Una frase corresponde a una plantilla
cuando tiene las mismas palabras y algo en cada hueco. En cada hueco, la frase tiene un
**valor** (una constante, como `alicia` o `12570`) o una **variable** (como
`una persona` o `la persona`). Cuando una frase tiene un valor en un hueco, se dice que
el valor **rellena** el hueco. Cuando una demostración encuentra el valor de una
variable, los lógicos dicen que la demostración **liga** o **instancia** la variable.
- **El alcance de una variable.** La misma variable escrita dos veces en una frase, o
  en una consulta, designa la misma cosa.
  - `cuál persona es el padre de cuál persona` solo corresponde a una persona que es
    padre de sí misma.
  - `cuál persona es el padre de cuál otra persona` habla de dos personas.

### 2.1 Añadidos a una plantilla (después de `;`)
Después de una plantilla pueden escribirse uno o más **añadidos**. Cada añadido empieza
por `;` y va antes del punto final de la plantilla:
```le
las plantillas son:
    *un daño* es accidental; juzgado.
    *un pago* corresponde a *un siniestro*; sinónimo *un pago* cubre *un siniestro*.
```
Un añadido cambia la forma en que el sistema lee o resuelve las frases de la
plantilla. La tabla da todos los añadidos, cada uno con su subsección.

| Añadido | Sinónimos | En resumen | Sección |
|---|---|---|---|
| `; opuesto: <plantilla>` | | Una segunda plantilla para la afirmación contraria. | [2.1.1](#211--opuesto-plantilla) |
| `; sinónimo <plantilla>` | | Una segunda redacción de la misma relación. | [2.1.2](#212--sinónimo-plantilla) |
| `; preposicional` | `; compuesto`, `; compuesta` | Una plantilla de dos huecos que puede prolongar la condición anterior. | [2.1.3](#213--preposicional) |
| `; asumible` | `; desconocido`, `; desconocida`, `; asumido`, `; asumida` | Una frase que el programa no demuestra puede suponerse. | [2.1.4](#214--asumible) |
| `; indefinido` | `; indefinida`, `; elemento de escenario` | Las frases vienen solo de los escenarios. | [2.1.5](#215--indefinido) |
| `; juzgado` | `; juzgada`, `; evaluativo`, `; evaluativa` | Una persona decide las frases; las reglas no las calculan. | [2.1.6](#216--juzgado) |
| `; memorable` | `; memorizable`, `; memorizado`, `; memorizada` | Las respuestas se guardan y se reutilizan durante una consulta. | [2.1.7](#217--memorable) |
| `; un valor` | `; valor único` | El último hueco tiene un solo valor para cada elección de los demás. | [2.1.8](#218--un-valor) |
| `; vía servicio <nombre>` | `; mediante el servicio <nombre>` | Un servicio da las respuestas cuando se ejecuta la consulta. | [2.1.9](#219--vía-servicio-nombre) |
| `; imagen "<dirección>"` | | Una imagen para la frase en la Bento Box. | [2.1.10](#2110--imagen-dirección) |
| `; <valor> por defecto` | | Solo en el destino LPS: el valor del último hueco cuando ningún hecho lo da. | [2.1.11](#2111--valor-por-defecto) |
| `; conocido como <nombre>` | | Solo en el destino LPS: el nombre del predicado. | [2.1.12](#2112--conocido-como-nombre) |

**Combinaciones.** Una plantilla puede tener varios añadidos, en cualquier orden, con
dos límites:
- `; asumible`, `; indefinido` y `; juzgado` se excluyen entre sí. Cuando una plantilla
  tiene más de uno de los tres, solo cuenta el último.
- Una plantilla con `; sinónimo` no puede tener otros añadidos (§2.1.2).

Las palabras de los añadidos son las del idioma del programa; `i18n/keywords.csv` da
todas las formas. Los añadidos que son adjetivos aceptan el masculino y el femenino
(`juzgado`, `juzgada`), para concordar con la frase de la plantilla. `opuesto` y
`sinónimo` pueden escribirse con dos puntos o sin ellos.

#### 2.1.1 `; opuesto: <plantilla>`
**Forma.** `<plantilla>; opuesto: <segunda plantilla>`. La segunda plantilla tiene los
mismos huecos que la primera, en el mismo orden.

**Significado.** La segunda plantilla es la redacción de la afirmación contraria. Una
regla puede concluir la forma opuesta, y una explicación puede mostrarla. En lógica, la
forma opuesta es un **predicado aparte**, no la negación del primero: el sistema no
demuestra una forma a partir de la otra.

**Como condición.** Usada como condición, la forma opuesta pregunta por ese predicado
aparte, y solo la demuestra una regla que la concluye, en la práctica una regla
`solo si` (§15.1). Para comprobar que la primera forma no es verdadera, se escribe
`no es el caso que` delante de ella.

**Comprobaciones.** El verificador da el aviso `opposite_as_condition` cuando una
condición usa una forma opuesta que nada concluye.

**Ejemplo.**
```le
*un solicitante* tiene otra fuente de ingresos; opuesto: *un solicitante* no tiene otra fuente de ingresos.
```
La condición `el solicitante no tiene otra fuente de ingresos` solo es verdadera
cuando una regla la concluye. La condición
`no es el caso que el solicitante tiene otra fuente de ingresos` es verdadera cuando
el programa no puede demostrar `el solicitante tiene otra fuente de ingresos`.

#### 2.1.2 `; sinónimo <plantilla>`
**Forma.** `<plantilla>; sinónimo <segunda plantilla>` (también `; sinónimo:`). Una
plantilla puede tener varios añadidos `; sinónimo`, uno tras otro.

**Significado.** La segunda plantilla es **otra manera de decir lo mismo**: las dos
declaran el **mismo predicado**. Un hecho, la cabeza de una regla, una condición y una
consulta pueden escribirse en cualquiera de las formas. Los huecos de las dos
plantillas se corresponden **por su orden** (el primero con el primero, y así
sucesivamente), de modo que las dos formas deben tener los huecos en el mismo orden.

**Presentación.** Por defecto, el sistema muestra la primera forma, la que se escribió
primero. Una explicación muestra cada paso en la forma de la regla o del hecho que lo
demuestra, y una consulta muestra sus respuestas en la forma que usa la consulta.

**Comprobaciones.** Una plantilla con sinónimo **no puede tener otros añadidos**
(`opuesto`, `preposicional`, `asumible`, `indefinido`); el sistema la señala con el
error `synonym_with_other_additions`.

**Ejemplo.**
```le
*un pago* corresponde a *un siniestro*; sinónimo *un pago* cubre *un siniestro*.
```
El hecho `p1 cubre s1` es el mismo hecho que `p1 corresponde a s1`, y la consulta
`cuál pago corresponde a cuál siniestro` responde `p1 corresponde a s1`.

#### 2.1.3 `; preposicional`
**Forma.** `<plantilla>; preposicional`. Los sinónimos son `; compuesto` y
`; compuesta`. La plantilla tiene exactamente dos huecos, y su primera palabra es un
hueco.

**Significado.** Una frase de la plantilla puede prolongar la condición anterior, sin
su primer hueco. La §2.2 da la descripción completa.

#### 2.1.4 `; asumible`
**Forma.** `<plantilla>; asumible`. Los sinónimos son `; desconocido`,
`; desconocida`, `; asumido` y `; asumida`.

**Significado.** Cuando el programa no puede demostrar una frase de esta plantilla, la
respuesta puede depender de la **suposición** de que la frase es verdadera. La
respuesta lista entonces la frase entre sus **desconocidos**: un desconocido es una
frase que tiene que ser verdadera para que la respuesta lo sea. En lógica, una frase
así es un **abducible**, y este razonamiento es la programación lógica abductiva.
- Cuando los hechos y las reglas demuestran la frase, la frase no es además un
  desconocido.
- Las restricciones de integridad ponen límites a las suposiciones (§3.3).

**Negación.** `no es el caso que` delante de una frase asumible solo es verdadero como
suposición, cuando ningún hecho dice si la frase es verdadera. La respuesta lista
entonces la frase como falsa entre sus desconocidos: es una respuesta con la condición
de que la frase sea falsa. Lo mismo ocurre cuando demuestran la frase reglas que
necesitan una suposición:
1. Si los hechos y las reglas demuestran la frase sin suposiciones, la negación es
   falsa.
2. Si ninguna regla demuestra la frase, ni siquiera con suposiciones, la negación es
   verdadera.
3. En los demás casos, la negación es verdadera con la condición de que fracase cada
   manera de demostrar la frase. Para cada manera, la respuesta supone que una de sus
   suposiciones es falsa.
4. La negación ve lo que su respuesta ya ha supuesto en las condiciones anteriores. No
   cuenta una manera de demostrar la frase que necesite lo contrario de esas
   suposiciones: por ejemplo, dos valores de una plantilla `; un valor` (§2.1.8), o una
   frase que la respuesta supone falsa. Una manera cuyas suposiciones ya hace la
   respuesta sí demuestra la frase, y la negación es falsa.

Por ejemplo, la partida residual de un arancel se aplica si no se aplica ninguna otra.
Si otra partida se aplica solo cuando el uso principal del bien es doméstico, la
partida residual se aplica con la condición de que el uso principal no sea doméstico.
Una consulta da así una respuesta por cada decisión posible (§17.1.5).

**Comprobaciones.** El verificador da el aviso `negated_unknown` cuando una frase
asumible va después de `no es el caso que`.

**Ejemplo.**
```le
las plantillas son:
    *una persona* paga impuestos en *un país*.
    *una persona* es residente en *un país*; asumible.

la base de conocimiento impuestos incluye:
    una persona paga impuestos en un país si la persona es residente en el país.
```
Ningún hecho de un escenario dice dónde reside bob. La respuesta
`bob paga impuestos en Francia` tiene entonces el desconocido
`bob es residente en Francia`.

#### 2.1.5 `; indefinido`
**Forma.** `<plantilla>; indefinido`. Los sinónimos son `; indefinida` y
`; elemento de escenario` (tres palabras).

**Significado.** Las frases de esta plantilla vienen solo de los **escenarios**:
describen un caso. La base de conocimiento no tiene hechos ni reglas para ellas. En
lógica, el predicado es una entrada (un predicado abierto) del programa. La
demostración es la habitual: una frase que ningún escenario afirma es falsa.

**Comprobaciones.** El verificador cambia de dos maneras sus comprobaciones sobre la
plantilla:
- **No** da el aviso `undefined_predicate`, aunque la base de conocimiento no tenga ni
  reglas ni hechos para la plantilla.
- Da el aviso `defined_scenario_element` cuando la base de conocimiento tiene un hecho
  de la plantilla, o una regla que la concluye.

**Ejemplo.** `*una persona* ha aprobado el examen; indefinido.`

#### 2.1.6 `; juzgado`
**Forma.** `<plantilla>; juzgado`. Los sinónimos son `; juzgada`, `; evaluativo` y
`; evaluativa`.

**Significado.** Una persona **decide** las frases de esta plantilla; las reglas no las
calculan. Una frase de una plantilla así es un **juicio**. Los juristas llaman a esta
clase de cuestión *de textura abierta*. En una plantilla de dos o más huecos, **el
último hueco contiene la decisión**, y los demás dicen sobre qué se decide. En lógica,
una plantilla juzgada es una plantilla asumible con una restricción de integridad: una
sola decisión por cada combinación de valores en los demás huecos.

**Comprobaciones.** Una regla que concluye una plantilla juzgada es un error
(`judged_with_rules`). Un juicio de un escenario sin `según` (o `de acuerdo con`) ni
`porque` da el aviso `judgment_without_provenance`.

La §17.1.5 da la descripción completa y un ejemplo.

#### 2.1.7 `; memorable`
**Forma.** `<plantilla>; memorable`. Los sinónimos son `; memorizable`,
`; memorizado` y `; memorizada`.

**Significado.** Durante una consulta, el sistema calcula una sola vez las respuestas
a cada pregunta distinta de la plantilla, y las reutiliza. En programación lógica, este
método se llama *tabling* o memorización. La §2.5 da la descripción completa.

#### 2.1.8 `; un valor`
**Forma.** `<plantilla>; un valor`. El sinónimo es `; valor único`.

**Significado.** **El último hueco de la plantilla tiene un solo valor** para cada
elección de valores en los demás huecos. En lógica, es una dependencia funcional. Dos
partes del sistema leen este añadido:
- **La búsqueda de casos** (§17.11) toma dos hechos de una plantilla así sobre las
  mismas cosas como un solo hecho, de modo que un caso nunca necesita una persona con
  dos ingresos, ni un informe con dos partes informantes.
- **Una plantilla asumible** (§2.1.4) con este añadido no se supone con un valor nuevo
  cuando los hechos y las reglas ya demuestran un valor para las mismas cosas, y una
  misma respuesta nunca supone dos valores para las mismas cosas. Por ejemplo,
  `el ingreso de *una persona* es *una cantidad*; un valor; asumible.` solo supone un
  ingreso para una persona cuyo ingreso el programa no puede demostrar.

En lo demás, las consultas dan las mismas respuestas con el añadido y sin él. Un
escenario que afirma dos valores sigue teniendo los dos.

**Ejemplo.** `el ingreso de *una persona* es *una cantidad*; un valor.` Una persona
tiene un solo ingreso.

El traductor de Rune, el lenguaje del Common Domain Model (un proyecto de FINOS), marca
con este añadido cada atributo que en Rune tiene un solo valor.

#### 2.1.9 `; vía servicio <nombre>`
**Forma.** `<plantilla>; vía servicio <nombre>` (también
`; mediante el servicio <nombre>`). `<nombre>` es el nombre de un servicio que el
programa declara.

**Significado.** Cuando se ejecuta una consulta, el servicio da las respuestas a las
frases de esta plantilla; las reglas no las calculan. La §17.6 describe los servicios.

#### 2.1.10 `; imagen "<dirección>"`
**Forma.** `; imagen "<dirección>"` después de una plantilla sin huecos, o después de
un hecho de escenario sin variables, antes de su punto final. `<dirección>` es una
dirección web completa entre comillas dobles, que empieza por `http://` o `https://`.

**Significado.** La **Bento Box** muestra la imagen en el lugar de la frase. La Bento
Box es la presentación de una explicación en el editor como cajas dentro de cajas (ver
la §12 de la
[introducción al LE](../tutorials/intro-to-le/intro-to-le.md#12-bento-box-an-explanation-as-boxes-in-boxes),
en inglés). La imagen no influye en las respuestas.
- **En un hecho de escenario:** la imagen es para ese hecho. Ejemplo:
  `el tambor uno es un tambor de la rejilla; imagen "https://…/tambor.png".`
- **En una plantilla sin huecos:** la imagen es para esa frase, en todos los lugares
  donde ningún hecho tiene imagen propia. Ejemplo:
  `la luz está encendida; imagen "https://…/bombilla.png".`

**Comprobaciones.** El verificador da un aviso por una imagen en un hecho con variables
(`image_nonground`), en una regla (`image_on_rule`) y en una plantilla con huecos
(`image_template_vars`), y por una dirección que no es una dirección web completa
(`image_bad_url`). En todos estos casos, el sistema ignora la imagen.

Ver `examples/moreExamples/domains/other/sequencer.le` (en inglés).

#### 2.1.11 `; <valor> por defecto`
**Forma.** `<plantilla>; <valor> por defecto`, después de la plantilla de un
**fluente**, en un programa para el **destino LPS**. Un fluente es un hecho que puede
cambiar con el tiempo.

**Significado.** `<valor>` es el valor del último hueco de la plantilla cuando ningún
hecho da un valor. Ejemplo: `el saldo de *una cuenta* es *una cantidad*; 0 por defecto`.
La documentación de LPS lo describe (`le_lps_surface.md` §2).

**Comprobaciones.** El sistema señala un valor por defecto en una plantilla que no es
un fluente del destino LPS (`default_not_lps`).

#### 2.1.12 `; conocido como <nombre>`
**Forma.** `<plantilla>; conocido como <nombre>`, en un programa para el **destino
LPS**.

**Significado.** `<nombre>` es el nombre del predicado en el programa que el sistema
produce para LPS. Sin este añadido, el sistema forma el nombre con las palabras de la
plantilla. La documentación de LPS lo describe (`le-for-lps.md` §2).

### 2.2 Plantillas preposicionales
Una plantilla preposicional relaciona dos cosas y **empieza por una de ellas**, de modo
que puede prolongar la condición anterior. En una cadena de plantillas así, el primer
argumento puede omitirse: el sistema lo toma de la condición anterior, usando la
variable cuyo tipo concuerda.
- **Declaración:**
  ```le
  *un pago* en virtud de *una póliza*; preposicional.
  ```
- **Restricciones:** la plantilla tiene exactamente dos argumentos `*variable*`, y su
  primera palabra es una `*variable*`. El sistema señala una plantilla que no cumple
  estas reglas como `prepositional_arity` o `prepositional_first_arg`.
- **Encadenamiento** (sin el primer argumento). La cadena necesita `le_extensions.pl`
  ([extensions.md](extensions.md) §15.7, en inglés): con él, una condición como
  `haremos un pago en virtud de esta póliza respecto de un siniestro` se convierte en
  `haremos un pago`, `y el pago en virtud de esta póliza` y
  `y el pago respecto de un siniestro`. Cada plantilla preposicional se convierte en una
  **condición más** de la regla, tanto si la cadena está en la cabeza como si está en
  las condiciones.
- **Uso independiente:** también puede escribirse el primer argumento
  (`el pago en virtud de esta póliza`), y la frase corresponde directamente a la
  plantilla. Este uso no necesita extensiones.

### 2.3 Constantes con nombre: `las constantes son:`
Esta sección da valores con nombre, uno por línea, en la forma `<nombre> es <valor>.`:
```le
las constantes son:
    el mínimo exento es 12570.
    la tasa es 0,2.
```
El nombre tiene entonces el sentido del valor en cada regla, escenario o consulta que lo
usa: `una persona es una de las pagadoras si la persona paga una cantidad y la cantidad > el mínimo exento.`
Una explicación muestra el valor como una razón.

Cada línea declara la plantilla `el valor de <nombre> es *un <tipo>*`. El tipo es
`number`, `text` o `thing`, según la forma del valor. La línea afirma además el único
hecho de esa plantilla: `el valor de <nombre> es <valor>`. Por ejemplo, la primera línea
de arriba declara la plantilla `el valor de el mínimo exento es *un número*` y afirma el
hecho `el valor de el mínimo exento es 12570`. Por eso el valor también puede ponerse en
una variable: `el valor de el mínimo exento es una cantidad A`. El nombre puede además
escribirse en una operación aritmética, como en
`el impuesto es (el ingreso - el mínimo exento) * 0,2` (la §2.4 dice cómo lee el sistema
los operandos).

Una variable de una regla pesa más que una constante del mismo nombre. En este
programa, `el conejo` de la regla es el conejo que introduce `un conejo`, no `jonás`:

```le
las constantes son:
    el conejo es jonás.

la base de conocimiento conejos incluye:
    un conejo es feliz si el conejo tiene crías.
```

El nombre solo tiene el sentido de la constante en una regla que no introduce una
variable con ese nombre, por ejemplo
`una criatura es feliz si el conejo tiene crías.`

El sistema deduce el tipo del valor de la forma en que está escrito: un número, un
texto o un nombre. Cuando el propio nombre contiene la palabra `es`, el valor es lo que
sigue al último `es`. El verificador señala una constante que nada usa
(`unused_constant`). `le_writer.pl`, la parte del software que vuelve a escribir un
programa LE, escribe la sección a partir del elemento `constant(F, Name, Value)`.

Una constante es un caso particular de **función** (§2.4): su valor se escribe, no se
calcula. Cuando las reglas calculan el valor, se usa la sección de funciones.

### 2.4 Funciones: `las funciones son:`
Una **función** es una plantilla corriente de la forma `... es *un valor*`. Su último
hueco, después de la palabra `es`, es el valor que da la función. Una función se
declara en una sección propia:
```le
las funciones son:
    el precio de una taza de *un número* ml es *una cantidad*.
```
Con la función declarada, la frase puede escribirse **sin su último hueco** en
cualquier lugar donde hace falta un valor. Por ejemplo, estas dos condiciones

```le
    y el precio de una taza de la capacidad ml es un precio
    y el precio > 10
```

pueden ser una sola:

```le
    y el precio de una taza de la capacidad ml > 10
```

Nada más cambia: la frase completa sigue funcionando. Una regla o un hecho corriente
define la función
(`el precio de una taza de un número ml es una cantidad si la cantidad es el número / 10.`).
Una función puede ser también una relación con **varias respuestas**, y entonces cada
frase que la usa tiene también varias respuestas. Cuando una frase usa dos veces la
misma función de la misma manera, el sistema hace la pregunta **una sola vez**, de modo
que la expresión repetida no multiplica las respuestas.

Una función sin huecos propios es un valor con nombre, por ejemplo
`nuestra póliza es *una póliza*`, que se usa como `nuestra póliza`. Sustituye al añadido
`; define global`, que el sistema ya no tiene. Un valor que se escribe es una constante
(§2.3); un valor que las reglas calculan es una función. El nombre de una función son
las palabras de su frase, no un nombre inventado aparte. Cuando un programa todavía tiene
`; define global`, el sistema lo señala en esa línea (`defines_global_removed`).

Detalles importantes:

- **Dónde puede escribirse.** En cualquier lugar donde hace falta un valor: una
  comparación, un `es`, un hueco de otra plantilla, o el valor de la cabeza de una
  regla. Un hecho cuyo valor es el valor de una función es una regla.
- **Aritmética.** La función puede ser un operando de una operación aritmética (un
  operando es un valor sobre el que actúan `+`, `-`, `*`, `/` o `mod`), como en la
  mayoría de los lenguajes de programación. Una constante (§2.3) puede escribirse de la
  misma manera. Con la constante `la tarifa es 3.`, la regla
  ```le
      el total de una persona es una cantidad
          si la persona es cliente
          y la cantidad es el precio de una taza de 200 ml + la tarifa.
  ```
  da `el total de Ana es 23`. Se aplican estas reglas:
  - El operando son todas las palabras y números hasta el operador siguiente, de modo
    que la función actúa primero: `el doble de el precio de la taza + la tarifa` es el
    doble del precio, más la tarifa.
  - Para dar a la función un valor calculado, el valor va entre paréntesis:
    `el doble de (la tarifa + 1) - 1`.
  - Una función puede ser el valor de un hueco de otra función:
    `el doble de el precio de una taza de 200 ml`.
  - Una variable de la regla pesa más que una constante o una función del mismo nombre,
    como en la §2.3.
  - El nombre de una variable en una operación aritmética tiene que ser un
    identificador (§7).
  - Solo son operandos las constantes y las funciones declaradas en
    `las funciones son:`. Una plantilla corriente de la forma `... es *un valor*` (por
    ejemplo, de un recurso incluido) no lo es: su valor se pone antes en una variable.
- **Nada puede seguir a la expresión donde la frase continúa con `es`.**
  `el precio de la taza > 10` es correcto, y `la etiqueta es nuestra moneda` también.
  Pero `el precio de la taza está en [10, 20]` no lo es: la frase de la función
  corresponde desde el principio y toma `en [10, 20]` como su valor. Para estas formas
  (`está en`, `es igual a`, `es un`, o una plantilla que empieza por el hueco que se
  rellena), el valor se pone en una variable en una condición aparte.
- **La condición va primero.** El sistema coloca la pregunta que pide a la función su
  valor antes de la condición que usa el valor, para que una comparación pueda
  funcionar.
- **El sistema comprueba la forma.** El verificador señala una línea de la sección que
  no tiene la forma `... es *un valor*` (`function_not_is_form`). Esa línea sigue siendo
  una plantilla corriente.
- **LPS.** La misma sección, con el mismo sentido, existe con
  `el lenguaje objetivo es: lps.` (`/lps2/examples/le/functions.le`). Un fluente, un
  evento o una acción conserva su propia sección de declaración, porque esa sección le
  da su papel en LPS; el valor de un fluente, por tanto, se sigue escribiendo completo.
- **El escritor** devuelve un programa a texto LE. Escribe de nuevo la sección a partir
  del elemento `function(F, Text)` y, cuando el programa usa un valor después de conocer
  sus entradas, escribe la función en la forma corta. Los traductores de otros sistemas
  producen también esta forma.

El ejemplo completo, en inglés, es `examples/moreExamples/language/templates/functions.le`.

### 2.5 Plantillas memorables: `; memorable`
Una consulta sobre un programa grande demuestra a menudo lo mismo muchas veces: varias
reglas, o varios casos de una regla, llegan a la misma condición con los mismos
valores. Después de la consulta, la explicación muestra la repetición agrupando las
partes repetidas. El añadido `; memorable` evita el trabajo repetido mismo, para las
plantillas que se elijan:
```le
las plantillas son:
    *un antepasado* es antepasado de *una persona*; memorable.
```
- **Qué guarda el sistema.** La primera vez que una consulta hace una pregunta de la
  plantilla, el sistema calcula **todas** las respuestas a esa pregunta, cada una con
  sus desconocidos y su explicación. Una pregunta posterior que es la misma, con otros
  nombres para sus variables, se responde con lo guardado: por ejemplo, otra vez
  `cuál antepasado es antepasado de Carla`. En cambio, `Ana es antepasado de Carla` es
  otra pregunta. El sistema reconoce una pregunta ya respondida por un código corto,
  calculado a partir de la forma de la pregunta.
- **Solo se reutilizan las preguntas completas.** El sistema guarda una pregunta cuando
  ha calculado todas sus respuestas. Cuando la comprobación contra los bucles infinitos
  (más abajo) detiene el trabajo sobre una pregunta por culpa de una pregunta *exterior*
  a ella, el sistema no la guarda: sus respuestas solo son correctas en el lugar donde
  el programa la hizo, y la vez siguiente el sistema la vuelve a calcular.
- **Recursión a través de un valor aún desconocido.** (Una recursión es una regla que
  se usa a sí misma.) Sin la marca, el sistema impide que una regla se use a sí misma
  sin fin: rechaza una condición que es igual a una condición que está demostrando en
  ese momento, en la forma que tenía cuando empezó su demostración. Un ejemplo es
  `la obligación empieza un día`, preguntada durante la demostración de
  `la obligación empieza un día`. Así, una regla como
  ```le
  la obligación empieza un día si
      la obligación empieza un día anterior
      y una persona paga el día
      y el día > el día anterior.
  ```
  encuentra los días que siguen al primer día de la obligación, pero no los días que
  siguen a esos días. Con la plantilla marcada `; memorable`, el sistema responde a la
  misma pregunta dentro de su propio trabajo con las respuestas que ha encontrado hasta
  entonces, y repite el trabajo, ronda tras ronda, hasta que una ronda no encuentra
  ninguna respuesta nueva. La pregunta tiene entonces todas sus respuestas: cada día que
  sigue a un día anterior. (Los lógicos llaman al resultado el menor punto fijo. Cuando
  la recursión pasa por `no es el caso que`, las rondas pueden no estabilizarse nunca;
  el sistema se detiene entonces tras 200 rondas y no guarda las respuestas.)
- **Las mismas respuestas, las mismas explicaciones.** La recursión anterior es el
  único caso en que la marca encuentra respuestas que la regla sin marca no encuentra.
  En todos los demás, la marca cambia cuándo hace el sistema el trabajo, no lo que
  concluye. Una pregunta respondida con lo guardado da las respuestas de la primera vez,
  en el mismo orden, y su explicación es la misma demostración, de modo que el editor
  agrupa las explicaciones repetidas como de costumbre. Cuando una pregunta así no tiene
  respuesta, el sistema toma de la primera vez la explicación del fracaso y las
  alternativas que probó hasta agotarlas. Hay una diferencia: la primera vez, el sistema
  calcula todas las respuestas antes de usar la primera, de modo que una consulta que se
  detiene pronto (con `once`, o con un límite de tiempo) hace todo ese trabajo al
  principio.
- **Cadenas largas.** Una cadena de preguntas guardadas, cada una respondida a partir de
  la anterior, no es una demostración descontrolada. Un ejemplo son las 360
  mensualidades de un préstamo, en las que cada saldo sale del saldo del mes anterior.
  El sistema demuestra cada eslabón de la cadena una vez. Una demostración sin control
  se detiene en un límite de 100 condiciones anidadas; el sistema vuelve a empezar esta
  cuenta dentro de cada pregunta guardada. El límite para estas cadenas es de 5000
  preguntas guardadas anidadas.
- **Explicaciones de cadenas largas.** Cuando una explicación tiene como máximo 150
  pasos, el sistema la guarda entera. Si no, guarda sus primeros niveles: tantos como la
  mantienen en ese tamaño. Sin este límite, una cadena de instancias que se leen unas a
  otras produce una explicación que crece exponencialmente con la longitud de la cadena.
  La explicación muestra las razones de cada eslabón allí donde el programa pregunta por
  él. En una explicación, una lista de más de 12 elementos muestra los 10 primeros y el
  número de elementos.
- **Por consulta, no por sesión.** El sistema olvida las respuestas guardadas cuando
  empieza una consulta, porque los hechos de una sesión cambian entre consultas: por
  ejemplo, se elige otro escenario, o una consulta de inversión prueba cambios. Una
  respuesta calculada con otros hechos puede ser incorrecta. Dentro de una consulta,
  algunas demostraciones ocurren dentro de otra: un intento de «por qué no», la
  comprobación de una sección, la comprobación de una restricción sobre una suposición,
  una inversión. Cada una guarda sus respuestas por separado, y también una demostración
  limitada a una fuente (`según`, §17.5).
- **Cuándo es útil.** La marca es útil para una plantilla que el programa pregunta
  muchas veces con los mismos argumentos y cuya demostración es lenta: un recuento que se
  usa a sí mismo, una clasificación que usan muchas reglas, una relación que el sistema
  construye paso a paso a partir de hechos. Una plantilla que el sistema solo encuentra
  en una tabla de hechos no gana nada, y el sistema tiene que calcular igualmente el
  código de cada pregunta. Para elegir las plantillas, conviene mirar las explicaciones
  repetidas que muestra el editor.
- **Avisos.** El verificador señala:
  - `memorable_under_negation`: una pregunta memorable hecha bajo `no es el caso que`,
    bajo `a menos que`, o en la guarda de `de lo contrario`. Una negación se detiene en
    la primera respuesta, pero una pregunta memorable calcula todas las respuestas antes
    de dar la primera, de modo que el trabajo se pierde, salvo que el programa haga
    también la misma pregunta fuera de una negación;
  - `memorable_calls_prolog`: una regla de la relación memorable ejecuta un objetivo
    `prolog` incrustado (§15.6). Un objetivo puede cambiar algo que el programa no ve, y
    las respuestas guardadas quedan entonces desfasadas sin que nada lo note.
- **Solo para el destino Prolog.** Lee la marca la parte que responde a las consultas en
  el destino Prolog. Los destinos s(CASP) y LPS la ignoran. El escritor conserva la
  marca cuando vuelve a escribir el programa.

Con los hechos `Ana es progenitora de Bea.` y `Bea es progenitora de Carla.`, las dos
reglas
```le
    un antepasado es antepasado de una persona
        si el antepasado es progenitora de la persona.

    un antepasado es antepasado de una persona
        si el antepasado es progenitora de una segunda persona
        y la segunda persona es antepasado de la persona.
```
responden a `cuál antepasado es antepasado de Carla` con `Bea es antepasado de Carla` y
`Ana es antepasado de Carla`. Ver también, en inglés,
`examples/moreExamples/language/memoization/` (`lattice_paths.le`,
`family_relatives.le`, `memorable_warnings.le`).

## 3. Reglas y hechos
- **Hecho:** una frase simple terminada en punto.
  - `Alicia es la madre de John.`
  - Un hecho nombra a sus individuos. Una expresión con `un`, `una` o `algún` en un
    hecho es una variable, y el hecho vale entonces para todos los valores (§6.3).
- **Regla:** una frase con cabeza y cuerpo. La cabeza es la conclusión; el cuerpo da
  las condiciones.
  - `Cabeza si Cuerpo.`
  - `una persona es feliz si la persona está sana.`
- **Hecho desconocido:** `es desconocido si <frase>.` dice que una frase concreta de una
  plantilla es desconocida (en inglés, `it is unknown whether <frase>.`). El sistema lee
  esta forma antes de buscar una regla, así que el `si` no la convierte en una regla.
  - `es desconocido si ana es residente.`
- **Hecho negado:** en un `escenario`, una afirmación de que una frase de una plantilla
  *no* se cumple: `no es el caso que` seguido de la frase.
  - `no es el caso que acme está fuera de la clase de suministradoras.`

  Mientras el escenario está cargado, el sistema no demuestra ni supone la frase, aunque
  la plantilla sea `; asumible`. Así dice un escenario que una apreciación tuvo el
  resultado contrario. En la base de conocimiento, una frase que empieza con las mismas
  palabras es una restricción de integridad (§3.3); en una regla, `no es el caso que`
  sigue siendo una condición (§4).

### 3.1 Secciones de reglas
Las reglas de una base de conocimiento pueden agruparse en **secciones** con nombre,
aunque no es obligatorio. Un marcador de sección es una línea de esta forma:
```le
sección <nombre> es:
```
Cada regla y cada hecho que siguen al marcador pertenecen a la sección `<nombre>`, hasta
el marcador siguiente. El sistema registra la sección de cada regla en
`le_source_section/2` (§13). El nombre de una sección es solo una etiqueta: no cambia
cómo funcionan las reglas cuando el sistema responde a una consulta.

Convenciones:
- Cuando una base de conocimiento no tiene marcadores, todas sus reglas están en la
  sección por defecto, **`main`**. Las reglas anteriores al primer marcador también
  están en `main`.
- Los nombres **`aplicabilidad`**, **`cuestión`** y **`remedio`** (también `reparación`)
  están reservados para el esqueleto de decisión (§17.4). No cambian cómo responde el
  sistema a una consulta, pero cuando una consulta falla, el sistema informa del fallo
  con estos nombres.

Hay una forma corta para una sección frecuente, la de los anexos:
```le
los anexos al contrato son:
```
Esta línea equivale exactamente a `sección annexes es:`. El sinónimo
`los anexos a la base de conocimiento son:` significa lo mismo.

Ejemplo:
```le
la base de conocimiento ejemplo incluye:

un cliente es preferente si el cliente es socio.    % sección 'main'

los anexos al contrato son:

un cliente es socio si el cliente es antiguo.       % sección 'annexes'
```

### 3.2 Cuerpos de consultas
El sistema lee el cuerpo de una sección `consulta <nombre> es:` **exactamente como lee
el cuerpo de una regla**. El cuerpo es una condición completa, no necesariamente una
sola frase, y puede unir condiciones con los operadores de la §4:

- **Conjunción y disyunción** con `y` / `o`. Las condiciones comparten sus variables,
  de modo que el mismo nombre designa al mismo individuo:
  ```le
  consulta ambas es:
      una persona es feliz
      y la persona está sana.
  ```
- **Negación** con `no es el caso que …`. Como en el cuerpo de una regla, la frase negada
  va en una línea aparte, sangrada:
  ```le
  consulta segura es:
      una persona es feliz
      y no es el caso que
          la persona es estudiante.
  ```
- **Universales** con `para todos los casos en que … es el caso que …`, con la misma
  forma sangrada que en las reglas (§4):
  ```le
  consulta todas_sanas es:
      para todos los casos en que
          una criatura es un dragón
          es el caso que
          la criatura está sano.
  ```

Normalmente, una consulta es una sola frase, por ejemplo `cuál dragón es feliz.`, y
funciona como siempre. Para una consulta de varias condiciones, el sistema escribe cada
respuesta con las palabras de la consulta y los valores que encontró para las
variables: `"ana es feliz y ana está sana"`.

> Las reglas de disposición del cuerpo de una regla valen también aquí. Una frase negada,
> y cada parte de un `para todos los casos`, van en una línea aparte, sangrada. Si se
> escribe todo `… y no es el caso que la persona es estudiante` en una sola línea, el
> sistema **no** separa la negación (los cuerpos de las reglas tienen el mismo límite),
> así que la frase negada va en la línea siguiente.

### 3.3 Restricciones de integridad: `no puede ser cierto que …`
Una **restricción de integridad** dice que ciertas condiciones nunca deben cumplirse a
la vez; también se llama *negación* (*denial*). Una restricción se escribe en la base de
conocimiento. Se parece al cuerpo de una regla, pero de ella no se concluye nada. La
misma frase vale en todos los destinos:
```le
no puede ser cierto que
    una persona es residente en un país
    y la persona es residente en un segundo país
    y el país es diferente de el segundo país.
```
Una restricción también puede empezar con `no es el caso que`, con el mismo significado.
En un escenario, esas palabras enuncian un hecho negado (§3) y llevan una sola frase; con
varias condiciones, el sistema da el error `negated_conditions_in_scenario`.

- **Destino Prolog**: una restricción comprueba lo que una respuesta **supone**, es
  decir, las plantillas con el añadido `; asumible` (§2.1.4). Cuando el sistema
  encuentra una respuesta gracias a una suposición, solo la conserva si el caso respeta
  todas las restricciones. Para esta comprobación, el sistema toma las suposiciones como
  verdaderas y no supone nada más: todo lo que no está afirmado ni supuesto es falso, de
  modo que una restricción puede usar `no es el caso que`.
  - Cuando la negación de algo asumible viola una restricción, el sistema **repara la
    respuesta con más suposiciones**. Con la restricción
    ```le
    no puede ser cierto que
        una persona está casada con una segunda persona
        y no es el caso que
            la segunda persona está casada con la persona.
    ```
    y la plantilla asumible `*una persona* está casada con *una persona*`, la consulta
    `dan está casada con erin` da una respuesta con dos desconocidos:
    `dan está casada con erin` y `erin está casada con dan`.
  - En todos los demás casos, el sistema **rechaza la respuesta**. Con la primera
    restricción, el sistema no puede suponer que alicia, que reside en España, reside
    también en Francia, de modo que no da a alicia como una persona que paga impuestos
    en Francia.
  - Cuando los **hechos** de un caso violan una restricción sin ninguna suposición, y
    ninguna suposición puede reparar el caso, el caso es **incoherente, y de él no se
    sigue nada**: ninguna consulta tiene respuesta. La explicación de la respuesta vacía
    es la restricción, con la demostración de sus condiciones ("el caso viola una
    restricción …").
  - Las restricciones no cambian nada más: las reglas `si` corrientes, las consultas y
    las respuestas definitivas de los casos coherentes. Un programa sin restricciones
    funciona exactamente igual que antes de que existieran.
- **Destino s(CASP)**: el sistema escribe cada restricción como una restricción global,
  `false :- Condiciones.`. Cada modelo debe respetarla, y también cada conjunto de
  frases supuestas (`#abducible`). Una precaución: s(CASP) 1.1.4 da resultados
  incorrectos con una restricción que todavía tiene variables abiertas y usa
  `es diferente de` junto con frases supuestas. Con una restricción cuyos valores están
  todos fijados, el sistema funciona correctamente.
- **Destino LPS**: la misma frase es una restricción LPS sobre acciones y estados
  (`d_pre/1`, `le_lps_surface.md` §3.7). En LPS, las acciones y los eventos son los
  abducibles. El motor reactivo y el planificador nunca eligen una acción que viole una
  restricción.

Ver `examples/moreExamples/language/unknowns/assumption_constraints.le` (en inglés).
Algunos traductores llevan programas de s(CASP) y de Prolog al LE
(`le_writer:prolog_to_ir/3`); leen una negación `:- Cuerpo.` o `false :- Cuerpo.` como
una restricción de este tipo.

## 4. Operadores lógicos
- **Y:** `y` (o una línea nueva con la misma sangría).
- **O:** `o`; alternativas agrupadas `una de las siguientes`, `alguna de las
  siguientes`, `todas las siguientes` (necesitan `le_extensions.pl`,
  [extensions.md](extensions.md) §15.4, en inglés).
- **Qué operador se aplica primero:** el sistema lee de arriba abajo las líneas con la
  misma sangría. El conector de cada línea la une a todas las líneas que tiene encima.
  Por ejemplo,
  ```le
  una persona es elegible
      si la persona es residente
      o la persona tiene la ciudadanía
      y la persona es adulta.
  ```
  significa (residente o con la ciudadanía) y adulta: la línea `y` se aplica a las dos
  alternativas que tiene encima. Como un lector puede entender residente o (con la
  ciudadanía y adulta), el verificador da un aviso cada vez que una línea `y` sigue a
  una línea `o` con la misma sangría. Para que no aparezca, la sangría muestra el
  sentido que se quiere:
  - para residente o (con la ciudadanía y adulta), la línea `y` se sangra bajo la
    línea `o` de la que forma parte;
  - para (residente o con la ciudadanía) y adulta, la línea `o` se sangra bajo la línea
    de la que es alternativa, y la línea `y` no se mueve.

  Una línea `o` que sigue a una línea `y` no da aviso: `a` / `y b` / `o c` significa
  (a y b) o c, como espera la mayoría de los lectores.
- **De lo contrario:** una línea que empieza por `de lo contrario` (o `si no`) abre una
  alternativa nueva, que solo se aplica cuando fracasan todas las anteriores (§17.2).
- **Según:** `<condición> según <fuente>` (o `de acuerdo con <fuente>`) demuestra la
  condición solo con las pruebas de esa fuente (§17.5).
- **Negación:** `no es el caso que` o `no se cumple que`.
  - `no es el caso que la persona es estudiante`
  - `no se cumple que la persona es estudiante`
- **Negación condicional:** `a menos que` o `salvo que`.
  - `Cabeza si Cuerpo a menos que Condición.` (Lo mismo que
    `Cabeza si Cuerpo y no es el caso que Condición.`) Por ejemplo,
    ```le
    una persona es feliz
        si la persona está sana
        a menos que la persona es estudiante.
    ```
- **Cuantificación universal:**
  ```le
  para todos los casos en que
      <condición 1>
      <condición 2>
  es el caso que
      <consecuencia>
  ```
  `se cumple que` es sinónimo de `es el caso que`. El ejemplo `examples/es/dragon_feliz.le`
  usa esta forma: un dragón es feliz si todos sus hijos están sanos.

## 5. Agregados
Un agregado calcula un valor a partir del conjunto completo de las respuestas.
- **Operadores:** `suma`, `recuento` (o `cuenta`), `promedio` (o `media`), `mínimo`
  (o `mín`), `máximo` (o `máx`), `lista`.
- **Sintaxis:** `<Variable> es la <Op> de cada <Var> tal que <Objetivo>` (también
  `es el`, para los operadores masculinos, y `tales que`).
- **Ejemplo:**
  ```le
  el total de una persona es una cantidad N
      si la persona paga una cantidad
      y N es la suma de cada I tal que
          la persona paga I.
  ```
  Con los hechos `ana paga 20000.`, `ana paga 30,5.` y `bob paga 100.`, la consulta
  `el total de cuál persona es cuál cantidad` responde `el total de ana es 20030,5` y
  `el total de bob es 100`.
- **Listas:** `una lista L es la lista de cada I tal que ana paga I` da las propias
  respuestas, como lista. Los valores quedan en el orden en que el sistema los
  encuentra, que es el de los hechos y las reglas que los dan. Cuando el sistema
  encuentra un valor dos veces, el valor está dos veces en la lista. La lista de nada es
  la lista vacía, `[]`. Con los hechos de arriba, la respuesta es
  `[20000, 30,5] es la lista de cada I tal que ana paga I`: los elementos van separados
  por coma y espacio, y la coma sin espacio es la coma decimal (§18.3). Ver, en inglés,
  `examples/moreExamples/language/aggregates/lists.le`.
- **Nada que agregar:** cuando ninguna respuesta cumple el objetivo, la suma y el
  recuento valen 0, y la lista es `[]`. El mínimo, el máximo y el promedio de nada no
  existen, de modo que la condición fracasa y la regla no da respuesta. (Antes del 29 de
  septiembre de 2026 estos valores eran 0, así que "el primer pago después del plazo"
  era el instante 0 cuando no había tal pago.)
- **Alcance:** las condiciones de `tal que` son las líneas sangradas debajo de él. Una
  línea al nivel del propio agregado (`y N > 12`) es una condición que va después del
  agregado. Lo mismo vale cuando el agregado es la primera condición, en la línea del
  encabezado, y en una sección de consulta, cuyo cuerpo puede empezar por un agregado:
  ```le
  consulta suma es:
      un número N es la suma de cada I tal que
          una persona paga I
      y N > 12.
  ```
- **Primero, nombrar la cosa.** Sin la condición `la persona paga una cantidad`, ninguna
  condición anterior al agregado del ejemplo dice qué persona, de modo que el agregado
  suma los pagos de todas las personas juntas, y la regla da una sola respuesta, para
  ninguna persona en particular. El verificador da un aviso por esa forma
  (`unbound_aggregate_variable`).
- **Respuestas y explicaciones** muestran un agregado como una frase, con el valor que
  encontró el sistema y las condiciones:
  `20130,5 es la suma de cada I tal que una persona paga I y 20130,5 es superior a 12`.
  Cuando un sustantivo nombra lo que el agregado cuenta o suma, la frase usa
  `la <sustantivo>` (o `el <sustantivo>`) en esas condiciones.

## 6. Variables y constantes
- **Variables:**
  - Explícitas: `*mi variable*`
  - Implícitas: `una persona`, `alguna persona`, `cada persona`, `cuál persona`
    (o `qué persona`), y también `la persona`, pero **solo como referencia a una
    variable ya introducida** (§6.0).
  - Especiales: `quién`, `qué`, `cuándo`, `dónde`.

### 6.0 Expresiones definidas: referencia anterior o constante global
Una expresión **indefinida** (`una persona`, `una cantidad`, `algún conejo`)
*introduce* una variable. Una expresión **definida** (`la persona`, `el conejo blanco`)
nunca introduce una variable: solo es una variable cuando la *misma frase* ha
introducido antes una variable con ese nombre. Si no, la expresión definida es el nombre
de una **constante global**: el único individuo al que se refiere la expresión, escrito
con su artículo (`el conejo blanco`), y el mismo individuo en todas las reglas,
escenarios y consultas del programa.

```le
un conejo tiene prisa
    si el conejo llega tarde a una cita.          % "el conejo" = la variable de la cabeza

una persona cae por la madriguera
    si la persona sigue a el conejo blanco         % "el conejo blanco" = una constante,
    y el conejo blanco llega tarde a la merienda.  % y también "la merienda"
```
La segunda regla habla de **un** conejo. Un hecho de escenario
`el conejo blanco llega tarde a la merienda` habla del mismo individuo, porque una
expresión definida en un escenario siempre fue una constante. Ver, en inglés,
`examples/moreExamples/language/templates/white_rabbit.le`.

Consecuencias importantes de esta regla:
- Importa el orden en la frase, no solo la presencia del nombre: la expresión que
  introduce la variable tiene que ir primero. El sistema lee la cabeza de una regla
  antes que sus condiciones, y las condiciones de izquierda a derecha, que es el orden
  habitual del LE.
- Una referencia mal escrita (`la persnoa`) ya no se convierte en una variable que
  corresponde a todo sin aviso: se convierte en una constante que ninguna otra parte del
  programa usa, de modo que la regla nunca se aplica.
- Para usar como variable una expresión definida que nada introduce, se le da nombre
  explícitamente: `*el conejo blanco*` (§6.1).
- En español, una expresión que empieza por un calificativo sin artículo (`otra
  persona`) tampoco introduce una variable: es el nombre de una constante. La §18.2
  explica este caso y sus alternativas (`una otra persona`, `alguna otra persona`,
  `una segunda persona`).

### 6.1 Nombres y tipos de las variables
Una expresión variable puede tener un **nombre** y un **tipo**, de modo que varias
variables compartan un tipo y se distingan entre sí:
- **Tipo** = el **sustantivo principal** de la expresión. La expresión completa es el
  **nombre** de la variable: el nombre decide si dos expresiones hablan de la misma
  cosa, y es lo que el sistema muestra en pantalla.
- **Calificativo inicial:** un ordinal (`primero`/`primera`/`primer`, `segundo`, …,
  `décimo`), o una de las palabras `otro`, `otra`, `nuevo`, `nueva`, `anterior`,
  `próximo`, `próxima`, `siguiente`, `actual`, `último`, `última`, `mismo`, `misma`,
  `original`, `único`, `única`, `dado`, `dada`, delante del sustantivo. Un calificativo
  marca una variable del mismo tipo pero distinta de las demás, de modo que
  `una primera persona` y `una segunda persona` son **dos variables distintas, ambas de
  tipo `persona`**, y el sistema acepta un valor `persona` en cada uno de los dos huecos.
  - `*una primera persona* saluda a *una segunda persona*`: dos argumentos `persona`.
- **Identificador en mayúsculas:** un nombre corto al final, una letra mayúscula o una
  palabra corta en mayúsculas, es el nombre de la variable, y el sustantivo o los
  sustantivos anteriores son el tipo. `una persona X` y `una persona Y` son dos
  variables distintas de tipo `persona`, y lo mismo `un número N` y `una fecha D`.
- **Tipos de varias palabras** (sin calificativo inicial ni identificador al final) se
  conservan enteros: `un daño corporal` tiene el tipo `daño corporal`, y
  `un coste de reparación` el tipo `coste de reparación`.
- **Cinco palabras como máximo.** Después del artículo, una expresión variable tiene
  como máximo cinco palabras, sin contar un calificativo inicial. El sistema lee una
  expresión más larga como palabras, es decir, como una constante.
- Cuando la *misma* expresión aparece otra vez (`una primera persona` … `la primera
  persona`), se refiere al mismo individuo, como en la §2.

### 6.2 Comprobación de tipos
El sistema usa el **tipo** de una variable (§6.1) para rechazar valores que no son de
ese tipo. La comprobación es **tardía**: ocurre cuando el argumento tiene un valor. Es
también **tolerante**: solo rechaza un valor cuando hay un conflicto claro, y siempre
acepta un valor de tipo desconocido. El sistema busca los hechos `is_a` en la **base de
conocimiento** y también en los hechos de escenario de la **sesión** actual.

- **Valores con tipo.** Un valor tiene un tipo conocido cuando un hecho `is_a`, como el
  hecho de escenario `este pago es un pago`, le da ese tipo. El sistema solo acepta un
  valor así en un hueco de tipo `T` cuando el valor *es un* `T`: directamente, a través
  de la taxonomía `is_a`, o porque los sustantivos principales coinciden. Por ejemplo, el
  sistema **rechaza** un valor declarado `pago` en un hueco de `cantidad`. Un valor
  **sin** tipo conocido se acepta en cualquier hueco.
- **Valores que son tipos.** Un valor puede ser él mismo un *tipo*, como en el
  razonamiento taxonómico (`*sub* isa *super*`). Ese valor tiene que ser un subtipo del
  tipo del hueco, pero solo cuando el tipo del hueco forma parte de la ontología, es
  decir, cuando algo es un `T`, o `T` es algo. Un tipo de relleno como `super`, que nada
  es y que no está por encima ni por debajo de otro tipo, no impone nada, de modo que el
  sistema acepta en ese hueco un tipo real como `dragón`.
- **Tipos universales.** `any` y los tipos universales `thing`, `object`, `entity`,
  `asset` y `element` aceptan todos los valores.
- **Separar las reglas que concluyen la misma relación.** Cuando las cabezas de dos
  reglas concluyen una relación pero declaran **tipos de argumento distintos**, el tipo
  mantiene separadas las reglas. Por ejemplo, con estos dos puentes preposicionales:
  ```le
  un pago respecto de un siniestro si el pago corresponde a el siniestro.
  una cantidad respecto de un siniestro si la cantidad corresponde a el siniestro.
  ```
  el hecho `este pago corresponde a este siniestro`, junto con `este pago es un pago`,
  corresponde **solo** a la primera regla, porque la cabeza de la segunda pide una
  `cantidad` y rechaza `este pago`. El sistema comprueba así la cabeza de una regla
  **solo cuando las plantillas no coinciden** en el tipo de un hueco (aquí, el primer
  argumento es un `pago` en una plantilla y una `cantidad` en la otra). Cuando las
  plantillas coinciden, el tipo no puede distinguir una regla de otra, y el sistema no
  comprueba la cabeza: con una sola plantilla `filial`, una `empresa` puede funcionar
  correctamente como `filial`.

En una explicación, el sistema muestra una comprobación de tipo como la frase que
comprueba, por ejemplo `este pago es un pago`.

- **Constantes:**
  - Nombres propios: `Alicia`, `Roberto`, `el Reino Unido`
  - Textos: `"Hola"`, `'Mundo'`
  - Números: `42`, `3,14` (con coma decimal, §18.3)
  - Fechas: `2023-10-27`

### 6.3 Una variable en un hecho: "cada", no "algún"
Una expresión indefinida (`una persona`, `una cantidad`, `alguna persona`) introduce
una variable en cualquier frase. El sentido de la variable cambia con su posición:

- **En una condición de una regla**, una variable que no está en la conclusión significa
  "hay uno". `una persona es feliz si la persona tiene un gato` es verdadero cuando la
  persona tiene uno o más gatos.
- **En la conclusión de una regla, y en un hecho**, una variable significa "cada". El
  hecho `una persona quiere a los gatos.` dice que cada persona quiere a los gatos. El
  hecho `alguna persona quiere a los gatos.` significa lo mismo, aunque en español
  "alguna" no signifique "cada". La consulta `42 quiere a los gatos` tiene éxito con
  cualquiera de los dos hechos.

El LE no tiene ningún hecho que signifique "un individuo, cuyo nombre no se conoce,
quiere a los gatos". Con el destino Prolog, cada variable de un hecho o de una
conclusión se aplica a todos los valores. Para decir que existe un individuo así, se le
da un nombre:

```le
persona uno quiere a los gatos.
```

Para decir que la frase es verdadera para cada individuo, se escribe una regla con una
condición, de modo que el lector vea que la frase es general:

```le
una persona quiere a los gatos
    si la persona es residente.
```

El verificador da un aviso por un hecho con una variable (`single_variable_fact`), en la
base de conocimiento y en un escenario. Da también un aviso por una regla en la que
ninguna condición nombra una variable de su conclusión (`unnamed_conclusion_variable`):
`una persona quiere a los gatos si hace buen tiempo.` significa "cada persona". Ver
[Warnings](../guide/warnings.md) (en inglés). `cualquier persona` no es una variable:
el sistema lee las dos palabras como el nombre de un individuo.

No conviene usar `algún` ni `alguna` en un hecho ni en la conclusión de una regla. Otro
sistema que lea LE puede dar a esas palabras el sentido "hay uno" en esas posiciones, y
entonces el mismo programa da respuestas distintas en los dos sistemas. Un programa que
nombra a sus individuos da las mismas respuestas en los dos.

## 7. Aritmética y comparaciones
- **Operaciones:** `+`, `-`, `*`, `/`, `( )`, división entera `//` y resto `mod`
  (`S = B // 3 + B mod 3`). Esta aritmética es la del código de los contratos que
  guardan un número fijo de decimales. (Por ejemplo, los contratos de Ethereum guardan
  una cantidad como un número entero de una unidad pequeña: 1 ether son 10^18 wei.)
- **Funciones:** las funciones aritméticas `ceiling`, `floor`, `round`, `truncate`,
  `integer`, `abs`, `sign` y `sqrt` toman cada una un argumento entre paréntesis, y `min`
  y `max` toman dos (más abajo), como en
  `el resultado es el múltiplo * ceiling(la cantidad / el múltiplo)`. Prolog las calcula
  con `is/2` mientras se ejecuta la consulta. Sus nombres son los mismos en todos los
  idiomas.
- **Constantes y funciones como operandos:** el nombre de una constante (§2.3) y una
  función escrita sin su último hueco (§2.4) pueden ser operandos, como en
  `el total es el precio de una taza de 200 ml + la tarifa`.
- **Comparación:** `=`, `>`, `<`, `>=`, `<=`, `==`, `!=` (`==` es `es igual a`, `!=` es
  `es diferente de`). Puede haber una fórmula a **cada lado**: `N mod 3 = 2`,
  `2 = N mod 3`, `N mod 3 == 2` y `N mod 3 es igual a 2` calculan todos `N mod 3` y
  comparan los números. Cuando un lado todavía no tiene valor, `=` le da el valor del
  otro lado, como en `R = N mod 3`. El sistema compara tal como están escritos los
  valores que no son fórmulas (nombres, textos, fechas). La consulta
  ```le
  consulta resto es:
      un número N es 17 mod 5
      y un número S es 17 // 5 + 17 mod 5
      y un número R es ceiling(7,2).
  ```
  responde `2 es 17 mod 5 y 5 es 17//5+17 mod 5 y 8 es ceiling(7.2)`: dentro de los
  paréntesis de una función, la coma decimal se escribe también como coma.
- **Nombres de variables en las expresiones:** en una expresión aritmética, el sistema
  solo toma una palabra como variable cuando es un **identificador**: una letra
  mayúscula o una palabra corta en mayúsculas (§6.1), como en `ENT = ETI * ATR - TO`. Una
  palabra descriptiva en minúsculas o mezclada, como `cantidad` o `exposición`, forma
  parte de un *tipo* y no es un nombre de variable, de modo que en una expresión no es lo
  mismo que una variable de la cabeza de la regla. En las expresiones aritméticas se usan
  identificadores (por ejemplo `EXP`, `A`, `N`).
- **Plantillas del sistema** (`i18n/system_templates.csv`):
  - `*V1* es igual a *V2*`
  - `*V1* no es igual a *V2*` o `*V1* es diferente de *V2*`
  - `*V1* es superior o igual a *V2*` (para números)
  - `*V1* es inferior o igual a *V2*` (para números)
  - `*V1* es superior a *V2*` (para números)
  - `*V1* es inferior a *V2*` (para números)
  - `*V1* es posterior o igual a *V2*` (para fechas)
  - `*V1* es anterior o igual a *V2*` (para fechas)
  - `*V1* es posterior a *V2*` (para fechas)
  - `*V1* es anterior a *V2*` (para fechas)
  - `*V1* es *V2* días después de *V3*` (para fechas y números)
  - `*V1* es *V2* meses después de *V3*` (meses de calendario, para fechas). Cuando V3 y
    V2 se conocen, el sistema calcula V1. Conserva el día del mes si el mes posterior
    tiene ese día, y si no usa el último día del mes (el 31 de agosto más 6 meses es el
    28 de febrero). Cuando las dos fechas se conocen, el sistema calcula V2 como el
    número de meses COMPLETOS entre ellas (el 28 de febrero está 6 meses después del 28
    de agosto, pero el 27 de febrero solo 5). Un plazo se escribe
    `un límite es 6 meses después de la fecha y la otra fecha es anterior o igual a el límite`,
    no como "183 días": seis meses después del 28 de agosto son 184 días.
  - `*V1* es conocido` (o `es conocida`)
  - `*V1* es el caso` (V1 es una frase). Esta plantilla demuestra la frase que contiene
    una variable: `la frase es el caso`. `lib/deontic.le` la usa para comprobar el
    contenido de una obligación.
  - `*V1* está en *V2*` (V1 es uno de los elementos de la lista V2)
  - `*V1* empieza por *V2*` o `*V1* comienza con *V2*` (para textos)
  - `el mínimo de *V1* y *V2* es *V3*` (para números)
  - `el máximo de *V1* y *V2* es *V3*` (para números)

  Por ejemplo, con la plantilla `*una persona* nació el *una fecha*`, la regla
  ```le
  una persona puede votar el una fecha
      si la persona nació el una fecha de nacimiento
      y un límite es 216 meses después de la fecha de nacimiento
      y el límite es anterior o igual a la fecha.
  ```
  y el hecho `Ana nació el 2000-03-15.`, la consulta `Ana puede votar el 2018-03-15`
  tiene éxito.
- **`min` y `max`** toman dos argumentos entre paréntesis, separados por una coma:
  `el pago = min(el importe después de la franquicia, el límite)`. Son también funciones
  aritméticas, así que sus argumentos pueden ser fórmulas, funciones (§2.4) y constantes
  (§2.3), y una puede estar dentro de la otra:
  `P = min(max(R - la franquicia, 0), el límite)`. Una palabra `min` o `max` sin un
  paréntesis detrás es una palabra corriente. Las condiciones `el mínimo de A y B es C` y
  `el máximo de A y B es C` significan lo mismo y siguen siendo válidas, pero LE para LPS
  no puede traducirlas: en un programa para LPS se escribe `min` y `max`. Las frases de
  importes de la §19.4 (`hasta`, `menos`, `el que sea menor`) se escriben con estas
  funciones.

### 7.1 Fechas y comparaciones de fechas
El Logical English trata una fecha como un valor de su propia clase, igual que un número
o un nombre:
- **Representación:** el sistema reconoce una fecha cuando lee el documento.
  Internamente, la guarda como un término de la forma `date(Año, Mes, Día)`, por ejemplo
  `date(2021, 10, 9)`. Una fecha se escribe con el año delante, `2021-10-09`, en todos
  los idiomas (§18.4).
- **Sistema de tipos:** `date` es un tipo corriente. Cuando una plantilla declara una
  variable como `*una fecha*`, el sistema añade él mismo el tipo `date` a los tipos del
  programa, como hace con el tipo de cada hueco de una plantilla (`le_type/1`, §13).
- **Comparaciones:** unas plantillas incorporadas comparan dos fechas según su orden en
  el tiempo:
  - `*V1* es posterior a *V2*` (corresponde a `le_gt`)
  - `*V1* es anterior a *V2*` (corresponde a `le_lt`)
  - `*V1* es posterior o igual a *V2*` (corresponde a `le_ge`)
  - `*V1* es anterior o igual a *V2*` (corresponde a `le_le`)

  Cada una se convierte en uno de los operadores de comparación estándar de Prolog
  (`@>`, `@<`, `@>=`, `@=<`), que comparan los términos `date(A, M, D)` en el orden
  correcto del tiempo.

## 8. Taxonomía (ontología)
- **Jerarquía es-un:** `<Subtipo> es un <Supertipo>` o `<Subtipo> es una <Supertipo>`
  (también `es de`).
- **Ejemplo:** `un estudiante es una persona.`, en la sección `la ontología es:`. Con el
  hecho `luis es un estudiante.`, la consulta `luis es una persona` tiene éxito, y la
  respuesta se escribe `luis es una persona`.

## 9. Palabras ignorables
Cuando compara una frase con una plantilla, el sistema ignora algunas palabras de
relleno, para que la frase pueda escribirse de forma natural:
- `un`, `una`, `el`, `la`, `los`, `las`
- `son`, `era`, `eran`, `fue`, `fueron`
- `tiene`, `tienen`, `tenía`, `tenían`, `sido`

**Contracciones.** El sistema lee `del` como `de el` y `al` como `a el`. Una plantilla y
una frase pueden usar cualquiera de las dos formas, y una expectativa (§12) también. Las
respuestas, en cambio, muestran la forma separada; la §18.1 explica cuándo y cómo
evitarlo.

## 10. Comentarios
- **De línea:** `%`
- **De bloque:** `/* ... */`

**No está disponible en Español Lógico todavía:** el carácter `#` no empieza un
comentario. Una línea que empieza por `#` da el error `unknown_section`.

**Avisos legales.** Un comentario que empieza por una de las palabras `Copyright`, `©`,
`(c)`, `Derechos de autor`, `Licencia`, `Aviso legal` o `Descargo de responsabilidad` es
un **aviso** (categoría `notice` de `i18n/keywords.csv`). Un aviso continúa hasta la
siguiente línea de comentario vacía y no influye en el programa. Sirve para dar los
derechos de autor, la licencia o una exención de responsabilidad del programa:
```le
% Derechos de autor 2026 Ejemplo S. L. Todos los derechos reservados.
% Licencia Apache, versión 2.0.
%
% Un comentario corriente.
```
El documento legible de un programa (**Archivo ▸ Guardar como documento legible…**)
omite los comentarios corrientes, porque un comentario puede ser una nota privada del
autor, pero muestra siempre los avisos. Ver
[Readable documents](../guide/readable-documents.md) (en inglés).

## 11. Metaplantillas
Una plantilla puede recibir una frase completa como uno de sus argumentos.
- **Palabras clave:** `dice`, `que`
- **Ejemplo:** `*una ley* dice que *una frase*`. Con el hecho
  `la ley dice que ana debe pagar.`, la consulta
  `la ley dice que cuál persona debe pagar` responde `la ley dice que ana debe pagar`.
- **Es el caso que:** introduce la consecuencia de una cuantificación universal, o
  pone una afirmación dentro de ella.

## 12. Pruebas y expectativas
Un escenario puede decir qué respuestas debe dar una consulta. El ejecutor de pruebas
comprueba entonces esas respuestas.
- **Sintaxis:**
  `<NombreDeConsulta> espera respuestas ["Respuesta 1", "Respuesta 2"] y desconocidos ["Desconocido 1"].`
  (La parte `y desconocidos [...]` es opcional, y la palabra `respuestas` también.)
- **Las respuestas, con cualquier desconocido:**
  `<NombreDeConsulta> espera respuestas ["Respuesta 1"] y cualesquiera desconocidos.`
  Sin la parte `y desconocidos [...]`, una expectativa dice además que las respuestas no
  dependen de desconocidos. Con `y cualesquiera desconocidos`, la prueba solo comprueba
  las respuestas: una respuesta que depende de desconocidos pasa, sean cuales sean. Esta
  forma sirve cuando se espera un cambio en aquello de lo que depende una respuesta, pero
  no en la respuesta, por ejemplo en un programa cuyas condiciones aún no están todas
  traducidas en reglas.
- La expectativa nombra directamente la consulta. **No** se escribe `consulta` delante.
  (El sistema señala una palabra de sección al principio como una expectativa mal
  colocada.)
- **Las consultas de inversión** (§17.7) dicen qué conjuntos mínimos de cambios esperan:
  `<NombreDeConsulta> espera cambios [["añadir: <hecho>"], ["quitar: <hecho>", "añadir: <hecho>"]].`
- **Cuándo se ejecutan:** el ejecutor de pruebas (`runTests`, `runTestsFor/2`) ejecuta
  todas las expectativas. La verificación, que ocurre cada vez que el editor carga un
  programa, también las ejecuta, en un tiempo limitado (la opción Prolog
  `le_verify_tests_seconds`, 5 segundos por defecto). Cuando el tiempo se acaba, el
  sistema detiene la prueba en curso, e informa de las pruebas que no se ejecutaron y de
  la que detuvo, una vez, con el aviso `tests_not_run`. Así, un programa con muchos
  escenarios, o con una prueba lenta, se sigue abriendo deprisa. El ejecutor de pruebas
  las ejecuta todas completas.
- **Números con decimales.** Cuando un número esperado tiene decimales, una respuesta
  pasa si su número, redondeado a esa cantidad de decimales, da el número esperado:
  `["la cuota mensual mínima es 2398,20"]` pasa cuando la respuesta es
  2398,2021006110276. Quien escribe la prueba da una cantidad al céntimo, como hacen los
  casos de prueba de otros sistemas de reglas. (Oracle Intelligent Advisor compara una
  moneda tal como la muestra.) La aritmética del sistema conserva todas las cifras. El
  sistema compara primero el texto exacto, y un número entero (`2398`) se sigue
  comparando exactamente. En una expectativa, el número puede escribirse con coma
  decimal, como en las respuestas, o con punto.
- **Contracciones.** Una expectativa puede escribir `del` y `al` contraídos o separados:
  `["la papelera tributa al 5"]` acepta la respuesta `la papelera tributa a el 5`.
- **Ejemplo**, de `examples/es/ciudadania.le`:

<!-- from: examples/es/ciudadania.le lines 30-35 -->
```le
escenario alicia es:
    John nació en el Reino Unido en 2021-10-09.
	2021-10-09 es posterior al inicio de vigencia.
	Alicia es la madre de John.
	Alicia es ciudadana británica en 2021-10-09.
    uno espera respuestas ["John adquiere ciudadanía británica en 2021-10-09"].
```

  Las otras dos formas son
  `uno espera ["John adquiere ciudadanía británica en 2021-10-09"].` y
  `uno espera respuestas ["…"] y cualesquiera desconocidos.`

## 13. Predicados del sistema
El Logical English ofrece varios predicados incorporados: relaciones con nombre que
define el propio sistema. Un programa los usa mediante la palabra clave `prolog`
(§15.6). Con ellos, un programa puede también hacerse preguntas sobre sí mismo. Sus
nombres son los mismos en todos los idiomas.

- **`le_my_kb(KB)`**: da a `KB` el nombre de la base de conocimiento que se ejecuta.
- **`le_my_id(ID)`**: da a `ID` el identificador de la regla o del hecho que usa el
  sistema.
- **`le_type(Type)`**: verdadero cuando `Type` es un tipo que definen la ontología o las
  plantillas.
- **`is_a(Subtype, Supertype)`**: verdadero cuando `Subtype` está debajo de `Supertype`
  en la taxonomía.
- **`le_source_element(RuleID, Designator, Goal)`**: dice a qué condición de una regla
  numerada se refiere cada designador (como `1.1.a`).
- **`le_source_section(SectionName, RuleID)`**: da la sección de cada regla (§3.1). Una
  regla sin marcador de sección encima está en `main`.
- **`le_source_info(Ref, Start, End, ID)`**: da la posición en el archivo fuente (el
  primer y el último carácter) y el identificador de la regla o del hecho.
- **`le_issue(Severity, Type, Description, Fix, Start, End)`**: un problema, error o
  aviso, que el sistema encontró al leer o comprobar el programa.
- **`le_dict(dict(FunctorArgs, NamedTypes, WordsAndVars))`**: una plantilla en la forma
  interna del sistema.
- **`le_kb(Name)`**: el nombre que el texto fuente da a la base de conocimiento.
- **`scenario(Name, Facts)`**: los hechos de un escenario con nombre.
- **`query_info(Name, Goal, Items)`**: los datos que el sistema tiene sobre una consulta
  con nombre.
- **`le_expected(QueryName, ScenarioName, ExpectedAnswers)`**: las respuestas que una
  consulta debe dar en un escenario.
- **`ontology(Content)`**: la sección de ontología tal como se escribió.

## 14. Recursos incluidos
Un programa en Logical English puede incluir otros programas LE con un encabezado
`incluye estos recursos:`.
- **Sintaxis:**
  ```le
  la base de conocimiento tasa incluye estos recursos:
      sub/reglas_tasa, sub/otras_reglas.
  ```
- **Recursos:** un recurso es una ruta relativa al programa (por ejemplo
  `familia_real`) o una dirección web
  (`https://le2.logicalcontracts.com/source/royal_family`). No hace falta escribir `.le`
  al final.
- **Comportamiento:** el sistema añade las reglas, los hechos, las plantillas y la
  ontología del recurso a la base de conocimiento que lo incluye, y los usa al responder
  a una consulta. Ignora los escenarios y las consultas de un recurso incluido; para
  obtenerlos se usa `incluye estos escenarios:` (§14.3).
- **El mismo idioma.** Un recurso tiene que estar escrito en el idioma del programa que
  lo incluye. **Un programa en Español Lógico no puede, por tanto, incluir los recursos
  escritos en inglés**: las bibliotecas de `lib/` (§14.2), la ontología publicada
  (§14.6) y la biblioteca de precedentes (§17.8). El sistema lee la primera línea
  inglesa del recurso como una sección desconocida y señala el error `unknown_section`.
- **Transitividad:** un recurso incluido puede incluir otros, hasta una longitud máxima
  de la cadena (la opción Prolog `le_include_max_depth`, 5 por defecto). El sistema
  detecta un recurso incluido dos veces, o un círculo de inclusiones, y lo salta. La ruta
  de cada recurso se resuelve **respecto del archivo que lo incluye**, es decir, de la
  carpeta de ese archivo, o de su carpeta en la web.
- **Restricción de las rutas locales:** un recurso puede ser un archivo del mismo
  ordenador. Solo puede incluirse cuando está debajo de la carpeta del archivo que lo
  incluye, o cuando es un archivo que todos los usuarios pueden leer en el servidor, como
  permite `restricted_paths`. Esta restricción no se aplica a un recurso en una dirección
  `http(s)` de otro ordenador.
- **Posiciones en el texto fuente:** cada recurso `.le` incluido tiene su propio
  intervalo de posiciones de carácter. El sistema traslada las posiciones de los
  caracteres del recurso a ese intervalo (un múltiplo de
  `le_grammar:resource_offset_unit/1`, un intervalo por recurso,
  `le_kbs:resource_base/2`), de modo que nunca confunde los registros de un recurso
  (dónde empieza y acaba una regla, el identificador de una regla, una condición, un
  problema, una nota sobre el origen de un hecho) con los del documento que lo incluye.
  Cada respuesta de la dirección `/leapi` del servidor marca un intervalo de un recurso
  con `resource`, `resourceExample`, `resourceLine`, `resourceStart` y `resourceEnd`
  (`le_kbs:annotate_resource_ranges/2`). Para un paso de una explicación, un nodo del
  grafo y **Mostrar definición**, el editor abre entonces el recurso en esa línea, en una
  pestaña nueva, en lugar de seleccionar texto del documento en pantalla. El editor
  muestra los problemas de un recurso en la sección `incluye estos recursos:`. Un
  mensaje impreso da el archivo y la línea, `(casos_tasa.le, line 4)`.

### 14.1 Recursos Prolog (`.pl`)
Un recurso cuyo nombre acaba en `.pl` (un archivo o una dirección web) es un **recurso
Prolog**. Da a una base de conocimiento LE un archivo de hechos y predicados Prolog, por
ejemplo una tabla de consulta grande. El programa LE usa ese archivo a través de una
*capa fina*: unas pocas plantillas, y reglas cuyas condiciones son objetivos `prolog`
(§15.6). El programa principal incluye la capa, y la capa incluye el archivo `.pl`:
```le
% capa.le
el lenguaje objetivo es: prolog.

la base de conocimiento capa incluye estos recursos:
    codigos_postales.pl.

las plantillas son:
    *un código postal* está en *una región*.

la base de conocimiento capa incluye:
    un código postal está en una región si
        prolog codigo_region(el código postal, la región).
```
Con el hecho Prolog `codigo_region(c28001, madrid).` en `codigos_postales.pl`, la
consulta `c28001 está en cuál región` responde `c28001 está en madrid`. Los nombres de
los predicados Prolog no se traducen.
- **El sistema solo guarda las cláusulas del archivo; nunca lo ejecuta** (nunca usa
  `consult`). Las guarda en un módulo aparte, con un nombre calculado a partir del
  contenido del archivo, y una sesión de razonamiento importa ese módulo. Durante la
  carga, el sistema solo obedece tres directivas: `dynamic/1`, `discontiguous/1` y
  `use_module(library(...))`. Quita una directiva `:- module(...)`, con un aviso, y carga
  las cláusulas que la siguen; salta todas las demás directivas, con un aviso. Así, un
  archivo `.pl` de otro lugar no puede ejecutar código solo porque un programa lo
  incluye.
- **Seguridad durante la consulta:** `library(sandbox)` comprueba cada objetivo de una
  condición `prolog` antes de ejecutarlo. La comprobación deja ejecutarse los predicados
  del propio LE, que solo leen datos y no cambian nada. Una instalación que confía en sus
  programas puede desactivar la comprobación poniendo la opción Prolog
  `le_sandbox_prolog` a `false`.
- **Una sola carga:** el sistema vuelve a cargar un archivo `.pl` cuando la hora de su
  último cambio es posterior. Obtiene un archivo `.pl` de una dirección web una vez por
  ejecución del servidor, de modo que, al editar el programa LE, el sistema no vuelve a
  cargar un archivo grande de hechos.
- Ver, en inglés, `examples/moreExamples/language/includes/prolog_resources/` (códigos
  postales: programa principal → capa fina → hechos `.pl`).

### 14.2 Bibliotecas incluidas (`lib/`)
Una biblioteca es un recurso LE corriente guardado en `lib/`. El sistema copia una
biblioteca en la carpeta del programa que la incluye (`le_migration:copy_library/2`
hace la copia para los traductores), de modo que un programa y sus bibliotecas están en
una misma carpeta.

**No está disponible en Español Lógico todavía:** las bibliotecas están escritas en
inglés, y solo un programa en inglés puede incluirlas (§14). Un programa en Español
Lógico que incluya `temporal` recibe el error `unknown_section` en la primera línea de
la biblioteca. Esta lista dice qué ofrece cada una; sus plantillas están en la §14.2 de
[language.md](language.md).
- **`lib/temporal.le`** (+ `temporal.pl`): fechas, periodos y *lock times*: la edad en
  una fecha, los años, meses y días completos entre dos fechas, una fecha unos años o
  unos meses de calendario después de otra, la pertenencia a un periodo, el primer y el
  último día de un mes, el año, el mes y el día de la semana de una fecha, los años
  bisiestos, los *lock times* de Bitcoin, las duraciones en la forma ISO 8601
  (`"P12M"`, `"P20D"`, `"PT72H"`), las fechas de un ritmo, y los momentos (una fecha con
  hora, `"2026-03-01T14:30"`).
- **`lib/text.le`** (+ `text.pl`): textos: unir los elementos de una lista, el texto de
  un valor, la longitud, si un texto contiene a otro o acaba con él, y las partes de un
  texto separadas por un separador.
- **`lib/maths.le`** (+ `maths.pl`): la potencia de un número, que las expresiones del
  LE no tienen.
- **`lib/feel.le`** (+ `feel.pl`): las funciones incorporadas de FEEL, el lenguaje de
  expresiones de DMN, que las demás bibliotecas no tienen; la usa el traductor de DMN.
- **`lib/lists.le`** (+ `lists.pl`): construir una lista elemento a elemento, en
  cualquiera de los dos sentidos.
- **`lib/deontic.le`**: obligaciones, permisos, prohibiciones y derechos: quién está
  obligado, qué se incumple en un caso, y la reparación de un incumplimiento. El
  traductor de LegalRuleML (`migration/legalruleml/`) escribe sus programas con esta
  biblioteca.
- **`lib/lomo.le`** (+ `lomo.pl`): las palabras de LOMO, la ontología de metadatos de
  obligaciones jurídicas de las instituciones europeas, y lo que significa una
  descripción LOMO. La usa el traductor de LOMO (`migration/lomo/`); ver
  [LOMO and Logical English](../integrations/lomo.md) (en inglés).

Para las fechas, un programa en Español Lógico dispone de las plantillas del sistema de
la §7 (`es posterior a`, `es … días después de`, `es … meses después de`).

### 14.3 Escenarios de otros archivos (`incluye estos escenarios:`)
Un programa puede obtener sus escenarios y sus consultas de otro archivo con un
encabezado `incluye estos escenarios:`.
- **Sintaxis:**
  ```le
  la base de conocimiento tasa incluye estos escenarios:
      sub/casos_tasa.
  ```
- **Nombres de archivo:** se escriben como para `incluye estos recursos:` (§14). Las
  rutas, el límite de longitud de la cadena, la restricción de las rutas locales y la
  extensión `.le` son los mismos.
- **Comportamiento:** el sistema lee entero cada archivo. Conserva sus escenarios y sus
  consultas, con sus líneas `espera`, y además todo lo que conserva
  `incluye estos recursos:`: las reglas, los hechos, las plantillas y la ontología.
- **Un archivo de escenarios puede incluir las reglas que pone a prueba.** Se escribe
  `incluye estos recursos:` en el archivo de escenarios; así, ese archivo también puede
  abrirse y ejecutarse solo. Cuando el programa incluye las mismas reglas, el sistema
  las lee una sola vez.
- **Los escenarios de un recurso no se incluyen.** Cuando el archivo de escenarios
  incluye un recurso, el sistema ignora los escenarios y las consultas de ese recurso.
  Cuando el archivo de escenarios tiene su propia línea `incluye estos escenarios:`, el
  sistema conserva también esos escenarios.
- **Orden:** primero van los escenarios del programa y después los incluidos. Una
  ejecución que no elige escenario usa el primero.
- **Los nombres tienen que ser distintos.** Cuando dos escenarios, o dos consultas,
  tienen el mismo nombre, el sistema muestra un error (`included_case_clash`) en la
  línea `incluye estos escenarios:`, con los dos lugares, por ejemplo
  `at line 11 and at fee_cases.le, line 8`.
- **Pruebas:** las pruebas de los escenarios incluidos se ejecutan con las del programa.
  El conjunto de pruebas (`runTests`) ejecuta un archivo de escenarios solo a través del
  programa que lo incluye, y no solo, porque el archivo puede no tener reglas propias.
  Esto vale cuando el programa está en la misma carpeta que el archivo de escenarios, o
  en una carpeta superior.
- **El editor:** la lista de escenarios muestra los escenarios incluidos.
  **Mostrar definición** sobre un nombre de archivo abre el archivo. El editor muestra
  los problemas de un archivo de escenarios en la línea `incluye estos escenarios:`.
- Ver, en inglés, `examples/moreExamples/language/includes/scenarios/` (`fee.le` incluye
  las reglas de `fee_rules.le` y los escenarios de `fee_cases.le`), y
  `testing/test_include_scenarios.pl`.

### 14.4 Tres maneras de usar el texto de otro archivo
Un documento puede usar el texto de otro archivo de tres maneras, que la tabla compara.

| | `incluye estos recursos:` | `extiende` | Archivo `.lps` acompañante |
|---|---|---|---|
| Dónde se usa | LE simple y LE para LPS. | LE para LPS. El LE simple lee la línea, pero solo la usan las comprobaciones de LPS. | Solo LPS2. |
| Cómo la pide el documento | Una sección antes de la base de conocimiento. | `la base de conocimiento X extiende B.` | El documento no la pide: LPS2 usa `foo.lps` con `foo.le` porque los dos archivos tienen el mismo nombre. |
| Dónde está el software | LE2 `le_kbs.pl`, `fetch_resources/3`. | LE2 `le_kbs.pl`, `fetch_base/4`; las comprobaciones, en `le_lps.pl`. | LPS2 `src/edges/lps_le.pl`. |
| Qué recibe el documento | Las plantillas, las reglas, la ontología y los recursos del archivo. Para LPS, también las frases `inicialmente` y los ajustes. | Solo el acuerdo: las plantillas, las leyes, las restricciones y las reglas intemporales. | Cláusulas LPS y Prolog: `display/2`, `findall`, los ajustes del motor. |
| Qué no recibe | Los escenarios y las consultas. | Los escenarios, las consultas, las frases `inicialmente` y los ajustes. | — |
| Capacidades especiales | Un recurso `.pl` da cláusulas Prolog a los objetivos `prolog` (§14.1). Solo las usa el razonador de LE2, no la traducción a LPS. | `esta ley sustituye la ley L de B.`, y los avisos `lps_replaces` y `lps_extends_clash`. | — |

`incluye estos escenarios:` (§14.3) es una cuarta manera: recibe todo lo que recibe
`incluye estos recursos:`, y además los escenarios y las consultas. Para LPS, conserva
también las frases `inicialmente` del archivo, porque describen un caso.

### 14.5 El contexto de los hechos: `el contexto de los hechos incluye estos recursos:`
Un texto no suele usar las palabras de las reglas: el anuncio de una tienda dice "Tee
Shirt" y "Craft of Weaving: Knit", mientras que las reglas dicen "la clase de la prenda
es camiseta" y "la confección del tejido de la prenda es de punto". Un **contexto de los
hechos** es el conocimiento que relaciona los dos vocabularios. El sistema solo lo usa
cuando lee hechos de un texto.

**Forma.**
```le
el contexto de los hechos incluye estos recursos:
    contexto/palabras.
```
- Los nombres se escriben como para `incluye estos recursos:` (§14): una ruta relativa
  al programa, o una dirección web.
- Cada nombre es un programa corriente de Logical English, un **programa de contexto**,
  que puede abrirse, verificarse y probarse solo.
- Un programa recibe el contexto de los hechos que nombra, y también los que nombran los
  programas que incluye.

**Qué hace el sistema con él.**
- **El sistema no razona con un programa de contexto.** Una consulta, una prueba, una
  vista y una exportación del programa dan el mismo resultado que sin la sección.
- **Escríbalo en español…** (ver la guía del editor de escenarios), el asistente del
  editor y las herramientas para otros asistentes usan el contexto de los hechos así:
  1. Dan al lector (un modelo de lenguaje) las plantillas de escenario del programa y
     las **plantillas anotadas** del contexto.
  2. El lector escribe cada hecho que el texto afirma con una plantilla de escenario del
     programa, como sin contexto. Después escribe también lo que dice el texto con las
     plantillas anotadas, con palabras cercanas a las del texto. El lector no adivina
     hechos que el texto no afirma, ni elige entre dos valores que el texto da. La
     instrucción al lector lleva un ejemplo, tomado de los programas de contexto: un
     hecho anotado, y un hecho del programa que el contexto da a partir de él.
  3. El sistema ejecuta cada programa de contexto sobre esos hechos, en el orden de la
     sección. Cada programa recibe también los hechos que dieron los anteriores.
  4. El sistema devuelve solo hechos de las plantillas de escenario del programa, no
     los hechos anotados.

**Las tres clases de plantillas de un programa de contexto.**

| Clase | Qué es | Ejemplo |
|---|---|---|
| Plantilla anotada | Lo que un lector puede escribir a partir de un texto. Se marca `; indefinido` en el programa de contexto. | `*una cosa* se llama *un nombre*; indefinido.` |
| Conocimiento propio | Hechos y reglas del contexto. | `*un nombre* es una palabra para la clase *una clase*.` |
| Plantilla compartida | Una plantilla del programa principal, con las mismas palabras. Las reglas del contexto la concluyen. | `la clase de *una prenda* es *una clase*.` |

Los valores de un hecho anotado se comparan en minúsculas, así que las palabras de un
programa de contexto se escriben en minúsculas:
`"tee shirt" es una palabra para la clase camiseta.`

**De dónde viene cada hecho.** Cada hecho que da un programa de contexto lleva los
apéndices de la §17.1: `según` da el nombre de la base de conocimiento del programa de
contexto, `porque` el nombre de la regla, y `véase` (o `confer`) el pasaje del texto que
cita el hecho anotado del que procede.

**Presunciones.** Una regla siempre verdadera es un **puente** ("el PVC es policloruro de
vinilo"). Una regla verdadera mientras el texto no diga otra cosa es una **presunción**
("una camiseta es de tejido ligero"). Las dos clases usan la misma sintaxis. Las
presunciones se ponen en un programa de contexto propio, de modo que cada hecho dice qué
clase de regla lo dio, y la demostración limitada a una fuente de la §17.5 da dos
lecturas, sin presunciones y con ellas (`… es admisible según la lectura estricta.`).

**Cuando los hechos discrepan.** El paso de lectura aplica estas reglas, que no cambian
el razonador:
- **Un hecho que el texto afirma pesa más que un hecho que da una regla del contexto.**
  Para una plantilla de un solo valor (una plantilla de `las funciones son:`, §2.4), el
  sistema no devuelve un valor que da una regla del contexto cuando el texto afirma otro
  valor; muestra una nota.
- **Dos reglas del contexto que dan dos valores** de una plantilla de un solo valor dan
  **alternativas**. El sistema no elige: mantiene cada valor aparte, con los hechos que
  descansan en él, y muestra una pregunta a la persona que revisa los hechos.
- **Dos valores que afirma el texto** de una plantilla de un solo valor también dan
  alternativas, con el pasaje de cada valor. (El sistema solo encuentra estos valores en
  una plantilla que un programa de contexto también declara.)
- **Las alternativas dan varios escenarios**, cada uno con un valor de cada alternativa.
  Cuando todos dan la misma respuesta, esa es la respuesta; cuando dan respuestas
  distintas, cada respuesta descansa en su valor, y la explicación lo muestra. La
  operación `applyFactsBackground` da las alternativas (guía de la Web API). El diálogo
  de **Escríbalo en español…** muestra la pregunta, y solo pone en el escenario los
  hechos que tienen un solo valor.
- Para dar preferencia a una regla del contexto sobre otra, se escribe el orden en el
  programa de contexto: una cascada `de lo contrario` (§17.2), o una condición sobre los
  hechos anotados.

**El verificador** muestra estos avisos en la línea de la sección:

| Aviso | Significado |
|---|---|
| `background_missing` | El sistema no encuentra o no puede cargar un programa de contexto. |
| `background_decides` | Una regla del contexto concluye una plantilla que concluyen las reglas del programa, como una partida o un código. Un contexto no debe decidir la respuesta. |
| `background_unread_value` | Una regla del contexto concluye un valor que ninguna regla del programa lee. |
| `background_unused_noted` | Ninguna regla del contexto lee una plantilla anotada. |
| `background_shares_nothing` | El contexto no concluye ninguna plantilla del programa. |
| `background_without_source` | Una regla del contexto no tiene fuente (`con procedencia`). |

**Estado en Español Lógico.** El sistema lee la sección y la verifica, y un programa de
contexto en español se carga y se prueba como cualquier otro. **El paso de lectura, en
cambio, no está disponible en Español Lógico todavía:** con un programa en español,
falla, porque el sistema escribe los hechos anotados bajo un encabezado de escenario en
inglés que el lector de español no reconoce (error `unknown_section`). Los ejemplos que
funcionan están en inglés, en `examples/moreExamples/language/includes/facts_background/`.

### 14.6 Ontologías publicadas (`examples/ontologies/`)
Una **ontología** es una tabla publicada de palabras y de las relaciones entre ellas, la
más importante de las cuales es "es una clase de": un mocasín es una clase de zapato, y un
zapato una clase de calzado. Un programa puede usar una ontología para el sentido general
de una palabra y reservar sus propias palabras para los casos en que un texto da un
sentido más preciso.

**No está disponible en Español Lógico todavía.** LE2 tiene una ontología, **WordNet**
(Open English WordNet 2025, https://en-word.net, licencia Creative Commons Attribution
4.0), que es un diccionario del **inglés**. La capa que la ofrece a un programa,
`examples/ontologies/wordnet.le`, es un programa en inglés, y solo un programa en inglés
puede incluirla (§14). La §14.6 de [language.md](language.md) describe las plantillas de
`wordnet.le`, la caché (`tmp/ontologies/` o la carpeta de la variable de entorno
`LE_ONTOLOGY_DIR`), la instalación anticipada
(`swipl -g "use_module(le_ontology), ontology_install(wordnet)" -t halt`) y el módulo
`le_ontology.pl`, cuyos predicados solo leen las tablas y pueden llamarse desde una
condición `prolog` (§15.6) de un programa en cualquier idioma.

## 15. Extensiones del LE
Esta sección trata de funciones que no están entre las construcciones básicas
anteriores. Tres de ellas forman parte del LE básico y este documento las describe: las
reglas `solo si` (§15.1), las etiquetas de regla con su procedencia (§15.5) y los
objetivos `prolog` incrustados (§15.6). Las demás construcciones de esta sección son las
oraciones de relativo con `cuál` (§15.2), `a menos que` dentro de las condiciones de una
regla (§15.3), las alternativas agrupadas `una de las siguientes:` /
`alguna de las siguientes:` / `al menos una de las siguientes:` /
`todas las siguientes:` (§15.4), los cuerpos de regla numerados (§15.5) y el
encadenamiento preposicional (§15.7). Necesitan el módulo propietario
`le_extensions.pl`, instalado donde el Logical English se ofrece como servicio alojado;
sin él, no están disponibles. [LE Extensions](extensions.md) (en inglés) las describe,
con los mismos números de sección.

### 15.1 Reglas `solo si` (condiciones necesarias)
`Cabeza solo si Cuerpo.` (también `sólo si`) dice que el Cuerpo es una condición
**necesaria** de la Cabeza: es la regla leída en el sentido contrario. El sistema
convierte la frase en la regla *"opuesto-de-Cabeza si no es el caso que Cuerpo"*:
- Cuando la plantilla de la cabeza declara una forma `; opuesto:`, la regla derivada
  concluye esa forma, de modo que el programa puede decir directamente
  `no pagaremos X` cuando falla una condición del pago.
- Cuando no hay opuesto declarado, la conclusión es la simple negación de la Cabeza.
```le
las plantillas son:
    yo me casaré con *una mujer*; opuesto yo no me casaré con *una mujer*.
    yo amo a *una mujer*.

la base de conocimiento solo_si incluye:

yo me casaré con una mujer si
    la mujer es "Alicia".
yo me casaré con una mujer si
    la mujer es "Eva".

yo me casaré con una mujer solo si          % condición necesaria:
    yo amo a la mujer.                      % yo no me casaré con M si
                                            % no es el caso que yo amo a M

yo amo a "Alicia".
```
La consulta `yo me casaré con "Alicia"` responde `yo me casaré con Alicia`, y la consulta
`yo me casaré con "Eva"` no tiene respuesta. Una regla `si` corriente da una condición
suficiente; una regla `solo si` funciona como una restricción y produce conclusiones
negativas. Ver, en inglés, `examples/moreExamples/language/negation/only_if.le`.

### 15.5 Etiquetas de regla y procedencia
Una regla puede llevar una etiqueta: `regla <nombre>: Cabeza si ...`. La etiqueta se
convierte en el identificador de la regla, que muestran `le_source_element/3` y
`le_source_info/4` (§13). Una etiqueta puede también dar el origen de la regla. Esto es
LE básico y no necesita extensiones. La etiqueta nombra un documento y, si es posible, un
lugar en ese documento:
```le
regla mayoria con procedencia el código civil, confer "artículo 240":
una persona es mayor de edad
    si la persona tiene un número N años
    y prolog (N >= 18, N < 200).
```
Se escribe `con procedencia <documento>`. El documento es un nombre, o un texto entre
comillas como una dirección web (`con procedencia "https://example.org/ley.html#a2"`).
Después del documento puede escribirse `en <localizador>` (`en el artículo 4`), o
`, confer "<pasaje>"` (también `, véase "<pasaje>"`), una cita del documento (§17.1). El
sistema acepta también aquí los apéndices de un hecho (`según`, `como consta en`,
`porque`). La etiqueta termina con `:`, y debajo va una regla o un hecho: un hecho con
etiqueta es el hecho, con el nombre de la etiqueta y su procedencia. El sistema registra la procedencia como
`le_rule_provenance(ID, Prov)`, con la misma forma que para un hecho. La procedencia no
cambia nada en la demostración; la muestran las explicaciones y el editor (§17.1). El
encabezado de una tabla de decisión acepta el mismo añadido:
`la tabla ropa es, con primera coincidencia, con procedencia ...:`. El sistema lo
registra con el identificador de la tabla, `table_<nombre>`.

### 15.6 Objetivos Prolog incrustados
Una condición de la forma `prolog <objetivo>` ejecuta un objetivo escrito directamente en
Prolog. Dos o más objetivos van entre paréntesis: `prolog (g1, g2)`. En el objetivo, una
variable LE se escribe como una expresión `el <nombre>` / `la <nombre>`, como una marca
`*un nombre*` o como un identificador en MAYÚSCULAS, y la variable recibe el valor que el
objetivo encuentra para ella. Estos objetivos usan a menudo los predicados incorporados
de la §13. Así usa también un programa un recurso Prolog (§14.1):
```le
un código postal está en una región si
    prolog codigo_region(el código postal, la región).
```
La regla `mayoria` de la §15.5 usa un objetivo compuesto: con los hechos
`ana tiene 20 años.` y `bob tiene 12 años.`, la consulta
`cuál persona es mayor de edad` responde `ana es mayor de edad`.
- **Seguridad:** `library(sandbox)` comprueba cada objetivo `prolog` antes de ejecutarlo
  (§14.1). Cuando la comprobación rechaza un objetivo, la consulta se detiene con un
  error.
- **Explicaciones:** muestran el objetivo como un paso incorporado. Los demás destinos no
  ejecutan estos objetivos; s(CASP) los señala como no admitidos ([scasp.md](scasp.md),
  en inglés).
- **Respuestas guardadas:** el verificador señala una plantilla memorable (§2.5) cuyas
  reglas usan un objetivo `prolog` (`memorable_calls_prolog`), porque un objetivo que
  cambia algo en otro lugar puede dejar desfasadas las respuestas guardadas.

`examples/es/conjuntos.le` llama a Prolog desde una regla (`prolog member(la cosa, el conjunto)`).
Ver también, en inglés, `examples/moreExamples/language/prolog/prolog_call.le`,
`language/includes/prolog_resources/` y `language/rules/rule_id_test.le`.

## 16. Humanizar el LE
Los juristas y otros expertos leen programas LE más a menudo de lo que los escriben. Las
pautas siguientes usan las funciones anteriores para que un programa se parezca a un texto
corriente:

- **Usar `solo si` para las condiciones necesarias.** Una póliza dice "pagaremos solo si
  se ha pagado la prima": se escribe exactamente eso, y se declara además la forma
  `; opuesto:` natural, para que la conclusión negativa derivada tenga las palabras que
  usaría el autor del texto (`no pagaremos ...`).
- **Usar los añadidos preposicionales para encadenar en una sola frase.** Con
  `; preposicional` en las relaciones que se parecen a complementos preposicionales, una
  condición puede ser `haremos un pago en virtud de esta póliza respecto de un siniestro`,
  y no tres frases forzadas que repiten el sujeto.
- **Usar `cuál` para continuar una idea** (con `le_extensions.pl`): una oración de
  relativo evita una segunda variable inventada que hay que repetir.
- **Usar `a menos que` para las excepciones.** Cuando el texto fuente da una condición
  como excepción, `a menos que el siniestro es fraudulento` se lee mucho mejor que
  `y no es el caso que el siniestro es fraudulento`.
- **Usar los bloques `una de las siguientes:` / `alguna de las siguientes:`** para las
  listas de alternativas, en lugar de líneas `o` en muchos niveles, sobre todo cuando el
  texto fuente es él mismo una lista.
- **Copiar la estructura del documento fuente**: nombrar cada regla con `regla <etiqueta>:`
  según la cláusula que codifica, usar cuerpos numerados cuando la cláusula es una lista
  numerada, agrupar las reglas con `sección ... es:` o con el encabezado de los anexos, y
  citar la cláusula en un comentario `%`. Cuando un lector puede encontrar el origen de
  cada regla, el programa se lee mejor.
- **Declarar formas `; sinónimo`**, para que un hecho, una línea de escenario y una
  consulta puedan usar cada uno las palabras más naturales en su lugar. Una explicación
  muestra cada frase con las palabras con que se escribió.
- **Mantener las palabras de las plantillas cerca del texto fuente**, y dejar que las
  palabras ignorables (un/una/el/la/es/son...) pongan la gramática. Conviene usar varias
  plantillas cortas, cada una con sus partes bien visibles, y no una plantilla tan larga
  como una frase entera, que esconde la lógica.
- **Decir cómo sabe el programa cada afirmación**: `; asumible` para una cuestión de
  juicio experto, `; indefinido` para los datos de un caso. El lector ve enseguida qué
  afirmaciones son pruebas, cuáles son decisiones de una persona y cuáles calculan las
  reglas.
- **Dar a los individuos nombres con sentido**: constantes descriptivas, como
  `siniestro uno`, `lesión de muñeca`, `el Reino Unido`. Esos nombres aparecen tal cual
  en las respuestas y las explicaciones; la §18.1 explica por qué conviene que una
  preposición no vaya seguida de un nombre con `el`.

## 17. Construcciones para decisiones regulatorias
Esta sección trata de las construcciones de los programas que aplican normas escritas a
casos documentados. Un programa así tiene la forma de una decisión regulatoria: ¿es
aplicable la norma? ¿Cuál es la respuesta a la única cuestión discutida? ¿Qué se sigue?
Cada hecho tiene una fuente, y una persona decide la cuestión discutida.
Los ejemplos están en `examples/regulatory/`, casi todos en inglés.
`eu261_integration.le` usa todas estas construcciones juntas, con los hechos de la
sentencia Wallentin-Hermann del Tribunal de Justicia de la Unión Europea. Hay también dos
aplicaciones mayores: `examples/regulatory/customs/` clasifica mercancías en un arancel,
y `examples/regulatory/medicare/` contiene las 58 políticas de cobertura de material
médico duradero. Las dos son ejemplos, publicados "tal cual" y sin valor de
asesoramiento; el primer comentario de cada programa lo dice por extenso. En español,
`examples/regulatory/es_riesgos_extraordinarios/quien_paga.le` aplica el Real Decreto
300/2004 sobre el seguro de riesgos extraordinarios, con una cita en cada regla.

### 17.1 Apéndices de procedencia y plantillas juzgadas
La **procedencia** de un hecho dice de dónde viene: quién lo afirma, en qué documento y
por qué. Esta sección da las construcciones que registran la procedencia, y el añadido
`; juzgado` para las cuestiones que decide una persona:

| Subsección | Construcción |
|---|---|
| 17.1.1 | `<hecho>, según …, como consta en … en …, porque "…", véase "…"` |
| 17.1.2 | `escenario <nombre> es, como consta en <documento>:` |
| 17.1.3 | `los hechos del escenario requieren procedencia.` |
| 17.1.4 | `<documento> está publicado en "<dirección>"` y `el texto de <documento> está en "<dirección>"` |
| 17.1.5 | `<plantilla>; juzgado.` |
| 17.1.6 | Los valores que las reglas comprueban en un hueco, y el aviso `unread_value` |

#### 17.1.1 Apéndices después de un hecho: `según`, `como consta en`, `porque`, `véase`
**Forma.**
```
<hecho>, <apéndice>, <apéndice>, … .
```
Un **apéndice** es una de las cuatro formas de esta tabla. Cada apéndice va después de
una coma, en cualquier orden. Pueden llevar apéndices los hechos de un escenario y los
de la base de conocimiento.

| Apéndice | Significado |
|---|---|
| `según <fuente>` (o `de acuerdo con <fuente>`) | Quién afirma el hecho: una parte, un testigo, un tipo de documento, un servicio, un tribunal. `<fuente>` es una constante corriente. |
| `como consta en <documento> en <localizador>` (o `según consta en`) | Dónde está escrito el hecho. `en <localizador>` es opcional. |
| `porque "<texto>"` | La razón del hecho. |
| `véase "<pasaje>"` (o `confer "<pasaje>"`) | Una cita del pasaje del documento que afirma el hecho. El documento es el de `como consta en`, o el documento por defecto del escenario (17.1.2). |

- Los apéndices pueden empezar en la línea del hecho o en la siguiente; en el segundo
  caso, la línea del hecho termina con la coma.
- Una coma que *no* va seguida de una palabra de apéndice sigue formando parte del
  hecho, como de costumbre.
- Cuando un hecho no tiene `según`, su fuente es su documento.
- `según` es también una palabra corriente del español. En la plantilla de una tabla
  (§17.3) y en `es admisible según` (§17.5) no es un apéndice, porque no va después de
  una coma.

**Significado.** Los apéndices **no cambian la demostración**: un hecho con apéndices
tiene el mismo efecto en las respuestas que el mismo hecho sin ellos. El sistema guarda
los apéndices con el hecho, y una **explicación** muestra un hecho demostrado con sus
apéndices, tal como se escribieron. (Para programadores: la forma Prolog de este
registro es `le_provenance(Fact, Source, Document, Locator, Rationale)`, con `none` para
una parte que el hecho no da.)

**Ejemplo.**
```le
escenario decidido es:
    el siniestro uno es por la tubería reventada, como consta en el parte en la sección 2.
    la tubería reventada es accidental,
        según el perito, como consta en el informe LA-17 en la página 3,
        porque "no se veía corrosión en la inspección".
```
Una explicación que usa el segundo hecho muestra
`la tubería reventada es accidental, de acuerdo con el perito, como consta en el informe LA-17 en la página 3, porque "no se veía corrosión en la inspección"`.
Las explicaciones escriben siempre `de acuerdo con`, aunque el hecho diga `según`.

#### 17.1.2 El documento por defecto de un escenario: `escenario <nombre> es, como consta en <documento>:`
**Forma.**
```
escenario <nombre> es, como consta en <documento>:
```
**Significado.** `<documento>` es el **documento por defecto** del escenario, y se aplica
así a cada hecho del escenario:
- Un hecho sin apéndices tiene el documento por defecto.
- Un hecho cuyos apéndices no nombran ningún documento (`véase`, `según`, `porque`) tiene
  el documento por defecto.
- Un hecho con su propio `como consta en` tiene su propio documento.

**Ejemplo.** Lo habitual es que un escenario tome todos sus hechos de un solo documento.
El encabezado nombra ese documento una vez, y cada hecho solo remite a su propio pasaje:
```le
escenario res17 es, como consta en la resolución 17:
    el estilo 1025AD es una prenda superior,
        véase "es una prenda de la parte superior del cuerpo confeccionada con un 92 por ciento de poliéster".
    el estilo 1025AD está perchado.
    el estilo 1000AD tiene bolsillos bajo la cintura,
        según la aduana, véase "una parte de cada uno de estos bolsillos está por debajo de la cintura".
    el estilo 1025AD aparece en el catálogo, como consta en el catálogo del importador en la página 3.
```

#### 17.1.3 Procedencia obligatoria: `los hechos del escenario requieren procedencia.`
**Forma.** `los hechos del escenario requieren procedencia.` Esta afirmación vale para
todo el programa y se escribe después de la línea del lenguaje objetivo.

**Significado.** Cada hecho de escenario sin apéndice da el aviso
`fact_without_provenance`. Las respuestas no cambian.

#### 17.1.4 Dónde está un documento: `está publicado en` y `el texto de … está en`
**Forma.** Un documento que cita un hecho es una constante corriente
(`la resolución 17`, `la ley de prestaciones`) o un texto entre comillas, como una
dirección web. Dos plantillas incorporadas dan la ubicación de un documento:
```
<documento> está publicado en "<dirección>".
el texto de <documento> está en "<dirección>".
```
(También `está publicada en`.)

**Significado.**
- `está publicado en` da la página que abre un lector.
- `el texto de … está en` da el texto plano del documento. La dirección es un archivo de
  la carpeta del programa, o una dirección web. El sistema busca el archivo solo en la
  carpeta del programa, nunca fuera de ella. En una dirección web, toma el campo `text`
  de una respuesta en JSON (un formato habitual para los datos que los programas se
  envían entre sí); cuando la respuesta es una página web, toma el texto de la página.
  El sistema no puede usar un archivo PDF.
- Estos dos hechos no necesitan procedencia propia.

**Ejemplo.**
```le
la resolución 17 está publicada en "https://example.org/resolucion/17".
el texto de la resolución 17 está en "fuentes/res17.txt".
```

**Efectos.** Con estos dos hechos:
- **El verificador comprueba cada cita.** Busca el pasaje de un apéndice `véase` en el
  texto del documento, cuando ese texto es un archivo de la carpeta del programa o de una
  carpeta debajo de ella. Ignora las diferencias de espacios en blanco, de espacios de no
  separación, de mayúsculas y minúsculas, y de comillas y apóstrofos tipográficos o
  rectos (’ y '). Da el aviso `quote_not_found` cuando no encuentra el pasaje, y el aviso
  `text_not_read` cuando no puede leer el archivo, por ejemplo porque la dirección sale
  de la carpeta del programa (`../fuentes/ley.txt`); en ese caso no puede comprobar las
  citas de ese documento. Un localizador entre comillas, como
  `en "artículo 4, apartado a)"`, es un lugar, no una cita, y el verificador no lo busca.
- **Las explicaciones muestran la fuente.** Cada paso de una explicación que demuestra un
  hecho citado o una regla con etiqueta lleva su procedencia. El editor marca el paso
  con un distintivo **§**; un clic en él abre el visor de fuentes, que muestra el texto
  del documento con el pasaje citado resaltado. **Abrir original** abre la dirección
  publicada, en la cita. La vista ejecutiva lista los pasos citados de una respuesta,
  cada uno con su cita. (Para programadores: el paso tiene el campo
  `provenance: {source, document, locator, quote, rationale, url, text}`, además de
  `rule` para una regla y del campo `plain`, su frase sin los apéndices. La operación
  `documentText` del servidor da el texto de un documento. Cuando la dirección publicada
  no tiene ancla propia, el editor añade un fragmento `#:~:text=`, para que el navegador
  vaya a la cita.)
- **El editor abre la fuente desde el programa.** El menú contextual del editor tiene la
  entrada **Mostrar el texto original** en cada línea que cita un documento con
  dirección: un hecho con procedencia, la etiqueta `con procedencia` de una regla o de
  una tabla y las líneas que la siguen, un escenario "como consta en" un documento (su
  encabezado y sus hechos), y una afirmación `… está publicado en` o
  `el texto de … está en`. El editor abre el mismo visor de fuentes, en el pasaje que cita
  la línea. Cuando solo se conoce la dirección publicada, se abre esa página. Cuando una
  línea de un escenario con documento por defecto nombra su propio documento, el editor
  abre el documento de la línea. (Para programadores: la respuesta que carga el programa
  lista estas líneas en `citations`, y la operación `provenanceAt` da el documento de la
  línea en la que está el cursor.)

#### 17.1.5 Plantillas juzgadas: `<plantilla>; juzgado.`
**Forma.** `<plantilla>; juzgado.` Los sinónimos de `; juzgado` son `; juzgada`,
`; evaluativo` y `; evaluativa`.

**Definiciones.**
- Una frase de una plantilla juzgada es un **juicio**.
- En una plantilla de dos o más huecos, **el último hueco contiene la decisión**. Los
  valores de los demás huecos dicen sobre qué se decide: el **objeto** de la decisión.
  Dos juicios con el mismo objeto y decisiones distintas son dos decisiones distintas
  sobre el mismo objeto.
- En una plantilla de un solo hueco, la frase entera es el juicio, sin un hueco de
  decisión aparte.

**Significado.** Una persona decide los juicios; las reglas no los calculan.
1. Un juicio es verdadero cuando un hecho lo afirma. Normalmente, el hecho está en un
   escenario, con procedencia (17.1.1).
2. Un juicio que ningún hecho afirma puede ser una **suposición** de una respuesta, como
   en una plantilla asumible (§2.1.4). La respuesta lista entonces el juicio entre sus
   desconocidos, y una explicación lo muestra con las palabras *(se necesita un juicio)*,
   por ejemplo `la tubería reventada es accidental (se necesita un juicio)`.
3. La regla 2 tiene una excepción: cuando un hecho afirma una decisión para un objeto,
   otra decisión para el mismo objeto no puede ser una suposición.
4. Un juicio supuesto tiene siempre la decisión que nombra una condición de una regla.
5. Una respuesta supone como máximo una decisión por objeto. Una respuesta que necesita
   dos decisiones distintas sobre el mismo objeto no se da.
6. Una condición `no es el caso que` sobre un juicio que nadie ha hecho es verdadera con
   la condición de que el juicio sea falso (§2.1.4, *Negación*).
7. Una tabla con `primera coincidencia` que lee un juicio que nadie ha hecho da una
   respuesta por fila. Cada respuesta supone una decisión que nombra la fila. Una fila
   con `cualquiera` supone una decisión que las filas anteriores no nombran. La respuesta
   dice las decisiones que excluye, por ejemplo "el uso principal de la caja no es
   ornamental".

**Comprobaciones.**
- Una regla que concluye una plantilla juzgada es un **error** (`judged_with_rules`):
  una persona decide la cuestión, así que una regla no debe calcularla.
- Un juicio de un escenario sin `según` ni `porque` da el aviso
  `judgment_without_provenance`: una decisión registrada tiene que decir quién la tomó, o
  por qué.

**Ejemplo.** Un funcionario de aduanas decide el uso principal de una mercancía, una
cuestión que los juristas llaman *de textura abierta*.
```le
las plantillas son:
    *un bien* tributa al *un tipo*.
    *un bien* es importado; indefinido.
    el uso principal de *un bien* es *un uso*; juzgado.

la base de conocimiento arancel incluye:

un bien tributa al 5
    si el bien es importado
    y el uso principal de el bien es uso doméstico.

un bien tributa al 10
    si el bien es importado
    y el uso principal de el bien es uso industrial.
```
El objeto de la decisión es un bien. La decisión es un uso, como el uso doméstico.
1. **Una persona registró la decisión.** Un escenario tiene el hecho
   `el uso principal de la papelera es uso doméstico, según la aduana, porque "se vende para el hogar".`
   La respuesta a `cuál bien tributa al cuál tipo` es `la papelera tributa a el 5` (la
   §18.1 explica el `a el`; la explicación escribe `la papelera tributa al 5`). El tipo 10 no es una respuesta, por la regla 3: la decisión
   sobre la papelera está en el escenario.
2. **Nadie ha registrado todavía una decisión.** Hay dos respuestas:
   `la papelera tributa a el 5` y `la papelera tributa a el 10`. Cada una lista como
   desconocido el juicio del que depende:
   `el uso principal de la papelera es uso doméstico` para la primera, y
   `el uso principal de la papelera es uso industrial` para la segunda. La explicación de
   la primera muestra
   `el uso principal de la papelera es uso doméstico (se necesita un juicio)`.

**La decisión va en el último hueco.** Como solo el último hueco es la decisión, la
plantilla `*un bien* es *una clase*; juzgado.` no suele ser correcta: con ella, el juicio
`la papelera es un recipiente` hace imposible el juicio
`la papelera es un artículo de plástico`, porque la clase está en el último hueco. Un
bien puede ser de varias clases, y una persona decide cada clase por separado. La
decisión necesita un hueco propio, después del bien y de la clase:
```le
    la clasificación de *un bien* como *una clase* es *una decisión*; juzgado.
```
Esta plantilla tiene tres huecos: el bien, la clase y la decisión, por ejemplo
`aceptada` o `rechazada`. El objeto de cada decisión es una combinación de un bien y una
clase. Una regla nombra entonces la decisión que necesita, por ejemplo
`la clasificación de el bien como recipiente es aceptada`.

**`; juzgado` y `; asumible`.** En lógica, una plantilla juzgada es una plantilla
asumible (§2.1.4) con una restricción de integridad (§3.3): una decisión por objeto.
Para el ejemplo de arriba, esta restricción tiene el mismo efecto en las respuestas:
```le
no puede ser cierto que
    el uso principal de un bien es un uso
    y el uso principal de el bien es un segundo uso
    y el uso es diferente de el segundo uso.
```
Para una plantilla juzgada de un solo hueco, no hay ninguna diferencia en las
respuestas. Así, `; juzgado` no permite a un programa demostrar más: muestra al lector
que una persona decide la cuestión y que las reglas no la calculan. Añade además las dos
comprobaciones de arriba y las palabras *se necesita un juicio* en una explicación, y las
vistas (§17.10) muestran los juicios aparte de los demás hechos. Sin `; juzgado`, hay que
escribir la restricción para cada plantilla, y estas comprobaciones no se hacen.

#### 17.1.6 Los valores que las reglas comprueban en un hueco
**Definición.** Para cada hueco de una plantilla de escenario, los **valores esperados**
son los valores que las reglas del programa comprueban en ese hueco. El sistema los
encuentra en las condiciones de las reglas que usan la plantilla:
- una constante que una condición escribe en el hueco (las celdas de una columna de una
  tabla de decisión son constantes de este tipo);
- los hechos de una segunda relación que una condición une al hueco mediante una
  variable compartida;
- los elementos de una lista con la que una condición compara el hueco (`está en [...]`);
- los valores que las reglas comprueban en un hueco de la conclusión de una regla, cuando
  la regla pasa el valor del hueco a esa conclusión.

**Efectos.**
- Los formularios de hechos del editor, en el **Editor de escenarios** y en las
  **Variaciones de escenario**, proponen los valores esperados para el hueco. La
  instrucción que obtiene hechos de un documento también los lista.
- El verificador da el aviso **`unread_value`** cuando un hecho de escenario tiene, en un
  hueco, un valor que ninguna regla, hecho o fila de tabla usa, y un valor esperado de
  ese hueco se le parece. No señala un valor que no se parece a ningún valor esperado,
  como una descripción libre o un nombre.

**Ejemplo.** Las reglas comprueban la confección de un estilo con los valores `punto` y
`calada`. El hecho de escenario `la confección de el estilo A es puntos.` da el aviso
`unread_value`, con la propuesta "¿Quiso decir punto?".

Ver, en inglés, `examples/regulatory/judged_damage.le` y los programas de aduanas y de
Medicare (`examples/regulatory/customs/`, `examples/regulatory/medicare/`), en los que
cada regla, tabla y hecho cita su pasaje.

### 17.2 Cascadas `de lo contrario`
Una línea de condiciones que **empieza** por `de lo contrario` (o `si no`) abre una
alternativa nueva. `de lo contrario` une menos que `y` y `o`, de modo que todo el texto
anterior, en el mismo bloque, es la alternativa anterior.
```le
el descuento de un cliente es un porcentaje
    si el cliente es socio y el porcentaje es 20
    de lo contrario el cliente es preferente y el porcentaje es 10
    de lo contrario el porcentaje es 0.
```
`A de lo contrario B` significa `A`, o si no `B`, pero solo cuando `A` fracasa. El
sistema convierte el par en `A o (no es el caso que A, y B)`. El fracaso de todas las
alternativas anteriores es la guarda de cada alternativa, y se aplica exactamente una.
Con el hecho `cy es antiguo.` y la regla `un cliente es preferente si el cliente es antiguo.`,
la consulta `el descuento de cy es cuál porcentaje` responde `el descuento de cy es 10`.
Detalles:
- **La guarda son las condiciones de la alternativa anterior.** Algunas condiciones
  solo fijan un resultado, como `y el porcentaje es 20`, que da valor a una variable que
  ninguna otra condición de la alternativa usa. El sistema no pone esa condición en la
  guarda, de modo que la pregunta "¿es 10 el descuento de ana?" no pasa la guarda solo
  porque 10 no es 20. El sistema lo decide solo por las palabras: toma una variable como
  resultado cada vez que ninguna otra condición de la alternativa la usa, también cuando
  la regla le dio valor *antes* de la cascada. Así, cuando una alternativa termina con
  una comprobación de una variable así (`… y el código es igual a "X"`), la guarda de la
  alternativa siguiente no tiene esa comprobación. Si se escribe la comprobación con la
  constante delante (`"X" es igual a el código`), la guarda la conserva.
- **Decidir un caso cada vez.** La guarda funciona cuando el sistema no consigue
  demostrar algo, así que sus variables tienen que tener valor antes de que el sistema
  llegue a la cascada. Primero se encuentra el individuo, por ejemplo en la regla que usa
  esta: `si el cliente es un cliente y el descuento de el cliente es el porcentaje`.
  Después decide la cascada.
- **Disposición.** Solo una línea que *empieza* por la palabra clave es una línea de
  cascada: `el siniestro está cubierto de lo contrario` es una frase corriente. En un
  bloque anidado (por ejemplo, debajo de `no es el caso que`), la sangría marca los
  límites de una cascada, como para todas las demás condiciones. En una línea como
  `el cliente es socio y el porcentaje es 20`, cuando la línea entera solo corresponde a
  una forma general (`... es un ...`, `... es ...`, o una comparación como `... = ...`) y
  cada parte corresponde por separado, el sistema parte la línea en su `y`, a cada lado de
  la forma general que contenía la `y`. Así, una alternativa en una sola línea tiene el
  mismo sentido que la misma alternativa en dos líneas.
- **Las explicaciones** muestran una guarda que fracasó como una negación que remite a la
  línea `de lo contrario`: `no es el caso que cy es socio`.

Ver, en inglés, `examples/regulatory/otherwise_table.le`.

### 17.3 Tablas de decisión
Una **tabla de decisión** escribe una relación como una cuadrícula, con una columna por
argumento y una fila por caso. Cada tabla sirve para UNA plantilla, cuyas palabras dan el
nombre de la tabla: la plantilla contiene las palabras `tabla <nombre>`, y la tabla dice
`la tabla <nombre> es`:

```le
las plantillas son:
    el coste de envío para un peso de *un número* kg es *un coste* según tabla envío.

la tabla envío es, con primera coincidencia:
    banda | peso kg         | coste
    p     | <= 1            | 5
    m     | > 1 y <= 10     | 12
    g     | > 10            | 30
```

Una fila se lee como una regla. La fila `m` dice *el coste de envío para un peso de un
peso kg es 12 si el peso > 1 y el peso <= 10*. El sistema convierte además la fila en
esa regla, de modo que una consulta, una explicación y el verificador ven reglas
corrientes sobre `el coste de envío …`: la consulta
`el coste de envío para un peso de 4 kg es cuál coste según tabla envío` responde 12. La
cuadrícula añade lo que las reglas no pueden decir en un solo lugar: el orden en que el
sistema prueba las filas, y qué hacer cuando se aplica más de una fila (la **política de
coincidencia**, más abajo).

**Las palabras `tabla <nombre>`.** El sistema busca en las palabras fijas de las
plantillas la palabra `tabla` seguida del nombre de la tabla. Las palabras de alrededor
son libres: `según tabla envío`, `según la tabla envío`.

**Dónde se escribe una tabla.** Una tabla puede escribirse en cualquier lugar donde
puede escribirse una regla: en una sección propia, como arriba, entre las reglas de una
base de conocimiento, o entre los hechos de un escenario, con la sangría de los hechos.
La tabla termina en la primera línea que no es una fila, es decir, la primera línea sin
`|`. Las reglas o los hechos que siguen continúan como antes.

Una tabla dentro de un **escenario** forma parte de ese escenario, igual que sus hechos.
La tabla solo responde mientras ese escenario está cargado, y **sustituye** a una tabla
del mismo nombre de otro lugar, de modo que un caso puede traer sus propios tipos, su
propia lista de precios, su propio calendario:

```le
escenario propio es:
    el ingreso de ana es 20000, según hacienda.
    la tabla tipos es, con primera coincidencia:
        banda | ingreso  | tipo
        bajo  | <= 50000 | 1
        alto  | > 50000  | 2
```

Solo una tabla **sangrada** forma parte de un escenario, con la sangría de sus hechos.
Una tabla en el margen después de un escenario es una sección aparte: la tabla de todo el
programa.

Una tabla de **una sola columna** es la excepción: no tiene `|`, así que el sistema no
puede distinguir sus filas de frases corrientes, y las filas continúan hasta la sección
siguiente. Una tabla así se escribe como sección aparte.

**Preguntar a la tabla.** Las palabras `tabla envío` forman parte de la plantilla, de
modo que una regla (o una consulta) que usa la tabla las escribe también:

```le
el tipo de una persona es un tipo
    si el ingreso de la persona es un ingreso
    y el tipo para un ingreso de el ingreso es el tipo según la tabla tipos.
```

**La línea de encabezado.** Se escribe `la tabla <nombre> es` y después estas partes,
todas opcionales, en este orden:

| Escrito | Significado |
|---|---|
| `cargada de <archivo>.csv` (o `cargada desde`) | las filas están en un archivo CSV (valores separados por comas), no en la sección (*Filas en un archivo*, más abajo). |
| `, con primera coincidencia` / `, con coincidencia única` / `, con todas las coincidencias` | la política de coincidencia: qué hacer cuando se aplica más de una fila. Por defecto, `con coincidencia única`. |
| `, con procedencia <documento>` | el documento que codifica la tabla, exactamente como para una regla con etiqueta (§15.5). Es también el documento de los pasajes de una columna `confer`. |

Después se escribe `:`. La procedencia puede dar el pasaje que la tabla entera convierte
en reglas, igual que la procedencia de una regla:
`, con procedencia <documento>, confer "<pasaje>"`.

**Columnas y argumentos.** Las columnas son los argumentos de la plantilla, **en
orden**. La tabla concluye la **última** columna; las anteriores son los datos que recibe.
Dos columnas no son argumentos:

- **Un nombre de fila**, en una columna más al principio. Una explicación cita entonces
  la fila con ese nombre (`fila m de la tabla envío`). Sin esa columna, una explicación cita
  la fila por su número (`fila 2`).
- **Una columna de citas**, en cualquier posición (*Citar un pasaje por fila*, más abajo).

El sistema señala `table_arity_mismatch` cuando las demás columnas no corresponden a los
argumentos de la plantilla.

**Qué puede decir una celda.** Una celda de una columna de **entrada** dice qué tiene que
ser ese argumento:

| Celda | Corresponde a |
|---|---|
| un valor: `seda`, `5`, `"De seda"`, `2026-08-31` | ese valor. El sistema lo lee exactamente como lee las mismas palabras en un escenario. |
| nada, `-` o `cualquiera` | todos los valores: esta columna no pone condición en esta fila |
| `seda o lana o algodón` | uno de esos valores |
| `> 1 y <= 10` | una condición: `<`, `<=`, `>`, `>=`, `=`, `!=` (el sistema acepta también `=<` y `==`), unidas por `y` / `o` |

Una celda solo es una condición cuando *cada* parte de ella es una condición, de modo
que un valor cuyas propias palabras incluyen `y` u `o` sigue siendo ese valor
(`con bronquitis aguda y crónica`).

Una celda de la **última** columna es la respuesta, no una comprobación. Contiene un
valor, o varios valores unidos por `o`, que responden uno tras otro. El sistema señala
`table_bad_output` para cualquier otro contenido.

Cuando la celda de una entrada en una fila es una **condición**, esa entrada tiene que
tener valor antes de que el sistema use la tabla, porque una condición puede comprobarse
sobre un valor pero no puede producirlo. Cuando el sistema usa la tabla con esa entrada
todavía sin valor, la consulta se detiene con un error que nombra la columna.

**Políticas de coincidencia.** El sistema prueba las filas desde arriba.

| Política | Cuando se aplica más de una fila | Para |
|---|---|---|
| `con primera coincidencia` | responde la primera fila, y el sistema no prueba las demás | tramos y cascadas, en las que las últimas filas son el caso general |
| `con coincidencia única` (por defecto) | un error durante la consulta, que nombra las filas: la tabla decía que el caso tenía una sola fila posible, y no era cierto | tablas cuyas filas no deben aplicarse a la vez |
| `con todas las coincidencias` | cada fila que se aplica da una respuesta | una relación, no una función: por ejemplo, una lista de códigos o una tabla de pares |

`con coincidencia única` solo da un error para un caso sobre el que la consulta preguntó
realmente a la tabla. Varias filas pueden aplicarse a una entrada todavía desconocida.

**Filas en un archivo.** Una tabla larga puede ir en un archivo CSV de la carpeta del
programa, o de una carpeta debajo de ella. La sección contiene entonces solo la línea de
encabezado y los títulos de las columnas:

```le
la tabla tipos es cargada de tipos.csv, con primera coincidencia:
    banda | ingreso | tipo
```

con el archivo `tipos.csv`:
```
banda,ingreso,tipo
bajo,<= 10000,5
alto,> 10000,30
```
Con los hechos `el ingreso de ana es 20000.` y `el ingreso de bob es 5000.`, la regla de
arriba da `el tipo de ana es 30` y `el tipo de bob es 5`. El sistema lee las celdas como
arriba, con dos diferencias importantes para los datos:

- **La celda de salida de una fila CSV es siempre un valor**, también cuando su texto
  contiene `o` o `y`. (`distrofia muscular de Duchenne o de Becker` es una respuesta, no
  dos.)
- **Los códigos conservan su forma.** El sistema vuelve a poner comillas en una celda de
  texto al leerla, de modo que `012` o `G71.01` siguen siendo ese código y no se
  convierten en el número 12.

Cuando la primera fila del archivo CSV solo repite los títulos de las columnas, el
sistema la salta. El sistema guarda las filas en memoria y las vuelve a leer cuando el
archivo cambia. Una tabla de archivo no tiene columna de citas. El sistema señala
`table_csv_missing` cuando el archivo no está. Una tabla de escenario puede venir también
de un archivo, de modo que un caso puede traer su propio archivo de datos.

**Citar un pasaje por fila.** En una tabla escrita en el programa, una columna puede citar,
fila por fila, el pasaje que codifica cada fila, por ejemplo la línea de una ley para un
tramo, o la línea de un arancel para una subpartida. El título de esa columna es
`confer`, para los pasajes del documento que nombra el `con procedencia` de la tabla, o
`como consta en <documento>`, para los pasajes de otro documento. Cada celda es un pasaje
entre comillas, o está vacía:

```le
la tabla tejidos es, con primera coincidencia, con procedencia el arancel:
    fila | tejido | partida | código    | como consta en el capítulo 62
    t1   | seda   | 6214    | "6214.10" | "De seda o de desperdicios de seda"
```

Para la plantilla
`el código de *un tejido* en la partida *una partida* es *un código* según la tabla tejidos`,
la consulta `el código de seda en la partida 6214 es cuál código según la tabla tejidos`
responde `6214.10`. El sistema quita la columna de citas antes de emparejar las demás
columnas con los argumentos de la plantilla, de modo que no es un argumento. El pasaje de
cada fila se convierte en la procedencia de esa fila, exactamente como el pasaje de un
hecho (§17.1). El paso de la explicación de la fila lleva la procedencia, y su distintivo
**§** abre el pasaje. **Ver el texto original** sobre la fila también encuentra el pasaje.
El verificador comprueba la cita en el texto del documento (`quote_not_found`).

**Qué produce el sistema a partir de una tabla.** Escribe una regla para la plantilla,
`Head :- le_table(Name, Args)`, y un registro por fila (`le_table/6`, `le_table_row/6`).
Los registra con el nombre de la tabla, o con `in_scenario(<escenario>, <nombre>)` para
una tabla de escenario, de modo que un mismo nombre puede tener filas distintas en
escenarios distintos. El sistema une la plantilla a una tabla una sola vez, a la que se
escribe primero, y decide durante la consulta qué tabla responde, según el escenario que
la sesión tiene cargado. Una explicación cita la fila que respondió
(`fila m de la tabla envío`); para una tabla del programa, esa cita remite a la línea de la
fila.

El sistema señala estos problemas al cargar el programa: `table_without_template`
(ninguna plantilla contiene `tabla <nombre>`), `table_arity_mismatch`, `table_row_width`
(una fila con un número incorrecto de celdas), `table_bad_cell`, `table_bad_output` y
`table_csv_missing`.

Ver, en inglés, `examples/regulatory/otherwise_table.le`, `loaded_table.le`
(+ `shipping.csv`) y `scenario_table.le` (una tabla por escenario), y la §16 de la
[introducción inglesa](../tutorials/intro-to-le/intro-to-le.md#a-decision-table).

### 17.4 El esqueleto de decisión: aplicabilidad, cuestión, remedio
El esqueleto de decisión no necesita ninguna palabra clave nueva. La forma general de una
decisión es: *¿es aplicable la norma, cuál es la respuesta a la cuestión, qué se sigue?*
Esa forma se escribe con los marcadores de sección corrientes (§3.1) y tres nombres
reservados. Cada idioma tiene los suyos en `i18n/keywords.csv`; en español son
`aplicabilidad`, `cuestión` y `remedio` (o `reparación`):
```le
la base de conocimiento ayuda alquiler incluye:

sección aplicabilidad es:
una persona está en el ámbito si la persona es residente.

sección cuestión es:
una persona tiene derecho a ayuda
    si la persona está en el ámbito
    y la persona tiene ingresos bajos.

sección remedio es:
regla mitad_alquiler con procedencia la ley de vivienda, confer "artículo 3":
la ayuda para una persona es una cantidad
    si la persona tiene derecho a ayuda
    y el alquiler de la persona es un alquiler
    y la cantidad es el alquiler / 2.
```
El sistema responde a una consulta como de costumbre. Los tres nombres añaden una manera
de leer una consulta que **fracasa**:
- **`la consulta falla en la sección *una sección*`** (también
  `la consulta falla en *una sección*`) es una plantilla incorporada. Es verdadera cuando
  la primera consulta del programa, "la consulta", no tiene respuesta, y nombra la
  sección donde fracasa. El orden de la lista es aplicabilidad, cuestión, remedio, y
  después las demás secciones con nombre en el orden del programa. La sección donde
  fracasa la consulta es la primera, en este orden, que contiene una regla para algo que
  el intento trató de demostrar sin conseguirlo.
  `la consulta *un nombre* falla en la sección *una sección*` hace lo mismo para una
  consulta con nombre.
  ```le
  consulta etapa es:
      la consulta falla en la sección cuál sección.
  ```
  Con la primera consulta `la ayuda para cuál persona es cuál cantidad`, para una persona
  que no es residente, esta consulta responde
  `la consulta falla en la sección aplicabilidad`; para una persona residente sin
  ingresos bajos, `la consulta falla en la sección cuestión`.
- **La explicación de un fracaso empieza por la lista de secciones**:
  `lista de secciones: aplicabilidad: se cumple, cuestión: no se cumple, remedio: sin examinar`.
  Un programa que
  no usa los nombres reservados no cambia.

Ver, en inglés, `examples/regulatory/sections_benefit.le`.

### 17.5 Demostración limitada a una fuente: `según` en una regla
En las condiciones de una regla, o de una consulta, `según <ámbito>` (o
`de acuerdo con <ámbito>`) limita la demostración de las condiciones anteriores a las
pruebas de una fuente. Con esta construcción se escribe la carga de la prueba:
```le
un inquilino debe la penalización
    si el alquiler de el inquilino está vencido
    y la notificación fue entregada a el inquilino
        según el arrendador.

el mensajero es admisible según el arrendador.
```
`G según S` solo es verdadero cuando el sistema puede demostrar G con estos datos: las
reglas y los hechos del programa, junto con solo los **hechos de escenario** cuya fuente
es **admisible según S**. La fuente de un hecho es la que nombra su `según`; sin `según`,
es el documento de su `como consta en` (§17.1). Un hecho de escenario sin procedencia
nunca es admisible en una demostración limitada. Los hechos de la base de conocimiento
siempre son admisibles, porque son reglas, no pruebas. Con los hechos
```le
    el alquiler de ana está vencido, según el arrendador.
    la notificación fue entregada a ana, según el mensajero.
    el alquiler de bob está vencido, según el arrendador.
    la notificación fue entregada a bob, según bob.
```
la consulta `cuál inquilino debe la penalización` responde solo
`ana debe la penalización`.
- **Disposición.** Escrito en una línea aparte, sangrado debajo de una condición,
  `según <ámbito>` se aplica a esa condición. Escrito en una línea después de varias
  condiciones del mismo nivel, se aplica a todas, por ejemplo a las condiciones de un
  bloque `no es el caso que`. También puede escribirse al final de la línea de la
  condición.
- **La admisibilidad** es la plantilla incorporada
  `*una fuente* es admisible según *un ámbito*` (también `es admisible bajo`). Por sí
  sola, solo es verdadera cuando la fuente y el ámbito son el mismo. Un programa puede
  añadir hechos o reglas para extenderla a otras fuentes
  (`el registro de mantenimiento es admisible según el transportista.`).
- **El ámbito** es un valor corriente: una constante (`el arrendador`), una variable que
  la regla ya introdujo, o una variable nueva. `según una parte` da la parte cuyas pruebas
  demuestran la condición.
- **Las presunciones** no necesitan sintaxis especial:
  `G si no es el caso que <no-G> según <la otra parte>`.
- **Las explicaciones** muestran
  `la notificación fue entregada a ana de acuerdo con el arrendador`. Una demostración limitada
  que fracasa lista las pruebas que no pudo usar:
  `la notificación fue entregada a bob, según bob, no es admisible según el arrendador`.
- El motor s(CASP) no tiene esta construcción.

Ver, en inglés, `examples/regulatory/scoped_notice.le`.

### 17.6 Servicios y predicados semánticos sobre textos
Las reglas no pueden decidir algunas cuestiones, porque sus argumentos son texto sin
estructura: "¿esta descripción es un vehículo?". Un programa puede declarar
**servicios** y dejar que respondan a esas plantillas:
```le
la base de conocimiento comparación incluye estos servicios:
    comparador en stub:matcher como un comparador semántico.

las plantillas son:
    la categoría de *un artículo* es *una categoría*.
    la descripción de *un artículo* es *un texto*; indefinido.
    la mejor coincidencia de *un texto* entre *una lista* es *una categoría*; vía servicio comparador.

la base de conocimiento comparación incluye:

la categoría de un artículo es una categoría
    si la descripción de el artículo es un texto
    y la mejor coincidencia de el texto entre [fruit, vehicle, tool] es la categoría.
```
Con los hechos `la descripción de x es "a red bicycle with a basket".` y
`la descripción de z es "a ripe banana".`, la consulta
`la categoría de cuál artículo es cuál categoría` responde `la categoría de x es vehicle`
y `la categoría de z es fruit`. (El servicio de prueba `stub:matcher` solo conoce
palabras inglesas; un servicio real responde en el idioma de sus datos.)
- **Declaración**: se escribe `la base de conocimiento <nombre> incluye estos servicios:`
  y después `<nombre> en <dirección> como un <clase>` (o `como una`, `como`) para cada
  servicio, con comas entre los servicios y un punto al final. El nombre de un servicio
  es una sola palabra. Una dirección tiene una de cuatro formas:
  - Con `http(s)://...`, el sistema envía la pregunta a esa dirección en JSON. La
    respuesta es `{"answers": [[arg, ...], ...], "rationale": "..."}`.
  - Con `llm:<modelo>`, el sistema pregunta a un modelo grande de lenguaje a través de
    `llm/llm_client.pl`, por ejemplo `llm:openai/gpt-oss-120b` en Groq con
    `GROQ_API_KEY`. El sistema da al modelo la plantilla y los argumentos conocidos.
  - Con `stub:matcher` o `stub:judge`, el sistema pregunta a un servicio sustituto para
    pruebas, que siempre da la misma respuesta. El servidor LE ofrece estos servicios en
    `/test_services/<nombre>`.
  - Con `sheet:<libro>`, el sistema pregunta a una hoja de cálculo de la carpeta del
    programa (*Una hoja de cálculo como servicio*, más abajo).
- **`; vía servicio <nombre>`** (un añadido de plantilla): ese servicio responde a las
  preguntas sobre la plantilla. El **último** argumento puede ser desconocido, y el
  servicio da entonces su valor. Todos los demás argumentos tienen que tener valor cuando
  el sistema llega a la pregunta; si no, la consulta se detiene con un error. Cuando todos
  los argumentos se conocen, el servicio responde sí o no.
- **Plantillas semánticas incorporadas.** El primer servicio del programa declarado
  `como un comparador semántico` responde a estas plantillas:
  `*un texto* es semánticamente similar a *un segundo texto*`,
  `la mejor coincidencia de *un texto* entre *una lista* es *un elemento*`,
  `*un texto* satisface la descripción *una descripción*`.
- **Preguntar una vez y guardar la respuesta.** El sistema envía cada petición distinta
  **una vez por sesión**. Dos peticiones son distintas cuando difiere una de estas cosas:
  el servicio; la plantilla; las entradas, escritas en una forma normalizada (espacios
  corrientes en el texto, listas ordenadas); la versión del servicio (su dirección, o el
  modelo); o la versión del formato de las peticiones. Cuando la opción Prolog
  `le_service_cache_dir` nombra una carpeta, el sistema guarda también allí las
  respuestas, registradas con la propia petición y no con el programa, y las reutiliza en
  sesiones posteriores y en otros programas. Rechaza una respuesta guardada para otro
  modelo o para otra versión.
- **Atribución.** Una respuesta entra en la demostración con el servicio como fuente. Su
  explicación es
  `la mejor coincidencia de ... es vehicle, de acuerdo con servicio comparador, porque "<la razón del servicio>"`.
  Una demostración limitada (§17.5) solo acepta la respuesta bajo
  `según servicio comparador`, o bajo un ámbito según el cual el servicio es admisible.
- **Un servicio al que el sistema no llega**: cuando no hay respuesta guardada de antes,
  la pregunta se convierte en un desconocido. La consulta sigue dando respuestas, con esa
  condición, y nada se rompe.
- **Escribir las respuestas como hechos**:
  `le_services:service_materialise(Session, KB, Lines)` escribe las respuestas que usó
  una sesión como hechos de escenario corrientes. Un programa con esos hechos se ejecuta
  sin el servicio y sin las respuestas guardadas, de modo que una ejecución puede
  repetirse con el mismo resultado.
- **Una hoja de cálculo como servicio.** Un libro (un archivo Excel `.xlsx` o `.xlsm`) de
  la carpeta del programa puede responder a una plantilla sin traducción, por ejemplo la
  calculadora de una administración. Una sección del programa,
  `las celdas del servicio <nombre> son:`, dice qué celdas responden a cada plantilla.
  Cada frase de la sección es una instancia de una plantilla a la que responde el
  servicio, con una referencia de celda entre comillas dobles en cada hueco. El sistema
  escribe en esas celdas los valores que da una pregunta para los primeros huecos, y
  después calcula el libro. La celda del último hueco contiene la respuesta:
  ```le
  la base de conocimiento imc incluye estos servicios:
      imc en sheet:fuentes/imc/adulto_imc.xlsx como una calculadora.

  las plantillas son:
      el código CIE10 del IMC de *un número* kg y *un número* cm es *un código*; vía servicio imc.

  las celdas del servicio imc son:
      la hoja es "IMC".
      el código CIE10 del IMC de "B1" kg y "B2" cm es "B4".
  ```
  La sección puede tener otras dos clases de frase:
  - `la hoja es "<nombre>"` nombra la hoja de las celdas que no nombran la suya. (Una
    celda de otra hoja se escribe como en Excel, `"'Tipos 2026'!B4"`.) Sin esta frase, las
    celdas están en la primera hoja del libro.
  - `la celda "<celda>" es <valor>.` da a una celda el mismo texto o número para todas
    las preguntas.

  Todas las demás celdas conservan el valor guardado en el libro. La explicación da el
  libro como fuente. El libro tiene que estar en la carpeta del programa. Un libro
  modificado es una versión nueva, de modo que el sistema no reutiliza una respuesta
  guardada de la versión anterior. Para preguntar a una hoja de cálculo, el servidor
  necesita Node y los paquetes del motor de hojas (`npm ci` en `services/sheet`). Cuando
  no los tiene, y en las ediciones que se ejecutan en el navegador, la pregunta se
  convierte en un desconocido.

  El verificador señala estos errores:
  - una frase de la sección que no puede leer (`cells_unknown_sentence`);
  - una frase sobre una plantilla a la que el servicio no responde (`cells_not_backed`);
  - un hueco que no es una referencia de celda (`cells_not_a_cell`);
  - dos frases para una plantilla (`cells_twice`);
  - una sección para un servicio que no es un libro (`cells_unknown_service`);
  - una plantilla a la que responde un libro pero que no tiene frase (`cells_missing`);
  - una dirección con `#` (`sheet_address_port`, la forma de una versión anterior).

  El verificador da un aviso por un libro que no está en la dirección
  (`sheet_no_workbook`). Ver, en inglés, `examples/regulatory/medicare/vitamin_d_bmi.le`
  y [Spreadsheets](../integrations/spreadsheets.md#asking-a-workbook-instead).
- El verificador señala `service_undeclared` como error en dos casos: cuando
  `; vía servicio X` nombra un servicio X que el programa no declara, y cuando un
  programa usa una plantilla semántica incorporada sin declarar ningún comparador
  semántico.

Ver, en inglés, `examples/regulatory/semantic_match.le` (un servicio sustituto, con
pruebas) y `semantic_llm.le` (un clasificador que usa un modelo grande de lenguaje; no
tiene respuestas esperadas, porque sus respuestas dependen del modelo).

### 17.7 Consultas de inversión: qué cambio mínimo invierte el resultado
```le
consulta giro2 es:
    qué cambio mínimo al escenario hace que
        rich recibe ayuda al alquiler.

consulta giro es:
    qué cambio mínimo al escenario hace que
        bob recibe ayuda al alquiler.
```
(También `qué cambios mínimos al escenario hacen que`.) Las respuestas son los
**conjuntos de cambios más pequeños** que consiguen el resultado: el menor número de
cambios, y cada conjunto de ese tamaño que funciona. Después de un conjunto así, el
objetivo es verdadero directamente, sin suposiciones; para `no es el caso que G`, G deja
de tener demostración. Un cambio **añade** o **quita** un hecho de una plantilla de
elemento de escenario, es decir, una plantilla marcada `; indefinido` o `; juzgado`
(§17.1). En un programa que no marca ninguna plantilla, un cambio puede afectar a
cualquier plantilla que ninguna regla concluye. Una inversión nunca cambia lo que
calculan las reglas.
- El sistema escribe una respuesta como sus cambios. Con la regla
  ```le
  una persona recibe ayuda al alquiler
      si la persona tiene ingresos bajos
      y no es el caso que
          la persona recibe otras prestaciones.
  ```
  y un escenario donde bob tiene ingresos bajos y recibe otras prestaciones, la consulta
  `giro2` responde `añadir: rich tiene ingresos bajos`, y la consulta `giro` responde
  `quitar: bob recibe otras prestaciones`. La palabra `y` une varios cambios. Cuando el
  objetivo ya es verdadero, la respuesta es `no hace falta ningún cambio`. La
  demostración del escenario modificado explica la respuesta.
- Una instancia no decidida de una plantilla juzgada es un cambio de un solo paso, como
  los demás; ese cambio es un juicio (`añadir: la tubería reventada es accidental`).
- **Expectativas**:
  `giro espera cambios [["quitar: bob recibe otras prestaciones"]].`
  (El orden no importa, ni dentro de un conjunto ni entre conjuntos.)
- **Cómo funciona la búsqueda.** La explicación guía la búsqueda, y el sistema comprueba
  cada respuesta que propone. Solo examina cambios que salen de lo que usó un intento de
  demostrar el objetivo: una frase de elemento de escenario que el intento pidió y no
  encontró como hecho (el sistema puede añadirla), o un hecho de escenario que el intento
  usó (el sistema puede quitarlo). Cuando la frase que pidió el intento tiene un hueco
  abierto, y el escenario no da respuesta para él (por ejemplo
  *para todos los casos en que bob es progenitor de una otra criatura* cuando bob no
  tiene hijos), el sistema pone en el hueco cada individuo del tipo del hueco que el
  escenario nombra, de modo que examina `añadir: bob es progenitor de alicia`. El
  sistema nunca inventa un individuo nuevo, y nunca rellena un hueco de número, fecha,
  lista o texto. Ignora una frase con más de dos huecos abiertos, y no rellena una frase a
  la que el escenario ya responde (una reclamación que nombra su artículo no recibe un
  segundo artículo). Nunca examina todos los hechos que el programa puede afirmar. Un
  conjunto de cambios crece de uno en uno: el sistema aplica cada conjunto a una copia de
  la sesión y resuelve otra vez el objetivo, y el intento de cada conjunto da los cambios
  siguientes que examinar. Un cambio que abre un camino nuevo trae así a la búsqueda las
  condiciones de ese camino. Dos opciones Prolog limitan la búsqueda:
  `le_flip_max_changes` (3 por defecto) y `le_flip_max_evaluations` (400).
- **Hechos que se mantienen**: una petición puede nombrar plantillas que la inversión no
  debe cambiar (el campo `keep` de `answeringQuery`, una lista de etiquetas de plantilla,
  y `la inversión mantiene …` en una vista, §17.10). Son los hechos que definen el caso,
  de modo que ninguna respuesta propone cambiarlos por otro código de artículo u otro
  beneficiario.
- **Sin consulta escrita**: una inversión también puede pedirse como consulta propia. El
  campo de consulta libre del editor, y el `customQuery` de `answeringQuery`, aceptan la
  frase, como aceptan cualquier cuerpo de consulta (condiciones unidas por `y`, `o` y
  `no es el caso que`). El botón **Invertir…** del editor, junto a **Consulta**, escribe
  la frase. El objetivo es la negación de la respuesta seleccionada: pregunta qué hace que
  esa respuesta deje de ser verdadera. Cuando la consulta no tiene respuesta, el objetivo
  es la propia consulta. La frase puede editarse antes de ejecutarla, y el objetivo puede
  tener todavía variables (`la partida de cuál bien es 3924`).

Ver, en inglés, `examples/regulatory/flip_housing.le`.

### 17.8 Factores y precedentes: un patrón, no una sintaxis
Para decidir una cuestión de textura abierta (marcada `; juzgado`) a partir de decisiones
anteriores no hace falta ninguna construcción especial. El método es el *result model*
del precedente vinculante de Horty. `examples/regulatory/precedent.le` es una biblioteca
en LE simple que un programa incluye como recurso, y el programa da tres cosas:
- **los factores**, como reglas que los nombran, y la dirección de cada factor (a favor
  o en contra de la cuestión);
- **la base de casos**, como hechos sobre cada caso decidido, citados con apéndices
  (§17.1);
- **la conexión con las reglas**, una cascada `de lo contrario` (§17.2) en torno a la
  plantilla juzgada.

Un caso que decidió a favor de una cuestión *obliga* a decidir igual una situación nueva
que tiene al menos sus factores a favor y como mucho sus factores en contra; un caso que
decidió en contra obliga de la misma manera, en el sentido opuesto. Cuando una decisión
está obligada, la explicación es la propia analogía: la decisión citada y cada factor
que comparten los dos casos, con su fuente. Cuando ninguna decisión está obligada, la
plantilla juzgada queda abierta y el sistema la señala como un juicio necesario.

**No está disponible en Español Lógico todavía:** la biblioteca `precedent.le` está
escrita en inglés, y un programa en español no puede incluirla (§14). Un programa en
español puede escribir el mismo patrón con sus propias reglas. Ver, en inglés,
`examples/regulatory/precedent_pattern.le`.

### 17.9 Hechos a partir de un documento
El diálogo **Escríbalo en español…** del **Editor de escenarios** puede también obtener
hechos de un documento. En **A partir de un documento** se da el nombre del documento: la
constante que citarán los hechos nuevos. Puede darse también la dirección del texto del
documento, una dirección web o un archivo de la carpeta del programa; **Obtener texto**
carga el texto. Se pega u obtiene el texto, y después se pulsa **Generar**. Esta función
no está limitada a una clase de documento ni de programa:
- cada hecho que escribe el sistema es una frase de una de las plantillas del programa,
  incluidas las de los recursos que el programa incluye, y cita el pasaje que lo afirma:
  `<hecho>, véase "<pasaje copiado del texto>"`, bajo un escenario cuyo encabezado nombra
  el documento (o `como consta en <documento>, véase "..."`);
- cuando el programa marca sus plantillas de escenario con `; indefinido` o `; juzgado`,
  el sistema solo ofrece esas plantillas, cada una con los valores que sus reglas
  comprueban en cada hueco, incluidos los valores de una columna de una tabla de decisión
  a la que va el hueco (§17.1.6), hasta 200 valores. El modelo escribe así las palabras de
  las reglas, y no casi sinónimos que ninguna regla usa. Cuando el programa no marca
  ninguna plantilla, el sistema las ofrece todas;
- el sistema pide al modelo poco razonamiento (`reasoning(minimal)`) y le deja dar
  respuestas largas (`max_tokens(16384)`), para no cortar un documento largo en mitad de
  un hecho. En la respuesta, cambia un `%` fuera de un pasaje citado por la palabra
  `percent`, porque en LE un `%` empieza un comentario, y mueve un punto que va antes del
  apéndice de un hecho a después del apéndice;
- el sistema escribe una plantilla `; juzgado` cuando el texto informa de la decisión de
  una persona (`según <quién>`, `porque "..."`), y también cuando el autor del texto
  afirma el valor con todas sus letras: cuando el anuncio de una tienda dice que un
  producto es un adorno, el hecho nombra al autor
  (`el uso principal de el artículo 74 es ornamental, según el vendedor, véase "Artificial Decorations"`).
  Un valor que el texto solo sugiere no se escribe, y el programa responde entonces con
  condiciones (§2.1.4). El sistema nunca escribe una plantilla que concluyen las reglas:
  las conclusiones del documento son lo que las reglas tienen que volver a calcular, no
  hechos que dar al programa;
- el sistema comprueba cada pasaje en el texto, y da el aviso `quote_not_in_text` cuando
  el modelo escribió el pasaje con otras palabras en lugar de copiarlo. Después comprueba
  los hechos frente al programa, como comprueba todos los resultados de
  **Escríbalo en español…**;
- cuando se dio una dirección, el sistema añade también los hechos que dicen dónde está
  el documento (§17.1.4), de modo que los distintivos § de los hechos nuevos muestran sus
  pasajes.

El editor guarda la procedencia de cada hecho con su fila. En el software, esta función
es `nl_to_le:english_to_le/8` con las opciones `document(Name)` y `base(Dir)`.

### 17.10 Vistas: cómo muestra una pantalla un programa
Una **vista** dice cómo se presenta a quien lo usa una pantalla que ejecuta el programa:
qué hechos afirma un caso, cómo los agrupa la pantalla, qué consulta da el resultado y qué
muestra la pantalla junto al resultado. Una vista es una sección de frases fijas, en el
programa o en un recurso que el programa incluye. Nada razona con esas frases, igual que
nada razona con `los hechos del escenario requieren procedencia.`:
```le
la vista mostrador es:
    el título es "Mostrador de reclamaciones".
    el caso es un escenario, con los documentos en que consta.
    los hechos sobre "la reserva" son
        un pasajero tiene reserva en un vuelo,
        la distancia de un vuelo es un número km.
    los juicios son
        un suceso escapa al control efectivo de una compañía.
    cada hecho muestra quién lo afirma.
    el resultado es la respuesta a la consulta reclamación, encabezado por la cantidad, en euros.
    el resultado muestra sus razones.
    el resultado muestra sus citas.
    el resultado se compara con el escenario pájaro.
    el resultado puede invertirse.
    los documentos del caso se muestran junto a los hechos.
    los números se muestran con 2 decimales.
```
La vista ejecutiva (`/executive?program=<programa>&view=<nombre>`) muestra la vista con
piezas de pantalla ya hechas; cuando un programa tiene vistas, la vista ejecutiva las
lista. Los hechos, preguntas y resultados que nombra una vista son **frases de las
plantillas del programa**, escritas como las condiciones de una regla. La tabla da las
frases que puede usar una vista. Están en la categoría `view` de `i18n/keywords.csv`, de
modo que una vista se escribe en el idioma del programa:

| Frase | Qué muestra la pantalla |
|---|---|
| `el título es "<texto>"` | el título de la pantalla |
| `el caso es un escenario[, con los documentos en que consta]` | una lista para elegir uno de los escenarios del programa (o un caso nuevo); los documentos que citan sus hechos |
| `el caso trata de <constante>` | el objeto de los hechos que afirman las respuestas de una entrevista |
| `los hechos sobre "<título>" son <instancia>, <instancia>, …` | un grupo de filas de hechos editables, cada una con su cita; un clic afirma cada hecho del grupo que el caso no afirma |
| `los juicios son <instancia>, …` | los hechos `; juzgado`, aparte |
| `los demás hechos pueden añadirse` / `… no pueden añadirse` | si el caso puede afirmar hechos de otras plantillas |
| `cada hecho muestra quién lo afirma` | el `según` de cada hecho |
| `el resultado es la respuesta a la consulta <nombre>[, encabezado por <la palabra>][, en <unidad>]` | las respuestas de la consulta, con el valor de su `cuál <palabra>` en letra grande |
| `el resultado es si <instancia>` | un resultado sí/no, para la consulta que escribe la vista |
| `el resultado dice "<texto>" cuando se cumple` / `… cuando no se cumple` | el resultado con las palabras de la vista |
| `el resultado muestra sus citas` | los pasos citados de la demostración, cada uno abre su pasaje |
| `el resultado muestra sus razones` | los hechos de los que depende el resultado; para un resultado que FRACASA, el **por qué no**: las condiciones que no se cumplieron (más abajo) |
| `el resultado muestra la etapa que alcanza` | la lista de las secciones aplicabilidad / cuestión / remedio (§17.4) |
| `el resultado pregunta lo que falta` | los hechos del caso que buscó la demostración fallida; un clic afirma cada uno |
| `los hechos se preguntan uno a uno` | una entrevista: las preguntas de la vista, cada una solo mientras la respuesta puede depender de ella |
| `la pregunta para <instancia> es "<texto>"` | la pregunta para un hecho (y sus palabras en las razones y en la inversión) |
| `el resultado puede invertirse[, como "<texto>"]` | los cambios mínimos que cambian el resultado (§17.7) |
| `la inversión mantiene <instancia>, <instancia>, …` | hechos que la inversión nunca añade, quita ni cambia, porque definen el caso (el artículo y su código, una fecha de servicio) |
| `la sección <nombre> dice "<texto>"` | la lista de secciones y "falla en" con las palabras de la vista (`la sección remedio dice "Condiciones del pago"`) |
| `las respuestas a "<cuerpo de consulta>" se listan como "<título>"` | una tabla de las respuestas de otra consulta, con una columna por cada `cuál` |
| `el resultado se compara con el escenario <nombre>` | el resultado de otro escenario, y dónde fracasa |
| `los documentos del caso se muestran junto a los hechos` | los documentos citados, abiertos y con sus pasajes marcados |
| `los casos se listan con sus resultados` | todos los escenarios, cada uno con su resultado y su expectativa, ejecutados uno tras otro (con el progreso y un botón para detener) |
| `el caso se señala como "<etiqueta>" cuando "<cuerpo de consulta>"` / `… cuando la consulta <nombre> tiene una respuesta` | un aviso encima de todo lo demás cada vez que la consulta tiene respuesta para el caso (una denegación, una derivación: una decisión que detiene el proceso). La segunda forma sirve para una consulta con valores de texto, que un cuerpo de consulta entre comillas no puede contener. |
| `los números se muestran con <N> decimales` | los números de la pantalla, con N decimales; sin esta frase, la pantalla solo quita el ruido de la coma flotante (698,4000000000001 se muestra como 698,4) |
| `el borrador dice "<texto con {the result}, {the answer}, {the answers}, {the facts}, {the citations}, {the reasons}, {the missing}, {the case}>"` | un texto, rellenado con el resultado, que puede copiarse |
| `el borrador dice "<texto>" cuando se cumple` / `… cuando no se cumple` | un texto para cada desenlace: una aprobación y una denegación |

- **Una vista no reconoce un hecho cuya plantilla tiene `del` o `al`.** La instancia de
  la vista y la plantilla no coinciden cuando la plantilla contiene una contracción. Las
  plantillas que una vista nombra se redactan sin `del` ni `al` (§18.1).
- **El verificador comprueba la vista.** Son errores:
  - una frase que no corresponde a ninguna forma de vista (`view_unknown_sentence`);
  - una frase de ninguna plantilla (`view_unknown_template`);
  - una consulta o un escenario que el programa no tiene (`view_unknown_query`,
    `view_unknown_scenario`);
  - una pregunta para una tabla que no es una consulta (`view_bad_question`);
  - dos vistas con el mismo nombre (`view_duplicate_name`).

  Son avisos:
  - un juicio cuya plantilla no tiene la marca `; juzgado` (`view_not_judged`);
  - un hecho que el caso puede afirmar pero que las reglas también concluyen
    (`view_derived_fact`);
  - ningún resultado (`view_no_result`);
  - una frase escrita dos veces (`view_said_twice`);
  - un encabezado que la consulta no pide (`view_headed_by_unknown`);
  - la lista de secciones en un programa sin las secciones reservadas
    (`view_stage_without_sections`);
  - citas o documentos en un programa que no cita nada (`view_nothing_cited`);
  - una sección que el programa no tiene (`view_unknown_section`);
  - un hecho mantenido que las reglas concluyen (`view_keeps_derived`).
- **Por qué no.** Cuando un resultado fracasa, el panel de razones lista las
  **condiciones que el caso no cumplió** (`le_why_not.pl`; `answeringQuery` con
  `whyNot: true` responde `unmet`). El sistema las lee en la explicación del fracaso, una
  regla por intento. Cuando varias reglas pueden concluir algo, solo sigue los intentos
  que llegaron MÁS LEJOS: aquellos en los que más condiciones fueron verdaderas antes de
  la que fracasó, y de ellos, los que cumplieron una parte mayor de sí mismos. Así, el
  sistema nunca da como razón la primera comprobación de otra alternativa (por ejemplo,
  la lista de códigos de otra póliza). Cada condición al final de la lista es de una de dos
  clases:
  - `not stated` (no afirmado): un hecho que el caso puede afirmar pero no afirma; el
    expediente no dice nada de él.
  - `not met` (no cumplido): una comparación falsa para los valores del caso, una
    negación cuyo objeto es verdadero, un hecho que el caso afirma con otro valor, un
    juicio registrado en el sentido contrario, o algo que ninguna regla concluye.

  La pantalla muestra cada condición con la regla que la pide, la procedencia de esa
  regla y los hechos que la regla comparó. Las citas de un resultado fallido son los
  pasajes de esas reglas. `openQuestions` solo pide los hechos que les faltan a los
  intentos más cercanos. Un borrador los nombra como `{the reasons}` (todos) y
  `{the missing}` (los hechos que hay que pedir). Un marcador de lista en una línea propia
  da un elemento por línea, y `\n` en un borrador empieza una línea nueva.
- **Editar el caso.** Cuando se cambia un hecho, los resultados quedan desfasados y
  aparece un botón **Reevaluar**; pulsar Intro en un campo hace lo mismo. Una casilla
  *automáticamente* vuelve a evaluar tras cada cambio. Después de la nueva evaluación, el
  editor resalta las respuestas que cambiaron y tacha las que ya no están. Las reglas no
  pueden usar algunos valores en su lugar: un número entre comillas donde las reglas lo
  comparan con un número, un texto escrito como número, o un valor casi igual a uno que
  las reglas comprueban. El editor señala un valor así encima del resultado
  (`answeringQuery` responde `valueWarnings` para un caso tecleado;
  `le_verifier:fact_value_warnings/3`; la misma comprobación sobre los escenarios de un
  programa da el aviso `mistyped_value`). Un hecho que solo da un tipo
  (`vehículo 1 es un vehículo`) se queda en el caso, pero la pantalla lo muestra en una
  línea, no como fila aparte. Cada parte de la pantalla dice qué es cuando se sitúa el
  puntero del ratón sobre ella.
- **Cuando el editor carga un programa**, la respuesta trae cada vista lista para usar
  (`views`, `le_views:program_views/2`). La operación `answeringQuery` añade la sección
  `checklist`, y `unmet` con ella. `openQuestions` da los hechos que buscó una
  demostración fallida, y `draftView` hace un borrador de una vista.
- **La vista automática.** Cuando un programa no declara ninguna vista propia, la vista
  ejecutiva ofrece una (`view=*`), que es el borrador del punto siguiente. El sistema la
  calcula solo cuando se abre (la operación `automaticView`,
  `le_views:automatic_view/3`). Una vista que el programa declara la sustituye.
- **Generar vista LE**, en el Asistente LE, añade una primera vista hecha a partir del
  propio programa: sus hechos de caso como un grupo, sus plantillas juzgadas, su primera
  consulta (o su primera conclusión) como resultado, y todo lo demás que el programa puede
  mostrar. El asistente propone después una petición para mejorar esa vista.

Un tutorial que construye una vista paso a paso, en inglés: [LE Views](../tutorials/views.md).
Ver, en inglés, las vistas de `examples/regulatory/eu261_integration.le` (un mostrador de
reclamaciones), `flip_housing.le` (una entrevista), `judged_damage.le`,
`sections_benefit.le`, `examples/regulatory/customs/cbp_62.le` (una hoja de
clasificación), y los mostradores de cobertura de
`examples/regulatory/medicare/pap_cases.le` y `pmd_cases.le`.

### 17.11 Búsquedas de casos: todos los casos, y propiedades
```le
consulta casos es:
    qué casos hacen que
        una persona recibe ayuda al alquiler.

consulta propiedad es:
    hay algún caso en que
        una persona recibe ayuda al alquiler
        y la persona recibe otras prestaciones.
```
Un **caso** es lo que un escenario tiene que decir para que un objetivo sea verdadero:
los hechos que afirma el escenario, los hechos que el escenario no debe afirmar, y los
valores que esos hechos deben tener. Un escenario pone a prueba un caso; una búsqueda de
casos examina todos los casos que el programa permite, sin escenario.

- **`qué casos hacen que G`** (o `qué caso hace que G`) lista cada caso en que G es
  verdadero. Cada respuesta es un caso, en términos generales. Con la regla de la §17.7,
  la consulta `casos` responde
  *caso 1 de 1: una persona tiene ingresos bajos y no es el caso que la persona recibe
  otras prestaciones; ningún escenario lo cubre* (el artículo concuerda con el que las
  plantillas dan al tipo). Cada respuesta nombra también los escenarios del programa que
  satisfacen el caso, o dice que ninguno lo cubre. Un caso que ningún escenario cubre es
  un caso que las pruebas del programa nunca probaron. Para listar los casos en que G
  fracasa, se pregunta por `no es el caso que G`.
- **`hay algún caso en que G`** (o `puede ser el caso que G`) busca un caso que viole una
  propiedad. G se escribe como la situación que nunca debe darse: aquí, una persona que
  recibe la ayuda y otras prestaciones. Cada respuesta es un caso en que la situación se
  da. Cuando no hay ninguno, la única respuesta lo dice, y dice si la búsqueda examinó
  todos los casos (*no hay tal caso: la búsqueda cubrió todos los casos*, la respuesta de
  la consulta `propiedad`) o se detuvo en uno de sus límites (*no se encontró tal caso
  dentro de los límites de la búsqueda*). Un escenario puede esperar esa respuesta
  (`propiedad espera respuestas ["no hay tal caso: la búsqueda cubrió todos los casos"].`),
  lo que convierte la propiedad en una de las pruebas del programa.
- **En el editor.** **Varios ▸ Buscar casos** hace cualquiera de las dos búsquedas sobre
  la consulta seleccionada. El editor muestra la frase de la consulta en un diálogo, donde
  puede editarse.
- **Un escenario ya hecho.** Cada caso viene con un escenario que lo satisface. La
  búsqueda elige los individuos y los valores: `person_1`, un ingreso de 17500 entre los
  límites 15000 y 20000, una fecha que respeta las comparaciones de fechas. En el editor,
  un caso que ningún escenario cubre tiene el botón **Añadir como escenario**, que añade
  ese escenario al programa con el nombre `caso_2` (o el siguiente nombre libre). Al
  ejecutar otra vez la consulta, el caso muestra *cubierto por el escenario caso_2*.
- **Qué hechos puede afirmar un caso.** Un caso afirma hechos de las plantillas de
  elemento de escenario, como una inversión (§17.7): las plantillas con la marca
  `; indefinido` o `; juzgado`, o, en un programa que no marca ninguna, las plantillas que
  ninguna regla concluye. Cuando el propio programa afirma los hechos de una plantilla
  (por ejemplo, una tabla de tipos), la búsqueda lee esa plantilla en esos hechos y nunca
  la supone. La búsqueda puede también suponer una plantilla con la marca `; asumible`
  (§2.1.4). Las restricciones de integridad del programa (`no puede ser cierto que …`,
  §3.3) eliminan los casos que prohíben.
- **Cómo funciona la búsqueda.** La búsqueda es el propio razonamiento del Logical
  English, ejecutado sobre un escenario vacío. Cada vez que el razonamiento necesita un
  hecho de una plantilla de elemento de escenario, lo supone. Cuando necesita que un hecho
  falte (`no es el caso que …`), registra cada manera en que el hecho puede ser verdadero
  y, cuando el caso está completo, se asegura de que ninguna lo es. Un hecho supuesto que
  el caso no afirma simplemente falta. Una comparación que puede hacer verdadero el hecho
  se sustituye por su contraria (*la cantidad es inferior o igual a 15000*). Una
  comparación sobre un número aún desconocido se convierte en una restricción sobre ese
  número. Un resolutor de restricciones (la `library(clpq)` de SWI-Prolog) guarda las
  restricciones, elimina los casos cuyas restricciones se contradicen y da a cada número
  sus límites. La búsqueda resuelve igual las comparaciones de fechas, en días. Dos
  hechos de una plantilla cuyo último hueco contiene un valor (*una persona tiene un
  ingreso de una cantidad*), o de una plantilla con la marca `; un valor` (§2.1.8), se leen
  como un solo hecho: una persona tiene un solo ingreso. Cuando un caso más pequeño ya da
  un caso, la búsqueda no lo lista.
- **Totales y listas de hechos supuestos.** Un recuento de hechos que el caso supone se
  lee como *al menos* el número de hechos que muestra el caso, y una nota lo dice. Una
  lista de esos hechos son los hechos que muestra el caso. Un total es la suma de los
  valores que muestra el caso, incluidos los que aún no se conocen, y la búsqueda lo
  guarda como una restricción.
- **Lo que la búsqueda no hace con exactitud** lo dice una nota en cada respuesta: un
  total o un recuento (`es la suma de cada …`) o un `para todos los casos en que` sobre
  hechos supuestos (arriba), una condición que la búsqueda no pudo resolver y conservó sin
  cambios, o un límite que la búsqueda alcanzó. Cuatro opciones Prolog fijan los límites:
  `le_cases_max` (200 casos), `le_cases_seconds` (60 segundos),
  `le_cases_max_negation_proofs` (40 maneras de demostrar el objetivo de un
  `no es el caso que`) y `le_cases_max_denials` (64). "Todos los casos" significa cada
  combinación de los hechos que permiten las plantillas del programa, dentro de esos
  límites.
- **Sin consulta escrita**: como cualquier cuerpo de consulta, una búsqueda de casos
  puede también escribirse en el campo de consulta libre del editor.

Ver, en inglés, `examples/regulatory/case_search.le`, y la consulta `rn cases` de
`examples/regulatory/medicare/aeds_cases.le` (41 casos de la cobertura de Medicare de los
desfibriladores externos, de los que los casos de prueba del programa cubren nueve).

## 18. Particularidades del español
Esta sección no tiene equivalente en la referencia inglesa. Reúne lo que el Español
Lógico lee de forma distinta a como lo leería un hispanohablante, y la manera de
escribirlo para que las respuestas se lean bien.

### 18.1 Contracciones y concordancia
**`del` y `al`.** El sistema lee `del` como `de el` y `al` como `a el`
(`i18n/languages.csv`, columna `contractions`). Una plantilla, una frase, una regla y una
expectativa pueden usar cualquiera de las dos formas. La lista de respuestas, en cambio,
muestra la forma separada, y la explicación la contraída:

| Plantilla | Hecho | Respuesta | Explicación |
|---|---|---|---|
| `*una persona* es nacional de *un país*` | `Ana es nacional del Perú.` | `Ana es nacional de el Perú` | `Ana es nacional del Perú` |
| `*un bien* tributa al *un tipo*` | (una regla) | `la papelera tributa a el 5` | `la papelera tributa al 5` |

Para que las respuestas se lean bien:
- No se pone una contracción entre una palabra fija de la plantilla y un nombre con
  artículo: `*una persona* es nacional de *un país*` con el nombre `Perú`, sin `el`.
- Los nombres de las constantes que siguen a una preposición se escriben sin `el`
  (`siniestro uno`, `Reino Unido` en lugar de `el Reino Unido` cuando va después de `de`
  o `a`).
- En la pantalla de una vista (§17.10) se ha observado que un hecho cuya plantilla
  tiene `del` o `al` no se reconoce. Las plantillas que nombra una vista se redactan, por
  prudencia, sin contracción.
- Una expectativa (§12) puede escribir la forma contraída: `["la papelera tributa al 5"]`
  acepta la respuesta `la papelera tributa a el 5`.

**Las palabras fijas no concuerdan.** Las palabras fijas de una plantilla no cambian de
género ni de número con el valor que rellena el hueco. Con la plantilla
`*una persona* está calificada para determinar paternidad`, el hecho y la respuesta dicen
`Harry está calificada …` (`examples/es/ciudadania.le`). Cuando hacen falta las dos
formas, se declaran dos plantillas: `examples/es/dragon_feliz.le` declara
`*una criatura* está sana` y `*una criatura* está sano`, y las une con `o`.

### 18.2 Artículos y calificativos: `una otra persona`
Una variable empieza por un artículo indefinido (§6.0). En español, `otra persona` sin
artículo es la forma natural, pero el sistema **no** la lee como una variable nueva: la
lee como el nombre de alguien llamado "otra persona", y la regla deja de dar respuestas.
El editor avisa entonces de que *la otra persona* y *otra persona* solo se diferencian en
el artículo. Hay tres formas que funcionan:
- `una otra persona` … `la otra persona` (la forma de `examples/es/ciudadania.le`, poco
  natural);
- `alguna otra persona` … `la otra persona`;
- `una segunda persona` … `la segunda persona`, la forma que usa esta referencia.

En una consulta, `cuál otra persona` (o `qué otra persona`) sí es una variable nueva.

Los nombres de las constantes pueden llevar artículo (`el Reino Unido`, `la papelera`):
una expresión definida que ninguna variable anterior introdujo es una constante global
(§6.0). El artículo forma parte del nombre, así que `el Reino Unido` y `Reino Unido` son
dos constantes distintas.

### 18.3 Números
La coma es el separador decimal, y el punto separa los miles en grupos de exactamente tres
cifras (`i18n/languages.csv`, columnas `decimal_sep` y `thousands_sep`):
- `ana paga 1.200,50.` es mil doscientos con cincuenta;
- `la tasa es 0,2.` es una constante de valor dos décimas;
- las respuestas escriben los números con coma decimal: `el total de ana es 20030,5`.

En una lista, se escribe un espacio después de cada coma entre los elementos, `[1, 5]`,
para que el editor no tome la coma por una coma decimal. Una expectativa (§12) acepta el
número con coma o con punto. Dentro de los paréntesis de una función aritmética
(`ceiling(7,2)`), la coma es también la coma decimal.

### 18.4 Fechas
Una fecha se escribe siempre con el año delante: `2026-12-08`. Una fecha escrita de otra
forma (`8 de diciembre de 1990`, `08/12/1990`) no es una fecha para el sistema, que la lee
como un nombre o como una división, y **una comparación de fechas con ella no da error,
sino un resultado sin sentido**: con la regla
```le
una persona es mayor
    si la persona nació el una fecha
    y la fecha es anterior a 2000-01-01.
```
el hecho `eva nació el 08/12/1990.` hace mayor a eva, y el hecho
`eva nació el 08/12/2010.` también. Las respuestas escriben las fechas con el año delante.

### 18.5 Otras precauciones
- **Dos huecos seguidos** en una plantilla no se aceptan, en español ni en ningún otro
  idioma: entre `*una persona*` y `*una cosa*` tiene que haber al menos una palabra fija.
- **`que` delante de un hueco** marca una metaplantilla (§11), cuyo hueco recibe una frase
  entera. Una plantilla con un hueco corriente después de `que` funciona en los casos
  probados (`*una persona* gana más que *una persona*`), pero para una comparación de
  números es más seguro usar las plantillas del sistema (`es superior a`, §7).
- **Una condición por línea.** Cuando una plantilla termina en un hueco, una línea como
  `si la persona nació el una fecha y la fecha es anterior a 2000-01-01` se lee como una
  sola condición cuyo último hueco es `una fecha y la fecha …`, y el verificador da los
  avisos `comparison_of_names` y `unmarked_meta_template`. Cada condición va en su
  propia línea, empezando por `si` o por `y`.
- **Una etiqueta de regla** (§15.5) termina con `:`; debajo va una regla o un hecho.
- **Los asistentes** del editor reciben esta referencia entera cuando el programa está
  en español, y escriben el Español Lógico con estas palabras clave.

## 19. Construcciones de la redacción de pólizas y leyes

Las pólizas de seguro, sus condiciones particulares y muchas leyes dicen algunas cosas
de una manera fija: una lista después de "cualquiera de los siguientes:", condiciones
que valen para una sección entera, una excepción que nombra la cláusula que limita
("esta exclusión no se aplica a …"), importes con límites y franquicias, y causas que
actúan "directa o indirectamente". Las construcciones de esta sección permiten que un
programa diga estas cosas de la misma manera. Cada una es una forma abreviada de Español
Lógico corriente: el sistema la convierte en las condiciones que describen las §3 a §7,
y las respuestas, las explicaciones y las pruebas son las de la forma larga. Forman
parte del Logical English básico, y LE para LPS también las lee, salvo cuando una
subsección dice otra cosa. Los programas de ejemplo de esta sección, en inglés, están
en `examples/moreExamples/language/wordings/`; los ejemplos de abajo se han comprobado
en español.

### 19.1 Listas de valores: `cualquiera de los siguientes:`

Una condición que termina en `cualquiera de los siguientes:` es un **tronco**. Cada
línea debajo de ella da un valor que completa la frase:

```le
regla riesgos_nombrados:
pagamos un siniestro si
    el siniestro es causado por cualquiera de los siguientes:
        incendio;
        rayo;
        tempestad;
        inundación; o
        escape de agua
    y no es el caso que
        el siniestro está excluido.
```

Los valores ocupan el último hueco de la frase, así que el sistema lee la condición
como una sola frase con una variable en ese hueco y una lista:
`el siniestro es causado por una causa y la causa está en [incendio, rayo, tempestad,
inundación, escape de agua]` (§7, `*V1* está en *V2*`).

- `ninguno de los siguientes:` dice que la frase no es verdadera para ningún valor de
  la lista: `no es el caso que` seguido de las dos condiciones de arriba.
- `todos los siguientes:` (o `cada uno de los siguientes:`) pide cada valor por turno:
  una condición para cada valor, unidas por `y`.
- **Una lista con nombre.** Una lista que usan varias reglas puede ser una constante
  (§2.3), y una condición puede nombrarla con `cualquiera de` o `ninguno de`:
  ```le
  las constantes son:
      la lista de riesgos nombrados es [incendio, rayo, tempestad, inundación, escape de agua].
  ...
      y el siniestro es causado por cualquiera de la lista de riesgos nombrados
  ```
- **Los elementos.** Cada elemento ocupa una línea. El sistema quita un `;`, una `,`,
  un `; o` o un `; y` al final de la línea, y una marca `(a)`, `(1)`, `(iv)` o `a)` al
  principio. (Una marca con punto, como `a.`, no es posible, porque un punto termina
  una frase de Logical English.) El sistema no divide un elemento por sus comas ni por
  su *o*, porque las palabras de un elemento pueden contenerlos: `terrenos, céspedes,
  árboles, arbustos o cultivos` es un solo valor, y un escenario tiene que dar
  exactamente ese valor. Se escribe un valor en cada línea cuando cada valor tiene que
  ir por separado. Un valor de varias palabras, como `escape de agua`, es un solo
  valor.
- **Valores que no son valores.** Cuando los elementos no ocupan el mismo hueco de una
  sola frase (por ejemplo, cuando son trozos de frases: `continúa indefinidamente; no
  tiene cura conocida`), el sistema lee las frases completas, unidas por `o` (por `y`
  con `todos los siguientes`), y da la nota `value_list_sentences`, para que un autor
  que quería una lista de valores vea que los valores no ocupaban un mismo hueco.
- Las palabras antes de la expresión tienen que formar un tronco: una línea que empieza
  por `cualquiera de:` sin nada delante es el bloque agrupado de las extensiones de
  InsurLE (extensions.md §15.4), que tiene frases enteras en sus líneas.

Ver, en inglés, `examples/moreExamples/language/wordings/lists.le`.

### 19.2 Condiciones de una sección: `sección … se aplica cuando:`

Una póliza dice a menudo una sola vez lo que vale para un grupo entero de cláusulas:
"Las siguientes exclusiones se aplican a la cobertura A", "Estas definiciones se
aplican en esta sección". Una marca de sección (§3.1) puede llevar esas condiciones.
Se aplican a cada regla de la sección, hasta la marca de sección siguiente:

```le
sección edificios se aplica cuando:
    un siniestro recae sobre un bien
    y el bien forma parte de los edificios
    y el siniestro ocurre durante el período de seguro.

regla desgaste:
un siniestro está excluido si el siniestro es causado gradualmente.

regla desocupado:
un siniestro está excluido si
    el bien ha estado desocupado más de 60 días consecutivos
    y el siniestro es causado por cualquiera de los siguientes:
        escape de agua; o
        robo.
```

El sistema lee las condiciones de la sección después de la cabeza de cada regla y
antes de las condiciones propias de la regla. Así, `regla desgaste` significa:
`un siniestro está excluido si el siniestro recae sobre un bien y el bien forma parte
de los edificios y el siniestro ocurre durante el período de seguro y el siniestro es
causado gradualmente`.

- **Las cosas de la cabeza.** En las condiciones de la sección, una expresión `un
  <cosa>` o `una <cosa>` que nombra una cosa de la cabeza de la regla es esa cosa:
  `un siniestro`, arriba, es el siniestro de la cabeza de cada regla. Las demás
  expresiones con `un` o `una` nombran cosas nuevas, que las reglas nombran después con
  `el` o `la`, como `regla desocupado` nombra `el bien`.
- **Hechos.** Un hecho de la sección se convierte en una regla cuyas condiciones son las
  de la sección: `un siniestro es un siniestro de edificios.` significa allí `un
  siniestro es un siniestro de edificios si` las tres condiciones.
- **Las excepciones** (§19.3) de la sección no reciben sus condiciones: se leen en la
  regla que limitan, que ya las tiene.
- El nombre de la sección se registra como el de cualquier sección (§3.1), y la marca
  `sección <nombre> es:` (sin condiciones) termina las condiciones de la sección
  anterior.
- **LE para LPS.** En una ley causal (`cuando … entonces …`) las condiciones de la
  sección van después de las condiciones propias de la ley, para que el suceso que
  dispara la ley siga siendo su único suceso. Una condición de la sección que es un
  suceso o una acción es un error (`section_conditions_event`): daría a cada ley un
  segundo disparador.
- Una condición de la sección que no se puede leer es un error en la sección
  (`section_conditions_unread`), y las reglas se leen sin las condiciones de la
  sección.

Ver, en inglés, `examples/moreExamples/language/wordings/sections.le`.

### 19.3 Excepciones a una regla: `regla … no se aplica si …`

A una exclusión de una póliza le sigue a menudo una excepción: "No obstante, esta
exclusión no se aplica a …". En inglés, los aseguradores llaman a esto *write-back*,
porque devuelve a la cobertura lo que la exclusión había quitado. Una excepción así es
una regla propia que nombra, por su etiqueta (§15.5), la regla que limita, y dice
cuándo esa regla no se aplica:

```le
regla vehiculos_autopropulsados con procedencia la póliza en artículo IV.5,
    confer "Vehículos o máquinas autopropulsados, incluidas sus piezas y equipos.":
un componente de reclamación está excluido si
    el componente de reclamación concierne a un bien
    y el bien es un vehículo autopropulsado.

regla vehiculos_de_servicio con procedencia la póliza en artículo IV.5,
    confer "No obstante, cubrimos los vehículos o máquinas autopropulsados no autorizados para circular por vías públicas":
regla vehiculos_autopropulsados no se aplica si
    no es el caso que el bien está autorizado para circular por vías públicas
    y el bien se usa principalmente para dar servicio al lugar descrito.
```

El sistema añade `y no es el caso que` y las condiciones de la excepción a la regla
que esta nombra. Así, `regla vehiculos_autopropulsados` no da ninguna respuesta para un
bien que no está autorizado para circular por vías públicas y da servicio al lugar.

- **Las cosas de la regla.** Las condiciones de la excepción se leen en la regla que
  limita, así que `el bien` es el bien de esa regla. Una expresión con `un` o `una`
  nombra una cosa nueva, como en cualquier condición.
- **Excepciones a excepciones.** Una excepción puede llevar una etiqueta, y otra
  excepción puede nombrarla. El sistema aplica primero la más interior: las condiciones
  de la excepción interior van dentro de la negación que añade la exterior. Los tres
  niveles de la cláusula de congelación de una póliza de hogar (congelación; salvo que
  se tuvo un cuidado razonable; pero, para un edificio con rociadores, solo cuenta
  cierto cuidado) son tres reglas en
  `examples/moreExamples/language/wordings/writebacks.le`.
- **Una regla que nunca se aplica.** `regla desocupado no se aplica.` (sin condiciones)
  quita la regla: nunca da una respuesta. Así se escribe un suplemento de las
  condiciones particulares que suprime una cláusula.
- **Su significado.** Una excepción dice solo que la regla que nombra no se aplica. No
  hace verdadera ninguna cosa. Cuando una excepción dice "cubrimos …", la cobertura
  sigue viniendo de la regla que la concede, que es lo que la redacción quiere decir
  con "cualquier reclamación cubierta por lo demás".
- **Un hecho con etiqueta** que nombra una excepción se convierte en una regla cuya
  única condición es la negación de la excepción.
- **Errores.** Una excepción que no nombra ninguna regla del programa
  (`exception_unknown_rule`), excepciones que se limitan unas a otras en un ciclo
  (`exception_cycle`) y condiciones que no se pueden leer en la regla que limitan
  (`exception_unread`) son errores en la excepción.
- El sistema registra cada excepción como `le_exception(Regla, Excepción, Inicio, Fin)`
  en la base de conocimiento (§13), para las explicaciones y para el escritor de
  programas.
- **LE para LPS.** Una excepción puede nombrar una ley causal o una regla reactiva con
  etiqueta (`le-for-lps.md` §3.4 de LPS2). Sus condiciones van después de las propias de
  la ley, como `holds(not …)` para un fluente.

Ver, en inglés, `examples/moreExamples/language/wordings/writebacks.le`.

### 19.4 Frases de importes: `hasta`, `menos`, `el que sea menor`

Una cláusula de liquidación dice cómo se calcula un importe, en el orden en que se
calcula: "el coste de reparación o el valor de mercado, el que sea menor, menos la
franquicia, hasta el límite por objeto". Las mismas palabras pueden ser el valor de una
frase:

```le
regla indemnizacion:
la indemnización de una reclamación es
    el coste de reparación del objeto o el valor de mercado del objeto, el que sea menor,
    menos la franquicia,
    hasta el límite por objeto
si la reclamación es por un objeto.
```

| Frase | Significa | El sistema escribe |
|---|---|---|
| `A, hasta L` (o `con un máximo de L`) | A, pero no más de L | `min(A, L)` |
| `A menos D` | la parte de A por encima de D, y 0 cuando D es mayor que A | `max(A - D, 0)` |
| `A o B, el que sea menor` (`lo que sea menor`) | el menor de los dos | `min(A, B)` |
| `A o B, el que sea mayor` (`lo que sea mayor`) | el mayor de los dos | `max(A, B)` |
| `el menor de los siguientes:` (`el mayor de los siguientes:`), un valor por línea | el menor (el mayor) de ellos | `min(A, min(B, C))` |

Cada frase actúa sobre todo lo que va antes de ella, como se lee la póliza. Los valores
son números, constantes (§2.3), funciones (§2.4), variables y aritmética
(`las noches de la estancia * 100, hasta 2000`).

- **Dónde.** En el valor de la cabeza de una regla, de un hecho y de una condición:
  `y P es el valor de mercado del objeto menos la franquicia, hasta el límite por
  objeto`. El valor tiene que ocupar el último hueco de una frase cuyo tipo es un
  importe (`importe`, `cantidad`, `límite`, `franquicia`, `pago`, `prestación` y
  similares), o el hueco después de `es` cuando una variable va delante. En otros
  lugares las palabras conservan su significado corriente.
- **Cuándo se calcula el importe.** En una cabeza o en un hecho, después de las
  condiciones propias de la regla, que nombran lo que el importe usa (`el objeto`,
  arriba). La regla significa entonces `la indemnización de una reclamación es un
  importe AMA si la reclamación es por un objeto y AMA = min(max(min(el coste de
  reparación del objeto, el valor de mercado del objeto) - la franquicia, 0), el límite
  por objeto)` (§7).
- **`menos` nunca da un importe negativo**, porque una franquicia deja el pago en nada,
  no por debajo de nada. Para una diferencia que puede ser negativa se escribe `A - D`.
- **Líneas.** Una frase puede seguir en varias líneas cuando cada línea después de la
  primera empieza por un modificador (`menos`, `hasta`, `el que sea …`).
  `el menor de los siguientes:` toma sus valores de las líneas de debajo, solo en una
  condición, porque un `;` en la cabeza de una regla empieza un añadido (§2.1):
  ```le
      y P es el menor de los siguientes:
          el límite del edificio;
          el coste de reposición de la reclamación; o
          el importe gastado de la reclamación,
          menos la franquicia
  ```
- **LE para LPS.** Las frases son también el valor de una actualización:
  `entonces la reserva que es una reserva se convierte en reserva menos importe`.

Ver, en inglés, `examples/moreExamples/language/wordings/amounts.le`.

### 19.5 Cadenas causales: `; cadena de:`

Una cláusula de cobertura paga un siniestro "causado por" un riesgo; una exclusión
quita un siniestro "causado directa o indirectamente por" un riesgo. Un escenario da
las causas directas, y "directa o indirectamente" es la cadena de ellas. Un añadido de
plantilla (§2.1) dice que una plantilla es la cadena de otra:

```le
las plantillas son:
    *un suceso* es causado directamente por *un suceso*.
    *un suceso* es causado directa o indirectamente por *un suceso*; cadena de: *un suceso* es causado directamente por *un suceso*.
```

El sistema tiene entonces estas dos reglas, que no hay que escribir:

```le
un suceso es causado directa o indirectamente por una causa
    si el suceso es causado directamente por la causa.
un suceso es causado directa o indirectamente por una causa
    si el suceso es causado directamente por un segundo suceso
    y el segundo suceso es causado directa o indirectamente por la causa.
```

- Las dos plantillas tienen dos huecos: primero la cosa, después la causa (o la cosa
  siguiente de la cadena); si no, el sistema da el error `chain_not_binary`.
- Un ciclo en los hechos (a causa b, b causa a) termina: el razonador no vuelve a hacer
  la misma pregunta dentro de sí mismo.
- **"Con independencia de cualquier otra causa."** La cláusula de causalidad
  concurrente de una póliza ("Ese siniestro está excluido con independencia de
  cualquier otra causa o suceso que contribuya a él a la vez o en cualquier orden") no
  necesita ninguna construcción. Una exclusión en Logical English es verdadera cuando
  una causa de la cadena es un riesgo excluido, y las demás causas no pueden hacerla
  falsa. Una póliza sin esa cláusula, bajo la doctrina de la causa próxima eficiente de
  algunas jurisdicciones, necesita lo contrario: una apreciación juzgada (§17.1.5) de
  cuál fue la causa eficiente.
- **LE para LPS.** Solo para plantillas sin tiempo. Una cadena de fluentes o de sucesos
  es una cuestión del orden de los sucesos, que responden las leyes causales de LPS
  (`chain_in_time`).

Ver, en inglés, `examples/moreExamples/language/wordings/chains.le`.

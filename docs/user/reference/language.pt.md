# Resumo da Sintaxe do Português Lógico (LE)

*Tipo: referência · Público: utilizadores, programadores, assistentes (lido por inteiro pelas funcionalidades LLM) · Estado: atual (verificado em 2026-12-20)*

Este documento resume as construções de Logical English (LE) na sua variante
portuguesa, o **Português Lógico**. Uma construção é uma forma de frase ou de secção
da linguagem. A lista é a das construções que `le_grammar.pl`, a parte do software que
lê um documento LE, aceita em português, com as palavras de `i18n/keywords.csv` (as
palavras-chave) e de `i18n/system_templates.csv` (os modelos de sistema). Um programa
declara a linguagem na sua **primeira frase**: `a linguagem alvo é: prolog.`

O Português Lógico tem o estado *piloto* (`i18n/languages.csv`): cobre a linguagem
inteira, e algumas construções ainda não funcionam em português. Cada secção afetada
di-lo no sítio próprio; os casos são os recursos escritos em
inglês, que incluem as bibliotecas e as ontologias (§14, §14.2, §14.6, §17.8) e o carácter `#` como comentário (§10).

As secções deste documento têm os mesmos números que as da referência inglesa,
[language.md](language.md), pelo que uma citação "§" das mensagens do verificador vale
para as duas. Os exemplos em Português Lógico foram verificados pelo sistema; quando
uma secção remete para um exemplo em inglês, di-lo. A
[introdução ao Português Lógico](../tutorials/intro-pt.md) é o tutorial
correspondente.

## Índice
- [Resumo da Sintaxe do Português Lógico (LE)](#resumo-da-sintaxe-do-português-lógico-le)
  - [Índice](#índice)
  - [1. Secções do documento](#1-secções-do-documento)
  - [2. Modelos](#2-modelos)
    - [2.1 Adições a modelos (depois de `;`)](#21-adições-a-modelos-depois-de-)
      - [2.1.1 `; oposto: <modelo>`](#211--oposto-modelo)
      - [2.1.2 `; sinónimo: <modelo>`](#212--sinónimo-modelo)
      - [2.1.3 `; preposicional`](#213--preposicional)
      - [2.1.4 `; assumível`](#214--assumível)
      - [2.1.5 `; indefinido`](#215--indefinido)
      - [2.1.6 `; julgado`](#216--julgado)
      - [2.1.7 `; memorável`](#217--memorável)
      - [2.1.8 `; um valor`](#218--um-valor)
      - [2.1.9 `; via serviço <nome>`](#219--via-serviço-nome)
      - [2.1.10 `; imagem "<endereço>"`](#2110--imagem-endereço)
      - [2.1.11 `; <valor> por omissão`](#2111--valor-por-omissão)
      - [2.1.12 `; conhecido como <nome>`](#2112--conhecido-como-nome)
    - [2.2 Modelos preposicionais](#22-modelos-preposicionais)
    - [2.3 Constantes com nome: `as constantes são:`](#23-constantes-com-nome-as-constantes-são)
    - [2.4 Funções: `as funções são:`](#24-funções-as-funções-são)
    - [2.5 Modelos memoráveis: `; memorável`](#25-modelos-memoráveis--memorável)
  - [3. Regras e factos](#3-regras-e-factos)
    - [3.1 Secções de regras](#31-secções-de-regras)
    - [3.2 Corpos de consultas](#32-corpos-de-consultas)
    - [3.3 Restrições de integridade: `não pode ser verdade que …`](#33-restrições-de-integridade-não-pode-ser-verdade-que-)
  - [4. Operadores lógicos](#4-operadores-lógicos)
  - [5. Agregações](#5-agregações)
  - [6. Variáveis e constantes](#6-variáveis-e-constantes)
    - [6.0 Frases definidas: retoma ou constante global](#60-frases-definidas-retoma-ou-constante-global)
    - [6.1 Nomes e tipos de variáveis](#61-nomes-e-tipos-de-variáveis)
    - [6.2 Verificação de tipos](#62-verificação-de-tipos)
    - [6.3 Uma variável num facto: "cada", não "um certo"](#63-uma-variável-num-facto-cada-não-um-certo)
  - [7. Aritmética e comparações](#7-aritmética-e-comparações)
    - [7.1 Datas e comparações de datas](#71-datas-e-comparações-de-datas)
  - [8. Taxonomia (ontologia)](#8-taxonomia-ontologia)
  - [9. Palavras ignoráveis](#9-palavras-ignoráveis)
  - [10. Comentários](#10-comentários)
  - [11. Meta-modelos](#11-meta-modelos)
  - [12. Testes e expectativas](#12-testes-e-expectativas)
  - [13. Predicados de sistema](#13-predicados-de-sistema)
  - [14. Recursos incluídos](#14-recursos-incluídos)
    - [14.1 Recursos Prolog (`.pl`)](#141-recursos-prolog-pl)
    - [14.2 Bibliotecas incluídas (`lib/`)](#142-bibliotecas-incluídas-lib)
    - [14.3 Cenários de outros ficheiros (`inclui estes cenários:`)](#143-cenários-de-outros-ficheiros-inclui-estes-cenários)
    - [14.4 Três maneiras de usar o texto de outro ficheiro](#144-três-maneiras-de-usar-o-texto-de-outro-ficheiro)
    - [14.5 O contexto dos factos: `o contexto dos factos inclui estes recursos:`](#145-o-contexto-dos-factos-o-contexto-dos-factos-inclui-estes-recursos)
    - [14.6 Ontologias publicadas (`examples/ontologies/`)](#146-ontologias-publicadas-examplesontologies)
  - [15. Extensões LE](#15-extensões-le)
    - [15.1 Regras `apenas se` (condições necessárias)](#151-regras-apenas-se-condições-necessárias)
    - [15.2 Orações relativas com `qual` **[requer le_extensions.pl]**](#152-orações-relativas-com-qual-requer-le_extensionspl)
    - [15.3 `a menos que` dentro das condições **[requer le_extensions.pl]**](#153-a-menos-que-dentro-das-condições-requer-le_extensionspl)
    - [15.4 Alternativas agrupadas: `uma das seguintes:` / `alguma das seguintes:` / `pelo menos uma das seguintes:` / `todas as seguintes:` **[requer le_extensions.pl]**](#154-alternativas-agrupadas-uma-das-seguintes--alguma-das-seguintes--pelo-menos-uma-das-seguintes--todas-as-seguintes-requer-le_extensionspl)
    - [15.5 Rótulos de regras e proveniência **[a numeração requer le_extensions.pl]**](#155-rótulos-de-regras-e-proveniência-a-numeração-requer-le_extensionspl)
    - [15.6 Objetivos Prolog embutidos](#156-objetivos-prolog-embutidos)
    - [15.7 Encadeamento preposicional **[requer le_extensions.pl]**](#157-encadeamento-preposicional-requer-le_extensionspl)
  - [16. Humanizar o LE](#16-humanizar-o-le)
  - [17. Construções para decisões regulatórias](#17-construções-para-decisões-regulatórias)
    - [17.1 Complementos de proveniência e modelos julgados](#171-complementos-de-proveniência-e-modelos-julgados)
      - [17.1.1 Complementos depois de um facto: `de acordo com`, `conforme consta em`, `porque`, `confira`](#1711-complementos-depois-de-um-facto-de-acordo-com-conforme-consta-em-porque-confira)
      - [17.1.2 O documento por omissão de um cenário: `cenário <nome> é, conforme consta em <documento>:`](#1712-o-documento-por-omissão-de-um-cenário-cenário-nome-é-conforme-consta-em-documento)
      - [17.1.3 Proveniência obrigatória: `os factos do cenário exigem proveniência.`](#1713-proveniência-obrigatória-os-factos-do-cenário-exigem-proveniência)
      - [17.1.4 Onde está um documento: `está publicado em` e `o texto de … está em`](#1714-onde-está-um-documento-está-publicado-em-e-o-texto-de--está-em)
      - [17.1.5 Modelos julgados: `<modelo>; julgado.`](#1715-modelos-julgados-modelo-julgado)
      - [17.1.6 Os valores que as regras testam num lugar](#1716-os-valores-que-as-regras-testam-num-lugar)
    - [17.2 Cascatas `caso contrário`](#172-cascatas-caso-contrário)
    - [17.3 Tabelas de decisão](#173-tabelas-de-decisão)
    - [17.4 O esqueleto de decisão: aplicabilidade, questão, remédio](#174-o-esqueleto-de-decisão-aplicabilidade-questão-remédio)
    - [17.5 Prova restrita a uma fonte: `de acordo com` numa regra](#175-prova-restrita-a-uma-fonte-de-acordo-com-numa-regra)
    - [17.6 Serviços e predicados semânticos sobre texto](#176-serviços-e-predicados-semânticos-sobre-texto)
    - [17.7 Consultas de inversão: que alteração mínima inverte o resultado](#177-consultas-de-inversão-que-alteração-mínima-inverte-o-resultado)
    - [17.8 Fatores e precedentes: um padrão, não sintaxe](#178-fatores-e-precedentes-um-padrão-não-sintaxe)
    - [17.9 Factos a partir de um documento](#179-factos-a-partir-de-um-documento)
    - [17.10 Vistas: como um ecrã mostra um programa](#1710-vistas-como-um-ecrã-mostra-um-programa)
    - [17.11 Pesquisas de casos: todos os casos, e propriedades](#1711-pesquisas-de-casos-todos-os-casos-e-propriedades)
  - [18. Construções das redações de apólices e de leis](#18-construções-das-redações-de-apólices-e-de-leis)
    - [18.1 Listas de valores: `qualquer dos seguintes:`](#181-listas-de-valores-qualquer-dos-seguintes)
    - [18.2 Condições de uma secção: `secção … aplica-se quando:`](#182-condições-de-uma-secção-secção--aplica-se-quando)
    - [18.3 Ressalvas: `regra … não se aplica se …`](#183-ressalvas-regra--não-se-aplica-se-)
    - [18.4 Expressões de montantes: `até`, `menos`, `o que for menor`](#184-expressões-de-montantes-até-menos-o-que-for-menor)
    - [18.5 Cadeias causais: `; cadeia de:`](#185-cadeias-causais--cadeia-de)

## 1. Secções do documento
Um programa escreve-se em secções. O cabeçalho de cada secção diz como o sistema lê
as frases que se lhe seguem, e termina com dois pontos `:`.

- **Recursos incluídos:** `a base de conhecimento <nome> inclui estes recursos:` ou
  `o contrato <nome> inclui estes recursos:`. Traz para o programa outros ficheiros
  LE, indicados por um caminho ou por um endereço na Internet (URL). Escreve-se antes
  do cabeçalho principal da base de conhecimento (§14).
- **Contexto dos factos:** `o contexto dos factos inclui estes recursos:`. Nomeia os
  programas que o sistema usa apenas para ler factos de um texto (§14.5).
- **Cenários incluídos:** `a base de conhecimento <nome> inclui estes cenários:`.
  Traz os cenários e as consultas de outros ficheiros LE, com as respetivas regras
  (§14.3). Escreve-se antes do cabeçalho principal da base de conhecimento.
- **Base de conhecimento:** `a base de conhecimento <nome> inclui:` ou
  `o contrato <nome> estabelece que:`.
- **Cenário:** `cenário <nome> é:`. Enuncia os factos de um caso, em geral um caso que
  testa o programa.
  - Um cenário pode conter expectativas:
    `<NomeDaConsulta> espera respostas [<lista de textos>] e desconhecidos [<lista de textos>].`
    A palavra `respostas` pode omitir-se. Com `e quaisquer desconhecidos`, o teste
    verifica só as respostas (§12).
- **Consulta:** `consulta <nome> é:`. Diz o que o programa tem de tentar provar. O
  corpo de uma consulta é uma **condição completa, igual ao corpo de uma regra**, e
  não necessariamente uma só frase: pode ligar condições com `e`, `ou`, a negação
  (`não é o caso que …`) e `para todos os casos em que …` (§3.2).
- **Ontologia:** `a ontologia é:`. Diz que tipos de coisa são tipos de outras coisas.
- **Modelos:** `os predicados são:` ou `os modelos são:`. Dá os padrões de frase do
  programa (§2).
- **Constantes:** `as constantes são:`. Dá valores com nome, um por linha:
  `a taxa é 5.` (§2.3).
- **Funções:** `as funções são:`. Dá modelos da forma `... é *um valor*`, cujo valor
  se pode escrever sem o último lugar (§2.4).
- **Bases (alvo lps):** o LPS (*Logic Production System*) é o sistema irmão para
  regras sobre o tempo e a mudança. `a base de conhecimento <nome> estende <base>, <base>.`
  traz os modelos, as leis e as restrições das bases, sem a sua instância
  (`le_lps_surface.md` §1.1).
- **Dinâmica:** `os fluentes são:`, `os eventos são:` ou `as ações são:`. Estas
  secções servem o raciocínio sobre o tempo. No alvo lps, uma frase só precisa de
  tempos onde relaciona dois momentos. A regra reativa
  `se há um incêndio em um primeiro momento então o incêndio é combatido do primeiro momento até um segundo momento.`
  relaciona dois; uma lei causal como
  `quando o incêndio é extinto então não é o caso que há um incêndio.` dispensa-os
  (`/lps2/examples/pt/incendio.le`, `le_lps_surface.md` §3.1).
- **Meta:** `a linguagem alvo é: prolog.` Esta linha é a primeira frase do programa:
  declara a linguagem do programa e é necessária para que o sistema produza Prolog.

## 2. Modelos
Um **modelo** é um padrão de frase: diz como se escreve um tipo de frase. Em lógica,
um modelo declara um **predicado**, ou seja, uma relação com nome, que o programa
Prolog produzido a partir do Português Lógico usa.

**Forma.** Um modelo é uma sequência de palavras e de **lugares**. Um lugar é uma
expressão entre asteriscos, como `*uma pessoa*`, e representa uma coisa.
- **Lugar, argumento, parâmetro.** Este documento diz *lugar*. Em lógica e em Prolog,
  a mesma coisa é um **argumento** do predicado; outros documentos dizem também
  *parâmetro*. As três palavras têm aqui o mesmo significado.
- **A ordem dos lugares.** Os lugares numeram-se da esquerda para a direita: o
  primeiro lugar é o primeiro argumento do predicado, e assim por diante. O número de
  lugares é a aridade do predicado. `*uma pessoa* é amiga de *uma outra pessoa*` tem
  dois lugares, e o seu predicado tem dois argumentos.
- **O tipo de um lugar.** O **substantivo principal** da expressão entre asteriscos é
  o tipo do lugar (`pessoa`). A §6 explica como o sistema separa nomes e tipos.
- **Um modelo sem lugares** é uma frase fixa, como `a energia está ligada`. Em lógica,
  é uma proposição.
- **A palavra `se`** não pode fazer parte de um modelo, nem como pronome de um verbo
  (`chama-se`): é a palavra das regras, e o sistema corta o modelo nesse ponto (erro
  `reserved_word_in_template`). Escreva, por exemplo, `*uma coisa* tem o nome *um nome*`.

**Uma frase que corresponde a um modelo.** Uma frase corresponde a um modelo quando
tem as mesmas palavras e alguma coisa em cada lugar. Em cada lugar, a frase tem um
**valor** (uma constante, como `alice` ou `12570`) ou uma **variável** (como
`uma pessoa` ou `a pessoa`). Quando uma frase tem um valor num lugar, diz-se que o
valor **preenche** o lugar. Quando uma prova encontra o valor de uma variável, os
lógicos dizem que a prova **liga** ou **instancia** a variável.
- **O alcance de uma variável.** A mesma variável escrita duas vezes numa frase, ou
  numa consulta, designa a mesma coisa.
  - `qual pessoa é o pai de qual pessoa` só corresponde a uma pessoa que é pai de si
    própria.
  - `qual pessoa é o pai de qual outra pessoa` fala de duas pessoas.

### 2.1 Adições a modelos (depois de `;`)
Depois de um modelo podem escrever-se uma ou mais **adições**. Cada adição começa por
`;` e vem antes do ponto final do modelo:
```le
os modelos são:
    *um dano* é acidental; julgado.
    *um pagamento* é relativo a *um sinistro*; sinónimo: *um pagamento* cobre *um sinistro*.
```
Uma adição muda a forma como o sistema lê ou resolve as frases do modelo. A tabela
lista todas as adições, cada uma com a sua subsecção.

| Adição | Sinónimos | Em resumo | Secção |
|---|---|---|---|
| `; oposto: <modelo>` | | Um segundo modelo para a afirmação contrária. | [2.1.1](#211--oposto-modelo) |
| `; sinónimo: <modelo>` | `; sinônimo:` | Uma segunda redação da mesma relação. | [2.1.2](#212--sinónimo-modelo) |
| `; preposicional` | `; composto`, `; composta` | Um modelo de dois lugares que pode estender a condição anterior. | [2.1.3](#213--preposicional) |
| `; assumível` | `; desconhecido`, `; desconhecida`, `; assumido`, `; assumida` | Uma frase que o programa não prova pode ser assumida. | [2.1.4](#214--assumível) |
| `; indefinido` | `; indefinida`, `; elemento de cenário` | As frases vêm só dos cenários. | [2.1.5](#215--indefinido) |
| `; julgado` | `; julgada`, `; avaliativo`, `; avaliativa` | Uma pessoa decide as frases; as regras não as calculam. | [2.1.6](#216--julgado) |
| `; memorável` | `; memorizável`, `; memorizado`, `; memorizada` | As respostas ficam guardadas e voltam a ser usadas durante uma consulta. | [2.1.7](#217--memorável) |
| `; um valor` | `; valor único` | O último lugar tem um só valor para cada escolha dos outros lugares. | [2.1.8](#218--um-valor) |
| `; via serviço <nome>` | `; através do serviço <nome>` | Um serviço dá as respostas quando a consulta corre. | [2.1.9](#219--via-serviço-nome) |
| `; imagem "<endereço>"` | | Uma imagem para a frase na Bento Box. | [2.1.10](#2110--imagem-endereço) |
| `; <valor> por omissão` | `por defeito`, `por padrão` | Só no alvo lps: o valor do último lugar quando nenhum facto o dá. | [2.1.11](#2111--valor-por-omissão) |
| `; conhecido como <nome>` | | Só no alvo lps: o nome do predicado. | [2.1.12](#2112--conhecido-como-nome) |

**Combinações.** Um modelo pode ter várias adições, por qualquer ordem, com dois
limites:
- `; assumível`, `; indefinido` e `; julgado` excluem-se mutuamente. Quando um modelo
  tem mais do que uma das três, só a última conta.
- Um modelo com `; sinónimo:` não pode ter outras adições (§2.1.2).

As palavras das adições são as da linguagem do programa; `i18n/keywords.csv` dá todas
as formas. As adições que são adjetivos aceitam a forma masculina e a feminina
(`desconhecido`, `desconhecida`), para concordarem com a frase do modelo.

#### 2.1.1 `; oposto: <modelo>`
**Forma.** `<modelo>; oposto: <segundo modelo>`. O segundo modelo tem os mesmos
lugares que o primeiro, pela mesma ordem.

**Significado.** O segundo modelo é a redação da afirmação contrária. Uma regra pode
concluir a forma oposta, e uma explicação pode mostrá-la. Em lógica, a forma oposta é
um **predicado à parte**, e não a negação do primeiro: o sistema não prova uma forma a
partir da outra.

**Uso como condição.** Como condição, a forma oposta pergunta pelo predicado à parte,
que só uma regra que conclua a forma oposta consegue provar (por exemplo, uma regra
`apenas se`, §15.1). Para testar que a primeira forma não se verifica, escreva
`não é o caso que` antes dela.

**Verificações.** O verificador dá o aviso `opposite_as_condition` quando uma condição
usa uma forma oposta que nada conclui.

**Exemplo.**
```le
*um requerente* tem outro rendimento; oposto: *um requerente* não tem outro rendimento.
```
A condição `o requerente não tem outro rendimento` só se verifica quando uma regra a
conclui. A condição `não é o caso que o requerente tem outro rendimento` verifica-se
quando o programa não consegue provar `o requerente tem outro rendimento`.

#### 2.1.2 `; sinónimo: <modelo>`
**Forma.** `<modelo>; sinónimo: <segundo modelo>` (também `sinônimo`). Um modelo pode
ter várias adições `; sinónimo:` seguidas.

**Significado.** O segundo modelo é **outra maneira de dizer o mesmo**: os dois modelos
declaram o **mesmo predicado**. Um facto, a cabeça de uma regra, uma condição e uma
consulta podem usar qualquer das formas. Os lugares dos dois modelos correspondem-se
**pela ordem** (o primeiro ao primeiro, e assim por diante), pelo que as duas formas
têm de ter os lugares pela mesma ordem.

**Apresentação.** Por omissão, o sistema mostra a primeira forma escrita. Uma
explicação mostra cada passo na forma da regra ou do facto que o prova, e uma consulta
mostra as respostas na forma que ela própria usa.

**Verificações.** Um modelo com sinónimo **não pode ter outras adições** (`oposto`,
`preposicional`, `assumível`, `indefinido`); o sistema assinala-o com o erro
`synonym_with_other_additions`.

**Exemplo.**
```le
*um pagamento* é relativo a *um sinistro*; sinónimo: *um pagamento* cobre *um sinistro*.
```
O facto `p1 cobre s1` é o mesmo facto que `p1 é relativo a s1`.

#### 2.1.3 `; preposicional`
**Forma.** `<modelo>; preposicional` (também `; composto` e `; composta`). O modelo
tem exatamente dois lugares, e a sua primeira palavra é um lugar.

**Significado.** Uma frase do modelo pode estender a condição anterior sem o seu
primeiro lugar. A §2.2 dá a descrição completa.

#### 2.1.4 `; assumível`
**Forma.** `<modelo>; assumível`. Os sinónimos são `; desconhecido`, `; desconhecida`,
`; assumido` e `; assumida`.

**Significado.** Quando o programa não consegue provar uma frase deste modelo, a
resposta pode assentar na **suposição** de que a frase é verdadeira. A resposta lista
então a frase entre os seus **desconhecidos**: um desconhecido é uma frase que tem de
ser verdadeira para que a resposta o seja. Em lógica, uma frase assim é um
**abdutível**, e este raciocínio é a programação em lógica abdutiva.
- Quando os factos e as regras provam a frase, ela não é também um desconhecido.
- As restrições de integridade limitam as suposições (§3.3).

**Negação.** `não é o caso que` antes de uma frase assumível só se verifica como
suposição, quando nenhum facto diz se a frase é verdadeira. A resposta lista então a
frase como falsa entre os seus desconhecidos: é uma resposta sob a condição de a frase
ser falsa. O mesmo vale quando a frase se prova por regras que precisam de uma
suposição:
1. Se os factos e as regras provam a frase sem suposições, a negação é falsa.
2. Se nenhuma regra prova a frase, nem com suposições, a negação é verdadeira.
3. Nos outros casos, a negação é verdadeira sob a condição de falharem todas as
   maneiras de provar a frase: para cada uma, a resposta assume que uma das suas
   suposições é falsa.
4. A negação vê o que a sua resposta já assumiu nas condições anteriores. Uma maneira
   de provar a frase que precise do contrário dessas suposições não conta: por
   exemplo, dois valores de um modelo `; um valor` (§2.1.8), ou uma frase que a
   resposta assume falsa. Uma maneira cujas suposições a resposta já faz prova a
   frase, e a negação é falsa.

Por exemplo, uma posição residual de uma pauta aplica-se se nenhuma outra posição se
aplicar. Se outra posição só se aplica quando o uso principal do bem é doméstico, a
posição residual aplica-se sob a condição de o uso principal não ser doméstico. Uma
consulta dá assim uma resposta por cada decisão possível (§17.1.5).

**Verificações.** O verificador dá o aviso `negated_unknown` para uma frase assumível
depois de `não é o caso que`.

**Exemplo.**
```le
os modelos são:
    *uma pessoa* paga imposto em *um país*.
    *uma pessoa* é residente em *um país*; assumível.

a base de conhecimento imposto inclui:
    uma pessoa paga imposto em um país se a pessoa é residente em o país.
```
Num cenário sem factos sobre a residência de bob, a consulta `bob paga imposto em França`
responde `bob paga imposto em França` com o desconhecido `bob é residente em França`.

#### 2.1.5 `; indefinido`
**Forma.** `<modelo>; indefinido`. Os sinónimos são `; indefinida` e
`; elemento de cenário`.

**Significado.** As frases deste modelo vêm só dos **cenários**: descrevem um caso. A
base de conhecimento não tem factos nem regras para elas. Em lógica, o predicado é uma
entrada (um predicado aberto) do programa. A prova faz-se como de costume: uma frase
que nenhum cenário enuncia é falsa.

**Verificações.** O verificador muda as suas verificações do modelo em dois pontos:
- **não** dá o aviso `undefined_predicate`, embora a base de conhecimento não tenha
  regras nem factos do modelo;
- dá o aviso `defined_scenario_element` quando a base de conhecimento tem um facto do
  modelo, ou uma regra que o conclui.

**Exemplo.** `*uma pessoa* passou no teste; indefinido.`

#### 2.1.6 `; julgado`
**Forma.** `<modelo>; julgado`. Os sinónimos são `; julgada`, `; avaliativo` e
`; avaliativa`.

**Significado.** Uma pessoa **decide** as frases deste modelo; as regras não as
calculam. Uma frase de um modelo julgado é um **juízo**. Os juristas falam de uma
questão de *textura aberta*. Num modelo com dois ou mais lugares, o **último lugar
guarda a decisão**, e os outros dizem sobre o que é a decisão. Em lógica, um modelo
julgado é um modelo assumível com uma restrição de integridade: uma decisão por cada
combinação de valores dos outros lugares.

**Verificações.** Uma regra que conclui um modelo julgado é um erro
(`judged_with_rules`). Um juízo num cenário sem `de acordo com` nem `porque` dá o aviso
`judgment_without_provenance`.

A §17.1.5 dá a descrição completa e um exemplo.

#### 2.1.7 `; memorável`
**Forma.** `<modelo>; memorável`. Os sinónimos são `; memorizável`, `; memorizado` e
`; memorizada`.

**Significado.** Durante uma consulta, o sistema calcula uma só vez as respostas a cada
pergunta distinta do modelo e volta a usá-las. Em programação em lógica, o método
chama-se *tabling* ou memoização. A §2.5 dá a descrição completa.

#### 2.1.8 `; um valor`
**Forma.** `<modelo>; um valor`. O sinónimo é `; valor único`.

**Significado.** O **último lugar do modelo tem um só valor** para cada escolha de
valores nos outros lugares; em lógica, é uma dependência funcional. Duas partes do
sistema leem esta adição:
- **A pesquisa de casos** (§17.11) toma dois factos do modelo sobre as mesmas coisas
  por um só, pelo que um caso nunca precisa de uma pessoa com dois rendimentos.
- **Um modelo assumível** (§2.1.4) com esta adição não é assumido com um valor novo
  quando os factos e as regras já provam um valor para as mesmas coisas, e uma resposta
  nunca assume dois valores para as mesmas coisas. Assim,
  `o rendimento de *uma pessoa* é *um montante*; um valor; assumível.` só assume um
  rendimento para uma pessoa cujo rendimento o programa não prova.

Nos outros casos, as consultas dão as mesmas respostas com e sem a adição. Um cenário
que enuncie dois valores continua a ter os dois.

**Exemplo.** `o rendimento de *uma pessoa* é *um montante*; um valor.` Uma pessoa tem
um rendimento.

O tradutor de Rune, a linguagem do *Common Domain Model* (um projeto FINOS), marca com
`; one value` cada atributo que em Rune só tem um valor.

#### 2.1.9 `; via serviço <nome>`
**Forma.** `<modelo>; via serviço <nome>` (também `; através do serviço <nome>`).
`<nome>` é o nome de um serviço que o programa declara.

**Significado.** Quando uma consulta corre, o serviço dá as respostas às frases do
modelo; as regras não as calculam. A §17.6 descreve os serviços.

#### 2.1.10 `; imagem "<endereço>"`
**Forma.** `; imagem "<endereço>"` depois de um modelo sem lugares, ou de um facto de
cenário sem variáveis, antes do ponto final. `<endereço>` é um endereço completo entre
aspas, começado por `http://` ou `https://`.

**Significado.** A **Bento Box** mostra a imagem no sítio da frase. A Bento Box é a
apresentação, no editor, de uma explicação como caixas dentro de caixas (§12 da
[introdução ao LE](../tutorials/intro-to-le/intro-to-le.md#12-bento-box-an-explanation-as-boxes-in-boxes),
em inglês). A imagem não muda as respostas.
- **Num facto de cenário,** a imagem é desse facto:
  `bloco um é um bloco da grelha; imagem "https://…/tambor.png".`
- **Num modelo sem lugares,** a imagem é dessa frase, em todos os sítios onde nenhum
  facto tem imagem própria: `a energia está ligada; imagem "https://…/ficha.png".`

**Verificações.** O verificador avisa de uma imagem num facto com variáveis
(`image_nonground`), numa regra (`image_on_rule`) e num modelo com lugares
(`image_template_vars`), e de um endereço que não é completo (`image_bad_url`). Em
todos estes casos, o sistema ignora a imagem.

Ver `examples/moreExamples/domains/other/sequencer.le` (em inglês).

#### 2.1.11 `; <valor> por omissão`
**Forma.** `<modelo>; <valor> por omissão` (também `por defeito` e `por padrão`),
depois do modelo de um **fluente**, num programa para o **alvo lps**. Um fluente é um
facto que pode mudar com o tempo.

**Significado.** `<valor>` é o valor do último lugar do modelo quando nenhum facto dá
um valor: `o saldo de *uma conta* é *um montante*; 0 por omissão`. A documentação do
LPS descreve-o (`le_lps_surface.md` §2).

**Verificações.** O sistema assinala um valor por omissão num modelo que não é um
fluente do alvo lps (`default_not_lps`).

#### 2.1.12 `; conhecido como <nome>`
**Forma.** `<modelo>; conhecido como <nome>`, num programa para o **alvo lps**.

**Significado.** `<nome>` é o nome do predicado no programa que o sistema produz para o
LPS; sem esta adição, o nome faz-se com as palavras do modelo. Exemplo:
`há um incêndio; conhecido como fire.` (`/lps2/examples/pt/incendio.le`). A
documentação do LPS descreve-o (`le-for-lps.md` §2). Fora do alvo lps, o verificador
assinala a adição (`known_as_not_lps`).

### 2.2 Modelos preposicionais
Um modelo preposicional relaciona duas coisas e **começa por uma delas**, pelo que pode
estender a condição anterior. Numa cadeia destes modelos, o primeiro argumento pode
omitir-se: o sistema preenche-o com a variável de tipo compatível da condição anterior.
- **Declaração:**
  ```le
  *um pagamento* ao abrigo de *uma apólice*; preposicional.
  ```
- **Restrições:** o modelo tem exatamente dois lugares `*variável*`, e a sua primeira
  palavra é um lugar. O sistema assinala um modelo que não cumpre estas regras com
  `prepositional_arity` ou `prepositional_first_arg`.
- **Uso encadeado** (sem o primeiro argumento; o encadeamento requer
  `le_extensions.pl`, §15.7):
  ```le
  faremos um pagamento ao abrigo de esta apólice relativo a um sinistro
  ```
  O sistema expande este texto na conjunção
  ```le
  faremos um pagamento
  e o pagamento ao abrigo de esta apólice
  e o pagamento relativo a um sinistro
  ```
  Cada modelo preposicional torna-se uma **condição adicional** da regra, quer a
  cadeia esteja na cabeça da regra, quer nas condições.
- **Uso isolado** também é possível: com o primeiro argumento escrito
  (`o pagamento ao abrigo de esta apólice`), a frase corresponde diretamente ao modelo.

Ver `examples/pt/dobragem.le`.

### 2.3 Constantes com nome: `as constantes são:`
Esta secção dá valores com nome, um por linha, na forma `<nome> é <valor>.`:
```le
as constantes são:
    o limite isento é 12570.
```
O nome passa a valer pelo valor em cada regra, cenário ou consulta que o use:
```le
uma pessoa paga imposto
    se a pessoa aufere um rendimento
    e o rendimento > o limite isento.
```
Uma explicação mostra o valor como razão.

Cada linha declara o modelo `o valor de <nome> é *um <tipo>*` e enuncia o único facto
desse modelo. O tipo é `number`, `text` ou `thing`, conforme a forma do valor: a linha
acima declara `o valor de o limite isento é *um número*` e enuncia
`o valor de o limite isento é 12570`. Por isso, também se pode pôr o valor numa
variável: `o valor de o limite isento é um limite L`. O nome pode também escrever-se
numa expressão aritmética, como em
`o montante = (R - o limite isento) * 0,2` (a §2.4 diz como o sistema lê os
operandos).

Uma variável de uma regra é mais forte do que uma constante com o mesmo nome. Neste
programa, `o coelho` na regra é o coelho que `Um coelho` introduz, e não `jonas`:
```le
as constantes são:
    o coelho é jonas.

a base de conhecimento coelhos inclui:
    Um coelho é feliz se o coelho tem coelhinhos.
```
O nome só tem o significado da constante numa regra que não introduz uma variável com
esse nome, por exemplo `uma criatura está contente se o coelho tem coelhinhos.`

O tipo do valor vem do valor tal como está escrito: um número, um texto ou um nome.
Quando o próprio nome contém a palavra `é`, o valor é o que vem depois do último `é`.
O verificador assinala uma constante que nada usa (`unused_constant`). `le_writer.pl`,
a parte do software que volta a escrever um programa LE, escreve a secção a partir do
item `constant(F, Nome, Valor)`.

Uma constante é o caso particular de uma **função** (§2.4) cujo valor está escrito, e
não calculado. Um valor que as regras calculam pede a secção das funções.

### 2.4 Funções: `as funções são:`
Uma **função** é um modelo comum da forma `... é *um valor*`. O seu último lugar,
depois da palavra `é`, é o valor que a função dá. A função declara-se numa secção
própria:
```le
as funções são:
    o preço de uma caneca com capacidade *um número* ml é *um montante*.
```
Uma vez declarada a função, a frase pode escrever-se **sem o último lugar** em
qualquer sítio onde se espere um valor. As duas condições

```le
    e o preço de uma caneca com capacidade a capacidade ml é um preço
    e o preço > 10
```

passam a poder escrever-se como uma só:

```le
    e o preço de uma caneca com capacidade a capacidade ml > 10
```

Nada mais muda: a frase completa continua a funcionar. Uma regra ou um facto comum
define a função
(`o preço de uma caneca com capacidade um número ml é um montante se o montante = o número / 10.`).
Uma função pode também ser uma relação com **várias respostas**; nesse caso, cada frase
que a usa tem também várias respostas. Quando uma frase usa duas vezes a mesma função
da mesma maneira, o sistema faz a pergunta **uma só vez**, e a repetição não
multiplica as respostas.

Uma função sem lugar próprio é um valor com nome, por exemplo
`a nossa apólice é *uma apólice*`, usada como `a nossa apólice`
(`uma pessoa está protegida se a nossa apólice cobre roubo.`). Substitui a adição
`; define global`, que o sistema deixou de ter. Um valor escrito é uma constante
(§2.3); um valor que as regras calculam é uma função. O nome de uma função são as
palavras da sua frase, e não um nome inventado à parte. Quando um programa ainda traz
`; define global`, o sistema assinala-o nessa linha (`defines_global_removed`).

Pontos a saber:

- **Onde se escreve.** Em qualquer sítio onde se espere um valor: uma comparação, um
  `é`, um lugar de outro modelo, ou o valor da cabeça de uma regra. Um facto cujo
  valor é o de uma função é uma regra.
- **Aritmética.** A função pode ser um operando de uma expressão aritmética (um
  operando é um valor sobre o qual operam `+`, `-`, `*`, `/` ou `mod`), como na maior
  parte das linguagens de programação:
  `o total = o preço de uma caneca com capacidade 200 ml + 5`. Uma constante (§2.3)
  escreve-se da mesma maneira. Valem estas regras:
  - O operando são todas as palavras e números até ao operador seguinte, pelo que a
    função se aplica primeiro: `o dobro de o preço da caneca + a taxa` é o dobro do
    preço, mais a taxa.
  - Para dar à função um valor calculado, ponha o valor entre parênteses:
    `o dobro de (a taxa + 1) - 1`.
  - Uma função pode ser o valor de um lugar de outra função:
    `o dobro de o preço de uma caneca com capacidade 200 ml`.
  - Uma variável da regra é mais forte do que uma constante ou uma função com o mesmo
    nome, como na §2.3.
  - O nome de uma variável numa expressão aritmética continua a ter de ser um
    identificador (§7).
- **Nada pode seguir-se à frase quando a frase continua com `é`.**
  `o preço da caneca > 10` está correto, e `a etiqueta é a nossa moeda` também. Mas
  `o preço da caneca está em [10, 20]` não está: a frase da função corresponde desde o
  início e lê `em [10, 20]` como o seu valor. Nestas formas (`está em`, `é igual a`,
  `é um`, ou um modelo que começa pelo lugar a preencher), ponha o valor numa variável
  numa condição própria.
- **A condição vem antes.** O sistema põe a pergunta que pede o valor à função antes
  da condição que usa esse valor, para que uma comparação possa funcionar.
- **O sistema verifica a forma.** O verificador assinala uma linha da secção que não
  tem a forma `... é *um valor*` (`function_not_is_form`). Essa linha continua a ser um
  modelo comum.
- **LPS.** A mesma secção, com o mesmo significado, existe com
  `a linguagem alvo é: lps.`. Um fluente, um evento ou uma ação mantém a sua secção de
  declaração, que lhe dá o papel em LPS, pelo que o valor de um fluente continua a
  escrever-se por inteiro.
- **O escritor de LE** volta a escrever a secção a partir do item `function(F, Texto)`.
  Quando o programa usa um valor depois de as suas entradas serem conhecidas, o
  escritor usa a forma curta, que é também a forma que os tradutores de outros
  sistemas produzem.

O exemplo trabalhado, em inglês, é
`examples/moreExamples/language/templates/functions.le`.

### 2.5 Modelos memoráveis: `; memorável`
Uma consulta a um programa grande prova muitas vezes a mesma coisa: várias regras, ou
vários casos de uma regra, chegam à mesma condição com os mesmos valores. A explicação
mostra depois essa repetição, juntando as partes repetidas. A adição `; memorável`
evita o próprio trabalho repetido, nos modelos escolhidos:
```le
os modelos são:
    *um antepassado* é antepassado de *uma pessoa*; memorável.
```
- **O que o sistema guarda.** Da primeira vez que uma consulta faz uma pergunta ao
  modelo, o sistema calcula **todas** as respostas a essa pergunta, cada uma com os
  seus desconhecidos e a sua explicação. Uma pergunta posterior igual, a menos dos
  nomes das variáveis, responde-se com o que ficou guardado: por exemplo,
  `qual antepassado é antepassado de Leonor` outra vez. Já `Pedro é antepassado de Leonor`
  é outra pergunta. O sistema reconhece uma pergunta já respondida por um código curto,
  calculado a partir da forma da pergunta.
- **Só as perguntas completas são reutilizadas.** O sistema guarda uma pergunta
  quando calculou todas as suas respostas. Quando a proteção contra ciclos infinitos
  (abaixo) interrompe o trabalho numa pergunta por causa de uma pergunta *exterior* a
  ela, o sistema não a guarda: as suas respostas só estão certas no sítio onde o
  programa a fez, e da vez seguinte o sistema volta a calculá-la.
- **Recursão através de um valor ainda desconhecido.** (A recursão é uma regra que se
  usa a si própria.) Sem a marca, o sistema impede uma regra de se usar a si própria
  sem fim: recusa uma condição igual a uma condição que está a provar nesse momento,
  na forma que essa condição tinha quando a sua prova começou. Por exemplo,
  `a obrigação começa em um dia` perguntado durante a prova de
  `a obrigação começa em um dia`. Assim, uma regra como
  ```le
  a obrigação começa em um dia
      se a obrigação começa em um dia anterior
      e uma pessoa paga em o dia
      e o dia > o dia anterior.
  ```
  encontra os dias que se seguem ao primeiro dia da obrigação, mas não os dias que se
  seguem a esses. Com o modelo marcado `; memorável`, o sistema responde à mesma
  pergunta, dentro do seu próprio trabalho, com as respostas encontradas até aí, e
  repete o trabalho, ronda após ronda, até uma ronda não encontrar nenhuma resposta
  nova. A pergunta tem então todas as respostas: cada dia que se segue a um dia
  anterior. (Os lógicos chamam ao resultado o menor ponto fixo. Quando a recursão
  passa por `não é o caso que`, as rondas podem nunca estabilizar; o sistema para
  então ao fim de 200 rondas e não guarda as respostas.)
- **As mesmas respostas, as mesmas explicações.** A recursão acima é o único caso em
  que a marca encontra respostas que a regra simples não encontra. Nos outros, a marca
  muda o momento em que o trabalho se faz, e não aquilo que o sistema conclui. Uma
  pergunta respondida com o que ficou guardado dá as respostas da primeira vez, pela
  mesma ordem, com a mesma prova, e o editor junta as explicações repetidas como de
  costume. Quando a pergunta não tem resposta, o sistema lê da primeira vez a
  explicação da falha e as alternativas que tentou até não restar nenhuma. Há uma
  diferença: da primeira vez, o sistema calcula todas as respostas antes de usar a
  primeira, pelo que uma consulta que para cedo (com `once`, ou com um limite de tempo)
  faz todo esse trabalho logo no início.
- **Cadeias longas.** Uma cadeia de perguntas guardadas, cada uma respondida a partir
  da anterior, não é uma prova sem controlo. É o caso das 360 prestações mensais de um
  empréstimo, em que cada saldo vem do saldo do mês anterior. O sistema prova uma vez
  cada elo da cadeia. Uma prova sem controlo para num limite de 100 condições umas
  dentro das outras; o sistema recomeça esta contagem dentro de cada pergunta
  guardada. O limite destas cadeias é de 5000 perguntas guardadas umas dentro das
  outras.
- **Explicações de cadeias longas.** Uma explicação com 150 passos no máximo fica
  inteira. Acima disso, o sistema guarda os primeiros níveis, tantos quantos cabem
  nesse tamanho. Sem este limite, uma cadeia de instâncias que se leem umas às outras
  daria uma explicação que cresce exponencialmente com o comprimento da cadeia. A
  explicação mostra as razões de cada elo onde o programa pergunta por esse elo. Numa
  explicação, uma lista com mais de 12 itens mostra os 10 primeiros e o número de itens.
- **Por consulta, não por sessão.** O sistema esquece o que guardou sempre que uma
  consulta começa, porque os factos de uma sessão mudam entre consultas: escolhe-se
  outro cenário, ou uma inversão experimenta alterações. Uma resposta calculada com
  outros factos pode estar errada. Dentro de uma consulta, algumas provas correm dentro
  de outra prova (uma tentativa de porquê-não, a verificação de uma secção, a
  verificação de uma suposição contra as restrições, uma inversão), e cada uma guarda
  as suas respostas à parte. Uma prova restrita a uma fonte (`de acordo com`, §17.5)
  também guarda as suas à parte.
- **Quando é útil.** A marca é útil num modelo que o programa pergunta muitas vezes
  com os mesmos argumentos e cuja prova é lenta: uma contagem que se usa a si própria,
  uma classificação que muitas regras usam, uma relação que o sistema constrói a partir
  de factos, passo a passo. Um modelo que o sistema só procura numa tabela de factos
  não ganha nada, e o sistema continua a ter de calcular o código de cada pergunta.
  Para escolher os modelos, veja as explicações repetidas que o editor mostra.
- **Avisos.** O verificador assinala:
  - `memorable_under_negation`: uma pergunta memorável feita sob `não é o caso que`,
    sob `a menos que`, ou na guarda de `caso contrário`. Uma negação para na primeira
    resposta, mas uma pergunta memorável calcula todas antes de dar a primeira, pelo
    que o trabalho se perde, a menos que o programa faça a mesma pergunta também fora
    de uma negação;
  - `memorable_calls_prolog`: uma regra da relação memorável corre um objetivo
    `prolog` embutido (§15.6). Um objetivo pode mudar algo que o programa não vê, e as
    respostas guardadas ficam então desatualizadas sem que nada o note.
- **Só para o alvo prolog.** A parte do sistema que responde às consultas do alvo
  prolog lê a marca; os alvos s(CASP) e lps ignoram-na. O escritor mantém a marca
  quando volta a escrever o programa.

Ver `examples/moreExamples/language/memoization/` (`lattice_paths.le`,
`family_relatives.le`, `memorable_warnings.le`; em inglês).

## 3. Regras e factos
- **Facto:** uma frase simples terminada em ponto.
  - `Alice é uma pessoa.`
  - Um facto nomeia os seus indivíduos. Uma expressão com `um`, `uma` ou `algum` num
    facto é uma variável, e o facto vale então para todos os valores (§6.3).
- **Regra:** uma frase com cabeça e corpo. A cabeça é a conclusão; o corpo dá as
  condições.
  - `Cabeça se Corpo.`
  - `uma pessoa é elegível se a pessoa é cidadã.`
- **Facto desconhecido:** `é desconhecido se <frase>.` diz que uma frase de um modelo
  é desconhecida (em inglês, `it is unknown whether <frase>.`). O sistema lê esta forma
  antes de procurar uma regra, por isso o `se` não a torna numa regra.
  - `é desconhecido se ana é residente.`
- **Facto negado:** num `cenário`, uma afirmação de que uma frase de um modelo *não* se
  verifica: `não é o caso que` seguido da frase.
  - `não é o caso que s2 é por d1.`

  Enquanto o cenário está carregado, o sistema não prova nem assume a frase, mesmo que
  o modelo seja `; assumível`. É assim que um cenário diz que uma apreciação teve o
  resultado contrário. Na base de conhecimento, uma frase que começa com as mesmas
  palavras é uma restrição de integridade (§3.3); numa regra, `não é o caso que`
  continua a ser uma condição (§4).

### 3.1 Secções de regras
As regras de uma base de conhecimento podem agrupar-se em **secções** com nome, embora
não seja obrigatório. Um marcador de secção é uma linha desta forma (também `seção`):
```le
secção <nome> é:
```
Cada regra e cada facto que se segue ao marcador pertence à secção `<nome>`, até ao
marcador seguinte. O sistema regista a secção de cada regra em `le_source_section/2`
(§13). Uma secção não muda a forma como as regras funcionam quando o sistema responde
a uma consulta: o nome de uma secção é apenas um rótulo.

Convenções:
- Quando uma base de conhecimento não tem marcadores, todas as regras pertencem à
  secção por omissão, **`main`**; o mesmo vale para as regras anteriores ao primeiro
  marcador.
- Os nomes **`aplicabilidade`**, **`questão`** e **`remédio`** (ou `reparação`) estão
  reservados para o esqueleto de decisão (§17.4). Não mudam a resposta a uma consulta,
  mas, quando uma consulta falha, o sistema relata a falha em relação a esses nomes.

Há uma forma curta para uma secção frequente, com o nome `annexes`:
```le
os anexos ao contrato são:
```
Esta linha é exatamente igual a `secção annexes é:`. O sinónimo
`os anexos à base de conhecimento são:` tem o mesmo significado.

Exemplo:
```le
a base de conhecimento exemplo inclui:

um cliente é preferido se o cliente é leal.   % pertence à secção 'main'

os anexos ao contrato são:

regra extra:
um cliente é leal se o cliente é antigo.      % pertence à secção 'annexes'
```

### 3.2 Corpos de consultas
O sistema lê o corpo de uma secção `consulta <nome> é:` **exatamente como lê o corpo
de uma regra**. O corpo é uma condição completa, e não necessariamente uma só frase, e
pode ligar condições com os operadores da §4:

- **Conjunção e disjunção** com `e` e `ou`. As condições partilham as variáveis: o
  mesmo nome designa o mesmo indivíduo.
  ```le
  consulta ambas é:
      uma pessoa é feliz
      e a pessoa é saudável.
  ```
- **Negação** com `não é o caso que …`. Como no corpo de uma regra, a frase negada vai
  numa linha própria, indentada:
  ```le
  consulta segura é:
      uma pessoa é feliz
      e não é o caso que
          a pessoa é triste.
  ```
- **Universais** com `para todos os casos em que … é o caso que …`, com a mesma
  disposição indentada das regras (§4):
  ```le
  consulta todos_felizes é:
      para todos os casos em que
          uma pessoa é um dragão
          é o caso que
          a pessoa é feliz.
  ```

Em geral, uma consulta é uma só frase, como `qual dragão é feliz.`, e funciona como
sempre. Numa consulta de várias condições, o sistema escreve cada resposta com as
palavras da consulta e os valores encontrados para as variáveis:
`"rui é feliz e rui é saudável"`.

> Aplicam-se as regras de disposição do corpo de uma regra. Uma frase negada, e cada
> parte de `para todos os casos em que`, vai numa linha própria, indentada. Escrito
> numa só linha, `… e não é o caso que a pessoa é triste` **não** separa a negação, tal
> como no corpo de uma regra: ponha a frase negada na linha seguinte.

### 3.3 Restrições de integridade: `não pode ser verdade que …`
Uma **restrição de integridade** diz que certas condições nunca podem ser verdadeiras
ao mesmo tempo. Escreve-se na base de conhecimento, como o corpo de uma regra de que
nada se conclui. A mesma frase serve em todas as linguagens alvo:
```le
não pode ser verdade que
    uma pessoa é residente em um país
    e a pessoa é residente em um segundo país
    e o país é diferente de o segundo país.
```
Uma restrição também pode começar por `não é o caso que`, com o mesmo significado. Num
cenário, essas palavras enunciam um facto negado (§3) e levam uma só frase; com várias
condições, o sistema dá o erro `negated_conditions_in_scenario`.

- **Alvo prolog:** uma restrição verifica o que uma resposta **assume**, isto é, as
  frases dos modelos `; assumível` (§2.1.4). Quando o sistema encontra uma resposta
  porque assume alguma coisa, só a mantém se o caso respeitar todas as restrições.
  Para essa verificação, toma as suposições por verdadeiras e não assume mais nada;
  tudo o que não foi enunciado nem assumido é falso, pelo que uma restrição pode usar
  `não é o caso que`.
  - Quando a negação de uma frase assumível viola uma restrição, o sistema **repara a
    resposta com mais suposições**. Com a restrição
    ```le
    não pode ser verdade que
        uma pessoa é casada com uma segunda pessoa
        e não é o caso que
            a segunda pessoa é casada com a pessoa.
    ```
    a suposição de que dan é casada com erin traz a suposição de que erin é casada com
    dan, e a resposta lista os dois desconhecidos.
  - Nos outros casos, o sistema **rejeita a resposta**. Com a primeira restrição acima,
    o sistema não pode assumir que alice, que vive em Espanha, é residente em França, e
    não responde que alice paga imposto em França.
  - Quando os **factos** de um caso violam uma restrição sem nenhuma suposição, e
    nenhuma suposição o repara, o caso é **inconsistente e nada se segue dele**:
    nenhuma consulta tem resposta. A explicação da resposta vazia é a restrição, com a
    prova das suas condições ("o caso viola uma restrição …").
  - As restrições não mudam o resto: as regras `se` comuns, as consultas e as respostas
    definitivas dos casos consistentes. Um programa sem restrições funciona exatamente
    como antes de as restrições existirem.
- **Alvo scasp:** o sistema escreve cada restrição como a restrição global
  `false :- Condições.`, que cada modelo, e portanto cada conjunto de frases assumidas
  (`#abducible`), tem de respeitar. O s(CASP) 1.1.4 dá resultados errados para um tipo
  de restrição: a que ainda tem variáveis abertas e usa `é diferente de` juntamente com
  frases assumidas. Uma restrição com todos os valores fixos funciona corretamente.
- **Alvo lps:** a mesma frase é uma restrição LPS sobre ações e estados (`d_pre/1`,
  `le_lps_surface.md` §3.7). Em LPS, as ações e os eventos são os abdutíveis; nem o
  motor reativo nem o planeador escolhem uma ação que viole uma restrição.

Ver `examples/pt/desconhecidos.le` e, em inglês,
`examples/moreExamples/language/unknowns/assumption_constraints.le`. Os tradutores
que trazem programas s(CASP) e Prolog para LE (`le_writer:prolog_to_ir/3`) leem uma
negação `:- Corpo.` ou `false :- Corpo.` como uma restrição deste tipo.

## 4. Operadores lógicos
- **E:** `e`, ou uma nova linha com a mesma indentação.
- **Ou:** `ou`; alternativas agrupadas `uma das seguintes`, `alguma das seguintes`,
  `todas as seguintes` (§15.4).
- **Que operador se aplica primeiro:** o sistema lê as linhas da mesma indentação de
  cima para baixo, e o conectivo de cada linha liga-a a todas as linhas acima dela.
  Assim,
  ```le
  uma pessoa é elegível
      se a pessoa é residente
      ou a pessoa é cidadã
      e a pessoa é adulta.
  ```
  significa (residente ou cidadã) e adulta: a linha `e` aplica-se às duas alternativas
  acima dela. Como um leitor pode entender residente ou (cidadã e adulta), o
  verificador dá o aviso `or_then_and` sempre que uma linha `e` se segue a uma linha
  `ou` com a mesma indentação. Para fazer desaparecer o aviso, mostre com a indentação
  o significado pretendido:
  - para residente ou (cidadã e adulta), indente a linha `e` por baixo da linha `ou`
    de que faz parte;
  - para (residente ou cidadã) e adulta, indente a linha `ou` por baixo da linha de
    que é alternativa, e deixe a linha `e` onde está.

  Uma linha `ou` a seguir a uma linha `e` não dá aviso: `a` / `e b` / `ou c` significa
  (a e b) ou c, como a maioria dos leitores espera.
- **Caso contrário:** uma linha que começa por `caso contrário` (ou `senão`) inicia
  uma nova alternativa, que só se aplica quando todas as anteriores falham (§17.2).
- **De acordo com:** `<condição> de acordo com <fonte>` (ou `segundo <fonte>`) prova a
  condição só com a evidência dessa fonte (§17.5).
- **Negação:** `não é o caso que` ou `não se verifica que`.
  - `não é o caso que *uma pessoa* é cidadã`
- **Negação condicional:** `a menos que` (ou `salvo se`).
  - `Cabeça se Corpo a menos que Condição.` (o mesmo que
    `Cabeça se Corpo e não é o caso que Condição.`)
- **Quantificação universal** (`é o caso que` tem o sinónimo `verifica-se que`):
  ```le
  para todos os casos em que
      <condição 1>
      <condição 2>
  é o caso que
      <consequência>
  ```

## 5. Agregações
Uma agregação calcula um valor a partir de um conjunto completo de respostas.
- **Operadores:** `soma`, `contagem`, `média`, `mínimo` (`mín`), `máximo` (`máx`),
  `lista`.
- **Sintaxe:** `<Resultado> é a <op> de cada <Var> tal que` (também `é o <op>` e
  `tais que`), seguido das condições em linhas indentadas.
- **Exemplo** (`examples/pt/despesas.le`):
  ```le
  o montante é a soma de cada quantia tal que
      a pessoa gastou a quantia em uma outra coisa.
  ```
- **Listas:** `a lista é a lista de cada quantia tal que o cliente paga a quantia por uma outra coisa`
  dá as próprias respostas, como uma lista. Os valores ficam pela ordem em que o
  sistema os encontra, que é a ordem dos factos e das regras que os dão; um valor
  encontrado duas vezes aparece duas vezes na lista. A lista de nada é a lista vazia,
  `[]`. Uma resposta mostra uma lista com vírgulas entre os valores: com os factos
  `rui paga 50 pela renda`, `rui paga 20 pela luz` e `rui paga 50 pela água`, a
  resposta é `os pagamentos de rui são [50, 20, 50]`.
- **Nada para agregar:** quando nenhuma resposta satisfaz as condições, a soma e a
  contagem são 0 e a lista é `[]`. O mínimo, o máximo e a média de nada não existem:
  a condição falha e a regra não dá resposta. (Antes de 29 de setembro de 2026, estes
  valores eram 0, e "o primeiro pagamento depois do prazo" era o instante 0 quando não
  havia pagamento nenhum.)
- **Alcance:** as condições de `tal que` são as linhas indentadas por baixo dele. Uma
  linha ao nível da própria agregação (`e N > 3`) é uma condição posterior à agregação.
  O mesmo vale quando a agregação é a primeira condição, na linha do cabeçalho, e numa
  consulta, cujo corpo pode começar por uma agregação:
  ```le
  consulta total é:
      um número N é a soma de cada I tal que
          uma pessoa paga I
      e N > 5.
  ```
- **Nomeie primeiro a coisa.** Em
  `o maior pagamento de um cliente é um montante se o montante é o máximo de cada quantia tal que o cliente paga a quantia por uma coisa`,
  nenhuma condição anterior à agregação diz qual é o cliente. A agregação percorre
  então os pagamentos de todos os clientes juntos, e a regra dá uma só resposta, para
  nenhum cliente em particular. Nomeie primeiro o cliente:
  `se o cliente paga um valor por uma coisa e o montante é o máximo de cada quantia tal que ...`.
  O verificador avisa da primeira forma (`unbound_aggregate_variable`).
- **Respostas e explicações** mostram uma agregação como uma frase, com o valor
  encontrado e as condições: `10 é a soma de cada I tal que uma pessoa paga I`.

## 6. Variáveis e constantes
- **Variáveis:**
  - Explícitas: `*a minha variável*`
  - Implícitas: `uma pessoa`, `alguma pessoa`, `cada pessoa`, `qual pessoa`, e também
    `a pessoa`, mas **só como retoma** (§6.0).
  - Especiais: `quem`, `quê`, `quando`, `onde`

### 6.0 Frases definidas: retoma ou constante global
Uma expressão **indefinida** (`uma pessoa`, `um montante`, `algum coelho`) *introduz*
uma variável. Uma expressão **definida** (`a pessoa`, `o coelho branco`) nunca
introduz nenhuma: só é uma variável quando a *mesma frase* já introduziu uma variável
com esse nome. Nos outros casos, a expressão definida é o nome de uma **constante
global**, o indivíduo que a expressão designa, escrito com o artigo
(`o coelho branco`), o mesmo em todas as regras, cenários e consultas do programa.

```le
um coelho está com pressa
    se o coelho está atrasado para um encontro.   % "o coelho" = a variável da cabeça

uma pessoa cai na toca do coelho
    se a pessoa segue o coelho branco             % "o coelho branco" = uma constante
    e o coelho branco está atrasado para o chá.
```
A segunda regra fala de **um** coelho. O facto de cenário
`o coelho branco está atrasado para o chá.` fala do mesmo indivíduo, porque uma
expressão definida num cenário sempre foi uma constante. Ver
`examples/moreExamples/language/templates/white_rabbit.le` (em inglês).

Consequências desta regra:
- Dentro de uma frase, conta a ordem, e não só a presença do nome: a expressão que
  introduz a variável tem de vir primeiro. O sistema lê a cabeça de uma regra antes das
  condições, e as condições da esquerda para a direita, que é a ordem habitual de
  escrita.
- Uma retoma com um erro de escrita (`a pesoa`) já não se torna uma variável. Antes,
  essa variável correspondia a qualquer coisa sem aviso; agora, o erro de escrita torna-se
  uma constante que mais nenhuma parte do programa usa, e a regra nunca se aplica.
- Para usar como variável uma expressão definida que nada introduz, nomeie-a
  explicitamente: `*o coelho branco*` (§6.1).

### 6.1 Nomes e tipos de variáveis
Uma expressão variável tem um **nome** e um **tipo**, o que permite distinguir várias
variáveis do mesmo tipo:
- **Tipo** = o **substantivo principal** da expressão. A expressão completa é o
  **nome** da variável: diz ao sistema se duas expressões falam da mesma coisa, e é o
  que o ecrã mostra.
- **Qualificador inicial:** um ordinal (`primeiro`/`primeira`, …, `décimo`/`décima`)
  ou uma das palavras `outro, outra, novo, nova, anterior, próximo, próxima, atual,
  último, última, mesmo, mesma, original, único, única, dado, dada`, antes do
  substantivo. Um qualificador marca uma variável do mesmo tipo, mas distinta das
  outras: `uma primeira pessoa` e `uma segunda pessoa` são **duas variáveis, ambas do
  tipo `pessoa`**, e o sistema aceita um valor `pessoa` em cada um dos dois lugares.
  - `*uma primeira pessoa* cumprimenta *uma segunda pessoa*`: dois argumentos `pessoa`.
- **Identificadores em maiúsculas:** um nome curto no fim, uma letra maiúscula ou uma
  palavra curta em maiúsculas, é o nome da variável, e o substantivo ou substantivos
  anteriores são o tipo. `uma pessoa X` e `uma pessoa Y` são duas variáveis do tipo
  `pessoa`; o mesmo vale para `um número N` e `uma data D`.
- **Tipos de várias palavras** (sem qualificador inicial e sem identificador final)
  ficam inteiros: `um dano corporal` tem o tipo `dano corporal`.
- **Cinco palavras no máximo.** Depois do artigo, uma expressão variável tem no máximo
  cinco palavras, sem contar um qualificador inicial. O sistema lê uma expressão mais
  longa como palavras, isto é, como uma constante.
- Quando a *mesma* expressão volta a aparecer (`uma primeira pessoa` …
  `a primeira pessoa`), designa o mesmo indivíduo (§2).

### 6.2 Verificação de tipos
O sistema usa o **tipo** de uma variável (§6.1) para rejeitar valores que não são
desse tipo. A verificação é **tardia**: faz-se quando o argumento recebe um valor. É
também **tolerante**: só rejeita um valor perante um conflito claro, e aceita sempre um
valor de tipo desconhecido. O sistema procura os factos `é um` na **base de
conhecimento** e nos factos de cenário da **sessão** atual.

- **Valores instância.** Um valor tem um tipo conhecido quando um facto `é um`, como o
  facto de cenário `este pagamento é um pagamento`, lhe dá esse tipo. O sistema só
  aceita esse valor num lugar do tipo `T` quando o valor *é um* `T`: diretamente, pela
  taxonomia `é um`, ou porque os substantivos principais coincidem. O sistema
  **rejeita**, por exemplo, um valor declarado `pagamento` num lugar de `montante`, e
  aceita em qualquer lugar um valor **sem** tipo conhecido.
- **Valores tipo.** Um valor pode ser ele próprio um *tipo*, como no raciocínio
  taxonómico (`*sub* é um *super*`). Esse valor tem de ser um subtipo do tipo do lugar,
  mas só quando o tipo do lugar faz parte da ontologia, isto é, quando alguma coisa é
  um `T` ou `T` é alguma coisa. Um tipo de circunstância como `super`, que nada é e que
  não está acima nem abaixo de outro tipo, não impõe nada, e o sistema aceita nesse
  lugar um tipo real como `dragão`.
- **Tipos universais.** `any` e os tipos universais `thing`, `object`, `entity`,
  `asset` e `element` aceitam qualquer valor.
- **Separar as regras que concluem a mesma relação.** Quando as cabeças de duas regras
  concluem uma relação mas declaram **tipos de argumento diferentes**, o tipo separa as
  regras:
  ```le
  um pagamento relativo a um sinistro se o pagamento é relativo a o sinistro.
  um montante  relativo a um sinistro se o montante  é relativo a o sinistro.
  ```
  O facto `este pagamento é relativo a este sinistro`, com `este pagamento é um pagamento`,
  corresponde **só** à primeira regra, porque a cabeça da segunda pede um `montante` e
  rejeita `este pagamento`. O sistema só verifica assim a cabeça de uma regra **quando
  os modelos discordam** sobre o tipo de um lugar, como aqui, em que o primeiro
  argumento é um `pagamento` num modelo e um `montante` no outro. Quando os modelos
  concordam, o tipo não distingue as regras e o sistema não verifica a cabeça; um só
  modelo `afiliada` é um exemplo, e uma `empresa` pode ocupar o lugar de uma `afiliada`.

Numa explicação, uma verificação de tipo aparece como a afirmação verificada, por
exemplo `este pagamento é um pagamento`.

- **Constantes:**
  - Nomes próprios: `Alice`, `Bob`
  - Textos entre aspas: `"Olá"`, `'Mundo'`
  - Números: `42`, `3,14` (vírgula decimal, §7)
  - Datas: `2023-10-27`

### 6.3 Uma variável num facto: "cada", não "um certo"
Uma expressão indefinida (`uma pessoa`, `um montante`, `alguma pessoa`) introduz uma
variável em qualquer frase. O significado da variável depende da posição da expressão:

- **Numa condição de uma regra**, uma variável que não está na conclusão significa
  "existe um". `uma pessoa é feliz se a pessoa tem um gato` verifica-se quando a pessoa
  tem um gato ou mais.
- **Na conclusão de uma regra, e num facto**, uma variável significa "cada". O facto
  `uma pessoa gosta de gatos.` diz que cada pessoa gosta de gatos. O facto
  `alguma pessoa gosta de gatos.` tem o mesmo significado, embora em português
  "alguma" não queira dizer "cada". A consulta `42 gosta de gatos` tem sucesso com
  qualquer dos dois factos.

O LE não tem um facto com o significado "um indivíduo, cujo nome não se conhece, gosta
de gatos". Com o alvo prolog, cada variável de um facto ou de uma conclusão vale para
todos os valores. Para dizer que existe um indivíduo assim, dê-lhe um nome:
```le
pessoa um gosta de gatos.
```
Para dizer que a frase vale para cada indivíduo, escreva uma regra com uma condição,
que mostra ao leitor que a frase é geral:
```le
uma pessoa gosta de gatos
    se a pessoa é residente.
```

O verificador avisa de um facto com uma variável (`single_variable_fact`), na base de
conhecimento e num cenário. Avisa também de uma regra em que nenhuma condição nomeia
uma variável da conclusão (`unnamed_conclusion_variable`):
`uma pessoa gosta de gatos se o tempo está bom.` significa "cada pessoa". Ver
[Avisos](../guide/warnings.md) (em inglês).

Não use `algum` nem `alguma` num facto nem na conclusão de uma regra. Outro sistema
que leia LE pode dar-lhes aí o significado "existe um", e o mesmo programa dá então
respostas diferentes nos dois sistemas. Um programa que nomeia os seus indivíduos dá
as mesmas respostas em ambos.

## 7. Aritmética e comparações
- **Operações:** `+`, `-`, `*`, `/`, `( )`, divisão inteira `//` e resto `mod`
  (`S = B // 3 + B mod 3`). O código de contratos que guarda um número fixo de casas
  decimais usa esta aritmética: um contrato em Ethereum, por exemplo, guarda um
  montante como um número inteiro de uma unidade pequena (1 ether são 10^18 wei).
- **Funções aritméticas:** `ceiling`, `floor`, `round`, `truncate`, `integer`, `abs`,
  `sign` e `sqrt`, cada uma com um argumento entre parênteses, e `min` e `max`, com
  dois (abaixo), como em
  `o resultado = o múltiplo * ceiling(o montante / o múltiplo)`. O Prolog calcula-as
  com `is/2` enquanto a consulta corre.
- **Constantes e funções como operandos:** o nome de uma constante (§2.3) e uma função
  escrita sem o último lugar (§2.4) podem ser operandos, como em
  `o total = o preço de uma caneca com capacidade 200 ml + a taxa`.
- **Números:** em Português Lógico, o separador decimal é a **vírgula** (`1,5`) e o
  separador de milhares é o **ponto** (`1.234.567`); o ponto agrupa exatamente três
  algarismos. Uma vírgula imediatamente entre dois algarismos é decimal; numa lista,
  escreva um espaço depois de cada vírgula (`[1, 5]`). As respostas escrevem os
  números da mesma maneira (`maria tem despesa total 100,75`). As datas mantêm a forma
  ISO (`2026-07-15`).
- **Comparação:** `=`, `>`, `<`, `>=`, `<=`, `==`, `!=` (`==` é `é igual a`, `!=` é
  `é diferente de`). Pode haver uma fórmula de **cada lado**: `N mod 3 = 2`,
  `2 = N mod 3`, `N mod 3 == 2` e `N mod 3 é igual a 2` calculam todos `N mod 3` e
  comparam os números. Quando um dos lados ainda não tem valor, `=` dá-lhe o valor do
  outro lado, como em `R = N mod 3`. O sistema compara os valores que não são fórmulas
  (nomes, textos, datas) exatamente como estão escritos.
- **Nomes de variáveis em expressões:** numa expressão aritmética, o sistema só toma
  uma palavra por variável quando a palavra é um **identificador**: uma letra maiúscula
  ou uma palavra curta em maiúsculas (§6.1), como em `ENT = ETI * ATR - TO`. Uma
  palavra descritiva em minúsculas, como `montante`, faz parte de um *tipo* e não é o
  nome de uma variável; numa expressão, não designa a mesma coisa que uma variável da
  cabeça da regra. Use identificadores (`EXP`, `A`) para as variáveis da aritmética.
- **Modelos de sistema:**
  - `*V1* é igual a *V2*`
  - `*V1* não é igual a *V2*` ou `*V1* é diferente de *V2*`
  - `*V1* é superior ou igual a *V2*` (números)
  - `*V1* é inferior ou igual a *V2*` (números)
  - `*V1* é superior a *V2*` (números)
  - `*V1* é inferior a *V2*` (números)
  - `*V1* é posterior ou igual a *V2*` (datas)
  - `*V1* é anterior ou igual a *V2*` (datas)
  - `*V1* é posterior a *V2*` (datas)
  - `*V1* é anterior a *V2*` (datas)
  - `*V1* é *V2* dias depois de *V3*` (datas e números)
  - `*V1* é *V2* meses depois de *V3*` (meses de calendário, para datas). Com V3 e V2
    conhecidos, o sistema calcula V1. Mantém o dia do mês se o mês de chegada o tiver;
    senão, usa o último dia desse mês (31 de agosto mais 6 meses é 28 de fevereiro).
    Com as duas datas conhecidas, V2 é o número de meses INTEIROS entre elas (28 de
    fevereiro é 6 meses depois de 28 de agosto, mas 27 de fevereiro só 5). Um prazo
    escreve-se
    `um limite é 6 meses depois de a data e a outra data é anterior ou igual a o limite`,
    e não "183 dias": seis meses depois de 28 de agosto são 184 dias.
  - `*V1* é conhecido` (ou `é conhecida`)
  - `*V1* é o caso` (V1 é uma frase). Prova a frase que uma variável contém:
    `a frase é o caso`. `lib/deontic.le` usa este modelo para verificar o conteúdo de
    uma obrigação.
  - `*V1* está em *V2*` (V1 é um dos membros da lista V2)
  - `*V1* começa por *V2*` (ou `começa com`): o texto V1 começa pelo texto V2.
  - `o mínimo de *V1* e *V2* é *V3*` (números)
  - `o máximo de *V1* e *V2* é *V3*` (números)
- **`min` e `max`** têm dois argumentos entre parênteses, separados por uma vírgula:
  `o pagamento = min(o montante depois da franquia, o limite)`. São também funções
  aritméticas, por isso os seus argumentos podem ser fórmulas, funções (§2.4) e
  constantes (§2.3), e uma pode estar dentro da outra:
  `P = min(max(R - a franquia, 0), o limite)`. Uma palavra `min` ou `max` que não é
  seguida de um parêntese é uma palavra comum. As condições `o mínimo de A e B é C` e
  `o máximo de A e B é C` querem dizer o mesmo e continuam válidas, mas o LE para LPS
  não as consegue traduzir: num programa para LPS, escreva `min` e `max`. As expressões
  de montantes da §18.4 (`até`, `menos`, `o que for menor`) escrevem-se com estas
  funções.

### 7.1 Datas e comparações de datas
O Português Lógico trata uma data como um valor de tipo próprio, tal como um número ou
um nome:
- **Representação:** o sistema reconhece uma data quando lê o documento e guarda-a como
  um termo `date(Ano, Mês, Dia)`, por exemplo `date(2021, 10, 9)`.
- **Tipo:** `date` é um tipo comum. Quando um modelo declara uma variável como
  `*uma data*`, o sistema acrescenta o tipo `date` aos tipos do programa, como faz com
  o tipo de cada lugar de um modelo (`le_type/1`, §13).
- **Comparações:** os modelos de sistema comparam duas datas pela sua ordem no tempo:
  - `*V1* é posterior a *V2*` (corresponde a `le_gt`)
  - `*V1* é anterior a *V2*` (corresponde a `le_lt`)
  - `*V1* é posterior ou igual a *V2*` (corresponde a `le_ge`)
  - `*V1* é anterior ou igual a *V2*` (corresponde a `le_le`)

  Cada um destes modelos torna-se um dos operadores de comparação do Prolog (`@>`,
  `@<`, `@>=`, `@=<`), que ordenam os termos `date(A, M, D)` pela ordem do tempo.

## 8. Taxonomia (ontologia)
- **Hierarquia é-um:** `<Subtipo> é um <Supertipo>` ou `<Subtipo> é uma <Supertipo>`
- **Exemplo:** `um estudante é uma pessoa.`

## 9. Palavras ignoráveis
Quando compara uma frase com um modelo, o sistema ignora algumas palavras de
enchimento, para que a frase se possa escrever de forma natural:
- `um`, `uma`, `o`, `a`, `os`, `as`
- `são`, `era`, `eram`, `foi`, `foram`
- `tem`, `têm`, `tinha`, `tinham`, `sido`

**Contrações.** O sistema lê `do`, `da`, `dos`, `das`, `no`, `na`, `nos`, `nas`, `ao`,
`aos`, `à`, `às`, `pelo`, `pela`, `pelos` e `pelas` como `de o`, `de a`, …, `em o`,
`a o`, `a a`, `por o`, e assim por diante. Um modelo e uma frase podem usar qualquer
das duas formas. As respostas escrevem a forma desdobrada
(`a1 é de a categoria vehicle` para um modelo `… é da categoria …`), e uma expectativa
(§12) pode usar qualquer das formas.

## 10. Comentários
- **De linha:** `%`
- **De bloco:** `/* ... */`

O carácter `#` não começa um comentário em Português Lógico: uma linha começada por `#`
dá o erro `unknown_section`.

**Avisos legais.** Um comentário que começa por uma das palavras `Copyright`, `©`,
`(c)`, `Direitos de autor`, `Licença`, `Aviso legal` ou `Isenção de responsabilidade`
é um **aviso** (categoria `notice` de `i18n/keywords.csv`). Um aviso continua até à
linha de comentário vazia seguinte e não tem efeito no programa. Serve para dar os
direitos de autor, a licença ou uma exoneração de responsabilidade do programa:
```le
% Direitos de autor 2026 Exemplo Lda.
% Licença Apache, versão 2.0.
%
% Um comentário comum.
```
O documento legível de um programa (**Ficheiro ▸ Guardar como documento legível**)
deixa de fora os comentários comuns, porque um comentário pode ser uma nota privada do
autor, e mostra sempre os avisos. Ver
[Documentos legíveis](../guide/readable-documents.md) (em inglês).

## 11. Meta-modelos
Um modelo pode receber uma frase completa como um dos seus argumentos.
- **Palavras-chave:** `diz`, `que`
- **Exemplo:** `*a lei* diz que *a pessoa* é responsável.`
- Um modelo cuja `*variável*` é imediatamente precedida por `que` (ou `diz`) é um
  **meta-modelo**: o sistema lê esse argumento como uma frase embutida.
- `que` é muito frequente em português. Evite `que` imediatamente antes de uma
  `*variável*` num modelo que não seja um meta-modelo; numa comparação, por exemplo,
  escreva `é superior a`, e não `é maior que`.
- **É o caso que:** introduz a consequência de uma quantificação universal, ou põe uma
  afirmação dentro dela.

## 12. Testes e expectativas
Um cenário pode dizer que respostas uma consulta tem de dar, e o executor de testes
verifica-as.
- **Sintaxe:** `<NomeDaConsulta> espera respostas ["Resposta 1", "Resposta 2"] e desconhecidos ["Desconhecido 1"].`
  A parte `e desconhecidos [...]` é opcional, e a palavra `respostas` também.
- **As respostas, quaisquer que sejam os desconhecidos:**
  `<NomeDaConsulta> espera respostas ["Resposta 1"] e quaisquer desconhecidos.`
  Sem a parte `e desconhecidos [...]`, uma expectativa diz também que as respostas não
  assentam em nenhum desconhecido. Com `e quaisquer desconhecidos`, o teste verifica
  só as respostas: uma resposta que assenta em desconhecidos passa, sejam eles quais
  forem. Esta forma serve quando se espera que mude aquilo em que uma resposta
  assenta, mas não a resposta, por exemplo num programa cujas condições ainda não
  estão todas traduzidas em regras.
- A expectativa nomeia a consulta diretamente, **sem** `consulta` antes (o sistema
  assinala uma palavra de secção no início como uma expectativa mal colocada).
- **Consultas de inversão** (§17.7) dizem quais os conjuntos mínimos de alterações
  esperados:
  `<NomeDaConsulta> espera alterações [["acrescentar: <facto>"], ["retirar: <facto>", "acrescentar: <facto>"]].`
- **Quando correm:** o executor de testes (`runTests`, `runTestsFor/2`) corre todas as
  expectativas. A verificação, que acontece sempre que o editor carrega um programa,
  também as corre, mas num tempo limitado (a opção Prolog `le_verify_tests_seconds`,
  5 segundos por omissão). Quando o tempo acaba, o sistema interrompe o teste em curso
  e assinala uma vez, com o aviso `tests_not_run`, os testes que não correram e o teste
  interrompido. Assim, um programa com muitos cenários, ou com um teste lento, abre
  depressa; o executor de testes corre todos os testes até ao fim.
- **Números com casas decimais.** Quando um número esperado tem casas decimais, uma
  resposta passa se o seu número arredondar para o esperado com esse número de casas:
  `["a prestação mensal de e1 é 2398,20"]` passa quando a resposta é
  2398,2021006110276. Quem testa escreve um montante ao cêntimo, como fazem os casos de
  teste de outros sistemas de regras (o Oracle Intelligent Advisor compara uma moeda tal
  como a mostra). A aritmética do sistema guarda todos os algarismos; o sistema compara
  primeiro o texto exato, e um número inteiro (`2398`) continua a comparar-se
  exatamente.
- **Exemplo** (`examples/pt/cidadania.le`):
  ```le
  cenário alice é:
      John nasceu em o Reino Unido em 2021-10-09.
      2021-10-09 é posterior ao início de vigência.
      Alice é a mãe de John.
      Alice é cidadã britânica em 2021-10-09.
      um espera respostas ["John adquire cidadania britânica em 2021-10-09"].
  ```

## 13. Predicados de sistema
O Português Lógico tem os mesmos predicados de sistema que o LE inglês: relações com
nome que o próprio sistema define. Um programa usa-os através da palavra-chave `prolog`
(§15.6), também para fazer perguntas sobre si próprio.

- **`le_my_kb(KB)`**: dá a `KB` o nome da base de conhecimento em execução.
- **`le_my_id(ID)`**: dá a `ID` o identificador da regra ou do facto em uso.
- **`le_type(Tipo)`**: verdadeiro quando `Tipo` é um tipo definido pela ontologia ou
  pelos modelos.
- **`is_a(Subtipo, Supertipo)`**: verdadeiro quando `Subtipo` está abaixo de
  `Supertipo` na taxonomia.
- **`le_source_element(IdRegra, Designador, Objetivo)`**: diz a que condição de uma
  regra numerada corresponde cada designador (como `1.1.a`).
- **`le_source_section(Secção, IdRegra)`**: dá a secção de cada regra (§3.1); uma regra
  sem marcador de secção acima dela pertence a `main`.
- **`le_source_info(Ref, Início, Fim, ID)`**: dá a posição no ficheiro fonte (o primeiro
  e o último carácter) e o identificador da regra ou do facto.
- **`le_issue(Gravidade, Tipo, Descrição, Correção, Início, Fim)`**: um problema, erro
  ou aviso, que o sistema encontrou ao ler ou verificar o programa.
- **`le_dict(dict(FunctorArgs, TiposComNome, PalavrasEVariáveis))`**: um modelo na forma
  interna do sistema.
- **`le_kb(Nome)`**: o nome que a fonte dá à base de conhecimento.
- **`scenario(Nome, Factos)`**: os factos de um cenário com nome.
- **`query_info(Nome, Objetivo, Itens)`**: os dados do sistema sobre uma consulta com
  nome.
- **`le_expected(Consulta, Cenário, RespostasEsperadas)`**: as respostas que uma
  consulta tem de dar num cenário.
- **`ontology(Conteúdo)`**: a secção da ontologia tal como foi escrita.

## 14. Recursos incluídos
Um programa pode incluir outros programas LE, com um cabeçalho
`inclui estes recursos:`.
- **Sintaxe:**
  ```le
  a base de conhecimento minhaBC inclui estes recursos:
      Recurso1, Recurso2.
  ```
- **Recursos:** um recurso é um caminho relativo ao programa (por exemplo
  `familia_real`) ou um endereço na Internet. A extensão `.le` pode omitir-se.
- **Comportamento:** o sistema junta à base de conhecimento que inclui as regras, os
  factos, os modelos e a ontologia do recurso, e usa-os nas respostas. Ignora os
  cenários e as consultas do recurso; para os obter, use `inclui estes cenários:`
  (§14.3).
- **A mesma linguagem.** Um recurso tem de estar escrito na linguagem do programa que o
  inclui. Um programa em Português Lógico não pode, por isso, incluir os recursos
  escritos em inglês: as bibliotecas de `lib/` (§14.2), as ontologias publicadas
  (§14.6) e a biblioteca de precedentes (§17.8). O sistema lê a primeira linha inglesa
  do recurso como uma secção desconhecida e assinala o erro `unknown_section`, com o
  nome do recurso e a linha.
- **Transitividade:** um recurso incluído pode incluir outros, até um comprimento
  máximo de cadeia (a opção Prolog `le_include_max_depth`, 5 por omissão). O sistema
  deteta um recurso incluído duas vezes, ou um círculo de inclusões, e salta-o. O
  caminho de cada recurso resolve-se **relativamente ao ficheiro que o inclui**, ou
  seja, à pasta desse ficheiro, ou à sua pasta na Internet.
- **Restrição a caminhos locais:** um recurso que é um ficheiro no mesmo computador só
  pode incluir-se quando está abaixo da pasta do ficheiro que o inclui, ou quando é um
  ficheiro do servidor que todos podem ler, conforme `restricted_paths` permitir. Um
  recurso num endereço `http(s)` de outro computador não tem esta restrição.
- **Posições na fonte:** cada recurso `.le` incluído tem a sua própria gama de posições
  de caracteres (um múltiplo de `le_grammar:resource_offset_unit/1`, uma gama por
  recurso, `le_kbs:resource_base/2`). O sistema nunca confunde, por isso, o que regista
  sobre um recurso com o documento que o inclui: onde começa e acaba uma regra, o seu
  identificador, uma condição, um problema, a origem de um facto. Cada resposta do
  endereço `/leapi` do servidor marca uma gama dentro de um recurso com `resource`,
  `resourceExample`, `resourceLine`, `resourceStart` e `resourceEnd`
  (`le_kbs:annotate_resource_ranges/2`), e o editor abre então o recurso nessa linha
  num novo separador, em vez de selecionar texto no documento do ecrã. Assim acontece
  com um passo de uma explicação, com um nó do grafo e com **Mostrar definição**. O
  editor mostra os problemas de um recurso na secção `inclui estes recursos:`, e uma
  mensagem impressa dá o ficheiro e a linha, `(camada.le, line 5)`.

### 14.1 Recursos Prolog (`.pl`)
Um recurso cujo nome acaba em `.pl` (um ficheiro ou um endereço) é um **recurso
Prolog**. Dá a uma base de conhecimento LE um ficheiro de factos e predicados Prolog,
por exemplo uma tabela grande. O acesso faz-se através de uma *camada fina*, um
pequeno número de modelos e de regras cujas condições são objetivos `prolog` (§15.6):
o programa principal inclui a camada, e esta inclui o ficheiro `.pl`:
```le
a linguagem alvo é: prolog.

a base de conhecimento camada inclui estes recursos:
    codigos_postais.pl.

os modelos são:
    *um código postal* fica em *uma região*.

a base de conhecimento camada inclui:
    um código postal fica em uma região se
        prolog codigo_regiao(o código postal, a região).
```
- **O sistema só guarda as cláusulas do ficheiro; nunca o executa** (nunca usa
  `consult`). Guarda-as num módulo à parte, com um nome tirado do conteúdo do ficheiro,
  que uma sessão de raciocínio importa depois. Durante o carregamento, só respeita três
  diretivas: `dynamic/1`, `discontiguous/1` e `use_module(library(...))`. Retira uma
  diretiva `:- module(...)`, com um aviso, e carrega as cláusulas que se lhe seguem;
  salta todas as outras diretivas, também com aviso. Um ficheiro `.pl` vindo de outro
  sítio não consegue, assim, executar código só por ser incluído.
- **Segurança durante a consulta:** `library(sandbox)` verifica cada objetivo de uma
  condição `prolog` antes de ele correr. A verificação deixa correr os predicados do
  próprio LE, que só leem dados e nada mudam. Uma instalação que confia nos seus
  programas pode desligar a verificação, pondo a opção Prolog `le_sandbox_prolog` a
  `false`.
- **Um só carregamento:** o sistema volta a carregar um ficheiro `.pl` quando a data da
  sua última alteração é mais recente, e obtém um ficheiro `.pl` de um endereço na
  Internet uma vez por execução do servidor. Editar o programa LE não volta, portanto,
  a carregar um ficheiro grande de factos.
- Ver `examples/moreExamples/language/includes/prolog_resources/` (códigos postais:
  programa principal → camada fina → factos `.pl`; em inglês).

### 14.2 Bibliotecas incluídas (`lib/`)
Uma biblioteca é um recurso LE comum guardado em `lib/`. O sistema copia uma biblioteca
para a pasta do programa que a inclui (`le_migration:copy_library/2` faz a cópia para
os tradutores), de modo que um programa e as suas bibliotecas ficam numa só pasta.

**As bibliotecas estão escritas em inglês** e só um programa em inglês as pode incluir
(§14). Um programa em Português Lógico que inclua `temporal` recebe o erro
`unknown_section` na primeira linha da biblioteca. Esta lista diz o que cada biblioteca
oferece; os seus modelos estão na §14.2 de [language.md](language.md).
- **`lib/temporal.le`** (+ `temporal.pl`): datas, períodos e *lock times*: a idade numa
  data, anos, meses e dias inteiros entre duas datas, uma data alguns anos ou meses de
  calendário depois de outra, a pertença a um período, o primeiro e o último dia de um
  mês, o ano, o mês e o dia da semana de uma data, os anos bissextos, os *lock times* da
  Bitcoin, os períodos na forma ISO 8601 (`"P12M"`, `"P20D"`, `"PT72H"`), as datas de
  um ritmo, e os momentos (uma data com hora, `"2026-03-01T14:30"`).
- **`lib/text.le`** (+ `text.pl`): textos: juntar os itens de uma lista, o texto de um
  valor, o comprimento, se um texto contém ou acaba por outro, e as partes de um texto
  separadas por um separador.
- **`lib/maths.le`** (+ `maths.pl`): a potência de um número, que as expressões do LE
  não têm.
- **`lib/feel.le`** (+ `feel.pl`): as funções pré-definidas do FEEL, a linguagem de
  expressões do DMN, que as outras bibliotecas não têm; o tradutor de DMN usa-a.
- **`lib/lists.le`** (+ `lists.pl`): construir uma lista um item de cada vez, em
  qualquer dos sentidos.
- **`lib/deontic.le`**: obrigações, permissões, proibições e direitos: quem está
  obrigado, o que é violado num caso, e a reparação de uma violação.
- **`lib/lomo.le`** (+ `lomo.pl`): as palavras de LOMO, a ontologia de metadados de
  obrigações jurídicas das instituições europeias, e o significado de uma descrição
  LOMO (ver [LOMO e Logical English](../integrations/lomo.md), em inglês).

### 14.3 Cenários de outros ficheiros (`inclui estes cenários:`)
Um programa pode ir buscar os seus cenários e as suas consultas a outro ficheiro, com
um cabeçalho `inclui estes cenários:`.
- **Sintaxe:**
  ```le
  a base de conhecimento taxas inclui estes cenários:
      casos/casos_taxas.
  ```
- **Nomes dos ficheiros:** escrevem-se como em `inclui estes recursos:` (§14). Os
  caminhos, o limite do comprimento da cadeia, a restrição a caminhos locais e a
  extensão `.le` são os mesmos.
- **Comportamento:** o sistema lê cada ficheiro inteiro e guarda os seus cenários e
  consultas, com as linhas `espera`. Guarda também tudo o que `inclui estes recursos:`
  guarda: as regras, os factos, os modelos e a ontologia.
- **Um ficheiro de cenários pode incluir as regras que testa.** Escreva
  `inclui estes recursos:` no ficheiro de cenários; o ficheiro de cenários pode então
  abrir-se e correr sozinho. Quando o programa inclui as mesmas regras, o sistema só as
  lê uma vez.
- **Os cenários de um recurso não entram.** Quando o ficheiro de cenários inclui um
  recurso, o sistema ignora os cenários e as consultas desse recurso. Quando o ficheiro
  de cenários tem a sua própria linha `inclui estes cenários:`, o sistema guarda também
  esses cenários.
- **Ordem:** primeiro os cenários do programa, depois os incluídos. Uma execução que não
  escolhe cenário usa o primeiro.
- **Nomes distintos.** Quando dois cenários, ou duas consultas, têm o mesmo nome, o
  sistema mostra o erro `included_case_clash` na linha `inclui estes cenários:`, com as
  duas posições, por exemplo `at line 11 and at fee_cases.le, line 8`.
- **Testes:** os testes dos cenários incluídos correm com os testes do programa. O
  conjunto de testes (`runTests`) só corre um ficheiro de cenários através do programa
  que o inclui, e não sozinho, porque o ficheiro pode não ter regras próprias. Isto
  vale quando o programa está na mesma pasta que o ficheiro de cenários, ou numa pasta
  acima.
- **O editor:** a lista de cenários mostra os cenários incluídos; **Mostrar definição**
  sobre o nome de um ficheiro abre-o; os problemas de um ficheiro de cenários aparecem
  na linha `inclui estes cenários:`.

Exemplo verificado: o programa
```le
a linguagem alvo é: prolog.

a base de conhecimento taxas inclui estes recursos:
    casos_regras.

a base de conhecimento taxas inclui estes cenários:
    casos/casos_taxas.
```
inclui as regras de `casos_regras.le` e os cenários do ficheiro
`casos/casos_taxas.le`, que por sua vez começa assim:
```le
a linguagem alvo é: prolog.

a base de conhecimento casos taxas inclui estes recursos:
    ../casos_regras.

cenário sócia é:
    ana é sócio.
    taxas espera respostas ["a taxa de ana é 5"].
```
Ver também `examples/moreExamples/language/includes/scenarios/` e
`testing/test_include_scenarios.pl` (em inglês).

### 14.4 Três maneiras de usar o texto de outro ficheiro
Um documento pode usar o texto de outro ficheiro de três maneiras:

| | `inclui estes recursos:` | `estende` | Ficheiro `.lps` companheiro |
|---|---|---|---|
| Onde se usa | LE simples e LE para LPS. | LE para LPS. O LE simples lê a linha, mas só as verificações LPS a usam. | Só no LPS2. |
| Como o documento o pede | Uma secção antes da base de conhecimento. | `a base de conhecimento X estende B.` | O documento não pede nada: o LPS2 usa `foo.lps` com `foo.le` porque os dois ficheiros têm o mesmo nome. |
| Onde está o software | LE2 `le_kbs.pl`, `fetch_resources/3`. | LE2 `le_kbs.pl`, `fetch_base/4`; as verificações estão em `le_lps.pl`. | LPS2 `src/edges/lps_le.pl`. |
| O que o documento recebe | Os modelos, as regras, a ontologia e os recursos do ficheiro; para LPS, também as frases `inicialmente` e as opções. | Só o acordo: os modelos, as leis, as restrições e as regras intemporais. | Cláusulas LPS e Prolog: `display/2`, `findall`, as opções do motor. |
| O que o documento não recebe | Os cenários e as consultas. | Os cenários, as consultas, as frases `inicialmente` e as opções. | — |
| Capacidades especiais | Um recurso `.pl` dá cláusulas Prolog aos objetivos `prolog` (§14.1); só o raciocinador do LE2 as usa, e a tradução para LPS não. | `esta lei substitui a lei L de B.`, e os avisos `lps_replaces` e `lps_extends_clash`. | — |

`inclui estes cenários:` (§14.3) é uma quarta maneira: recebe tudo o que
`inclui estes recursos:` recebe, e ainda os cenários e as consultas. Para LPS, guarda
também as frases `inicialmente` do ficheiro, porque descrevem um caso.

### 14.5 O contexto dos factos: `o contexto dos factos inclui estes recursos:`
Um texto muitas vezes não usa as palavras das regras. Um anúncio de loja diz "T-shirt";
as regras dizem "o tipo da peça é camisola". O **contexto dos factos** é o conhecimento
que liga os dois vocabulários. O sistema só o usa para ler factos de um texto.

**Forma.**
```le
o contexto dos factos inclui estes recursos:
    contexto/palavras_de_vestuario, contexto/presuncoes.
```
- Os nomes escrevem-se como em `inclui estes recursos:` (§14): um caminho relativo ao
  programa ou um endereço na Internet.
- Cada nome é um programa LE comum, um **programa de contexto**, que se pode abrir,
  verificar e testar sozinho.
- Um programa recebe o contexto dos factos que nomeia e também o que os programas que
  inclui nomeiam.

**O que o sistema faz com ele.**
- **O sistema não raciocina com um programa de contexto.** Uma consulta, um teste, uma
  vista e uma exportação do programa dão o mesmo resultado que sem a secção.
- **Escreva em Português…** (no Editor de cenários), o assistente do editor e as
  ferramentas para outros assistentes usam o contexto dos factos assim:
  1. Dão ao leitor (um modelo de linguagem) os modelos de cenário do programa e os
     **modelos anotados** do contexto.
  2. O leitor escreve cada facto que o texto enuncia num modelo de cenário do programa,
     como sem contexto. Escreve também, nos modelos anotados, o que o texto diz, em
     palavras próximas das do texto. Não adivinha factos que o texto não enuncia, nem
     escolhe entre dois valores que o texto dá. A instrução ao leitor tem um exemplo,
     tirado dos programas de contexto: um facto anotado e um facto do programa que o
     contexto dá a partir dele.
  3. O sistema corre cada programa de contexto sobre esses factos, pela ordem da
     secção; cada programa recebe também os factos que os anteriores deram.
  4. O sistema devolve só factos dos modelos de cenário do programa, e não os factos
     anotados.

**Os três tipos de modelos de um programa de contexto.**

| Tipo | O que é | Exemplo |
|---|---|---|
| Modelo anotado | O que um leitor pode escrever a partir de um texto. Marca-se `; indefinido` no programa de contexto. | `*uma coisa* tem o nome *um nome*; indefinido.` |
| Conhecimento próprio | Factos e regras do contexto. | `*um nome* é uma palavra para o tipo *um tipo*.` |
| Modelo partilhado | Um modelo do programa principal, com as mesmas palavras, que as regras do contexto concluem. | `o tipo de *uma peça* é *um tipo*.` |

Os valores de um facto anotado comparam-se em minúsculas, pelo que as palavras de um
programa de contexto se escrevem em minúsculas: `"t-shirt" é uma palavra para o tipo camisola.`

**A origem de cada facto.** Cada facto que um programa de contexto dá traz os
complementos da §17.1: `de acordo com` dá o nome da base de conhecimento do programa de
contexto, `porque` dá o nome da regra, e `confira` dá a passagem do texto que o facto
anotado cita.

**Presunções.** Uma regra sempre verdadeira é uma **ponte** ("PVC é policloreto de
vinilo"). Uma regra verdadeira quando o texto não diz o contrário é uma **presunção**
("uma T-shirt é de tecido leve"). As duas escrevem-se da mesma maneira. Ponha as
presunções num programa de contexto à parte: cada facto diz então que tipo de regra o
deu, e a prova restrita a uma fonte da §17.5 dá duas leituras, sem e com presunções.

**Quando os factos discordam.** O passo de leitura aplica estas regras, que não mudam
o raciocinador:
- **Um facto que o texto enuncia vence um facto que uma regra do contexto dá.** Num
  modelo com um só valor (um modelo de `as funções são:`, §2.4), o sistema não devolve
  um valor dado por uma regra do contexto quando o texto enuncia outro, e mostra uma
  nota.
- **Duas regras do contexto que dão dois valores** de um modelo com um só valor dão
  **alternativas**. O sistema não escolhe: guarda cada valor à parte, com os factos que
  assentam nele, e mostra uma pergunta a quem revê os factos.
- **Dois valores que o texto enuncia** de um modelo com um só valor dão também
  alternativas, cada uma com a sua passagem (só num modelo que um programa de contexto
  também declara).
- **As alternativas dão vários cenários,** cada um com um valor de cada alternativa.
  Quando todos dão a mesma resposta, essa é a resposta; quando dão respostas
  diferentes, cada resposta assenta no seu valor, e a explicação mostra-o. A operação
  `applyFactsBackground` dá as alternativas, e o diálogo de **Escreva em Português**
  mostra a pergunta e põe no cenário só os factos com um valor.
- Para pôr uma regra do contexto à frente de outra, escreva a ordem no programa de
  contexto: uma cascata `caso contrário` (§17.2), ou uma condição sobre os factos
  anotados.

**O verificador** mostra estes avisos na linha da secção:

| Aviso | Significado |
|---|---|
| `background_missing` | O sistema não encontra ou não consegue carregar um programa de contexto. |
| `background_decides` | Uma regra do contexto conclui um modelo que as regras do programa concluem, como uma posição pautal ou um código. Um contexto não pode decidir a resposta. |
| `background_unread_value` | Uma regra do contexto conclui um valor que nenhuma regra do programa lê. |
| `background_unused_noted` | Nenhuma regra do contexto lê um modelo anotado. |
| `background_shares_nothing` | O contexto não conclui nenhum modelo do programa. |
| `background_without_source` | Uma regra do contexto não tem fonte (`com proveniência`). |

**Estado em Português Lógico.** O sistema lê a secção e verifica-a (os avisos acima
aparecem), e um programa de contexto em português carrega-se e testa-se como qualquer
outro. O passo de leitura também funciona em português: aplicado a factos anotados em
português, devolve os factos que o contexto deriva (`o tipo de artigo um é camisola, de
acordo com fundo, …`). Os exemplos completos estão em inglês, em
`examples/moreExamples/language/includes/facts_background/`.

### 14.6 Ontologias publicadas (`examples/ontologies/`)
Uma **ontologia** é uma tabela publicada de palavras e das ligações entre elas, das
quais a mais importante é "é um tipo de": um mocassim é um tipo de sapato, e um sapato
é um tipo de calçado. Um programa pode usar uma ontologia para o significado geral de
uma palavra e reservar as suas próprias palavras para os sítios onde um texto dá um
significado mais específico.

O LE2 tem uma ontologia, o **WordNet** (Open English WordNet 2025,
https://en-word.net, licença Creative Commons Attribution 4.0), um dicionário de
**inglês**. A camada que a dá a um programa, `examples/ontologies/wordnet.le`, é um
programa em inglês e só um programa em inglês a pode incluir (§14): **um programa em
Português Lógico não tem ontologia publicada.** A §14.6 de [language.md](language.md)
descreve os modelos de `wordnet.le`, a cache (`tmp/ontologies/` ou a pasta da variável
de ambiente `LE_ONTOLOGY_DIR`), a instalação antecipada
(`swipl -g "use_module(le_ontology), ontology_install(wordnet)" -t halt`) e o módulo
`le_ontology.pl`, cujos predicados uma condição `prolog` (§15.6) também pode chamar.

## 15. Extensões LE
Esta secção trata de construções para além das anteriores. Três delas são LE nuclear e
este documento descreve-as: as regras `apenas se` (§15.1), os rótulos de regras com a
sua proveniência (§15.5) e os objetivos `prolog` embutidos (§15.6). As outras, marcadas
**[requer le_extensions.pl]**, são as orações relativas com `qual` (§15.2), `a menos que`
dentro das condições (§15.3), as alternativas agrupadas (§15.4), os corpos numerados
(§15.5) e o encadeamento preposicional (§15.7). Dependem do módulo proprietário
`le_extensions.pl`, instalado onde o Logical English está disponível como serviço
alojado. Sem esse módulo, o sistema não lê estas construções, e convém preferir as
formas nucleares. A referência inglesa destas construções é
[extensions.md](extensions.md), com os mesmos números de secção. Todos os exemplos
desta secção foram verificados em português com o módulo instalado.

### 15.1 Regras `apenas se` (condições necessárias)
`Cabeça apenas se Corpo.` (sinónimo: `somente se`) diz que Corpo é uma condição
**necessária** de Cabeça: é a regra lida no sentido inverso. O sistema transforma a
frase na regra *"oposto-da-Cabeça se não é o caso que Corpo"*:
- Quando o modelo da cabeça declara uma forma `; oposto:`, a regra derivada conclui essa
  forma, e o programa pode dizer diretamente `não pagaremos X` quando falha uma condição
  do pagamento.
- Sem oposto declarado, a conclusão é a negação simples da cabeça.
```le
os modelos são:
    casarei com *uma mulher*; oposto: não casarei com *uma mulher*.
    amo *uma mulher*.

casarei com uma mulher se a mulher é "Alice".        % condição suficiente
casarei com uma mulher apenas se amo a mulher.       % condição necessária:
                                                     % não casarei com M se
                                                     % não é o caso que amo M
```
Uma regra `se` comum dá uma condição suficiente; uma regra `apenas se` funciona como
uma restrição e produz conclusões negativas. Ver
`examples/moreExamples/language/negation/only_if.le` (em inglês).

### 15.2 Orações relativas com `qual` **[requer le_extensions.pl]**
`qual` continua uma condição com uma oração sobre a **última variável** da condição
anterior, sem repetir um nome:
```le
uma pessoa é antepassado de uma outra pessoa
    se a pessoa é progenitor de um filho
    qual é antepassado de a outra pessoa.
```
Aqui, `qual` = `o filho`. Na **cabeça de uma regra ou num facto**, a cabeça fica só com
a parte anterior ao primeiro `qual`, e cada oração `qual` torna-se uma condição:
```le
cobriremos um custo
    qual é relativo a um dano
    qual é causado por um cano rebentado
se não é o caso que
    o dano é causado por desgaste.
```

### 15.3 `a menos que` dentro das condições **[requer le_extensions.pl]**
A forma nuclear é `Cabeça se Corpo a menos que Condição.` (§4). A extensão aceita
também `a menos que` (ou `e a menos que`, `salvo se`, `e salvo se`) **dentro** do
corpo, na própria linha ou à frente de um bloco indentado, com o significado de
`e não é o caso que <as condições>`:
```le
pagaremos um sinistro se
    o sinistro é coberto
    e a menos que
        o sinistro é fraudulento.
```

### 15.4 Alternativas agrupadas: `uma das seguintes:` / `alguma das seguintes:` / `pelo menos uma das seguintes:` / `todas as seguintes:` **[requer le_extensions.pl]**
Uma linha do corpo formada por um destes conectivos agrupa as linhas indentadas por
baixo dela. `uma das seguintes`, `alguma das seguintes` e
`pelo menos uma das seguintes` ligam essas linhas com `ou`; `todas as seguintes`
liga-as com `e`. As formas masculinas também se aceitam (`um dos seguintes`,
`algum dos seguintes`, `pelo menos um dos seguintes`, `todos os seguintes`). Cada linha
diretamente indentada por baixo é uma alternativa com a sua própria estrutura:
```le
um requerente é elegível se
    uma das seguintes
        o requerente é pobre
        todas as seguintes
            o requerente está doente
            não é o caso que
                o requerente tem outro rendimento.
```
Num corpo numerado (§15.5), um item pode ser uma negação
(`2. não é o caso que o requerente tem outro rendimento.`), com a frase negada na linha
do item ou nos seus subitens; um item `todas as seguintes:` liga os seus subitens com
`e`.

### 15.5 Rótulos de regras e proveniência **[a numeração requer le_extensions.pl]**
Uma regra pode ter um rótulo: `regra <nome>: Cabeça se ...`. O rótulo torna-se o
identificador da regra, que `le_source_element/3` e `le_source_info/4` mostram (§13).
Um rótulo pode também dizer de onde vem a regra; isto é LE nuclear e não precisa de
extensão. O rótulo nomeia um documento e, se possível, um sítio nesse documento:
```le
regra r1 com proveniência a apólice em cláusula 4, confira "pagamos danos acidentais":
um sinistro é pagável
    se o sinistro é por um dano
    e o dano é acidental.
```
Escreva `com proveniência <documento>`. O documento é um nome, ou um texto entre aspas
como um endereço (`com proveniência "https://example.org/lei.html#s2"`). Depois do
documento pode vir `em <localizador>` (também `na`, `no`: `em cláusula 4`) ou
`, confira "<passagem>"` (também `confer`), uma citação do documento (§17.1). O sistema
aceita aqui também os complementos de um facto (`de acordo com`, `conforme consta em`,
`porque`) e regista a proveniência como `le_rule_provenance(ID, Prov)`, com a mesma
forma que para um facto. A proveniência não muda nada na prova; as explicações e o
editor mostram-na (§17.1.4). O cabeçalho de uma tabela de decisão aceita a mesma
adição (`a tabela escalões é, com primeira correspondência, com proveniência a lei:`),
que o sistema regista com o identificador da tabela, `table_<nome>`.

Com a extensão, um corpo introduzido por `se:` pode escrever-se como uma lista numerada
que reproduz uma cláusula de uma lei ou de um contrato, com `; e` ou `; ou` no fim de
cada item:
```le
regra jd:
um requerente é aceite se:
1. uma das seguintes:
1.1. o requerente é pobre; ou
1.2. o requerente está doente; e
2. não é o caso que o requerente tem outro rendimento.
```
Cada condição numerada fica acessível pelo seu designador hierárquico, através de
`le_source_element(IdRegra, Designador, Objetivo)`. Sem o módulo, o sistema assinala a
regra com o erro `numbered_body_unlicensed` e lê-a como nunca verdadeira.

### 15.6 Objetivos Prolog embutidos
Uma condição da forma `prolog <objetivo>` corre um objetivo escrito diretamente em
Prolog. Vários objetivos põem-se entre parênteses: `prolog (g1, g2)`. Dentro do
objetivo, uma variável LE escreve-se como uma expressão `o <nome>` ou `a <nome>`, como
um marcador `*um nome*` ou como um identificador em MAIÚSCULAS, e recebe o valor que o
objetivo lhe encontrar. Estes objetivos usam muitas vezes os predicados de sistema da
§13, e um programa usa assim também um recurso Prolog (§14.1):
```le
um sinistro tem identificador um id
    se o sinistro é pagável
    e prolog le_my_id(o id).

um código postal fica em uma região se
    prolog codigo_regiao(o código postal, a região).
```
- **Segurança:** `library(sandbox)` verifica cada objetivo `prolog` antes de ele correr
  (§14.1). Quando a verificação rejeita um objetivo, a consulta para com um erro.
- **Explicações** mostram o objetivo como um passo pré-definido. As outras linguagens
  alvo não correm estes objetivos; o s(CASP) assinala-os como não suportados
  ([scasp.md](scasp.md)).
- **Respostas guardadas:** o verificador assinala um modelo memorável (§2.5) cujas
  regras usam um objetivo `prolog` (`memorable_calls_prolog`), porque um objetivo que
  muda algo noutro sítio pode desatualizar as respostas guardadas.

Ver `examples/moreExamples/language/prolog/prolog_call.le`,
`language/includes/prolog_resources/` e `language/rules/rule_id_test.le` (em inglês).

### 15.7 Encadeamento preposicional **[requer le_extensions.pl]**
A marca `; preposicional` e o seu uso encadeado estão descritos na §2.2. O
*encadeamento* propriamente dito, isto é, omitir o primeiro argumento para que uma
frase se expanda numa conjunção de condições, é obra do módulo de extensões. Sem ele,
o sistema lê a frase encadeada de `examples/pt/dobragem.le` como um só modelo com
argumentos compostos e dá o aviso `unmarked_meta_template`.

## 16. Humanizar o LE
Os juristas e outros especialistas leem programas LE mais vezes do que os escrevem. As
orientações seguintes usam as construções anteriores para manter um programa próximo
de um texto comum:

- **Use `apenas se` para as condições necessárias.** Um texto de apólice diz "só
  pagaremos se o prémio tiver sido pago"; escreva exatamente isso, e declare a forma
  `; oposto:` natural, para que a conclusão negativa derivada tenha as palavras que o
  autor do texto usaria (`não pagaremos ...`).
- **Use adições preposicionais para encadear numa só frase.** Declare
  `; preposicional` nas relações que funcionam como complementos preposicionais. Uma
  condição pode então ser
  `faremos um pagamento ao abrigo de esta apólice relativo a um sinistro`, em vez de
  três frases pouco naturais que repetem o sujeito.
- **Use `qual` para continuar uma ideia.**
  `um progenitor de um filho qual é antepassado do descendente` dispensa um segundo
  nome de variável inventado e repetido.
- **Use `a menos que` para as exceções.** Quando o texto fonte dá uma condição como
  exceção, `a menos que o sinistro é fraudulento` lê-se muito melhor do que
  `e não é o caso que o sinistro é fraudulento`.
- **Use blocos `uma das seguintes:` / `todas as seguintes:`** para listas de
  alternativas, em vez de linhas `ou` em vários níveis, sobretudo quando o texto fonte é
  ele próprio uma lista.
- **Siga a estrutura do documento fonte:** dê a cada regra um rótulo `regra <rótulo>:`
  tirado da cláusula que codifica, use corpos numerados quando a cláusula é uma lista
  numerada, agrupe as regras com `secção ... é:` ou com o cabeçalho dos anexos, e cite a
  cláusula num comentário `%` ou com `com proveniência`. Um leitor que encontra a origem
  de cada regra lê o programa com mais facilidade.
- **Declare formas `; sinónimo:`**, para que um facto, uma linha de cenário e uma
  consulta usem as palavras mais naturais no seu sítio. Uma explicação mostra cada
  frase com as palavras com que foi escrita.
- **Mantenha as palavras dos modelos próximas do texto fonte,** e deixe as palavras
  ignoráveis (um, uma, o, a, são...) tratar da gramática. Prefira vários modelos curtos,
  cada um com as partes bem visíveis, a um modelo do tamanho de uma frase inteira, que
  esconde a lógica.
- **Diga como o programa sabe cada afirmação:** `; assumível` para um juízo pericial,
  `; julgado` para a decisão de uma pessoa, `; indefinido` para os dados de um caso. O
  leitor vê logo que afirmações são evidência, quais são decisões de uma pessoa e quais
  as regras calculam.
- **Dê aos indivíduos nomes com significado:** constantes descritivas sem determinante
  (`sinistro um`, `lesão no pulso`, `Reino Unido`), que aparecem tal e qual nas
  respostas e nas explicações.

## 17. Construções para decisões regulatórias
Esta secção trata das construções para programas que aplicam regras escritas a casos
registados. Um programa assim tem a forma de uma decisão regulatória: a regra é
aplicável? Qual é a resposta à única questão contestada? O que se segue? Cada facto tem
uma fonte, e uma pessoa decide a questão contestada.

Os exemplos estão em `examples/regulatory/`, quase todos em inglês.
`eu261_integration.le` usa todas estas construções em conjunto, sobre os factos do
acórdão Wallentin-Hermann do Tribunal de Justiça da União Europeia.
`examples/regulatory/customs/` classifica mercadorias numa pauta aduaneira, e
`examples/regulatory/medicare/` reúne as 58 políticas de cobertura do Medicare para
equipamento médico duradouro. Estas duas aplicações são exemplos, fornecidos "tal como
estão", e não constituem aconselhamento; o primeiro comentário de cada programa di-lo
por extenso. Em português há dois programas sobre legislação portuguesa: os deveres do
mediador de seguros antes do contrato
(`examples/regulatory/pt_distribuicao_seguros/deveres_do_mediador.le`) e a prestação
social única (`examples/regulatory/pt_prestacao_social_unica/prestacao_social_unica.le`).
Os exemplos desta secção foram verificados em português.

### 17.1 Complementos de proveniência e modelos julgados
A **proveniência** de um facto diz de onde ele vem: quem o afirma, em que documento e
porquê. Esta secção dá as construções que registam a proveniência, e a adição
`; julgado` para as questões que uma pessoa decide:

| Subsecção | Construção |
|---|---|
| 17.1.1 | `<facto>, de acordo com …, conforme consta em … em …, porque "…", confira "…"` |
| 17.1.2 | `cenário <nome> é, conforme consta em <documento>:` |
| 17.1.3 | `os factos do cenário exigem proveniência.` |
| 17.1.4 | `<documento> está publicado em "<endereço>"` e `o texto de <documento> está em "<endereço>"` |
| 17.1.5 | `<modelo>; julgado.` |
| 17.1.6 | Os valores que as regras testam num lugar, e o aviso `unread_value` |

#### 17.1.1 Complementos depois de um facto: `de acordo com`, `conforme consta em`, `porque`, `confira`
**Forma.**
```
<facto>, <complemento>, <complemento>, … .
```
Um **complemento** é uma das quatro formas da tabela, depois de uma vírgula, por
qualquer ordem. Um facto de cenário e um facto da base de conhecimento podem ter
complementos.

| Complemento | Significado |
|---|---|
| `de acordo com <fonte>` (ou `segundo <fonte>`) | Quem afirma o facto: uma parte, uma testemunha, um tipo de documento, um serviço, um tribunal. `<fonte>` é uma constante comum. |
| `conforme consta em <documento> em <localizador>` (também `conforme consta no`, `conforme consta na`; localizador com `em`, `na` ou `no`) | Onde o facto está escrito. `em <localizador>` é opcional. |
| `porque "<texto>"` | A razão do facto. |
| `confira "<passagem>"` (ou `confer`) | Uma citação da passagem do documento que afirma o facto. O documento é o de `conforme consta em`, ou o documento por omissão do cenário (§17.1.2). |

- Os complementos podem começar na linha do facto ou na linha seguinte; no segundo
  caso, a linha do facto acaba com a vírgula.
- Uma vírgula que *não* é seguida de uma palavra de complemento continua a fazer parte
  do facto, como de costume.
- Um facto sem `de acordo com` tem por fonte o seu documento.

**Significado.** Os complementos **não mudam a prova**: um facto com complementos tem
nas respostas o mesmo efeito que o mesmo facto sem eles. O sistema guarda os
complementos com o facto, e uma **explicação** mostra um facto provado com os seus
complementos, tal como foram escritos. (Para programadores: a forma Prolog deste
registo é `le_provenance(Facto, Fonte, Documento, Localizador, Justificação)`, com
`none` para uma parte que o facto não dá.)

**Exemplo.**
```le
cenário ano_2025 é:
    a encomenda de rui pesa 4 kg,
        de acordo com o transportador, conforme consta em a guia em página 2,
        porque "pesado no armazém".
```
Uma explicação que use este facto mostra
`a encomenda de rui pesa 4 kg, de acordo com o transportador, conforme consta em a guia em página 2, porque "pesado no armazém"`.

#### 17.1.2 O documento por omissão de um cenário: `cenário <nome> é, conforme consta em <documento>:`
**Forma.**
```
cenário <nome> é, conforme consta em <documento>:
```
**Significado.** `<documento>` é o **documento por omissão** do cenário, que se aplica
a cada facto do cenário assim:
- um facto sem complementos tem o documento por omissão;
- um facto cujos complementos não nomeiam documento (`confira`, `de acordo com`,
  `porque`) tem o documento por omissão;
- um facto com o seu próprio `conforme consta em` tem o seu próprio documento.

**Exemplo.** Um cenário tira muitas vezes todos os factos de um só documento. O
cabeçalho nomeia-o uma vez, e cada facto aponta só a sua passagem:
```le
cenário um é, conforme consta em o processo:
    s1 é por d1, confira "o cano rebentou".
    d1 é acidental, de acordo com o perito, porque "não havia corrosão".
```

#### 17.1.3 Proveniência obrigatória: `os factos do cenário exigem proveniência.`
**Forma.** `os factos do cenário exigem proveniência.` (também
`os fatos do cenário exigem proveniência.`). A frase vale para todo o programa e
escreve-se depois da linha da linguagem alvo.

**Significado.** Cada facto de cenário sem complemento dá o aviso
`fact_without_provenance`. As respostas não mudam.

#### 17.1.4 Onde está um documento: `está publicado em` e `o texto de … está em`
**Forma.** Um documento citado por um facto é uma constante comum (`a lei`,
`o formulário`) ou um texto entre aspas, como um endereço. Dois modelos de sistema dão a
localização de um documento:
```
<documento> está publicado em "<endereço>".
o texto de <documento> está em "<endereço>".
```
(também `está publicada em`).

**Significado.**
- `está publicado em` dá a página que um leitor abre.
- `o texto de … está em` dá o texto simples do documento: um ficheiro na pasta do
  programa, ou um endereço na Internet. O sistema procura o ficheiro só na pasta do
  programa, nunca fora dela. Num endereço, lê o campo `text` de uma resposta em JSON (um
  formato comum de dados trocados entre programas); quando a resposta é uma página web,
  lê o texto da página. Um ficheiro PDF não serve.
- Nenhum dos dois factos precisa de proveniência própria.

**Exemplo.**
```le
a lei está publicada em "https://example.org/lei".
o texto de a lei está em "fontes/lei.txt".
```

**Efeitos.** Com os dois factos:
- **O verificador confere cada citação.** Procura a passagem de um complemento
  `confira` no texto do documento, quando esse texto é um ficheiro na pasta do programa
  ou numa pasta abaixo dela. Ignora diferenças de espaços, de espaços inquebráveis, de
  maiúsculas e minúsculas, e entre aspas e apóstrofos tipográficos e simples (’ e ').
  Dá o aviso `quote_not_found` quando não encontra a passagem, e o aviso
  `text_not_read` quando não consegue ler o ficheiro, por exemplo porque o endereço sai
  da pasta do programa (`../fontes/lei.txt`); nesse caso, não verifica as citações desse
  documento. Um localizador entre aspas, como `em "secção 4, alínea a)"`, é um sítio, e
  não uma citação: o verificador não o procura.
- **As explicações mostram a fonte.** Cada passo de uma explicação provado por um facto
  citado ou por uma regra com rótulo leva a sua proveniência, e o editor marca-o com um
  distintivo **§**. Um clique no distintivo abre o visualizador de fontes, que mostra o
  texto do documento com a passagem citada realçada; **Abrir original** abre o endereço
  publicado, na citação. A vista executiva lista os passos citados de uma resposta, cada
  um com a sua citação. (Para programadores: o passo tem o campo
  `provenance: {source, document, locator, quote, rationale, url, text}`, mais `rule`
  para uma regra e `plain`, a frase sem os complementos. A operação `documentText` do
  servidor dá o texto de um documento. Quando o endereço publicado não tem âncora
  própria, o editor acrescenta um fragmento `#:~:text=` para que o navegador vá até à
  citação.)
- **O editor abre a fonte a partir do programa.** O menu de contexto do editor tem
  **Mostrar o texto original** em cada linha que cita um documento com endereço: um
  facto com proveniência, o rótulo `com proveniência` de uma regra ou tabela e as linhas
  por baixo dele, um cenário "conforme consta em" um documento (o cabeçalho e os
  factos), e uma frase `… está publicado em` ou `o texto de … está em`. O editor abre o
  mesmo visualizador, na passagem que a linha cita; quando só o endereço publicado é
  conhecido, abre essa página. Numa linha de um cenário com documento por omissão que
  nomeia o seu próprio documento, o editor abre o documento da linha. (Para
  programadores: a resposta que carrega o programa lista estas linhas em `citations`, e
  a operação `provenanceAt` dá o documento da linha onde está o cursor.)

#### 17.1.5 Modelos julgados: `<modelo>; julgado.`
**Forma.** `<modelo>; julgado.` Os sinónimos são `; julgada`, `; avaliativo` e
`; avaliativa`.

**Definições.**
- Uma frase de um modelo julgado é um **juízo**.
- Num modelo com dois ou mais lugares, o **último lugar guarda a decisão**. Os valores
  dos outros lugares dizem sobre o que é a decisão: o **objeto** da decisão. Dois juízos
  com o mesmo objeto e decisões diferentes são duas decisões diferentes sobre o mesmo
  objeto.
- Num modelo com um só lugar, o juízo é a frase inteira, sem lugar de decisão à parte.

**Significado.** Uma pessoa decide os juízos; as regras não os calculam.
1. Um juízo é verdadeiro quando um facto o enuncia, em geral num cenário, com
   proveniência (§17.1.1).
2. Um juízo que nenhum facto enuncia pode ser uma **suposição** de uma resposta, como
   num modelo assumível (§2.1.4). A resposta lista-o então entre os seus desconhecidos,
   e uma explicação mostra-o com as palavras *(julgamento necessário)*, por exemplo
   `o uso principal de o balde é uso doméstico (julgamento necessário)`.
3. A regra 2 tem uma exceção: quando um facto enuncia uma decisão para um objeto, outra
   decisão para o mesmo objeto não pode ser suposta.
4. Um juízo suposto tem sempre a decisão que uma condição de uma regra nomeia.
5. Uma resposta assume no máximo uma decisão por objeto. Uma resposta que precisaria de
   duas decisões diferentes sobre o mesmo objeto não é dada.
6. Uma condição `não é o caso que` sobre um juízo que ninguém fez é verdadeira sob a
   condição de o juízo ser falso (§2.1.4, *Negação*).
7. Uma tabela `com primeira correspondência` que lê um juízo que ninguém fez dá uma
   resposta por linha, cada uma com a decisão que a linha nomeia. Uma linha com
   `qualquer` assume uma decisão que as linhas anteriores não nomeiam, e a resposta diz
   as decisões que exclui.

**Verificações.**
- Uma regra que conclui um modelo julgado é um **erro** (`judged_with_rules`): uma
  pessoa decide a questão, e uma regra não a pode calcular.
- Um juízo num cenário sem `de acordo com` nem `porque` dá o aviso
  `judgment_without_provenance`: uma decisão registada tem de dizer quem a tomou, ou
  porquê.

**Exemplo.** Um funcionário aduaneiro decide o uso principal de uma mercadoria:
```le
os modelos são:
    *um bem* é tributado a *uma taxa*.
    *um bem* é importado; indefinido.
    o uso principal de *um bem* é *um uso*; julgado.

a base de conhecimento pauta inclui:

um bem é tributado a 5
    se o bem é importado
    e o uso principal de o bem é uso doméstico.

um bem é tributado a 10
    se o bem é importado
    e o uso principal de o bem é uso industrial.
```
O objeto da decisão é um bem; a decisão é um uso, como uso doméstico.
1. **Uma pessoa registou a decisão.** Um cenário tem os factos `o balde é importado.` e
   `o uso principal de o balde é uso doméstico, de acordo com a alfândega.` A consulta
   `qual bem é tributado a qual taxa` responde só `o balde é tributado a 5`: a taxa 10
   não é resposta, pela regra 3.
2. **Ninguém registou ainda uma decisão.** Há duas respostas,
   `o balde é tributado a 5` e `o balde é tributado a 10`, cada uma com o juízo de que
   depende como desconhecido: `o uso principal de o balde é uso doméstico` na primeira,
   `o uso principal de o balde é uso industrial` na segunda.

**Ponha a decisão no último lugar.** Só o último lugar é a decisão, pelo que o modelo
`*um bem* é *um tipo*; julgado.` não serve em geral: com ele, o juízo
`o balde é um recipiente` torna impossível o juízo `o balde é um artigo de plástico`,
porque o tipo está no último lugar. Um bem pode ser de vários tipos, e uma pessoa
decide cada um separadamente. Dê então à decisão um lugar próprio, depois do bem e do
tipo:
```le
    a classificação de *um bem* como *um tipo* é *uma decisão*; julgado.
```
Este modelo tem três lugares: o bem, o tipo e a decisão (por exemplo `aceite` ou
`rejeitada`). O objeto de cada decisão é uma combinação de um bem e de um tipo, e uma
regra nomeia a decisão de que precisa:
`a classificação de o bem como recipiente é aceite`.

**`; julgado` e `; assumível`.** Em lógica, um modelo julgado é um modelo assumível
(§2.1.4) com uma restrição de integridade (§3.3): uma decisão por objeto. No exemplo
acima, esta restrição tem o mesmo efeito nas respostas:
```le
não pode ser verdade que
    o uso principal de um bem é um uso
    e o uso principal de o bem é um segundo uso
    e o uso é diferente de o segundo uso.
```
Num modelo julgado de um só lugar, não há diferença nas respostas. `; julgado` não
deixa, portanto, um programa provar mais: diz ao leitor que uma pessoa decide a questão
e que as regras não a calculam, acrescenta as duas verificações acima e as palavras
*julgamento necessário* numa explicação, e as vistas (§17.10) mostram os juízos à
parte dos outros factos. Sem `; julgado`, a restrição tem de se escrever à mão para cada
modelo, e as verificações não se fazem.

#### 17.1.6 Os valores que as regras testam num lugar
**Definição.** Para cada lugar de um modelo de cenário, os **valores esperados** são os
valores que as regras do programa testam nesse lugar. O sistema encontra-os nas
condições das regras que usam o modelo:
- uma constante que uma condição escreve no lugar (as células de uma coluna de uma
  tabela de decisão são constantes destas);
- os factos de outra relação que uma condição liga ao lugar por uma variável partilhada;
- os membros de uma lista com que uma condição compara o lugar (`está em [...]`);
- os valores que as regras testam num lugar da conclusão de uma regra, quando a regra
  passa o valor do lugar a essa conclusão.

**Efeitos.**
- Os formulários de factos do editor, no Editor de cenários e nas Variações de cenário,
  sugerem os valores esperados do lugar, e a instrução que extrai factos de um documento
  também os lista.
- O verificador dá o aviso **`unread_value`** quando um facto de cenário tem, num lugar,
  um valor que nenhuma regra, facto ou linha de tabela usa, e um valor esperado desse
  lugar se parece com ele. Um valor que não se parece com nenhum valor esperado, como uma
  descrição livre ou um nome, não é assinalado.

**Exemplo.** As regras testam a construção do tecido de um artigo com os valores
`tricotado`, `tecido` e outros. O facto de cenário
`a construção do tecido de artigo A é tricot` dá o aviso `unread_value`, com a pergunta
"Queria dizer tricotado?".

Ver `examples/regulatory/judged_damage.le` e os programas da alfândega e do Medicare
(`examples/regulatory/customs/`, `examples/regulatory/medicare/`), em que cada regra,
tabela e facto cita a sua passagem.

### 17.2 Cascatas `caso contrário`
Uma linha de condições que **começa** por `caso contrário` (ou `senão`) inicia uma
nova alternativa. `caso contrário` liga com menos força do que `e` e `ou`, pelo que todo
o texto anterior, no mesmo bloco, é a alternativa anterior.
```le
a taxa de desconto para um cliente é uma taxa
    se o cliente é sócio e a taxa é 20
    caso contrário o cliente é estudante e a taxa é 10
    caso contrário a taxa é 0.
```
`A caso contrário B` significa `A`, ou então `B`, mas só quando `A` falha. O sistema
transforma o par em `A ou (não é o caso que A, e B)`: a falha de todas as alternativas
anteriores é a guarda de cada alternativa, e aplica-se exatamente uma delas. Detalhes:
- **A guarda são as condições da alternativa anterior.** Algumas condições só fixam um
  resultado, como `e a taxa é 20`, que dá um valor a uma variável que nenhuma outra
  condição da alternativa usa. O sistema não põe uma condição destas na guarda, e a
  pergunta "a taxa de desconto para ana é 10?" não passa a guarda só porque 10 não é 20.
  O sistema decide isto apenas pelas palavras: toma uma variável por resultado sempre
  que nenhuma outra condição da alternativa a usa, mesmo que a regra lhe tenha dado um
  valor *antes* da cascata. Assim, quando uma alternativa acaba com um teste de uma
  variável destas (`… e o código é igual a "X"`), a guarda da alternativa seguinte não
  tem esse teste. Escreva o teste com a constante primeiro (`"X" é igual a o código`),
  e a guarda mantém-no.
- **Decida um caso de cada vez.** A guarda funciona quando o sistema falha a prova de
  alguma coisa, pelo que as suas variáveis têm de ter valor antes de o sistema chegar à
  cascata. Encontre primeiro o indivíduo, por exemplo na regra que usa esta:
  `se o cliente é um cliente e a taxa de desconto para o cliente é a taxa`. Depois
  deixe a cascata decidir.
- **Disposição.** Só uma linha que *começa* pela palavra-chave é uma linha de cascata;
  `o sinistro está de outro modo coberto` é uma frase comum. Num bloco aninhado (por
  exemplo, por baixo de `não é o caso que`), a indentação delimita a cascata, como as
  outras condições. Uma linha como `o cliente é sócio e a taxa é 20`, cuja totalidade só
  corresponde a um padrão geral (`... é um ...`, `... é ...`, ou uma comparação como
  `... = ...`) e cujas partes correspondem cada uma por si, é dividida no seu `e`, de
  cada lado do padrão geral que incluía o `e`. Uma alternativa numa só linha tem assim o
  mesmo significado que a mesma alternativa em duas linhas.
- **As explicações** mostram uma guarda que falhou como uma negação que aponta para a
  linha `caso contrário`: `não é o caso que rui é sócio`.

Ver `examples/regulatory/otherwise_table.le` (em inglês).

### 17.3 Tabelas de decisão
Uma **tabela de decisão** escreve uma relação como uma grelha, com uma coluna por
argumento e uma linha por caso. Uma tabela pertence ao ÚNICO modelo cujas palavras lhe
dão o nome: o modelo diz `segundo a tabela <nome>`, e a tabela diz
`a tabela <nome> é`:

```le
os modelos são:
    o custo de envio para um peso de *um número* kg é *um custo* segundo a tabela envio.

a tabela envio é, com primeira correspondência:
    escalão | peso kg          | custo
    p       | <= 1             | 5
    m       | > 1 e <= 10      | 12
    g       | > 10             | 30
```

Cada linha lê-se como uma regra: a linha `m` diz *o custo de envio para um peso de um
peso kg é 12 se o peso > 1 e o peso <= 10*. O sistema também transforma a linha nessa
regra, pelo que uma consulta, uma explicação e o verificador veem regras comuns sobre
`o custo de envio …`. A grelha acrescenta o que as regras não dizem num só sítio: a
ordem pela qual o sistema tenta as linhas, e o que fazer quando mais do que uma linha se
aplica (a **política de correspondência**, abaixo).

**Onde se escreve uma tabela.** Em qualquer sítio onde se pode escrever uma regra:
numa secção própria, como acima, entre as regras de uma base de conhecimento, ou entre
os factos de um cenário, com a mesma indentação dos factos. A tabela acaba na primeira
linha que não é uma linha da tabela, isto é, a primeira linha sem `|`, e as regras ou os
factos seguintes continuam como antes.

Uma tabela num **cenário** faz parte desse cenário, tal como os seus factos: só responde
enquanto esse cenário está carregado, e **substitui** uma tabela com o mesmo nome escrita
noutro sítio. Um caso pode assim trazer as suas próprias taxas, a sua lista de preços, o
seu calendário:

```le
cenário ano_2025 é:
    a encomenda de rui pesa 4 kg.
    a tabela envio é, com primeira correspondência:
        escalão | peso kg  | custo
        único   | qualquer | 7
```

Só uma tabela **indentada**, com a mesma indentação dos factos, faz parte de um
cenário. Uma tabela encostada à margem depois de um cenário é uma secção à parte, a
tabela de todo o programa.

Uma tabela de **uma só coluna** é a exceção: sem `|`, o sistema não distingue as suas
linhas das frases comuns, e as linhas continuam até à secção seguinte. Escreva uma tabela
assim numa secção própria.

**Consultar a tabela.** `segundo a tabela envio` faz parte das palavras do modelo, pelo
que uma regra (ou uma consulta) que usa a tabela também as escreve:

```le
o custo de envio para um cliente é um custo
    se a encomenda de o cliente pesa um número kg
    e o custo de envio para um peso de o número kg é o custo segundo a tabela envio.
```

**A linha de cabeçalho.** Escreva `a tabela <nome> é` e depois estas partes, por esta
ordem, todas opcionais:

| Escrito | Significado |
|---|---|
| `carregada de <ficheiro>.csv` (também `carregada a partir de`) | as linhas estão num ficheiro CSV (valores separados por vírgulas), e não na secção (*Linhas num ficheiro*, abaixo) |
| `, com primeira correspondência` / `, com correspondência única` / `, com todas as correspondências` | a política de correspondência: o que fazer quando mais do que uma linha se aplica. Sem política escrita, vale `com correspondência única`. |
| `, com proveniência <documento>` | o documento que a tabela codifica, como numa regra com rótulo (§15.5); é também o documento das passagens de uma coluna `confira` |

Por fim, escreva `:`. A proveniência pode dar a passagem que a tabela inteira
transforma em regras, como a de uma regra:
`, com proveniência <documento>, confira "<passagem>"`.

**Colunas e argumentos.** As colunas são os argumentos do modelo, **pela ordem**. A
tabela conclui a **última** coluna; as anteriores são os dados que a tabela recebe. Duas
colunas não são argumentos:

- **O nome da linha**, numa coluna a mais, à esquerda. Uma explicação cita então a
  linha por esse nome (`linha m da tabela envio`); sem essa coluna, cita o número da
  linha (`linha 2`).
- **Uma coluna de citação**, em qualquer posição (*Citar uma passagem por linha*,
  abaixo).

O sistema assinala `table_arity_mismatch` quando as outras colunas não correspondem aos
argumentos do modelo.

**O que uma célula pode dizer.** Uma célula de uma coluna de **entrada** diz o que esse
argumento tem de ser:

| Célula | Corresponde a |
|---|---|
| um valor: `seda`, `5`, `"De seda"`, `2026-08-31` | esse valor, lido exatamente como as mesmas palavras num cenário |
| nada, `-` ou `qualquer` | qualquer valor: a coluna não põe condição nesta linha |
| `seda ou lã ou algodão` | um desses valores |
| `> 1 e <= 10` | uma condição: `<`, `<=`, `>`, `>=`, `=`, `!=` (também `=<` e `==`), ligadas por `e` / `ou` |

Uma célula só é uma condição quando *todas* as suas partes o são; um valor cujas
palavras incluem `e` ou `ou` continua a ser esse valor (`com bronquite aguda e crónica`).

Uma célula da **última** coluna é a resposta, e não um teste: um valor, ou vários
ligados por `ou`, que respondem então um de cada vez. O sistema assinala
`table_bad_output` para qualquer outro conteúdo.

Quando a célula de uma entrada é, nalguma linha, uma **condição**, essa entrada tem de
ter valor antes de o sistema usar a tabela: uma condição verifica-se contra um valor,
mas não o produz. Se o sistema usar a tabela com essa entrada ainda sem valor, a
consulta dá um erro que nomeia a coluna.

**Políticas de correspondência.** O sistema tenta as linhas de cima para baixo.

| Política | Quando mais do que uma linha se aplica | Para |
|---|---|---|
| `com primeira correspondência` | responde a primeira linha, e as outras não são tentadas | escalões e cascatas, em que as últimas linhas são o caso geral |
| `com correspondência única` (por omissão) | um erro durante a consulta, que nomeia as linhas: a tabela dizia que o caso só tinha uma linha possível, e não era verdade | tabelas cujas linhas não se podem aplicar ao mesmo tempo |
| `com todas as correspondências` | cada linha que se aplica dá uma resposta | uma relação, e não uma função: uma lista de códigos, uma tabela de pares |

`com correspondência única` só dá erro num caso sobre o qual a consulta de facto
perguntou à tabela; várias linhas podem aplicar-se a uma entrada ainda desconhecida.

**Linhas num ficheiro.** Uma tabela longa pode ficar num ficheiro CSV na pasta do
programa, ou numa pasta abaixo dela. A secção fica só com a linha de cabeçalho e os
nomes das colunas:

```le
a tabela códigos é carregada de cp.csv, com correspondência única:
    código postal | região
```

O sistema lê as células como acima, com duas diferenças que contam quando se trata de
dados:

- **A célula de saída de uma linha do CSV é sempre um valor**, mesmo quando o texto
  contém `ou` ou `e` (`distrofia de Duchenne ou de Becker` é uma resposta, e não duas).
- **Os códigos mantêm a forma.** O sistema volta a pôr aspas numa célula de texto quando
  a lê, pelo que `012` ou `G71.01` continua a ser esse código e não se torna o número 12.

O sistema salta uma primeira linha do CSV que só repita os nomes das colunas. Guarda as
linhas em memória e volta a lê-las quando o ficheiro muda. Uma tabela carregada de um
ficheiro não tem coluna de citação. O sistema assinala `table_csv_missing` quando o
ficheiro não existe. Uma tabela num cenário também pode vir de um ficheiro, e um caso
pode assim trazer o seu próprio ficheiro de dados.

**Citar uma passagem por linha.** Numa tabela escrita no programa, uma coluna pode
citar, linha a linha, a passagem que cada linha codifica: a linha de uma lei para um
escalão, a linha de uma pauta para uma subposição. O cabeçalho dessa coluna é `confira`,
para passagens do documento que o `com proveniência` da tabela nomeia, ou
`conforme consta em <documento>`, para passagens de outro documento. Cada célula é uma
passagem entre aspas, ou fica vazia:

```le
a tabela escalões é, com primeira correspondência, com proveniência a lei:
    linha | valor  | escalão | confira
    a     | <= 10  | baixo   | "até dez quilos"
    b     | > 10   | alto    | "Acima de dez quilos"
```

O sistema retira a coluna de citação antes de ligar as outras colunas aos argumentos
do modelo, pelo que ela não é um argumento. A passagem de cada linha torna-se a
proveniência dessa linha, como a passagem de um facto (§17.1): o passo da explicação
para a linha leva-a, e o seu distintivo **§** abre a passagem; **Ver o texto original**
sobre a linha também a encontra; o verificador confere a citação contra o texto do
documento (`quote_not_found`).

**O que o sistema faz de uma tabela.** Escreve uma regra para o modelo,
`Cabeça :- le_table(Nome, Args)`, e um registo por linha (`le_table/6`,
`le_table_row/6`), guardados com o nome da tabela, ou com
`in_scenario(<cenário>, <nome>)` para uma tabela num cenário; um mesmo nome pode assim
ter linhas diferentes em cenários diferentes. O sistema liga o modelo a uma tabela uma
só vez, à primeira tabela escrita, e decide durante a consulta que tabela responde, a
partir do cenário carregado na sessão. Uma explicação cita a linha que respondeu
(`linha m da tabela envio`); numa tabela escrita no programa, essa citação aponta para a
linha propriamente dita.

O sistema assinala estes problemas ao carregar o programa:
`table_without_template` (nenhum modelo diz `segundo a tabela <nome>`),
`table_arity_mismatch`, `table_row_width` (uma linha com o número errado de células),
`table_bad_cell`, `table_bad_output` e `table_csv_missing`.

Ver `examples/regulatory/otherwise_table.le`, `loaded_table.le` (+ `shipping.csv`) e
`scenario_table.le` (uma tabela por cenário), em inglês. Para uma tabela num programa
completo, ver a §16 da [introdução ao LE](../tutorials/intro-to-le/intro-to-le.md#a-decision-table)
(em inglês).

### 17.4 O esqueleto de decisão: aplicabilidade, questão, remédio
Esta construção não precisa de palavras-chave novas. A forma geral de uma decisão é: *a
regra é aplicável, qual é a resposta à questão, o que se segue*. Escreve-se com os
marcadores de secção comuns (§3.1) e três nomes reservados, que em português são
`aplicabilidade`, `questão` e `remédio` (ou `reparação`):
```le
secção aplicabilidade é:
uma pessoa está abrangida se a pessoa é residente.

secção questão é:
uma pessoa é elegível
    se a pessoa está abrangida
    e a pessoa tem baixos rendimentos.

secção remédio é:
uma pessoa recebe ajuda se a pessoa é elegível.
```
O sistema responde a uma consulta como antes. Os três nomes acrescentam uma maneira de
ler uma consulta que **falha**:
- **`a consulta falha na secção *uma secção*`** (também `a consulta falha na seção …` e
  `a consulta falha em *uma secção*`) é um modelo de sistema. É verdadeiro quando a
  primeira consulta do programa, com o nome "a consulta", não tem resposta, e nomeia a
  secção onde a consulta falha. A ordem da lista é aplicabilidade, questão, remédio, e
  depois as outras secções com nome, pela ordem do programa. A secção onde a consulta
  falha é a primeira, nesta ordem, que tem uma regra para alguma coisa que a tentativa
  quis provar e não provou. `a consulta *um nome* falha na secção *uma secção*` faz o
  mesmo para uma consulta com nome.
  ```le
  consulta a consulta é:
      qual pessoa recebe ajuda.

  consulta etapa é:
      a consulta falha em qual secção.
  ```
  Para uma pessoa que não é residente, a consulta `etapa` responde
  `a consulta falha em aplicabilidade`.
- **A explicação de uma falha começa pela lista**:
  `lista de secções: aplicabilidade: verifica-se, questão: não se verifica, remédio: por examinar`.
  Um programa que não usa os nomes reservados não muda.

Ver `examples/regulatory/sections_benefit.le` (em inglês).

### 17.5 Prova restrita a uma fonte: `de acordo com` numa regra
Nas condições de uma regra, ou de uma consulta, `de acordo com <âmbito>` (ou
`segundo <âmbito>`) restringe a prova das condições anteriores à evidência de uma
fonte. Esta construção escreve o ónus da prova:
```le
um inquilino deve a multa por atraso
    se a renda de o inquilino está em atraso
    e o aviso foi entregue a o inquilino
        de acordo com o senhorio.

o estafeta é admissível segundo o senhorio.
```
`G de acordo com S` só é verdadeiro quando o sistema consegue provar G a partir das
regras e dos factos do programa e apenas dos **factos de cenário** cuja fonte é
**admissível segundo S**. A fonte de um facto é a que o seu `de acordo com` nomeia; sem
`de acordo com`, é o documento do seu `conforme consta em` (§17.1). Um facto de cenário
sem proveniência nunca é admissível numa prova restrita. Os factos da base de
conhecimento são sempre admissíveis, porque são regras e não evidência.
- **Disposição.** Numa linha própria, indentada por baixo de uma condição, `de acordo
  com <âmbito>` aplica-se a essa condição. Numa linha depois de várias condições do
  mesmo nível, aplica-se a todas, por exemplo às condições de um bloco
  `não é o caso que`. Pode também escrever-se no fim da linha da condição.
- **Admissibilidade** é o modelo de sistema `*uma fonte* é admissível segundo *um âmbito*`
  (também `é admissível sob`). Sozinho, só é verdadeiro quando a fonte e o âmbito são o
  mesmo; um programa acrescenta factos ou regras para o alargar a outras fontes
  (`o estafeta é admissível segundo o senhorio.`).
- **O âmbito** é um valor comum: uma constante (`o senhorio`), uma variável que a regra
  já introduziu, ou uma variável nova; `de acordo com uma parte` dá a parte cuja
  evidência prova a condição.
- **Presunções** não precisam de sintaxe própria:
  `G se não é o caso que <não-G> de acordo com <a outra parte>`.
- **As explicações** mostram a condição com o seu âmbito (`… de acordo com o senhorio`).
  Uma prova restrita que falha lista a evidência que não pôde usar:
  `o aviso foi entregue a ana, de acordo com ana, não é admissível segundo o senhorio`.
- O motor s(CASP) não tem esta construção.

Ver `examples/regulatory/scoped_notice.le` (em inglês).

### 17.6 Serviços e predicados semânticos sobre texto
Há questões que as regras não decidem, porque os seus argumentos são texto livre: "esta
descrição é um veículo?". Um programa pode declarar **serviços** e deixá-los responder
a esses modelos:
```le
a base de conhecimento semântica inclui estes serviços:
    comparador em stub:matcher como um comparador semântico.

os modelos são:
    a melhor escolha de *um texto* entre *uma lista* é *uma categoria*; via serviço comparador.
```
- **Declaração:** escreva `a base de conhecimento <nome> inclui estes serviços:` e
  depois, para cada serviço, `<nome> em <endereço> como um <tipo>`, com vírgulas entre
  os serviços e um ponto final no fim. O nome de um serviço é uma só palavra. Um
  endereço tem uma de quatro formas:
  - `http(s)://...`: o sistema envia a pergunta a esse endereço em JSON, e a resposta é
    `{"answers": [[arg, ...], ...], "rationale": "..."}`;
  - `llm:<modelo>`: o sistema pergunta a um grande modelo de linguagem através de
    `llm/llm_client.pl` (por exemplo `llm:openai/gpt-oss-120b` na Groq, com
    `GROQ_API_KEY`), dando-lhe o modelo e os argumentos conhecidos;
  - `stub:matcher` ou `stub:judge`: um serviço substituto para testes, que responde
    sempre o mesmo e que o servidor LE também oferece em `/test_services/<nome>`. O
    substituto `matcher` só conhece algumas palavras inglesas (`vehicle`, `car`,
    `fruit`, `banana`, …), pelo que um teste em português lhe tem de dar categorias e
    textos em inglês;
  - `sheet:<livro>`: o sistema pergunta a uma folha de cálculo na pasta do programa
    (*Uma folha de cálculo como serviço*, abaixo).
- **`; via serviço <nome>`** (uma adição de modelo, também `; através do serviço <nome>`):
  esse serviço responde às perguntas sobre o modelo. O **último** argumento pode ser
  desconhecido, e o serviço dá-lhe então o valor. Todos os outros argumentos têm de ter
  valor quando o sistema chega à pergunta; senão, a consulta para com um erro. Com todos
  os argumentos conhecidos, o serviço responde sim ou não.
- **Modelos semânticos de sistema.** O primeiro serviço do programa declarado
  `como um comparador semântico` responde a estes modelos:
  `*um texto* é semanticamente semelhante a *um segundo texto*`,
  `a melhor correspondência de *um texto* entre *uma lista* é *um item*`,
  `*um texto* satisfaz a descrição *uma descrição*`.
- **Perguntar uma vez e guardar a resposta.** O sistema envia cada pedido distinto
  **uma vez por sessão**. Dois pedidos são distintos quando difere uma destas coisas: o
  serviço; o modelo; as entradas, escritas numa forma normalizada (espaços normais no
  texto, listas ordenadas); a versão do serviço (o endereço, ou o modelo de linguagem);
  ou a versão do formato do pedido. Quando a opção Prolog `le_service_cache_dir` nomeia
  uma pasta, o sistema guarda também aí as respostas, identificadas pelo próprio pedido
  e não pelo programa, e volta a usá-las noutras sessões e noutros programas. Recusa uma
  resposta guardada para outro modelo de linguagem ou outra versão.
- **Atribuição.** Uma resposta entra na prova com o serviço como fonte. A sua explicação
  é `a melhor escolha de ... é vehicle, de acordo com serviço comparador, porque "<a justificação do serviço>"`.
  Uma prova restrita (§17.5) só aceita a resposta segundo esse serviço, ou segundo um
  âmbito em que o serviço é admissível.
- **Um serviço que o sistema não alcança:** sem resposta guardada de antes, a pergunta
  torna-se um desconhecido. A consulta continua a dar respostas, com essa condição, e
  nada se parte.
- **Escrever as respostas como factos:**
  `le_services:service_materialise(Sessão, KB, Linhas)` escreve as respostas que uma
  sessão usou como factos de cenário comuns. Um programa com esses factos corre sem o
  serviço e sem as respostas guardadas, e uma execução pode assim repetir-se com o
  mesmo resultado.
- **Uma folha de cálculo como serviço.** Um livro (um ficheiro Excel `.xlsx` ou
  `.xlsm`) na pasta do programa pode responder a um modelo sem tradução: a calculadora
  de uma autoridade, por exemplo. Uma secção do programa,
  `as células do serviço <nome> são:`, diz que células respondem a cada modelo. Cada
  frase da secção é uma instância de um modelo a que o serviço responde, com uma
  referência de célula entre aspas em cada lugar. O sistema escreve nessas células os
  valores que uma pergunta dá para os primeiros lugares, recalcula o livro, e lê a
  resposta na célula do último lugar:
  ```le
  a base de conhecimento vitamina d inclui estes serviços:
      imc em sheet:fontes/imc_adulto.xlsx como uma calculadora.

  os modelos são:
      o código CID10 do IMC de *um número* kg e *um número* cm é *um código*; via serviço imc.

  as células do serviço imc são:
      a folha é "IMC".
      o código CID10 do IMC de "B1" kg e "B2" cm é "B4".
  ```
  A secção pode ter mais duas frases:
  - `a folha é "<nome>"` nomeia a folha das células que não nomeiam a sua (uma célula de
    outra folha escreve-se como no Excel, `"'Taxas 2026'!B4"`); sem esta frase, as
    células estão na primeira folha do livro;
  - `a célula "<célula>" é <valor>.` dá a uma célula o mesmo texto ou número em todas as
    perguntas.

  Todas as outras células mantêm o valor guardado no livro. A explicação dá o livro como
  fonte, com uma justificação escrita em inglês
  (`de acordo com serviço imc, porque "imc_adulto.xlsx computed B4 from B1 = 118, B2 = 170"`).
  O livro tem de estar na pasta do programa. Um livro alterado é uma versão nova, e o
  sistema não volta a usar uma resposta guardada da versão antiga. Para perguntar a uma
  folha de cálculo, o servidor precisa do Node e dos pacotes do motor de folhas
  (`npm ci` em `services/sheet`); sem eles, e nas edições que correm no navegador, a
  pergunta torna-se um desconhecido.

  O verificador assinala estes erros:
  - uma frase da secção que não consegue ler (`cells_unknown_sentence`);
  - uma frase sobre um modelo a que o serviço não responde (`cells_not_backed`);
  - um lugar que não é uma referência de célula (`cells_not_a_cell`);
  - duas frases para um modelo (`cells_twice`);
  - uma secção para um serviço que não é um livro (`cells_unknown_service`);
  - um modelo a que um livro responde mas que não tem frase (`cells_missing`);
  - um endereço com `#` (`sheet_address_port`, a forma de uma versão anterior).

  O verificador avisa de um livro que não está no endereço (`sheet_no_workbook`). Ver
  `examples/regulatory/medicare/vitamin_d_bmi.le` e
  [Spreadsheets](../integrations/spreadsheets.md#asking-a-workbook-instead) (em inglês).
- O verificador assinala `service_undeclared` como erro em dois casos: quando
  `; via serviço X` nomeia um serviço X que o programa não declara, e quando um programa
  usa um modelo semântico de sistema sem declarar um comparador semântico.

Ver `examples/regulatory/semantic_match.le` (um serviço substituto, com testes) e
`semantic_llm.le` (um classificador que usa um grande modelo de linguagem, sem respostas
esperadas, porque as respostas dependem do modelo), em inglês.

### 17.7 Consultas de inversão: que alteração mínima inverte o resultado
```le
consulta inverter é:
    que alteração mínima ao cenário faz com que
        ana recebe ajuda.
```
(também `que alterações mínimas ao cenário fazem com que`; o objetivo pode ser
`não é o caso que G`.) As respostas são os **conjuntos mínimos de alterações** que
obtêm o resultado: o menor número de alterações, e cada conjunto desse tamanho que
funciona. Depois dessas alterações, o objetivo verifica-se diretamente, sem suposições;
para `não é o caso que G`, G deixa de ter prova. Uma alteração **acrescenta** ou
**retira** um facto de um modelo elemento de cenário, isto é, de um modelo marcado
`; indefinido` ou `; julgado` (§17.1). Num programa que não marca nenhum modelo, uma
alteração pode tocar qualquer modelo que nenhuma regra conclui. Uma inversão nunca muda
o que as regras calculam.
- O sistema escreve uma resposta como as suas alterações:
  `acrescentar: ana é residente`. Várias alterações ligam-se com `e`. Quando o objetivo
  já se verifica, a resposta é `nenhuma alteração é necessária`. A prova do cenário
  alterado explica a resposta.
- Uma instância por decidir de um modelo julgado é uma alteração de um passo como as
  outras, e essa alteração é um juízo (`acrescentar: o cano rebentado é acidental`).
- **Expectativas:** `inverter espera alterações [["acrescentar: ana é residente"]].`
  (A ordem não conta, nem dentro de um conjunto nem entre conjuntos.)
- **Como a pesquisa funciona.** A explicação guia a pesquisa, e o sistema confirma cada
  resposta que propõe. Só examina alterações que vêm daquilo que uma tentativa do
  objetivo usou: uma frase de elemento de cenário que a tentativa pediu e não encontrou
  como facto (o sistema pode acrescentá-la), ou um facto de cenário que a tentativa usou
  (o sistema pode retirá-lo). Quando a frase pedida tem um lugar em aberto e o cenário
  não lhe dá resposta, como em *para todos os casos em que bob é progenitor de um outro
  dragão* quando bob não tem filhos, o sistema põe no lugar cada indivíduo do tipo do
  lugar que o cenário nomeia (e examina assim `acrescentar: bob é progenitor de alice`).
  Nunca inventa um indivíduo novo; nunca preenche um lugar de número, data, lista ou
  texto; deixa de lado uma frase com mais de dois lugares em aberto; não preenche uma
  frase a que o cenário já responde (uma reclamação que nomeia o seu artigo não recebe um
  segundo); e nunca examina todos os factos que o programa pode enunciar. Um conjunto de
  alterações cresce uma alteração de cada vez. O sistema aplica cada conjunto a uma
  cópia da sessão e volta a resolver o objetivo; a tentativa de cada conjunto dá as
  alterações seguintes a examinar, e uma alteração que abre um caminho novo traz assim
  para a pesquisa as condições desse caminho. Duas opções Prolog limitam a pesquisa:
  `le_flip_max_changes` (3 por omissão) e `le_flip_max_evaluations` (400).
- **Factos mantidos:** um pedido pode nomear modelos que a inversão não pode mudar (o
  campo `keep` de `answeringQuery`, uma lista de rótulos de modelos, e
  `a inversão mantém …` numa vista, §17.10). São os factos que definem o caso, e nenhuma
  resposta propõe mudá-los para outro código de artigo ou outro beneficiário.
- **Sem escrever a consulta:** uma inversão também se pode fazer como consulta própria.
  O campo de consulta personalizada do editor, e o `customQuery` de `answeringQuery`,
  aceitam a frase, como aceitam qualquer corpo de consulta. O botão **Inverter…** do
  editor, ao lado de **Consulta**, escreve a frase: o objetivo é a negação da resposta
  selecionada, isto é, pergunta o que tornaria essa resposta falsa; quando a consulta não
  tem resposta, o objetivo é a própria consulta. A frase pode editar-se antes de correr,
  e o objetivo pode ainda ter variáveis.

Ver `examples/regulatory/flip_housing.le` (em inglês).

### 17.8 Fatores e precedentes: um padrão, não sintaxe
Decidir uma questão de textura aberta (marcada `; julgado`) a partir de decisões
anteriores não precisa de construção própria. O método é o *result model* de
constrangimento por precedente de Horty. `examples/regulatory/precedent.le` é uma
biblioteca em LE simples que um programa inclui como recurso, e o programa dá três
coisas:
- **fatores**, como regras que os nomeiam, e a direção de cada fator (a favor ou contra
  a questão);
- **a base de casos**, como factos sobre cada caso decidido, citados com complementos
  (§17.1);
- **a ligação às regras**, uma cascata `caso contrário` (§17.2) à volta do modelo
  julgado.

Um caso que decidiu a favor de uma questão *força* uma situação nova quando ela tem pelo
menos os fatores a favor do caso decidido e no máximo os seus fatores contra; um caso que
decidiu contra força da mesma maneira, no sentido oposto. Quando uma decisão é forçada,
a explicação é a própria analogia: a decisão citada e cada fator que os dois casos
partilham, com a sua fonte. Quando nenhuma decisão é forçada, o modelo julgado fica em
aberto e o sistema assinala-o como julgamento necessário.

**Em Português Lógico, este padrão não está disponível tal como existe:** a biblioteca
`precedent.le` está escrita em inglês e um programa em português não a pode incluir
(§14). Ver `examples/regulatory/precedent_pattern.le` (em inglês).

### 17.9 Factos a partir de um documento
O diálogo **Escreva em Português…** do Editor de cenários também extrai factos de um
documento. Em **A partir de um documento**, dê o nome do documento, que é a constante
que os novos factos vão citar, e, se quiser, o endereço do seu texto: um endereço na
Internet ou um ficheiro na pasta do programa. **Obter texto** carrega o texto. Cole ou
obtenha o texto e carregue em **Gerar**. A função não está limitada a um tipo de
documento ou de programa:
- cada facto que o sistema escreve é uma frase de um dos modelos do programa, incluindo
  os dos recursos que o programa inclui, e cita a passagem que o afirma
  (`<facto>, confira "<passagem copiada do texto>"`), num cenário cujo cabeçalho nomeia o
  documento (ou com `conforme consta em <documento>, confira "..."`);
- quando o programa marca os seus modelos de cenário com `; indefinido` ou `; julgado`,
  o sistema só oferece esses modelos, cada um com os valores que as regras testam em
  cada lugar, incluindo os de uma coluna de uma tabela de decisão para onde o lugar vai
  (§17.1.6), num máximo de 200 valores. O modelo de linguagem escreve então as palavras
  das regras, e não quase-sinónimos que nenhuma regra usa. Quando o programa não marca
  nenhum modelo, o sistema oferece todos;
- o sistema pede ao modelo de linguagem pouco raciocínio (`reasoning(minimal)`) e
  respostas longas (`max_tokens(16384)`), para não cortar um documento longo a meio de
  um facto. Na resposta, muda um `%` fora de uma passagem citada para a palavra
  `percent`, porque em LE um `%` começa um comentário, e passa um ponto final que esteja
  antes do complemento de um facto para depois dele;
- o sistema escreve um modelo `; julgado` quando o texto relata a decisão de uma pessoa
  (`de acordo com <quem>`, `porque "..."`), e também quando o autor do texto enuncia o
  valor em palavras simples; um anúncio que diz que um produto é uma decoração dá um
  facto que nomeia o autor
  (`o uso principal de artigo 74 é ornamento, de acordo com o vendedor, confira "Decorações artificiais"`).
  Um valor que o texto só sugere não é escrito, e o programa responde sob condição
  (§2.1.4). O sistema nunca escreve um modelo que as regras concluem: as conclusões do
  documento são o que as regras têm de voltar a calcular, e não factos a dar ao
  programa;
- o sistema confere cada passagem contra o texto e dá o aviso `quote_not_in_text`
  quando o modelo de linguagem escreveu a passagem por outras palavras em vez de a
  copiar; depois verifica os factos contra o programa, como em qualquer resultado de
  **Escreva em Português**;
- quando foi dado um endereço, o sistema acrescenta também os factos que dizem onde
  está o documento (§17.1.4), e os distintivos § dos novos factos mostram as suas
  passagens.

O editor guarda a proveniência de cada facto com a sua linha. No software, esta função
é `nl_to_le:english_to_le/8`, com as opções `document(Nome)` e `base(Pasta)`.

### 17.10 Vistas: como um ecrã mostra um programa
Uma **vista** diz como um ecrã que corre o programa se apresenta a quem o usa: que
factos um caso enuncia, como o ecrã os agrupa, que consulta dá o resultado, e o que o
ecrã mostra ao lado do resultado. Uma vista é uma secção de frases fixas, no programa ou
num recurso que o programa inclui. Nada raciocina com essas frases, tal como com
`os factos do cenário exigem proveniência.`:
```le
a vista processo é:
    o título é "Processo de sinistro".
    o caso é um cenário, com os documentos em que consta.
    os factos sobre "o sinistro" são
        um sinistro é por um dano,
        um dano foi comunicado dentro do prazo.
    os juízos são
        um dano é acidental.
    cada facto mostra quem o afirma.
    o resultado é a resposta à consulta pagáveis, encabeçado por o sinistro.
    o resultado mostra as suas citações.
    o resultado mostra as suas razões.
    o resultado pergunta o que falta.
    o resultado pode ser invertido.
    a inversão mantém um sinistro é por um dano.
    o resultado é comparado com o cenário decidido.
    os documentos do caso são mostrados ao lado dos factos.
    os casos são listados com os seus resultados.
    o rascunho diz "Decisão: {the result}" quando se verifica.
    o rascunho diz "Recusado: {the reasons}" quando não se verifica.
```
A vista executiva (`/executive?program=<programa>&view=<nome>`) mostra a vista com
componentes de ecrã prontos; quando um programa tem vistas, a vista executiva
lista-as. Os factos, as perguntas e os resultados que uma vista nomeia são **frases dos
modelos do programa**, escritas como as condições de uma regra. A tabela dá as frases
que uma vista pode usar (categoria `view` de `i18n/keywords.csv`). Onde há variantes,
`factos`/`fatos` e `secção`/`seção` são ambas aceites.

| Frase | O que o ecrã mostra |
|---|---|
| `o título é "<texto>"` | o título do ecrã |
| `o caso é um cenário[, com os documentos em que consta]` | uma lista para escolher um dos cenários do programa (ou um caso novo); os documentos que os seus factos citam |
| `o caso é sobre <constante>` | o sujeito dos factos que as respostas de uma entrevista enunciam |
| `os factos sobre "<título>" são <instância>, <instância>, …` | um grupo de linhas de factos editáveis, cada uma com a sua citação; os factos do grupo que o caso não enuncia, cada um a um clique |
| `os juízos são <instância>, …` | os factos `; julgado`, à parte |
| `os outros factos podem ser acrescentados` / `… não podem ser acrescentados` | se o caso pode enunciar factos de outros modelos |
| `cada facto mostra quem o afirma` | o `de acordo com` de cada facto |
| `o resultado é a resposta à consulta <nome>[, encabeçado por <a palavra>][, em <unidade>]` | as respostas da consulta, com o valor do seu `qual <palavra>` em letra grande |
| `o resultado é se <instância>` | um resultado sim/não, para a consulta que a vista escreve |
| `o resultado diz "<texto>" quando se verifica` / `… quando não se verifica` | o resultado nas palavras da vista |
| `o resultado mostra as suas citações` | os passos citados da prova, cada um abrindo a sua passagem |
| `o resultado mostra as suas razões` | os factos em que o resultado assenta; para um resultado que FALHA, o **porque não**, isto é, as condições que não cumpriu (abaixo) |
| `o resultado mostra a etapa que alcança` | a lista das secções aplicabilidade / questão / remédio (§17.4) |
| `o resultado pergunta o que falta` | os factos do caso que a prova falhada procurou, cada um a um clique |
| `os factos são perguntados um de cada vez` | uma entrevista: as perguntas da vista, cada uma só enquanto a resposta ainda pode depender dela |
| `a pergunta para <instância> é "<texto>"` | a pergunta de um facto (e as suas palavras nas razões e na inversão) |
| `o resultado pode ser invertido[, como "<texto>"]` | as alterações mínimas que mudam o resultado (§17.7) |
| `a inversão mantém <instância>, <instância>, …` | factos que a inversão nunca acrescenta, retira ou muda, porque definem o caso (o artigo e o seu código, uma data de serviço) |
| `a secção <nome> diz "<texto>"` | a lista de etapas e o "falha em" nas palavras da vista (`a secção remédio diz "Condições de pagamento"`) |
| `as respostas a "<corpo de consulta>" são listadas como "<título>"` | uma tabela das respostas de outra consulta, com uma coluna por cada `qual` |
| `o resultado é comparado com o cenário <nome>` | o resultado de outro cenário, e onde falha |
| `os documentos do caso são mostrados ao lado dos factos` | os documentos citados, os do caso abertos, com as passagens marcadas |
| `os casos são listados com os seus resultados` | todos os cenários, cada um com o seu resultado e a sua expectativa, corridos um após outro ("a correr o caso i de N", e um botão para parar) |
| `o caso é assinalado como "<rótulo>" quando "<corpo de consulta>"` / `… quando a consulta <nome> tem uma resposta` | uma faixa acima de tudo sempre que a consulta tem resposta para o caso (uma recusa, um encaminhamento: uma decisão que para o processo). A segunda forma serve para uma consulta com valores de texto, que um corpo de consulta entre aspas não pode conter. |
| `os números são mostrados com <N> casas decimais` | os números do ecrã com N casas decimais. Sem esta frase, o ecrã só tira o ruído da vírgula flutuante: mostra 698.4000000000001 como 698.4. |
| `o rascunho diz "<texto com {the result}, {the answer}, {the answers}, {the facts}, {the citations}, {the reasons}, {the missing}, {the case}>"` | um texto preenchido a partir do resultado, para copiar |
| `o rascunho diz "<texto>" quando se verifica` / `… quando não se verifica` | um texto para cada resultado: uma aprovação e uma recusa |

Os marcadores do rascunho (`{the result}`, `{the reasons}`, …) escrevem-se em inglês em
todas as linguagens.

- **O verificador confere a vista.** São erros:
  - uma frase que não corresponde a nenhuma forma de vista (`view_unknown_sentence`);
  - uma frase de nenhum modelo (`view_unknown_template`);
  - uma consulta ou um cenário que o programa não tem (`view_unknown_query`,
    `view_unknown_scenario`);
  - uma pergunta de tabela que não é uma consulta (`view_bad_question`);
  - duas vistas com o mesmo nome (`view_duplicate_name`).

  São avisos:
  - um juízo cujo modelo não tem a marca `; julgado` (`view_not_judged`);
  - um facto que o caso pode enunciar mas que as regras também concluem
    (`view_derived_fact`);
  - nenhum resultado (`view_no_result`);
  - uma frase escrita duas vezes (`view_said_twice`);
  - um cabeçalho que a consulta não pede (`view_headed_by_unknown`);
  - a lista de etapas num programa sem as secções reservadas
    (`view_stage_without_sections`);
  - citações ou documentos num programa que nada cita (`view_nothing_cited`);
  - uma secção que o programa não tem (`view_unknown_section`);
  - um facto mantido que as regras concluem (`view_keeps_derived`).
- **Porque não.** Quando um resultado falha, o painel das razões lista as **condições
  que o caso não cumpriu** (`le_why_not.pl`; `answeringQuery` com `whyNot: true` responde
  `unmet`). O sistema lê-as da explicação da falha, uma regra por tentativa. Quando
  várias regras podem concluir alguma coisa, o sistema só segue as tentativas que
  chegaram MAIS PERTO, aquelas em que mais condições eram verdadeiras antes da condição
  que falhou, e dessas, as que satisfizeram a maior parte de si próprias. O sistema nunca
  dá assim como razão o primeiro teste de outra alternativa (por exemplo, a lista de
  códigos de outra política). Cada condição no fim da lista é de um de dois tipos:
  - `não indicado`: um facto que o caso pode enunciar mas não enuncia; o registo nada
    diz sobre ele;
  - `não cumprido`: uma comparação falsa para os valores do caso, uma negação cujo
    sujeito se verifica, um facto que o caso enuncia com outro valor, um juízo registado
    no sentido contrário, ou alguma coisa que nenhuma regra conclui.

  O ecrã mostra cada condição com a regra que a pede, a proveniência dessa regra e os
  factos que a regra comparou. As citações de um resultado falhado são as passagens
  dessas regras. `openQuestions` só pergunta pelos factos que faltam às tentativas mais
  próximas. Um rascunho nomeia-os como `{the reasons}` (todos) e `{the missing}` (os
  factos a pedir). Um marcador de lista numa linha própria dá um item por linha, e `\n`
  num rascunho começa uma linha nova.
- **Editar o caso.** Quando um facto muda, os resultados ficam desatualizados e acende-se
  o botão **Reavaliar**; a tecla Enter num campo faz o mesmo, e a caixa
  **automaticamente** reavalia depois de cada alteração. Depois da nova avaliação, o
  editor realça as respostas que mudaram e risca as que desapareceram. As regras não
  conseguem usar alguns valores onde eles estão: um número entre aspas onde as regras o
  comparam com um número, texto escrito como um número, ou um valor quase igual a um
  valor que as regras testam. O editor assinala esse valor acima do resultado
  (`answeringQuery` responde `valueWarnings` para um caso escrito à mão;
  `le_verifier:fact_value_warnings/3`; a mesma verificação nos cenários de um programa dá
  o aviso `mistyped_value`). Um facto que só dá um tipo (`veículo 1 é um veículo`) fica no
  caso, mas o ecrã mostra-o numa linha, e não como uma linha de facto à parte. Cada parte
  do ecrã diz o que é quando o ponteiro do rato passa por cima dela.
- **Quando o editor carrega um programa,** a resposta traz cada vista pronta a usar
  (`views`, `le_views:program_views/2`). A operação `answeringQuery` acrescenta a lista
  de secções (`checklist`) e `unmet`; `openQuestions` dá os factos que uma prova falhada
  procurou; `draftView` faz o rascunho de uma vista.
- **A vista automática.** Quando um programa não declara nenhuma vista, a vista
  executiva oferece uma (`view=*`): o rascunho que o ponto seguinte descreve, que o
  sistema só calcula quando alguém abre a vista (a operação `automaticView`,
  `le_views:automatic_view/3`). Uma vista declarada no programa toma o seu lugar.
- **Gerar vista LE**, no Assistente LE, acrescenta uma primeira vista feita a partir do
  próprio programa (os factos do caso num grupo, os modelos julgados, a primeira consulta
  ou a primeira conclusão como resultado, e tudo o mais que o programa pode mostrar) e
  propõe depois um pedido para a melhorar.

Um tutorial que constrói uma vista passo a passo: [views.md](../tutorials/views.md) (em
inglês). Ver as vistas de `examples/regulatory/eu261_integration.le` (um balcão de
reclamações), `flip_housing.le` (uma entrevista), `judged_damage.le`,
`sections_benefit.le` (a vista *rent decision*: secções com as suas palavras, porque não,
uma inversão que mantém um facto, uma carta para cada resultado),
`examples/regulatory/customs/cbp_62.le` (uma folha de trabalho de classificação) e os
balcões de cobertura de `examples/regulatory/medicare/pap_cases.le` e `pmd_cases.le`.

### 17.11 Pesquisas de casos: todos os casos, e propriedades
```le
consulta casos_ajuda é:
    que casos fazem com que
        uma pessoa recebe ajuda.

consulta propriedade é:
    há algum caso em que
        uma pessoa recebe ajuda
        e não é o caso que
            a pessoa é residente.
```
Um **caso** é o que um cenário tem de dizer para tornar um objetivo verdadeiro: os
factos que o cenário enuncia, os factos que o cenário não pode enunciar, e os valores
que esses factos têm de ter. Um cenário testa um caso; uma pesquisa de casos examina
todos os casos que um programa permite, sem cenário.

- **`que casos fazem com que G`** (também `que caso faz com que G`) lista cada caso em
  que G é verdadeiro. Cada resposta é um caso, em termos gerais, e nomeia também os
  cenários do programa que o satisfazem, ou diz que nenhum cenário o cobre. Para o
  programa da §17.4, a resposta é
  `caso 1 de 1: uma pessoa é residente e a pessoa tem baixos rendimentos; coberto pelo cenário rui`.
  Um caso que nenhum cenário cobre é um caso que os testes do programa nunca
  experimentaram. Para listar os casos em que G falha, pergunte por
  `não é o caso que G`.
- **`há algum caso em que G`** (também `pode ser o caso que G`) procura um caso que viole
  uma propriedade. Escreva G como a situação que nunca pode acontecer. Cada resposta é
  um caso em que a situação acontece. Quando não há nenhum, a única resposta di-lo, e
  diz também se a pesquisa examinou todos os casos
  (`não há tal caso: a pesquisa cobriu todos os casos`) ou se parou num dos seus limites
  (`não se encontrou tal caso dentro dos limites da pesquisa`). Um cenário pode esperar
  essa resposta
  (`propriedade espera respostas ["não há tal caso: a pesquisa cobriu todos os casos"].`),
  e a propriedade passa a ser um dos testes do programa.
- **No editor.** **Diversos ▸ Procurar casos** faz qualquer das duas pesquisas sobre a
  consulta selecionada, e mostra a frase da consulta num diálogo, onde se pode editar.
- **Um cenário pronto.** Cada caso vem com um cenário que o satisfaz. A pesquisa escolhe
  os indivíduos e os valores: `person_1`, um rendimento de 17500 entre os limites 15000 e
  20000, uma data que respeita as comparações de datas. No editor, um caso que nenhum
  cenário cobre tem o botão **Adicionar como cenário**, que acrescenta esse cenário ao
  programa com o nome `case_2` (ou o nome livre seguinte). Corra de novo a consulta, e o
  caso aparece coberto pelo cenário `case_2`.
- **Que factos um caso pode enunciar.** Um caso enuncia factos dos modelos elemento de
  cenário, como uma inversão (§17.7): os modelos marcados `; indefinido` ou `; julgado`,
  ou, num programa que não marca nenhum, os modelos que nenhuma regra conclui. Quando o
  próprio programa enuncia os factos de um modelo (uma tabela de taxas, por exemplo), a
  pesquisa lê o modelo a partir desses factos e nunca o assume. A pesquisa pode também
  assumir um modelo marcado `; assumível` (§3.3). As restrições de integridade do
  programa (`não pode ser verdade que …`, §3.3) eliminam os casos que proíbem.
- **Como a pesquisa funciona.** A pesquisa é o próprio raciocínio do Português Lógico,
  corrido sobre um cenário vazio. Sempre que o raciocínio precisa de um facto de um
  modelo elemento de cenário, assume-o. Quando precisa que um facto falte
  (`não é o caso que …`), regista cada maneira de o facto ser verdadeiro e, com o caso
  completo, confirma que nenhuma delas se verifica. Um facto assumido que o caso não
  enuncia fica simplesmente ausente. Uma comparação que tornaria o facto verdadeiro é
  substituída pela comparação contrária (*o montante é inferior ou igual a 15000*). Uma
  comparação sobre um número ainda desconhecido torna-se uma restrição sobre esse
  número, guardada por um resolvedor de restrições (a `library(clpq)` do SWI-Prolog),
  que elimina os casos cujas restrições se contradizem e dá a cada número os seus
  limites. As comparações de datas resolvem-se da mesma maneira, em dias. Dois factos de
  um modelo cujo último lugar guarda um valor (*uma pessoa tem um rendimento de um
  montante*), ou de um modelo marcado `; um valor` (§2.1.8), contam como um só: uma
  pessoa tem um rendimento. Quando um caso mais pequeno já dá um caso, a pesquisa não o
  lista.
- **Totais e listas de factos assumidos.** Uma contagem de factos que o caso assume lê-se
  como *pelo menos* o número de factos que o caso mostra, e uma nota di-lo. Uma lista
  desses factos é a dos factos que o caso mostra. Um total é a soma dos valores que o
  caso mostra, incluindo os que ainda não são conhecidos, e a pesquisa guarda-o como uma
  restrição.
- **O que a pesquisa não faz com exatidão:** cada resposta di-lo numa nota. Pode ser um
  total ou uma contagem (`é a soma de cada …`) ou um `para todos os casos em que` sobre
  factos assumidos (acima), uma condição que a pesquisa não conseguiu resolver e guardou
  sem alteração, ou um limite atingido. Quatro opções Prolog fixam os limites:
  `le_cases_max` (200 casos), `le_cases_seconds` (60 segundos),
  `le_cases_max_negation_proofs` (40 maneiras de provar o objetivo de um
  `não é o caso que`) e `le_cases_max_denials` (64). "Todos os casos" quer dizer cada
  combinação dos factos que os modelos do programa permitem, dentro destes limites.
- **Sem escrever a consulta:** como qualquer corpo de consulta, uma pesquisa de casos
  pode escrever-se no campo de consulta personalizada do editor.

Ver `examples/regulatory/case_search.le` e a consulta `rn cases` de
`examples/regulatory/medicare/aeds_cases.le` (41 casos da cobertura do Medicare para
desfibrilhadores externos, dos quais as reclamações de teste do programa cobrem nove),
em inglês.

## 18. Construções das redações de apólices e de leis

As apólices de seguro, as condições particulares e muitas leis dizem algumas coisas de
uma maneira fixa: uma lista depois de "qualquer dos seguintes:", condições que valem
para uma secção inteira, uma exceção que nomeia a cláusula que limita ("esta exclusão
não se aplica a …"), montantes com limites e franquias, e causas que atuam "direta ou
indiretamente". As construções desta secção deixam um programa dizer estas coisas da
mesma maneira. Cada uma é uma forma abreviada de Português Lógico comum: o sistema
muda-a nas condições que as §3–§7 descrevem, e as respostas, as explicações e os testes
são os da forma longa. Fazem parte do núcleo do Português Lógico, e o LE para LPS
também as lê, exceto onde uma subsecção diz o contrário.

Os exemplos completos estão em `examples/moreExamples/language/wordings/`, em inglês.
Os exemplos desta secção foram verificados em português.

### 18.1 Listas de valores: `qualquer dos seguintes:`

Uma condição que acaba em `qualquer dos seguintes:` é um **tronco**. Cada linha abaixo
dela dá um valor que completa a frase:

```le
regra perigos_cobertos:
pagamos um sinistro se
    o sinistro é causado por qualquer dos seguintes:
        incêndio;
        raio;
        tempestade;
        inundação; ou
        fuga de água
    e não é o caso que
        o sinistro está excluído.
```

Os valores preenchem o último lugar da frase, por isso o sistema lê a condição como uma
só frase, com uma variável nesse lugar, e uma lista:
`o sinistro é causado por uma causa e a causa está em [incêndio, raio, tempestade,
inundação, fuga de água]` (§7, `*V1* está em *V2*`).

- `nenhum dos seguintes:` diz que a frase não é verdadeira para nenhum valor da lista:
  `não é o caso que` o par de condições acima.
- `todos os seguintes:` (ou `cada um dos seguintes:`) pede cada valor por sua vez: uma
  condição para cada valor, ligadas por `e`.
- **Uma lista com nome.** Uma lista que várias regras usam pode ser uma constante
  (§2.3), e uma condição pode então nomeá-la com `qualquer de` ou `nenhum de`:
  ```le
  as constantes são:
      os perigos cobertos é [incêndio, raio, tempestade, inundação, fuga de água].
  ...
      e o sinistro é causado por qualquer dos perigos cobertos
  ```
- **Os itens.** Cada item é uma linha. O sistema retira um `;`, uma `,`, um `; ou` ou
  um `; e` no fim da linha, e um marcador `(a)`, `(1)`, `(iv)` ou `a)` no seu início.
  (Um marcador com ponto final, como `a.`, não é possível, porque um ponto final acaba
  uma frase de Português Lógico.) O sistema não divide um item nas suas vírgulas nem
  no seu *ou*, porque as palavras de um item podem contê-los: `terrenos, relvados,
  árvores, arbustos ou culturas` é um só valor, e um cenário tem de dar exatamente esse
  valor. Escreva um valor em cada linha quando cada valor tem de ficar separado. Um
  valor de várias palavras, como `fuga de água`, é um só valor.
- **Valores que não são valores.** Quando os itens não preenchem o mesmo lugar de uma
  frase (por exemplo, quando são partes de frases: `continua indefinidamente; não tem
  cura conhecida`), o sistema lê as frases completas, ligadas por `ou` (`e` para
  `todos os seguintes`), e dá a nota `value_list_sentences`. Assim, quem escreveu o
  programa e queria uma lista de valores vê que os valores não preencheram um lugar.
- As palavras antes da expressão têm de formar um tronco: uma linha que começa por
  `uma das seguintes:` sem nada antes é o bloco agrupado das extensões InsurLE
  (§15.4), que tem frases inteiras nas suas linhas.

Ver `examples/moreExamples/language/wordings/lists.le`.

### 18.2 Condições de uma secção: `secção … aplica-se quando:`

Uma apólice diz muitas vezes uma só vez o que vale para um grupo inteiro de cláusulas:
"As exclusões seguintes aplicam-se à Cobertura A", "Estas definições aplicam-se nesta
secção". Um marcador de secção (§3.1) pode levar essas condições. Elas aplicam-se a
cada regra da secção, até ao marcador de secção seguinte:

```le
secção edifícios aplica-se quando:
    um sinistro atinge um bem
    e o bem faz parte dos edifícios
    e o sinistro ocorre durante o período de seguro.

regra desgaste:
um sinistro está excluído se o sinistro é causado gradualmente.

regra desocupado:
um sinistro está excluído se
    o bem está desocupado há mais de 60 dias consecutivos
    e o sinistro é causado por qualquer dos seguintes:
        fuga de água; ou
        furto.
```

O sistema lê as condições da secção depois da cabeça de cada regra e antes das
condições da própria regra. Assim, `regra desgaste` quer dizer:
`um sinistro está excluído se o sinistro atinge um bem e o bem faz parte dos edifícios
e o sinistro ocorre durante o período de seguro e o sinistro é causado gradualmente`.

- **As coisas da cabeça.** Nas condições da secção, uma expressão `um <coisa>` ou
  `uma <coisa>` que nomeia uma coisa da cabeça da regra é essa coisa: `um sinistro`
  acima é o sinistro da cabeça de cada regra. As outras expressões com `um` ou `uma`
  nomeiam coisas novas, que as regras depois nomeiam com `o` ou `a`, como
  `regra desocupado` nomeia `o bem`.
- **Factos.** Um facto na secção torna-se uma regra cujas condições são as da secção:
  `um sinistro é um sinistro de edifícios.` quer dizer ali
  `um sinistro é um sinistro de edifícios se` as três condições.
- **As ressalvas** (§18.3) na secção não recebem as suas condições: são lidas na regra
  que limitam, que já as tem.
- O nome da secção fica registado como o de qualquer secção (§3.1), e o marcador
  `secção <nome> é:` (sem condições) acaba as condições da secção anterior.
- **LE para LPS.** Numa lei causal (`quando … então …`), as condições da secção vêm
  depois das condições da própria lei, para que o evento que desencadeia a lei continue
  a ser o seu único evento. Uma condição da secção que é um evento ou uma ação é um
  erro (`section_conditions_event`), porque daria a cada lei um segundo desencadeador.
- Uma condição da secção que não se consegue ler é um erro no marcador da secção
  (`section_conditions_unread`), e as regras são lidas sem as condições da secção.

Ver `examples/moreExamples/language/wordings/sections.le`.

### 18.3 Ressalvas: `regra … não se aplica se …`

Uma exclusão numa apólice é muitas vezes seguida de uma exceção a ela: "No entanto,
esta exclusão não se aplica a …". Os seguradores de língua inglesa chamam-lhe
*write-back*; aqui chama-se **ressalva**. Uma ressalva é uma regra própria que nomeia,
pela sua etiqueta (§15.5), a regra que limita, e diz quando essa regra não se aplica:

```le
regra veiculos_automotores com proveniência a apólice em artigo IV.5,
    confira "Veículos ou máquinas automotores, incluindo as suas peças e equipamento.":
uma parcela está excluída se
    a parcela diz respeito a um bem
    e o bem é um veículo automotor.

regra veiculos_de_servico com proveniência a apólice em artigo IV.5,
    confira "No entanto, cobrimos veículos ou máquinas automotores não licenciados para circular na via pública":
regra veiculos_automotores não se aplica se
    não é o caso que o bem está licenciado para circular na via pública
    e o bem serve principalmente o local descrito.
```

O sistema junta `e não é o caso que` e as condições da ressalva à regra que ela nomeia.
Assim, `regra veiculos_automotores` não dá resposta para um bem que não está
licenciado para a via pública e serve o local.

- **As coisas da regra.** As condições da ressalva são lidas na regra que ela limita,
  por isso `o bem` é o bem dessa regra. Uma expressão com `um` ou `uma` nomeia uma coisa
  nova, como em qualquer condição.
- **Exceções a exceções.** Uma ressalva pode ter uma etiqueta, e outra ressalva pode
  nomeá-la. O sistema aplica primeiro a mais interior: as condições da ressalva
  interior vão para dentro da negação que a exterior junta. Os três níveis da cláusula
  de congelamento de uma apólice de habitação (congelamento; a menos que se tenha
  tido um cuidado razoável; mas, num edifício com sistema de aspersores, só conta
  certo cuidado) são três regras em
  `examples/moreExamples/language/wordings/writebacks.le`.
- **Uma regra que nunca se aplica.** `regra desocupada não se aplica.` (sem condições)
  retira a regra: ela nunca dá uma resposta. É assim que se escreve uma alteração às
  condições particulares que elimina uma cláusula.
- **O seu significado.** Uma ressalva diz apenas que a regra que nomeia não se aplica.
  Não torna nada verdadeiro. Quando uma ressalva diz "cobrimos …", a cobertura continua
  a vir da regra que a concede, que é o que as redações querem dizer com "qualquer
  sinistro coberto de outro modo".
- **Um facto com etiqueta** que uma ressalva nomeia torna-se uma regra que tem a
  negação da ressalva como única condição.
- **Erros.** Uma ressalva que não nomeia nenhuma regra do programa
  (`exception_unknown_rule`), ressalvas que se limitam umas às outras em ciclo
  (`exception_cycle`) e condições que não se conseguem ler na regra que limitam
  (`exception_unread`) são erros na ressalva.
- O sistema regista cada ressalva como `le_exception(Regra, Ressalva, Início, Fim)` na
  base de conhecimento (§13), para as explicações e para o escritor.
- **LE para LPS.** Uma ressalva pode nomear uma lei causal ou uma regra reativa com
  etiqueta (`le-for-lps.md` §3.4 do LPS2). As suas condições vão depois das da própria
  lei, como `holds(not …)` para um fluente.

Ver `examples/moreExamples/language/wordings/writebacks.le`.

### 18.4 Expressões de montantes: `até`, `menos`, `o que for menor`

Uma cláusula de liquidação diz como um montante se calcula, pela ordem em que se
calcula: "o custo de reparação ou o valor de mercado, o que for menor, menos a
franquia, até ao limite por objeto". As mesmas palavras podem ser o valor de uma frase:

```le
regra indemnizacao:
a indemnização de um pedido é
    o custo de reparação do objeto ou o valor de mercado do objeto, o que for menor,
    menos a franquia,
    até o limite por objeto
se o pedido é relativo a um objeto.
```

| Expressão | Significa | O sistema escreve |
|---|---|---|
| `A, até L` (ou `até ao máximo de L`, `no máximo L`) | A, mas não mais do que L | `min(A, L)` |
| `A menos D` (ou `deduzido de D`) | a parte de A acima de D, e 0 quando D é maior do que A | `max(A - D, 0)` |
| `A ou B, o que for menor` (`consoante o que for menor`) | o menor dos dois | `min(A, B)` |
| `A ou B, o que for maior` (`consoante o que for maior`) | o maior dos dois | `max(A, B)` |
| `o menor dos seguintes:` (`o maior dos seguintes:`), um valor por linha | o menor (o maior) deles | `min(A, min(B, C))` |

Cada expressão atua sobre tudo o que vem antes dela, tal como a apólice se lê. Os
valores são números, constantes (§2.3), funções (§2.4), variáveis e aritmética
(`as noites da estadia * 100, até 2000`).

- **Onde.** No valor da cabeça de uma regra, de um facto e de uma condição:
  `e P é o valor de mercado do objeto menos a franquia, até o limite por objeto`.
  O valor tem de preencher o último lugar de uma frase cujo tipo é um montante
  (`montante`, `limite`, `franquia`, `pagamento`, `benefício` e semelhantes), ou o
  lugar depois de `é` quando uma variável vem antes dele. Noutros sítios, as palavras
  mantêm o seu significado comum, e `menos que` e `menos de` nunca são uma destas
  expressões.
- **Quando o montante se calcula.** Numa cabeça ou num facto, depois das condições da
  própria regra, que nomeiam o que o montante usa (`o objeto` acima). A regra quer
  então dizer `a indemnização de um pedido é um montante AMA se o pedido é relativo a
  um objeto e AMA = min(max(min(o custo de reparação do objeto, o valor de mercado do
  objeto) - a franquia, 0), o limite por objeto)` (§7).
- **`menos` nunca dá um montante negativo**, porque uma franquia leva o pagamento a
  zero, e não abaixo de zero. Escreva `A - D` para uma diferença que pode ser negativa.
- **Linhas.** Uma expressão pode continuar por várias linhas quando cada linha depois
  da primeira começa por um modificador (`menos`, `até`, `o que for …`).
  `o menor dos seguintes:` toma os seus valores das linhas abaixo dele, só numa
  condição, porque um `;` na cabeça de uma regra começa uma adição (§2.1):
  ```le
      e P é o menor dos seguintes:
          o limite do edifício;
          o custo de substituição do pedido; ou
          o montante gasto do pedido,
          menos a franquia
  ```
- **LE para LPS.** As expressões são também o valor de uma atualização:
  `então a reserva que é uma reserva torna-se reserva menos montante`.

Ver `examples/moreExamples/language/wordings/amounts.le`.

### 18.5 Cadeias causais: `; cadeia de:`

Uma cláusula de cobertura paga um sinistro "causado por" um perigo; uma exclusão
retira um sinistro "causado direta ou indiretamente por" um perigo. Um cenário enuncia
as causas diretas, e "direta ou indiretamente" é a cadeia delas. Uma adição de modelo
(§2.1) diz que um modelo é a cadeia de outro:

```le
os modelos são:
    *um evento* é causado diretamente por *um evento*.
    *um evento* é causado direta ou indiretamente por *um evento*; cadeia de: *um evento* é causado diretamente por *um evento*.
```

O sistema tem então estas duas regras, que não se escrevem:

```le
um evento é causado direta ou indiretamente por uma causa
    se o evento é causado diretamente pela causa.
um evento é causado direta ou indiretamente por uma causa
    se o evento é causado diretamente por um outro evento
    e o outro evento é causado direta ou indiretamente pela causa.
```

- Os dois modelos têm dois lugares: a coisa primeiro, a causa (ou a coisa seguinte na
  cadeia) em segundo (caso contrário, `chain_not_binary`).
- Um ciclo nos factos (a causa b, b causa a) termina: o raciocinador não volta a fazer
  a mesma pergunta dentro de si próprio.
- **"Independentemente de qualquer outra causa."** A cláusula de causalidade
  concorrente de uma apólice ("Tal sinistro está excluído independentemente de
  qualquer outra causa ou evento que contribua em simultâneo ou em qualquer sequência
  para o sinistro") não precisa de construção. Uma exclusão em Português Lógico é
  verdadeira quando uma causa da cadeia é um perigo excluído, e as outras causas não a
  podem tornar falsa. Uma apólice sem essa cláusula, segundo a doutrina da causa
  próxima eficiente de algumas jurisdições, precisa do contrário: uma conclusão julgada
  (§17.1.5) sobre qual das causas foi a eficiente.
- **LE para LPS.** Só para modelos intemporais. Uma cadeia de fluentes ou de eventos é
  uma questão da ordem dos eventos, à qual as leis causais do LPS respondem
  (`chain_in_time`).

Ver `examples/moreExamples/language/wordings/chains.le`.

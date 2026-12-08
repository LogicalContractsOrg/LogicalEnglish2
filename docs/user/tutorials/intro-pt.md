# Introdução ao Português Lógico

*Tipo: tutorial · Público: recém-chegados, muitas vezes juristas ou técnicos de políticas públicas · Estado: atual (verificado em 2026-12-08)*

O **Português Lógico** é a versão portuguesa do Logical English (LE). É
português corrente, mas com um número pequeno de formas de frase. Com essas
frases escreve-se uma regra tal como aparece numa lei ou num contrato, e
depois pergunta-se ao sistema o que essa regra diz sobre um caso concreto. O
sistema responde e, para cada resposta, mostra porquê.

Este tutorial acompanha um programa curto, uma parte da lei britânica da
nacionalidade, desde a primeira frase até ao primeiro teste. Pelo caminho
vamos ver o que é um modelo, um facto, uma regra, um cenário e uma consulta,
como se lê a explicação de uma resposta, como escrever um caso seu e como
pedir ao sistema que confirme, sempre que o programa muda, que as respostas
continuam a ser as esperadas. Não é preciso saber programar.

O Português Lógico é, por agora, uma língua **piloto**: tem os seus próprios
programas de teste, a sua própria referência e instruções próprias para os
assistentes, mas a versão inglesa continua a ser a de referência: a maior
parte da documentação e dos exemplos está em inglês. Quando uma frase não é lida
como esperava, o editor costuma assinalá-la; a secção 8 reúne os cuidados que
já conhecemos.

Todos os passos se fazem no navegador, em **<https://le2.logicalcontracts.com>**,
sem instalar nada.

## Índice

- [1. Pôr os menus em português](#1-pôr-os-menus-em-português)
- [2. Abrir o programa `cidadania`](#2-abrir-o-programa-cidadania)
- [3. Ler o programa](#3-ler-o-programa)
- [4. Fazer uma consulta](#4-fazer-uma-consulta)
- [5. Ler a explicação](#5-ler-a-explicação)
- [6. Um cenário seu](#6-um-cenário-seu)
- [7. Testes: dizer o que se espera](#7-testes-dizer-o-que-se-espera)
- [8. Cuidados com o português](#8-cuidados-com-o-português)
- [9. Para onde ir a seguir](#9-para-onde-ir-a-seguir)

---

## 1. Pôr os menus em português

O editor tem duas línguas independentes: a dos menus, botões e mensagens, e a
do programa que está aberto. A língua do programa é escolhida pela primeira
frase do próprio programa (secção 3). A dos menus escolhe-se no editor.

Da primeira vez que o editor abre, usa a língua preferida do navegador. Se o
seu navegador já estiver em português, os menus aparecem em português e pode
passar à secção 2. Caso contrário:

1. Abra o editor em <https://le2.logicalcontracts.com>.
2. Abra o menu **Misc**.
3. Coloque o ponteiro do rato sobre **Language**.
4. Na lista que se abre ao lado, selecione **Português**.

A página volta a carregar, já com os menus em português: **Ficheiro**,
**Editar**, **Diversos** e **Ajuda**. O navegador guarda a escolha para a
próxima visita. Para mudar outra vez, o caminho é **Diversos ▸ Língua**.

Com os menus em português, **Ficheiro ▸ Novo** começa um programa novo já com
a primeira frase do Português Lógico.

## 2. Abrir o programa `cidadania`

O servidor guarda vários programas de exemplo. Os de Português Lógico estão na
pasta `pt`. Para abrir o primeiro:

1. Abra o menu **Ficheiro**.
2. Selecione **Abrir exemplo do servidor...**.
3. Na janela que se abre, escreva `cidadania` na caixa de pesquisa.
4. Selecione `pt/cidadania` e abra-o.

O programa aparece no centro do editor, com as palavras-chave a cores. O que
abriu é uma cópia: as alterações que fizer não mudam o ficheiro do servidor.

Há outro caminho, útil para quem só quer ver os programas em português: a
página <https://le2.logicalcontracts.com/multilingual?lang=pt> mostra apenas os
exemplos de Português Lógico, e um clique num deles abre-o no editor. A página
inicial do editor tem uma linha **Outras línguas** que leva até lá.

## 3. Ler o programa

Este é o programa completo. É uma tradução do exemplo clássico de Logical
English sobre a aquisição da cidadania britânica por nascimento:

<!-- from: examples/pt/cidadania.le -->
```le
% Tradução portuguesa do exemplo clássico de cidadania britânica (British Nationality Act).
% Portuguese translation of the classic citizenship.le example, used to test Português Lógico.
a linguagem alvo é: prolog.

os modelos são:
*uma pessoa* adquire cidadania britânica em *uma data*.
*uma pessoa* nasceu em *um lugar* em *uma data*,
*uma data* é posterior ao início de vigência,
*uma pessoa* é a mãe de *uma pessoa*,
*uma pessoa* é o pai de *uma pessoa*,
*uma pessoa* é cidadã britânica em *uma data*,
*uma pessoa* é residente no Reino Unido em *uma data*,
*uma pessoa* diz que *uma frase*,
*uma pessoa* é qualificada para determinar paternidade.

a base de conhecimento cidadania inclui:

uma pessoa adquire cidadania britânica em uma data
se a pessoa nasceu em o Reino Unido em a data
	e a data é posterior ao início de vigência
	e uma outra pessoa é a mãe de a pessoa
    	ou a outra pessoa é o pai de a pessoa
	e a outra pessoa é cidadã britânica em a data
    	ou a outra pessoa é residente no Reino Unido em a data.

uma pessoa é o pai de uma outra pessoa
se uma terceira pessoa diz
    que a pessoa é o pai de a outra pessoa
    e a terceira pessoa é qualificada para determinar paternidade.

uma pessoa X é o pai de uma pessoa Y
    se X diz que X é o pai de Y.

cenário alice é:
    John nasceu em o Reino Unido em 2021-10-09.
	2021-10-09 é posterior ao início de vigência.
	Alice é a mãe de John.
	Alice é cidadã britânica em 2021-10-09.
    um espera respostas ["John adquire cidadania britânica em 2021-10-09"].

cenário harry é:
	John nasceu em o Reino Unido em 2021-10-09.
	2021-10-09 é posterior ao início de vigência.
	Harry é o pai de John.
	Harry é residente no Reino Unido em 2021-10-09.
    um espera respostas ["John adquire cidadania britânica em 2021-10-09"].

cenário confia_harry é:
	John nasceu em o Reino Unido em 2021-10-09.
	2021-10-09 é posterior ao início de vigência.
	Harry diz que Harry é o pai de John.
	Harry é residente no Reino Unido em 2021-10-09.
    um espera respostas ["John adquire cidadania britânica em 2021-10-09"].

cenário alice_harry é:
	John nasceu em o Reino Unido em 2021-10-09.
	2021-10-09 é posterior ao início de vigência.
	Alice é a mãe de John.
	Alice diz que Harry é o pai de John.
    Alice é qualificada para determinar paternidade.
	Harry é residente no Reino Unido em 2021-10-09.
    um espera respostas ["John adquire cidadania britânica em 2021-10-09"].

consulta um é:
    qual pessoa adquire cidadania britânica em qual data.
```

As linhas que começam por `%` são comentários: o sistema ignora-as. Vamos ver
o resto por partes.

### A primeira frase

`a linguagem alvo é: prolog.` diz ao editor que o programa está escrito em
Português Lógico (as palavras `a linguagem alvo é`) e que deve ser executado
pelo motor de raciocínio habitual (`prolog`). Sem esta frase, o editor lê o
programa como inglês, e nada do resto faria sentido.

### Modelos

Antes de usar uma frase, o programa declara a sua forma. Cada forma chama-se
**modelo** e fica depois de `os modelos são:`:

<!-- from: examples/pt/cidadania.le lines 6-9 -->
```le
*uma pessoa* adquire cidadania britânica em *uma data*.
*uma pessoa* nasceu em *um lugar* em *uma data*,
*uma data* é posterior ao início de vigência,
*uma pessoa* é a mãe de *uma pessoa*,
```

As partes entre asteriscos são os espaços que mudam de frase para frase; o
substantivo de cada uma (`pessoa`, `lugar`, `data`) diz que tipo de coisa ali
cabe. As outras palavras (`adquire cidadania britânica em`, `é a mãe de`) são
fixas: é por elas que o sistema reconhece de que modelo é cada frase. Com o
modelo `*uma pessoa* é a mãe de *uma pessoa*`, o sistema aceita a frase
`Alice é a mãe de John` e aceita a pergunta `qual pessoa é a mãe de qual pessoa`.

O modelo `*uma pessoa* diz que *uma frase*` tem um espaço para uma frase
inteira, e não para uma coisa: permite escrever `Harry diz que Harry é o pai
de John`. Um modelo assim chama-se **meta-modelo**.

### Factos

Um **facto** é uma frase que segue um modelo e termina com ponto final. Os
factos deste programa estão nos cenários:

<!-- from: examples/pt/cidadania.le lines 35-38 -->
```le
    John nasceu em o Reino Unido em 2021-10-09.
	2021-10-09 é posterior ao início de vigência.
	Alice é a mãe de John.
	Alice é cidadã britânica em 2021-10-09.
```

`John`, `Alice` e `o Reino Unido` são **constantes**: nomes de coisas
concretas. As datas escrevem-se com o ano primeiro, `2021-10-09`. O programa
escreve `em o Reino Unido` sem contração; também se pode escrever `no Reino
Unido` (secção 8).

### Regras

Uma **regra** diz que uma conclusão é verdadeira se certas condições o forem.
A conclusão vem primeiro, as condições depois de `se`:

<!-- from: examples/pt/cidadania.le lines 18-24 -->
```le
uma pessoa adquire cidadania britânica em uma data
se a pessoa nasceu em o Reino Unido em a data
	e a data é posterior ao início de vigência
	e uma outra pessoa é a mãe de a pessoa
    	ou a outra pessoa é o pai de a pessoa
	e a outra pessoa é cidadã britânica em a data
    	ou a outra pessoa é residente no Reino Unido em a data.
```

Repare nos artigos. `uma pessoa` introduz uma **variável**, um lugar que
qualquer pessoa pode ocupar; `a pessoa`, mais adiante, refere-se à mesma
pessoa. `uma outra pessoa` introduz uma segunda variável, e `a outra pessoa`
volta a ela. Em toda a regra, as mesmas palavras designam a mesma coisa.

O recuo das linhas faz parte do significado. Cada linha com `ou` está mais
recuada do que a de cima e é uma alternativa a essa linha: a outra pessoa tem
de ser a mãe *ou* o pai, e tem de ser cidadã britânica *ou* residente no Reino
Unido. Lida em voz alta, a regra diz: uma pessoa adquire a cidadania britânica
numa data se nasceu no Reino Unido nessa data, se a data é posterior ao início
de vigência da lei, e se a mãe ou o pai é cidadão britânico ou residente no
Reino Unido nessa data.

As duas regras seguintes dizem quando alguém é o pai de alguém: quando uma
terceira pessoa, qualificada para o determinar, o diz; ou quando o próprio o
diz. A segunda escreve as variáveis com letras, `uma pessoa X` e `uma pessoa
Y`, o que é útil quando a mesma frase menciona duas pessoas do mesmo tipo.

As regras ficam depois de `a base de conhecimento cidadania inclui:`. A
**base de conhecimento** é o conjunto das regras do programa; `cidadania` é o
seu nome.

### Cenários e consultas

Um **cenário** é um conjunto de factos com nome: descreve um caso. Este
programa tem quatro cenários (`alice`, `harry`, `confia_harry` e
`alice_harry`), que variam a forma como John se liga a um progenitor
britânico ou residente. Uma **consulta** é a pergunta que se faz ao programa:

<!-- from: examples/pt/cidadania.le lines 64-65 -->
```le
consulta um é:
    qual pessoa adquire cidadania britânica em qual data.
```

`qual pessoa` e `qual data` são as lacunas que o sistema vai preencher. A
última linha de cada cenário, a que começa por `um espera respostas`, é um
teste: fica para a secção 7.

## 4. Fazer uma consulta

As consultas fazem-se no separador **Consulta**, na parte de baixo do editor.

1. Na lista **Cenário**, selecione `alice`.
2. Na lista **Consulta**, selecione `qual pessoa adquire cidadania britânica em
   qual data (um)`.
3. Clique no botão **Consulta**.

Do lado esquerdo, sob **RESPOSTAS**, aparece uma resposta:

- *John adquire cidadania britânica em 2021-10-09*

Experimente os outros três cenários: cada um dá a mesma resposta, por um
caminho diferente. No cenário `harry`, por exemplo, o pai não é cidadão
britânico mas é residente no Reino Unido, e isso basta.

Se o programa tiver um erro, o botão **Consulta** não funciona; procure
primeiro as linhas sublinhadas a vermelho no texto. Se uma consulta demorar,
aparece um botão **Interromper** que a para.

O endereço no topo do navegador passa a incluir o exemplo, o cenário e a
consulta. Quem receber esse endereço vê a mesma consulta.

## 5. Ler a explicação

Depois de uma consulta, a primeira resposta fica selecionada e o painel
**EXPLICAÇÃO**, à direita, mostra porque é que a resposta é verdadeira. No
cenário `alice`, a explicação é uma árvore com a resposta no topo e, por baixo,
as quatro condições da regra que se verificaram:

- *John adquire cidadania britânica em 2021-10-09*
  - *John nasceu no Reino Unido em 2021-10-09*
  - *2021-10-09 é posterior ao início de vigência*
  - *Alice é a mãe de John*
  - *Alice é cidadã britânica em 2021-10-09*

Cada linha corresponde a uma condição, e a cor diz o que o sistema concluiu
sobre ela: verde quando a provou, vermelho quando não a conseguiu provar, e
âmbar quando a teve de supor (o exemplo `desconhecidos` mostra estas
suposições). Aqui todas as linhas estão a verde. Das alternativas com `ou`, a
árvore mostra só a que se verificou: a mãe, e não o pai; a cidadania, e não a
residência.

Para ver de onde vem uma linha:

1. Clique numa linha da árvore.

O editor salta para a regra ou o facto que a produziu e destaca-o. Os botões
`−` e `+` fecham e abrem os ramos da árvore. Um clique com o botão direito do
rato na árvore oferece **Copiar explicação**, que copia a explicação em texto,
pronta a colar num documento.

Vale a pena ver também a explicação do cenário `alice_harry`. Nele, John tem
dois progenitores: a mãe, Alice, não é cidadã britânica, mas diz que Harry é o
pai, e é qualificada para o determinar. A árvore mostra o raciocínio em dois
andares: Harry é o pai porque Alice o diz, e John adquire a cidadania porque o
pai é residente no Reino Unido.

## 6. Um cenário seu

Até aqui usámos os casos que vieram com o programa. Agora vamos escrever dois:
o de Rui, cuja mãe, Rita, é residente no Reino Unido, e o mesmo caso sem essa
residência.

1. No editor, coloque o cursor na linha em branco antes de `consulta um é:`.
2. Escreva os dois cenários abaixo.
3. No separador **Consulta**, abra a lista **Cenário**, que passa a incluir
   `rita` e `sem_ligação`.
4. Selecione `rita` e clique em **Consulta**.

```le
cenário rita é:
    Rui nasceu no Reino Unido em 2023-05-02.
    2023-05-02 é posterior ao início de vigência.
    Rita é a mãe de Rui.
    Rita é residente no Reino Unido em 2023-05-02.
    um espera respostas ["Rui adquire cidadania britânica em 2023-05-02"].

cenário sem_ligação é:
    Rui nasceu no Reino Unido em 2023-05-02.
    2023-05-02 é posterior ao início de vigência.
    Rita é a mãe de Rui.
    um espera respostas [].
```

O cenário `rita` dá a resposta *Rui adquire cidadania britânica em
2023-05-02*. Repare que estes factos escrevem `no Reino Unido`, com contração,
e o programa lê-os como `em o Reino Unido`: as duas formas são a mesma frase.

Agora selecione `sem_ligação` e clique de novo em **Consulta**. Neste cenário,
Rita é a mãe de Rui, mas não é cidadã britânica nem residente no Reino Unido,
e nada diz quem é o pai. A lista de respostas mostra **Sem respostas (falso)**,
e o painel **EXPLICAÇÃO** mostra agora porque é que a consulta falhou: as
condições que se verificaram aparecem a verde (Rui nasceu no Reino Unido, Rita
é a mãe de Rui) e as que faltaram a vermelho (*Rita é cidadã britânica em
2023-05-02*, *Rita é residente no Reino Unido em 2023-05-02* e *uma pessoa é o
pai de Rui*).

Um cenário é a forma mais simples de perguntar "e se?": copia-se um cenário,
muda-se um facto e compara-se a resposta.

## 7. Testes: dizer o que se espera

Os dois cenários da secção anterior terminam com uma linha como esta:

```le
    um espera respostas ["Rui adquire cidadania britânica em 2023-05-02"].
```

Esta linha é um **teste**. Diz que, neste cenário, a consulta `um` deve dar
exatamente estas respostas, escritas entre aspas e separadas por vírgulas
dentro dos parênteses retos. `um espera respostas []` diz que a consulta não
deve dar resposta nenhuma, como no cenário `sem_ligação`.

Para correr todos os testes do programa de uma vez:

1. Abra o menu **Diversos**.
2. Selecione **Executar os Testes do Programa…**.

Abre-se uma janela com o título **Testes de** seguido do nome do ficheiro. Na
primeira linha lê-se quantos testes passaram e quantos falharam; neste
programa, com os seus dois cenários, os seis testes passam. Por baixo, uma
tabela tem uma linha por teste, com as colunas **Cenário**, **Consulta**,
**Esperado** e **Obtido**, e um ✓ verde à esquerda de cada teste que passou.

Para ver um teste a falhar, mude a data esperada no cenário `rita` de
`2023-05-02` para `2023-05-03` e corra os testes outra vez. A linha de `rita`
aparece agora com um ✗ vermelho: em **Esperado** está a data que escreveu, em
**Obtido** a que o programa deu. Um clique nessa linha seleciona o cenário e a
consulta no separador **Consulta**, para que possa ver a explicação. Reponha a
data certa no fim.

Os testes são o que permite mudar um programa com confiança. Quando se corrige
uma regra, basta correr os testes para saber se algum caso que já estava certo
deixou de o estar.

## 8. Cuidados com o português

O Português Lógico lê português, mas com algumas limitações que convém
conhecer desde o início.

- **Contrações.** `no`, `na`, `do`, `da`, `ao`, `pelo` e as restantes são lidas
  como `em o`, `em a`, `de o`, `de a`, `a o`, `por o`, e assim por diante. Pode
  escrever qualquer das duas formas. A explicação mostra a forma contraída
  (*John nasceu no Reino Unido*), mas uma resposta pode mostrar a forma
  desdobrada (*de o*, *em o*). Para respostas que se leiam bem, evite que uma
  contração caia entre um espaço de um modelo e um nome que leve artigo.
- **Números.** A vírgula é o separador decimal e o ponto separa os milhares:
  `1,5` é um e meio, `1.234.567` é mais de um milhão. Numa lista, escreva um
  espaço depois de cada vírgula, `[1, 5]`, para que o editor não a leia como
  vírgula decimal. O exemplo `despesas` usa números com vírgula.
- **Datas** escrevem-se sempre com o ano primeiro: `2026-12-08`.
- **Dois espaços seguidos num modelo** não são aceites, nem em português nem
  noutra língua: entre `*uma pessoa*` e `*uma coisa*` tem de haver pelo menos
  uma palavra fixa.

## 9. Para onde ir a seguir

Os outros três programas da pasta `pt` mostram construções que este tutorial
não usou:

- `desconhecidos` responde com suposições (um modelo marcado `desconhecido`),
  usa `a menos que` para uma exceção e `não pode ser verdade que` para proibir
  uma combinação de factos;
- `despesas` soma valores (`a soma de cada … tal que`), usa `não é o caso que`
  para a negação e `para todos os casos em que` para uma condição que tem de
  valer em todos os casos;
- `dobragem` mostra modelos que se encadeiam por preposições
  (`ao abrigo de`, `relativo a`).

Dois programas maiores aplicam o Português Lógico a legislação portuguesa: os
deveres do mediador de seguros antes do contrato
(`regulatory/pt_distribuicao_seguros`) e a prestação social única
(`regulatory/pt_prestacao_social_unica`). Ambos se abrem com **Ficheiro ▸
Abrir exemplo do servidor...**.

Para consultar uma construção, o [Resumo da sintaxe do Português
Lógico](../reference/language.pt.md) descreve cada uma, com as mesmas secções
numeradas da referência inglesa. O guia [Logical English in other
languages](../guide/languages.md) compara as palavras-chave das seis línguas.
E o tutorial inglês, [A Gentle Introduction to Logical English
2](intro-to-le/intro-to-le.md), vai muito mais longe: o caso "e se?" com
**Variações de cenário**, as suposições, a pergunta "porque não?", as
citações das fontes, o depurador e os ecrãs para os utilizadores de um
programa. Tudo o que lá se mostra funciona também num programa em português,
com as palavras-chave do Português Lógico.

Os programas em português estão também no repositório público, em
[`examples/pt/`](https://github.com/LogicalContractsOrg/LogicalEnglish2/tree/main/examples/pt).

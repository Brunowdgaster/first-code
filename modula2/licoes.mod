(* licoes.mod -- as cinco licoes em Modula-2, a linguagem que Wirth escreveu
   DEPOIS do Pascal.

       gm2 -o modula2/bin_licoes modula2/licoes.mod
       ./modula2/bin_licoes 3

   Emite o traco da licao na saida padrao, no formato do TRACO.md, e tem de
   ser byte a byte identico ao de pascal/licoes.pas.

   ## Por que esta linguagem esta neste projeto, e nao em outro

   O p14 e um curriculo de ensino, e o Modula-2 (1978) e literalmente a
   linguagem que Niklaus Wirth escreveu DEPOIS do Pascal (1970), para corrigi-lo
   -- na ETH Zurique, para ensinar. O projeto ja tem Pascal. Entao o par
   Pascal -> Modula-2 nao e "mais uma linguagem": e a progressao de conceitos
   do proprio curriculo, aplicada ao PROJETISTA em vez ao aluno.

   O que Wirth mudou, e que se ve lado a lado com pascal/licoes.pas:

   1. MODULOS DE VERDADE. O Pascal tem um unico escopo global por arquivo e o
      `uses` do dialeto. O Modula-2 tem `MODULE`, `IMPORT` e `FROM x IMPORT y`,
      com interface (.def) separada da implementacao (.mod). Foi a invencao
      que o C nunca teve e que o Java copiou vinte anos depois.

   2. SENSIBILIDADE A MAIUSCULA. O Pascal NAO distingue `Frente` de `frente`;
      o Modula-2 distingue, e as palavras reservadas sao TODAS em maiuscula.
      Para uma linguagem de ensino isso e uma decisao pedagogica: o aluno ve a
      estrutura do programa sem ler as palavras.

   3. TODO BLOCO FECHA COM O NOME. `END Volta;` e nao `end;`. O compilador
      CONFERE o nome -- um `END` com o nome errado e erro de compilacao, e nao
      um bloco fechado no lugar errado. E a resposta de Wirth ao erro mais
      comum do Pascal: `begin`/`end` desbalanceados que compilam.

   4. `RETURN` em vez de `Exit`. No Pascal o `Exit` e um procedimento da
      biblioteca; aqui e palavra da linguagem.

   ## O ACHADO: a biblioteca existe em CINCO dialetos paralelos

   O GNU Modula-2 instala a biblioteca cinco vezes:

       /usr/lib/gcc/x86_64-linux-gnu/15/m2/m2pim    <- o livro de Wirth
                                          m2iso    <- a norma ISO 10514
                                          m2log    <- compatibilidade Logitech
                                          m2min    <- minima
                                          m2cor    <- co-rotinas

   E os modulos NAO sao os mesmos. Medido:

       NumberIO  esta em m2pim, e tem WriteInt
       WholeStr  esta em m2iso, e tem StrToInt (com flag de resultado)
       Conversions esta em m2log, e tem ConvertInteger

   Converter texto em inteiro tem nome, assinatura e modulo DIFERENTES em cada
   dialeto. Isso nao e desleixo do empacotador: e a fragmentacao historica do
   Modula-2 tornada concreta em nome de diretorio -- a norma ISO saiu em 1996,
   dezoito anos depois da linguagem, e ate la cada implementacao fez a sua.

   Este arquivo usa PIM, que e o padrao do gm2 e o do livro. E NAO usa nenhuma
   conversao de biblioteca: ver `LicaoPedida` abaixo.
*)

MODULE licoes;

FROM StrIO IMPORT WriteString, WriteLn;
FROM NumberIO IMPORT WriteInt;
FROM Args IMPORT GetArg, Narg;
IMPORT libc;
IMPORT FIO;

(* FIO e qualificado, e nao `FROM FIO IMPORT WriteString`, porque o nome
   COLIDIRIA com o WriteString do StrIO importado acima. Em Modula-2 dois
   `FROM ... IMPORT` do mesmo nome e erro de compilacao, e nao sombreamento
   silencioso -- que e o que aconteceria num `using namespace` de C++ ou num
   `import *` de Python. O modulo nomeado forca a decisao a ser escrita. *)

(* ------------------------------------------------------------- o traco

   Os seis comandos do TRACO.md, e nada mais. A intersecao deliberada: o
   Scratch e o Blockly tem cor e posicao absoluta, o Logo tem outras, o Pascal
   nao tem nenhuma. O formato e o que todas as cinco conseguem.

   `WriteInt(n, 1)` com largura 1 escreve o numero sem preenchimento -- a
   largura e o MINIMO, nao o fixo. Conferido, porque o `whole` do Algol 68
   neste mesmo portfolio preenche com espaco e forca sinal, e eu nao queria
   descobrir isso por um `cmp` falhando.
*)

PROCEDURE Frente(Passos: INTEGER);
BEGIN
  WriteString("F "); WriteInt(Passos, 1); WriteLn
END Frente;

PROCEDURE Tras(Passos: INTEGER);
BEGIN
  WriteString("B "); WriteInt(Passos, 1); WriteLn
END Tras;

PROCEDURE Direita(Graus: INTEGER);
BEGIN
  WriteString("R "); WriteInt(Graus, 1); WriteLn
END Direita;

PROCEDURE Esquerda(Graus: INTEGER);
BEGIN
  WriteString("L "); WriteInt(Graus, 1); WriteLn
END Esquerda;

PROCEDURE CanetaCima;
BEGIN
  WriteString("PU"); WriteLn
END CanetaCima;

PROCEDURE CanetaBaixo;
BEGIN
  WriteString("PD"); WriteLn
END CanetaBaixo;

(* --------------------------------------------------- LICAO 1 -- sequencia

   Comandos em ordem. A tartaruga tem ESTADO: o terceiro `F 100` desenha em
   outro lugar que o primeiro, e nada no texto do programa diz isso.
*)

PROCEDURE Licao1;
BEGIN
  Frente(100); Direita(90);
  Frente(100); Direita(90);
  Frente(100); Direita(90);
  Frente(100); Direita(90)
END Licao1;

(* --------------------------------------------------- LICAO 2 -- repeticao

   O laco e uma ABREVIACAO, nao uma coisa nova -- e o curriculo PROVA isso: o
   traco desta licao e byte a byte identico ao da licao 1.

   A pergunta que todo iniciante faz ao ver um laco ("isso faz a mesma
   coisa?") e respondida por um diff vazio, e nao pela palavra do professor. A
   suite compara os dois tracos.
*)

PROCEDURE Licao2;
VAR i: INTEGER;
BEGIN
  FOR i := 1 TO 4 DO
    Frente(100);
    Direita(90)
  END
END Licao2;

(* ------------------------------------- LICAO 3 -- procedimento com parametro

   Dar NOME a uma ideia, e depois varia-la. `Poligono(3)`, `Poligono(4)`,
   `Poligono(6)`: o mesmo nome, tres desenhos.

   O `360 DIV Lados` e onde a geometria entra: a soma dos giros de uma volta
   fechada e sempre 360, que e um teorema disfarcado de brincadeira.

   `DIV` e nao `/`: divisao INTEIRA, porque o traco so tem inteiros. E os
   lados escolhidos (3, 4, 6) sao os que dividem 360 exatamente -- 7 daria
   51,43 e o desenho nao fecharia. E a primeira vez que o curriculo encosta em
   "o computador trunca", e e deliberado.

   EU AFIRMEI AQUI QUE `/` SOBRE INTEGER ERA ERRO DE TIPO, E MEDI O
   CONTRARIO.

       360 DIV 7 = 51
       360 /   7 = 51      <-- compila, sem aviso nenhum

   O `/` e aceito sobre INTEGER no GNU Modula-2 e faz a MESMA divisao
   truncada do `DIV`. Transportei a regra do Pascal, onde `/` sobre inteiro da
   REAL e atribuir a um inteiro e erro, e nao conferi.

   E a verdade e PIOR para uma linguagem de ensino que a minha afirmacao
   falsa: o operador que o aluno vai escrever por instinto trunca em silencio,
   e nada no codigo nem no compilador avisa. Este arquivo usa `DIV` porque e
   explicito, nao porque a alternativa falharia.

   E os negativos, medidos na mesma sonda:

       -7 DIV 2 = -3       <-- trunca PARA ZERO, nao piso
       -7 MOD 2 = -1       <-- sinal do DIVIDENDO

   Vale registrar que isso DISCORDA do Algol 68 deste mesmo portfolio, onde
   `-7 MOD 2 = 1` (nao-negativo), e CONCORDA com o C e com o SMOD da EVM. Tres
   linguagens da mesma familia estruturada, tres respostas -- e nenhuma das
   licoes aqui usa numero negativo, entao a suite nunca encostaria nisso.
*)

PROCEDURE Poligono(Lados: INTEGER; Tamanho: INTEGER);
VAR i: INTEGER;
BEGIN
  FOR i := 1 TO Lados DO
    Frente(Tamanho);
    Direita(360 DIV Lados)
  END
END Poligono;

PROCEDURE Licao3;
BEGIN
  Poligono(3, 80);
  CanetaCima; Frente(120); CanetaBaixo;
  Poligono(4, 80);
  CanetaCima; Frente(120); CanetaBaixo;
  Poligono(6, 80)
END Licao3;

(* ------------------------------------- LICAO 4 -- recursao com parada

   Um procedimento que CHAMA A SI MESMO, e a condicao que o faz parar.

   A espiral e o exemplo canonico porque a parada e VISIVEL: cada chamada
   encurta o passo, e quando o passo fica pequeno demais a figura acaba. O
   aluno ve a recursao terminar, em vez de ouvir que ela termina.

   O `RETURN` vem ANTES da primeira acao, de proposito: e a forma que nao
   executa nada no caso base. Por a condicao no fim e o erro classico, e
   produz um traco a mais -- que o traco esperado pega.

   `RETURN` sem valor, num procedimento sem resultado, e palavra da LINGUAGEM
   aqui. No Pascal o equivalente e `Exit`, que e um procedimento da
   biblioteca. A diferenca aparece no erro: um `RETURN` com valor aqui nao
   compila, e um `Exit` chamado errado no Pascal compila.
*)

PROCEDURE Espiral(Passo: INTEGER);
BEGIN
  IF Passo < 10 THEN
    RETURN
  END;
  Frente(Passo);
  Direita(60);
  Espiral(Passo - 10)
END Espiral;

PROCEDURE Licao4;
BEGIN
  Espiral(100)
END Licao4;

(* ------------------------------------- LICAO 5 -- recursao que ramifica

   DUAS chamadas recursivas. E onde a recursao deixa de ser um laco
   disfarcado.

   A arvore e o exemplo pelo qual o Logo foi inventado: o galho se divide em
   dois, cada um se divide em dois, e o desenho que sai nao tem como ser
   escrito com repeticao simples. Sem recursao, exige administrar uma pilha a
   mao.
*)

PROCEDURE Arvore(Tamanho: INTEGER);
BEGIN
  IF Tamanho < 20 THEN
    RETURN
  END;

  Frente(Tamanho);

  Esquerda(30);
  Arvore(Tamanho - 20);
  Direita(60);
  Arvore(Tamanho - 20);
  Esquerda(30);

  (* Volta ao ponto de divisao. Sem isto cada galho desloca a origem do
     seguinte, a arvore sai torta -- e o traco esperado pega. *)
  Tras(Tamanho)
END Arvore;

PROCEDURE Licao5;
BEGIN
  Arvore(80)
END Licao5;

(* ------------------------------------------------------------ o argumento

   Um digito, lido a mao, e nenhuma conversao de biblioteca.

   Isso NAO e para evitar o dialeto (ver o achado no cabecalho): e porque uma
   conversao generica aceita sinal, espaco e zeros a esquerda, entao
   `bin_licoes " +3"` passaria como licao 3. A suite exige que a licao 9
   FALHE, e um argumento invalido que escorrega e pior que um que estoura.

   `ORD(c) - ORD('0')` e a conversao de digito: `ORD` sobre CHAR da a posicao
   no conjunto de caracteres.
*)

PROCEDURE LicaoPedida(VAR qual: INTEGER): BOOLEAN;
VAR
  s: ARRAY [0..63] OF CHAR;
BEGIN
  IF Narg() <> 2 THEN
    RETURN FALSE
  END;
  IF NOT GetArg(s, 1) THEN
    RETURN FALSE
  END;
  (* exatamente um caractere: s[1] tem de ser o terminador *)
  IF (s[0] < '0') OR (s[0] > '9') OR (s[1] <> 0C) THEN
    RETURN FALSE
  END;
  qual := ORD(s[0]) - ORD('0');
  RETURN (qual >= 1) AND (qual <= 5)
END LicaoPedida;

VAR
  qual: INTEGER;
BEGIN
  IF NOT LicaoPedida(qual) THEN
    (* O erro vai para stderr e o codigo e 64 (EX_USAGE), igual ao
       pascal/licoes.pas. A suite confere o codigo, nao a mensagem. *)
    FIO.WriteString(FIO.StdErr, "uso: licoes <1..5>");
    FIO.WriteLine(FIO.StdErr);
    FIO.FlushOutErr;
    libc.exit(64)
  END;

  CASE qual OF
    1: Licao1 |
    2: Licao2 |
    3: Licao3 |
    4: Licao4 |
    5: Licao5
  END
END licoes.

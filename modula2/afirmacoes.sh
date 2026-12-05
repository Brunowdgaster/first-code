#!/usr/bin/env bash
# afirmacoes.sh -- mede as afirmacoes que modula2/licoes.mod faz sobre a
# linguagem, em vez de pedir que se confie nelas.
#
#     bash modula2/afirmacoes.sh
#
# ## Por que este arquivo existe
#
# O cabecalho de `licoes.mod` compara Modula-2 com Pascal e lista o que Wirth
# mudou. Cada item daquela lista e uma afirmacao sobre o compilador, e a
# primeira versao do arquivo tinha UMA ERRADA:
#
#     "No Modula-2 o `/` sobre INTEGER e ERRO DE TIPO"
#
# E falso. Ele compila, sem aviso nenhum, e faz a mesma divisao truncada do
# `DIV`. Eu transportei a regra do Pascal -- onde `/` sobre inteiro da REAL e
# atribuir a um inteiro falha -- e nao conferi.
#
# A verdade e PIOR para uma linguagem de ensino que a afirmacao falsa: o
# operador que o aluno escreve por instinto trunca em silencio.
#
# Entao as afirmacoes passaram a ser medidas aqui, uma por programa minimo, e
# a suite roda este arquivo. Se uma versao futura do gm2 mudar de
# comportamento, o teste muda de cor em vez de o README continuar errado.
set -uo pipefail
cd "$(dirname "$0")/.."

command -v gm2 >/dev/null 2>&1 || { echo "gm2 ausente" >&2; exit 127; }

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# prova <esperado: COMPILA|RECUSA> <rotulo>  (o fonte vem do stdin)
prova() {
    local esperado=$1 rotulo=$2 nome
    nome="t$RANDOM"
    sed "s/@NOME@/$nome/g" > "$TMP/$nome.mod"
    local obtido
    if timeout 120 gm2 -c -o /dev/null "$TMP/$nome.mod" \
         > "$TMP/$nome.log" 2>&1; then
        obtido=COMPILA
    else
        obtido=RECUSA
    fi
    if [ "$obtido" = "$esperado" ]; then
        printf '  ok     %-46s %s\n' "$rotulo" "$obtido"
    else
        printf '  FALHA  %-46s esperava %s, obteve %s\n' \
            "$rotulo" "$esperado" "$obtido"
        grep -oE 'error: .*' "$TMP/$nome.log" | head -1 | sed 's/^/           /'
        RUINS=$((RUINS + 1))
    fi
}

RUINS=0
echo
echo "o que Wirth mudou do Pascal, medido no gm2 $(gm2 -dumpversion)"
echo

# 1. Todo bloco fecha com o NOME, e o compilador confere.
#    E a resposta de Wirth ao erro mais comum do Pascal: begin/end
#    desbalanceados que compilam e fecham o bloco no lugar errado.
prova RECUSA "END com o nome errado" <<'EOF'
MODULE @NOME@;
PROCEDURE Volta;
BEGIN
END Outra;
END @NOME@.
EOF

# 2. A linguagem distingue maiuscula de minuscula; o Pascal NAO.
prova RECUSA "chamar 'frente' tendo definido 'Frente'" <<'EOF'
MODULE @NOME@;
PROCEDURE Frente;
BEGIN
END Frente;
BEGIN
  frente
END @NOME@.
EOF

# 3. Dois `FROM ... IMPORT` do mesmo nome e ERRO ("name clash"), e nao
#    sombreamento silencioso -- que e o que um `using namespace` do C++ ou um
#    `import *` do Python fariam. E por isso que licoes.mod importa o FIO
#    qualificado: o WriteString dele colide com o do StrIO.
prova RECUSA "dois FROM IMPORT do MESMO nome" <<'EOF'
MODULE @NOME@;
FROM StrIO IMPORT WriteString;
FROM FIO IMPORT WriteString;
BEGIN
END @NOME@.
EOF

# 4. RETURN e palavra da LINGUAGEM, e o compilador confere a aridade nos dois
#    sentidos. No Pascal o equivalente e `Exit`, um procedimento da
#    biblioteca -- e um `Exit` chamado errado compila.
prova RECUSA "RETURN sem valor numa funcao COM resultado" <<'EOF'
MODULE @NOME@;
PROCEDURE P(): INTEGER;
BEGIN
  RETURN
END P;
BEGIN
END @NOME@.
EOF

prova RECUSA "RETURN com valor num procedimento SEM resultado" <<'EOF'
MODULE @NOME@;
PROCEDURE P;
BEGIN
  RETURN 1
END P;
BEGIN
END @NOME@.
EOF

# 5. A AFIRMACAO QUE EU ERREI. Esperado COMPILA, de proposito: o teste
#    registra que `/` sobre INTEGER e aceito, que era o contrario do que o
#    cabecalho dizia antes de eu medir.
prova COMPILA "/ sobre INTEGER (o que eu afirmei ser erro)" <<'EOF'
MODULE @NOME@;
VAR x: INTEGER;
BEGIN
  x := 360 / 7
END @NOME@.
EOF

echo
echo "e o que esses operadores VALEM"
echo

cat > "$TMP/v.mod" <<'EOF'
MODULE v;
FROM StrIO IMPORT WriteString, WriteLn;
FROM NumberIO IMPORT WriteInt;
VAR x: INTEGER;
BEGIN
  x := 360 DIV 7; WriteString("  360 DIV 7 = "); WriteInt(x, 1); WriteLn;
  x := 360 / 7;   WriteString("  360 /   7 = "); WriteInt(x, 1); WriteLn;
  x := -7 DIV 2;  WriteString("   -7 DIV 2 = "); WriteInt(x, 1); WriteLn;
  x := -7 MOD 2;  WriteString("   -7 MOD 2 = "); WriteInt(x, 1); WriteLn
END v.
EOF
if timeout 300 gm2 -o "$TMP/v" "$TMP/v.mod" 2>/dev/null && [ -x "$TMP/v" ]; then
    "$TMP/v"
    echo
    echo "  O 360/7 dar o MESMO 51 do DIV e o achado: o operador que o aluno"
    echo "  escreve por instinto trunca em silencio, sem aviso do compilador."
    echo
    echo "  E o -7 MOD 2 = -1 (sinal do dividendo) DISCORDA do Algol 68 deste"
    echo "  mesmo portfolio, onde da 1 (nao-negativo), e CONCORDA com o C e"
    echo "  com o SMOD da EVM. Nenhuma licao usa negativo, entao a suite nunca"
    echo "  encostaria nisso por conta propria."
else
    echo "  FALHA  nao consegui medir os valores"
    RUINS=$((RUINS + 1))
fi

echo
if [ $RUINS -eq 0 ]; then
    echo "  todas as afirmacoes conferem com o compilador"
else
    echo "  $RUINS afirmacao(oes) nao confere(m) -- o README esta errado"
fi
exit $((RUINS > 0))

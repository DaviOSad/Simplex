# Exemplos

Casos de teste para o solver Simplex (forma padrão) e checagem de certificados.

## Estrutura

```
examples/
├─ entrada/       # Arquivos de entrada (example01.txt … example12.txt)
├─ gabaritos/     # Saídas de referência (do enunciado)
└─ saida/         # Saídas geradas pelo solver (sol_exampleXX.txt)
```

## Formato de entrada

```
n m
c1 c2 … cm
a1,1 a1,2 … a1,m b1
…
an,1 an,2 … an,m bn
```

Problema na forma padrão: maximizar c^T x, sujeito a A x = b e x ≥ 0. A e/ou b podem ter valores negativos; o solver usa Duas Fases quando necessário.

## Como executar

Um exemplo individual (Windows PowerShell):

```powershell
julia .\src\Simplex.jl .\examples\entrada\example01.txt .\examples\saida\sol_example01.txt
```

Todos os exemplos em lote:

```powershell
$inDir = '.\examples\entrada'
$outDir = '.\examples\saida'
Get-ChildItem $inDir -Filter 'example*.txt' | Sort-Object Name | ForEach-Object {
  $name = $_.BaseName
  $in = $_.FullName
  $out = Join-Path $outDir ("sol_" + $name + ".txt")
  julia '.\src\Simplex.jl' $in $out
}
```

No Linux/Ubuntu 20.04:

Um exemplo individual:

```bash
julia ./src/Simplex.jl ./examples/entrada/example01.txt ./examples/saida/sol_example01.txt
```

Todos os exemplos em lote:

```bash
for f in ./examples/entrada/example*.txt; do
  name=$(basename "$f" .txt)
  out="./examples/saida/sol_${name}.txt"
  julia ./src/Simplex.jl "$f" "$out"
done
```

## Formato de saída do solver

- `otima` (linha 1) e valor de z (linha 2, 3 casas) quando há solução ótima
- `inviavel` quando não existe solução
- `ilimitada` quando o problema é ilimitado
- `erro` em caso de falha

Para ver/checar certificados e provas detalhadas no terminal, use o Certificador:

```powershell
# Ótimo
julia .\src\Certificador.jl .\examples\entrada\example01.txt

# Inviável
julia .\src\Certificador.jl .\examples\entrada\example05.txt

# Ilimitado
julia .\src\Certificador.jl .\examples\entrada\example12.txt
```

No Linux/Ubuntu 20.04:

```bash
# Ótimo
julia ./src/Certificador.jl ./examples/entrada/example01.txt

# Inviável
julia ./src/Certificador.jl ./examples/entrada/example05.txt

# Ilimitado
julia ./src/Certificador.jl ./examples/entrada/example12.txt
```

## Observações

- As saídas em `examples/saida/` podem ser comparadas aos `gabaritos/`. O formato pode ser mais enxuto que os gabaritos; use o Certificador para verificar certificados e equalidades numéricas.
- O solver não depende de LinearAlgebra; operações básicas de álgebra linear são implementadas no código.
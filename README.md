# Simplex

## Descrição

Este repositório contém a implementação do **Método Simplex** utilizando a abordagem de **Tableau** para resolução de problemas de programação linear.

O Método Simplex é um algoritmo fundamental na área de Pesquisa Operacional, que permite encontrar a solução ótima de problemas de programação linear. A implementação utiliza a representação em tableau (tabela), que é uma forma organizada de apresentar e manipular as equações do sistema linear durante as iterações do algoritmo.

## Características da Implementação

### Método Tableau
- **Representação tabular**: O problema é organizado em uma tabela que contém os coeficientes das variáveis, as restrições e a função objetivo
- **Operações de pivoteamento**: Implementação das operações fundamentais para transformar o tableau através de eliminação gaussiana
- **Identificação da solução ótima**: Critérios para determinar quando a solução ótima foi encontrada
- **Detecção de casos especiais**: Identificação de soluções ilimitadas ou infactíveis

### Funcionalidades
- Resolução de problemas de maximização e minimização
- Suporte a restrições do tipo ≤, ≥ e =
- Conversão automática para a forma padrão
- Adição de variáveis de folga e artificiais quando necessário
- Exibição passo a passo das iterações do tableau

## Estrutura do Projeto

```
Simplex/
├── src/                   # Código fonte da implementação
├── examples/              # Exemplos de problemas de programação linear
├── tests/                 # Testes unitários
└── docs/                  # Documentação adicional
```

## Objetivos Acadêmicos

Este projeto foi desenvolvido como parte do Trabalho Prático 2 (TP2) da disciplina de Pesquisa Operacional, com os seguintes objetivos:

- Compreender profundamente o funcionamento do Método Simplex
- Implementar o algoritmo utilizando a representação em tableau
- Aplicar conhecimentos teóricos em uma implementação prática
- Validar a implementação com casos de teste diversos

## Como Usar

[Instruções de uso serão adicionadas conforme o desenvolvimento do projeto]

## Autor
Davi Oliveira Sad
Desenvolvido como parte dos estudos em Pesquisa Operacional - UFMG
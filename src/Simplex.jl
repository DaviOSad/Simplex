#Implementação do Método Simplex usando Tableau
#Pesquisa Operacional - 2025.2
#Autor: Davi Oliveira Sad
using Printf

#Cria uma matriz identidade de tamanho n×n.
function criar_matriz_identidade(n::Int)
    I_matrix = zeros(Float64, n, n)
    for i in 1:n
        I_matrix[i, i] = 1.0
    end
    return I_matrix
end

#Transpõe matriz
function transpor_matriz(M::Matrix{Float64})
    n, m = size(M)
    T = Array{Float64}(undef, m, n)
    @inbounds for i in 1:n
        for j in 1:m
            T[j, i] = M[i, j]
        end
    end
    return T
end

#Produto de matriz por vetor
function multiplicar_matriz_vetor(A::Matrix{Float64}, v::Vector{Float64})
    n, m = size(A)
    if length(v) != m
        error("Dimensões incompatíveis em A*v: $(n)x$(m) * $(length(v))")
    end
    r = zeros(Float64, n)
    @inbounds for i in 1:n
        s = 0.0
        for j in 1:m
            s += A[i, j] * v[j]
        end
        r[i] = s
    end
    return r
end

#Produto de matrizes
function multiplicar_matriz_matriz(A::Matrix{Float64}, B::Matrix{Float64})
    n, m = size(A)
    m2, p = size(B)
    if m != m2
        error("Dimensões incompatíveis em A*B: $(n)x$(m) * $(m2)x$(p)")
    end
    C = zeros(Float64, n, p)
    @inbounds for i in 1:n
        for k in 1:p
            s = 0.0
            for j in 1:m
                s += A[i, j] * B[j, k]
            end
            C[i, k] = s
        end
    end
    return C
end

#Solver de sistema linear
function resolver_sistema(A::Matrix{Float64}, b::Vector{Float64})
    n, m = size(A)
    if n != m
        error("Matriz não quadrada em resolver_sistema: $(n)x$(m)")
    end
    if length(b) != n
        error("Dimensão incompatível do vetor b: $(length(b)) para matriz $(n)x$(m)")
    end
    #Constrói matriz aumentada [A | b]
    aug = zeros(Float64, n, n + 1)
    aug[:, 1:n] = A
    aug[:, end] = b
    tol = 1e-12
    #Eliminação
    for k in 1:n
        #Pivotamento parcial: encontrar linha com maior |coef|
        max_row = k
        max_val = abs(aug[k, k])
        for i in (k+1):n
            if abs(aug[i, k]) > max_val
                max_val = abs(aug[i, k])
                max_row = i
            end
        end
        if max_val < tol
            return zeros(Float64, n)
        end
        #Troca linhas
        if max_row != k
            aug[k, :], aug[max_row, :] = aug[max_row, :], aug[k, :]
        end
        #Normaliza linha pivô
        piv = aug[k, k]
        aug[k, :] ./= piv
        #Elimina nas demais linhas
        for i in 1:n
            if i != k
                fator = aug[i, k]
                if abs(fator) > tol
                    aug[i, :] .-= fator .* aug[k, :]
                end
            end
        end
    end
    return aug[:, end]
end


#Representa um problema de programação linear
mutable struct LinearProgram
    n::Int              #Número de restrições
    m::Int              #Número de variáveis
    c::Vector{Float64}  #Vetor de custos (função objetivo)
    A::Matrix{Float64}  #Matriz de coeficientes das restrições
    b::Vector{Float64}  #Vetor de termos independentes
end

#Representa o resultado do método Simplex
mutable struct SimplexResult
    status::String                    #Status da solução
    x::Union{Vector{Float64}, Nothing}  #X ótimos
    z::Union{Float64, Nothing}         #Valor da função objetivo
    certificate::Union{Vector{Float64}, Nothing}  #Certificado
    iterations::Int                    #Número de iterações
end

#Lê o problema de programação linear
function ler_entrada(filename::String)
    lines = readlines(filename)
    
    #Primeira linha: n e m
    n, m = parse.(Int, split(lines[1]))
    
    #Segunda linha: vetor de custos
    c = parse.(Float64, split(lines[2]))
    
    #Verifica se o vetor de custos tem o tamanho correto
    if length(c) != m
        error("Vetor de custos deve ter $m elementos, mas tem $(length(c))")
    end
    
    #Matriz A e vetor b
    A = zeros(Float64, n, m)
    b = zeros(Float64, n)
    
    for i in 1:n
        line_data = parse.(Float64, split(lines[i + 2]))
        
        # Verifica se a linha tem o número correto de elementos (m + 1)
        if length(line_data) != m + 1
            error("Linha $(i+2) deve ter $(m+1) elementos, mas tem $(length(line_data))")
        end

        A[i, :] = line_data[1:m]
        b[i] = line_data[end]
    end
    
    return LinearProgram(n, m, c, A, b)
end

#Escreve o resultado no arquivo de saída
function escrever_saida(filename::String, result::SimplexResult)
    open(filename, "w") do file
        if result.status == "OPTIMAL"
            write(file, "otima\n")
            @printf(file, "%.3f\n", result.z)
        elseif result.status == "UNBOUNDED"
            write(file, "ilimitada\n")
        elseif result.status == "INFEASIBLE"
            write(file, "inviavel\n")
        else
            write(file, "erro\n")
        end
    end
end

#Exibe o problema lido (para debug)
function exibir_problema(lp::LinearProgram)
    println("Problema de Programação Linear (Forma Padrão):")
    println("Número de restrições: $(lp.n)")
    println("Número de variáveis: $(lp.m)")
    println()
    
    #Função objetivo
    print("Maximizar: ")
    for i in 1:lp.m
        if i == 1
            print("$(lp.c[i])x$i")
        else
            if lp.c[i] >= 0
                print(" + $(lp.c[i])x$i")
            else
                print(" - $(-lp.c[i])x$i")
            end
        end
    end
    println()
    println()
    
    #Restrições
    println("Sujeito a:")
    for i in 1:lp.n
        for j in 1:lp.m
            if j == 1
                print("$(lp.A[i,j])x$j")
            else
                if lp.A[i,j] >= 0
                    print(" + $(lp.A[i,j])x$j")
                else
                    print(" - $(-lp.A[i,j])x$j")
                end
            end
        end
        println(" = $(lp.b[i])")
    end
    
    #Não-negatividade
    print("x1")
    for i in 2:lp.m
        print(", x$i")
    end
    println(" ≥ 0")
    println()
end

#Verifica se a matriz A tem uma base identidade nas últimas n colunas
function tem_base_identidade_no_fim(A::Matrix{Float64}, n::Int, m::Int)
    if m < n
        return false
    end
    I = criar_matriz_identidade(n)
    sub = A[:, (m - n + 1):m]
    return isapprox(sub, I; atol=1e-10)
end

#Decide se o PL precisa de duas fases ou não.
function resolver_simplex(lp::LinearProgram)
    # Sempre que não houver identidade clara no fim, usamos Duas Fases
    if tem_base_identidade_no_fim(lp.A, lp.n, lp.m) && all(lp.b .>= 0)
        return simplex_padrao(lp)
    else
        return simplex_duas_fases(lp)
    end
end

#Implementa o Método das Duas Fases
function simplex_duas_fases(lp::LinearProgram)
    n, m = lp.n, lp.m
    
    #Para cada restrição com bi < 0, multiplicar por -1
    A_aux = copy(lp.A)
    b_aux = copy(lp.b)
    sinais = ones(Float64, n) #Rastreamento para recuperar certificado no original
    
    for i in 1:n
        if b_aux[i] < 0
            A_aux[i, :] .*= -1
            b_aux[i] *= -1
            sinais[i] = -1.0
        end
    end
    
    #Adiciona variáveis artificiais
    A_phase1 = [A_aux criar_matriz_identidade(n)]  #Adiciona identidade para variáveis artificiais
    c_phase1 = [zeros(Float64, m); -ones(Float64, n)] #Função objetivo da Fase 1
    
    #Constrói tableau para Fase 1
    tableau = zeros(Float64, n + 1, m + n + 1)
    tableau[1:n, 1:(m+n)] = A_phase1
    tableau[1:n, end] = b_aux
    tableau[end, 1:(m+n)] = -c_phase1
    
    #Base Fase 1
    basic_vars = collect((m + 1):(m + n))

    #Zera os coeficientes das variáveis artificiais na função objetivo.
    for i in 1:n
        art_col = m + i
        coef = tableau[end, art_col]
        if abs(coef) > 1e-12
            tableau[end, :] .-= coef .* tableau[i, :]
        end
    end
    
    #Resolve Fase 1
    iterations_phase1 = 0
    # Aumenta limite de iterações para evitar término prematuro em instâncias grandes
    max_iterations = 100000
    while iterations_phase1 < max_iterations
        iterations_phase1 += 1
        
        #Verifica otimalidade
        reduced_costs = tableau[end, 1:(m+n)]
        entering_col = argmin(reduced_costs)
        
        if reduced_costs[entering_col] >= -1e-10
            break
        end
        
        #Teste de ilimitação
        pivot_col = tableau[1:n, entering_col]
        if all(pivot_col .<= 1e-10)
            return SimplexResult("INFEASIBLE", nothing, nothing, nothing, iterations_phase1)
        end
        
        #Teste da razão
        ratios = Float64[]
        valid_rows = Int[]
        for i in 1:n
            if tableau[i, entering_col] > 1e-10
                ratio = tableau[i, end] / tableau[i, entering_col]
                push!(ratios, ratio)
                push!(valid_rows, i)
            end
        end
        
        if isempty(ratios)
            return SimplexResult("INFEASIBLE", nothing, nothing, nothing, iterations_phase1)
        end
        
        min_ratio_idx = argmin(ratios)
        leaving_row = valid_rows[min_ratio_idx]
        
        #Pivoteamento
        pivot_element = tableau[leaving_row, entering_col]
        tableau[leaving_row, :] ./= pivot_element
        for i in 1:(n + 1)
            if i != leaving_row && abs(tableau[i, entering_col]) > 1e-10
                multiplier = tableau[i, entering_col]
                tableau[i, :] .-= multiplier .* tableau[leaving_row, :]
            end
        end
        
        basic_vars[leaving_row] = entering_col
    end
    
    #Verifica se Fase 1 encontrou solução factível
    if abs(tableau[end, end]) > 1e-10
        #Certificado de inviabilidade a partir da base final da Fase 1
        B = zeros(Float64, n, n)
        cB = zeros(Float64, n)
        for j in 1:n
            bv = basic_vars[j]
            if bv <= m
                #Coluna básica oriunda de A_aux
                B[:, j] = A_aux[:, bv]
                cB[j] = 0.0
            else
                #Coluna básica é artificial: coluna da identidade e custo 1
                B[j, j] = 1.0
                cB[j] = 1.0
            end
        end
        Bt = transpor_matriz(B)
        y = resolver_sistema(Bt, cB)
        #Ajusta sinais para refletir eventuais multiplicações por -1 nas restrições originais
        y_original = y .* sinais
        return SimplexResult("INFEASIBLE", nothing, nothing, y_original, iterations_phase1)
    end
    
    #Remover variáveis artificiais e resolver problema original
    #Constrói novo tableau sem variáveis artificiais
    tableau_phase2 = zeros(Float64, n + 1, m + 1)
    tableau_phase2[1:n, 1:m] = tableau[1:n, 1:m]
    tableau_phase2[1:n, end] = tableau[1:n, end]
    tableau_phase2[end, 1:m] = -lp.c  #Função objetivo original
    
    #Remover variáveis artificiais da base
    #Identificar qual variável (entre as m originais) é básica naquela linha
    basic_vars_phase2 = zeros(Int, n)
    for i in 1:n
        if basic_vars[i] <= m
            #A variável básica da Fase 1 ainda é válida
            basic_vars_phase2[i] = basic_vars[i]
        else
            #Procura coluna j (entre 1..m) onde linha i tem valor ~1 e outras linhas ~0
            found = false
            for j in 1:m
                if abs(tableau_phase2[i, j] - 1.0) < 1e-10
                    #Verifica se é a única linha com coef não-zero nessa coluna
                    is_basic = true
                    for k in 1:n
                        if k != i && abs(tableau_phase2[k, j]) > 1e-10
                            is_basic = false
                            break
                        end
                    end
                    if is_basic && !(j in basic_vars_phase2[1:i-1])
                        basic_vars_phase2[i] = j
                        found = true
                        break
                    end
                end
            end
            #Se não encontrou coluna básica óbvia, escolhe primeira disponível com coef não-zero
            if !found
                for j in 1:m
                    if abs(tableau_phase2[i, j]) > 1e-10 && !(j in basic_vars_phase2[1:i-1])
                        basic_vars_phase2[i] = j
                        found = true
                        break
                    end
                end
            end
            if !found
                basic_vars_phase2[i] = i  # fallback
            end
        end
    end
    
    #Zera as colunas das variáveis básicas na linha da função objetivo
    for i in 1:n
        col = basic_vars_phase2[i]
        if col > 0 && col <= m
            coef = tableau_phase2[end, col]
            if abs(coef) > 1e-10
                tableau_phase2[end, :] .-= coef .* tableau_phase2[i, :]
            end
        end
    end
    
    #Fase 2
    result = simplex_com_tableau(tableau_phase2, basic_vars_phase2, m, n, iterations_phase1, lp.A, lp.c)
    
    return result
end

#Implementa o Método Simplex na forma padrão
function simplex_padrao(lp::LinearProgram)
    #Constrói tableau inicial
    tableau = zeros(Float64, lp.n + 1, lp.m + 1)
    tableau[1:lp.n, 1:lp.m] = lp.A
    tableau[1:lp.n, end] = lp.b
    tableau[end, 1:lp.m] = -lp.c  # Negativo para maximização
    
    #Base inicial: assume que as últimas n variáveis são básicas
    basic_vars = collect((lp.m - lp.n + 1):lp.m)
    
    return simplex_com_tableau(tableau, basic_vars, lp.m, lp.n, 0, lp.A, lp.c)
end

#Implementa o Método Simplex dado um tableau inicial e variáveis básicas
function simplex_com_tableau(tableau::Matrix{Float64}, basic_vars::Vector{Int}, m::Int, n::Int, initial_iterations::Int, A::Matrix{Float64}, c::Vector{Float64})
    #Garante que não vai haver loop infinito
    iterations = initial_iterations
    # Aumenta limite de iterações para instâncias grandes; evita marcar como erro indevidamente
    max_iterations = 100000
    
    while iterations < max_iterations
        iterations += 1
        
        #Verifica otimalidade
        reduced_costs = tableau[end, 1:m]
        entering_col = argmin(reduced_costs)
        
        if reduced_costs[entering_col] >= -1e-10
            #Constrói solução ótima (não necessário para o TP, mas sim para aprendizado)
            x = zeros(Float64, m)
            for i in 1:n
                if basic_vars[i] <= m
                    x[basic_vars[i]] = tableau[i, end]
                end
            end
            
            z = tableau[end, end]
            
            #Calcular multiplicadores duais resolvendo B'^y = c_B sem LinearAlgebra
            bas_cols = [basic_vars[i] for i in 1:n if basic_vars[i] <= m]
            if length(bas_cols) == n
                B = A[:, bas_cols]
                cB = c[bas_cols]
                Bt = transpor_matriz(B)
                y = resolver_sistema(Bt, cB)
            else
                y = zeros(Float64, n)
            end
            
            return SimplexResult("OPTIMAL", x, z, y, iterations)
        end
        
        #Teste de ilimitação
        pivot_col = tableau[1:n, entering_col]
        if all(pivot_col .<= 1e-10)
            #Constrói direção de ilimitação (não necessário para o TP, mas sim para aprendizado)
            d = zeros(Float64, m)
            d[entering_col] = 1.0
            for i in 1:n
                if basic_vars[i] <= m
                    d[basic_vars[i]] = -tableau[i, entering_col]
                end
            end
            
            return SimplexResult("UNBOUNDED", nothing, nothing, d, iterations)
        end
        
        #Teste da razão
        ratios = Float64[]
        valid_rows = Int[]
        for i in 1:n
            if tableau[i, entering_col] > 1e-10
                ratio = tableau[i, end] / tableau[i, entering_col]
                push!(ratios, ratio)
                push!(valid_rows, i)
            end
        end
        
        if isempty(ratios)
            return SimplexResult("UNBOUNDED", nothing, nothing, nothing, iterations)
        end
        
        min_ratio_idx = argmin(ratios)
        leaving_row = valid_rows[min_ratio_idx]
        
        #Pivoteamento
        pivot_element = tableau[leaving_row, entering_col]
        tableau[leaving_row, :] ./= pivot_element
        
        for i in 1:(n + 1)
            if i != leaving_row && abs(tableau[i, entering_col]) > 1e-10
                multiplier = tableau[i, entering_col]
                tableau[i, :] .-= multiplier .* tableau[leaving_row, :]
            end
        end
        
        basic_vars[leaving_row] = entering_col
    end
    
    return SimplexResult("ERROR", nothing, nothing, nothing, iterations)
end

#Main
function main()
    #Verifica argumentos da linha de comando
    if length(ARGS) != 2
        println("Uso: julia Simplex.jl ENTRADA.txt SAIDA.txt")
        return
    end
    
    input_file = ARGS[1]
    output_file = ARGS[2]
    
    try
        #Lê entrada
        println("Lendo arquivo de entrada: $input_file")
        lp = ler_entrada(input_file)
        
        #exibir_problema(lp)
        
        #Resolve usando Simplex
        result = resolver_simplex(lp)
        
        #Escreve a saída
        escrever_saida(output_file, result)
        
    catch e
        println("Erro: $e")
        return
    end
end

#Executa função principal se o script for executado diretamente
if abspath(PROGRAM_FILE) == @__FILE__
    main()
end

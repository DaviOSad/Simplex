#Verificador de Certificados do Simplex
#Pesquisa Operacional - 2025.2
#Autor: Davi Oliveira Sad

using Printf

include("Simplex.jl")

#Atalhos para utilitários de álgebra linear definidos no solver
const transp = transpor_matriz
const matvec = multiplicar_matriz_vetor
const matmat = multiplicar_matriz_matriz


#Verifica e imprime a prova para solução ótima.
#Condições verificadas (com tolerância):
#- Primal: A*x = b (||A*x - b||_inf pequeno) e x >= 0
#- Dual: A'*y >= c (mínimo slack >= -tol)
#- Gap: |c·x - b·y| pequeno (forte dualidade)

function provar_otimo(lp::LinearProgram, result::SimplexResult; tol=1e-6)
    x = result.x
    y = result.certificate
    A, b, c = lp.A, lp.b, lp.c

    #Primal
    Ax = matvec(A, x)
    r_primal = maximum(abs.(Ax .- b))
    min_x = minimum(x)

    #Dual (usa A' y - c)
    At = transp(A)
    Aty = matvec(At, y)
    slack = Aty .- c
    min_slack = minimum(slack)

    #Dualidade forte
    z_primal = sum(c .* x)
    z_dual = sum(b .* y)
    gap = abs(z_primal - z_dual)

    certificado_ok = (r_primal <= tol) && (min_x >= -tol) && (min_slack >= -tol) && (gap <= 1e-4)

    println("=== Prova de Otimalidade ===")
    @printf("||A*x - b||_inf = %.3e\n", r_primal)
    @printf("min(x) = %.3e\n", min_x)
    @printf("min(A'*y - c) = %.3e\n", min_slack)
    @printf("c·x = %.10f\n", z_primal)
    @printf("b·y = %.10f\n", z_dual)
    @printf("|c·x - b·y| = %.3e\n", gap)
    println("Certificado valida a otimalidade? ", certificado_ok ? "SIM" : "NAO")
end


#Verifica e imprime a prova de inviabilidade
#Condições (uma versão prática):
#- A'*y >= 0 (mínimo >= -tol)
#- b·y < 0 (com margem > tol)
function provar_inviavel(lp::LinearProgram, result::SimplexResult; tol=1e-6)
    y = result.certificate
    A, b = lp.A, lp.b

    At = transp(A)
    Aty = matvec(At, y)
    min_Aty = minimum(Aty)
    max_Aty = maximum(Aty)
    bTy = sum(b .* y)

    #Aceita as duas formas equivalentes do certificado de Farkas:
    #(i) A'*y >= 0 e b·y < 0  OU  (ii) A'*y <= 0 e b·y > 0
    ok_ge = (min_Aty >= -tol) && (bTy < -1e-5)
    ok_le = (max_Aty <=  tol) && (bTy >  1e-5)
    certificado_ok = ok_ge || ok_le

    println("=== Prova de Inviabilidade (Farkas) ===")
    @printf("min(A'*y) = %.3e\n", min_Aty)
    @printf("max(A'*y) = %.3e\n", max_Aty)
    @printf("b·y = %.10f\n", bTy)
    println("Satisfaz forma A'*y >= 0, b·y < 0? ", ok_ge ? "SIM" : "NAO")
    println("Satisfaz forma A'*y <= 0, b·y > 0? ", ok_le ? "SIM" : "NAO")
    println("Certificado valida a inviabilidade? ", certificado_ok ? "SIM" : "NAO")
end

#Prova de ilimitabilidade via raio factível:
function provar_ilimitado(lp::LinearProgram, result::SimplexResult; tol=1e-6)
    d = result.certificate
    A, c = lp.A, lp.c

    Ad = matvec(A, d)
    r_ray = maximum(abs.(Ad))
    min_d = minimum(d)
    cTd = sum(c .* d)

    certificado_ok = (r_ray <= 1e-6) && (min_d >= -tol) && (cTd > 1e-6)

    println("=== Prova de Ilimitabilidade ===")
    @printf("||A*d||_inf = %.3e\n", r_ray)
    @printf("min(d) = %.3e\n", min_d)
    @printf("c·d = %.10f\n", cTd)
    println("Certificado valida a ilimitabilidade? ", certificado_ok ? "SIM" : "NAO")
end

function main()
    if length(ARGS) != 1
        println("Uso: julia Certificador.jl ENTRADA.txt")
        return
    end

    input_file = ARGS[1]
    println("Verificando: $input_file")

    lp = ler_entrada(input_file)
    result = resolver_simplex(lp)

    println("Status encontrado: ", result.status)
    if result.status == "OPTIMAL"
        @printf("z* = %.10f\n", result.z)
        provar_otimo(lp, result)
    elseif result.status == "INFEASIBLE"
        provar_inviavel(lp, result)
    elseif result.status == "UNBOUNDED"
        provar_ilimitado(lp, result)
    else
        println("Não foi possível certificar: status = ", result.status)
    end
end

if abspath(PROGRAM_FILE) == @__FILE__
    main()
end

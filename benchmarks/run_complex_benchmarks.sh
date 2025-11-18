#!/bin/bash

# Script para executar benchmarks complexos de computação científica
# Inclui HPL, FFT e Monte Carlo

echo "=========================================="
echo "    BENCHMARKS COMPLEXOS - CLUSTER OPEN MPI"
echo "=========================================="
echo ""

# Criar diretório de resultados se não existir
mkdir -p /opt/openmpi/results

# Compilar programas
echo "Compilando benchmarks complexos..."
cd /opt/openmpi/benchmarks

# Compilar HPL
echo "Compilando HPL (High Performance Linpack)..."
mpicc -O3 -o hpl_benchmark hpl_benchmark.c -lm

# Compilar FFT
echo "Compilando FFT (Fast Fourier Transform)..."
mpicc -O3 -o fft_benchmark fft_benchmark.c -lm

# Compilar Monte Carlo
echo "Compilando Monte Carlo..."
mpicc -O3 -o monte_carlo_pi monte_carlo_pi.c -lm

echo "Compilação concluída!"
echo ""

# Função para executar benchmark HPL
run_hpl() {
    echo "=== EXECUTANDO HPL (High Performance Linpack) ==="
    echo "Testando decomposição LU distribuída..."
    echo "Data/Hora: $(date)"
    echo ""
    
    # Executar HPL com diferentes tamanhos de matriz
    for size in 500 1000 1500; do
        echo "Testando matriz ${size}x${size}..."
        mpirun -np 5 --hostfile /opt/openmpi/mpi_hosts ./hpl_benchmark $size > /opt/openmpi/results/hpl_${size}_$(date +%Y%m%d_%H%M%S).txt 2>&1
        echo "Resultado salvo em: /opt/openmpi/results/"
    done
    
    echo "HPL concluído!"
    echo ""
}

# Função para executar benchmark FFT
run_fft() {
    echo "=== EXECUTANDO FFT (Fast Fourier Transform) ==="
    echo "Testando processamento de sinais..."
    echo "Data/Hora: $(date)"
    echo ""
    
    # Executar FFT com diferentes tamanhos de sinal
    for size in 16384 32768 65536; do
        echo "Testando sinal de ${size} pontos..."
        mpirun -np 5 --hostfile /opt/openmpi/mpi_hosts ./fft_benchmark $size > /opt/openmpi/results/fft_${size}_$(date +%Y%m%d_%H%M%S).txt 2>&1
        echo "Resultado salvo em: /opt/openmpi/results/"
    done
    
    echo "FFT concluído!"
    echo ""
}

# Função para executar benchmark Monte Carlo
run_monte_carlo() {
    echo "=== EXECUTANDO MONTE CARLO - CÁLCULO DE π ==="
    echo "Testando simulação estocástica..."
    echo "Data/Hora: $(date)"
    echo ""
    
    # Executar Monte Carlo com diferentes números de iterações
    for iterations in 1000000 10000000 50000000; do
        echo "Testando com ${iterations} iterações..."
        mpirun -np 5 --hostfile /opt/openmpi/mpi_hosts ./monte_carlo_pi $iterations > /opt/openmpi/results/monte_carlo_${iterations}_$(date +%Y%m%d_%H%M%S).txt 2>&1
        echo "Resultado salvo em: /opt/openmpi/results/"
    done
    
    echo "Monte Carlo concluído!"
    echo ""
}

# Função para gerar relatório comparativo
generate_complex_report() {
    echo "=== GERANDO RELATÓRIO COMPARATIVO ==="
    
    # Encontrar arquivos de resultado mais recentes
    HPL_FILES=$(ls -t /opt/openmpi/results/hpl_*.txt 2>/dev/null | head -3)
    FFT_FILES=$(ls -t /opt/openmpi/results/fft_*.txt 2>/dev/null | head -3)
    MONTE_CARLO_FILES=$(ls -t /opt/openmpi/results/monte_carlo_*.txt 2>/dev/null | head -3)
    
    if [ -z "$HPL_FILES" ] && [ -z "$FFT_FILES" ] && [ -z "$MONTE_CARLO_FILES" ]; then
        echo "Erro: Nenhum arquivo de resultado encontrado!"
        return 1
    fi
    
    # Gerar relatório comparativo
    cat > /opt/openmpi/results/complex_benchmark_report_$(date +%Y%m%d_%H%M%S).txt << EOF
=== RELATÓRIO COMPARATIVO - BENCHMARKS COMPLEXOS ===
Data/Hora: $(date)
Sistema: Ubuntu 22.04 LTS
Cluster: 1 Master + 4 Slaves

=== CONFIGURAÇÃO DO CLUSTER ===
- Master: 1 CPU core, 4GB RAM
- Slaves: 0.5 CPU cores cada, 2GB RAM cada
- Total: 3 CPU cores, 12GB RAM

=== RESULTADOS HPL (High Performance Linpack) ===
$(for file in $HPL_FILES; do echo "Arquivo: $file"; cat "$file"; echo ""; done)

=== RESULTADOS FFT (Fast Fourier Transform) ===
$(for file in $FFT_FILES; do echo "Arquivo: $file"; cat "$file"; echo ""; done)

=== RESULTADOS MONTE CARLO ===
$(for file in $MONTE_CARLO_FILES; do echo "Arquivo: $file"; cat "$file"; echo ""; done)

=== ANÁLISE COMPARATIVA ===
- HPL: Testa performance de álgebra linear distribuída
- FFT: Testa processamento de sinais em tempo real
- Monte Carlo: Testa simulação estocástica paralela

=== CONCLUSÕES ===
Este relatório demonstra a capacidade do cluster de executar
aplicações complexas de computação científica:

1. HPL: Performance em operações de álgebra linear
2. FFT: Eficiência em processamento de sinais
3. Monte Carlo: Precisão em simulações estocásticas

Os resultados mostram a versatilidade do cluster Open MPI
para diferentes tipos de aplicações científicas.

EOF
    
    echo "Relatório comparativo gerado!"
    echo "Localização: /opt/openmpi/results/"
}

# Menu principal
case "$1" in
    "hpl")
        run_hpl
        ;;
    "fft")
        run_fft
        ;;
    "monte_carlo")
        run_monte_carlo
        ;;
    "all")
        run_hpl
        run_fft
        run_monte_carlo
        generate_complex_report
        ;;
    "report")
        generate_complex_report
        ;;
    *)
        echo "Uso: $0 {hpl|fft|monte_carlo|all|report}"
        echo ""
        echo "Opções:"
        echo "  hpl         - Executa apenas benchmark HPL"
        echo "  fft         - Executa apenas benchmark FFT"
        echo "  monte_carlo - Executa apenas benchmark Monte Carlo"
        echo "  all         - Executa todos os benchmarks e gera relatório"
        echo "  report      - Gera relatório comparativo dos resultados"
        echo ""
        echo "Exemplo: $0 all"
        ;;
esac

echo "Script de benchmarks complexos finalizado!"

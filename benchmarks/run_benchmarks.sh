#!/bin/bash

# Script para executar benchmarks no cluster Open MPI
# Compara performance standalone vs distribuída

echo "=== SCRIPT DE BENCHMARK - CLUSTER OPEN MPI ==="
echo "Iniciando testes de performance..."
echo ""

# Criar diretório de resultados se não existir
mkdir -p /opt/openmpi/results

# Compilar programas
echo "Compilando programas de benchmark..."
cd /opt/openmpi/benchmarks

# Compilar versão standalone
echo "Compilando benchmark standalone..."
gcc -fopenmp -O3 -o benchmark_standalone benchmark_standalone.c -lm

# Compilar versão MPI
echo "Compilando benchmark MPI..."
mpicc -O3 -o benchmark_mpi benchmark_mpi.c -lm

echo "Compilação concluída!"
echo ""

# Função para executar benchmark standalone
run_standalone() {
    echo "=== EXECUTANDO BENCHMARK STANDALONE ==="
    echo "Testando performance em container único..."
    echo "Data/Hora: $(date)"
    echo ""
    
    # Executar benchmark standalone
    ./benchmark_standalone > /opt/openmpi/results/standalone_$(date +%Y%m%d_%H%M%S).txt 2>&1
    
    echo "Benchmark standalone concluído!"
    echo "Resultados salvos em: /opt/openmpi/results/"
    echo ""
}

# Função para executar benchmark MPI
run_mpi() {
    echo "=== EXECUTANDO BENCHMARK MPI (CLUSTER) ==="
    echo "Testando performance distribuída em 5 nós..."
    echo "Data/Hora: $(date)"
    echo ""
    
    # Verificar se todos os nós estão acessíveis
    echo "Verificando conectividade dos nós..."
    for i in {1..4}; do
        if ping -c 1 "slave$i" > /dev/null 2>&1; then
            echo "✓ slave$i: OK"
        else
            echo "✗ slave$i: FALHA"
        fi
    done
    echo ""
    
    # Executar benchmark MPI
    echo "Executando benchmark MPI..."
    mpirun -np 5 --hostfile /opt/openmpi/mpi_hosts ./benchmark_mpi > /opt/openmpi/results/mpi_$(date +%Y%m%d_%H%M%S).txt 2>&1
    
    echo "Benchmark MPI concluído!"
    echo "Resultados salvos em: /opt/openmpi/results/"
    echo ""
}

# Função para gerar relatório comparativo
generate_report() {
    echo "=== GERANDO RELATÓRIO COMPARATIVO ==="
    
    # Encontrar arquivos de resultado mais recentes
    STANDALONE_FILE=$(ls -t /opt/openmpi/results/standalone_*.txt 2>/dev/null | head -1)
    MPI_FILE=$(ls -t /opt/openmpi/results/mpi_*.txt 2>/dev/null | head -1)
    
    if [ -z "$STANDALONE_FILE" ] || [ -z "$MPI_FILE" ]; then
        echo "Erro: Arquivos de resultado não encontrados!"
        return 1
    fi
    
    echo "Arquivo standalone: $STANDALONE_FILE"
    echo "Arquivo MPI: $MPI_FILE"
    echo ""
    
    # Gerar relatório comparativo
    cat > /opt/openmpi/results/comparative_report_$(date +%Y%m%d_%H%M%S).txt << EOF
=== RELATÓRIO COMPARATIVO - CLUSTER OPEN MPI ===
Data/Hora: $(date)
Sistema: Ubuntu 22.04 LTS
Cluster: 1 Master + 4 Slaves

=== CONFIGURAÇÃO DO CLUSTER ===
- Master: 1 CPU core, 4GB RAM
- Slaves: 0.5 CPU cores cada, 2GB RAM cada
- Total: 3 CPU cores, 12GB RAM

=== RESULTADOS STANDALONE ===
$(cat "$STANDALONE_FILE")

=== RESULTADOS MPI (CLUSTER) ===
$(cat "$MPI_FILE")

=== ANÁLISE COMPARATIVA ===
- Performance Standalone: Container único com recursos completos
- Performance Cluster: 5 containers com recursos limitados
- Escalabilidade: Comparação entre execução sequencial vs paralela
- Eficiência: Utilização de recursos vs throughput

=== CONCLUSÕES ===
Este relatório demonstra a diferença de performance entre:
1. Execução standalone em container único
2. Execução distribuída em cluster Open MPI

Os resultados mostram a eficácia da paralelização e 
a capacidade do cluster de processar tarefas computacionais
intensivas de forma distribuída.

EOF
    
    echo "Relatório comparativo gerado!"
    echo "Localização: /opt/openmpi/results/"
}

# Menu principal
case "$1" in
    "standalone")
        run_standalone
        ;;
    "mpi")
        run_mpi
        ;;
    "both")
        run_standalone
        run_mpi
        generate_report
        ;;
    "report")
        generate_report
        ;;
    *)
        echo "Uso: $0 {standalone|mpi|both|report}"
        echo ""
        echo "Opções:"
        echo "  standalone - Executa apenas benchmark standalone"
        echo "  mpi        - Executa apenas benchmark MPI (cluster)"
        echo "  both       - Executa ambos os benchmarks e gera relatório"
        echo "  report     - Gera relatório comparativo dos resultados"
        echo ""
        echo "Exemplo: $0 both"
        ;;
esac

echo "Script de benchmark finalizado!"

#!/bin/bash

# Script de configuração e teste do cluster Open MPI
# Configura o ambiente Docker e testa a conectividade

echo "=== CONFIGURAÇÃO DO CLUSTER OPEN MPI ==="
echo "Iniciando setup do cluster Docker..."
echo ""

# Verificar se Docker está instalado
if ! command -v docker &> /dev/null; then
    echo "Docker não encontrado. Instalando..."
    sudo apt update
    sudo apt install -y docker.io docker-compose
    sudo systemctl start docker
    sudo systemctl enable docker
    sudo usermod -aG docker $USER
    echo "Docker instalado! Reinicie o terminal e execute novamente."
    exit 1
fi

# Verificar se docker-compose está disponível
if ! command -v /usr/local/bin/docker-compose &> /dev/null; then
    echo "Docker Compose não encontrado. Instalando..."
    sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    sudo chmod +x /usr/local/bin/docker-compose
fi

echo "Docker e Docker Compose encontrados!"
echo ""

# Parar containers existentes se houver
echo "Parando containers existentes..."
/usr/local/bin/docker-compose down 2>/dev/null || true

# Construir e iniciar o cluster
echo "Construindo imagens Docker..."
/usr/local/bin/docker-compose build

echo "Iniciando cluster Open MPI..."
/usr/local/bin/docker-compose up -d

# Aguardar containers iniciarem
echo "Aguardando containers iniciarem..."
sleep 30

# Verificar status dos containers
echo ""
echo "=== STATUS DOS CONTAINERS ==="
/usr/local/bin/docker-compose ps

# Testar conectividade
echo ""
echo "=== TESTE DE CONECTIVIDADE ==="

# Função para testar conectividade
test_connectivity() {
    local container_name=$1
    local target=$2
    
    echo -n "Testando $container_name -> $target: "
    if docker exec $container_name ping -c 1 $target > /dev/null 2>&1; then
        echo "✓ OK"
    else
        echo "✗ FALHA"
    fi
}

# Testar conectividade do master para slaves
test_connectivity "openmpi-master" "slave1"
test_connectivity "openmpi-master" "slave2"
test_connectivity "openmpi-master" "slave3"
test_connectivity "openmpi-master" "slave4"

# Testar conectividade dos slaves para master
test_connectivity "openmpi-slave1" "master"
test_connectivity "openmpi-slave2" "master"
test_connectivity "openmpi-slave3" "master"
test_connectivity "openmpi-slave4" "master"

# Testar SSH
echo ""
echo "=== TESTE DE SSH ==="

test_ssh() {
    local container_name=$1
    local target=$2
    
    echo -n "Testando SSH $container_name -> $target: "
    if docker exec $container_name ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no $target "echo 'SSH OK'" > /dev/null 2>&1; then
        echo "✓ OK"
    else
        echo "✗ FALHA"
    fi
}

test_ssh "openmpi-master" "slave1"
test_ssh "openmpi-master" "slave2"
test_ssh "openmpi-master" "slave3"
test_ssh "openmpi-master" "slave4"

# Verificar recursos dos containers
echo ""
echo "=== RECURSOS DOS CONTAINERS ==="
docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}"

# Testar MPI
echo ""
echo "=== TESTE DE MPI ==="
echo "Testando MPI no cluster..."

# Criar um programa de teste MPI simples
cat > /tmp/mpi_test.c << 'EOF'
#include <mpi.h>
#include <stdio.h>

int main(int argc, char *argv[]) {
    int rank, size;
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    
    printf("Processo %d de %d executando no nó\n", rank, size);
    
    MPI_Finalize();
    return 0;
}
EOF

# Compilar e executar teste MPI
docker exec openmpi-master bash -c "
    cd /opt/openmpi/benchmarks
    echo '#include <mpi.h>
#include <stdio.h>

int main(int argc, char *argv[]) {
    int rank, size;
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    
    printf(\"Processo %d de %d executando no nó\n\", rank, size);
    
    MPI_Finalize();
    return 0;
}' > mpi_test.c
    mpicc -o mpi_test mpi_test.c
    echo 'Executando teste MPI...'
    mpirun -np 5 --hostfile /opt/openmpi/mpi_hosts ./mpi_test
"

echo ""
echo "=== CONFIGURAÇÃO CONCLUÍDA ==="
echo "Cluster Open MPI configurado com sucesso!"
echo ""
echo "Comandos úteis:"
echo "  /usr/local/bin/docker-compose ps          - Ver status dos containers"
echo "  /usr/local/bin/docker-compose logs        - Ver logs dos containers"
echo "  /usr/local/bin/docker-compose down        - Parar o cluster"
echo "  docker exec -it openmpi-master bash - Entrar no master"
echo ""
echo "Para executar benchmarks:"
echo "  docker exec openmpi-master /opt/openmpi/benchmarks/run_benchmarks.sh both"
echo ""
echo "Cluster pronto para uso!"

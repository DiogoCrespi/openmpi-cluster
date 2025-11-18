#!/bin/bash

# Script de demonstração do Cluster Beowulf
# Mostra o funcionamento completo do cluster

echo "=========================================="
echo "    DEMONSTRAÇÃO - CLUSTER BEOWULF"
echo "=========================================="
echo ""

# Verificar status dos containers
echo "1. STATUS DOS CONTAINERS:"
echo "------------------------"
sudo docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
echo ""

# Verificar recursos
echo "2. USO DE RECURSOS:"
echo "------------------"
sudo docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}"
echo ""

# Testar conectividade SSH
echo "3. TESTE DE CONECTIVIDADE SSH:"
echo "------------------------------"
echo "Testando SSH do master para slaves..."
for i in {1..4}; do
    echo -n "Master -> Slave$i: "
    if sudo docker exec -u beowulf beowulf-master ssh -o ConnectTimeout=3 -o StrictHostKeyChecking=no slave$i "echo 'OK'" > /dev/null 2>&1; then
        echo "✓ Conectado"
    else
        echo "✗ Falha"
    fi
done
echo ""

# Testar MPI
echo "4. TESTE DE MPI:"
echo "----------------"
echo "Executando comando MPI em 5 nós..."
sudo docker exec -u beowulf beowulf-master mpirun -np 5 --hostfile /opt/beowulf/mpi_hosts hostname
echo ""

# Executar benchmark rápido
echo "5. BENCHMARK RÁPIDO:"
echo "-------------------"
echo "Executando benchmark de multiplicação de matrizes..."

# Benchmark standalone
echo "Benchmark Standalone (1 processo):"
sudo docker exec -u beowulf beowulf-master bash -c "cd /opt/beowulf/benchmarks && timeout 30s ./benchmark_standalone | grep 'MFLOPS' | head -1"

# Benchmark MPI
echo "Benchmark MPI (5 processos):"
sudo docker exec -u beowulf beowulf-master bash -c "cd /opt/beowulf/benchmarks && timeout 30s mpirun -np 5 --hostfile /opt/beowulf/mpi_hosts ./benchmark_mpi | grep 'MFLOPS' | head -1"
echo ""

# Informações do sistema
echo "6. INFORMAÇÕES DO SISTEMA:"
echo "-------------------------"
echo "Host: $(hostname)"
echo "CPU: $(lscpu | grep 'Model name' | cut -d: -f2 | xargs)"
echo "RAM: $(free -h | grep 'Mem:' | awk '{print $2}')"
echo "Docker: $(docker --version)"
echo ""

# Comandos úteis
echo "7. COMANDOS ÚTEIS:"
echo "------------------"
echo "Ver logs: sudo docker logs beowulf-master"
echo "Entrar no master: sudo docker exec -it beowulf-master bash"
echo "Parar cluster: sudo /usr/local/bin/docker-compose down"
echo "Reiniciar cluster: sudo /usr/local/bin/docker-compose up -d"
echo ""

echo "=========================================="
echo "    CLUSTER BEOWULF FUNCIONANDO!"
echo "=========================================="

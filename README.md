# Cluster Open MPI com Docker

Este projeto implementa um cluster Open MPI usando Docker, com 1 nó master e 4 nós slaves, configurado para executar benchmarks de computação científica e demonstrar a escalabilidade de processamento paralelo.

## Arquitetura do Cluster

### Especificações do Sistema Host
- **CPU**: Intel i5-7200U (2 núcleos, 4 threads)
- **RAM**: 31 GB
- **Sistema**: Ubuntu 22.04 LTS
- **Docker**: Versão mais recente

### Configuração dos Containers

| Container | Função | CPU | RAM | IP |
|-----------|--------|-----|-----|-----|
| openmpi-master | Master | 1.0 core | 4 GB | 172.20.0.10 |
| openmpi-slave1 | Slave 1 | 0.5 cores | 2 GB | 172.20.0.11 |
| openmpi-slave2 | Slave 2 | 0.5 cores | 2 GB | 172.20.0.12 |
| openmpi-slave3 | Slave 3 | 0.5 cores | 2 GB | 172.20.0.13 |
| openmpi-slave4 | Slave 4 | 0.5 cores | 2 GB | 172.20.0.14 |

**Total**: 3 CPU cores, 12 GB RAM (75% dos recursos do sistema)

## Estrutura do Projeto

```
GRID/
├── Dockerfile                 # Imagem base do cluster
├── docker-compose.yml         # Orquestração dos containers
├── entrypoint.sh             # Script de inicialização
├── setup_cluster.sh          # Script de configuração
├── relatorio.md              # Relatório de especificações
├── README.md                 # Este arquivo
├── benchmarks/               # Programas de benchmark
│   ├── benchmark_standalone.c # Benchmark para container único
│   ├── benchmark_mpi.c       # Benchmark distribuído (MPI)
│   └── run_benchmarks.sh     # Script de execução
└── results/                  # Resultados dos benchmarks
```

## Instalação e Configuração

### Pré-requisitos
- Docker e Docker Compose instalados
- Pelo menos 4 GB de RAM livre
- 2+ CPU cores disponíveis

### Configuração Automática
```bash
# Executar script de configuração
./setup_cluster.sh
```

### Configuração Manual
```bash
# Construir e iniciar o cluster
docker-compose build
docker-compose up -d

# Aguardar containers iniciarem
sleep 30

# Verificar status
docker-compose ps
```

## Uso do Cluster

### Comandos Básicos
```bash
# Ver status dos containers
docker-compose ps

# Ver logs
docker-compose logs

# Parar o cluster
docker-compose down

# Entrar no master
docker exec -it openmpi-master bash
```

### Execução de Benchmarks

#### Benchmark Standalone
```bash
# Executar apenas benchmark standalone
docker exec openmpi-master /opt/openmpi/benchmarks/run_benchmarks.sh standalone
```

#### Benchmark MPI (Cluster)
```bash
# Executar apenas benchmark MPI
docker exec openmpi-master /opt/openmpi/benchmarks/run_benchmarks.sh mpi
```

#### Ambos os Benchmarks
```bash
# Executar ambos e gerar relatório comparativo
docker exec openmpi-master /opt/openmpi/benchmarks/run_benchmarks.sh both
```

## Testes do Cluster

### Testes de Conectividade Básica

#### Teste de Ping entre Todos os Nós
```bash
# Testar conectividade do master para todos os slaves
docker exec openmpi-master ping -c 3 slave1
docker exec openmpi-master ping -c 3 slave2
docker exec openmpi-master ping -c 3 slave3
docker exec openmpi-master ping -c 3 slave4

# Testar conectividade reversa (slaves para master)
docker exec openmpi-slave1 ping -c 3 master
docker exec openmpi-slave2 ping -c 3 master
docker exec openmpi-slave3 ping -c 3 master
docker exec openmpi-slave4 ping -c 3 master

# Testar conectividade entre slaves
docker exec openmpi-slave1 ping -c 3 slave2
docker exec openmpi-slave1 ping -c 3 slave3
docker exec openmpi-slave1 ping -c 3 slave4
```

#### Teste de Resolução de Nomes
```bash
# Verificar se todos os nós resolvem corretamente
docker exec openmpi-master nslookup slave1
docker exec openmpi-master nslookup slave2
docker exec openmpi-master nslookup slave3
docker exec openmpi-master nslookup slave4

# Verificar IPs atribuídos
docker exec openmpi-master hostname -I
docker exec openmpi-slave1 hostname -I
docker exec openmpi-slave2 hostname -I
docker exec openmpi-slave3 hostname -I
docker exec openmpi-slave4 hostname -I
```

#### Teste de Latência de Rede
```bash
# Medir latência média entre nós
docker exec openmpi-master ping -c 10 slave1 | grep "avg"
docker exec openmpi-master ping -c 10 slave4 | grep "avg"

# Teste de throughput de rede (se netcat estiver disponível)
docker exec openmpi-master bash -c "time dd if=/dev/zero bs=1M count=100 | nc slave1 9999" &
docker exec openmpi-slave1 nc -l 9999 > /dev/null
```

### Testes de SSH

#### Teste de Autenticação SSH
```bash
# Testar SSH do master para todos os slaves
docker exec openmpi-master ssh -o ConnectTimeout=5 slave1 "echo 'SSH OK - Slave1'"
docker exec openmpi-master ssh -o ConnectTimeout=5 slave2 "echo 'SSH OK - Slave2'"
docker exec openmpi-master ssh -o ConnectTimeout=5 slave3 "echo 'SSH OK - Slave3'"
docker exec openmpi-master ssh -o ConnectTimeout=5 slave4 "echo 'SSH OK - Slave4'"

# Testar SSH reverso (slaves para master)
docker exec openmpi-slave1 ssh -o ConnectTimeout=5 master "echo 'SSH OK - Master'"
docker exec openmpi-slave2 ssh -o ConnectTimeout=5 master "echo 'SSH OK - Master'"
```

#### Teste de Execução Remota via SSH
```bash
# Executar comandos remotos
docker exec openmpi-master ssh slave1 "hostname && uptime"
docker exec openmpi-master ssh slave2 "free -h"
docker exec openmpi-master ssh slave3 "df -h"
docker exec openmpi-master ssh slave4 "cat /proc/cpuinfo | grep processor | wc -l"
```

### Testes de MPI

#### Teste Básico de MPI
```bash
# Verificar instalação do MPI
docker exec openmpi-master mpirun --version
docker exec openmpi-master which mpicc
docker exec openmpi-master which mpirun

# Teste simples: executar hostname em todos os nós
docker exec openmpi-master mpirun -np 5 --hostfile /opt/openmpi/mpi_hosts hostname

# Teste com número variável de processos
docker exec openmpi-master mpirun -np 1 --hostfile /opt/openmpi/mpi_hosts hostname
docker exec openmpi-master mpirun -np 3 --hostfile /opt/openmpi/mpi_hosts hostname
docker exec openmpi-master mpirun -np 5 --hostfile /opt/openmpi/mpi_hosts hostname
```

#### Teste de Comunicação MPI
```bash
# Criar e executar programa de teste MPI
docker exec openmpi-master bash -c "
cd /opt/openmpi/benchmarks
cat > mpi_ring.c << 'EOF'
#include <mpi.h>
#include <stdio.h>

int main(int argc, char *argv[]) {
    int rank, size, next, prev, message;
    MPI_Status status;
    
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    
    next = (rank + 1) % size;
    prev = (rank - 1 + size) % size;
    
    if (rank == 0) {
        message = 0;
        MPI_Send(&message, 1, MPI_INT, next, 0, MPI_COMM_WORLD);
        MPI_Recv(&message, 1, MPI_INT, prev, 0, MPI_COMM_WORLD, &status);
        printf(\"Processo %d recebeu mensagem %d\n\", rank, message);
    } else {
        MPI_Recv(&message, 1, MPI_INT, prev, 0, MPI_COMM_WORLD, &status);
        message++;
        MPI_Send(&message, 1, MPI_INT, next, 0, MPI_COMM_WORLD);
        printf(\"Processo %d passou mensagem %d\n\", rank, message);
    }
    
    MPI_Finalize();
    return 0;
}
EOF
mpicc -o mpi_ring mpi_ring.c
mpirun -np 5 --hostfile /opt/openmpi/mpi_hosts ./mpi_ring
"
```

#### Teste de Broadcast e Reduce MPI
```bash
# Teste de operações coletivas MPI
docker exec openmpi-master bash -c "
cd /opt/openmpi/benchmarks
cat > mpi_collective.c << 'EOF'
#include <mpi.h>
#include <stdio.h>

int main(int argc, char *argv[]) {
    int rank, size, data, result;
    
    MPI_Init(&argc, &argv);
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    
    data = rank + 1;
    
    // Broadcast
    MPI_Bcast(&data, 1, MPI_INT, 0, MPI_COMM_WORLD);
    printf(\"Processo %d: Broadcast recebido = %d\n\", rank, data);
    
    // Reduce (soma)
    MPI_Reduce(&rank, &result, 1, MPI_INT, MPI_SUM, 0, MPI_COMM_WORLD);
    if (rank == 0) {
        printf(\"Soma de todos os ranks = %d\n\", result);
    }
    
    MPI_Finalize();
    return 0;
}
EOF
mpicc -o mpi_collective mpi_collective.c
mpirun -np 5 --hostfile /opt/openmpi/mpi_hosts ./mpi_collective
"
```

### Testes de Recursos do Sistema

#### Teste de CPU
```bash
# Verificar CPUs disponíveis em cada nó
docker exec openmpi-master nproc
docker exec openmpi-slave1 nproc
docker exec openmpi-slave2 nproc

# Teste de carga de CPU
docker exec openmpi-master bash -c "timeout 5 dd if=/dev/zero of=/dev/null bs=1M count=1000 &"
docker exec openmpi-slave1 bash -c "timeout 5 dd if=/dev/zero of=/dev/null bs=1M count=1000 &"

# Verificar uso de CPU em tempo real
docker stats --no-stream
```

#### Teste de Memória
```bash
# Verificar memória disponível em cada nó
docker exec openmpi-master free -h
docker exec openmpi-slave1 free -h
docker exec openmpi-slave2 free -h
docker exec openmpi-slave3 free -h
docker exec openmpi-slave4 free -h

# Teste de alocação de memória
docker exec openmpi-master bash -c "
python3 << 'EOF'
import sys
try:
    data = bytearray(1024 * 1024 * 100)  # 100 MB
    print('Memória alocada com sucesso: 100 MB')
except MemoryError:
    print('Erro ao alocar memória')
EOF
"
```

#### Teste de Disco
```bash
# Verificar espaço em disco
docker exec openmpi-master df -h
docker exec openmpi-master du -sh /opt/openmpi/benchmarks
docker exec openmpi-master du -sh /opt/openmpi/results

# Teste de escrita/leitura
docker exec openmpi-master bash -c "
dd if=/dev/zero of=/tmp/test_write bs=1M count=100 2>&1 | grep 'copied'
dd if=/tmp/test_write of=/dev/null bs=1M 2>&1 | grep 'copied'
rm -f /tmp/test_write
"
```

### Testes de Performance

#### Teste de Compilação
```bash
# Compilar todos os benchmarks
docker exec openmpi-master bash -c "
cd /opt/openmpi/benchmarks
echo 'Compilando benchmark_standalone.c...'
time gcc -fopenmp -O3 -o benchmark_standalone benchmark_standalone.c -lm

echo 'Compilando benchmark_mpi.c...'
time mpicc -O3 -o benchmark_mpi benchmark_mpi.c -lm

echo 'Compilando simple_hpl.c...'
time mpicc -O3 -o simple_hpl simple_hpl.c -lm

echo 'Compilando fft_benchmark.c...'
time mpicc -O3 -o fft_benchmark fft_benchmark.c -lm -lfftw3

echo 'Compilando monte_carlo_pi.c...'
time mpicc -O3 -o monte_carlo_pi monte_carlo_pi.c -lm

echo 'Todas as compilações concluídas!'
"
```

#### Teste de Benchmarks Rápidos
```bash
# Executar benchmark standalone (versão rápida)
docker exec openmpi-master bash -c "
cd /opt/openmpi/benchmarks
./benchmark_standalone 2>&1 | head -20
"

# Executar benchmark MPI (versão rápida)
docker exec openmpi-master bash -c "
cd /opt/openmpi/benchmarks
mpirun -np 5 --hostfile /opt/openmpi/mpi_hosts ./benchmark_mpi 2>&1 | head -20
"
```

### Testes de Integração

#### Teste Completo do Cluster
```bash
# Script de teste completo
docker exec openmpi-master bash -c "
echo '=== TESTE COMPLETO DO CLUSTER ==='
echo ''
echo '1. Verificando conectividade...'
ping -c 2 slave1 > /dev/null && echo '  ✓ Master -> Slave1 OK' || echo '  ✗ Master -> Slave1 FALHOU'
ping -c 2 slave2 > /dev/null && echo '  ✓ Master -> Slave2 OK' || echo '  ✗ Master -> Slave2 FALHOU'
ping -c 2 slave3 > /dev/null && echo '  ✓ Master -> Slave3 OK' || echo '  ✗ Master -> Slave3 FALHOU'
ping -c 2 slave4 > /dev/null && echo '  ✓ Master -> Slave4 OK' || echo '  ✗ Master -> Slave4 FALHOU'

echo ''
echo '2. Verificando SSH...'
ssh -o ConnectTimeout=3 slave1 'echo OK' > /dev/null 2>&1 && echo '  ✓ SSH Master -> Slave1 OK' || echo '  ✗ SSH Master -> Slave1 FALHOU'
ssh -o ConnectTimeout=3 slave2 'echo OK' > /dev/null 2>&1 && echo '  ✓ SSH Master -> Slave2 OK' || echo '  ✗ SSH Master -> Slave2 FALHOU'

echo ''
echo '3. Verificando MPI...'
mpirun -np 5 --hostfile /opt/openmpi/mpi_hosts hostname > /dev/null 2>&1 && echo '  ✓ MPI funcionando' || echo '  ✗ MPI FALHOU'

echo ''
echo '4. Verificando recursos...'
echo '  CPU disponível:' \$(nproc)
echo '  Memória disponível:' \$(free -h | grep Mem | awk '{print \$2}')

echo ''
echo '=== TESTE CONCLUÍDO ==='
"
```

#### Teste de Benchmarks Complexos
```bash
# Teste HPL (High Performance Linpack)
docker exec openmpi-master bash -c "
cd /opt/openmpi/benchmarks
echo 'Executando HPL com matriz 400x400...'
time mpirun -np 5 --hostfile /opt/openmpi/mpi_hosts ./simple_hpl 400
"

# Teste Monte Carlo
docker exec openmpi-master bash -c "
cd /opt/openmpi/benchmarks
echo 'Executando Monte Carlo com 10 milhões de pontos...'
time mpirun -np 5 --hostfile /opt/openmpi/mpi_hosts ./monte_carlo_pi 10000000
"

# Teste FFT
docker exec openmpi-master bash -c "
cd /opt/openmpi/benchmarks
echo 'Executando FFT com 8192 pontos...'
time mpirun -np 5 --hostfile /opt/openmpi/mpi_hosts ./fft_benchmark 8192
"
```

### Testes de Estresse

#### Teste de Carga no Cluster
```bash
# Executar múltiplos processos simultaneamente
docker exec openmpi-master bash -c "
for i in {1..5}; do
    mpirun -np 5 --hostfile /opt/openmpi/mpi_hosts hostname &
done
wait
echo 'Todos os processos concluídos'
"

# Teste de memória sob carga
docker exec openmpi-master bash -c "
python3 << 'EOF'
import multiprocessing
import time

def stress_test():
    data = bytearray(1024 * 1024 * 50)  # 50 MB por processo
    time.sleep(5)

processes = []
for i in range(4):
    p = multiprocessing.Process(target=stress_test)
    p.start()
    processes.append(p)

for p in processes:
    p.join()
print('Teste de estresse concluído')
EOF
"
```

### Scripts de Teste Automatizados

#### Executar Todos os Testes
```bash
# Usar script de demonstração do cluster
cd C:\Nestjs\GRID
.\scripts\demo_cluster.sh

# Ou executar manualmente todos os testes
docker exec openmpi-master bash -c "
cd /opt/openmpi/benchmarks
echo 'Executando suite completa de testes...'
bash run_benchmarks.sh both
"
```

#### Verificar Resultados dos Testes
```bash
# Listar resultados gerados
docker exec openmpi-master ls -lh /opt/openmpi/results/

# Ver último resultado standalone
docker exec openmpi-master bash -c "
ls -t /opt/openmpi/results/standalone_*.txt 2>/dev/null | head -1 | xargs cat
"

# Ver último resultado MPI
docker exec openmpi-master bash -c "
ls -t /opt/openmpi/results/mpi_*.txt 2>/dev/null | head -1 | xargs cat
"
```

## Benchmarks Implementados

### 1. Multiplicação de Matrizes
- **Standalone**: OpenMP para paralelização local
- **MPI**: Distribuição de linhas entre processos
- **Métrica**: MFLOPS (Million Floating Point Operations per Second)

### 2. Cálculo de Números Primos
- **Standalone**: OpenMP com redução
- **MPI**: Distribuição de intervalos entre processos
- **Métrica**: Tempo de execução

### 3. Séries Matemáticas
- **Standalone**: Cálculo da série 1/n²
- **MPI**: Distribuição de termos entre processos
- **Métrica**: Precisão e tempo

### 4. Operações de Ponto Flutuante
- **Standalone**: Operações trigonométricas
- **MPI**: Distribuição de operações
- **Métrica**: MFLOPS

## Análise de Resultados

### Métricas de Performance
- **Tempo de Execução**: Comparação entre standalone vs cluster
- **Throughput**: Operações por segundo
- **Eficiência**: Utilização de recursos vs performance
- **Escalabilidade**: Melhoria com paralelização

### Relatórios Gerados
- `standalone_YYYYMMDD_HHMMSS.txt`: Resultados do benchmark standalone
- `mpi_YYYYMMDD_HHMMSS.txt`: Resultados do benchmark MPI
- `comparative_report_YYYYMMDD_HHMMSS.txt`: Relatório comparativo

## Tecnologias Utilizadas

### Containerização
- **Docker**: Orquestração de containers
- **Docker Compose**: Gerenciamento de múltiplos containers
- **Resource Limits**: Controle de CPU e memória

### Cluster Open MPI
- **MPI (Message Passing Interface)**: Comunicação entre nós
- **OpenMPI**: Implementação MPI para Linux
- **SSH**: Comunicação segura entre containers

### Desenvolvimento
- **C**: Linguagem de programação
- **OpenMP**: Paralelização local
- **MPI**: Paralelização distribuída

## Solução de Problemas

> **Nota**: Para uma lista completa de testes e validações, consulte a seção [Testes do Cluster](#testes-do-cluster).

### Containers não iniciam
```bash
# Verificar logs
docker-compose logs

# Verificar recursos disponíveis
docker system df
free -h
```

### Problemas de conectividade
```bash
# Verificar rede Docker
docker network ls
docker network inspect grid_openmpi-net

# Testar conectividade manual
docker exec openmpi-master ping slave1
```

### Problemas de MPI
```bash
# Verificar configuração MPI
docker exec openmpi-master cat /opt/openmpi/mpi_hosts

# Testar MPI simples
docker exec openmpi-master mpirun -np 5 --hostfile /opt/openmpi/mpi_hosts hostname
```

## Limitações e Considerações

### Recursos
- Cluster usa 75% dos recursos do sistema
- Reserva 1 CPU core e 19 GB RAM para o sistema
- Performance limitada pelos recursos alocados

### Rede
- Rede Docker isolada (172.20.0.0/24)
- Comunicação apenas entre containers do cluster
- Não acessível externamente por padrão

### Persistência
- Dados em volumes Docker
- Resultados salvos em `./results/`
- Configurações não persistem entre rebuilds

## Próximos Passos

1. **Otimização**: Ajustar limites de recursos baseado nos resultados
2. **Monitoramento**: Implementar métricas de uso de recursos
3. **Escalabilidade**: Testar com mais nós slaves
4. **Aplicações**: Implementar aplicações científicas reais
5. **Visualização**: Criar dashboard de monitoramento

## Contribuição

Para contribuir com o projeto:
1. Fork o repositório
2. Crie uma branch para sua feature
3. Implemente as mudanças
4. Teste com o cluster
5. Submeta um pull request

## Licença

Este projeto é de código aberto e está disponível sob a licença MIT.

---

**Desenvolvido para demonstração de clusters Open MPI usando Docker**
**Sistema**: Ubuntu 22.04 LTS | **Docker**: Latest | **MPI**: OpenMPI

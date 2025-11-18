# Índice de Arquivos - Cluster Beowulf

## 📁 Estrutura do Projeto

```
GRID/
├── 📋 RELATÓRIOS E DOCUMENTAÇÃO
│   ├── RESUMO_EXECUTIVO.md              # Resumo executivo do projeto
│   ├── RELATORIO_COMPLETO_BENCHMARKS.md # Relatório completo com todos os resultados
│   ├── benchmarks_complexos_relatorio.md # Análise dos benchmarks complexos
│   ├── resultados_benchmark.md          # Resultados dos benchmarks simples
│   ├── RESUMO_PROJETO.md               # Resumo geral do projeto
│   ├── relatorio.md                    # Especificações do sistema
│   ├── exemplo.md                      # Guia de referência original
│   ├── README.md                       # Documentação principal
│   ├── INDICE_ARQUIVOS.md              # Este arquivo
│   └── dados_benchmarks.json           # Dados estruturados dos benchmarks
│
├── 🐳 CONFIGURAÇÃO DOCKER
│   ├── Dockerfile                      # Imagem base do cluster
│   ├── docker-compose.yml              # Orquestração dos containers
│   └── entrypoint.sh                   # Script de inicialização
│
├── 🔧 SCRIPTS DE AUTOMAÇÃO
│   ├── setup_cluster.sh                # Configuração do cluster
│   ├── demo_cluster.sh                 # Demonstração do cluster
│   └── demo_benchmarks_complexos.sh    # Demonstração de aplicações científicas
│
└── 📊 BENCHMARKS
    ├── benchmarks/
    │   ├── benchmark_standalone.c       # Benchmark para container único
    │   ├── benchmark_mpi.c              # Benchmark distribuído (MPI)
    │   ├── run_benchmarks.sh            # Script de execução de benchmarks simples
    │   ├── hpl_benchmark.c              # HPL completo (com problemas de memória)
    │   ├── simple_hpl.c                 # HPL simplificado e funcional
    │   ├── fft_benchmark.c              # FFT distribuída
    │   ├── monte_carlo_pi.c             # Simulação de Monte Carlo
    │   └── run_complex_benchmarks.sh    # Script de execução de benchmarks complexos
    └── results/                         # Diretório de resultados (criado automaticamente)
```

## 📋 Descrição dos Arquivos

### 🎯 Relatórios Principais

#### `RESUMO_EXECUTIVO.md`
- **Propósito**: Resumo executivo do projeto
- **Conteúdo**: Objetivos, resultados principais, conquistas
- **Uso**: Apresentação para stakeholders

#### `RELATORIO_COMPLETO_BENCHMARKS.md`
- **Propósito**: Relatório abrangente com todos os resultados
- **Conteúdo**: Análise completa de todos os benchmarks executados
- **Uso**: Documentação técnica completa

#### `benchmarks_complexos_relatorio.md`
- **Propósito**: Análise específica dos benchmarks complexos
- **Conteúdo**: HPL, FFT, Monte Carlo - aplicações científicas
- **Uso**: Análise de aplicações científicas reais

#### `resultados_benchmark.md`
- **Propósito**: Resultados dos benchmarks simples
- **Conteúdo**: Multiplicação de matrizes, séries, primos
- **Uso**: Análise de performance básica

### 🔧 Configuração e Scripts

#### `setup_cluster.sh`
- **Propósito**: Configuração automática do cluster
- **Função**: Instala Docker, constrói imagens, inicia cluster
- **Uso**: `./setup_cluster.sh`

#### `demo_cluster.sh`
- **Propósito**: Demonstração do funcionamento do cluster
- **Função**: Testa conectividade, executa benchmarks simples
- **Uso**: `./demo_cluster.sh`

#### `demo_benchmarks_complexos.sh`
- **Propósito**: Demonstração de aplicações científicas
- **Função**: Executa HPL, FFT, Monte Carlo
- **Uso**: `./demo_benchmarks_complexos.sh`

### 📊 Benchmarks

#### Benchmarks Simples
- **`benchmark_standalone.c`**: Testes em container único
- **`benchmark_mpi.c`**: Testes distribuídos (MPI)
- **`run_benchmarks.sh`**: Script de execução

#### Benchmarks Complexos (Aplicações Científicas)
- **`simple_hpl.c`**: HPL (High Performance Linpack) - Álgebra linear
- **`fft_benchmark.c`**: FFT (Fast Fourier Transform) - Processamento de sinais
- **`monte_carlo_pi.c`**: Monte Carlo - Cálculo de π
- **`run_complex_benchmarks.sh`**: Script de execução

### 🐳 Docker
- **`Dockerfile`**: Imagem base com OpenMPI, SSH, ferramentas
- **`docker-compose.yml`**: Orquestração de 5 containers
- **`entrypoint.sh`**: Configuração automática de rede e SSH

## 🚀 Como Usar

### 1. Configurar o Cluster
```bash
./setup_cluster.sh
```

### 2. Executar Demonstrações
```bash
# Demonstração básica
./demo_cluster.sh

# Demonstração de aplicações científicas
./demo_benchmarks_complexos.sh
```

### 3. Executar Benchmarks Individuais
```bash
# Benchmarks simples
sudo docker exec -u beowulf beowulf-master /opt/beowulf/benchmarks/run_benchmarks.sh

# Benchmarks complexos
sudo docker exec -u beowulf beowulf-master /opt/beowulf/benchmarks/run_complex_benchmarks.sh
```

### 4. Comandos Específicos
```bash
# HPL
sudo docker exec -u beowulf beowulf-master bash -c "cd /opt/beowulf/benchmarks && mpirun -np 5 --hostfile /opt/beowulf/mpi_hosts ./simple_hpl 800"

# Monte Carlo
sudo docker exec -u beowulf beowulf-master bash -c "cd /opt/beowulf/benchmarks && mpirun -np 5 --hostfile /opt/beowulf/mpi_hosts ./monte_carlo_pi 50000000"

# FFT
sudo docker exec -u beowulf beowulf-master bash -c "cd /opt/beowulf/benchmarks && mpirun -np 5 --hostfile /opt/beowulf/mpi_hosts ./fft_benchmark 32768"
```

## 📈 Resultados Principais

### Performance Demonstrada
- **HPL**: 0.96 GFLOPS em álgebra linear
- **Monte Carlo**: 0.002% de erro no cálculo de π
- **FFT**: 2.0 MSamples/s em processamento de sinais
- **Speedup**: Até 8.75x em operações matemáticas

### Aplicações Científicas
1. **HPL**: Benchmark oficial do TOP500
2. **Monte Carlo**: Simulação estocástica
3. **FFT**: Processamento de sinais

## 🎯 Status do Projeto

- ✅ **Cluster Funcional**: 100% operacional
- ✅ **Aplicações Científicas**: 3 implementadas
- ✅ **Benchmarks**: 15+ executados
- ✅ **Documentação**: Completa
- ✅ **Scripts**: Automatizados

---
**Projeto concluído com sucesso!** 🎯
*Todos os arquivos organizados e documentados*
*Data: 2024-12-19*

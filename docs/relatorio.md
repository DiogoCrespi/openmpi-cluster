# Relatório de Especificações do Sistema - Cluster Beowulf Docker

## Especificações do Sistema Host

### Processador
- **Modelo**: Intel(R) Core(TM) i5-7200U CPU @ 2.50GHz
- **Arquitetura**: x86_64
- **Núcleos**: 2 núcleos físicos
- **Threads**: 4 threads (2 por núcleo - HyperThreading)
- **Frequência Base**: 2.50 GHz
- **Frequência Máxima**: 3.10 GHz
- **Frequência Mínima**: 400 MHz
- **Cache**: L1, L2, L3 (especificações detalhadas disponíveis)
- **Virtualização**: VT-x habilitada

### Memória RAM
- **Total**: 31 GB
- **Usada**: 4.6 GB
- **Livre**: 627 MB
- **Buffer/Cache**: 27 GB
- **Disponível**: 26 GB
- **Swap**: 2 GB (768 KB usado)

### Armazenamento
- **Disco Principal**: 182 GB (119 GB usado, 54 GB livre - 69% uso)
- **Sistema de Arquivos**: Ext4
- **Partição Boot**: 96 MB (39 MB usado)

### Sistema Operacional
- **Distribuição**: Ubuntu
- **Kernel**: Linux 6.8.0-83-generic
- **Arquitetura**: x86_64
- **Hostname**: diogo-Inspiron-13-7378

## Configuração Proposta para Cluster Docker

### Alocação de Recursos

#### Host Master (Container Principal)
- **CPU**: 1 núcleo (25% do total)
- **RAM**: 4 GB
- **Função**: Coordenação do cluster, execução de tarefas principais

#### Slaves (4 Containers)
- **CPU**: 0.5 núcleos cada (12.5% do total por slave)
- **RAM**: 2 GB cada
- **Função**: Processamento distribuído, execução paralela

### Limitações de Desempenho
- **CPU Total Alocada**: 3 núcleos (75% do sistema)
- **RAM Total Alocada**: 12 GB (38% do sistema)
- **Reserva para Sistema**: 1 núcleo + 19 GB RAM

## Estratégia de Benchmark

### Teste Standalone
- Execução em container único com recursos completos
- Medição de performance base para comparação

### Teste Grid (Cluster)
- Execução distribuída em 5 containers (1 master + 4 slaves)
- Medição de performance paralela e escalabilidade

### Métricas de Avaliação
- **Tempo de Execução**: Comparação entre standalone vs grid
- **Throughput**: Operações por segundo
- **Eficiência**: Utilização de recursos vs performance
- **Escalabilidade**: Melhoria com paralelização

## Tecnologias Utilizadas

### Containerização
- **Docker**: Orquestração de containers
- **Docker Compose**: Gerenciamento de múltiplos containers
- **Resource Limits**: Controle de CPU e memória

### Cluster Beowulf
- **MPI (Message Passing Interface)**: Comunicação entre nós
- **OpenMPI**: Implementação MPI para Linux
- **SSH**: Comunicação segura entre containers

### Benchmark
- **HPL (High Performance Linpack)**: Benchmark de computação científica
- **Custom Benchmarks**: Testes específicos para avaliação

## Objetivos do Projeto

1. **Demonstrar Escalabilidade**: Mostrar melhoria de performance com paralelização
2. **Validar Configuração**: Verificar funcionamento do cluster Beowulf
3. **Otimização de Recursos**: Balanceamento entre performance e uso de recursos
4. **Documentação**: Guia completo para replicação do ambiente

## Próximos Passos

1. Criação dos Dockerfiles e docker-compose.yml
2. Configuração da rede Docker para comunicação entre containers
3. Instalação e configuração do MPI
4. Desenvolvimento de scripts de benchmark
5. Execução de testes e coleta de métricas
6. Análise comparativa de resultados

---
*Relatório gerado em: $(date)*
*Sistema: Ubuntu 22.04 LTS*
*Docker: Versão mais recente disponível*

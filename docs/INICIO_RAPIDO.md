# Guia Rápido de Inicialização - Cluster Beowulf

## ⚠️ Pré-requisitos

1. **Docker Desktop instalado e rodando**
   - Verifique se o Docker Desktop está em execução
   - Se não estiver, inicie o Docker Desktop antes de continuar

## 🚀 Inicialização Rápida

### Passo 1: Verificar Docker
```powershell
docker ps
```
Se funcionar, o Docker está rodando. Se der erro, inicie o Docker Desktop.

### Passo 2: Iniciar o Cluster

**Opção A - Script Automático (Recomendado):**
```powershell
.\setup_cluster.ps1
```

**Opção B - Manual:**
```powershell
# Construir imagens
docker-compose build

# Iniciar containers
docker-compose up -d

# Aguardar 30 segundos para inicialização
Start-Sleep -Seconds 30
```

### Passo 3: Verificar Status
```powershell
.\verificar_cluster.ps1
```

Ou manualmente:
```powershell
docker-compose ps
```

## ✅ Verificações Básicas

### 1. Status dos Containers
```powershell
docker-compose ps
```
Todos os 5 containers (1 master + 4 slaves) devem estar "Up"

### 2. Conectividade
```powershell
docker exec beowulf-master ping -c 1 slave1
docker exec beowulf-master ping -c 1 slave4
```

### 3. SSH
```powershell
docker exec beowulf-master ssh slave1 "echo 'SSH OK'"
```

### 4. Teste MPI
```powershell
docker exec beowulf-master bash -c "cd /opt/beowulf/benchmarks && mpirun -np 5 --hostfile /opt/beowulf/mpi_hosts hostname"
```

## 🧪 Executar Benchmarks

### Benchmark Standalone
```powershell
docker exec beowulf-master /opt/beowulf/benchmarks/run_benchmarks.sh standalone
```

### Benchmark MPI (Cluster)
```powershell
docker exec beowulf-master /opt/beowulf/benchmarks/run_benchmarks.sh mpi
```

### Ambos os Benchmarks
```powershell
docker exec beowulf-master /opt/beowulf/benchmarks/run_benchmarks.sh both
```

## 📊 Ver Resultados

Os resultados são salvos em `./results/`:
- `standalone_YYYYMMDD_HHMMSS.txt`
- `mpi_YYYYMMDD_HHMMSS.txt`
- `comparative_report_YYYYMMDD_HHMMSS.txt`

## 🛑 Parar o Cluster

```powershell
docker-compose down
```

## 🔧 Solução de Problemas

### Docker não está rodando
- Inicie o Docker Desktop
- Aguarde até que o ícone do Docker fique verde na bandeja do sistema

### Containers não iniciam
```powershell
# Ver logs
docker-compose logs

# Verificar recursos
docker stats
```

### Problemas de conectividade
```powershell
# Verificar rede
docker network ls
docker network inspect grid_beowulf-net
```

### Reconstruir do zero
```powershell
docker-compose down
docker-compose build --no-cache
docker-compose up -d
```

## 📝 Comandos Úteis

```powershell
# Entrar no master
docker exec -it beowulf-master bash

# Ver logs em tempo real
docker-compose logs -f

# Ver uso de recursos
docker stats

# Reiniciar um container específico
docker-compose restart beowulf-master
```



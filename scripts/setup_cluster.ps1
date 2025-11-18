# Script PowerShell para configuração e teste do cluster Beowulf
# Configura o ambiente Docker e testa a conectividade

Write-Host "=== CONFIGURAÇÃO DO CLUSTER BEOWULF ===" -ForegroundColor Cyan
Write-Host "Iniciando setup do cluster Docker..." -ForegroundColor Yellow
Write-Host ""

# Verificar se Docker está instalado
try {
    $dockerVersion = docker --version
    Write-Host "Docker encontrado: $dockerVersion" -ForegroundColor Green
} catch {
    Write-Host "Docker não encontrado. Por favor, instale o Docker Desktop." -ForegroundColor Red
    exit 1
}

# Verificar se Docker está rodando
try {
    docker ps | Out-Null
    Write-Host "Docker está rodando!" -ForegroundColor Green
} catch {
    Write-Host "Docker Desktop não está rodando!" -ForegroundColor Red
    Write-Host "Por favor, inicie o Docker Desktop e tente novamente." -ForegroundColor Yellow
    exit 1
}

Write-Host ""

# Parar containers existentes se houver
Write-Host "Parando containers existentes..." -ForegroundColor Yellow
docker-compose down 2>$null

# Construir e iniciar o cluster
Write-Host "Construindo imagens Docker..." -ForegroundColor Yellow
docker-compose build

Write-Host "Iniciando cluster Beowulf..." -ForegroundColor Yellow
docker-compose up -d

# Aguardar containers iniciarem
Write-Host "Aguardando containers iniciarem (30 segundos)..." -ForegroundColor Yellow
Start-Sleep -Seconds 30

# Verificar status dos containers
Write-Host ""
Write-Host "=== STATUS DOS CONTAINERS ===" -ForegroundColor Cyan
docker-compose ps

# Testar conectividade
Write-Host ""
Write-Host "=== TESTE DE CONECTIVIDADE ===" -ForegroundColor Cyan

# Função para testar conectividade
function Test-Connectivity {
    param(
        [string]$ContainerName,
        [string]$Target
    )
    
    Write-Host -NoNewline "Testando $ContainerName -> $Target: "
    $result = docker exec $ContainerName ping -c 1 $Target 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ OK" -ForegroundColor Green
    } else {
        Write-Host "✗ FALHA" -ForegroundColor Red
    }
}

# Testar conectividade do master para slaves
Test-Connectivity "beowulf-master" "slave1"
Test-Connectivity "beowulf-master" "slave2"
Test-Connectivity "beowulf-master" "slave3"
Test-Connectivity "beowulf-master" "slave4"

# Testar SSH
Write-Host ""
Write-Host "=== TESTE DE SSH ===" -ForegroundColor Cyan

function Test-SSH {
    param(
        [string]$ContainerName,
        [string]$Target
    )
    
    Write-Host -NoNewline "Testando SSH $ContainerName -> $Target: "
    $result = docker exec $ContainerName ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no $Target "echo 'SSH OK'" 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ OK" -ForegroundColor Green
    } else {
        Write-Host "✗ FALHA" -ForegroundColor Red
    }
}

Test-SSH "beowulf-master" "slave1"
Test-SSH "beowulf-master" "slave2"
Test-SSH "beowulf-master" "slave3"
Test-SSH "beowulf-master" "slave4"

# Verificar recursos dos containers
Write-Host ""
Write-Host "=== RECURSOS DOS CONTAINERS ===" -ForegroundColor Cyan
docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}"

# Testar MPI
Write-Host ""
Write-Host "=== TESTE DE MPI ===" -ForegroundColor Cyan
Write-Host "Testando MPI no cluster..." -ForegroundColor Yellow

# Criar e executar teste MPI
$mpiTestCode = @'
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
'@

docker exec beowulf-master bash -c @"
    cd /opt/beowulf/benchmarks
    echo '$mpiTestCode' > mpi_test.c
    mpicc -o mpi_test mpi_test.c
    echo 'Executando teste MPI...'
    mpirun -np 5 --hostfile /opt/beowulf/mpi_hosts ./mpi_test
"@

Write-Host ""
Write-Host "=== CONFIGURAÇÃO CONCLUÍDA ===" -ForegroundColor Green
Write-Host "Cluster Beowulf configurado com sucesso!" -ForegroundColor Green
Write-Host ""
Write-Host "Comandos úteis:" -ForegroundColor Cyan
Write-Host "  docker-compose ps          - Ver status dos containers"
Write-Host "  docker-compose logs        - Ver logs dos containers"
Write-Host "  docker-compose down        - Parar o cluster"
Write-Host "  docker exec -it beowulf-master bash - Entrar no master"
Write-Host ""
Write-Host "Para executar benchmarks:" -ForegroundColor Cyan
Write-Host "  docker exec beowulf-master /opt/beowulf/benchmarks/run_benchmarks.sh both"
Write-Host ""
Write-Host "Cluster pronto para uso!" -ForegroundColor Green



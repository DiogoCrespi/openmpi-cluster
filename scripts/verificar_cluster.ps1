# Script PowerShell para verificar o status do cluster Open MPI

Write-Host "=== VERIFICAÇÃO DO CLUSTER OPEN MPI ===" -ForegroundColor Cyan
Write-Host ""

# Verificar se Docker está rodando
try {
    docker ps | Out-Null
    Write-Host "✓ Docker está rodando" -ForegroundColor Green
} catch {
    Write-Host "✗ Docker Desktop não está rodando!" -ForegroundColor Red
    Write-Host "Por favor, inicie o Docker Desktop e tente novamente." -ForegroundColor Yellow
    exit 1
}

# Verificar status dos containers
Write-Host ""
Write-Host "=== STATUS DOS CONTAINERS ===" -ForegroundColor Cyan
docker-compose ps

# Verificar se todos os containers estão rodando
$containers = @("openmpi-master", "openmpi-slave1", "openmpi-slave2", "openmpi-slave3", "openmpi-slave4")
$allRunning = $true

Write-Host ""
Write-Host "=== VERIFICAÇÃO INDIVIDUAL ===" -ForegroundColor Cyan
foreach ($container in $containers) {
    $status = docker ps --filter "name=$container" --format "{{.Status}}"
    if ($status) {
        Write-Host "✓ $container : $status" -ForegroundColor Green
    } else {
        Write-Host "✗ $container : NÃO ESTÁ RODANDO" -ForegroundColor Red
        $allRunning = $false
    }
}

if (-not $allRunning) {
    Write-Host ""
    Write-Host "Alguns containers não estão rodando. Execute: docker-compose up -d" -ForegroundColor Yellow
    exit 1
}

# Testar conectividade
Write-Host ""
Write-Host "=== TESTE DE CONECTIVIDADE ===" -ForegroundColor Cyan

function Test-Connectivity {
    param(
        [string]$ContainerName,
        [string]$Target
    )
    
    Write-Host -NoNewline "  $ContainerName -> $Target: "
    $result = docker exec $ContainerName ping -c 1 $Target 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ OK" -ForegroundColor Green
    } else {
        Write-Host "✗ FALHA" -ForegroundColor Red
    }
}

Test-Connectivity "openmpi-master" "slave1"
Test-Connectivity "openmpi-master" "slave2"
Test-Connectivity "openmpi-master" "slave3"
Test-Connectivity "openmpi-master" "slave4"

# Testar SSH
Write-Host ""
Write-Host "=== TESTE DE SSH ===" -ForegroundColor Cyan

function Test-SSH {
    param(
        [string]$ContainerName,
        [string]$Target
    )
    
    Write-Host -NoNewline "  $ContainerName -> $Target: "
    $result = docker exec $ContainerName ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no $Target "echo 'OK'" 2>&1 | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ OK" -ForegroundColor Green
    } else {
        Write-Host "✗ FALHA" -ForegroundColor Red
    }
}

Test-SSH "openmpi-master" "slave1"
Test-SSH "openmpi-master" "slave2"
Test-SSH "openmpi-master" "slave3"
Test-SSH "openmpi-master" "slave4"

# Verificar recursos
Write-Host ""
Write-Host "=== USO DE RECURSOS ===" -ForegroundColor Cyan
docker stats --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}"

# Testar MPI
Write-Host ""
Write-Host "=== TESTE DE MPI ===" -ForegroundColor Cyan
Write-Host "Executando teste MPI básico..." -ForegroundColor Yellow

$mpiResult = docker exec openmpi-master bash -c "cd /opt/openmpi/benchmarks && if [ -f mpi_test ]; then mpirun -np 5 --hostfile /opt/openmpi/mpi_hosts ./mpi_test 2>&1; else echo 'Teste MPI não encontrado. Execute setup_cluster.ps1 primeiro.'; fi" 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host $mpiResult -ForegroundColor Green
    Write-Host "✓ MPI funcionando corretamente!" -ForegroundColor Green
} else {
    Write-Host "✗ Erro ao executar teste MPI" -ForegroundColor Red
    Write-Host $mpiResult -ForegroundColor Yellow
}

Write-Host ""
Write-Host "=== VERIFICAÇÃO CONCLUÍDA ===" -ForegroundColor Cyan



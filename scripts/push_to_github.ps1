# Script para criar repositório no GitHub e fazer push
# Requer GitHub CLI (gh) instalado ou pode ser feito manualmente

Write-Host "=== ENVIAR REPOSITÓRIO PARA GITHUB ===" -ForegroundColor Cyan
Write-Host ""

# Verificar se GitHub CLI está instalado
if (Get-Command gh -ErrorAction SilentlyContinue) {
    Write-Host "✓ GitHub CLI encontrado" -ForegroundColor Green
    Write-Host ""
    
    # Verificar se está autenticado
    $authStatus = gh auth status 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "⚠ Você precisa autenticar no GitHub CLI primeiro" -ForegroundColor Yellow
        Write-Host "Execute: gh auth login" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Ou siga as instruções manuais abaixo:" -ForegroundColor Yellow
    } else {
        Write-Host "✓ Autenticado no GitHub" -ForegroundColor Green
        Write-Host ""
        
        # Perguntar nome do repositório
        $repoName = Read-Host "Digite o nome do repositório (ou pressione Enter para 'openmpi-cluster')"
        if ([string]::IsNullOrWhiteSpace($repoName)) {
            $repoName = "openmpi-cluster"
        }
        
        # Perguntar se é público
        $isPublic = Read-Host "Repositório público? (S/n)"
        $visibility = if ($isPublic -eq "n" -or $isPublic -eq "N") { "--private" } else { "--public" }
        
        Write-Host ""
        Write-Host "Criando repositório no GitHub..." -ForegroundColor Yellow
        gh repo create $repoName $visibility --source=. --remote=origin --push
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host ""
            Write-Host "✓ Repositório criado e código enviado com sucesso!" -ForegroundColor Green
            $repoUrl = gh repo view --web 2>&1 | Select-String -Pattern "https://github.com"
            Write-Host "URL do repositório: $repoUrl" -ForegroundColor Cyan
        } else {
            Write-Host "✗ Erro ao criar repositório" -ForegroundColor Red
            Write-Host "Siga as instruções manuais abaixo" -ForegroundColor Yellow
        }
    }
} else {
    Write-Host "⚠ GitHub CLI não encontrado" -ForegroundColor Yellow
    Write-Host ""
}

Write-Host ""
Write-Host "=== INSTRUÇÕES MANUAIS ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. Acesse https://github.com/new e crie um novo repositório" -ForegroundColor White
Write-Host "   - Nome sugerido: openmpi-cluster" -ForegroundColor Gray
Write-Host "   - Marque como Público" -ForegroundColor Gray
Write-Host "   - NÃO inicialize com README, .gitignore ou licença" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Após criar, execute os seguintes comandos:" -ForegroundColor White
Write-Host ""
Write-Host "   git remote add origin https://github.com/SEU_USUARIO/openmpi-cluster.git" -ForegroundColor Yellow
Write-Host "   git branch -M main" -ForegroundColor Yellow
Write-Host "   git push -u origin main" -ForegroundColor Yellow
Write-Host ""
Write-Host "   (Substitua SEU_USUARIO pelo seu nome de usuário do GitHub)" -ForegroundColor Gray
Write-Host ""
Write-Host "3. Ou se preferir usar SSH:" -ForegroundColor White
Write-Host ""
Write-Host "   git remote add origin git@github.com:SEU_USUARIO/openmpi-cluster.git" -ForegroundColor Yellow
Write-Host "   git branch -M main" -ForegroundColor Yellow
Write-Host "   git push -u origin main" -ForegroundColor Yellow
Write-Host ""


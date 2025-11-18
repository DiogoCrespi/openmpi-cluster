# Guia para Enviar o Repositório para o GitHub

O repositório Git já foi inicializado e o commit inicial foi feito. Agora você precisa criar o repositório no GitHub e fazer o push.

## Opção 1: Usando GitHub CLI (Recomendado)

Se você tem o GitHub CLI instalado:

```powershell
# 1. Autenticar (se ainda não fez)
gh auth login

# 2. Executar o script
.\scripts\push_to_github.ps1
```

## Opção 2: Manual (Passo a Passo)

### Passo 1: Criar Repositório no GitHub

1. Acesse https://github.com/new
2. Preencha:
   - **Repository name**: `openmpi-cluster` (ou outro nome de sua escolha)
   - **Description**: `Cluster Open MPI com Docker para computação paralela`
   - **Visibility**: Marque como **Public**
   - **NÃO marque** nenhuma opção de inicialização (README, .gitignore, license)
3. Clique em **Create repository**

### Passo 2: Conectar e Enviar

Execute os seguintes comandos no PowerShell (substitua `SEU_USUARIO` pelo seu nome de usuário do GitHub):

```powershell
# Conectar ao repositório remoto
git remote add origin https://github.com/SEU_USUARIO/openmpi-cluster.git

# Renomear branch para main (se necessário)
git branch -M main

# Enviar código para o GitHub
git push -u origin main
```

### Alternativa: Usando SSH

Se você tem chaves SSH configuradas no GitHub:

```powershell
git remote add origin git@github.com:SEU_USUARIO/openmpi-cluster.git
git branch -M main
git push -u origin main
```

## Verificação

Após o push, você pode verificar acessando:
```
https://github.com/SEU_USUARIO/openmpi-cluster
```

## Estrutura do Repositório

O repositório contém:
- ✅ Dockerfile e docker-compose.yml para o cluster
- ✅ Scripts de configuração e testes
- ✅ Benchmarks de computação científica
- ✅ Documentação completa
- ✅ README.md com instruções detalhadas

## Próximos Passos

Após enviar para o GitHub, você pode:
- Adicionar badges ao README
- Configurar GitHub Actions para CI/CD
- Adicionar issues templates
- Criar releases com tags

---

**Nota**: O diretório `backup_beowulf/` foi excluído do repositório (está no .gitignore) para manter o repositório limpo.


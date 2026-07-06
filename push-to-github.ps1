<# 
.SYNOPSIS
    Configura e faz push do repositório local para o GitHub.
.DESCRIPTION
    Este script completa a configuração do repositório Git local e faz push
    para o GitHub. Siga as instruções na tela para autenticar.
#>

$GH_CLI = "D:\gh-cli\bin\gh.exe"

# Cores para output
$GREEN = "`e[32m"
$YELLOW = "`e[33m"
$CYAN = "`e[36m"
$RESET = "`e[0m"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "    PUSH PARA O GITHUB - BAIXAR TUDO" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Verificar se gh CLI existe
if (-not (Test-Path $GH_CLI)) {
    Write-Host "ERRO: gh CLI nao encontrado em $GH_CLI" -ForegroundColor Red
    Write-Host "Baixe manualmente de: https://cli.github.com/" -ForegroundColor Yellow
    exit 1
}

# Verificar se já está autenticado
$authStatus = & $GH_CLI auth status 2>&1
if ($LASTEXITCODE -ne 0) {
    Write-Host "🔑 GitHub CLI nao esta autenticado." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Vamos autenticar agora:" -ForegroundColor Cyan
    Write-Host "  1. Um codigo sera exibido na tela" -ForegroundColor White
    Write-Host "  2. Copie o codigo" -ForegroundColor White
    Write-Host "  3. Pressione Enter para abrir o navegador" -ForegroundColor White
    Write-Host "  4. Cole o codigo e autorize" -ForegroundColor White
    Write-Host ""
    & $GH_CLI auth login -h github.com --web
    if ($LASTEXITCODE -ne 0) {
        Write-Host "`nFalha na autenticacao." -ForegroundColor Red
        exit 1
    }
}

# Pegar nome do usuário
$USER = & $GH_CLI api user --jq '.login' 2>$null
if (-not $USER) {
    # Se falhar, tentar de outro jeito
    $USER = & $GH_CLI config get user 2>$null
    if (-not $USER) {
        $USER = Read-Host "Digite seu nome de usuario do GitHub"
    }
}

Write-Host "✅ Autenticado como: $USER" -ForegroundColor Green
Write-Host ""

# Nome do repositório
$REPO_NAME = "vk-video-downloader"
$REPO_FULL = "$USER/$REPO_NAME"

# Verificar se repositório já existe
Write-Host "📦 Criando repositorio '$REPO_NAME' no GitHub..." -ForegroundColor Cyan
$existing = & $GH_CLI repo view $REPO_FULL --json name 2>&1
if ($LASTEXITCODE -ne 0) {
    & $GH_CLI repo create $REPO_NAME --public --description "VK Video Downloader - Colab notebook for downloading VK.com videos" --source=. --remote=origin --push
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ Repositorio criado e codigo enviado!" -ForegroundColor Green
    } else {
        Write-Host "⚠️  Erro ao criar repositorio. Tentando push manual..." -ForegroundColor Yellow
        & git remote add origin "https://github.com/$REPO_FULL.git" 2>$null
        & git branch -M master main 2>$null
        & git push -u origin main 2>&1
    }
} else {
    Write-Host "✅ Repositorio ja existe. Fazendo push..." -ForegroundColor Cyan
    & git remote add origin "https://github.com/$REPO_FULL.git" 2>$null
    & git remote set-url origin "https://github.com/$REPO_FULL.git"
    & git branch -M master main 2>$null
    & git push -u origin main 2>&1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  PRONTO! 🎉" -ForegroundColor Green
Write-Host "  Repositorio: https://github.com/$REPO_FULL" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

pause

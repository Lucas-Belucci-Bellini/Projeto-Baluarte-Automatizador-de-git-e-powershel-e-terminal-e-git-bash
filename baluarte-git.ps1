<#
    o  BALUARTE — Automatizador de Git  (versão PowerShell)

    Ferramenta interativa, por menu, para deixar o uso do Git mais fácil.
    Funciona no Windows PowerShell 5.1+ e no PowerShell 7+ (Core).
    (No Linux/macOS/Git Bash, use o baluarte-git.sh)

    Autor:   Lucas Belucci Bellini
    Licença: MIT
#>
param([string]$Path = '')

$ErrorActionPreference = 'Continue'
$Version = '1.0.0'

# ---------------------------------------------------------------------------
#  Saídas amigáveis
# ---------------------------------------------------------------------------
function Write-Ok    { param($m) Write-Host "[OK] $m" -ForegroundColor Green }
function Write-Warn2 { param($m) Write-Host "[!] $m"  -ForegroundColor Yellow }
function Write-Err   { param($m) Write-Host "[X] $m"  -ForegroundColor Red }
function Write-Info  { param($m) Write-Host ">> $m"   -ForegroundColor Cyan }

function Write-Section {
    param($title)
    Write-Host ""
    Write-Host "-- $title --" -ForegroundColor Blue
    Write-Host ""
}

# Mostra o comando (cinza) e o executa — assim você também aprende o Git.
# Observação: NÃO retorna nada para não "engolir" a saída do git no pipeline;
# o sucesso/erro é checado pelo chamador via $LASTEXITCODE.
function GitRun {
    param([Parameter(ValueFromRemainingArguments = $true)][string[]]$GitArgs)
    Write-Host ("  $ git " + ($GitArgs -join ' ')) -ForegroundColor DarkGray
    & git @GitArgs
}

function Ask {
    param([string]$Prompt, [string]$Default = '')
    $label = if ($Default) { "$Prompt [$Default]" } else { $Prompt }
    $r = Read-Host $label
    if ([string]::IsNullOrEmpty($r)) { return $Default } else { return $r }
}

function Confirm {
    param([string]$Message)
    $r = Read-Host "$Message (s/N)"
    return ($r -match '^(s|sim|y|yes)$')
}

function Wait-Menu { Read-Host "`nPressione ENTER para voltar ao menu" | Out-Null }

# ---------------------------------------------------------------------------
#  Auxiliares de Git
# ---------------------------------------------------------------------------
function Test-Git {
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Write-Err "O Git não está instalado ou não está no PATH."
        Write-Info "Instale em: https://git-scm.com/downloads"
        exit 1
    }
}

function Test-Repo {
    git rev-parse --is-inside-work-tree 2>$null | Out-Null
    return ($LASTEXITCODE -eq 0)
}

function Ensure-Repo {
    if (-not (Test-Repo)) {
        Write-Err "Esta pasta não é um repositório Git."
        Write-Info "Use a opção 9 (Conectar a um repositório) para clonar ou iniciar um."
        return $false
    }
    return $true
}

function Get-CurrentBranch {
    $b = git branch --show-current 2>$null
    if (-not $b) { $b = git rev-parse --abbrev-ref HEAD 2>$null }
    return $b
}

function Test-HasRemote   { return (@(git remote 2>$null).Count -gt 0) }
function Test-HasUpstream {
    git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>$null | Out-Null
    return ($LASTEXITCODE -eq 0)
}
function Get-ChangesCount { return @(git status --porcelain 2>$null).Count }

# ---------------------------------------------------------------------------
#  Operações
# ---------------------------------------------------------------------------
function Cmd-Status {
    if (-not (Ensure-Repo)) { return }
    Write-Section "Situação do repositório"
    $n = Get-ChangesCount
    if ($n -eq 0) { Write-Ok "Tudo limpo — nenhuma alteração pendente." }
    else { Write-Warn2 "$n arquivo(s) com alterações pendentes:" }
    GitRun status -sb
}

function Cmd-EnviarTudo {
    if (-not (Ensure-Repo)) { return }
    Write-Section "Enviar tudo para o remoto (add + commit + push)"
    GitRun add -A
    git diff --cached --quiet
    if ($LASTEXITCODE -ne 0) {
        Write-Info "Estes itens serão salvos:"
        git status -s
        $stamp = Get-Date -Format 'dd/MM/yyyy HH:mm'
        $msg = Ask 'Mensagem do commit' "Atualização via Baluarte ($stamp)"
        GitRun commit -m $msg
        if ($LASTEXITCODE -ne 0) { Write-Err "Falha ao criar o commit."; return }
        Write-Ok "Commit criado."
    } else {
        Write-Warn2 "Não há alterações novas para salvar."
    }
    if (-not (Test-HasRemote)) { Write-Warn2 "Nenhum remoto configurado. Use a opção 10 primeiro."; return }
    $branch = Get-CurrentBranch
    if (Test-HasUpstream) { GitRun push }
    else { Write-Info "Primeira publicação desta branch (origin/$branch)."; GitRun push -u origin $branch }
    if ($LASTEXITCODE -eq 0) { Write-Ok "Tudo enviado para o remoto!" } else { Write-Err "Falha no push." }
}

function Cmd-Salvar {
    if (-not (Ensure-Repo)) { return }
    Write-Section "Salvar alterações (add + commit, sem enviar)"
    GitRun add -A
    git diff --cached --quiet
    if ($LASTEXITCODE -eq 0) { Write-Warn2 "Não há alterações para salvar."; return }
    git status -s
    $stamp = Get-Date -Format 'dd/MM/yyyy HH:mm'
    $msg = Ask 'Mensagem do commit' "Commit via Baluarte ($stamp)"
    GitRun commit -m $msg
    if ($LASTEXITCODE -eq 0) { Write-Ok "Alterações salvas localmente." } else { Write-Err "Falha ao criar o commit." }
}

function Cmd-Pull {
    if (-not (Ensure-Repo)) { return }
    Write-Section "Baixar atualizações (pull)"
    if (-not (Test-HasRemote)) { Write-Warn2 "Nenhum remoto configurado."; return }
    if (Test-HasUpstream) { GitRun pull }
    else { $b = Get-CurrentBranch; Write-Info "Sem upstream — tentando origin/$b."; GitRun pull origin $b }
    if ($LASTEXITCODE -eq 0) { Write-Ok "Repositório atualizado." } else { Write-Err "Falha ao baixar atualizações." }
}

function Cmd-Branches {
    if (-not (Ensure-Repo)) { return }
    Write-Section "Branches"
    GitRun branch --all
    $alvo = Ask 'Nome da branch para trocar (ENTER para cancelar)'
    if (-not $alvo) { Write-Info 'Cancelado.'; return }
    GitRun switch $alvo
    if ($LASTEXITCODE -ne 0) { GitRun checkout $alvo }
    if ($LASTEXITCODE -eq 0) { Write-Ok "Agora você está na branch '$alvo'." } else { Write-Err "Não foi possível trocar para '$alvo'." }
}

function Cmd-NovaBranch {
    if (-not (Ensure-Repo)) { return }
    Write-Section "Criar nova branch"
    $nome = Ask 'Nome da nova branch'
    if (-not $nome) { Write-Info 'Cancelado.'; return }
    GitRun switch -c $nome
    if ($LASTEXITCODE -ne 0) { GitRun checkout -b $nome }
    if ($LASTEXITCODE -eq 0) { Write-Ok "Branch '$nome' criada e ativada." } else { Write-Err "Não foi possível criar a branch." }
}

function Cmd-Merge {
    if (-not (Ensure-Repo)) { return }
    Write-Section "Mesclar (merge) uma branch na atual"
    Write-Info "Branch atual: $(Get-CurrentBranch)"
    GitRun branch
    $origem = Ask 'Mesclar QUAL branch na atual? (ENTER para cancelar)'
    if (-not $origem) { Write-Info 'Cancelado.'; return }
    GitRun merge $origem
    if ($LASTEXITCODE -eq 0) { Write-Ok "Merge concluído." }
    else { Write-Err "Conflitos no merge. Resolva os arquivos e rode a opção 2, ou 'git merge --abort'." }
}

function Cmd-Config {
    Write-Section "Configurar nome e e-mail"
    Write-Info "Atual (global):"
    Write-Host ("   nome : " + (git config --global user.name  2>$null))
    Write-Host ("   email: " + (git config --global user.email 2>$null))
    $nome  = Ask 'Novo nome (ENTER para manter)'
    $email = Ask 'Novo e-mail (ENTER para manter)'
    if (-not $nome -and -not $email) { Write-Info 'Nada alterado.'; return }
    $escopo = '--global'
    if ((Test-Repo) -and -not (Confirm 'Aplicar globalmente (para todos os repositórios)?')) {
        $escopo = '--local'; Write-Info 'Aplicando apenas neste repositório.'
    }
    if ($nome)  { GitRun config $escopo user.name  $nome }
    if ($email) { GitRun config $escopo user.email $email }
    Write-Ok "Configuração atualizada."
}

function Cmd-Conectar {
    Write-Section "Conectar a um repositório remoto"
    Write-Host "  1) Clonar um repositório que já existe (git clone)"
    Write-Host "  2) Iniciar um repositório novo nesta pasta (git init)"
    Write-Host "  0) Cancelar"
    switch (Ask 'Escolha' '0') {
        '1' {
            $url = Ask 'URL do repositório (https ou ssh)'
            if (-not $url) { Write-Info 'Cancelado.'; return }
            $dest = Ask 'Pasta de destino (ENTER = automático)'
            if ($dest) { GitRun clone $url $dest } else { GitRun clone $url }
            if ($LASTEXITCODE -eq 0) { Write-Ok "Repositório clonado." } else { Write-Err "Falha ao clonar." }
        }
        '2' {
            GitRun init
            if (Confirm 'Conectar a um remoto agora (origin)?') {
                $url = Ask 'URL do remoto (origin)'
                if ($url) { GitRun remote add origin $url; Write-Ok "Remoto 'origin' adicionado." }
            }
            Write-Ok "Repositório iniciado nesta pasta."
        }
        default { Write-Info 'Cancelado.' }
    }
}

function Cmd-Remotos {
    if (-not (Ensure-Repo)) { return }
    Write-Section "Gerenciar remotos"
    Write-Info "Remotos atuais:"
    if (Test-HasRemote) { git remote -v } else { Write-Host '   (nenhum)' }
    Write-Host "  1) Adicionar remoto"
    Write-Host "  2) Alterar URL de um remoto"
    Write-Host "  3) Remover um remoto"
    Write-Host "  0) Voltar"
    switch (Ask 'Escolha' '0') {
        '1' { $n = Ask 'Nome' 'origin'; $u = Ask 'URL'; if ($u) { GitRun remote add $n $u; Write-Ok 'Remoto adicionado.' } }
        '2' { $n = Ask 'Nome do remoto' 'origin'; $u = Ask 'Nova URL'; if ($u) { GitRun remote set-url $n $u; Write-Ok 'URL atualizada.' } }
        '3' { $n = Ask 'Nome do remoto a remover'; if ($n) { GitRun remote remove $n; Write-Ok 'Remoto removido.' } }
        default { }
    }
}

function Cmd-Historico {
    if (-not (Ensure-Repo)) { return }
    Write-Section "Histórico de commits"
    GitRun --no-pager log --graph --oneline --decorate --all -20
}

function Cmd-Desfazer {
    if (-not (Ensure-Repo)) { return }
    Write-Section "Desfazer / descartar alterações"
    Write-Host "  1) Tirar arquivos da área de stage (manter alterações)"
    Write-Host "  2) Desfazer o último commit (manter as alterações)"
    Write-Host "  3) Descartar alterações de UM arquivo (perde o conteúdo)" -ForegroundColor Red
    Write-Host "  4) Descartar TODAS as alterações (perde tudo não commitado)" -ForegroundColor Red
    Write-Host "  0) Voltar"
    switch (Ask 'Escolha' '0') {
        '1' { GitRun restore --staged .; Write-Ok 'Stage limpo.' }
        '2' { if (Confirm 'Desfazer o último commit mantendo as alterações?') { GitRun reset --soft HEAD~1; Write-Ok 'Último commit desfeito.' } }
        '3' { $f = Ask 'Caminho do arquivo'; if ($f -and (Confirm "Descartar alterações de '$f'? Não pode ser desfeito.")) { GitRun restore $f; Write-Ok 'Arquivo restaurado.' } }
        '4' { Write-Warn2 'Isso vai apagar TODAS as alterações locais não commitadas.'
              if (Confirm 'Tem certeza ABSOLUTA?') { GitRun reset --hard; GitRun clean -fd; Write-Ok 'Repositório limpo no último commit.' } }
        default { }
    }
}

function Cmd-Stash {
    if (-not (Ensure-Repo)) { return }
    Write-Section "Guardar alterações temporariamente (stash)"
    Write-Info "Stashes guardados:"
    git stash list
    Write-Host "  1) Guardar alterações atuais"
    Write-Host "  2) Recuperar o último (pop)"
    Write-Host "  3) Descartar o último"
    Write-Host "  0) Voltar"
    switch (Ask 'Escolha' '0') {
        '1' { GitRun stash push -u; Write-Ok 'Alterações guardadas.' }
        '2' { GitRun stash pop; Write-Ok 'Alterações recuperadas.' }
        '3' { if (Confirm 'Descartar o último stash?') { GitRun stash drop; Write-Ok 'Stash descartado.' } }
        default { }
    }
}

function Cmd-Diff {
    if (-not (Ensure-Repo)) { return }
    Write-Section "Diferenças (diff)"
    Write-Info "Alterações ainda NÃO adicionadas (working tree):"
    GitRun --no-pager diff --stat
    Write-Info "Alterações JÁ em stage:"
    GitRun --no-pager diff --cached --stat
}

# Copia um texto para a área de transferência.
function Copy-Clip {
    param([string]$Text)
    if (Get-Command Set-Clipboard -ErrorAction SilentlyContinue) { $Text | Set-Clipboard; return $true }
    elseif (Get-Command clip -ErrorAction SilentlyContinue)       { $Text | clip;          return $true }
    return $false
}

function Cmd-SshGitHub {
    Write-Section "SSH & GitHub"
    Write-Host "  1) Gerar uma chave SSH (recomendado: ed25519)"
    Write-Host "  2) Mostrar / copiar minha chave pública (para colar no GitHub)"
    Write-Host "  3) Testar a conexão SSH com o GitHub"
    Write-Host "  4) Iniciar o ssh-agent e carregar minha chave"
    Write-Host "  0) Voltar"
    switch (Ask 'Escolha' '0') {
        '1' {
            if (-not (Get-Command ssh-keygen -ErrorAction SilentlyContinue)) {
                Write-Err "ssh-keygen não encontrado. Instale o OpenSSH (Recursos do Windows) ou use o Git Bash."; return
            }
            $email  = Ask 'Seu e-mail do GitHub' (git config --global user.email 2>$null)
            $sshDir = Join-Path $HOME '.ssh'
            if (-not (Test-Path $sshDir)) { New-Item -ItemType Directory -Path $sshDir | Out-Null }
            $file = Join-Path $sshDir 'id_ed25519'
            if (Test-Path $file) {
                Write-Warn2 "Já existe uma chave em $file."
                if (-not (Confirm 'Gerar uma nova mesmo assim (isso SOBRESCREVE a atual)?')) { Write-Info 'Cancelado.'; return }
            }
            & ssh-keygen -t ed25519 -C $email -f $file
            if ($LASTEXITCODE -eq 0) { Write-Ok "Chave criada. Use a opção 2 para copiar a chave pública." }
            else { Write-Err "Não foi possível gerar a chave." }
        }
        '2' {
            $pub = Get-ChildItem (Join-Path $HOME '.ssh') -Filter '*.pub' -ErrorAction SilentlyContinue | Select-Object -First 1
            if (-not $pub) { Write-Err 'Nenhuma chave pública encontrada. Gere uma com a opção 1.'; return }
            $content = (Get-Content $pub.FullName -Raw).Trim()
            Write-Info "Sua chave pública ($($pub.FullName)):"
            Write-Host ""; Write-Host $content; Write-Host ""
            if (Copy-Clip $content) { Write-Ok "Chave copiada para a área de transferência." }
            Write-Info "Cole em: GitHub -> Settings -> SSH and GPG keys -> New SSH key"
        }
        '3' {
            Write-Info "Testando conexão... (na 1a vez ele pergunta se confia no host - responda 'yes')"
            & ssh -T git@github.com
            Write-Info "Se aparecer 'successfully authenticated', está tudo certo."
        }
        '4' {
            if (-not (Get-Command ssh-add -ErrorAction SilentlyContinue)) { Write-Err 'ssh-add não encontrado (instale o OpenSSH).'; return }
            Start-Service ssh-agent -ErrorAction SilentlyContinue
            $key = Get-ChildItem (Join-Path $HOME '.ssh') -ErrorAction SilentlyContinue |
                   Where-Object { $_.Name -like 'id_*' -and $_.Name -notlike '*.pub' } | Select-Object -First 1
            if ($key) { & ssh-add $key.FullName; if ($LASTEXITCODE -eq 0) { Write-Ok 'Chave carregada no ssh-agent.' } else { Write-Err 'Falha ao carregar a chave.' } }
            else { Write-Err 'Nenhuma chave privada encontrada (gere uma na opção 1).' }
        }
        default { }
    }
}

function Cmd-Terminal {
    Write-Section "Terminal livre — rode qualquer comando"
    Write-Info "Você está no terminal embutido do Baluarte. Digite comandos normalmente"
    Write-Info "(o 'cd' continua valendo). Digite 'sair' (ou ENTER vazio) para voltar ao menu."
    Write-Host ""
    while ($true) {
        $here = Split-Path -Leaf (Get-Location)
        Write-Host "$here > " -ForegroundColor Cyan -NoNewline
        $cmd = Read-Host
        if ([string]::IsNullOrWhiteSpace($cmd) -or $cmd -in @('sair', 'exit', 'voltar', 'menu')) { break }
        if ($cmd -in @('clear', 'cls')) { Clear-Host; continue }
        try { Invoke-Expression $cmd } catch { Write-Err $_.Exception.Message }
    }
    Write-Info 'Saindo do terminal livre.'
}

# ---------------------------------------------------------------------------
#  Menu
# ---------------------------------------------------------------------------
function Show-Banner {
    Write-Host ""
    Write-Host "   o  B A L U A R T E" -ForegroundColor Magenta
    Write-Host "      Automatizador de Git  -  v$Version" -ForegroundColor Cyan
}

function Show-Context {
    if (Test-Repo) {
        $b = Get-CurrentBranch; $n = Get-ChangesCount
        $top = Split-Path -Leaf (git rev-parse --show-toplevel 2>$null)
        $estado = if ($n -gt 0) { "$n alteração(ões)" } else { "limpo" }
        Write-Host "   repo: $top  -  branch: $b  -  $estado" -ForegroundColor DarkGray
    } else {
        Write-Host "   (esta pasta ainda não é um repositório Git)" -ForegroundColor Yellow
    }
}

function Show-Menu {
    Clear-Host
    Show-Banner
    Show-Context
    Write-Host ""
    Write-Host "  ESSENCIAL" -ForegroundColor White
    Write-Host "    1) Ver situação do repositório"
    Write-Host "    2) Enviar tudo para o GitHub (add + commit + push)" -ForegroundColor Green
    Write-Host "    3) Baixar atualizações (pull)"
    Write-Host "    4) Salvar alterações (add + commit)"
    Write-Host ""
    Write-Host "  BRANCHES" -ForegroundColor White
    Write-Host "    5) Listar / trocar de branch"
    Write-Host "    6) Criar nova branch"
    Write-Host "    7) Mesclar (merge) uma branch"
    Write-Host ""
    Write-Host "  CONFIGURAÇÃO" -ForegroundColor White
    Write-Host "    8) Configurar nome e e-mail"
    Write-Host "    9) Conectar a um repositório (clone / init)"
    Write-Host "   10) Gerenciar remotos"
    Write-Host ""
    Write-Host "  AVANÇADO" -ForegroundColor White
    Write-Host "   11) Histórico de commits"
    Write-Host "   12) Desfazer / descartar alterações"
    Write-Host "   13) Guardar alterações (stash)"
    Write-Host "   14) Ver diferenças (diff)"
    Write-Host ""
    Write-Host "  SSH & TERMINAL" -ForegroundColor White
    Write-Host "   15) SSH & GitHub (gerar chave, testar conexão...)" -ForegroundColor Cyan
    Write-Host "   16) Terminal livre (rodar qualquer comando)" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "    0) Sair"
}

function Main {
    Test-Git
    if ($Path -and (Test-Path $Path)) { Set-Location $Path }
    while ($true) {
        Show-Menu
        $op = Ask 'O que deseja fazer?'
        switch ($op) {
            '1'  { Cmd-Status }
            '2'  { Cmd-EnviarTudo }
            '3'  { Cmd-Pull }
            '4'  { Cmd-Salvar }
            '5'  { Cmd-Branches }
            '6'  { Cmd-NovaBranch }
            '7'  { Cmd-Merge }
            '8'  { Cmd-Config }
            '9'  { Cmd-Conectar }
            '10' { Cmd-Remotos }
            '11' { Cmd-Historico }
            '12' { Cmd-Desfazer }
            '13' { Cmd-Stash }
            '14' { Cmd-Diff }
            '15' { Cmd-SshGitHub }
            '16' { Cmd-Terminal }
            '0'  { Write-Host "`nAté logo! o" -ForegroundColor Magenta; return }
            ''   { }
            default { Write-Err "Opção inválida: $op" }
        }
        if ($op -and $op -ne '0') { Wait-Menu }
    }
}

Main

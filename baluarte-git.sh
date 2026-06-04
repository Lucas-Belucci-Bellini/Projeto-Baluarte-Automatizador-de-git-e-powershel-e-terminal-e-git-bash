#!/usr/bin/env bash
#
#  ⬡  BALUARTE — Automatizador de Git
#
#  Ferramenta interativa, por menu, para deixar o uso do Git mais fácil.
#  Funciona em: Terminal Linux/macOS, Git Bash e WSL.
#  (No Windows com PowerShell, use o baluarte-git.ps1 / baluarte-git.bat)
#
#  Autor:   Lucas Belucci Bellini
#  Licença: MIT
#  Repo:    Projeto-Baluarte-Automatizador-de-git-e-powershel-e-terminal-e-git-bash
#
set -uo pipefail

VERSION="1.0.0"

# ----------------------------------------------------------------------------
#  Cores (com detecção de suporte do terminal)
# ----------------------------------------------------------------------------
if [ -t 1 ] && command -v tput >/dev/null 2>&1 && [ "$(tput colors 2>/dev/null || echo 0)" -ge 8 ]; then
  C_RESET="$(tput sgr0)";     C_BOLD="$(tput bold)"
  C_RED="$(tput setaf 1)";    C_GREEN="$(tput setaf 2)"
  C_YELLOW="$(tput setaf 3)"; C_BLUE="$(tput setaf 4)"
  C_MAGENTA="$(tput setaf 5)";C_CYAN="$(tput setaf 6)"
  C_GRAY="$(tput setaf 8 2>/dev/null || true)"
else
  C_RESET=""; C_BOLD=""; C_RED=""; C_GREEN=""; C_YELLOW=""
  C_BLUE=""; C_MAGENTA=""; C_CYAN=""; C_GRAY=""
fi

# ----------------------------------------------------------------------------
#  Saídas amigáveis
# ----------------------------------------------------------------------------
ok()    { printf '%s✓ %s%s\n' "$C_GREEN"  "$*" "$C_RESET"; }
warn()  { printf '%s! %s%s\n' "$C_YELLOW" "$*" "$C_RESET"; }
err()   { printf '%s✗ %s%s\n' "$C_RED"    "$*" "$C_RESET"; }
info()  { printf '%s» %s%s\n' "$C_CYAN"   "$*" "$C_RESET"; }

header() {
  printf '\n%s%s── %s ──%s\n\n' "$C_BOLD" "$C_BLUE" "$*" "$C_RESET"
}

# Mostra o comando (em cinza) e executa — assim você também aprende o Git.
run() {
  printf '%s  $ %s%s\n' "$C_GRAY" "$*" "$C_RESET"
  "$@"
}

ask() { # ask "Pergunta" "padrão"  -> ecoa a resposta
  local prompt="$1" default="${2:-}" reply
  if [ -n "$default" ]; then
    printf '%s%s%s [%s]: ' "$C_BOLD" "$prompt" "$C_RESET" "$default" >&2
  else
    printf '%s%s%s: ' "$C_BOLD" "$prompt" "$C_RESET" >&2
  fi
  read -r reply || true
  printf '%s' "${reply:-$default}"
}

confirm() { # confirm "Mensagem"  -> retorna 0 se o usuário confirmar
  local reply
  printf '%s%s (s/N): %s' "$C_YELLOW" "$1" "$C_RESET" >&2
  read -r reply || true
  case "${reply,,}" in s|sim|y|yes) return 0 ;; *) return 1 ;; esac
}

pause() {
  printf '\n%sPressione ENTER para voltar ao menu...%s' "$C_GRAY" "$C_RESET"
  read -r _ || true
}

clear_screen() { [ -t 1 ] && clear 2>/dev/null || true; }

# ----------------------------------------------------------------------------
#  Auxiliares de Git
# ----------------------------------------------------------------------------
in_repo()       { git rev-parse --is-inside-work-tree >/dev/null 2>&1; }
current_branch(){ git branch --show-current 2>/dev/null || git rev-parse --abbrev-ref HEAD 2>/dev/null; }
has_remote()    { [ -n "$(git remote 2>/dev/null)" ]; }
has_upstream()  { git rev-parse --abbrev-ref --symbolic-full-name '@{u}' >/dev/null 2>&1; }
changes_count() { git status --porcelain 2>/dev/null | grep -c . || true; }

ensure_git() {
  if ! command -v git >/dev/null 2>&1; then
    err "O Git não está instalado ou não está no PATH."
    info "Instale em: https://git-scm.com/downloads"
    exit 1
  fi
}

ensure_repo() {
  if ! in_repo; then
    err "Esta pasta não é um repositório Git."
    info "Use a opção 9 (Conectar a um repositório remoto) para clonar ou iniciar um."
    return 1
  fi
}

# ----------------------------------------------------------------------------
#  Operações
# ----------------------------------------------------------------------------
cmd_status() {
  ensure_repo || return
  header "Situação do repositório"
  local n; n="$(changes_count)"
  if [ "${n:-0}" -eq 0 ]; then
    ok "Tudo limpo — nenhuma alteração pendente."
  else
    warn "$n arquivo(s) com alterações pendentes:"
  fi
  run git -c color.status=always status -sb
}

cmd_enviar_tudo() {
  ensure_repo || return
  header "Enviar tudo para o remoto (add + commit + push)"
  run git add -A
  if git diff --cached --quiet; then
    warn "Não há alterações novas para salvar."
  else
    echo; info "Estes itens serão salvos:"
    git -c color.status=always status -s
    echo
    local msg; msg="$(ask 'Mensagem do commit' "Atualização via Baluarte ($(date '+%d/%m/%Y %H:%M'))")"
    if run git commit -m "$msg"; then ok "Commit criado."; else err "Falha ao criar o commit."; return; fi
  fi

  if ! has_remote; then
    warn "Nenhum remoto configurado. Use a opção 10 (Gerenciar remotos) primeiro."
    return
  fi
  local branch; branch="$(current_branch)"
  if has_upstream; then
    if run git push; then ok "Tudo enviado para o remoto!"; else err "Falha no push."; fi
  else
    info "Primeira publicação desta branch — configurando o upstream (origin/$branch)."
    if run git push -u origin "$branch"; then ok "Tudo enviado para o remoto!"; else err "Falha no push."; fi
  fi
}

cmd_salvar() {
  ensure_repo || return
  header "Salvar alterações (add + commit, sem enviar)"
  run git add -A
  if git diff --cached --quiet; then warn "Não há alterações para salvar."; return; fi
  git -c color.status=always status -s; echo
  local msg; msg="$(ask 'Mensagem do commit' "Commit via Baluarte ($(date '+%d/%m/%Y %H:%M'))")"
  if run git commit -m "$msg"; then ok "Alterações salvas localmente."; else err "Falha ao criar o commit."; fi
}

cmd_pull() {
  ensure_repo || return
  header "Baixar atualizações (pull)"
  if ! has_remote; then warn "Nenhum remoto configurado."; return; fi
  if has_upstream; then
    if run git pull; then ok "Repositório atualizado."; else err "Falha ao baixar atualizações."; fi
  else
    local branch; branch="$(current_branch)"
    info "Sem upstream — tentando origin/$branch."
    run git pull origin "$branch" && ok "Repositório atualizado." || err "Falha ao baixar atualizações."
  fi
}

cmd_branches() {
  ensure_repo || return
  header "Branches"
  run git branch --all --color=always
  echo
  local alvo; alvo="$(ask 'Nome da branch para trocar (ENTER para cancelar)' '')"
  [ -z "$alvo" ] && { info 'Cancelado.'; return; }
  if run git switch "$alvo" 2>/dev/null || run git checkout "$alvo"; then
    ok "Agora você está na branch '$alvo'."
  else
    err "Não foi possível trocar para '$alvo'."
  fi
}

cmd_nova_branch() {
  ensure_repo || return
  header "Criar nova branch"
  local nome; nome="$(ask 'Nome da nova branch' '')"
  [ -z "$nome" ] && { info 'Cancelado.'; return; }
  if run git switch -c "$nome" 2>/dev/null || run git checkout -b "$nome"; then
    ok "Branch '$nome' criada e ativada."
  else
    err "Não foi possível criar a branch."
  fi
}

cmd_merge() {
  ensure_repo || return
  header "Mesclar (merge) uma branch na atual"
  info "Branch atual: $(current_branch)"
  run git branch --color=always; echo
  local origem; origem="$(ask 'Mesclar QUAL branch na atual? (ENTER para cancelar)' '')"
  [ -z "$origem" ] && { info 'Cancelado.'; return; }
  if run git merge "$origem"; then ok "Merge concluído."; else
    err "Conflitos no merge. Resolva os arquivos e rode a opção 2, ou 'git merge --abort'."
  fi
}

cmd_config() {
  header "Configurar nome e e-mail"
  info "Atual (global):"
  printf '   nome : %s\n' "$(git config --global user.name  2>/dev/null || echo '(vazio)')"
  printf '   email: %s\n' "$(git config --global user.email 2>/dev/null || echo '(vazio)')"
  echo
  local nome email escopo
  nome="$(ask 'Novo nome (ENTER para manter)' '')"
  email="$(ask 'Novo e-mail (ENTER para manter)' '')"
  [ -z "$nome" ] && [ -z "$email" ] && { info 'Nada alterado.'; return; }
  escopo='--global'
  if in_repo && ! confirm 'Aplicar globalmente (para todos os repositórios)?'; then
    escopo='--local'; info 'Aplicando apenas neste repositório.'
  fi
  [ -n "$nome" ]  && run git config "$escopo" user.name  "$nome"
  [ -n "$email" ] && run git config "$escopo" user.email "$email"
  ok "Configuração atualizada."
}

cmd_conectar() {
  header "Conectar a um repositório remoto"
  echo "  1) Clonar um repositório que já existe (git clone)"
  echo "  2) Iniciar um repositório novo nesta pasta (git init)"
  echo "  0) Cancelar"
  local op; op="$(ask 'Escolha' '0')"
  case "$op" in
    1)
      local url dest; url="$(ask 'URL do repositório (https ou ssh)' '')"
      [ -z "$url" ] && { info 'Cancelado.'; return; }
      dest="$(ask 'Pasta de destino (ENTER = automático)' '')"
      if run git clone "$url" ${dest:+"$dest"}; then ok "Repositório clonado."; else err "Falha ao clonar."; fi
      ;;
    2)
      run git init
      if confirm 'Conectar a um remoto agora (origin)?'; then
        local url; url="$(ask 'URL do remoto (origin)' '')"
        [ -n "$url" ] && run git remote add origin "$url" && ok "Remoto 'origin' adicionado."
      fi
      ok "Repositório iniciado nesta pasta."
      ;;
    *) info 'Cancelado.' ;;
  esac
}

cmd_remotos() {
  ensure_repo || return
  header "Gerenciar remotos"
  info "Remotos atuais:"
  if has_remote; then run git remote -v; else echo '   (nenhum)'; fi
  echo
  echo "  1) Adicionar remoto"
  echo "  2) Alterar URL de um remoto"
  echo "  3) Remover um remoto"
  echo "  0) Voltar"
  local op; op="$(ask 'Escolha' '0')"
  case "$op" in
    1) local n u; n="$(ask 'Nome' 'origin')"; u="$(ask 'URL' '')"
       [ -n "$u" ] && run git remote add "$n" "$u" && ok 'Remoto adicionado.' ;;
    2) local n u; n="$(ask 'Nome do remoto' 'origin')"; u="$(ask 'Nova URL' '')"
       [ -n "$u" ] && run git remote set-url "$n" "$u" && ok 'URL atualizada.' ;;
    3) local n; n="$(ask 'Nome do remoto a remover' '')"
       [ -n "$n" ] && run git remote remove "$n" && ok 'Remoto removido.' ;;
    *) : ;;
  esac
}

cmd_historico() {
  ensure_repo || return
  header "Histórico de commits"
  run git --no-pager log --graph --oneline --decorate --all -20 --color=always
}

cmd_desfazer() {
  ensure_repo || return
  header "Desfazer / descartar alterações"
  echo "  1) Tirar arquivos da área de stage (manter alterações)"
  echo "  2) Desfazer o último commit (manter as alterações)"
  echo "  3) Descartar alterações de UM arquivo  ${C_RED}(perde o conteúdo)${C_RESET}"
  echo "  4) Descartar TODAS as alterações       ${C_RED}(perde tudo que não foi commitado)${C_RESET}"
  echo "  0) Voltar"
  local op; op="$(ask 'Escolha' '0')"
  case "$op" in
    1) run git restore --staged . 2>/dev/null || run git reset; ok 'Stage limpo.' ;;
    2) confirm 'Desfazer o último commit mantendo as alterações?' \
         && run git reset --soft HEAD~1 && ok 'Último commit desfeito (alterações preservadas).' ;;
    3) local f; f="$(ask 'Caminho do arquivo' '')"
       [ -z "$f" ] && return
       confirm "Descartar alterações de '$f'? Isso NÃO pode ser desfeito." \
         && { run git restore "$f" 2>/dev/null || run git checkout -- "$f"; ok 'Arquivo restaurado.'; } ;;
    4) warn 'Isso vai apagar TODAS as alterações locais não commitadas.'
       confirm 'Tem certeza ABSOLUTA?' \
         && { run git reset --hard && run git clean -fd; ok 'Repositório limpo no último commit.'; } ;;
    *) : ;;
  esac
}

cmd_stash() {
  ensure_repo || return
  header "Guardar alterações temporariamente (stash)"
  info "Stashes guardados:"
  run git stash list || true
  echo
  echo "  1) Guardar alterações atuais"
  echo "  2) Recuperar o último (pop)"
  echo "  3) Descartar o último"
  echo "  0) Voltar"
  local op; op="$(ask 'Escolha' '0')"
  case "$op" in
    1) run git stash push -u && ok 'Alterações guardadas.' ;;
    2) run git stash pop && ok 'Alterações recuperadas.' ;;
    3) confirm 'Descartar o último stash?' && run git stash drop && ok 'Stash descartado.' ;;
    *) : ;;
  esac
}

cmd_diff() {
  ensure_repo || return
  header "Diferenças (diff)"
  info "Alterações ainda NÃO adicionadas (working tree):"
  run git --no-pager diff --color=always --stat
  echo
  info "Alterações JÁ em stage:"
  run git --no-pager diff --cached --color=always --stat
}

# Copia um texto para a área de transferência (Windows/macOS/Linux).
copy_clip() {
  if   command -v clip    >/dev/null 2>&1; then printf '%s' "$1" | clip;                       return 0
  elif command -v pbcopy  >/dev/null 2>&1; then printf '%s' "$1" | pbcopy;                     return 0
  elif command -v xclip   >/dev/null 2>&1; then printf '%s' "$1" | xclip -selection clipboard; return 0
  elif command -v xsel    >/dev/null 2>&1; then printf '%s' "$1" | xsel --clipboard --input;   return 0
  elif command -v wl-copy >/dev/null 2>&1; then printf '%s' "$1" | wl-copy;                    return 0
  fi
  return 1
}

cmd_ssh_github() {
  header "SSH & GitHub"
  echo "  1) Gerar uma chave SSH (recomendado: ed25519)"
  echo "  2) Mostrar / copiar minha chave pública (para colar no GitHub)"
  echo "  3) Testar a conexão SSH com o GitHub"
  echo "  4) Iniciar o ssh-agent e carregar minha chave"
  echo "  0) Voltar"
  local op; op="$(ask 'Escolha' '0')"
  case "$op" in
    1)
      local email file
      email="$(ask 'Seu e-mail do GitHub' "$(git config --global user.email 2>/dev/null)")"
      file="$HOME/.ssh/id_ed25519"
      mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh" 2>/dev/null
      if [ -f "$file" ]; then
        warn "Já existe uma chave em $file."
        confirm 'Gerar uma nova mesmo assim (isso SOBRESCREVE a atual)?' || { info 'Cancelado.'; return; }
      fi
      if ! command -v ssh-keygen >/dev/null 2>&1; then
        err "ssh-keygen não encontrado. Instale o OpenSSH (no Windows vem com o Git Bash)."
        return
      fi
      if run ssh-keygen -t ed25519 -C "$email" -f "$file"; then
        ok "Chave criada. Use a opção 2 para copiar a chave pública e colá-la no GitHub."
      else
        err "Não foi possível gerar a chave."
      fi
      ;;
    2)
      local pub; pub="$(ls "$HOME"/.ssh/*.pub 2>/dev/null | head -1)"
      [ -z "$pub" ] && { err 'Nenhuma chave pública encontrada. Gere uma com a opção 1.'; return; }
      info "Sua chave pública ($pub):"
      echo; printf '%s\n' "$(cat "$pub")"; echo
      if copy_clip "$(cat "$pub")"; then ok "Chave copiada para a área de transferência."; fi
      info "Cole em: GitHub → Settings → SSH and GPG keys → New SSH key"
      ;;
    3)
      info "Testando conexão... (na 1ª vez ele pergunta se confia no host — responda 'yes')"
      run ssh -T git@github.com
      info "Se aparecer \"successfully authenticated\", está tudo certo (o 'shell access' é normal)."
      ;;
    4)
      eval "$(ssh-agent -s)" >/dev/null 2>&1
      local key; key="$(ls "$HOME"/.ssh/id_* 2>/dev/null | grep -v '\.pub$' | head -1)"
      if [ -n "$key" ]; then run ssh-add "$key" && ok 'Chave carregada no ssh-agent.'; else err 'Nenhuma chave privada encontrada (gere uma na opção 1).'; fi
      ;;
    *) : ;;
  esac
}

cmd_terminal() {
  header "Terminal livre — rode qualquer comando"
  info "Você está no terminal embutido do Baluarte. Os comandos rodam nesta mesma sessão"
  info "(o 'cd' continua valendo). Digite 'sair' (ou ENTER vazio) para voltar ao menu."
  echo
  local cmd
  while true; do
    printf '%s%s%s %s❯%s ' "$C_CYAN" "$(basename "$(pwd)")" "$C_RESET" "$C_GREEN" "$C_RESET"
    IFS= read -r cmd || break
    case "$cmd" in
      ""|sair|exit|voltar|menu) break ;;
      clear|cls) clear_screen ;;
      *) eval "$cmd" ;;
    esac
  done
  info 'Saindo do terminal livre.'
}

# ----------------------------------------------------------------------------
#  Menu
# ----------------------------------------------------------------------------
banner() {
  printf '%s%s\n' "$C_BOLD" "$C_MAGENTA"
  printf '   ⬡  B A L U A R T E\n'
  printf '%s      Automatizador de Git  ·  v%s%s\n' "$C_CYAN" "$VERSION" "$C_RESET"
}

context_line() {
  if in_repo; then
    local b n; b="$(current_branch)"; n="$(changes_count)"
    printf '%s   repo: %s%s' "$C_GRAY" "$(basename "$(git rev-parse --show-toplevel 2>/dev/null)")" "$C_RESET"
    printf '%s  ·  branch: %s%s%s' "$C_GRAY" "$C_GREEN" "$b" "$C_RESET"
    if [ "${n:-0}" -gt 0 ]; then
      printf '%s  ·  %s%s alteração(ões)%s\n' "$C_GRAY" "$C_YELLOW" "$n" "$C_RESET"
    else
      printf '%s  ·  %slimpo%s\n' "$C_GRAY" "$C_GREEN" "$C_RESET"
    fi
  else
    printf '%s   (esta pasta ainda não é um repositório Git)%s\n' "$C_YELLOW" "$C_RESET"
  fi
}

menu() {
  clear_screen
  banner
  context_line
  cat <<EOF

  ${C_BOLD}ESSENCIAL${C_RESET}
    1) Ver situação do repositório
    2) ${C_GREEN}Enviar tudo para o GitHub${C_RESET} (add + commit + push)
    3) Baixar atualizações (pull)
    4) Salvar alterações (add + commit)

  ${C_BOLD}BRANCHES${C_RESET}
    5) Listar / trocar de branch
    6) Criar nova branch
    7) Mesclar (merge) uma branch

  ${C_BOLD}CONFIGURAÇÃO${C_RESET}
    8) Configurar nome e e-mail
    9) Conectar a um repositório (clone / init)
   10) Gerenciar remotos

  ${C_BOLD}AVANÇADO${C_RESET}
   11) Histórico de commits
   12) Desfazer / descartar alterações
   13) Guardar alterações (stash)
   14) Ver diferenças (diff)

  ${C_BOLD}SSH & TERMINAL${C_RESET}
   15) ${C_CYAN}SSH & GitHub${C_RESET} (gerar chave, testar conexão...)
   16) ${C_CYAN}Terminal livre${C_RESET} (rodar qualquer comando)

    0) Sair
EOF
}

main() {
  ensure_git
  # Permite passar uma pasta como argumento: ./baluarte-git.sh /caminho/do/repo
  if [ "${1:-}" != "" ] && [ -d "$1" ]; then cd "$1" || true; fi

  while true; do
    menu
    op="$(ask 'O que deseja fazer?' '')"
    case "$op" in
      1)  cmd_status ;;
      2)  cmd_enviar_tudo ;;
      3)  cmd_pull ;;
      4)  cmd_salvar ;;
      5)  cmd_branches ;;
      6)  cmd_nova_branch ;;
      7)  cmd_merge ;;
      8)  cmd_config ;;
      9)  cmd_conectar ;;
      10) cmd_remotos ;;
      11) cmd_historico ;;
      12) cmd_desfazer ;;
      13) cmd_stash ;;
      14) cmd_diff ;;
      15) cmd_ssh_github ;;
      16) cmd_terminal ;;
      0|q|sair|exit) printf '\n%sAté logo! ⬡%s\n' "$C_MAGENTA" "$C_RESET"; exit 0 ;;
      "") : ;;
      *)  err "Opção inválida: $op" ;;
    esac
    [ -n "$op" ] && [ "$op" != "0" ] && pause
  done
}

main "$@"

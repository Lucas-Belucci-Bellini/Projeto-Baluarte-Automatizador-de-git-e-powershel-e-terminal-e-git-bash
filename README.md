<div align="center">

# ⬡ Project Baluarte · DevFlow

**Git, PowerShell & Terminal Automator** — open source.

Um app de menu que deixa o Git **fácil** e ainda **segura o terminal inteiro**
para você fazer qualquer coisa, sem decorar comando nenhum.

[🇧🇷 Português](#-português) · [🇺🇸 English](#-english) · `v1.0.0` · MIT License

</div>

---

## 🇧🇷 Português

### O que é

**Project Baluarte · DevFlow** é uma ferramenta open source, controlada por
**menu**, que automatiza as tarefas do dia a dia com Git e te dá um **terminal
embutido** para rodar qualquer comando. A ideia é simples: você executa **um app**,
escolhe um número no menu e pronto — sem precisar decorar comandos de Git.

Ele roda nos três ambientes que você já usa:

| Ambiente | Arquivo |
|---|---|
| **Windows** (duplo-clique) | `baluarte-git.bat` |
| **Windows PowerShell / PowerShell 7+** | `baluarte-git.ps1` |
| **Git Bash · Terminal Linux · macOS · WSL** | `baluarte-git.sh` |

### Como funciona

- O app mostra um **menu numerado**. Você digita o número da ação e ele executa
  o comando de Git por baixo dos panos.
- **Cada comando aparece em cinza antes de rodar** (ex.: `$ git push -u origin main`),
  então você também **aprende Git** enquanto usa.
- Existem duas versões com **os mesmos recursos**: uma em **Bash** (`.sh`) e uma em
  **PowerShell** (`.ps1`). O `.bat` é só um atalho de duplo-clique que chama o `.ps1`.
- Ações perigosas (descartar tudo, sobrescrever chave) **sempre pedem confirmação**.

### Como rodar

**Windows (mais fácil):** dê **duplo-clique** em `baluarte-git.bat`.

**Windows pelo PowerShell:**
```powershell
.\baluarte-git.ps1
```
> Se o Windows bloquear scripts, rode uma vez:
> `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` (o `.bat` já contorna isso sozinho).

**Git Bash, Linux, macOS ou WSL:**
```bash
chmod +x baluarte-git.sh   # só na primeira vez
./baluarte-git.sh
```

> Pré-requisito: ter o **Git** instalado → https://git-scm.com/downloads

### O que dá pra fazer (menu)

**Essencial**
1. Ver a situação do repositório (`status`)
2. **Enviar tudo para o GitHub** — `add` + `commit` + `push` num passo só
3. Baixar atualizações (`pull`)
4. Salvar alterações (`add` + `commit`)

**Branches**
5. Listar / trocar de branch
6. Criar nova branch
7. Mesclar (`merge`) uma branch

**Configuração**
8. Configurar nome e e-mail
9. Conectar a um repositório (`clone` ou `init`)
10. Gerenciar remotos

**Avançado**
11. Histórico de commits (`log` em grafo)
12. Desfazer / descartar alterações
13. Guardar alterações (`stash`)
14. Ver diferenças (`diff`)

**SSH & Terminal**
15. **SSH & GitHub** — gerar chave SSH, mostrar/copiar a chave pública,
    testar a conexão e carregar a chave no `ssh-agent`
16. **Terminal livre** — rode **qualquer comando** sem sair do app

### Exemplo de uso real

Esta ferramenta foi pensada para dar conta até de trabalhos colaborativos, como
uma atividade de **Git em grupo com autenticação por SSH**:

1. Opção **8** → configure nome e e-mail.
2. Opção **15 → 1** → gere sua chave SSH; **15 → 2** → copie a chave pública e cole no
   GitHub (*Settings → SSH and GPG keys*); **15 → 3** → teste a conexão.
3. Opção **9** → clone o repositório do grupo via SSH.
4. Antes de editar, opção **3** (`pull`). Depois de editar, opção **2** (envia tudo).
5. Precisa de algo fora do menu? Opção **16** (terminal livre).

### Fluxo de branches do projeto (regra de ouro)

Para conseguir **voltar atrás a qualquer momento**, o projeto segue um fluxo simples:

> **`main` é a versão estável. Cada novidade nasce na sua própria branch e só entra
> no `main` por um Pull Request.**

```
main ─────●────────────────●───────────────▶  (sempre estável)
           \              /
            ●──●──●──────/   feature/minha-novidade  →  PR  →  merge no main
```

Assim, todo histórico fica registrado e você pode reverter qualquer mudança.
Detalhes em [CONTRIBUTING.md](CONTRIBUTING.md).

### Open source

Projeto **open source** sob a licença **MIT** — use, modifique e compartilhe à
vontade. Contribuições são bem-vindas (veja o [CONTRIBUTING.md](CONTRIBUTING.md)).

---

## 🇺🇸 English

### What it is

**Project Baluarte · DevFlow** is an open source, **menu-driven** tool that
automates everyday Git tasks and gives you a **built-in terminal** to run any
command. The idea is simple: you launch **one app**, pick a number from the menu,
and you're done — no need to memorize Git commands.

It runs in the three environments you already use:

| Environment | File |
|---|---|
| **Windows** (double-click) | `baluarte-git.bat` |
| **Windows PowerShell / PowerShell 7+** | `baluarte-git.ps1` |
| **Git Bash · Linux Terminal · macOS · WSL** | `baluarte-git.sh` |

### How it works

- The app shows a **numbered menu**. You type the number of an action and it runs
  the underlying Git command for you.
- **Every command is printed in gray before running** (e.g. `$ git push -u origin main`),
  so you also **learn Git** as you go.
- There are two versions with **identical features**: one in **Bash** (`.sh`) and one
  in **PowerShell** (`.ps1`). The `.bat` is just a double-click shortcut that calls the `.ps1`.
- Destructive actions (discard everything, overwrite a key) **always ask for confirmation**.

### How to run

**Windows (easiest):** **double-click** `baluarte-git.bat`.

**Windows via PowerShell:**
```powershell
.\baluarte-git.ps1
```
> If Windows blocks scripts, run once:
> `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` (the `.bat` already bypasses this for you).

**Git Bash, Linux, macOS or WSL:**
```bash
chmod +x baluarte-git.sh   # first time only
./baluarte-git.sh
```

> Requirement: have **Git** installed → https://git-scm.com/downloads

### What you can do (menu)

**Essentials**
1. Show repository status (`status`)
2. **Push everything to GitHub** — `add` + `commit` + `push` in one step
3. Pull updates (`pull`)
4. Save changes (`add` + `commit`)

**Branches**
5. List / switch branch
6. Create new branch
7. Merge a branch

**Configuration**
8. Set name and e-mail
9. Connect to a repository (`clone` or `init`)
10. Manage remotes

**Advanced**
11. Commit history (graph `log`)
12. Undo / discard changes
13. Stash changes
14. Show differences (`diff`)

**SSH & Terminal**
15. **SSH & GitHub** — generate an SSH key, show/copy the public key,
    test the connection and load the key into `ssh-agent`
16. **Free terminal** — run **any command** without leaving the app

### Real-world example

This tool is built to handle even collaborative coursework, like a **group Git
assignment using SSH authentication**:

1. Option **8** → set your name and e-mail.
2. Option **15 → 1** → generate your SSH key; **15 → 2** → copy the public key and paste it
   on GitHub (*Settings → SSH and GPG keys*); **15 → 3** → test the connection.
3. Option **9** → clone the group's repository over SSH.
4. Before editing, option **3** (`pull`). After editing, option **2** (push everything).
5. Need something outside the menu? Option **16** (free terminal).

### Project branching flow (golden rule)

To be able to **roll back at any time**, the project follows a simple flow:

> **`main` is the stable version. Every new piece of work is born on its own branch
> and only reaches `main` through a Pull Request.**

```
main ─────●────────────────●───────────────▶  (always stable)
           \              /
            ●──●──●──────/   feature/my-change  →  PR  →  merge into main
```

This keeps the full history recorded so you can revert any change.
See [CONTRIBUTING.md](CONTRIBUTING.md) for details.

### Open source

This is **open source** software under the **MIT** license — use, modify and share
freely. Contributions are welcome (see [CONTRIBUTING.md](CONTRIBUTING.md)).

---

<div align="center">
Feito com ⬡ por <b>Lucas Belucci Bellini</b> · <i>Project Baluarte</i>
</div>

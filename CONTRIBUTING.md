# Contribuindo · Contributing

## 🇧🇷 Português

### Regra de ouro do fluxo de branches

O `main` é **sempre a versão estável**. Nada é commitado direto nele.
**Cada mudança (cada "código") nasce na sua própria branch e só entra no `main`
por um Pull Request.** Isso garante que você consegue **voltar atrás a qualquer
momento**, porque todo o histórico fica preservado.

### Passo a passo

1. Atualize o `main`:
   ```bash
   git switch main
   git pull origin main
   ```
2. Crie uma branch para a sua mudança (um nome curto e descritivo):
   ```bash
   git switch -c feature/minha-novidade
   ```
3. Faça o trabalho e salve em commits pequenos e claros
   (ou use a opção **4** / **2** do app).
4. Envie a branch:
   ```bash
   git push -u origin feature/minha-novidade
   ```
5. Abra um **Pull Request** da sua branch para o `main` no GitHub.
6. Depois de revisado, faça o **merge no `main`**. Pronto — a novidade entrou e o
   histórico permite reverter quando quiser.

> Dica: o próprio app ajuda — opção **6** cria branch, **2** envia tudo, **7** faz merge.

### Padrão de nomes de branch (sugestão)

- `feature/...` — algo novo
- `fix/...` — correção de bug
- `docs/...` — documentação

---

## 🇺🇸 English

### Golden rule of the branching flow

`main` is **always the stable version**. Nothing is committed directly to it.
**Every change (every "piece of code") is born on its own branch and only reaches
`main` through a Pull Request.** This guarantees you can **roll back at any time**,
because the full history is preserved.

### Step by step

1. Update `main`:
   ```bash
   git switch main
   git pull origin main
   ```
2. Create a branch for your change (a short, descriptive name):
   ```bash
   git switch -c feature/my-change
   ```
3. Do the work and save it in small, clear commits
   (or use option **4** / **2** in the app).
4. Push the branch:
   ```bash
   git push -u origin feature/my-change
   ```
5. Open a **Pull Request** from your branch into `main` on GitHub.
6. After review, **merge into `main`**. Done — the change is in and the history
   lets you revert whenever you want.

> Tip: the app helps — option **6** creates a branch, **2** pushes everything, **7** merges.

### Branch naming convention (suggestion)

- `feature/...` — something new
- `fix/...` — bug fix
- `docs/...` — documentation

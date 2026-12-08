# VSRustium para Windows + Claude Code (vsrustium1_0)

Fork do [VSRustium](https://github.com/rokartur/vsrustium) (VS Code 1.148.0 reescrito em Rust, Apache-2.0) com o
que faltava para gerar e rodar a versao Windows, e o Claude Code instalado junto.

## Como abrir
1. Extraia o zip numa pasta sem espacos no caminho, por exemplo `C:\dev\vsrustium`.
2. Dois cliques em `iniciar.bat`.
   - Primeira vez: instala Git, Rust, Node, jq, Python, Bun 1.4.5, Visual Studio Build Tools (C++) e o Claude Code
     de terminal pelo winget, baixa o VS Code 1.148.0, compila tudo e instala a extensao do Claude Code
     (`Anthropic.claude-code`, do Open VSX). Leva de 40 a 90 minutos e uns 25 GB.
   - Proximas vezes: abre direto.
   - `iniciar.bat recompilar` refaz a compilacao (depois de mudar o codigo).
3. No VSRustium, clique no icone do Claude (barra lateral) e entre com sua conta Claude (Pro, Max, Team ou Enterprise).

## Outra forma: compilar no GitHub (sem usar o seu PC)
Faca um fork no GitHub, envie esta pasta e rode *Actions > Windows release > Run workflow*.
Sai um `VSRustium-<versao>-win32-x64.zip` pronto nos artefatos, e o passo "Smoke test and Claude Code" mostra se o
CLI abre e instala o Claude Code.

## O que mudou em relacao ao original
- `port/tools/package-windows` (novo): monta a pasta e o zip do Windows (`vsrustium.exe`, `bun.exe`,
  `bin\vsrustium.cmd`, `resources\app`). Era o item "package-windows" em aberto no ledger (M24).
- `port/tools/app-files.ts`: caminhos com `\` e links do pnpm copiados em vez de symlink no Windows.
- `native/crates/exthost/src/lib.rs`: procura `bun.exe` ao lado do executavel no Windows (antes procurava `bun`).
- `.github/workflows/windows-release.yml` (novo), `iniciar.bat` e `windows/compilar.sh` (novos).

## Limites conhecidos
- O proprio autor marca o Windows como em andamento (1 de 35 itens) e os testes do Windows ainda falham la.
  Esta versao gera o pacote; partes do app no Windows podem falhar e precisam ser corrigidas rodando.
- Nada aqui foi executado no Windows ainda: o ambiente onde foi feito e Linux, sem acesso aos downloads da Microsoft.
- Sem instalador e sem atualizacao automatica no Windows por enquanto; o zip/pasta `dist` e o app.
- A extensao do Claude Code nao e redistribuida no pacote (licenca da Anthropic): ela e baixada do Open VSX.

## Problemas comuns
- "winget nao encontrado": instale o App Installer pela Microsoft Store.
- Falhou logo apos instalar uma ferramenta: feche a janela e rode o `iniciar.bat` de novo (PATH novo).
- Erro de caminho longo: o script liga `core.longpaths` no Git; use pasta curta, como `C:\dev\vsrustium`.

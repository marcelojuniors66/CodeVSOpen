#!/usr/bin/env bash
# Compila o VSRustium para Windows no PC do usuario e instala o Claude Code nele. Chamado pelo iniciar.bat, no Git Bash.
# Faz o mesmo que .github/actions/setup + .github/workflows/windows-release.yml, com as mesmas versoes:
# Zig 0.17.1, Bun 1.4.5, VS Code 1.148.0, pnpm 12.16.0, Rust do native/rust-toolchain.toml.
# Cada etapa pula se ja foi feita; apagar a pasta .ferramentas ou upstream refaz a etapa.
set -euo pipefail
cd "$(dirname "$0")/.."
root=$(pwd)
tools="$root/.ferramentas"
mkdir -p "$tools"
log() { printf '\n==== %s ====\n' "$*"; }

arch=x64
if [[ "${PROCESSOR_ARCHITECTURE:-}" == ARM64 ]]; then arch=arm64; fi

log "1/7 Zig 0.17.1"
zigdir="$tools/zig-0.17.1"
if [[ ! -f "$zigdir/zig.exe" ]]; then
  case $arch in
    x64) zig=zig-x86_64-windows-0.17.1 sha=b03f477a1943673e02aca0f570e8030dffd536ce1f45cbc4d3326ec31159562e ;;
    arm64) zig=zig-aarch64-windows-0.17.1 sha=4789895bdb1e312a2ea73b2a7c0a0cc8d2ab62ba6976e834a7c54cf443377c15 ;;
  esac
  curl -fsSL -o "$tools/$zig.zip" "https://ziglang.org/download/0.17.1/$zig.zip"
  echo "$sha  $tools/$zig.zip" | sha256sum -c -
  unzip -q "$tools/$zig.zip" -d "$tools"
  mv "$tools/$zig" "$zigdir"
  rm -f "$tools/$zig.zip"
fi
export PATH="$zigdir:$PATH"
zig version

log "2/7 Bun 1.4.5 e Rust"
bun --version | grep -qx "1.4.5"
rustup show active-toolchain >/dev/null 2>&1 || true
(cd native && rustup toolchain install "$(sed -n 's/^channel = "\(.*\)"/\1/p' rust-toolchain.toml)" --profile minimal -c rustfmt,clippy)

log "3/7 VS Code 1.148.0 (so na primeira vez, 20 a 40 min)"
git config --global core.longpaths true
if [[ ! -f upstream/.vsrustium-pronto ]]; then
  rm -rf upstream
  git -c core.autocrlf=false clone --branch 1.148.0 --depth 1 https://github.com/microsoft/vscode upstream
  port/tools/fetch-builtin-extensions
  (cd upstream && VSCODE_SKIP_NODE_VERSION_CHECK=1 npx -y pnpm@12.16.0 install && npx -y pnpm@12.16.0 run compile)
  touch upstream/.vsrustium-pronto
fi

log "4/7 Extension host"
bun port/tools/build-exthost

log "5/7 App em Rust (primeira vez 15 a 30 min)"
(cd native && cargo build --release -p app --locked)

log "6/7 Pacote"
# app-files.ts grava o commit no product.json: uma pasta vinda de zip, sem .git, ganha um repositorio local.
if [[ ! -d .git ]]; then
  git init -q && git add -A && git -c user.name=local -c user.email=local@localhost commit -qm "build local"
fi
bun port/tools/package-windows
rm -rf dist
mkdir -p dist
cp -r "native/target/VSRustium-win32-$arch" dist/
cp native/target/VSRustium-*-win32-"$arch".zip dist/ 2>/dev/null || true

log "7/7 Claude Code no VSRustium"
cli="dist/VSRustium-win32-$arch/bin/vsrustium.cmd"
"./$cli" --version
"./$cli" --install-extension Anthropic.claude-code --force
"./$cli" --list-extensions --show-versions | grep -i "anthropic.claude-code"
echo "Pronto: dist/VSRustium-win32-$arch"

#!/usr/bin/env bash
# Instala o HandsOff OS Scraper no Mac ou Linux (compila a partir do código).
# Uso: bash instalar.sh
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v go >/dev/null 2>&1; then
    if [ -x "$HOME/.handsoff-os-go/go/bin/go" ]; then
        export PATH="$HOME/.handsoff-os-go/go/bin:$PATH"
    else
        versao=$(awk '/^go /{print $2}' go.mod)
        so=$(uname -s | tr '[:upper:]' '[:lower:]')
        case "$(uname -m)" in
            x86_64) arq=amd64 ;;
            arm64|aarch64) arq=arm64 ;;
            *) echo "Arquitetura não suportada: $(uname -m)"; exit 1 ;;
        esac
        echo "Instalando Go $versao (só pra compilar, em ~/.handsoff-os-go)..."
        mkdir -p "$HOME/.handsoff-os-go"
        curl -fsSL "https://go.dev/dl/go${versao}.${so}-${arq}.tar.gz" | tar -xz -C "$HOME/.handsoff-os-go"
        export PATH="$HOME/.handsoff-os-go/go/bin:$PATH"
    fi
fi

echo "Compilando..."
go build -ldflags "-s -w" -o handsoff-os-scraper .

echo
echo "HandsOff OS Scraper instalado. Pra abrir: bash abrir.sh"

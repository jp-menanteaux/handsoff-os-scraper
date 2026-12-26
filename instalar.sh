#!/usr/bin/env bash
# Instala o HandsOff OS Scraper no Mac ou Linux.
# Baixa o executável pronto da última release; se não houver, compila a partir do código.
# Uso: bash instalar.sh
set -euo pipefail
cd "$(dirname "$0")"

baixar_release() {
    local so arq
    so=$(uname -s | tr '[:upper:]' '[:lower:]')
    case "$(uname -m)" in
        x86_64) arq=amd64 ;;
        arm64|aarch64) arq=arm64 ;;
        *) return 1 ;;
    esac
    local url="https://github.com/jp-menanteaux/handsoff-os-scraper/releases/latest/download/handsoff-os-scraper-${so}-${arq}.tar.gz"
    echo "Baixando o HandsOff OS Scraper pronto..."
    curl -fsSL "$url" | tar -xz -C . || return 1
    chmod +x handsoff-os-scraper
}

if [ -x ./handsoff-os-scraper ]; then
    echo "handsoff-os-scraper já existe, pulando a instalação."
elif baixar_release; then
    :
else
    echo "Sem executável pronto na release. Compilando a partir do código..."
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
    go build -ldflags "-s -w" -o handsoff-os-scraper .
fi

echo
echo "HandsOff OS Scraper instalado. Pra abrir: bash abrir.sh"

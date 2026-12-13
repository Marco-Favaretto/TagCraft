#!/usr/bin/env bash
# Compila TagCraft in Release e lo (re)installa in ~/.local
#
#   ./release.sh              compila e installa (incrementale)
#   ./release.sh --clean      ricompila da zero
#   ./release.sh --uninstall  rimuove i file installati
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$PROJECT_DIR/build-release"   # separata dalla build di VSCode
PREFIX="${PREFIX:-$HOME/.local}"
MANIFEST="$BUILD_DIR/install_manifest.txt"

refresh_kde() {
    if command -v kbuildsycoca6 >/dev/null; then
        kbuildsycoca6 >/dev/null 2>&1 || true
    fi
}

case "${1:-}" in
    "") ;;
    --clean) rm -rf -- "$BUILD_DIR" ;;
    --uninstall)
        [[ -f "$MANIFEST" ]] || { echo "Manifest non trovato: $MANIFEST" >&2; exit 1; }
        xargs -d '\n' rm -f -- < "$MANIFEST"
        refresh_kde
        echo "TagCraft disinstallato."
        exit 0
        ;;
    *) echo "Uso: $0 [--clean|--uninstall]" >&2; exit 1 ;;
esac

GENERATOR=()
if [[ ! -f "$BUILD_DIR/CMakeCache.txt" ]] && command -v ninja >/dev/null; then
    GENERATOR=(-G Ninja)
fi

cmake -S "$PROJECT_DIR" -B "$BUILD_DIR" "${GENERATOR[@]}" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$PREFIX"
cmake --build "$BUILD_DIR" --parallel
cmake --install "$BUILD_DIR"
refresh_kde

echo
echo "TagCraft installato in $PREFIX/bin/TagCraft"
if [[ ":$PATH:" != *":$PREFIX/bin:"* ]]; then
    echo "ATTENZIONE: $PREFIX/bin non è nel PATH."
fi
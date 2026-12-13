#!/bin/sh
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
EXTENSION_DIR="$SCRIPT_DIR/vscode"
XDG_CONFIG_HOME=${XDG_CONFIG_HOME:-"$HOME/.config"}

install_vscode=0
install_codium=0
install_helix=0
install_clangd=1
selected=0

usage() {
    cat <<'EOF'
Usage: editors/install.sh [--vscode] [--codium] [--helix] [--clangd] [--all]

With no options, install into detected VS Code, VSCodium, and Helix setups,
and configure clangd. Use --all to require all three editor command-line tools.
clangd itself must be installed separately.
EOF
}

for option in "$@"; do
    case "$option" in
        --vscode) install_vscode=1; selected=1 ;;
        --codium) install_codium=1; selected=1 ;;
        --helix) install_helix=1; selected=1 ;;
        --clangd) install_clangd=1; selected=1 ;;
        --all)
            install_vscode=1
            install_codium=1
            install_helix=1
            install_clangd=1
            selected=1
            ;;
        --help|-h) usage; exit 0 ;;
        *) echo "Unknown option: $option" >&2; usage >&2; exit 2 ;;
    esac
done

if [ "$selected" -eq 0 ]; then
    command -v code >/dev/null 2>&1 && install_vscode=1
    command -v codium >/dev/null 2>&1 && install_codium=1
    if command -v hx >/dev/null 2>&1 || [ -d "$XDG_CONFIG_HOME/helix" ]; then
        install_helix=1
    fi
fi

require_command() {
    if ! command -v "$1" >/dev/null 2>&1; then
        echo "Required command not found: $1" >&2
        exit 1
    fi
}

if [ "$install_vscode" -eq 1 ]; then
    require_command code
    require_command npm
fi
if [ "$install_codium" -eq 1 ]; then
    require_command codium
    require_command npm
fi

install_vscode_extension() {
    cli=$1
    package_dir=$(mktemp -d "${TMPDIR:-/tmp}/awesome-vsix.XXXXXX")
    trap 'rm -rf "$package_dir"' EXIT HUP INT TERM
    (
        cd "$EXTENSION_DIR"
        npm install --ignore-scripts --no-audit --no-fund
        npx --no-install vsce package --out "$package_dir/awesome-lang.vsix"
    )
    "$cli" --install-extension "$package_dir/awesome-lang.vsix" --force
    rm -rf "$package_dir"
    trap - EXIT HUP INT TERM
    echo "Installed the AWESOME extension with $cli."
}

if [ "$install_vscode" -eq 1 ]; then
    install_vscode_extension code
fi

if [ "$install_codium" -eq 1 ]; then
    install_vscode_extension codium
fi

if [ "$install_helix" -eq 1 ]; then
    helix_config="$XDG_CONFIG_HOME/helix"
    languages_file="$helix_config/languages.toml"
    runtime_dir=${HELIX_RUNTIME:-"$helix_config/runtime"}

    mkdir -p "$helix_config" "$runtime_dir/queries/awesome"
    if ! grep -Eq '^[[:space:]]*name[[:space:]]*=[[:space:]]*"awesome"[[:space:]]*$' "$languages_file" 2>/dev/null; then
        if [ -f "$languages_file" ] && [ -s "$languages_file" ]; then
            printf '\n' >> "$languages_file"
        fi
        cat "$SCRIPT_DIR/helix/languages.toml" >> "$languages_file"
        echo "Added AWESOME to $languages_file."
    else
        echo "AWESOME is already configured in $languages_file."
    fi
    cp "$SCRIPT_DIR/helix/queries/awesome/highlights.scm" "$runtime_dir/queries/awesome/highlights.scm"
    echo "Installed Helix highlighting to $runtime_dir/queries/awesome."
fi

if [ "$install_clangd" -eq 1 ]; then
    clangd_config="$XDG_CONFIG_HOME/clangd"
    clangd_config_file="$clangd_config/config.yaml"
    compat_header="$clangd_config/awesome-compat.hpp"
    mkdir -p "$clangd_config"
    cp "$SCRIPT_DIR/clangd/awesome-compat.hpp" "$compat_header"

    if ! grep -Fq '# AWESOME editor support' "$clangd_config_file" 2>/dev/null; then
        escaped_header=$(printf '%s' "$compat_header" | sed 's/\\/\\\\/g; s/"/\\"/g')
        {
            if [ -f "$clangd_config_file" ] && [ -s "$clangd_config_file" ]; then
                printf '\n---\n'
            fi
            printf '# AWESOME editor support\n'
            printf 'If:\n  PathMatch: .*\\.awe\n'
            printf 'CompileFlags:\n  Add:\n    - -x\n    - c++\n    - -std=c++23\n    - -include\n    - "%s"\n' "$escaped_header"
        } >> "$clangd_config_file"
        echo "Added AWESOME configuration to $clangd_config_file."
    else
        echo "AWESOME is already configured in $clangd_config_file."
    fi
    if ! command -v clangd >/dev/null 2>&1; then
        echo "clangd is not installed or not on PATH; install it to enable language features."
    fi
fi

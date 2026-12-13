#!/bin/sh
# Install AWESOME editor support: VS Code, VSCodium, Helix, and clangd.
#
#   sh editors/install.sh [--vscode] [--codium] [--helix] [--clangd] [--all]
#
# With no options, the script installs into every editor it detects and always
# configures clangd. Running it again is safe: it replaces its own settings
# instead of adding them twice.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
EXTENSION_DIR="$SCRIPT_DIR/vscode"
HELIX_SRC="$SCRIPT_DIR/helix"
CLANGD_SRC="$SCRIPT_DIR/clangd/awesome-compat.hpp"
XDG_CONFIG_HOME=${XDG_CONFIG_HOME:-"$HOME/.config"}

MARK_BEGIN="# BEGIN AWESOME (installed by editors/install.sh)"
MARK_END="# END AWESOME"

install_vscode=0
install_codium=0
install_helix=0
install_clangd=1
selected=0

usage() {
    cat <<'EOF_USAGE'
Usage: sh editors/install.sh [--vscode] [--codium] [--helix] [--clangd] [--all]

  --vscode   Install the extension into VS Code (needs the `code` command).
  --codium   Install the extension into VSCodium (needs the `codium` command).
  --helix    Add the language and highlighting to Helix.
  --clangd   Configure clangd for .awe files (on by default).
  --all      Install into VS Code, VSCodium, and Helix, and configure clangd.
             Requires the `code` and `codium` commands.

With no options, the script installs into each editor it detects. clangd itself
must be installed separately; this script only configures it.
EOF_USAGE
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
    if command -v code >/dev/null 2>&1; then install_vscode=1; fi
    if command -v codium >/dev/null 2>&1; then install_codium=1; fi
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

# Replace the block between our markers in $1 with the text in $2 (or remove it
# when $2 is missing). Everything outside the markers is kept as it was.
write_marked_block() {
    target=$1
    block_file=$2
    tmp=$(mktemp "${TMPDIR:-/tmp}/awesome-block.XXXXXX")
    if [ -f "$target" ]; then
        # Drop the old block and any blank lines at the end, so reruns don't
        # keep adding blank lines.
        awk -v begin="$MARK_BEGIN" -v end="$MARK_END" '
            index($0, begin) == 1 { skip = 1; next }
            index($0, end) == 1 { skip = 0; next }
            skip { next }
            /^[[:space:]]*$/ { blank++; next }
            { for (i = 0; i < blank; i++) print ""; blank = 0; print }
        ' "$target" > "$tmp"
    fi
    if [ -n "$block_file" ]; then
        if [ -s "$tmp" ]; then printf '\n' >> "$tmp"; fi
        printf '%s\n' "$MARK_BEGIN" >> "$tmp"
        cat "$block_file" >> "$tmp"
        printf '%s\n' "$MARK_END" >> "$tmp"
    fi
    mkdir -p "$(dirname -- "$target")"
    mv "$tmp" "$target"
}

# Build the VSIX once in a temporary directory, then install it into each CLI.
build_vsix() {
    package_dir=$(mktemp -d "${TMPDIR:-/tmp}/awesome-vsix.XXXXXX")
    (
        cd "$EXTENSION_DIR"
        # `npm ci` installs exactly what package-lock.json says and leaves the
        # lockfile alone. Fall back to `npm install` if there is no lockfile.
        if [ -f package-lock.json ]; then
            npm ci --ignore-scripts --no-audit --no-fund
        else
            npm install --ignore-scripts --no-audit --no-fund
        fi
        npx --no-install vsce package --out "$package_dir/awesome-lang.vsix"
    )
    VSIX="$package_dir/awesome-lang.vsix"
}

if [ "$install_vscode" -eq 1 ] || [ "$install_codium" -eq 1 ]; then
    build_vsix
    if [ "$install_vscode" -eq 1 ]; then
        code --install-extension "$VSIX" --force
        echo "Installed the AWESOME extension into VS Code."
    fi
    if [ "$install_codium" -eq 1 ]; then
        codium --install-extension "$VSIX" --force
        echo "Installed the AWESOME extension into VSCodium."
    fi
    rm -rf "$(dirname -- "$VSIX")"
fi

if [ "$install_helix" -eq 1 ]; then
    helix_config="$XDG_CONFIG_HOME/helix"
    languages_file="$helix_config/languages.toml"
    runtime_dir=${HELIX_RUNTIME:-"$helix_config/runtime"}
    query_dir="$runtime_dir/queries/awesome"

    if [ -f "$languages_file" ] && grep -Fq "$MARK_BEGIN" "$languages_file"; then
        block=$(mktemp "${TMPDIR:-/tmp}/awesome-helix.XXXXXX")
        cp "$HELIX_SRC/languages.toml" "$block"
        write_marked_block "$languages_file" "$block"
        rm -f "$block"
        echo "Updated AWESOME in $languages_file."
    elif [ -f "$languages_file" ] && grep -Eq '^[[:space:]]*name[[:space:]]*=[[:space:]]*"awesome"' "$languages_file"; then
        echo "AWESOME is already defined in $languages_file (not added by this script); leaving it unchanged."
    else
        block=$(mktemp "${TMPDIR:-/tmp}/awesome-helix.XXXXXX")
        cp "$HELIX_SRC/languages.toml" "$block"
        write_marked_block "$languages_file" "$block"
        rm -f "$block"
        echo "Added AWESOME to $languages_file."
    fi

    mkdir -p "$query_dir"
    cp "$HELIX_SRC/queries/awesome/highlights.scm" "$query_dir/highlights.scm"
    echo "Installed Helix highlighting to $query_dir."
fi

if [ "$install_clangd" -eq 1 ]; then
    # clangd reads its user config from ~/Library/Preferences on macOS and from
    # $XDG_CONFIG_HOME (usually ~/.config) elsewhere.
    if [ "$(uname -s)" = "Darwin" ]; then
        clangd_config="$HOME/Library/Preferences/clangd"
    else
        clangd_config="$XDG_CONFIG_HOME/clangd"
    fi
    clangd_config_file="$clangd_config/config.yaml"
    compat_header="$clangd_config/awesome-compat.hpp"

    mkdir -p "$clangd_config"
    cp "$CLANGD_SRC" "$compat_header"

    # Quote the path for YAML: escape backslashes and double quotes.
    escaped_header=$(printf '%s' "$compat_header" | sed 's/\\/\\\\/g; s/"/\\"/g')
    block=$(mktemp "${TMPDIR:-/tmp}/awesome-clangd.XXXXXX")
    {
        printf '# Applies to every .awe file.\n'
        printf 'If:\n  PathMatch: .*\\.awe\n'
        printf 'CompileFlags:\n  Add:\n'
        printf '    - -x\n    - c++\n    - -std=c++23\n'
        printf '    - -include\n    - "%s"\n' "$escaped_header"
    } > "$block"

    # config.yaml can hold several YAML documents. Keep ours in its own document.
    if [ -f "$clangd_config_file" ] && [ -s "$clangd_config_file" ] && ! grep -Fq "$MARK_BEGIN" "$clangd_config_file"; then
        printf '\n---\n' >> "$clangd_config_file"
    fi
    write_marked_block "$clangd_config_file" "$block"
    rm -f "$block"
    echo "Configured clangd in $clangd_config_file."

    if ! command -v clangd >/dev/null 2>&1; then
        echo "Note: clangd is not on PATH. Install it to get diagnostics and completions."
    fi
fi

echo
echo "Done. Restart your editor to load the changes."

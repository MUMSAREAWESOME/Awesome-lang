# Editor support

AWESOME files use the `.awe` extension. Editor support has three parts:

- **Highlighting and snippets.** Provided by the VS Code / VSCodium extension
  in `vscode/`, and by the Helix language definition in `helix/`.
- **Completions and diagnostics.** Provided by clangd, using the compatibility
  header in `clangd/awesome-compat.hpp`. The header maps AWESOME keywords to C++
  so clangd can parse `.awe` files. It mirrors the replacements in
  `scripts/cleaner.py`.
- **Installer.** `install.sh` installs the pieces above for the editors it finds.

Install clangd separately (for example with `brew install llvm`, your package
manager, or the LLVM download page). The installer configures clangd but doesn't
install it. Editor features that need clangd won't work without it.

## Install

From the repository root:

```
sh editors/install.sh
```

With no options, the installer:

- installs the extension into `code` (VS Code) and `codium` (VSCodium) if those
  commands are on your `PATH`,
- adds the Helix language and highlighting if `hx` is on your `PATH` or
  `~/.config/helix` exists,
- always configures clangd for `.awe` files.

Choose editors explicitly with:

| Option | Installs |
| --- | --- |
| `--vscode` | the extension into VS Code (needs `code`) |
| `--codium` | the extension into VSCodium (needs `codium`) |
| `--helix` | the Helix language and highlighting |
| `--clangd` | the clangd configuration (on by default) |
| `--all` | all of the above; requires `code`, `codium`, and `npm` |

The installer is safe to run again. It replaces its own settings instead of
adding them twice. Restart your editor after installing.

The extension install needs Node.js and npm. It runs `npm ci` in `vscode/` to
package the extension, then installs the packaged `.vsix`.

## VS Code and VSCodium

The extension gives you:

- highlighting for keywords, types, strings, comments, and the
  `grab`/`print`/`readIn` forms,
- snippets (type `fn`, `let`, `letc`, `main`, `print`, `readin`, `grab`, `if`, or `for`),
- completions for keywords, the AWESOME builtins, and names declared in the file,
- clangd diagnostics and completions, if clangd is installed.

If clangd can't start, the extension shows a warning and keeps the highlighting
and snippets working. To use a clangd that isn't on your `PATH`, set:

```json
"awesome.clangd.path": "/full/path/to/clangd"
```

To install the extension by hand:

```
cd editors/vscode
npm ci
npx vsce package
code --install-extension awesome-lang-0.2.0.vsix
```

## Helix

The installer does the following:

- appends the `awesome` language to `~/.config/helix/languages.toml`, between
  `# BEGIN AWESOME` and `# END AWESOME` markers,
- copies `helix/queries/awesome/highlights.scm` to
  `~/.config/helix/runtime/queries/awesome/`.

Set `HELIX_RUNTIME` before running the installer if your runtime directory is
somewhere else.

Helix uses its built-in C++ grammar, so the highlighting is approximate. The
grammar doesn't know AWESOME's keywords, so `highlights.scm` matches them by
text. Lines that the C++ grammar can't parse may not highlight fully.

## clangd

The installer writes `config.yaml` in clangd's user config directory:

- `~/Library/Preferences/clangd/` on macOS,
- `$XDG_CONFIG_HOME/clangd/` (usually `~/.config/clangd/`) elsewhere.

It also copies `awesome-compat.hpp` into the same directory and points clangd at
it for every `.awe` file.

This repository also has a `.clangd` file at the root. It applies to `.awe` files
opened from inside the repository, and it refers to the header by a relative
path.

What clangd can check:

- Keywords, declarations, functions, and `print <<` / `readIn >>` statements.
- Types and names declared in the file.

What clangd can't check:

- `grab` lines. The transpiler turns `grab <header>` into `#include <header>`,
  but clangd sees `grab` as an unknown word and reports an error on that line.
  The transpiled output is correct, so you can ignore those errors. The error can also make a name from a later `use std;` look unknown in the editor (for example `string` shows as unknown). The transpiled output is still correct.
- The reserved-word rules in `scripts/cleaner.py`. clangd only checks that the
  code compiles after the replacements.
- Anything else the transpiler rejects. Run `python3 scripts/cleaner.py` to
  check the file.

## Files

| Path | What it is |
| --- | --- |
| `install.sh` | The installer. |
| `clangd/awesome-compat.hpp` | Keyword mappings for clangd. |
| `vscode/` | The VS Code / VSCodium extension: grammar, snippets, and the completion provider. |
| `helix/languages.toml` | The Helix language definition. |
| `helix/queries/awesome/highlights.scm` | Helix highlighting. |

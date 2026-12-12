# Editor support

## VS Code and VSCodium

The extension in `editors/vscode` provides `.awe` syntax highlighting, keyword
and in-file symbol completions, matching brackets, and snippets. Open that
directory as an Extension Development Host with **F5**, or package it with
`npm install && npx @vscode/vsce package`. Install the generated VSIX in VS Code
or VSCodium. For clangd-based diagnostics and semantic completion, install
clangd and make sure its `clangd` executable is on `PATH`; the extension starts
it for `.awe` files. Set `awesome.clangd.path` if clangd is installed elsewhere.

## Helix

Append `editors/helix/languages.toml` to your Helix `languages.toml`, and copy
`editors/helix/queries/awesome/highlights.scm` to
`runtime/queries/awesome/highlights.scm` in a Helix runtime directory. The
language reuses Helix's C++ grammar for `.awe` parsing and configures clangd as
its language server.

## clangd

The repository `.clangd` file maps `.awe` files to C++ and loads
`editors/clangd/awesome-compat.hpp`. The compatibility definitions let clangd
understand `let`, `fn`/`def`, `be`, `send`, and `use` declarations without
rewriting source files. This provides parsing, diagnostics, symbol completion,
and navigation for source that is also valid after the repository's C++
translation. `grab` include lines and syntax not covered by the compatibility
definitions still depend on the transpiler.

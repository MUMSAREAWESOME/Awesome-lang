const vscode = require("vscode");
const { LanguageClient } = require("vscode-languageclient/node");

// Keywords from scripts/cleaner.py plus the C++ words AWESOME code can use directly.
const keywords = [
  "let", "fn", "be", "send", "use", "grab",
  "if", "else", "while", "for", "return",
  "void", "bool", "char", "short", "int", "long", "float", "double", "string", "auto",
  "const", "class", "true", "false", "null", "nullptr"
];

// Names the transpiler rewrites to C++ (see the replace table in scripts/cleaner.py).
const builtins = [
  { name: "print", detail: "print << value;  ->  std::cout << value;" },
  { name: "readIn", detail: "readIn >> value;  ->  std::cin >> value;" },
  { name: "unique", detail: "-> std::unique_ptr" },
  { name: "shared", detail: "-> std::shared_ptr" },
  { name: "mkunique", detail: "-> std::make_unique" },
  { name: "mkshared", detail: "-> std::make_shared" }
];

// Blank out comments and string literals so that words inside them are not
// offered as symbols. Length is kept so positions still line up.
function maskCommentsAndStrings(text) {
  return text.replace(
    /"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|\/\/[^\n]*|\/\*[\s\S]*?\*\//g,
    (match) => match.replace(/[^\n]/g, " ")
  );
}

function collectSymbols(document) {
  const text = maskCommentsAndStrings(document.getText());
  const symbols = new Map();
  const declarations = [
    {
      // fn int add(int a, int b) {
      expression: /\bfn\s+(?:const\s+)?[\w:<>*&]+\s+([A-Za-z_]\w*)\s*\(/g,
      kind: vscode.CompletionItemKind.Function
    },
    {
      // let int total be 0;   let const int cats = 5;   let int lives {6};   let int n;
      expression: /\blet\s+(?:const\s+)?[\w:<>*&]+\s+([A-Za-z_]\w*)\s*(?:be|=|\{|;)/g,
      kind: vscode.CompletionItemKind.Variable
    }
  ];

  for (const { expression, kind } of declarations) {
    for (const match of text.matchAll(expression)) {
      symbols.set(match[1], kind);
    }
  }
  return symbols;
}

async function startClangd(context) {
  const clangdPath = vscode.workspace
    .getConfiguration("awesome")
    .get("clangd.path", "clangd");

  const client = new LanguageClient(
    "awesome-clangd",
    "AWESOME clangd",
    { command: clangdPath, args: ["--background-index"] },
    {
      documentSelector: [{ scheme: "file", language: "awesome" }],
      outputChannelName: "AWESOME clangd"
    }
  );

  try {
    await client.start();
    context.subscriptions.push(client);
  } catch (error) {
    // Highlighting and the completions below still work without clangd.
    vscode.window.showWarningMessage(
      `AWESOME: could not start clangd (${clangdPath}). Install clangd or set "awesome.clangd.path". ` +
        `Diagnostics and clangd completions are disabled. (${error.message})`
    );
  }
}

function activate(context) {
  startClangd(context);

  const provider = vscode.languages.registerCompletionItemProvider(
    "awesome",
    {
      provideCompletionItems(document) {
        const items = keywords.map((word) => {
          const item = new vscode.CompletionItem(word, vscode.CompletionItemKind.Keyword);
          item.detail = "AWESOME keyword";
          return item;
        });

        for (const { name, detail } of builtins) {
          const item = new vscode.CompletionItem(name, vscode.CompletionItemKind.Function);
          item.detail = detail;
          items.push(item);
        }

        for (const [name, kind] of collectSymbols(document)) {
          items.push(new vscode.CompletionItem(name, kind));
        }

        return items;
      }
    }
  );

  context.subscriptions.push(provider);
}

function deactivate() {}

module.exports = { activate, deactivate };

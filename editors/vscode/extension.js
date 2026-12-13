const vscode = require("vscode");
const { LanguageClient } = require("vscode-languageclient/node");

const keywords = [
  "let", "fn", "def", "send", "be", "grab", "use",
  "if", "else", "while", "for", "return",
  "void", "bool", "char", "short", "int", "long", "float", "double",
  "string", "const", "class", "true", "false", "null"
];

function maskCommentsAndStrings(text) {
  return text.replace(
    /"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'|\/\/[^\n]*/g,
    (match) => " ".repeat(match.length)
  );
}

async function activate(context) {
  const clangdPath = vscode.workspace.getConfiguration("awesome.clangd").get("path", "clangd");
  const clangd = new LanguageClient(
    "awesome-clangd",
    "AWESOME clangd",
    {
      command: clangdPath,
      args: ["--background-index"]
    },
    {
      documentSelector: [{ scheme: "file", language: "awesome" }],
      outputChannelName: "AWESOME clangd"
    }
  );
  context.subscriptions.push(clangd);
  await clangd.start();

  const provider = vscode.languages.registerCompletionItemProvider(
    "awesome",
    {
      provideCompletionItems(document) {
        const items = keywords.map((word) => {
          const item = new vscode.CompletionItem(word, vscode.CompletionItemKind.Keyword);
          item.detail = "AWESOME keyword";
          return item;
        });

        const text = maskCommentsAndStrings(document.getText());
        const symbols = new Map();
        const declarations = [
          {
            expression: /\b(?:fn|def)\s+(?:const\s+)?[\w:<>*&]+\s+([A-Za-z_]\w*)\s*\(/g,
            kind: vscode.CompletionItemKind.Function
          },
          {
            expression: /\blet\s+(?:const\s+)?[\w:<>*&]+\s+([A-Za-z_]\w*)\s*(?:be|=|\{)/g,
            kind: vscode.CompletionItemKind.Variable
          }
        ];

        for (const { expression, kind } of declarations) {
          for (const match of text.matchAll(expression)) {
            symbols.set(match[1], kind);
          }
        }

        for (const [name, kind] of symbols) {
          items.push(new vscode.CompletionItem(name, kind));
        }

        return items;
      }
    },
    ".",
    ":"
  );

  context.subscriptions.push(provider);
}

function deactivate() {}

module.exports = { activate, deactivate };

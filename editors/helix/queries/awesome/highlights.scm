; Highlighting for AWESOME (.awe) files in Helix.
;
; AWESOME is not C++, so the C++ grammar parses many AWESOME words as identifiers
; or type names, and some lines become ERROR nodes. The rules below therefore
; match keywords by their text. Keep the word lists in sync with
; scripts/cleaner.py (the `replace` table) and with the VS Code grammar.

; Comments and literals (these parse correctly)
(comment) @comment
(string_literal) @string
(char_literal) @string
(number_literal) @constant.numeric

; Types
(primitive_type) @type.builtin
(type_identifier) @type

; Default for plain names
(identifier) @variable

; AWESOME keywords. `let`, `fn`, and `send` show up as type_identifier or identifier.
((identifier) @keyword
 (#match? @keyword "^(let|fn|be|send|use|grab)$"))
((type_identifier) @keyword
 (#match? @keyword "^(let|fn|be|send|use|grab)$"))

; Built-in names that the transpiler rewrites to std:: names
((identifier) @function.builtin
 (#match? @function.builtin "^(print|readIn|mkunique|mkshared)$"))
((identifier) @type.builtin
 (#match? @type.builtin "^(unique|shared)$"))

; C++ keywords that AWESOME code uses unchanged
["if" "else" "while" "for" "return" "const" "class"] @keyword
(true) @constant.builtin
(false) @constant.builtin

; Functions
(function_declarator declarator: (identifier) @function)
(call_expression function: (identifier) @function)

(comment) @comment
(string_literal) @string
(char_literal) @string
(number_literal) @constant.numeric
(primitive_type) @type.builtin
(type_identifier) @type
(identifier) @variable

((identifier) @keyword
 (#match? @keyword "^(let|fn|def|send|be|grab|use)$"))

["if" "else" "while" "for" "return" "const" "class"] @keyword
["true" "false" "nullptr" "null"] @constant.builtin

(function_declarator declarator: (identifier) @function)
(call_expression function: (identifier) @function)

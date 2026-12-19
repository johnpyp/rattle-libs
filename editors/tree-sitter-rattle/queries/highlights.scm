; General names first. The more specific patterns below take precedence.
(identifier) @variable
(type_identifier) @type
(primitive_type) @type.builtin
(field_identifier) @variable.member
(self) @variable.builtin
[(crate) (super)] @module.builtin
(mod_item name: (identifier) @module)
(scoped_identifier path: (identifier) @module)
(scoped_type_identifier path: (identifier) @module)
(type_parameter name: (_) @type.parameter)
(parameter pattern: (identifier) @variable.parameter)
(closure_parameters (identifier) @variable.parameter)
[(lifetime) (label)] @label

[(line_comment) (block_comment) (shebang)] @comment
(line_comment (doc_comment)) @comment.documentation
(block_comment (doc_comment)) @comment.documentation
[(string_literal) (raw_string_literal)] @string
(escape_sequence) @string.escape
(char_literal) @character
(integer_literal) @number
(float_literal) @number.float
(boolean_literal) @boolean

(function_item name: (identifier) @function)
(function_signature_item name: (identifier) @function)
(call_expression function: (identifier) @function.call)
(call_expression function: (scoped_identifier name: (identifier) @function.call))
(call_expression function: (field_expression field: (field_identifier) @function.method.call))
(generic_function function: (identifier) @function.call)
(generic_function function: (scoped_identifier name: (identifier) @function.call))
(generic_function function: (field_expression field: (field_identifier) @function.method.call))

((identifier) @constructor (#match? @constructor "^[A-Z]"))
((scoped_identifier path: (identifier) @type) (#match? @type "^[A-Z]"))
((identifier) @constant (#match? @constant "^[A-Z][A-Z0-9_]+$"))
(const_item name: (identifier) @constant)
(static_item name: (identifier) @constant)

["(" ")" "[" "]" "{" "}"] @punctuation.bracket
["." "," ";" ":" "::"] @punctuation.delimiter
[
  "=" "==" "!=" "<" ">" "<=" ">=" "->" "=>" "?" "!" "&" "|" "^" "&&" "||"
  "+" "-" "*" "/" "%" "<<" ">>" "+=" "-=" "*=" "/=" "%=" "^=" "|=" "&=" "<<=" ">>="
  ".." "..=" "..." "@"
] @operator
(type_parameters ["<" ">"] @punctuation.bracket)
(type_arguments ["<" ">"] @punctuation.bracket)

["if" "else" "match"] @keyword.conditional
["for" "while" "loop" "continue" "break" "in"] @keyword.repeat
["async" "await"] @keyword.coroutine
["struct" "enum" "union" "type" "trait" "impl"] @keyword.type
["mod" "use" "extern"] @keyword.import
["let" "where" "as" "do" "finally" "logic" "level"] @keyword
["pub" "const" "static" "unsafe" "safe" "asm" "raw" "ref" "dyn" "final"
 "pin" "move" "default" (mutable_specifier)] @keyword.modifier
"fn" @keyword.function
["return" "yield"] @keyword.return

; Rattle clauses, derive rules and Rust-style macros.
["ghost" "requires" "ensures" "always" "canceled" "spec" "total_if" "panics_only_if"] @keyword
(contract_clause name: (identifier) @label)
(contract_clause "for" @keyword)
(ghost_item name: (identifier) @variable.member)
(proof_operator) @operator
["macro_rules!" "derive"] @keyword.function
(macro_definition name: (identifier) @function.macro)
(macro_invocation macro: (identifier) @function.macro)
(macro_invocation macro: (scoped_identifier name: (identifier) @function.macro))
(macro_invocation "!" @function.macro)
(proof_macro) @function.macro
(token_tree (identifier) @function.macro . "!" @function.macro)
((token_tree (identifier) @keyword)
 (#any-of? @keyword "ghost" "requires" "ensures" "always" "canceled" "total_if" "panics_only_if"))
(metavariable) @variable.parameter
(fragment_specifier) @type.builtin
(attribute_item "#" @attribute)
(inner_attribute_item ["#" "!"] @attribute)
(attribute (identifier) @attribute)
((attribute (identifier) @_name arguments: (token_tree (identifier) @type))
 (#any-of? @_name "dialect" "derive" "repr"))

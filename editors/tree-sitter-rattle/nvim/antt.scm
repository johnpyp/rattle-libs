; Defaults for names left unclassified by the upstream AnTT query.
(name) @variable
((name) @variable.builtin (#any-of? @variable.builtin "result" "self" "panic" "this-call"))
((qualified_name head: (name) @module) (#any-of? @module "specs" "types" "std" "native"))

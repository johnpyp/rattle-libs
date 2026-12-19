def "nu-complete rg types" [] {
  ^rg --type-list
  | lines
  | split column ": "
  | rename value description
  | update value { str trim }
}

export extern "rg" [
  pattern?: string # The pattern to search for
  ...paths: path # The paths to search

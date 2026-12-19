# rattle_dotenv

```rattle
#![dialect(Rust)]
use rattle_dotenv::{parse, Error};

fn main() -> Result<(), Error> {
    let vars = parse("export MODE=local\nLABEL='a # b'\nEMPTY=\n")?;
    assert_eq!(vars.get("MODE"), Some("local"));
    assert_eq!(vars.get("LABEL"), Some("a # b"));
    assert_eq!(vars.get("EMPTY"), Some(""));
    assert_eq!(vars.get("MISSING"), None);
    Ok(())
}
```

Add `//lib/dotenv:rattle_dotenv` and `@rattle//library/std` to your target. The only dependency
is the Rattle standard library. The caller supplies UTF-8 text and decides
how to use the result. Parsing never opens files, reads or changes the
process environment, expands variables, or executes commands.

`parse` and `text.parse::<Env>()` return an owned, case-sensitive map.
`Env::iter()` yields borrowed key and value pairs in key order. The last
assignment wins by default. Choose `DuplicateKeys::FirstWins` to keep the
first assignment, or reject duplicates explicitly.

```rattle
#![dialect(Rust)]
use rattle_dotenv::{DuplicateKeys, ErrorKind, Options};

fn main() {
    let options = Options { duplicates: DuplicateKeys::Reject, ..Options::default() };
    let error = options.parse("PORT=8000\nPORT=9000").unwrap_err();
    assert_eq!(error.kind(), ErrorKind::DuplicateKey);
    assert_eq!((error.line(), error.column()), (2, 1));
}
```

## Load a bounded file and validate a setting

Pass a UTF-8 settings file as the first argument. This program accepts up
to 64 KiB, rejects duplicate keys and validates a nonzero port. The explicit
`EXAMPLE_PORT` environment variable wins over the file's `PORT`. A missing
setting uses 8080. An empty or malformed override is an error, so it cannot
silently switch the service to a different port.

```rattle
#![dialect(Rust)]
use rattle_dotenv::{DuplicateKeys, Env, Options};
use std::env::{self, VarError};
use std::fs::File;
use std::io::Read;

fn load(path: &str) -> Result<Env, String> {
    let file = File::open(path).map_err(|e| format!("Cannot open settings ({e})."))?;
    let limit = 64 * 1024;
    let mut text = String::new();
    file.take(limit + 1).read_to_string(&mut text)
        .map_err(|e| format!("Cannot read settings as UTF-8 ({e})."))?;
    if text.len() > limit as usize { return Err("Settings exceed 64 KiB.".into()); }
    let strict = Options { duplicates: DuplicateKeys::Reject, ..Options::default() };
    strict.parse(&text).map_err(|e| e.to_string())
}

fn main() -> Result<(), String> {
    let path = env::args().nth(1).ok_or("Pass a settings file.")?;
    let vars = load(&path)?;
    let explicit = match env::var("EXAMPLE_PORT") {
        Ok(value) => Some(value),
        Err(VarError::NotPresent) => None,
        Err(VarError::NotUnicode(_)) => return Err("EXAMPLE_PORT must be UTF-8.".into()),
    };
    let raw = explicit.as_deref().or_else(|| vars.get("PORT")).unwrap_or("8080");
    let port = raw.parse::<u16>().ok().filter(|n| *n > 0)
        .ok_or("Choose a port from 1 through 65535.")?;
    println!("Port {port}");
    Ok(())
}
```

## Pass selected values to a child

Add `//lib/process:rattle_process` and use `cc_deps = []` and `proved = False`
on the hosted executable for this example. Only the selected setting joins
the [runner's minimal environment](../process/guide.md#arguments-and-environment).
The parent process and unrelated child processes keep their original settings.

```rattle
#![dialect(Rust)]
use rattle_dotenv::parse;
use rattle_process::{Cancel, Command};

fn main() -> Result<(), String> {
    let vars = parse("MODE=preview\nOTHER=private\n").map_err(|e| e.to_string())?;
    let mode = vars.get("MODE").ok_or("Set MODE.")?;
    let out = Command::builder("/usr/bin/printenv")
        .arg("APP_MODE")
        .env("APP_MODE", mode)
        .capture(&Cancel::new(), 256)?;
    if !out.exit.success() { return Err("Could not read the child's mode.".into()); }
    assert_eq!(out.stdout, b"preview\n");
    Ok(())
}
```

## Syntax

- Names follow `[A-Za-z_][A-Za-z0-9_]*`. An optional `export` prefix has
  no side effects. Spaces and tabs around `=` are ignored.
- An unquoted value ends at the line break. A hash starts a comment at
  the start of a value or after whitespace. This keeps `url#fragment`
  intact. Set `comments: Comments::Anywhere` to start a comment at any
  unescaped hash outside quotes.
- Single and double quotes preserve whitespace and allow multiple lines.
  Only whitespace or a comment can follow a closing quote. CRLF and bare
  CR line endings become LF. A leading UTF-8 BOM is accepted.
- Both quote styles recognize an escaped matching quote and `\\`.
  Double quotes also recognize `\n`, `\r`, `\t` and `\$`. In unquoted values,
  backslash can escape a hash, a space, a tab, a quote, a dollar sign or
  another backslash. Other backslashes are preserved.

Parsing stops at the first error. Lines and Unicode scalar columns start
at one. Unclosed quotes point to the opening quote. Diagnostics omit input
text, and `Env` debug output shows only the entry count.

## Caveats / Unsupported

- Each assignment needs `=`. Bare names, dotted or hyphenated keys, and
  NUL bytes are rejected. Use `NAME=` for an empty value.
- `$NAME`, `${NAME}`, backticks and command substitutions stay literal.
  Shell continuations and concatenated quoted segments are unsupported.
- The caller handles file discovery, size limits and environment precedence.
  Values are ordinary strings with no automatic memory wiping.

Run `bazelisk test //lib/dotenv/...` for the parser tests.

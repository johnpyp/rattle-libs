# rattle_cli

Derive a typed command line in Rattle’s Rust dialect. Field comments become help text. The same declaration drives parsing, diagnostics and shell completions.

Add `"//lib/cli:rattle_cli"` and `"@rattle//library/std"` to your Bazel target’s `deps`.

```rattle
#![dialect(Rust)]
use rattle_cli::Parser;

#[derive(Parser)]
#[command(name = "greet", about = "Print a greeting")]
struct Greet {
    /// Who to greet
    name: String,

    /// Number of greetings
    #[arg(short = 'n', long, default_value = 1)]
    times: u8,

    /// Use an exclamation mark
    #[arg(short, long)]
    excited: bool,
}

fn main() -> u8 {
    Greet::run(|args| {
        let end = if args.excited { "!" } else { "." };
        for _ in 0..args.times {
            println!("Hello, {}{end}", args.name);
        }
        Ok(())
    })
}
```

`greet -en2 Ada` prints `Hello, Ada!` twice. `greet --help` prints usage without calling the handler. `run` returns exit status 0 on success or prints an error to stderr and returns 1.

To handle errors yourself, use `Greet::parse()`. It returns `Ok(None)` after printing help. For embedded use, `parse_from` leaves printing to the caller.

## Combine commands, choices and completions

This file reader shares an output format between two commands. The enum
limits `--format` to `plain` or `numbered`. Because the option is global,
`notes --format numbered find rust notes.txt` and
`notes find rust notes.txt --format numbered` are equivalent.

```rattle
#![dialect(Rust)]
use rattle_cli::{Completions, Parser, ValueEnum};
use std::path::PathBuf;

#[derive(Parser)]
#[command(name = "notes", about = "Read UTF-8 notes")]
struct Notes {
    /// Select plain or numbered lines
    #[arg(long, global, default_value = Format::Plain.value_name())]
    format: Format,
    #[command(subcommand)]
    action: Action,
}

#[derive(ValueEnum)]
enum Format { Plain, Numbered }

#[derive(Parser)]
enum Action {
    /// Print all lines
    Show(File),
    /// Select lines containing a literal string
    Find(Search),
    Completions(Completions),
}

#[derive(Parser)]
struct File { path: PathBuf }

#[derive(Parser)]
struct Search { pattern: String, path: PathBuf }

fn main() -> u8 {
    Notes::run(|args| {
        let (path, pattern) = match args.action {
            Action::Show(file) => (file.path, None),
            Action::Find(search) => (search.path, Some(search.pattern)),
            Action::Completions(request) => return request.print::<Notes>(),
        };
        let text = std::fs::read_to_string(&path)
            .map_err(|e| format!("Cannot read {} ({e})", path.display()))?;
        for (i, line) in text.lines().enumerate() {
            if let Some(needle) = &pattern {
                if !line.contains(needle.as_str()) { continue; }
            }
            match args.format {
                Format::Plain => println!("{line}"),
                Format::Numbered => println!("{}  {line}", i + 1),
            }
        }
        Ok(())
    })
}
```

Try `notes help find`, `notes show notes.txt` and `notes completions bash`.
The handler gets typed arguments after the parser has validated the command.
An unreadable file returns an application error through the same `run` boundary.

## Parse a request without taking over the process

Pass an argument slice without the executable name to `parse_from`. The
caller can display help in a panel or return a machine-readable error kind.
A field parser supplies domain validation. Describe the accepted range in
the field comment because errors from the parser itself are hidden.

```rattle
#![dialect(Rust)]
use rattle_cli::{Error, ErrorKind, Parsed, Parser};

fn workers(text: &str) -> Result<u8, String> {
    match text.parse::<u8>() {
        Ok(n) if (1..=32).contains(&n) => Ok(n),
        _ => Err("Choose a worker count between 1 and 32.".into()),
    }
}

#[derive(Parser)]
struct Build {
    /// Concurrent workers, from 1 through 32
    #[arg(long, value_parser = workers, default_value = 4)]
    jobs: u8,
}

fn main() -> Result<(), Error> {
    match Build::parse_from(&["--jobs=8"])? {
        Parsed::Run(plan) => assert_eq!(plan.jobs, 8),
        Parsed::Print(help) => print!("{help}"),
    }
    assert!(matches!(Build::parse_from(&["--help"])?, Parsed::Print(_)));
    assert!(matches!(Build::parse_from(&["--jobs=0"]),
        Err(e) if e.kind == ErrorKind::InvalidValue));
    Ok(())
}
```

## Further examples

The [count example](examples/src/main.rt) combines shared options and nested commands. `#[derive(ValueEnum)]` supplies the choices for `--unit`. As a global option, it works in both `count --unit words text notes.txt` and `count text notes.txt --unit words`.

Use [`default_missing_value`](guide.md#accept-an-option-with-or-without-a-value) for an optional operand. In the same example, `count --json text notes.txt` prints compact JSON and `count --json pretty text notes.txt` indents it.

Choose a parser for one field with `#[arg(value_parser = path)]`. The [schedule example](examples/schedule.rt) parses RFC 3339 timestamps and lists of dates directly into [types from another library](guide.md#use-a-type-from-another-library).

See the [guide](guide.md) for typed fields, subcommands, shell setup and the low-level lexer for ordered flags or non-UTF-8 paths.

```sh
bazelisk run //lib/cli/examples:count -- text --unit words "$PWD/README.md"
bazelisk test //lib/cli/...
```

## Caveats / Unsupported

- `Parser::parse_from` takes UTF-8 arguments after the program name and still reads declared environment fallbacks. Use [`lex::Lexer`](guide.md#preserve-argument-order-and-path-bytes) for non-UTF-8 paths or when the order of different flags matters.
- Derives require non-generic types. `Parser` accepts named fields or command variants that stand alone or wrap one parser. `ValueEnum` requires unit variants. Each [command level](guide.md#combine-shared-fields-and-subcommands) allows one subcommand field. Flattened records cannot contain subcommands.
- Command and long option names allow ASCII letters, digits, underscores and non-leading hyphens. Short options use one ASCII letter. Aliases, abbreviations and [external subcommands](https://docs.rs/clap/latest/clap/struct.Command.html#method.allow_external_subcommands) are unsupported.
- Only leaf commands accept positionals and `--`. Put required positionals first and a positional `Vec<T>` last. An [optional operand](guide.md#accept-an-option-with-or-without-a-value) consumes the next ordinary word. Use `--resume -- file` to keep `file` positional.
- Each option consumes at most one nonempty word. Use `--pattern=-x` for flag-like values. Explicit `--pattern=` fails. For lists, repeat the option or use `value_delimiter = ','`. Delimiters have no escape syntax.
- Scalar options reject duplicates by default. Set `args_override_self = true` for the last value to win. `needs` and `conflicts_with` test presence at the same command level. Check argument groups and value-dependent rules in your handler.
- [Shell completions](guide.md#generate-shell-completions) cover the declared command tree in Bash, Zsh and Fish. Scripts cannot discover application shortcuts or query live values. Choice names in scripts are limited to ASCII letters, digits and `_+.-`.
- Keep secrets out of defaults and choices. They appear in help and [generated manuals](guide.md#generate-a-manual-page). Errors from `value_parser` and `FromStr` are hidden because they can contain input. Put format examples in field comments.

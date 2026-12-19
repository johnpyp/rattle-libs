# CLI field options and shell setup

[Quick start](README.md)

## Declare a field

| Declaration | Behavior |
| --- | --- |
| `name: String` | Required positional. Use `--` before a name that starts with a dash. |
| `#[arg(long)] dry_run: bool` | `--dry-run` switches from false to true. |
| `#[arg(short, long)] port: Option<u16>` | `-p 8080` or `--port=8080`. Absent means `None`. |
| `#[arg(long)] tag: Vec<String>` | Collect repeated `--tag` values in order. A final positional `Vec` collects remaining words. |
| `#[arg(long, choices = &["fast", "full"])] mode: String` | Require one of the listed words and suggest them during completion. |
| `#[arg(long, ignore_case, choices = &["JSON", "YAML"])] format: String` | Accept `--format json` and return the declared spelling `JSON`. |
| `input: std::path::PathBuf` | Offer filenames. Use `#[arg(value_hint = ValueHint::Directory)]` for directories. |

Strings, paths, all integer widths and finite floats are built in. Use `value_parser` to choose a parser for one field, or implement `Value` to define parsing and help for a type. Duplicate scalar options fail by default. Use `#[command(args_override_self = true)]` to accept the last value.

Help uses terminal colors unless `NO_COLOR` is set or `TERM=dumb`. Redirected output and `parse_from` stay plain. Diagnostics suggest declared names without echoing input values. Defaults and choices are visible in help, so keep credentials out of declarations.

## Accept an option with or without a value

```rattle
use rattle_cli::Parser;

#[derive(Parser)]
struct Session {
    /// Resume by name or pick a session
    #[arg(short, long, value_name = "NAME", default_missing_value = "")]
    resume: Option<String>,
}
```

Help shows `-r, --resume [NAME]`. The field distinguishes three cases.

| Input | Parsed value |
| --- | --- |
| No option | `None` |
| `--resume` or `-r` | `Some("")` |
| `--resume work`, `--resume=work` or `-rwork` | `Some("work")` |

The next ordinary word is the value. A flag, `--` or a known subcommand stays available for the parser. Use `--resume=help` for a name that matches a command. On a leaf command, use `--resume -- file` to leave `file` for a positional argument. An explicit empty word such as `--resume=` is an error.

`default_missing_value` applies to each bare occurrence. It goes through the usual delimiter, choice and type checks. The option still counts as explicit input for `needs`, `conflicts_with` and environment precedence. Use `default_value` for a fallback when the option is absent. A plain `T` still requires the option unless an environment value or ordinary default supplies it.

## Use a type from another library

Use `#[arg(value_parser = path)]` with a function of type `fn(&str) -> Result<T, E>`. The same function works for `T`, `Option<T>` and `Vec<T>`. The parser runs once for each value after delimiter splitting, including environment values and defaults. With no input or fallback, an optional field stays `None` and a list stays empty.

Here the start, offset and excluded dates use RFC 3339 syntax. The local time uses Jiff's `FromStr` implementation, which also accepts `08:30`.

```rattle
use rattle_cli::Parser;
use rattle_datetime::{Timestamp, civil::{Date, Time}, fmt::rfc3339, tz::Offset};

#[derive(Parser)]
struct Meeting {
    /// RFC 3339 time, such as 2028-02-29T17:45:00Z
    #[arg(long, value_parser = rfc3339::parse_timestamp)]
    start: Timestamp,
    /// Display offset, such as +02:00
    #[arg(long, value_parser = rfc3339::parse_offset, env = "SCHEDULE_OFFSET")]
    offset: Option<Offset>,
    /// Exclude dates in YYYY-MM-DD form
    #[arg(long, value_parser = rfc3339::parse_date, value_delimiter = ',')]
    skip: Vec<Date>,
    /// Local time for repeats (HH:MM)
    #[arg(long)]
    at: Option<Time>,
}
```

An explicit parser takes priority over `Argument` and `Value`. Without one, the derive uses those implementations first and falls back to `FromStr`. For both `value_parser` and `FromStr`, errors name the argument and point to its help. The CLI discards the parser's error because it may quote private input. Give users a format example in the field comment.

For a manual `Parser`, declare a reusable field with `rattle_cli::Field::<Vec<Date>>::new("skip").value_parser(rfc3339::parse_date)`. Register `field.argument().infer_long().value_delimiter(',')` in `command` and call `field.get(matches)?` in `from_matches`.

An explicit argument wins over the named environment variable, which wins over a default. Environment variables count as explicit input for `needs = "field_name"` and `conflicts_with = "field_name"`. An absent option’s `default_value` does not activate either rule. Use field identifiers at the same command level, including flattened fields. A counting option starts at zero. A count that exceeds the integer field's range is an error.

The [schedule example](examples/schedule.rt) combines [calendar values](../datetime/README.md), a subcommand, global flags and repeated lists. Only this example depends on `//lib/datetime:rattle_datetime`.

```sh
bazelisk run //lib/cli/examples:schedule -- -vv preview \
  --start 2028-02-29T23:00:00Z --offset +02:00 --skip 2028-03-02,2028-03-06
```

## Parse an enum

```rattle
use rattle_cli::{Parser, ValueEnum};

#[derive(ValueEnum)]
enum Format {
    PrettyPrint,
    #[value(name = "ndjson")]
    Records,
}

#[derive(Parser)]
struct Convert {
    #[arg(long, default_value = Format::PrettyPrint.value_name())]
    format: Format,
}
```

`convert --format ndjson` yields `Format::Records`. With no option, the field holds `Format::PrettyPrint`. By default, variant names use kebab case, so the first choice is `pretty-print`. Use `#[value(name = "...")]` to choose a different spelling.

The same names populate help, diagnostics and shell completions. Use `Option<Format>` for an optional choice or `Vec<Format>` for repeated choices. Each variant needs a distinct, nonempty name. The parser catches duplicate names, invalid defaults and conflicting `choices` declarations before reading arguments.

Add `#[arg(long, ignore_case)]` to accept any ASCII casing of a declared choice. This also works with `ValueEnum`, lists, defaults and environment fallbacks. The decoder receives the declared spelling, and names that differ only in ASCII case would be ambiguous, so the parser rejects them. Free text and option names stay unchanged. A manual parser uses `Arg::ignore_case(true)`.

## Combine shared fields and subcommands

```rattle
use rattle_cli::{Completions, Parser};

#[derive(Parser)]
#[command(name = "sync")]
struct Cli {
    #[command(flatten)]
    common: Common,
    #[command(subcommand)]
    command: Operation,
}

#[derive(Parser)]
struct Common {
    #[arg(long)]
    config: Option<String>,
    #[arg(short, long, global)]
    verbose: bool,
}

#[derive(Parser)]
enum Operation {
    Status,
    Remote(Remote),
    Completions(Completions),
}

#[derive(Parser)]
enum Remote {
    List,
    Prune,
}
```

`sync --config team remote list -v` selects `Operation::Remote(Remote::List)` and sets `cli.common.verbose`. `sync help remote list` shows the same help as `sync remote list --help`.

- `flatten` puts a record’s fields at the current level. Use a record without subcommands and give each field at that level a distinct name.
- Each command level accepts one `subcommand` field. A variant can stand alone or wrap another parser. Use `Option<Operation>` when the parent can run without a command. A required command group prints help when invoked with no words.
- Parent options such as `--config` go before the child name. `global` or `global = true` also allows an option anywhere below that level. Defaults, duplicate checks and the order of repeated values are shared across levels. A child cannot reuse an inherited long or short option.
- Put positional arguments on leaf commands. A parent separates its options from the next command by name.

## Generate a manual page

`man::render::<Cli>()?` returns a complete section 1 page as a string. To make it a subcommand, add a unit variant and print the page to stdout.

```rattle
#![dialect(Rust)]

use rattle_cli::{Parser, man};

#[derive(Parser)]
#[command(name = "atlas", version = "2.1", about = "Browse maps")]
enum Cli {
    /// Show a map
    Show(Show),
    /// Print this manual in roff format
    Man,
}

#[derive(Parser)]
struct Show {
    /// Name of the map
    name: String,
    /// Choose a layer
    #[arg(long, env = "ATLAS_LAYER", choices = &["water", "roads"], default_value = "roads")]
    layer: String,
}

fn main() -> u8 {
    Cli::run(|args| match args {
        Cli::Show(map) => {
            println!("{} ({})", map.name, map.layer);
            Ok(())
        }
        Cli::Man => man::print::<Cli>(),
    })
}
```

Run `atlas man | man -l -` to preview the result. For a release build, use the same declarations to write a file.

```rattle
fn write_manual() -> std::io::Result<()> {
    let page = rattle_cli::man::Man::new(Cli::command())
        .manual("Map Tools")
        .example("View the water layer.", "atlas show valley --layer water");
    page.write_to(&mut std::fs::File::create("atlas.1")?)
}
```

The renderer follows nested subcommands and flattened fields. It lists global options once at their declaring command, describes conflicts and requirements, and documents environment variable names. Declared defaults appear in the page. Rendering reads no environment values or clock. Set `.section("8")`, `.date("2026-12-18")` or `.source("Map Suite 2")` to customize the header and footer.

Text and examples are literal. For a custom roff layout, `man::escape(text)` produces one escaped line and `man::bold(text)` quotes and styles an option name. `write_to` validates the definition before writing. An I/O failure may leave partial output.

## Generate shell completions

Handle `Operation::Completions(request)` with `request.print::<Cli>()?`. The [count example](examples/src/main.rt) uses the same pattern.

```sh
bazelisk build //lib/cli/examples:count
./bazel-bin/lib/cli/examples/count text --unit words README.md
./bazel-bin/lib/cli/examples/count -q batch --unit words sum README.md lib/cli/guide.md
./bazel-bin/lib/cli/examples/count help text
bazelisk test //lib/cli/...
bazelisk test //lib/cli/examples:shells_test
```

The final target uses all three installed shells. Generated scripts run locally without starting the application on each Tab press. Choice words in scripts accept ASCII letters, digits and `_+.-`. Load a script for the current session with the matching command below.

```sh
# Bash
source <(./bazel-bin/lib/cli/examples/count completions bash)

# Zsh, after compinit
source <(./bazel-bin/lib/cli/examples/count completions zsh)

# Fish
./bazel-bin/lib/cli/examples/count completions fish | source
```

## Preserve argument order and path bytes

Use `lex::Lexer` when the order of flags changes their meaning, or when inputs can include non-UTF-8 paths. Pass the words after the program name. Long names and values borrow the original `OsStr` bytes.

```rattle
use rattle_cli::lex::{Lexer, Token};
use std::ffi::OsStr;

#[test]
fn ordered_input() {
    let mut words = Lexer::new(&["-vn3", "--output=report", "--", "-file"]);
    assert_eq!(words.next(), Some(Ok(Token::Short('v'))));
    assert_eq!(words.next(), Some(Ok(Token::Short('n'))));
    assert_eq!(words.value(), Ok(OsStr::new("3")));
    assert_eq!(words.next(), Some(Ok(Token::Long(OsStr::new("output")))));
    assert_eq!(words.attached(), Some(OsStr::new("report")));
    assert_eq!(words.next(), Some(Ok(Token::Value(OsStr::new("-file")))));
}
```

After a short or long option, call `value()` for a required value, even when the following word starts with a dash. Use `attached()` to consume only a value in the same word. A standalone `--` or a call to `end_options()` treats later words as operands.

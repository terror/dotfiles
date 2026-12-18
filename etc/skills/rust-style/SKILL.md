---
name: rust-style
description: House style for Rust code — crate layout, snafu error handling, newtypes, small Display helpers, extension traits, CLI structure, lints, and test harnesses. Use this whenever writing, refactoring, reviewing, or doing a style pass over Rust code, adding errors or error variants, adding a subcommand, structuring a new crate, or writing unit and integration tests for a Rust CLI.
---

# Rust house style

The goal is code that is boring to read and easy to extend: many small, single-purpose
types; errors that say exactly what went wrong and where; exhaustive matches so the compiler
points at every place a new variant needs handling; and tests that pin down exact output.

These rules sit on top of the global instructions (no comments, turbofish, `case` test
functions, `foo`/`bar` placeholders, exact assertions). When doing a style pass over an
existing codebase, apply them incrementally and keep behavior identical; run the full lint and
test suite after each step.

## Crate layout

**One type per file, named after the type.** `RelativePath` lives in `src/relative_path.rs`,
`PathError` in `src/path_error.rs`, `Utf8PathExt` in `src/utf8_path_ext.rs`. A flat `src/`
with hundreds of small files is fine and expected. Only nest when a type owns a family of
children, e.g. `src/subcommand/*.rs` or `src/platform/{unix,windows}.rs`.

**lib.rs is the hub.** It holds one big `use` block that imports every crate type and every
commonly used dependency item, then declares all modules alphabetically. Every other module
starts with `use super::*;` (plus any rare, module-specific imports):

```rust
use {
  self::{
    arguments::Arguments,
    error::Error,
    options::Options,
    relative_path::RelativePath,
    subcommand::Subcommand,
  },
  camino::{Utf8Path, Utf8PathBuf},
  clap::Parser,
  snafu::{ErrorCompat, IntoError, OptionExt as _, ResultExt, Snafu, ensure},
  std::{
    collections::{BTreeMap, BTreeSet},
    fmt::{self, Display, Formatter},
    fs, io,
    process::ExitCode,
    str::FromStr,
  },
};

#[cfg(test)]
use std::assert_matches;

#[macro_use]
mod macros;

mod arguments;
mod error;
mod options;
mod relative_path;
mod subcommand;

type Result<T = (), E = Error> = std::result::Result<T, E>;
```

- `main.rs` is a one-liner that calls `crate::run()`. The library exists so integration tests
  can share types; it is not a public API.
- Everything is `pub(crate)` unless integration tests need it. Deny `unreachable_pub`.
- Define result aliases with defaults: `type Result<T = (), E = Error>`, and per-domain ones
  like `type FilesystemResult<T = ()> = Result<T, FilesystemError>;`. Functions that return
  nothing are `-> Result`.
- Crate-wide constants (`const KIB: usize = 1 << 10;`) go in lib.rs; type-specific ones are
  associated constants (`RelativePath::JUNK_NAMES`, `KeyName::DEFAULT`).
- Free helper functions that don't belong to a type go in `src/functions.rs`, imported by name
  in lib.rs.

## Ordering

Keep everything alphabetical so there's never a question of where something goes and diffs
stay small. Enforce it with clippy's `arbitrary_source_item_ordering`:

- `mod` declarations, `use` lists, enum variants, struct fields, impl methods, match arms over
  an enum, derive lists (`#[derive(Clone, Debug, Eq, Hash, Ord, PartialEq, PartialOrd)]`), and
  keys in attributes (`#[arg(help = "…", long, value_name = "HASH")]`).
- Error variant fields too: `actual, backtrace, expected, path`.
- Within a module: `use`, macros, modules, consts/statics, types (enum/struct/trait/impl), fns.
- When order is semantically meaningful (e.g. wire-format discriminants), opt out with
  `#[expect(clippy::arbitrary_source_item_ordering)]` on that item.

## Errors: snafu everywhere

Use snafu for every error type. One top-level `Error` enum for the application, plus small
domain error enums (`PathError`, `HexError`, `FilesystemError`, `ConfigError`) returned by
the types that produce them.

```rust
use super::*;

#[derive(Debug, Snafu)]
#[snafu(context(suffix(false)), visibility(pub(crate)))]
pub(crate) enum Error {
  #[snafu(display("file hash {actual} not equal to expected {expected}"))]
  Assert {
    actual: Hash,
    backtrace: Option<Backtrace>,
    expected: Hash,
  },
  #[snafu(display("failed to get current directory"))]
  CurrentDir {
    backtrace: Option<Backtrace>,
    source: io::Error,
  },
  #[snafu(display("failed to deserialize manifest at `{path}`"))]
  DeserializeManifest {
    backtrace: Option<Backtrace>,
    path: DisplayPath,
    source: serde_json::Error,
  },
  #[snafu(transparent)]
  Filesystem {
    backtrace: Option<Backtrace>,
    source: FilesystemError,
  },
  #[snafu(display("failed to get home directory"))]
  HomeDir { backtrace: Option<Backtrace> },
  #[snafu(display("internal error, this may indicate a bug: {message}"))]
  Internal {
    backtrace: Option<Backtrace>,
    message: String,
  },
}
```

- Always `context(suffix(false))` and `visibility(pub(crate))`. Context selectors are then
  referenced through the module path: `error::HomeDir`, `filesystem_error::Io { path }`. This
  reads well and makes it obvious which enum a selector belongs to.
- Attach context at the call site; never `map_err` into a stringly error:

  ```rust
  let home = dirs::home_dir().context(error::HomeDir)?;

  let manifest = serde_json::from_str(&json).context(error::DeserializeManifest { path })?;

  ensure! {
    hash == expected,
    error::Assert { actual: hash, expected },
  }

  return Err(error::EntryMismatch { count }.build());
  ```

- Write `ensure!` with braces and the selector on its own line, as above.
- Name variants for *what failed*, not the underlying type: `DatabaseOpen`, `BindListener`,
  `DecodeResponse`. Give related ones a common prefix so they sort together (`ImageDecodeJpeg`,
  `ImageDecodePng`, `ImageExif`).
- Messages are lowercase with no trailing period and put names in backticks:
  `"`{path}` already exists"`, `"failed to bind listener to {address}"`. Don't repeat the
  source error's text; the cause chain prints it.
- Every top-level variant carries `backtrace: Option<Backtrace>` (captured only when
  `RUST_BACKTRACE` is set). Domain error enums usually don't, and derive `PartialEq` so tests
  can compare them exactly.
- Use `#[snafu(transparent)]` to embed a domain error that already has a good message.
- Store paths in errors as a `DisplayPath` newtype with `impl<T: AsRef<str>> From<T>`, so
  selectors accept `&Utf8Path`, `&str`, or `Utf8PathBuf` without conversion noise.
- For a third-party error that has only one sensible meaning, write a `From` impl using
  `IntoError` so `?` works directly:

  ```rust
  impl From<walkdir::Error> for Error {
    fn from(source: walkdir::Error) -> Self {
      WalkDir {}.into_error(source)
    }
  }
  ```

- Have an `Internal { message }` variant for invariant violations, plus a constructor
  `fn internal(message: impl Into<String>) -> Self`.
- Put error-derived behavior on the enum: `fn code(&self) -> Option<i32>`,
  `fn context(&self) -> Option<&Token>`, `fn causes(&self) -> Vec<Cause>`,
  `fn print_message(&self) -> bool`. Callers ask the error; they don't match on it.
- For errors tied to a source location, split position and kind:
  `struct CompileError { kind: CompileErrorKind, token: Token }`. The kind enum stays a plain
  list of what went wrong; rendering adds the context.

### Reporting

`run()` is the only place that prints errors. It prints `error: {err}` styled, then the cause
chain from `ErrorCompat::iter_chain().skip(1)` as a tree, then the backtrace if captured, and
returns `ExitCode::FAILURE`:

```rust
pub fn run() -> ExitCode {
  if let Err(err) = Arguments::parse().run() {
    let style = Style::stderr();

    eprintln!("{}: {}", "error".style(style.error()), err.style(style.message()));

    let causes = err.causes();
    for (i, cause) in causes.iter().enumerate() {
      eprintln!(
        "       {}─ {cause}",
        if i == causes.len() - 1 { '└' } else { '├' },
      );
    }

    if let Some(backtrace) = err.backtrace()
      && backtrace.status() == BacktraceStatus::Captured
    {
      eprintln!();
      eprintln!("backtrace:");
      eprintln!("{backtrace}");
    }

    return ExitCode::FAILURE;
  }

  ExitCode::SUCCESS
}
```

Never `unwrap` anything that depends on user input, the filesystem, or the network.
`unwrap()` is fine for invariants the type system can't see (re-parsing a value you already
validated); where an `unwrap` doesn't fit, use `unreachable!("…")` with a message stating the
invariant.

## Filesystem and I/O wrappers

Don't call `std::fs` directly from business logic. Put thin wrappers in `src/filesystem.rs`
that attach the path to every error, and add the variants you keep reinventing:

```rust
pub(crate) fn read_to_string(path: &Utf8Path) -> FilesystemResult<String> {
  fs::read_to_string(path).context(filesystem_error::Io { path })
}

pub(crate) fn read_to_string_opt(path: &Utf8Path) -> FilesystemResult<Option<String>> {
  match fs::read_to_string(path) {
    Err(err) if err.kind() == io::ErrorKind::NotFound => Ok(None),
    result => result.map(Some).context(filesystem_error::Io { path }),
  }
}
```

Same idea for processes (a `CommandExt` trait with `status_ext` / `output_guard_stdout`
returning typed errors that carry the program name) and HTTP responses (`ReqwestResponseExt`).

Use `camino`'s `Utf8Path` / `Utf8PathBuf` everywhere. Decode a `Path` to UTF-8 once at the
boundary and return an error if it isn't valid; never convert lossily.

Shadow `print!` and `println!` with macros in `src/macros.rs` that write to stdout, ignore
`BrokenPipe`, and propagate other errors with `?`. Add a `warn!` macro that prints a styled
`warning: …` to stderr.

## Newtypes: parse, don't validate

Any string or number with rules gets a newtype. Validation happens once, in `FromStr` (or
`TryFrom`), returning a specific domain error. After that the value is trusted and methods can
rely on the invariant.

```rust
#[derive(Clone, Debug, DeserializeFromStr, Eq, Hash, Ord, PartialEq, PartialOrd, SerializeDisplay)]
pub(crate) struct RelativePath(String);

impl RelativePath {
  pub(crate) fn filename(&self) -> &str {
    self.0.rsplit('/').next().unwrap()
  }

  pub(crate) fn parent(&self) -> Option<Self> {
    self
      .0
      .rsplit_once('/')
      .map(|(parent, _filename)| parent.parse().unwrap())
  }
}

impl Display for RelativePath {
  fn fmt(&self, f: &mut Formatter) -> fmt::Result {
    Display::fmt(&self.0, f)
  }
}

impl FromStr for RelativePath {
  type Err = PathError;

  fn from_str(s: &str) -> Result<Self, Self::Err> {
    if s.is_empty() {
      return Err(PathError::Empty);
    }

    if s.starts_with('/') {
      return Err(PathError::LeadingSlash);
    }

    Ok(Self(s.into()))
  }
}
```

- Serialize through the string form with `serde_with`'s `DeserializeFromStr` /
  `SerializeDisplay` so there's exactly one parser.
- Add `AsRef<str>`, `AsRef<Utf8Path>`, and `PartialEq<&str>` (so tests read
  `assert_eq!(path, "foo/bar")`) where useful. Avoid `Deref` to the inner type except for
  genuine "is-a" wrappers (e.g. a `Name` that derefs to the `Token` it wraps).
- Fixed regexes live in `src/re.rs` as anchored `LazyLock<Regex>` statics built by a tiny
  macro:

  ```rust
  macro_rules! re {
    { $name:ident, $pattern:literal } => {
      pub(crate) static $name: LazyLock<Regex> =
        LazyLock::new(|| concat!("^(?:", $pattern, ")$").parse().unwrap());
    }
  }

  re! { KEY_NAME, r"[0-9a-z]+(-[0-9a-z]+)*" }
  ```

## Small Display types instead of format logic

When output needs a little logic, make a tiny type that implements `Display` and use it inside
`format!` or `#[snafu(display)]`, rather than building strings by hand. Each gets its own file
and a unit test.

- `Count::new(n, "file")` renders `1 file` / `2 files`; `Count::irregular` for odd plurals.
- `List::or(items)` / `List::and_ticked(items)` render `a, b, or c` / `` `a`, `b`, and `c` ``.
- `Enclosure::tick(value)` wraps a value in backticks.
- `DisplayPath`, `DisplayDuration`, `DisplayBitrate`, … for units and formats.
- An extension trait returning a display adapter when the type is foreign:
  `(5..=9).display()` renders `5 to 9`.

For colored output, don't thread `bool`s around. Use a `Copy` `Style` value built from the
stream (`Style::stderr()`, `Style::stdout()`), honoring `NO_COLOR` and `FORCE_COLOR`, with
semantic builder methods (`style.error()`, `style.good()`, `style.message()`) of the form
`fn error(self) -> Self { Self { inner: self.inner.red(), ..self } }`. For types that render
differently in color, add a `ColorDisplay` trait with `fn fmt(&self, f, color)` and a
`color_display(color)` adapter.

## Extension traits

When you want a method on a foreign type, write `trait FooExt` in `src/foo_ext.rs` and import it
in lib.rs, instead of a free function. Keep them small and tested.

```rust
pub(crate) trait Utf8PathExt {
  fn containing_dir(&self) -> &Utf8Path;
}

impl Utf8PathExt for Utf8Path {
  fn containing_dir(&self) -> &Utf8Path {
    let parent = self.parent().unwrap();

    if parent.as_str().is_empty() {
      Utf8Path::new(".")
    } else {
      parent
    }
  }
}
```

Recurring ones worth having: `OptionExt::replace_none` (`#[track_caller]`, asserts the option
was `None`, then sets it; good for builders that must not be configured twice), `CommandExt`,
`IteratorExt`, `Ordinal` (0-based index to 1-based).

## CLI structure

```text
src/arguments.rs      #[derive(Parser)] struct Arguments { options, subcommand }
src/options.rs        global flags + methods that interpret them
src/subcommand.rs     enum Subcommand, one variant per subcommand, fn run
src/subcommand/*.rs   one struct per subcommand: its flags and its run()
```

```rust
#[derive(Parser)]
pub(crate) struct Arguments {
  #[command(flatten)]
  options: Options,
  #[command(subcommand)]
  subcommand: Subcommand,
}

impl Arguments {
  pub(crate) fn run(self) -> Result {
    self.subcommand.run(self.options)
  }
}

#[derive(clap::Subcommand)]
pub(crate) enum Subcommand {
  #[command(about = "Print file hash")]
  Hash(hash::Hash),
  #[command(about = "Verify manifest")]
  Verify(verify::Verify),
}

impl Subcommand {
  pub(crate) fn run(self, options: Options) -> Result {
    match self {
      Self::Hash(hash) => hash.run(options),
      Self::Verify(verify) => verify.run(options),
    }
  }
}
```

- Adding a subcommand means one new file, one variant, one match arm, and one test file. That's
  the extensibility test for any abstraction: a new case should touch a small, obvious set of
  places, and the compiler should find all of them.
- Each subcommand's `run` consumes `self`, reads top to bottom, uses early returns and
  `ensure!`, and prints with the crate's `println!`.
- `Options` owns interpretation of global flags: `options.data_dir()?`,
  `options.hash_file(path)`, `options.unstable(UnstableFeature::Foo)?` (gate unstable features
  behind a flag plus env var and a dedicated error).
- Every flag has `help = "…"` in sentence case without a trailing period, referring to values as
  `<NAME>`. Add `env = "APP_FOO"` and `value_hint` where they help. Help strings shared between
  subcommands become `const FOO_HELP: &str`.
- Shell completions via `clap_complete::CompleteEnv` at the top of `run`.

## Enums and matching

- Prefer exhaustive `match` with every variant written out over `_ =>`, so adding a variant is
  a compile error at every site that cares. Use `_` only when the default is genuinely right for
  all future variants (e.g. `Error::code()`).
- Destructure structs fully (`let Walk { empty, entries, subpackages } = Walk::new(…)?;`) so a
  new field forces a decision.
- Use strum for the boilerplate: `EnumIter` for listing; `IntoStaticStr`, `Display`, and
  `EnumString` with `serialize_all = "kebab-case"` for names; `EnumDiscriminants` when you need
  a fieldless twin of a data-carrying enum.
- Cross-platform code: a `PlatformInterface` trait, a unit `struct Platform;`, and
  `#[cfg(unix)] mod unix;` / `#[cfg(windows)] mod windows;` each implementing it. Small cases
  can be paired `#[cfg(unix)]` / `#[cfg(not(unix))]` functions with the same signature.

## Everyday code

- Small functions, early returns, `let … else`, and let-chains (`if let Some(x) = a && cond`).
- Immutable bindings initialized from `if` / `match` expressions.
- Iterator chains when they read cleanly; a plain `for` loop when there are side effects or
  early exits.
- `BTreeMap` / `BTreeSet` by default for deterministic output; `HashMap` only when order never
  leaks.
- Name things for what they are in the domain (`Manifest`, `Fingerprint`, `Loader`,
  `Packager`), not for patterns (`ManifestManager`, `Helper`, `Utils`).
- Builders take and return `self`; each setter is a few lines at most.
- `#[expect(lint)]` instead of `#[allow(lint)]`, so stale suppressions fail the build.

## Tooling

`rustfmt.toml`:

```toml
edition = "2024"
max_width = 100
newline_style = "Unix"
tab_spaces = 2
use_field_init_shorthand = true
use_try_shorthand = true
```

`Cargo.toml` lints (deny `all` and `pedantic`, then allow the noisy ones):

```toml
[lints.clippy]
all = { level = "deny", priority = -1 }
arbitrary_source_item_ordering = "deny"
enum_glob_use = "allow"
large_enum_variant = "allow"
missing_errors_doc = "allow"
missing_panics_doc = "allow"
must_use_candidate = "allow"
needless_pass_by_value = "allow"
pedantic = { level = "deny", priority = -1 }
result_large_err = "allow"
similar_names = "allow"
struct_excessive_bools = "allow"
too_many_lines = "allow"
wildcard_imports = "allow"

[lints.rust]
unreachable_pub = "deny"
```

`clippy.toml`:

```toml
source-item-ordering = ['enum', 'impl', 'module', 'struct', 'trait']

module-item-order-groupings = [
  ["use",              ["use"]],
  ["macros",           ["macro", "test_binder_constraints"]],
  ["modules",          ["extern_crate", "mod", "foreign_mod"]],
  ["global_asm",       ["global_asm"]],
  ["UPPER_SNAKE_CASE", ["static", "const"]],
  ["PascalCase",       ["ty_alias", "enum", "struct", "union", "trait", "trait_alias", "impl"]],
  ["lower_snake_case", ["fn"]],
]

module-items-ordered-within-groupings = ["use", "macros", "global_asm", "lower_snake_case"]
```

A `bin/forbid` script that fails CI on `dbg!` or `todo`:

```bash
#!/usr/bin/env bash

set -euo pipefail

! rg --glob '!bin/forbid' --ignore-case 'dbg!|todo' .
```

A justfile with watch-driven inner loops and a `ci` recipe that mirrors CI exactly:

```just
watch +args='check':
  cargo watch --clear --exec '{{ args }}'

check: (watch 'check --all --all-targets')

test *args: (watch f'test --all --all-targets {{ args }}')

clippy: (watch 'clippy --all --all-targets -- --deny warnings')

ci: lint
  cargo test --workspace

lint:
  cargo clippy --workspace --all-targets -- --deny warnings
  ./bin/forbid
  cargo fmt --all -- --check

fmt:
  cargo fmt --all
```

Release profile: `codegen-units = 1`, `lto = true`.

## Testing

### Unit tests

Inline `#[cfg(test)] mod tests { use super::*; … }` at the bottom of the file that defines the
thing. Every small type (`Count`, `List`, newtypes, ext traits) gets a test of its exact output.
Test parse errors by comparing the whole error value, which is why domain errors derive
`PartialEq`:

```rust
#[test]
fn from_str_errors() {
  #[track_caller]
  fn case(path: &str, expected: PathError) {
    assert_eq!(path.parse::<RelativePath>().unwrap_err(), expected);
  }

  case("", PathError::Empty);
  case("/", PathError::LeadingSlash);
  case("foo/", PathError::TrailingSlash);
}
```

Test error messages directly with `error.to_string()` when the `display` logic is non-trivial.
Shared test helpers (`tempdir()`, fixture builders) live in a `#[cfg(test)] mod test;` and are
imported in lib.rs under `#[cfg(test)] use { … };`.

### Integration tests

One integration test binary: `tests/lib.rs` (with `autotests = false` and a `[[test]]` entry)
holding the shared imports, constants, and helper functions, plus one file per subcommand
mirroring `src/subcommand/`. Tests drive the real binary through a fluent `Test` builder:

```rust
#[test]
fn assert_failure() {
  Test::new()
    .touch("foo")
    .args(["hash", "foo", "--assert", ZEROS])
    .stderr(&format!("error: file hash {EMPTY_HASH} not equal to expected {ZEROS}\n"))
    .failure();
}
```

The builder:

- Owns a `TempDir`, runs the binary with it as the working directory, and pins env vars (data
  dir, color) so tests are hermetic.
- Setup methods: `write(path, contents)` (unindented), `touch`, `create_dir`, `env`, `stdin`,
  `current_dir`, `args`.
- Expectation methods: `stdout`, `stderr`, `stdout_regex` (anchored as `^(?s)…$`),
  `assert_file(path, contents)`, `assert_absent(path)`. Each expectation can be set only once
  (`assert!(map.insert(..).is_none())`, `replace_none`), so a test can't silently overwrite
  itself.
- Expected output is an enum,
  `enum Expected { Check(fn(&str)), Empty, Regex(Regex), String(String) }`, with a
  `check(&self, actual, name)` method. Unset stdout/stderr means *must be empty*.
- Terminal methods `success()` / `failure()` / `status(code)` are `#[track_caller]`, run the
  command, check everything, and return a fresh `Test` on the same tempdir so a second
  invocation can be chained.
- Uses `pretty_assertions::assert_eq` inside the harness for readable diffs.
- The struct is `#[must_use]` so a test that forgets `.success()` gets a warning.

Add a test that extracts command examples from the README and docs and checks each one parses
with `Arguments::try_parse_from`, so docs can't drift from the CLI.

## Style pass checklist

When asked for a style pass over a Rust codebase, work through these in order, one
reviewable step at a time, keeping tests green:

1. Tooling: rustfmt.toml, clippy lints, clippy.toml ordering, `bin/forbid`, justfile
   `ci` / `lint`. Fix what they flag.
2. Layout: one type per file, lib.rs hub with `use super::*`, `pub(crate)`, result aliases.
3. Errors: convert `anyhow` / `thiserror` / `Box<dyn Error>` / `String` errors to snafu, add
   context at every `?`, add filesystem wrappers, make `run()` the single reporting point.
4. Types: replace validated strings with newtypes, ad-hoc formatting with Display helpers, and
   free functions on foreign types with ext traits.
5. Structure: subcommand per file, `Options` methods, exhaustive matches, platform trait.
6. Tests: unit tests for every small type, integration `Test` builder, exact output assertions.

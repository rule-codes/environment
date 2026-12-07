# environment

Use this package when your code reads or sets process environment variables, wants a test or task to see different values without changing the real environment, or loads a dotenv file. Start from `Environment.read`, `Environment.write` and `Environment.overlay(_:perform:)`, and from `Environment.Snapshot` and `Environment.Dotenv` for values held apart from the process. Library code that reports an issue to the running test uses `Test.Issue.report()` from `Environment Test`, behind the trait `Test`; `Environment Test Apple`, behind the trait `TestApple`, delivers those issues to Swift Testing. `Environment Interface`, behind the trait `Interface`, gives a test value for an operation of an `@Interface` that a test does not expect: `Interface.Unimplemented.value(output:failure:operation:)`. With the trait `Dependency`, `Environment Dependency` adds `Dependency.Values.environment` for the package dependency.

## Laws

- Every read and write through this package takes one process-wide lock, so its callers never race on the environment. Code that calls the system functions directly is not covered.
- `Environment.read.all()` decodes names and values lossily: bytes that aren't valid UTF-8 become U+FFFD instead of trapping.
- `Environment.overlay(_:perform:)` changes what `Environment.task` reads in that scope and in its child tasks. `Environment.read` and other tasks still see the real environment. An overlay can add or replace values but can't unset one, and an inner overlay replaces the outer one rather than adding to it.
- `Environment.Snapshot.current()` copies the real environment. `Environment.Snapshot.effective()` copies it with the current overlay applied.
- `Environment.write` overwrites an existing value.
- `Environment.Snapshot.bool(_:)` reads `1`, `true`, `yes` and `on` as true and `0`, `false`, `no` and `off` as false, ignoring case. Anything else is nil. `Environment.Snapshot.url(_:)` returns the text as it is, unchecked.
- Merging into a snapshot sets each key with a value and removes each key whose value is nil.
- `Environment.Dotenv.init(parsing:)` skips blank lines and lines starting with `#`, accepts an `export ` prefix, and normalizes CRLF line endings. A key starts with a letter or underscore and continues with letters, digits, underscores, dots and hyphens. Spaces around the key and around an unquoted value are trimmed.
- An unquoted value runs to the end of the line, `#` included. A double-quoted value understands `\n`, `\r`, `\t`, `\\` and `\"` and refuses any other escape. A single-quoted value is taken literally. Both quoted forms may span lines, and after the closing quote only a comment may follow.
- Variables in values are not expanded. When a key appears twice, the later value wins.
- A parse error carries the line on which the record starts, except an invalid escape, which carries the line of the escape.
- `Test.Issue.report()` goes to the adapter that `Test.Issue.record` holds. The first report looks the adapter up once, by its C name `swift_issue_reporting_install`; with none, the issue's description is printed. `Test.isTesting` is true when an adapter is linked or the process is a test runner.
- `Interface.Unimplemented.value(output:failure:operation:)` reports one issue that names the operation, each time it is called. It exists only for an output with a lawful empty value: `Void`, and an `AsyncStream` or `AsyncThrowingStream`, which finishes at once. No domain value and no typed error is invented.
- With the trait `Dependency`, `Dependency.Values.environment`, from `Environment Dependency`, is the process's effective environment (`Environment.Snapshot.effective()`) when live, and an empty snapshot in tests, so a test sets the variables it reads. On WASI the live value is empty too.

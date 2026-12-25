# trace-tail

Trace Tail is a small shell utility for reading newline-delimited JSON traces in a terminal. It is aimed at quick inspection during local development, where opening a full log viewer is slower than piping a file through a formatter.

The helpers are deliberately line-oriented. They do not attempt to validate every JSON construct; they extract the fields that most trace records expose and leave deeper analysis to a real parser.

## Behavior

- Reads one JSON object per line from standard input.
- Prints selected fields as `key=value` pairs separated by two spaces.
- Filters records below `--min-level` using debug, info, warn, and error ranks.
- Stops after `--limit` matching records, so a long stream stays readable.
- Sends non-object lines to standard error and continues with the next line.
- Loads defaults from `config/trace-tail.json` when the file exists.
- The JSON config file is optional; missing or partial values fall back to built-in defaults.
- Accepts `--fields` to override the default field order.

## Usage

```sh
./bin/trace-tail --min-level warn --fields timestamp,level,event < traces.jsonl
```

Example input:

```json
{"timestamp":"2025-02-01T10:00:00Z","level":"info","event":"start","service":"api"}
{"timestamp":"2025-02-01T10:00:01Z","level":"error","event":"request.failed","service":"api"}
```

Example output:

```text
timestamp=2025-02-01T10:00:01Z  level=error  event=request.failed
```

## Caveats

- This is not a complete JSON parser. Nested objects and arrays are not flattened.
- Escaped quotes inside string values may end a field early.
- Field names are matched literally and are intended for stable trace schemas.
- The script depends on bash, sed, tr, and standard Unix text tools.

## Tests

```sh
./tests/run.sh
```

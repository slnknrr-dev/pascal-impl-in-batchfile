# Batch Programming CV

What the author of `pascal-impl-in-batchfile` can do, with evidence from the
project. The Pascal side of the same work is described in
[PASCAL_CV.md](PASCAL_CV.md).

The project is a Pascal compiler written as one 7,300-line batch file. It
compiles ISO 7185 and Turbo Pascal (including units and 5.5 objects) into
standalone `.bat` programs that run on a stock `cmd.exe`. The suite has 97
Pascal test programs, among them a JSON/YAML/TOML toolkit and a PNG decoder and
encoder. It uses no PowerShell, .NET, VBScript, JScript or downloaded tools.

## Summary

- Expert knowledge of `cmd.exe`: parsing phases, delayed expansion, block
  parsing, `for` variants, redirection, and the edge cases of each.
- Compiler construction: lexer, recursive descent parser, symbol tables,
  constant folding, code generation, a call-graph pass, and a virtual machine
  for recursion.
- Runtime engineering under hard limits: decimal floating point on 32-bit
  integers, a heap made of environment variables, byte-exact binary I/O,
  stream decoding.
- Performance work driven by measurement rather than guesses.
- Disciplined testing and version control: a regression test for every bug
  that a test can reproduce, focused commits, bisecting, A/B measurements.

## cmd.exe internals

| Skill | Evidence |
|-------|----------|
| Knows which code `cmd` parses once and which it re-reads, and designs around it | Every routine is one parenthesized block; no `goto` inside routines ([lesson 00](PASCAL_00_BASICS_HELLO_BATCHFILE_LESSON.md), [lesson 03](PASCAL_03_CONTROL_BRANCHES_BATCHFILE_LESSON.md)) |
| Uses parse-time `%var%` and run-time `!var!` expansion deliberately | Frame numbers baked into a block with `F%SP%_x` give recursion without indirection ([lesson 05](PASCAL_05_ROUTINES_PROCEDURES_BATCHFILE_LESSON.md)) |
| Builds early-exit loops from a construct that cannot exit early | Six nested `for /l` loops of 16 with a guard on each level: 16.7 million iterations, about 100 wasted tests after exit ([lesson 04](PASCAL_04_CONTROL_LOOPS_BATCHFILE_LESSON.md)) |
| Handles every character safely | String constants in self-read `::@K` data lines; `!`, `^`, `"`, `%`, `&`, `<`, `>`, `\|` and LF all survive ([lesson 07](PASCAL_07_DATA_STRINGS_BATCHFILE_LESSON.md)) |
| Knows the traps that cost others days | Carets eaten in lines with `!`; case-insensitive names that make `@OA` and `@Oa` one variable; `for /f` skipping a lone LF; `set /p` not splitting bare LF; same `%RANDOM%` for processes started in the same second |
| Uses stock tools as building blocks | `findstr` for self-reading data, `find /n` to normalize line ends and keep empty lines, `certutil -encodehex/-decodehex` for raw bytes, `forfiles` and `copy /z` to obtain control characters |

## Compiler construction

| Skill | Evidence |
|-------|----------|
| Lexer for a full language | `:lex` in `pc.bat`: identifiers, keywords, decimal and `$` hex integers, reals with exponents, strings with `#nn` control characters, `{ }`, `(* *)` and `//` comments, `-tokens` dump |
| Recursive descent parser with full Pascal precedence | `:expr`, `:stmt`, `:block`; an expression stack that folds constants and keeps simple variables symbolic ([lesson 02](PASCAL_02_BASICS_EXPRESSIONS_BATCHFILE_LESSON.md)) |
| Designator parsing for arbitrary chains | `:desig` handles `a[i].f^.g[j]` and `f(x)^.next^.name` |
| Whole-program analysis | `:cgscan` builds the call graph of sibling routines, computes transitive closure and groups mutually recursive routines |
| Code generation for a hostile target | Structured output only; VM mode for recursion with segments, a program counter and explicit return labels ([lesson 06](PASCAL_06_ROUTINES_RECURSION_BATCHFILE_LESSON.md)) |
| Separate units without a linker | Token splicing with `forward` headings and init procedures ([lesson 11](PASCAL_11_MODULES_OBJECTS_BATCHFILE_LESSON.md)) |
| Object orientation | Turbo Pascal 5.5 objects: inheritance, virtual methods through a table kept in data lines, constructors, `inherited` |
| Broad language coverage | ISO 7185 (conformant arrays, procedural parameters, buffer variables, non-local `goto`), Turbo Pascal 3 and 5.5 extensions, `{$mode tp}` 16-bit integers, `{$R+}` range checks |

## Runtime engineering

| Skill | Evidence |
|-------|----------|
| Numeric algorithms under tight limits | Decimal floating point `mantissa:exponent` with 8 digits on 32-bit `set /a`: 4+4 digit split multiplication, long division, Newton square root, Turbo Pascal output format ([lesson 08](PASCAL_08_DATA_REALS_BATCHFILE_LESSON.md)) |
| Data structures without memory | Arrays and records as variable families, a heap of numbered cells, sets as member strings with substitution tests ([lesson 09](PASCAL_09_DATA_STRUCTURES_BATCHFILE_LESSON.md)) |
| String algorithms without built-ins | 13-step binary search for `length`, a code lookup for `ord` that handles every special character ([lesson 07](PASCAL_07_DATA_STRINGS_BATCHFILE_LESSON.md)) |
| Byte-exact binary I/O from a text shell | Typed files serialized at compile time and stored through `certutil` hex ([lesson 10](PASCAL_10_IO_FILES_BATCHFILE_LESSON.md)) |
| Line input with any line ends | A buffered line reader that splits LF-only input and joins lines across 1023-byte blocks |
| Concurrency safety | Atomic private temp folders with `md` and retry, after finding a real race between parallel compiles |

## Programs written for the compiler

Large test programs written in ordinary Pascal style, which found ten compiler
bugs between them:

- `jsonu.pas`: a JSON tree, parser, compact and pretty printers.
- `json.pas`: queries, statistics and tree transformations.
- `yaml.pas`: YAML to JSON and back, with a round-trip check.
- `toml.pas`: TOML to JSON, covering tables, arrays of tables, and all string
  and integer forms.
- `pngfx.pas`: PNG chunk walk with CRC-32, zlib inflate (stored, fixed and
  dynamic Huffman), scanline filters 0–4, seven image effects, and a PNG
  encoder with Adler-32 ([lesson 12](PASCAL_12_CAPSTONE_PNGFX_BATCHFILE_LESSON.md)).
- `c_pl0.pas`: a PL/0 compiler and interpreter in the style of Wirth.

Outside the suite, `examples/hl.pas` is a Pascal syntax highlighter written in
Pascal. It colors Pascal source in the console through `Crt` and ANSI escape
sequences ([lesson 13](PASCAL_13_CAPSTONE_HIGHLIGHT_BATCHFILE_LESSON.md)).

## Performance engineering

- Measured the costs before designing: a command inside a block 10–110 µs, a
  line read from the file about 0.3 ms, `goto` about 1 ms plus a scan, `call`
  about 4 ms plus a scan, `for /l` copying its body every iteration.
- Found and removed the compiler's main time sink: inner loops that kept
  spinning after their exit condition, fixed by guarding every nesting level.
- Turned hot helpers into macros expanded inline instead of `call`s.
- Investigated an apparent 2.8× slowdown by rebuilding the same program with
  four compiler versions and running them one after the other (553 s against
  557 s), proving that the cause was machine load and not a regression.

## Engineering practice

- **Regression tests.** The suite runs each program against a stored expected
  output and standard input: 97 programs, including 59 short programs in the
  style of textbook exercises, used to measure how much ordinary Pascal
  compiles. Every bug that a test can reproduce has one.
- **Bisecting.** Found the 64-declarations limit by halving `toml.pas` until
  only the count of declarations remained as the difference.
- **Readable history.** A fix lands together with its regression test, in a
  commit whose message explains the cause.
- **A design and failure log.** Every bug, wrong assumption and measurement is
  written down, including the author's own mistakes.
- **Honest documentation.** Limits are listed next to features, and the course
  shows real compiler output, checked by compiling every example.

## Constraints accepted on purpose

Everything runs on what ships with Windows. No PowerShell, no .NET compiler,
no VBScript or JScript, no curl, no downloaded binaries. Besides `cmd` itself,
the compiler and the programs it generates use only `findstr`, `find`,
`certutil` and `forfiles`, all part of Windows.

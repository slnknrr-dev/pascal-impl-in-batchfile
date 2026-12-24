# pascal-impl-in-batchfile

A Pascal compiler written in pure Windows batch. `pc.bat` translates a Pascal
program (ISO 7185, Turbo Pascal 3 extensions, units and Turbo Pascal 5.5
objects) into a standalone `.bat` file that runs in a stock `cmd.exe`.

No PowerShell, no .NET, no VBScript/JScript, no downloaded tools. The compiler
and the programs it generates use only `cmd.exe` and utilities that ship with
Windows: `findstr`, `find`, `certutil` (binary files) and `forfiles` (control
characters).

Tested on Windows 11. Colors from `Crt` (ANSI escape sequences) need Windows 10
or later.

## Quick start

```bat
pc.bat hello.pas            &rem writes hello.bat next to the source
pc.bat hello.pas out.bat    &rem explicit output name
pc.bat -tokens hello.pas    &rem dump the token stream
hello.bat
```

```pascal
program Hello;
begin
  writeln('Hello, World!');
end.
```

Real programs work too: the test suite includes a PL/0 compiler, a JSON, YAML
and TOML toolkit, and a PNG decoder, effects processor and encoder, all written
in ordinary Pascal and run as batch files.

For a quick demonstration, `examples\hl.pas` is a Pascal syntax highlighter
written in Pascal. Compiled to `hl.bat`, it prints Pascal source in color in
the console, its own source included:

```bat
pc.bat examples\hl.pas
examples\hl.bat examples\hl.pas
```

## Documentation

- **Course:** fourteen lessons that show, construct by construct, the batch
  code the compiler emits and why it has that shape.

  | # | Lesson |
  |---|--------|
  | 00 | [Basics · Hello](PASCAL_00_BASICS_HELLO_BATCHFILE_LESSON.md): layout of a generated file |
  | 01 | [Basics · Variables](PASCAL_01_BASICS_VARIABLES_BATCHFILE_LESSON.md) |
  | 02 | [Basics · Expressions](PASCAL_02_BASICS_EXPRESSIONS_BATCHFILE_LESSON.md) |
  | 03 | [Control · Branches](PASCAL_03_CONTROL_BRANCHES_BATCHFILE_LESSON.md) |
  | 04 | [Control · Loops](PASCAL_04_CONTROL_LOOPS_BATCHFILE_LESSON.md): loops without `goto` |
  | 05 | [Routines · Procedures](PASCAL_05_ROUTINES_PROCEDURES_BATCHFILE_LESSON.md): frames and `var` parameters |
  | 06 | [Routines · Recursion](PASCAL_06_ROUTINES_RECURSION_BATCHFILE_LESSON.md): the VM mode |
  | 07 | [Data · Strings](PASCAL_07_DATA_STRINGS_BATCHFILE_LESSON.md) |
  | 08 | [Data · Reals](PASCAL_08_DATA_REALS_BATCHFILE_LESSON.md): decimal floating point |
  | 09 | [Data · Structures](PASCAL_09_DATA_STRUCTURES_BATCHFILE_LESSON.md): arrays, records, pointers, sets |
  | 10 | [I/O · Files](PASCAL_10_IO_FILES_BATCHFILE_LESSON.md): stdin, text and binary files |
  | 11 | [Modules · Objects](PASCAL_11_MODULES_OBJECTS_BATCHFILE_LESSON.md): units and virtual methods |
  | 12 | [Capstone · PNG effects](PASCAL_12_CAPSTONE_PNGFX_BATCHFILE_LESSON.md) |
  | 13 | [Capstone · Highlighter](PASCAL_13_CAPSTONE_HIGHLIGHT_BATCHFILE_LESSON.md): a Pascal lexer with colored output |

- **[BATCHFILE_CV.md](BATCHFILE_CV.md):** the batch programming and compiler
  skills this project demonstrates, with references to the code.
- **[PASCAL_CV.md](PASCAL_CV.md):** the Pascal side: the supported subset and
  its exact semantics, the programs written in it, and `examples/hl.pas`.

## What works

- **Declarations:** `const` (including typed constants and array/record
  initializers), `type`, `var`, nested `procedure`/`function`, `forward`,
  `label`.
- **Types:**
  - `integer` (32-bit), `longint`, `byte`, `word`, `shortint`, `smallint`,
    `boolean`, `char`, enumerations, subranges;
  - `string`, `string[n]`, `real`;
  - multi-dimensional `array`, dynamic `array of T` with `setlength`, open array
    parameters;
  - `record` (variant parts flattened), pointers (`^T`, `new`, `dispose`,
    `nil`), `set of`;
  - `text`, `file of T`, untyped files.
- **Statements:** assignment, `if`, `case` (lists, ranges, `else`/`otherwise`),
  `while`, `repeat`, `for ... to/downto`, `with`, `break`, `continue`, `exit`,
  `halt`, `goto` to labels of the outermost `begin ... end` of a routine,
  including non-local `goto` out of nested routines.
- **Routines:** value, `var` and `const` parameters; recursion with no depth
  limit, including mutual recursion; nested routines with access to outer
  locals; function results by name or `Result`; procedural and functional
  parameters.
- **Expressions:**
  - full Pascal precedence: `div`, `mod`, `and`, `or`, `xor`, `not`, `shl`,
    `shr`, `in`;
  - string concatenation and comparison;
  - real arithmetic mixed with integers;
  - typecasts (`Longint(x)`, `Byte(x)`, `Char(x)`, user types);
  - dereferenced function results (`Find(k)^.next^.name`).
- **I/O:**
  - `write` and `writeln` with `:width` and `:width:decimals`;
  - `read`, `readln`, `eof`, `eoln`;
  - text files: `assign`, `reset`, `rewrite`, `append`, `close`, `erase`;
  - typed and untyped binary files (`read`, `write`, `seek`, `filesize`,
    `filepos`, `blockread`, `blockwrite`), stored byte-exact;
  - sources, units, text files and standard input may use CRLF or LF line
    ends.
- **ISO 7185:** strings as `packed array of char`, conformant array parameters,
  `pack`/`unpack`, buffer variables (`input^`, `f^`) with `get`/`put`,
  character input with `eoln`/`eof`.
- **Turbo Pascal:**
  - `string[n]` (truncated on assignment, `s[0]`), `ParamCount`, `ParamStr`;
  - `Lo`, `Hi`, `Swap`, `absolute` (alias of another variable), `sizeof`;
  - control characters `#1`..`#31`;
  - `{$mode tp}` (16-bit `integer`), `{$R+}` (array range checks).
- **Units:** `uses X` compiles `X.pas` from the program folder (interface with
  types, objects and routines, implementation, initialization part, nested
  `uses`).
- **Objects (Turbo Pascal 5.5):** fields and methods, inheritance, `virtual`
  methods, constructors, `inherited`, `Parent.Method`, `new(p, Init(...))`.
- **CRT:** `clrscr`, `gotoxy`, `textcolor`, `textbackground` (ANSI escape
  sequences), `delay`, `readkey`, color constants.
- **Built-ins:**
  - math: `abs`, `sqr`, `sqrt`, `sin`, `cos`, `arctan`, `exp`, `ln`, `power`,
    `trunc`, `round`, `int`, `frac`, `pi`, `random`, `odd`, `min`, `max`;
  - ordinals: `ord`, `chr`, `succ`, `pred`, `low`, `high`, `inc`, `dec`,
    `include`, `exclude`;
  - strings: `length`, `copy`, `pos`, `concat`, `delete`, `insert`, `str`,
    `val`, `upcase`, `uppercase`, `lowercase`, `trim`;
  - conversions: `inttostr`, `strtoint`, `floattostr`.

## How it works

The design follows from measurements of `cmd.exe`. The lessons cover each point
in detail.

- **No jumps inside routines.** `goto` and `call` re-read the batch file to find
  their label, so a jump costs milliseconds. A parenthesized block is parsed
  once, so every routine body is one block of structured code.
  ([03](PASCAL_03_CONTROL_BRANCHES_BATCHFILE_LESSON.md))
- **Loops are nested `for /l` loops guarded by a flag.** A `for /l` body is
  copied on every iteration, so each Pascal loop gets its own small body.
  ([04](PASCAL_04_CONTROL_LOOPS_BATCHFILE_LESSON.md))
- **Frames are baked into names.** Procedures are `call :P<n>` labels. Locals
  live in variables named `F<frame>_<name>`, where the frame number is
  expanded when the block is parsed. This gives real recursion and access to
  outer levels through a display.
  ([05](PASCAL_05_ROUTINES_PROCEDURES_BATCHFILE_LESSON.md))
- **Recursion runs in a VM.** A recursive routine becomes a dispatch loop of
  segments inside one block. A recursive call pushes a frame and jumps to the
  first segment instead of using `call`. Mutually recursive routines share one
  loop. ([06](PASCAL_06_ROUTINES_RECURSION_BATCHFILE_LESSON.md))
- **`var` parameters pass names.** Arrays and records are families of
  variables (`G_a_3`, `G_rec_field`), so passing a name prefix passes a whole
  structure.
- **Strings are environment variables read with delayed expansion,** so any
  character works. String literals live in data lines at the end of the
  generated file and are loaded with `findstr` at start-up.
  ([07](PASCAL_07_DATA_STRINGS_BATCHFILE_LESSON.md))
- **Reals are decimal floating point** (`mantissa:exponent`, 8 significant
  digits) computed with 32-bit `set /a` arithmetic.
  ([08](PASCAL_08_DATA_REALS_BATCHFILE_LESSON.md))
- **Binary files go through `certutil`** hex encoding and decoding.
  ([10](PASCAL_10_IO_FILES_BATCHFILE_LESSON.md))

## Limits

- `integer` is 32-bit; 64-bit integers are not supported.
- `real` has 8 significant digits. The default `writeln(x)` format follows
  Turbo Pascal (` 1.2345678000E+00`).
- Labels must be on statements of the outermost `begin ... end` of a routine.
- Variant records do not overlay: each variant has its own fields.
- Recursion that goes through a routine of another nesting level still uses
  `call` and is limited to about 200 levels by `cmd`.
- On standard input (console, pipe or redirected file), an empty line counts
  as end of input for `eof`. Text files opened with `assign` are not affected.
- A constant expression cannot concatenate strings: `const S = 'a' + 'b';`
  stops with `constant expression expected`.
- Delphi classes, interfaces and generics are not supported. `mem`, `port`,
  `inline`, `@` and absolute addresses report a clear error.
- **Batch is slow.**
  - Compiling a 40-line program takes several seconds, and each procedure call
    costs a few milliseconds at run time.
  - Large programs slow down further because every variable, array cell and
    heap cell is an environment variable. `pngfx.pas` with its unit (about
    1,300 lines) takes 20–80 minutes to compile and several minutes per
    image to run.
  - Each `textcolor` or `textbackground` call starts a child `cmd` process,
    so set a color only when it changes.

## Tests

```bat
tests\run.bat hello    &rem one test, a few seconds: start here
tests\run.bat procs    &rem another single test
tests\runc.bat         &rem only the short programs (tests\c_*.pas)
tests\run.bat          &rem all tests: several hours
```

The full suite takes several hours, mostly in the large programs listed
below (`pngfx` alone can take more than an hour on a loaded machine).

Each `tests\<name>.pas` has an expected output `<name>.out` (and optional
standard input `<name>.in`); `<name>.tok` files check the lexer. Test
programs run with `tests` as the current folder. The suite has 97 programs
with expected output (plus the units they use), including 59 short programs in
the style of textbook exercises (`c_*.pas`) that measure how much ordinary
Pascal code compiles unchanged. `lfunit` keeps its unit and data file with LF
line ends to check that Unix line ends are read correctly.

Larger programs in the suite:

- `c_pl0.pas`: a PL/0 compiler and interpreter in the style of Wirth.
- `jsonu.pas`: a unit with a JSON tree, parser and printers, used by:
  - `json.pas`: parses a document and applies effects (queries, statistics,
    upper case, ROT13, number scaling, array reversal, null pruning, key
    sorting, flattening to `path = value` lines);
  - `yaml.pas`: YAML (indentation blocks, flow collections, quoted and plain
    scalars, `|` and `>` block scalars) to JSON, back to YAML, and a round
    trip check;
  - `toml.pas`: TOML (tables, dotted keys, arrays of tables, all string and
    integer forms, arrays, inline tables) to JSON;
  - `pngfx.pas`: reads PNG files (chunk CRC check, zlib inflate with stored,
    fixed and dynamic Huffman blocks, scanline filters 0-4), applies the
    effects listed in a JSON job file (grayscale, invert, sepia, flip,
    brightness, threshold, blur) and writes new PNG files (zlib stored
    blocks, Adler-32, CRC-32), then decodes them again to check them.
- `objects.pas`, `units.pas`, `unitobj.pas`: objects, units, and objects
  declared in a unit.

## License

MIT, see [LICENSE](LICENSE).

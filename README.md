# pascal-impl-in-batchfile

A Pascal compiler written in pure Windows batch. `pc.bat` translates a Pascal
program (ISO 7185 with the usual Turbo Pascal 3 extensions) into a standalone
`.bat` file that runs in a stock `cmd.exe`.

No PowerShell, no .NET, no VBScript/JScript, no downloaded tools: the compiler
and the generated programs use only `cmd.exe` and utilities that ship with
Windows (`findstr`, `find`, `certutil` for binary files).

```bat
pc.bat hello.pas            &rem writes hello.bat next to the source
pc.bat hello.pas out.bat    &rem explicit output name
pc.bat -tokens hello.pas    &rem dump the token stream
hello.bat
```

## What works

- Declarations: `const` (including typed constants and array/record
  initializers), `type`, `var`, nested `procedure`/`function`, `forward`,
  `label`.
- Types: `integer` (32-bit), `longint`, `byte`, `word`, `shortint`,
  `smallint`, `boolean`, `char`, `string`, `string[n]`, `real`, enumerations,
  subranges, multi-dimensional `array`, dynamic `array of T` with `setlength`,
  open array parameters, `record` (with variant parts flattened), pointers
  (`^T`, `new`, `dispose`, `nil`), `set of`, `text`, `file of T`.
- Statements: assignment, `if`, `case` (lists, ranges, `else`/`otherwise`),
  `while`, `repeat`, `for ... to/downto`, `with`, `break`, `continue`, `exit`,
  `halt`, `goto` to labels of the outermost `begin ... end` of a routine,
  including non-local `goto` out of nested routines.
- ISO 7185: strings as `packed array of char`, procedural and functional
  parameters, conformant array parameters, `pack`/`unpack`, buffer variables
  (`input^`, `f^`) with `get`/`put`, character input with `eoln`/`eof`.
- Procedures and functions: value, `var` and `const` parameters, recursion
  (including mutual recursion), nested routines with access to outer locals,
  function results by name or `Result`.
- Expressions: full Pascal precedence, `div`, `mod`, `and`, `or`, `xor`, `not`,
  `shl`, `shr`, `in`, string concatenation and comparison, real arithmetic
  mixed with integers.
- I/O: `write`, `writeln` with `:width` and `:width:decimals`, `read`,
  `readln`, `eof`, `eoln`; text files (`assign`, `reset`, `rewrite`, `append`,
  `close`, `erase`); typed binary files (`read`, `write`, `seek`, `filesize`,
  `filepos`) stored byte-exact through `certutil -encodehex/-decodehex`.
- Turbo Pascal: `string[n]` (truncated on assignment, `s[0]`), `ParamCount`,
  `ParamStr`, `Lo`, `Hi`, `Swap`, `absolute` (alias of another variable),
  control characters `#1`..`#31`, untyped files with `blockread`/`blockwrite`,
  `sizeof`, `{$mode tp}` (16-bit `integer`), `{$R+}` (array range checks).
- Units: `uses X` compiles `X.pas` from the program folder (interface,
  implementation, initialization part, nested `uses`).
- Objects (Turbo Pascal 5.5): fields and methods, inheritance, `virtual`
  methods, constructors, `inherited`, `Parent.Method`, `new(p, Init(...))`.
- CRT: `clrscr`, `gotoxy`, `textcolor`, `textbackground` (ANSI escape
  sequences), `delay`, `readkey`, color constants.
- Built-ins: `abs`, `sqr`, `sqrt`, `sin`, `cos`, `arctan`, `exp`, `ln`,
  `power`, `trunc`, `round`, `int`, `frac`, `pi`, `random`, `odd`, `ord`,
  `chr`, `succ`, `pred`, `low`, `high`, `length`, `copy`, `pos`, `concat`,
  `delete`, `insert`, `str`, `val`, `upcase`, `uppercase`, `lowercase`,
  `trim`, `inttostr`, `strtoint`, `floattostr`, `min`, `max`, `inc`, `dec`,
  `include`, `exclude`.

## How it works

Batch is a hostile target, and the design follows from measurements of
`cmd.exe`:

- `goto` and `call` re-read the batch file to find the label, so a jump costs
  milliseconds. The generated code therefore has no jumps inside procedures:
  every statement becomes structured code inside one parenthesized block,
  which `cmd` parses once.
- Loops are nested `for /l` loops guarded by a flag. A `for /l` body is copied
  on every iteration, so each Pascal loop gets its own small body.
- Procedures are `call :P<n>` labels. Locals live in frames named
  `F<frame>_<name>`, where the frame number is baked into the block when it is
  parsed. This gives real recursion and access to outer levels through a
  display.
- A routine that calls itself is compiled in VM mode: its body becomes a
  dispatch loop of segments inside one block, and a recursive call pushes a
  frame and jumps to the first segment instead of using `call`. Only the
  statements that contain the recursive call, `exit`, or a jump out of a split
  loop are split; everything else stays structured.
- Mutually recursive sibling routines (found by a call-graph pre-pass) share
  one dispatch loop: each keeps a short entry label, and calls inside the
  group jump to the entry segment of the callee.
- `var` parameters pass the name of the variable; arrays and records are
  families of variables (`G_a_3`, `G_rec_field`).
- Strings are plain environment variables read with delayed expansion, so any
  character works. String literals live in data lines at the end of the
  generated file and are loaded with `findstr` at start-up, which avoids every
  escaping problem.
- `real` values are decimal floating point (`mantissa:exponent`, 8 significant
  digits) computed with 32-bit `set /a` arithmetic.
- Characters are stored as their codes; `ord` of a character taken from a
  string uses lookup tables.

## Limits

- `integer` is 32-bit; 64-bit integers are not supported.
- `real` has 8 significant digits. The default `writeln(x)` format follows
  Turbo Pascal (` 1.2345678000E+00`).
- Labels must be on statements of the outermost `begin ... end` of a routine.
- Variant records do not overlay: each variant has its own fields.
- Recursive routines run in VM mode and have no depth limit. Recursion that
  goes through a routine of another nesting level still uses `call` and is
  limited to about 200 levels by `cmd`.
- On the console, an empty input line counts as end of input for `eof`.
- Delphi classes, interfaces and generics are not supported. `mem`, `port`,
  `inline`, `@` and absolute addresses report a clear error.
- Batch is slow: compiling a 40-line program takes several seconds, and each
  procedure call costs a few milliseconds at run time.

## Tests

```bat
tests\run.bat          &rem all tests
tests\run.bat procs    &rem one test
tests\runc.bat         &rem only the snippet corpus (tests\c_*.pas)
```

Each `tests\<name>.pas` has an expected output `<name>.out` (and optional
standard input `<name>.in`); `<name>.tok` files check the lexer.

## License

MIT, see [LICENSE](LICENSE).

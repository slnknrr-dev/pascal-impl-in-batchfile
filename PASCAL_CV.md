# Pascal CV

What the author of `pascal-impl-in-batchfile` knows about Pascal, with evidence
from the project.

Writing a compiler forces a precise answer to every question about a language:
what `-7 div 2` gives, when a string is cut, what `input^` holds before the
first `read`. This project answers those questions for a defined subset of
Pascal: ISO 7185, the Turbo Pascal 3 extensions, units and Turbo Pascal 5.5
objects. It also uses that subset to write real programs. The batch side of the
same work is described in [BATCHFILE_CV.md](BATCHFILE_CV.md).

## Summary

- Precise knowledge of Pascal semantics: scopes, parameter modes, integer
  arithmetic, strings, sets, records, pointers, files.
- Knows where ISO 7185 and Turbo Pascal differ, and supports both where they
  can live together.
- Draws the edge of a supported subset on purpose and documents every limit
  next to the features.
- Writes idiomatic Pascal: a lexer, a JSON/YAML/TOML toolkit, a PNG codec and
  a PL/0 compiler, all in plain structured Pascal.

## The subset, understood precisely

| Area | What the compiler implements | Evidence |
|------|------------------------------|----------|
| Scopes | Nested procedures and functions with access to the locals of every enclosing level, through a display | `tests/nested.pas`, [lesson 05](PASCAL_05_ROUTINES_PROCEDURES_BATCHFILE_LESSON.md) |
| Parameters | Value, `var` and `const` parameters; ISO conformant arrays; procedural and functional parameters | `tests/procs.pas`, `tests/geom.pas`, `tests/iso_arr.pas`, `tests/procparam.pas` |
| Recursion | Unlimited depth, including mutual recursion through `forward` | `tests/vmrec.pas`, `tests/vmmutual.pas`, [lesson 06](PASCAL_06_ROUTINES_RECURSION_BATCHFILE_LESSON.md) |
| Control | `case` with lists, ranges and `else`/`otherwise`; `break`, `continue`, `exit`, `halt`; `goto`, including non-local `goto` out of nested routines | `tests/control.pas`, `tests/misc.pas`, `tests/nlgoto.pas` |
| Integers | `div` and `mod` truncate toward zero (`-7 div 2 = -3`, `-7 mod 2 = -1`); typecasts wrap (`Byte(300) = 44`); `{$mode tp}` gives a 16-bit `integer` that wraps from 32767 to -32768 | `tests/arith.pas`, `tests/tpcast.pas`, `tests/tpmode.pas`, [lesson 02](PASCAL_02_BASICS_EXPRESSIONS_BATCHFILE_LESSON.md) |
| Range checks | `{$R+}` stops with `Runtime error 201` on an array index out of bounds | `tests/tpmode.pas` |
| Reals | Decimal floating point with 8 significant digits, Turbo Pascal output format, `:width:decimals` | `tests/reals.pas`, [lesson 08](PASCAL_08_DATA_REALS_BATCHFILE_LESSON.md) |
| Strings | ISO `packed array of char` strings and Turbo Pascal `string`; `string[n]` truncates on assignment; `s[0]` is the length | `tests/charray.pas`, `tests/tpstr.pas`, [lesson 07](PASCAL_07_DATA_STRINGS_BATCHFILE_LESSON.md) |
| Structured types | Multi-dimensional arrays, dynamic arrays, records with variant parts, `with`, pointers with `new` and `dispose`, `set of` with all set operators | `tests/arrays.pas`, `tests/c_dynarr.pas`, `tests/records.pas`, `tests/iso_arr.pas`, `tests/misc.pas`, `tests/jsonu.pas`, [lesson 09](PASCAL_09_DATA_STRUCTURES_BATCHFILE_LESSON.md) |
| ISO input | Buffer variables (`input^`, `f^`) with `get` and `put`, character input with `eoln` and `eof`, `pack` and `unpack` | `tests/isobuf.pas`, `tests/isochars.pas`, `tests/iso_arr.pas` |
| Files | Text files, `file of T` and untyped files with `blockread`/`blockwrite`, stored byte-exact | `tests/untyped.pas`, [lesson 10](PASCAL_10_IO_FILES_BATCHFILE_LESSON.md) |
| Turbo Pascal | `absolute`, `Lo`, `Hi`, `Swap`, `sizeof`, `ParamStr`, control characters `#1`..`#31`, `Crt` colors and cursor | `tests/tpmisc.pas`, `tests/untyped.pas`, `tests/tpctl.pas`, `tests/crt.pas` |
| Modules | Units with interface, implementation and initialization parts, nested `uses`, private routines | `tests/units.pas`, `tests/unitpriv.pas`, [lesson 11](PASCAL_11_MODULES_OBJECTS_BATCHFILE_LESSON.md) |
| Objects | Turbo Pascal 5.5 objects: inheritance, virtual methods, constructors, `inherited`, `new(p, Init(...))`, objects declared in units | `tests/objects.pas`, `tests/unitobj.pas` |

## Where the subset stops

A subset is only useful if its edge is known. These limits are deliberate and
documented in the README:

- `integer` is 32-bit; there are no 64-bit integers.
- Labels must be on statements of the outermost `begin ... end` of a routine.
- Variant parts of a record do not overlay each other.
- A constant expression cannot concatenate strings.
- Delphi classes, interfaces and generics are not part of the subset. `mem`,
  `port`, `inline`, `@` and absolute addresses stop with a clear error.

## Writing Pascal

The large programs in the test suite are written in ordinary Pascal style, the
way they would be written for Turbo Pascal, not bent to fit the compiler. That
is why they found ten compiler bugs between them
([lesson 12](PASCAL_12_CAPSTONE_PNGFX_BATCHFILE_LESSON.md)).

- `jsonu.pas`: a unit with a JSON tree on the heap, a recursive descent parser,
  and compact and pretty printers.
- `json.pas`, `yaml.pas`, `toml.pas`: queries and tree transformations, YAML to
  JSON and back with a round-trip check, TOML to JSON.
- `pngfx.pas`: PNG chunks with CRC-32, zlib inflate with canonical Huffman
  decoding, scanline filters, image effects and a PNG encoder.
- `c_pl0.pas`: a PL/0 compiler and interpreter in the style of Wirth.
- 59 short "snippets in the wild" (`tests/c_*.pas`): classic textbook programs
  such as queens, Hanoi, quicksort, a bank account and a BST.

## `examples/hl.pas`: a syntax highlighter

[`examples/hl.pas`](examples/hl.pas) is a Pascal lexer written in Pascal. It
prints Pascal source with colors through `Crt`, or with `-plain` as tagged
tokens. It shows both sides of the project: a program that understands the
Pascal subset, written in that same subset.

- **It knows the lexical rules.** Comments in `{ }`, `(* *)` and `//`; a
  comment that spans lines; `{$...}` directives told apart from comments;
  strings with doubled quotes and glued `#nn` or `#$nn` parts; `$hex` numbers;
  reals with a fraction and an exponent, without taking `1..5` for a real;
  two-character symbols `:=`, `<=`, `>=`, `<>`, `..`.
- **It is structured like a textbook lexer.** An enumeration of token kinds, a
  dispatch on the first character, one routine per token class, and a `state`
  variable that carries an open comment to the next line.
- **It writes portable Turbo Pascal.** Word lists are split into constants
  shorter than 255 characters, and the look-ahead function `At(p)` returns
  `#0` past the end of the line instead of reading outside the string.
- **It is tuned with the target in mind.** `textcolor` is costly in batch, so
  `SetColor` changes the color only when it differs. Color output was three times
  slower than `-plain` before this change and takes about the same time
  after it, with no loss of clarity.
- **It checks itself.** Run on its own source, the colored output with the
  escape sequences removed matches the source byte for byte.

[Lesson 13](PASCAL_13_CAPSTONE_HIGHLIGHT_BATCHFILE_LESSON.md) walks through the
lexer and what the compiler makes of it.

## Explaining Pascal

The [course](PASCAL_00_BASICS_HELLO_BATCHFILE_LESSON.md) of fourteen lessons
explains Pascal constructs through the code they compile to: expressions and
precedence, loops, frames and `var` parameters, recursion, strings, reals,
structured types, files, units and objects. Every example is a complete program
that was compiled and run to get the listings and output shown.

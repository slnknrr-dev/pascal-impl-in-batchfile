# Lesson 13 · Capstone · Syntax highlighter

**Goal:** write a small lexer in plain Pascal, compile it to a batch file, and
use it to print Pascal source in color in `cmd.exe`. The lesson shows what text
scanning and colored output turn into in batch, and what they cost.

The program is [`examples/hl.pas`](examples/hl.pas), about 300 lines. It is
ordinary Turbo Pascal with `uses Crt`: nothing in it knows that it will run
as a batch file.

```bat
pc.bat examples\hl.pas
examples\hl.bat examples\hl.pas          &rem colors its own source
examples\hl.bat -plain examples\hl.pas   &rem tags instead of colors
```

## What it does

Given this input, `demo.pas`:

```pascal
program Demo; {$R+}
{ a comment
  over lines } var x: Integer; (* old *)
begin
  x := $1F + 12 * 3.5e-2; // tail
  if x <> 0 then writeln('it''s', #13#10'ok', x:4)
end.
```

`hl.bat demo.pas` prints it in color: keywords yellow, standard names cyan,
numbers magenta, strings green, comments dark gray, compiler directives red,
symbols white. With `-plain` every token gets a tag instead, which is what the
test of a lexer needs:

```text
<kw>program</> <id>Demo</><sy>;</> <di>{$R+}</>
<co>{ a comment</>
<co>  over lines }</> <kw>var</> <id>x</><sy>:</> <bi>Integer</><sy>;</> <co>(* old *)</>
<kw>begin</>
  <id>x</> <sy>:=</> <nu>$1F</> <sy>+</> <nu>12</> <sy>*</> <nu>3.5e-2</><sy>;</> <co>// tail</>
  <kw>if</> <id>x</> <sy><></> <nu>0</> <kw>then</> <bi>writeln</><sy>(</><st>'it''s'</><sy>,</> <st>#13#10'ok'</><sy>,</> <id>x</><sy>:</><nu>4</><sy>)</>
<kw>end</><sy>.</>
-- 7 lines
-- 6 keywords, 2 built-ins, 5 identifiers, 5 numbers
-- 2 strings, 5 comments, 14 symbols
```

The input covers the cases a naive highlighter gets wrong: a comment that
spans two lines, `(* *)` comments, a doubled quote inside a string, control
characters glued to a string, a hex number, a real with an exponent, and
two-character symbols (`:=`, `<>`).

## The lexer

The scanner is a loop over the characters of one line. `start` marks the
beginning of the current token and `i` moves past it; `Emit(k)` then prints
`line[start..i-1]` as a token of kind `k`:

```pascal
type
  TKind = (kSpace, kKeyword, kBuiltin, kIdent, kNumber, kString,
           kComment, kDirective, kSymbol);
```

The first character decides what comes next:

| First character | Routine | Ends at |
|-----------------|---------|---------|
| blank or tab | (inline) | the next character that is not blank |
| `{`, `(*` | `ScanComment` | `}` or `*)`, or the end of the line |
| `//` | (inline) | the end of the line |
| `'`, `#` | `ScanString` | the last `'xx'` or `#nn` part |
| digit, `$` | `ScanNumber` | the end of the digits, fraction and exponent |
| letter, `_` | `ScanWord` | the end of the identifier |
| anything else | (inline) | one character, or two for `:=` `<=` `>=` `<>` `..` |

Two details make the scanner simple:

- **`At(p)` never fails.** It returns `line[p]`, or `#0` past the end of the
  line. Look-ahead such as `At(i + 1) = '*'` needs no length checks.
- **Comments carry state across lines.** `state` is 0 in code, 1 inside
  `{ }`, 2 inside `(* *)`. When a line ends inside a comment, the next line
  starts in `ScanComment` instead of the normal dispatch.

Reserved words and standard names live in string constants with a blank on
each side of every word. A lookup is one `pos`:

```pascal
w := ' ' + w + ' ';
if pos(w, kw) > 0 then Emit(kKeyword)
else if pos(w, bi) > 0 then Emit(kBuiltin)
else Emit(kIdent);
```

The lists are split into four groups by the first letter (`KwAE`, `KwFL`,
`KwMR`, `KwSZ` and the same for standard names), so each constant stays
shorter than 255 characters, as Turbo Pascal requires, and each lookup searches
only one short list.

## What the compiler made of it

The generated `hl.bat` has about 1,400 lines. Each part of it comes from an
earlier lesson, but text scanning shows a few of them especially well.

**Characters are numbers.** A `char` variable holds its code, so
`(c >= 'a') and (c <= 'f')` compares integers. This is `IsHex`:

```bat
if !F%SP%_c! GEQ 97 set "F%SP%_#2=1"
...
if !F%SP%_c! LEQ 102 set "F%SP%_#3=1"
```

This matters: `cmd` compares strings by locale collation, where `a` sorts
before `B`, so `if "!c!" GEQ "a"` would give wrong answers. The cost is the
`ord` lookup of lesson 07 each time a character is taken out of the line with
`line[p]`.

**`lowercase` is a substitution loop.** Substitution in `cmd` ignores case,
so replacing every letter with its lower case form converts the whole string:

```bat
for %%# in (a b c d e f g h i j k l m n o p q r s t u v w x y z) do set "F%SP%_#2=!F%SP%_#2:%%#=%%#!"
```

**`pos` compares substrings.** It measures both strings (lesson 07) and then
tests every position:

```bat
if !@m! GTR 0 for /l %%# in (0,1,!@L!) do if !@n!==0 for %%$ in (!@m!) do if "!@s:~%%#,%%$!"=="!@a!" set /a "@n=%%#+1"
```

`for /l` cannot stop early, so after a match the remaining positions only test
`@n`. This is why the word lists are short.

**The word lists are data lines** (lesson 00), with every special character
safe:

```bat
::@K1:. and array asm begin case const constructor destructor div do downto else end 
::@K2:. file for forward function goto if implementation in inherited initialization interface label 
```

**`case` over an enumeration** becomes a chain of `if ... else` on the ordinal
values (lesson 03). `KindColor` returns `Yellow` (14) for `kKeyword` (1):

```bat
if !F%SP%_#1! EQU 1 set "F%SP%_#2=1"
if !F%SP%_#2!==1 (
set "F%SP%_$r=14"
) else (
```

## Color: `textcolor` and its cost

`textcolor` (from `Crt`) becomes an ANSI escape sequence. Windows 10 and 11
interpret these in the console. The escape character comes from the `prompt`
trick, run once:

```bat
for /f %%a in ('echo prompt $E^| %SystemRoot%\System32\cmd.exe') do set "@ESC=%%a"
```

A Crt color number (0–15) maps to an ANSI code through a table `@CM0`..`@CM15`
(`Yellow` is 14, ANSI 93). The first line of the demo comes out as:

```text
ESC[93mprogram ESC[37mDemo ESC[97m; ESC[91m{$R+}
```

Each `textcolor` call costs a lot. The compiler computes `color and 15` with
`for /f` over `set /a`, which starts a new `cmd` process:

```bat
for /f %%# in ('set /a "!F%SP%_c!&15"') do set /a "@cc=@CM%%#"
set "OUT=!OUT!!@ESC![!@cc!m"
```

The first version of `Emit` set the color before each token and reset it after.
On the 7-line demo, the color mode took 27 seconds against 8 seconds for
`-plain`. The fix is a usual Pascal habit. It remembers the current color and
calls `textcolor` only when the color changes, and it prints blanks without any
change, because a blank looks the same in every color:

```pascal
procedure SetColor(c: integer);
begin
  if c <> color then
  begin
    textcolor(c);
    color := c;
  end;
end;
```

After that, color mode takes almost the same time as `-plain`. On `hl.pas`
itself it needs 474 seconds against 466.

## What it costs

| Step | Time |
|------|------|
| Compiling `hl.pas` | 1.5–2.5 minutes |
| Highlighting the 7-line demo | 8–15 seconds |
| Highlighting `hl.pas` itself (about 300 lines), `-plain` | about 8 minutes |
| Highlighting `hl.pas` itself, in color | about 8 minutes |

With the escape sequences removed, the colored output of `hl.pas` is
byte for byte the same as its source, so the lexer loses and adds nothing.

Most of the time goes to `call`. Each character goes through `At`, `IsLetter`
and `IsDigit`, and each call costs a few milliseconds (lesson 05). A lexer
written for batch alone would work on whole substrings at once. This one is
written the way a Pascal programmer writes a lexer, which is the point of the
example.

## Pitfalls

- **Concatenation in constants.** `const S = 'abc' + 'def';` stops the
  compiler with `constant expression expected`. Split long lists into separate
  constants, as `hl.pas` does.
- **Standard input with empty lines.** `set /p` cannot tell an empty line from
  the end of input, so `eof` turns true at the first empty line. A Pascal source
  almost always has empty lines. Pass the file name: `hl.bat file.pas`, not
  `hl.bat < file.pas`.
- **Colors stay on.** Leave the console in its normal color at the end
  (`SetColor(LightGray)`). Otherwise the prompt after the program stays yellow.
- **Old consoles.** Before Windows 10 the console printed escape sequences as
  text. Use `-plain` there.

## Exercises

1. Add a kind `kLabel` for identifiers followed by `:` at the start of a
   statement, and give it its own color.
2. Print line numbers in dark gray before each line, with `write(lines:4, ' ')`.
3. Measure how much time `At` costs: replace `At(i)` in `ScanWord` with
   `line[i]` plus a length check, and compare the times on `hl.pas`.

Previous: [12 · PNG effects](PASCAL_12_CAPSTONE_PNGFX_BATCHFILE_LESSON.md) ·
Back to the start: [00 · Hello](PASCAL_00_BASICS_HELLO_BATCHFILE_LESSON.md)

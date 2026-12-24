# Lesson 00 · Basics · Hello, World

**Goal:** compile a first program, run it, and learn the layout of every
generated `.bat` file.

This course explains how `pc.bat` turns Pascal into plain `cmd.exe` batch
code. Each lesson takes one Pascal construct, shows the batch code the
compiler really emits for it (the listings are copied from compiled
programs, not written by hand), and explains why the code has that shape.

| #  | Lesson |
|----|--------|
| 00 | [Basics · Hello](PASCAL_00_BASICS_HELLO_BATCHFILE_LESSON.md) |
| 01 | [Basics · Variables](PASCAL_01_BASICS_VARIABLES_BATCHFILE_LESSON.md) |
| 02 | [Basics · Expressions](PASCAL_02_BASICS_EXPRESSIONS_BATCHFILE_LESSON.md) |
| 03 | [Control · Branches](PASCAL_03_CONTROL_BRANCHES_BATCHFILE_LESSON.md) |
| 04 | [Control · Loops](PASCAL_04_CONTROL_LOOPS_BATCHFILE_LESSON.md) |
| 05 | [Routines · Procedures](PASCAL_05_ROUTINES_PROCEDURES_BATCHFILE_LESSON.md) |
| 06 | [Routines · Recursion](PASCAL_06_ROUTINES_RECURSION_BATCHFILE_LESSON.md) |
| 07 | [Data · Strings](PASCAL_07_DATA_STRINGS_BATCHFILE_LESSON.md) |
| 08 | [Data · Reals](PASCAL_08_DATA_REALS_BATCHFILE_LESSON.md) |
| 09 | [Data · Structures](PASCAL_09_DATA_STRUCTURES_BATCHFILE_LESSON.md) |
| 10 | [I/O · Files](PASCAL_10_IO_FILES_BATCHFILE_LESSON.md) |
| 11 | [Modules · Objects](PASCAL_11_MODULES_OBJECTS_BATCHFILE_LESSON.md) |
| 12 | [Capstone · PNG effects](PASCAL_12_CAPSTONE_PNGFX_BATCHFILE_LESSON.md) |
| 13 | [Capstone · Highlighter](PASCAL_13_CAPSTONE_HIGHLIGHT_BATCHFILE_LESSON.md) |

You need Windows with a stock `cmd.exe`. Nothing else: no PowerShell, no
.NET, no scripting hosts.

## The program

```pascal
program Hello;
begin
  writeln('Hello, World!');
end.
```

```bat
pc.bat hello.pas
hello.bat
```

```text
Hello, World!
```

`pc.bat hello.pas` writes `hello.bat` next to the source. A second argument
names the output file. `pc.bat -tokens hello.pas` prints the token stream
instead and is handy when the compiler reports a syntax error you do not
understand.

## What the compiler emits

The generated file has four parts. This is `hello.bat`, slightly shortened.

**1. Prologue.**

```bat
 @echo off
 setlocal DisableDelayedExpansion
 for /f "tokens=1* delims=:" %%a in ('%SystemRoot%\System32\findstr.exe /b /c:"::@" "%~f0"') do set "%%a=%%b"
 set "@B=!"
 set "@Q=""
 set "@CA=^"
 set @LF=^


 set "@AC=0"
 set "@A0=%~f0"
 for %%a in (%*) do (set /a "@AC+=1" & call set "@A%%@AC%%=%%~a")
 setlocal EnableDelayedExpansion
 set "SP=0"
 set "OUT="
 set "@HP=0"
 call :@ctlinit
 goto :MAIN
```

- The `findstr` line reads the program's own data lines (part 4) into
  variables, while delayed expansion is still off, so `!` and `^` in string
  constants survive.
- `@B`, `@Q`, `@CA` and `@LF` hold `!`, `"`, `^` and a line feed: characters
  that cannot be written literally in later code.
- `@AC` and `@A1..@An` capture the command line for `ParamCount` and
  `ParamStr`.
- `SP` is the frame pointer (lesson 05), `OUT` the output line buffer, `@HP`
  the heap counter (lesson 09).

**2. Runtime library.** Subroutines such as `:@rdln` (read a line of standard
input) and `:@mktmp` (make a private temp folder). The compiler copies only the
libraries a program needs: real arithmetic, files or CRT appear only in
programs that use them.

**3. Code.** One label per routine (`:P1`, `:P2`, …) and `:MAIN`:

```bat
:MAIN
(
set "OUT=!OUT!!@K1:~1!"
echo(!OUT!
set "OUT="
rem.
if defined OUT <nul set /p "=!OUT!"
exit /b 0
)
```

**4. Data lines** at the end of the file:

```bat
::@K1:.Hello, World!
::@T3:1000
::@C65:.A
::@OA:65
```

- `::@K<n>` holds string constants.
- `::@T<n>` holds powers of ten, used by `real` arithmetic.
- `::@C<code>` maps a character code to its character.
- `::@O<char>` maps a character to its code.

Lines starting with `::` are comments to `cmd`, so they never execute.

## Why it looks like this

**Whole routines are one parenthesized block.** `cmd` reads a batch file line
by line from disk, about 0.3 ms per line. A block `( … )` is parsed once,
after which each command inside costs 10–110 µs. So every routine body is a
single block, and `exit /b 0` sits inside it.

**String constants live in data lines.** Writing `echo Hello & 100%!` in batch
needs escapes for `&`, `%` and `!`, and the rules change with context. Instead,
the text goes into `::@K1:.Hello, World!`. The prologue loads it with one
`findstr`, and the code reads it as `!@K1:~1!`. The leading `.` keeps empty
strings and leading spaces or colons intact; `:~1` drops it again. This works
for every character except CR, LF and NUL.

**Output goes through a buffer.** `write` appends to `OUT`, and `writeln`
prints it with `echo(!OUT!`. The `(` after `echo` makes an empty line print as
empty instead of `ECHO is off.`. At the end, a pending `write` without a
newline is flushed with `<nul set /p "=!OUT!"`, which prints without a line
break.

**`rem.` is a placeholder.** An empty `( )` block is a syntax error in `cmd`,
so the compiler puts `rem.` where a block could end up empty.

## Pitfalls

- Do not edit `pc.bat` while a compile is running: `cmd` reads the batch file
  as it executes, so the running compile picks up the changed lines.
- Compiling is slow. Hello takes a few seconds, and a 1,000-line program with
  a unit takes tens of minutes (lesson 12 explains why).
- If your environment sets `NoDefaultCurrentDirectoryInExePath`, run programs
  as `.\hello.bat`.

## Exercises

1. Compile `writeln('100% & <ok> | "yes"!')`. Find the constant in the data
   lines and check that the output is exact.
2. Run `pc.bat -tokens hello.pas` and match each token to the source.
3. Add `write('a'); write('b');` without `writeln` and find where `ab` gets
   printed.

Next: [Lesson 01 · Variables](PASCAL_01_BASICS_VARIABLES_BATCHFILE_LESSON.md)

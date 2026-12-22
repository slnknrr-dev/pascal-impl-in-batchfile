# Lesson 01 · Basics · Variables

**Goal:** see how constants, integers, characters and booleans become
environment variables.

## The program

```pascal
program Vars;
const Limit = 10;
var a, b: integer;
    c: char;
    ok: boolean;
begin
  a := Limit;
  b := a * 3 + 1;
  c := 'Z';
  ok := b > 30;
  writeln(a, ' ', b, ' ', c, ' ', ok);
end.
```

```text
10 31 Z TRUE
```

## What the compiler emits

```bat
:MAIN
(
set "G_a=0"
set "G_b=0"
set "G_c=0"
set "G_ok=0"
set "G_a=10"
set /a "G_b=((G_a*3)+1)"
set "G_c=90"
set "G_#1=0"
if !G_b! GTR 30 set "G_#1=1"
set /a "G_ok=G_#1"
set "OUT=!OUT!!G_a!"
set "OUT=!OUT!!@C32:~1!"
set "OUT=!OUT!!G_b!"
set "OUT=!OUT!!@C32:~1!"
set "G_#1="
for %%# in (!G_c!) do if defined @C%%# set "G_#1=!@C%%#:~1!"
set "OUT=!OUT!!G_#1!"
set "OUT=!OUT!!@C32:~1!"
if !G_ok!==0 (set "@w=FALSE") else set "@w=TRUE"
set "OUT=!OUT!!@w!"
echo(!OUT!
set "OUT="
rem.
if defined OUT <nul set /p "=!OUT!"
exit /b 0
)
```

## How it works

**Names.**
- Global variables are `G_<name>`.
- Locals of routines are `F<frame>_<name>` (lesson 05).
- Temporaries are `<owner>_#<n>`, for example `G_#1`.

Environment variable names in `cmd` are case-insensitive, and so are Pascal
identifiers, so `A` and `a` meet at the same `G_a` for free.

**Initialization.** Every variable is set at block entry: numbers to `0`,
strings to empty. A variable that was never set expands to nothing, so
`if !G_a! GTR 30` would turn into `if  GTR 30 …`, which `cmd` parses as a
different command and quietly gets wrong. Initializing removes that whole
class of bugs.

**Constants are folded.** `Limit` is not a variable at all: `a := Limit` becomes
`set "G_a=10"`. Plain assignments of constants use `set`, not `set /a`, which
is cheaper.

**Integers are 32-bit `set /a` values.** `set /a` computes with signed 32-bit
integers and wraps on overflow, like a 32-bit `integer` in Delphi or Free
Pascal. With `{$mode tp}` the compiler masks results to 16 bits to match Turbo
Pascal.

**Characters are their codes.** `c := 'Z'` stores `90`. All arithmetic on
characters (`succ`, `ord`, comparisons, `case`) is then plain integer
arithmetic. Printing turns the code back into a character through the
`::@C90:.Z` data line: `!@C%%#:~1!` with `%%#` = 90.

**Booleans are 0 and 1.** `set /a` has no comparison operators: `<` and `>` are
redirections in `cmd`. A comparison therefore becomes an `if` that sets a
temporary: `if !G_b! GTR 30 set "G_#1=1"`. Printing chooses between `TRUE` and
`FALSE`.

## Pitfalls

- The `%` operator is written `%%` in a batch file (`G_x%%G_y`), but `!`
  inside `set /a` is fine because the expression is already expanded.
- In hand-written batch code an undefined `y` counts as 0 inside
  `set /a "x=y+1"`, but `!y!` in an `if` expands to nothing and changes the
  meaning of the whole command. Always initialize.
- `char` values that are not printable (codes below 32) need the control
  character table described in lesson 07.

## Exercises

1. Print `byte(300)` and explain the result (it is `44`; lesson 02 covers
   typecasts).
2. Write an enumeration `type Color = (Red, Green, Blue)` and print
   `ord(Blue)`. Find which integer the compiler stores.
3. Change `ok := b > 30` to `ok := (b > 30) and (a < 5)` and read the new temp
   variables.

Previous: [00 · Hello](PASCAL_00_BASICS_HELLO_BATCHFILE_LESSON.md) ·
Next: [02 · Expressions](PASCAL_02_BASICS_EXPRESSIONS_BATCHFILE_LESSON.md)

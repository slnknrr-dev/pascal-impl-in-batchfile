# Lesson 03 · Control · Branches

**Goal:** see how `if` and `case` become nested `if … ( ) else ( )` blocks
without a single `goto`.

## The program

```pascal
program Branch;
var n: integer;
begin
  n := 7;
  if n mod 2 = 0 then writeln('even') else writeln('odd');
  case n of
    1..5: writeln('small');
    6, 7: writeln('seven-ish');
  else writeln('big');
  end;
end.
```

```text
odd
seven-ish
```

## What the compiler emits

```bat
set "G_n=7"
set /a "G_#1=(G_n%%2)"
set "G_#2=0"
if !G_#1! EQU 0 set "G_#2=1"
if !G_#2! NEQ 0 (
set "OUT=!OUT!!@K1:~1!"
echo(!OUT!
set "OUT="
) else (
set "OUT=!OUT!!@K2:~1!"
echo(!OUT!
set "OUT="
)
set /a "G_#1=G_n"
set "G_#2=0"
if !G_#1! GEQ 1 if !G_#1! LEQ 5 set "G_#2=1"
if !G_#2!==1 (
set "OUT=!OUT!!@K3:~1!"
echo(!OUT!
set "OUT="
) else (
set "G_#2=0"
if !G_#1! EQU 6 set "G_#2=1"
if !G_#1! EQU 7 set "G_#2=1"
if !G_#2!==1 (
set "OUT=!OUT!!@K4:~1!"
echo(!OUT!
set "OUT="
) else (
set "OUT=!OUT!!@K5:~1!"
echo(!OUT!
set "OUT="
rem.
)
)
```

The data lines hold `::@K1:.even`, `::@K2:.odd`, `::@K3:.small` and so on.

## How it works

**A condition becomes a 0/1 temp first, then one `if`.** This keeps every
condition the same shape, whatever it contains: `and`, `or`, `not`, `in`,
string comparisons, function calls. The final test is always
`if !temp! NEQ 0 ( … ) else ( … )`.

**`case` is a chain of `if … else`.**
- The selector is evaluated once into a temp (`G_#1`), so a selector with side
  effects runs once, as Pascal requires.
- A range `1..5` becomes two `if`s on one line (`GEQ` and `LEQ`).
- A list `6, 7` becomes one `if` per value, all setting the same flag.
- The `else` branch is the innermost `else` block.

**Why no `goto`.** `goto :label` makes `cmd` search the file for the label: it
costs about 1 ms plus about 0.1 ms per KB scanned, and it leaves the current
block, which would force the rest of the routine to be parsed again. Nested
blocks cost nothing extra once parsed.

**Branches inside the same block see updated values.** Inside a parenthesized
block, `%var%` is expanded once when the block is parsed. The generated code
reads variables as `!var!` (delayed expansion), so a branch sees values
assigned a moment earlier in the same block.

## Pitfalls

- In hand-written batch code, `if %x%==1 (…)` inside a block uses the value
  from before the block started. Use `!x!`.
- A `)` in an `echo` inside a block ends the block early. Generated code never
  prints literal text directly: text always comes from a variable, so it
  cannot break the block.
- `if a==b` compares strings, while `if a EQU b` compares numbers when both
  sides are numbers. The compiler uses `EQU`, `LSS` and so on for integers.

## Exercises

1. Add a `case` on a `char` selector with `'a'..'z'` and `'0'..'9'` branches
   and check the codes it compares against.
2. Write `if (n > 0) and (n < 10) or (n = 100) then …` and count the temps.
3. Write a `case` without `else` and check what happens when nothing matches.

Previous: [02 · Expressions](PASCAL_02_BASICS_EXPRESSIONS_BATCHFILE_LESSON.md) ·
Next: [04 · Loops](PASCAL_04_CONTROL_LOOPS_BATCHFILE_LESSON.md)

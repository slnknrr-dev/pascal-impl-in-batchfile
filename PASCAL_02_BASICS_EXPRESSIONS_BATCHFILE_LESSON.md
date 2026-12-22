# Lesson 02 · Basics · Expressions

**Goal:** learn how Pascal expressions map onto `set /a`, and what has to be
done outside it.

## The program

```pascal
program Expr;
var x, y, z: integer;
begin
  x := 17; y := 5;
  z := (x div y) * (x mod y) - (x shl 2) + abs(-y);
  writeln(z);
  writeln((x > y) and not (y = 0));
end.
```

```text
-57
TRUE
```

## What the compiler emits

```bat
set "G_x=17"
set "G_y=5"
set /a "G_#1=(-G_y)"
if !G_#1! LSS 0 set /a "G_#1=-G_#1"
set /a "G_z=((((G_x/G_y)*(G_x%%G_y))-(G_x<<2))+G_#1)"
set "OUT=!OUT!!G_z!"
echo(!OUT!
set "OUT="
set "G_#1=0"
if !G_x! GTR !G_y! set "G_#1=1"
set "G_#2=0"
if !G_y! EQU 0 set "G_#2=1"
set /a "G_#3=(G_#1&(1-G_#2))"
if !G_#3!==0 (set "@w=FALSE") else set "@w=TRUE"
```

## How it works

**One `set /a` per arithmetic expression.** The parser is recursive descent
with full Pascal precedence. While it parses, it keeps an expression stack
whose entries are one of three kinds:

| kind | example | code produced |
|------|---------|---------------|
| constant | `3` | nothing, the value is folded |
| simple variable | `x` | the name `G_x`, used directly inside `set /a` |
| expression | `(x div y)` | text that is still part of one `set /a` |

Constant operands are folded at compile time, so `2 * 8 + x` becomes
`set /a "G_z=(16+G_x)"`. Variables are referenced by name inside `set /a`,
which reads their values itself, so no `!x!` is needed.

**Operator mapping.**

| Pascal | batch |
|--------|-------|
| `+ - *` | `+ - *` |
| `div` | `/` (truncates toward zero, like Pascal) |
| `mod` | `%%` |
| `shl`, `shr` | `<<`, `>>` |
| `and`, `or` on integers | `&`, `\|` |
| `not` on a boolean | `1-x` |
| `xor` | `(a\|b)-(a&b)` |

**Why `xor` is not `^`.** `set /a` does have `^`, but in a line that also
contains `!`, the delayed-expansion phase removes carets. Generated code
contains `!` almost everywhere, so the compiler never emits `^` and builds xor
from `|`, `&` and `-`.

**Materializing.** Some things cannot be inside `set /a`:
- comparisons, because `<` and `>` are redirections;
- `abs`, `min`, `max` and other functions that need an `if` (`odd(x)`, by
  contrast, stays inside `set /a` as `x&1`);
- anything that involves strings or reals.

The compiler computes such a subexpression into a temporary first (`G_#1`),
then uses the temporary in the final `set /a`. `abs(-y)` above is a temp plus
`if … LSS 0 set /a "G_#1=-G_#1"`.

**Typecasts.** `Byte(x)` masks with `&255`, `Word(x)` with `&65535`,
`ShortInt(x)` becomes `((x)+128&255)-128`, and `Longint(x)` or `Integer(x)` are
type changes only. `Char(65)` and `Boolean(1)` change how the value prints.

## Pitfalls

- `set /a` treats numbers with a leading `0` as octal: `set /a "x=010"` gives
  8. The compiler emits decimal literals without leading zeros.
- Integer overflow wraps silently at 32 bits.
- Division by zero makes `set /a` print `Divide by zero error.` instead of a
  Pascal runtime error.

## Exercises

1. Compile `z := (x xor y) shr 1` and find the `(a|b)-(a&b)` pattern.
2. Compile `writeln(odd(x), ' ', sqr(y))` and see which parts become temps.
3. Check that `-7 div 2` gives `-3` and `-7 mod 2` gives `-1` in both Pascal
   and batch.

Previous: [01 · Variables](PASCAL_01_BASICS_VARIABLES_BATCHFILE_LESSON.md) ·
Next: [03 · Branches](PASCAL_03_CONTROL_BRANCHES_BATCHFILE_LESSON.md)

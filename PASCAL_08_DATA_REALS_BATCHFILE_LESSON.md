# Lesson 08 · Data · Reals

**Goal:** see how `real` arithmetic is built on a shell that only knows 32-bit
integers.

## The program

```pascal
program Reals;
var x, y: real;
begin
  x := 1.5;
  y := x * x + 0.25;
  writeln(y:0:3);
  writeln(sqrt(2.0):0:6);
  writeln(y);
end.
```

```text
2.500
1.414214
 2.5000000000E+00
```

## Representation

A real is a string `mantissa:exponent` holding a decimal floating-point number:

| value | stored as |
|-------|-----------|
| 1.5 | `15000000:-7` |
| 0.25 | `25000000:-8` |
| 2.0 | `20000000:-7` |
| 0 | `0:0` |
| -3.75 | `-37500000:-7` |

The mantissa is normalized to 8 significant digits (10,000,000 to
99,999,999), and the value is `mantissa × 10^exponent`. Eight digits leave
room in 32 bits for the carry digit and for rounding.

Decimal instead of binary has a pleasant side effect: `0.1` is exact, and
printing never needs a binary-to-decimal conversion.

## What the compiler emits

Constants are converted at compile time. Operations call runtime routines with
the operands in `@ra` and `@rb` and the result in `@rr`:

```bat
set "G_x=15000000:-7"
set "@ra=!G_x!"
set "@rb=!G_x!"
call :@rmul
set "G_#1=!@rr!"
set "@ra=!G_#1!"
set "@rb=25000000:-8"
call :@radd
set "G_#2=!@rr!"
set "G_y=!G_#2!"
set "@ra=!G_y!"
set /a "@wn=0, @wd=3"
call :@rfmt
```

## The runtime

**Addition** aligns the smaller operand to the larger exponent with one
division by a power of ten (the `::@T<k>` table), rounding half away from zero,
then normalizes:

```bat
 if !@xp! LSS !@xq! set /a "@xt=@xa, @xa=@xb, @xb=@xt, @xt=@xp, @xp=@xq, @xq=@xt"
 set /a "@xd=@xp-@xq-1, @xm=@xa*10, @xe=@xp-1"
 if !@xd! LSS 0 (set /a "@xm+=@xb*10") else if !@xd! LEQ 9 for %%k in (!@xd!) do set /a "@xm+=(@xb+(@xb>>31|1)*(@T%%k/2))/@T%%k"
 call :@rnorm
```

`(@xb>>31|1)` is the sign of `@xb` as `-1` or `1`, so rounding works for
negative numbers without an `if`.

**Normalization** (`:@rnorm`) divides by 10 while the mantissa has more than 8
digits, rounding on the last digit, and multiplies by 10 while it has fewer.

**Multiplication** of two 8-digit mantissas would overflow 32 bits, so each is
split into two 4-digit halves and the partial products are added with the
right shifts, the way multiplication is done on paper.

**Division** is long division, one digit at a time, keeping the remainder
below 10⁹.

**`sqrt`** starts from an integer Newton iteration on the mantissa (14 steps of
`g = (g + a/g) / 2`), then refines twice in real arithmetic.

**Formatting** (`:@rfmt`) handles `x:w:d` by shifting the mantissa and
inserting the decimal point, and the default `writeln(x)` uses the Turbo
Pascal style ` 2.5000000000E+00`.

## A bug worth remembering

Negating zero used to produce `-0:0`. The comparison routine treats a leading
`-` as "less than", so `frac(2.0) = 0` was false. Both subtraction and unary
minus now leave `0:0` alone. A test (`c_realzero`) keeps it fixed.

## Pitfalls

- Eight significant digits: `1/3*3` is stored as `0.99999999`. It prints as
  `1.0000000` with `:0:7` thanks to rounding in the formatter, but
  `writeln(b)` shows `9.9999999000E-01`. Sums of many small values lose
  precision faster than with IEEE doubles.
- Real arithmetic is a `call` per operation, so it is far slower than integer
  arithmetic. Prefer integers scaled by 100 or 1000 in hot loops.

## Exercises

1. Print `0.1 + 0.2 = 0.3` and explain why it is `TRUE` here but `FALSE` with
   IEEE doubles.
2. Compute `pi` with the Leibniz series for 1,000 terms and compare it with the
   built-in `pi`.
3. Find the largest `n` for which `exp(n)` still prints correctly.

Previous: [07 · Strings](PASCAL_07_DATA_STRINGS_BATCHFILE_LESSON.md) ·
Next: [09 · Structures](PASCAL_09_DATA_STRUCTURES_BATCHFILE_LESSON.md)

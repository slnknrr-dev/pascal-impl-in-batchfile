# Lesson 05 · Routines · Procedures

**Goal:** learn how procedures, functions, frames and `var` parameters work
in batch.

## The program

```pascal
program Procs;
var g: integer;

procedure Swap(var a, b: integer);
var t: integer;
begin
  t := a; a := b; b := t;
end;

function Sq(x: integer): integer;
begin
  Sq := x * x;
end;

var p, q: integer;
begin
  p := 3; q := 4;
  Swap(p, q);
  g := Sq(p) + q;
  writeln(p, ' ', q, ' ', g);
end.
```

```text
4 3 19
```

## What the compiler emits

```bat
:P1
(
set "F%SP%_a=!A1!"
set "F%SP%_b=!A2!"
set "F%SP%_t=0"
for %%# in (!F%SP%_a!) do set /a "F%SP%_#1=%%#"
set /a "F%SP%_t=F%SP%_#1"
for %%# in (!F%SP%_b!) do set /a "F%SP%_#1=%%#"
for %%# in (!F%SP%_a!) do set /a "%%#=F%SP%_#1"
for %%# in (!F%SP%_b!) do set /a "%%#=F%SP%_t"
rem.
exit /b 0
)
:P2
(
set "F%SP%_x=!A1!"
set "F%SP%_$r=0"
set /a "F%SP%_$r=(F%SP%_x*F%SP%_x)"
rem.
set "RV=!F%SP%_$r!"
exit /b 0
)
:MAIN
(
...
set /a SP=%SP%+1& set "A1=G_p"& set "A2=G_q" & call :P1 & set "SP=%SP%"
set /a SP=%SP%+1& set "A1=!G_p!" & call :P2 & set "SP=%SP%"
set "G_#1=!RV!"
set /a "G_g=(G_#1+G_q)"
...
)
```

## How it works

**A routine is a label plus one block.** `Swap` becomes `:P1`, `Sq` becomes
`:P2`. Calls use `call :P1`, and the routine returns with `exit /b 0` inside its
block.

**Frames with the frame number baked in.** Locals are `F%SP%_<name>`. The trick:
`%SP%` is expanded once, when `cmd` parses the block on entry. At that moment
`SP` holds this call's frame number, so the whole body refers to, say, `F3_t`
for this activation. A nested call parses the same block again with `SP=4` and
gets `F4_t`. That gives real recursion and real locals with no runtime
indirection at all.

**The call sequence.**

```bat
set /a SP=%SP%+1& set "A1=…" & call :P2 & set "SP=%SP%"
```

- The caller pushes a frame (`SP+1`) and passes arguments in `A1…An`.
- The callee copies its arguments into its frame on entry.
- After the call, `set "SP=%SP%"` restores the caller's frame number. `%SP%`
  here was expanded when the caller's line was parsed, before the increment,
  so it is the caller's own number.

**Value parameters copy values.** `Sq(p)` passes `A1=!G_p!`, so the callee
gets `3`.

**`var` parameters pass names.** `Swap(p, q)` passes `A1=G_p` and `A2=G_q`, the
*names* of the variables. Inside `Swap`, `F%SP%_a` holds the text `G_p`, and
every access goes through a `for` that turns the name into a variable
reference:

```bat
for %%# in (!F%SP%_a!) do set /a "%%#=F%SP%_#1"
```

This becomes `set /a "G_p=…"`. Arrays and records are families of variables
(`G_a_0`, `G_pt_x`, lesson 09), so passing a name prefix passes the whole
structure by reference.

**Function results.** The result variable is `F%SP%_$r`, assigned both by the
function's name (`Sq := …`) and by `Result`. On return it is copied to `RV`,
and the caller copies `RV` into a temp right away, before another call can
overwrite it.

**Nested routines** reach outer locals through a display: `F%D1%_x` names a
local of the enclosing routine, with `D1` holding that routine's frame number,
saved and restored around calls like `SP`.

## Cost

`call :label` costs about 4 ms plus a scan of the file for the label. A
routine called in an inner loop is the most expensive thing in a batch
program. Short leaf routines are worth inlining by hand in hot code.

## Pitfalls

- In hand-written batch code, `setlocal` inside a routine is a common way to
  get locals, but it cannot return values without `endlocal & set` tricks and
  it is limited to 32 nested levels. Frame-numbered names avoid both problems.
- `call` with a plain label still searches the whole file. Keeping the file
  small keeps calls cheaper.

## Exercises

1. Add a nested procedure inside `Swap` that reads `t`. Find the `F%D1%`
   reference.
2. Pass an array to a `var` parameter and check what `A1` contains.
3. Write a function that uses `Result` instead of its name and compare the
   code.

Previous: [04 · Loops](PASCAL_04_CONTROL_LOOPS_BATCHFILE_LESSON.md) ·
Next: [06 · Recursion](PASCAL_06_ROUTINES_RECURSION_BATCHFILE_LESSON.md)

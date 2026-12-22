# Lesson 04 · Control · Loops

**Goal:** understand the central trick of the compiler: loops without `goto`,
built from nested `for /l` loops guarded by a flag.

## The program

```pascal
program Loops;
var i, s: integer;
begin
  s := 0;
  for i := 1 to 10 do s := s + i;
  writeln(s);
  i := 1;
  while i < 100 do i := i * 2;
  writeln(i);
  repeat
    i := i - 30;
    if i < 50 then break;
  until i < 0;
  writeln(i);
end.
```

```text
55
128
38
```

## What the compiler emits

**`for`** maps directly onto `for /l`:

```bat
for /l %%_ in (1,1,10) do (
set "G_i=%%_"
set /a "G_s=(G_s+G_i)"
)
```

**`while`** becomes six nested `for /l` loops that all test one flag
(`G_#1`):

```bat
set "G_#1=1"
for /l %%_ in (1,1,16) do if !G_#1! NEQ 0 for /l %%_ in (1,1,16) do if !G_#1! NEQ 0 for /l %%_ in (1,1,16) do if !G_#1! NEQ 0 for /l %%_ in (1,1,16) do if !G_#1! NEQ 0 for /l %%_ in (1,1,16) do if !G_#1! NEQ 0 for /l %%_ in (1,1,16) do if !G_#1! NEQ 0 (
set "G_#2=0"
if !G_i! LSS 100 set "G_#2=1"
if !G_#2!==0 (set "G_#1=0") else (
set "G_#1=1"
set /a "G_i=(G_i*2)"
)
)
```

**`repeat` with `break`** uses the same frame. The flag is the loop's "keep
going" bit, and `break` simply clears it:

```bat
set "G_#1=1"
for /l %%_ in (1,1,16) do if !G_#1! NEQ 0 ... (
set "G_#1=1"
set /a "G_i=(G_i-30)"
set "G_#2=0"
if !G_i! LSS 50 set "G_#2=1"
if !G_#2! NEQ 0 (
set "G_#1=0"
)
if !G_#1!==1 (
rem.
)
if !G_#1! NEQ 0 (
set "G_#2=0"
if !G_i! LSS 0 set "G_#2=1"
if !G_#2! NEQ 0 set "G_#1=0"
)
)
```

## How it works

**Why `for /l` and not `goto`.** A batch `goto` loop re-reads the file to find
the label on every iteration: about 1 ms plus the scan, and the loop body is
re-parsed each time. A `for /l` body is parsed once together with its block.

**Why nested loops of 16.** `for /l` cannot be stopped early, and a loop of
1,000,000 empty iterations still takes seconds. Nested loops with the guard on
every level fix that. When the flag goes to 0, the innermost loop finishes its
remaining iterations as cheap false `if`s, then every outer level does the
same. The waste after exit is at most 16 per level, about 100 false tests in
total, while the capacity is 16⁶ = 16,777,216 iterations.

**Why each Pascal loop gets its own small body.** `cmd` copies the body of a
`for` on every iteration, so the cost grows with the body size. The compiler
never puts the rest of a routine inside a loop body: only the statements of
that loop.

**`break` and `continue`.**
- `break` clears the flag. Every statement after the `break` point inside the
  body is wrapped in `if !flag!==1 ( … )`, so nothing more runs in this pass,
  and the guards stop all further passes.
- `continue` sets the flag to `2`. The rest of the body is skipped because
  the flag is not `1`, the guards still pass because it is not `0`, and the
  next pass sets it back to `1`:

```bat
set /a "G_#3=(G_i&1)"
if !G_#3! NEQ 0 (
set "G_#1=2"
)
if !G_#1!==1 (
set /a "G_n=(G_n+G_i)"
rem.
)
```

**`for` limits are evaluated once.** `for i := 1 to length(s)` computes the
limit into a temp before the loop, which is both Pascal semantics and what
`for /l` needs.

## Pitfalls

- `for /l` counts with 32-bit integers. A `downto` loop uses a step of `-1`.
- Do not test a loop variable through `%%_` after the loop: the compiler
  copies it into the Pascal variable at the start of each iteration.
- A `while` loop that needs more than about 16.7 million iterations stops
  early. In practice batch is far too slow to reach that.

## Exercises

1. Compile `for i := 10 downto 1 do write(i, ' ')` and find the `(10,-1,1)`
   triple.
2. Note that `odd(i)` above compiled to `G_i&1`. Find other built-ins that
   become pure `set /a` expressions.
3. Time an empty `for i := 1 to 100000 do ;` loop and a `while` loop that
   counts to 100000. Explain the difference.

Previous: [03 · Branches](PASCAL_03_CONTROL_BRANCHES_BATCHFILE_LESSON.md) ·
Next: [05 · Procedures](PASCAL_05_ROUTINES_PROCEDURES_BATCHFILE_LESSON.md)

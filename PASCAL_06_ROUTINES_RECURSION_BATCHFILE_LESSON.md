# Lesson 06 · Routines · Recursion

**Goal:** see why plain `call` cannot carry deep recursion, and how the compiler
replaces it with a small virtual machine inside one block.

## The program

```pascal
program Rec;

function Fact(n: integer): integer;
begin
  if n <= 1 then Fact := 1
  else Fact := n * Fact(n - 1);
end;

function IsOdd(n: integer): boolean; forward;

function IsEven(n: integer): boolean;
begin
  if n = 0 then IsEven := true else IsEven := IsOdd(n - 1);
end;

function IsOdd(n: integer): boolean;
begin
  if n = 0 then IsOdd := false else IsOdd := IsEven(n - 1);
end;

begin
  writeln(Fact(10));
  writeln(IsEven(300));
end.
```

```text
3628800
TRUE
```

`IsEven(300)` recurses 300 levels deep. With plain `call` that program dies.

## The problem

`cmd` keeps every active `call` on an internal stack and stops with
`B A T C H   R E C U R S I O N  exceeds STACK limits` after roughly 200–300
levels, depending on how big the routine is. Lesson 05's `call :P<n>` scheme
therefore cannot run a recursive descent parser, a tree walk or Ackermann.

## The solution: VM mode

A routine that calls itself is compiled differently. Its body is cut into
segments at the points that contain a recursive call, and the segments run in
a dispatch loop inside one block. This is `Fact`:

```bat
:P1
(
set "F%SP%_$v=1"
set "F%SP%_$P=1"
for /l %%_ in (1,1,16) do if !F%SP%_$v!==1 ... (8 levels) ... (
if !F%SP%_$P!==1 for %%@ in (!SP!) do (
set "F%%@_n=!A1!"
set "F%%@_$r=0"
set "F%%@_#1=0"
if !F%%@_n! LEQ 1 set "F%%@_#1=1"
if !F%%@_#1! NEQ 0 (set "F%SP%_$P=2") else set "F%SP%_$P=3"
rem.
)
if !F%SP%_$P!==2 for %%@ in (!SP!) do (
set "F%%@_$r=1"
set "F%SP%_$P=4"
rem.
)
if !F%SP%_$P!==3 for %%@ in (!SP!) do (
set /a "F%%@_#2=(F%%@_n-1)"
set "F%%@_$c=5"
set /a SP=%%@+1& set "A1=!F%%@_#2!" & set "F%SP%_$P=1"
rem.
)
if !F%SP%_$P!==5 for %%@ in (!SP!) do (
set "F%%@_#3=!RV!"
set /a "F%%@_$r=(F%%@_n*F%%@_#3)"
set "F%SP%_$P=4"
rem.
)
if !F%SP%_$P!==4 for %%@ in (!SP!) do (
rem.
set "RV=!F%%@_$r!"
set /a "SP=%%@-1"
if !SP! LSS %SP% (set "F%SP%_$v=0") else for %%@ in (!SP!) do set "F%SP%_$P=!F%%@_$c!"
rem.
)
)
exit /b 0
)
```

## How it works

There are two frame numbers here, and the distinction is the heart of it:

- `%SP%` is the frame of the *outer* call, fixed when the block was parsed. It
  owns the VM registers: `F%SP%_$P` is the program counter (which segment runs
  next), and `F%SP%_$v` keeps the loop running.
- `%%@` is the *current* activation, read from `!SP!` at the start of each
  segment with `for %%@ in (!SP!)`. All Pascal locals use it: `F%%@_n`,
  `F%%@_$r`.

**A recursive call** (segment 3) does what a CPU does:
1. Store the return segment in the current frame: `F%%@_$c=5`.
2. Push a frame: `SP=%%@+1`, and pass the argument in `A1`.
3. Jump to the entry segment: `$P=1`.

No `call` happens, so the `cmd` stack does not grow.

**A return** (segment 4):
1. Put the result in `RV` and pop the frame (`SP=%%@-1`).
2. If `SP` is now below the outer frame, this was the outermost activation:
   clear `$v` and leave the loop.
3. Otherwise, continue at the return segment saved in the caller's frame:
   `$P=!F%%@_$c!`.

Segment 5 then picks up `RV` and finishes `n * Fact(n-1)`.

**Only what must be split is split.** Statements without a recursive call,
`exit` or a jump out of a split loop stay as ordinary structured code inside
one segment. The capacity of the dispatch loop is 16⁸ ≈ 4.3 billion segment
steps, and the recursion depth is limited only by memory.

## Mutual recursion

`IsEven` and `IsOdd` call each other, never themselves. A pre-pass builds the
call graph between sibling routines and finds groups that can reach each
other. Each group shares one dispatch loop, and each member keeps a short entry
label:

```bat
:P2
set "@VE=1"
goto :G1
:P3
set "@VE=2"
goto :G1
:G1
(
set "F%SP%_$v=1"
set "F%SP%_$P=!@VE!"
...
```

A call from outside (`call :P3`) enters at the member's first segment. Calls
inside the group jump between segments like the self-call above, so 300
levels of `IsEven`/`IsOdd` cost no `cmd` stack at all.

## Non-local `goto`

Pascal allows `goto` from a nested routine to a label of an outer routine. The
compiler sets a pending-goto variable, returns through every intermediate
routine (each checks the variable right after its `call`), and the owner of
the label performs the jump.

## Pitfalls

- Recursion that goes through a routine at a different nesting level still
  uses `call` and keeps the limit of about 200 levels.
- VM mode is slower per statement than structured code because of the
  dispatch `if`s, so the compiler uses it only where recursion exists.

## Exercises

1. Compile `Fib(n) = Fib(n-1) + Fib(n-2)` and count the segments: there are
   two return points.
2. Write `Sum(n) = n + Sum(n - 1)` with `Sum(0) = 0` and run `Sum(2000)` to
   show that the depth is not limited.
3. Add a third function to the even/odd group and find its entry label.

Previous: [05 · Procedures](PASCAL_05_ROUTINES_PROCEDURES_BATCHFILE_LESSON.md) ·
Next: [07 · Strings](PASCAL_07_DATA_STRINGS_BATCHFILE_LESSON.md)

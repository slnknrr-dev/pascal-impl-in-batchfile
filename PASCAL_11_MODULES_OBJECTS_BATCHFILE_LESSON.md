# Lesson 11 · Modules · Objects

**Goal:** see how units are spliced into a program and how Turbo Pascal 5.5
objects with virtual methods work in batch.

## The program

`shapes.pas`, a unit:

```pascal
unit Shapes;
interface
type
  TShape = object
    name: string;
    constructor Init(const n: string);
    function Area: integer; virtual;
    procedure Show;
  end;
  TRect = object(TShape)
    w, h: integer;
    constructor Init(aw, ah: integer);
    function Area: integer; virtual;
  end;
  PShape = ^TShape;
  PRect = ^TRect;
implementation
constructor TShape.Init(const n: string);
begin name := n; end;
function TShape.Area: integer;
begin Area := 0; end;
procedure TShape.Show;
begin writeln(name, ' area ', Area); end;
constructor TRect.Init(aw, ah: integer);
begin inherited Init('rect'); w := aw; h := ah; end;
function TRect.Area: integer;
begin Area := w * h; end;
end.
```

`l11.pas`, the program:

```pascal
program Objs;
uses Shapes;
var r: PRect;
    s: PShape;
begin
  new(r, Init(3, 4));
  s := r;
  s^.Show;
end.
```

```text
rect area 12
```

`Show` is declared in `TShape` and calls `Area`. Because `Area` is virtual and
the object is a `TRect`, it prints 12, not 0.

## Units: token splicing

There is no separate compilation and no linker. `uses Shapes` makes the compiler
lex `Shapes.pas` from the program's folder and splice its tokens into the
program's declarations:

- interface declarations are copied, and each routine heading gets an extra
  `forward;`, so the implementation can supply the body later;
- the implementation part is copied as is;
- an `initialization` part (or the final `begin … end`) becomes a procedure
  `__init<unit>` that runs at the start of the main program;
- nested `uses` are loaded first, and every unit only once.

Two bugs found while building this course show where splicing gets subtle:

- A program routine named like a private routine of the unit used to merge
  with it, producing two `:P27` labels. A routine symbol is now reused only
  when it is a heading without a body yet.
- Method headings inside an `object` in the interface also got `forward;`,
  so a unit with an object failed with `':' expected in object field`. The
  loader now tracks `object … end` and `record … end` and leaves headings
  inside them alone. The test `unitobj` covers it.

Declarations from units join the program's own, so one block can hold
thousands of declarations. The loop that reads them has room for 4,096.

## Objects: records with a hidden type field

An object instance is a record (lesson 09) with one extra field, `$vmt`, that
holds the number of its type. Methods are ordinary routines with an extra
first parameter `self`, which holds the *name prefix* of the instance, such as
`H1` for a heap object:

```bat
:P4
(
set "F%SP%_self=!A1!"
set "F%SP%_aw=!A2!"
set "F%SP%_ah=!A3!"
for %%# in (!F%SP%_self!) do set "%%#_$vmt=14"
set /a SP=%SP%+1& set "A1=!F%SP%_self!"& set "A2=!@K2:~1!" & call :P1 & set "SP=%SP%"
set "F%SP%_#1=!F%SP%_self!_w"
for %%# in (!F%SP%_#1!) do set /a "%%#=F%SP%_aw"
...
for %%# in (!F%SP%_self!) do set "%%#_$vmt=14"
exit /b 0
)
```

This is `TRect.Init`. It stamps type 14 into `H1_$vmt`, calls the inherited
`TShape.Init` (`:P1`, which stamps 13), sets its own fields, and stamps 14
again so the most derived type wins.

## Virtual calls: a table in data lines

The virtual method table is a set of data lines, one per type and method:

```bat
::@VM13_Area:P2
::@VM14_Area:P5
```

A virtual call reads the instance's type and looks up the label:

```bat
for %%# in (!F%SP%_self!) do for %%$ in (!%%#_$vmt!) do set "@VMX=!@VM%%$_Area!"
set /a SP=%SP%+1& set "A1=!F%SP%_self!" & call :!@VMX! & set "SP=%SP%"
```

For the `TRect` instance, `H1_$vmt` is 14, `@VM14_Area` is `P5`, and
`call :P5` runs `TRect.Area`. A non-virtual call compiles straight to
`call :P<n>`. `inherited` and `Parent.Method` also call a fixed label.

## Pitfalls

- A unit must live in the program's folder as `<name>.pas`.
- Units are compiled together with the program every time, so a large unit
  makes every program that uses it slow to compile.
- Delphi classes, interfaces and generics are not supported. Objects follow
  Turbo Pascal 5.5.

## Exercises

1. Add `TCircle = object(TShape)` with a virtual `Area` and check that its
   `@VM` line appears.
2. Put a function after the object declarations in the interface and confirm
   it still gets `forward;`.
3. Make `Show` virtual too and look at the new data lines.

Previous: [10 · Files](PASCAL_10_IO_FILES_BATCHFILE_LESSON.md) ·
Next: [12 · PNG effects](PASCAL_12_CAPSTONE_PNGFX_BATCHFILE_LESSON.md)

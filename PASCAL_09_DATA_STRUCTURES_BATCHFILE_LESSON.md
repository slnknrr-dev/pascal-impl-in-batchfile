# Lesson 09 · Data · Structures

**Goal:** see how arrays, records, pointers and sets are mapped onto flat
environment variable names.

## The program

```pascal
program Structs;
type
  TPoint = record x, y: integer; end;
  PNode = ^TNode;
  TNode = record val: integer; next: PNode; end;
var a: array[1..3] of integer;
    pt: TPoint;
    head, p: PNode;
    i: integer;
    s: set of 0..31;
begin
  for i := 1 to 3 do a[i] := i * 10;
  pt.x := a[2]; pt.y := a[3];
  head := nil;
  for i := 1 to 3 do begin new(p); p^.val := i; p^.next := head; head := p; end;
  s := [1, 3, 5];
  writeln(pt.x + pt.y, ' ', head^.next^.val, ' ', 3 in s);
end.
```

```text
50 2 TRUE
```

## Arrays: families of variables

Element `a[i]` is the variable `G_a_<i - low>`. A constant index is resolved at
compile time; a computed index builds the name and writes through a `for`:

```bat
set /a "G_#1=(G_i-1)"
set "G_#2=G_a_!G_#1!"
for %%# in (!G_#2!) do set /a "%%#=(G_i*10)"
...
set /a "G_pt_x=G_a_1"
set /a "G_pt_y=G_a_2"
```

Multi-dimensional arrays add one suffix per dimension: `m[2, 3]` in
`array[1..3, 1..4]` is `G_m_1_2`. A `char` index uses the code, so `cnt['c']`
in `array['a'..'z']` is `G_cnt_2`. Dynamic arrays (`array of T` with
`setlength`) use the same names plus a length variable, `G_d#n`. `{$R+}` adds a
bounds check before each computed access.

## Records: one variable per field

`pt.x` is `G_pt_x`. A record of records nests the suffixes. Assigning a whole
record copies field by field, and passing a record as a `var` parameter passes
the prefix `G_pt` (lesson 05).

## Pointers: numbered heap cells

The heap is the environment itself. `new(p)` takes the next number from the
counter `@HP`, and `p^` is the variable family `H<number>`:

```bat
set /a "@HP+=1"
set "G_p=!@HP!"
set "G_#1=H!G_p!"
set "G_#2=!G_#1!_val"
for %%# in (!G_#2!) do set /a "%%#=G_i"
```

So after three `new` calls the fields are `H1_val`, `H1_next`, `H2_val`, … and
`nil` is `0`. Following a chain like `head^.next^.val` reads one name at a time:

```bat
set "G_#2=H!G_head!"
set "G_#3=!G_#2!_next"
for %%# in (!G_#3!) do set "G_#4=H!%%#!"
set "G_#5=!G_#4!_val"
for %%# in (!G_#5!) do set /a "G_#6=%%#"
```

`dispose(p)` clears the fields of the record so the environment does not grow
forever. Function results can be dereferenced directly too:
`Find(k)^.next^.name`.

## Sets: strings of members

A set is a string of its members' codes, separated and surrounded by spaces:
`[1, 3, 5]` is `" 1 3 5 "`. Membership is a substitution test:

```bat
for %%# in (3) do if not "!G_s: %%# =!"=="!G_s!" set "G_#7=1"
```

If removing `" 3 "` changes the string, 3 is a member. Adding a member appends
it only if it is not there yet; union, difference and intersection loop over
the members. This needs no 256-bit masks and works for any ordinal base type.

## Pitfalls

- Every array element is a separate environment variable. A
  `array[0..8191] of byte` adds 8,192 variables, and `cmd` gets slower as the
  environment grows: each lookup and each new variable walks the environment
  block. Lesson 12 shows the effect on a large program.
- Variant records are not overlaid: each variant has its own fields.
- Pointer arithmetic, `@x` and absolute addresses do not exist: a pointer is a
  heap index, not an address.

## Exercises

1. Build a binary search tree of 20 random numbers and print it in order
   (recursion from lesson 06 plus pointers).
2. Declare `array['a'..'z'] of integer` and count letters in a string. Find
   the offset the compiler subtracts.
3. Compute `['a'..'f'] * ['d'..'z']` and print the members.

Previous: [08 · Reals](PASCAL_08_DATA_REALS_BATCHFILE_LESSON.md) ·
Next: [10 · Files](PASCAL_10_IO_FILES_BATCHFILE_LESSON.md)

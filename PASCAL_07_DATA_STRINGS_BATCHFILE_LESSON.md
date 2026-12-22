# Lesson 07 · Data · Strings

**Goal:** learn how strings with arbitrary characters live in environment
variables, and how `length`, `s[i]`, `ord`, `copy` and `pos` work without any
external tool.

## The program

```pascal
program Strs;
var s: string;
    i, n: integer;
begin
  s := 'Hello & 100% <batch>!';
  n := 0;
  for i := 1 to length(s) do
    if s[i] in ['a'..'z'] then n := n + 1;
  writeln(s, ' ', length(s), ' ', n);
  writeln(copy(s, 1, 5), pos('100', s), upcase(s[2]));
end.
```

```text
Hello & 100% <batch>! 21 9
Hello9E
```

## Storage

A string is an environment variable read with delayed expansion: `!G_s!`.
After delayed expansion, `cmd` does not parse the value again, so `&`, `%`,
`<`, `>`, `|`, `"` and `!` are just characters. The literal itself comes from a
data line (lesson 00):

```bat
set "G_s=!@K1:~1!"
...
::@K1:.Hello & 100% <batch>!
```

An environment variable holds up to 8191 characters, so strings are not limited
to 255 characters (the Turbo Pascal `string[n]` type still truncates where the
program asks for it).

## `length`: binary search over substrings

`cmd` has no length operator. The compiler emits a binary search:

```bat
set "@s=!G_s!"
 set "@t=#!@s!"
 set "@n=0"
 for %%# in (4096 2048 1024 512 256 128 64 32 16 8 4 2 1) do if not "!@t:~%%#,1!"=="" (set /a "@n+=%%#" & set "@t=!@t:~%%#!")
```

At each step, if a character exists at position `k`, it adds `k` to the length
and cuts `k` characters off. Thirteen steps measure any string up to 8191
characters. The `#` prefix makes the empty string work.

## `s[i]`: one substring

```bat
set "@sq=.!G_s!"
for %%# in (!G_#2!) do set "@ch=!@sq:~%%#,1!"
```

The `.` prefix turns Pascal's 1-based index into `cmd`'s 0-based offset. The
`for %%#` is needed because `!var:~!i!,1!` cannot nest expansions; a `for`
variable can be placed inside one.

## `ord` of a character: a lookup with traps

Characters are stored as codes (lesson 01), so `s[i]` taken out of a string must
be converted to a code:

```bat
 set "@rd="
 if "!@ch!"=="" set "@rd=0"
 if "!@ch!"==" " set "@rd=32"
 if "!@ch!"=="!@B!" set "@rd=33"
 if "!@ch!"=="!@Q!" set "@rd=34"
 if "!@ch!"==":" set "@rd=58"
 if "!@ch!"==";" set "@rd=59"
 if "!@ch!"=="=" set "@rd=61"
 if "!@ch!"=="!@CA!" set "@rd=94"
 if "!@ch!"=="!@LF!" set "@rd=10"
 if defined @C13 if "!@ch!"=="!@C13:~1!" set "@rd=13"
 if not defined @rd for /f "delims=" %%# in ("!@ch!") do set "@rd=!@O%%#!"
 if not defined @rd set "@rd=63"
 if !@rd! GEQ 65 if !@rd! LEQ 90 for %%# in (!@rd!) do if not "!@ch!"=="!@C%%#:~1!" set /a "@rd+=32"
```

- Most characters are looked up in the `::@O<char>:<code>` data lines, for
  example `@OA=65`.
- The characters checked first are the ones that cannot be part of a
  variable name (`=`), are delimiters (`;`, space, `:`), or are special to
  expansion (`!`, `^`, `"`), plus line feed and carriage return, which
  `for /f` skips.
- The last line fixes a nasty trap: variable names are case-insensitive, so
  `@OA` and `@Oa` are the same variable and both give 65. The code compares
  the character with the real `A` from the `@C65` table and adds 32 for lower
  case.

`upcase` then works on the code (`97..122` minus 32), and the `@C<code>` table
turns the code back into a character for output.

## `copy` and `pos`

`copy(s, i, n)` is one substring, `!@s:~i,n!`, after clamping `i` and `n`.
`pos` loops over the start offsets and compares substrings of the needle's
length; the `if !@n!==0` guard makes the remaining iterations cheap after a
match.

## Sets of characters

`s[i] in ['a'..'z']` becomes a range check on the code:
`if !G_#3! GEQ 97 if !G_#3! LEQ 122 set "G_#4=1"`. General sets are covered in
lesson 09.

## Pitfalls

- Never put a string into a `%var%` expansion or an unquoted `echo`: generated
  code only uses `!var!` and `echo(!OUT!`.
- `^` disappears in any line that contains `!`. Keep a caret in a variable
  (`@CA`) and expand it.
- Before the fix in this project, `ord(#10)` returned 63: `for /f` skips a
  value that is a lone line feed. Every lookup now checks `@LF` explicitly.

## Exercises

1. Print `ord` of every character of `'a!b^c"d=e;f'` and check the codes.
2. Write a `Reverse(s)` function and test it on a string with `%` and `!`.
3. Measure `length` of a 5,000-character string built by concatenation.

Previous: [06 · Recursion](PASCAL_06_ROUTINES_RECURSION_BATCHFILE_LESSON.md) ·
Next: [08 · Reals](PASCAL_08_DATA_REALS_BATCHFILE_LESSON.md)

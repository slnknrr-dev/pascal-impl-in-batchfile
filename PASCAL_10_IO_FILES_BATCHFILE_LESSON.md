# Lesson 10 · I/O · Files

**Goal:** learn how standard input, text files and byte-exact binary files are
handled with nothing but `cmd`, `find` and `certutil`.

## The program

```pascal
program Files;
var t: text;
    f: file of byte;
    line: string;
    b: byte;
begin
  assign(t, 'l10.txt'); rewrite(t);
  writeln(t, 'first'); writeln(t, 'second');
  close(t);
  reset(t);
  while not eof(t) do begin readln(t, line); writeln('> ', line); end;
  close(t);
  assign(f, 'l10.bin'); rewrite(f);
  b := 0; write(f, b); b := 255; write(f, b);
  close(f);
  reset(f); read(f, b); read(f, b); writeln(b, ' ', filesize(f)); close(f);
end.
```

```text
> first
> second
255 2
```

## Text files

A file variable `t` is a family: `G_t` holds the file name, `G_t#n` the line
count, `G_t#p` the read position, and `G_t_1`, `G_t_2`, … the lines.

**Writing** appends a line with redirection:

```bat
 :@fwln
 (
 for %%f in (!@F!) do (
 set "@fn=!%%f!"
 set "@fl=!%%f#b!!@FB!"
 set "%%f#b="
 >>"!@fn!" echo(!@fl!
 )
 exit /b 0
 )
```

**`reset` reads the whole file into memory** in one pass:

```bat
 call :@mktmp
 set "@fq=!@TD!\t.txt"
 %SystemRoot%\System32\find.exe /n /v "" <"!@fn!" >"!@fq!"
 for /f %%c in ('%SystemRoot%\System32\find.exe /c /v "" ^< "!@fq!"') do set "%%f#n=%%c"
 <"!@fq!" (for /l %%i in (1,1,!%%f#n!) do (set "@fl=" & set /p "@fl=" & set "%%f_%%i=!@fl:*]=!"))
 del "!@fq!" 2>nul
 rd "!@TD!" 2>nul
```

Each step has a reason:

- `find /n /v ""` numbers every line as `[n]text`. That keeps empty lines,
  which `for /f` would skip, and it turns LF-only line ends into CRLF, which
  `set /p` needs.
- `find /c` counts the lines, so the loop knows how many `set /p` reads to do.
- `set /p` inside one redirected block reads the lines one after another and
  keeps leading spaces and `!` intact.
- `!@fl:*]=!` removes everything up to the first `]`, which is the `[n]`
  prefix.
- `:@mktmp` creates a private folder with `md`, retrying on a name clash. `md`
  is atomic, unlike names made from `%RANDOM%` alone: two programs started in
  the same second get the same `%RANDOM%` sequence.

`readln(t, line)` then just copies `G_t_<p>`, and `eof(t)` compares the
position with the count.

## Binary files

`certutil`, which ships with every Windows, converts between binary and hex.
That is the only bridge to raw bytes:

- **`reset`** runs `certutil -encodehex file out 4`. Format 4 writes 16 bytes
  per line as hex pairs separated by spaces. Each line is read with `set /p`,
  and a `for` over its tokens sets `G_f_0`, `G_f_1`, … to byte values with
  `set /a "…=0x%%h"`.
- **`read` and `write`** work on that byte array in memory. Element types are
  serialized at compile time: a `byte` is one cell, an `integer` four cells
  little-endian, a record its fields in order.
- **`close`** writes the cells back as lines of hex pairs, 16 per line, and
  runs `certutil -decodehex`.

The result is byte-exact for every value from 0 to 255, including 0x00, 0x0A
and 0x1A, which no `cmd` text command can handle.

## Standard input

`readln` reads with `set /p`. Two traps needed work:

- **LF line ends.** `set /p` splits only at CRLF. Input with bare LF line ends
  arrives as one block of up to 1023 bytes with LFs inside. The runtime
  routine `:@rdln` keeps that block in a buffer, cuts it at the first LF with
  `!@IB:*<LF>=!`, computes the line length as `len(block) - len(rest) - 1`,
  and joins a line split at the 1023-byte boundary with the next block.
- **Empty lines.** `set /p` reports an empty line the same way as end of input.
  On the console an empty line therefore counts as end of input for `eof`.

## Pitfalls

- `reset` holds the whole file in the environment. Fine for configuration and
  data files, slow for megabytes.
- `echo(` with a value that starts with `/?` or ends with a digit followed by
  `>` needs care in hand-written code. The generated code always prints from a
  variable after `echo(`, which avoids both.
- Run programs from the folder that holds their data files, or pass full
  paths: relative names are resolved against the current folder.

## Exercises

1. Write a program that copies a binary file byte by byte and compare the copy
   with `fc /b`.
2. Feed the same text to `readln` once with CRLF and once with LF line ends
   and check that the output is identical.
3. Write a `file of integer` with the values 1, 256 and -1 and inspect it with
   `certutil -encodehex`. Find the little-endian bytes.

Previous: [09 · Structures](PASCAL_09_DATA_STRUCTURES_BATCHFILE_LESSON.md) ·
Next: [11 · Objects](PASCAL_11_MODULES_OBJECTS_BATCHFILE_LESSON.md)

# Lesson 12 · Capstone · PNG effects

**Goal:** put every earlier lesson together in one real program, a PNG
decoder, effects processor and encoder, and learn what such a program costs in
batch.

The program is [`tests/pngfx.pas`](tests/pngfx.pas) (about 730 lines) with the
unit [`tests/jsonu.pas`](tests/jsonu.pas) (about 560 lines). It is part of the
test suite.

## What it does

It reads a job list in JSON from standard input:

```json
{
  "jobs": [
    { "input": "fx_rgb.png", "effects": ["grayscale"], "output": "fx_out_gray.png" },
    { "input": "fx_rgb.png", "effects": ["sepia", "flip"], "output": "fx_out_sepia.png" },
    { "input": "fx_rgb.png", "effects": [ {"name": "brightness", "amount": -60},
                                          {"name": "threshold", "amount": 100} ],
      "output": "fx_out_bw.png" },
    { "input": "fx_rgba.png", "effects": ["invert", "blur"], "output": "fx_out_rgba.png" }
  ]
}
```

For each job it:
1. reads the PNG byte by byte;
2. walks the chunks and checks each CRC-32;
3. inflates the zlib stream: stored, fixed Huffman and dynamic Huffman blocks;
4. undoes the scanline filters 0–4 (None, Sub, Up, Average, Paeth);
5. applies the effects;
6. prints an ASCII preview;
7. writes a new PNG (filter 0, zlib stored blocks, Adler-32, CRC-32);
8. decodes the written file again to check it.

```text
job 4: fx_rgb.png -> fx_out_bw.png
  image 24x16 rgb, pixels crc 993833F3
  effects: brightness threshold, pixels crc CDF4D14C
    |                        |
    |                        |
    |                @       |
    |             @@@@@@@    |
    |            @@@@@@@@@   |
    |             @@@@@@@@@@@|
    |              @@@@@@@@@@|
    |        @@@@@@@@@@@@@@@@|
  wrote 1236 bytes, reread ok: stored
```

The pixel CRCs were checked against an independent reference decoder, which
also decoded the written files and verified their chunk CRCs.

## Where each lesson shows up

| Lesson | In pngfx |
|--------|----------|
| 02 Expressions | bit reader: `(bitbuf and 1) shl i`, `bitbuf shr 1`; CRC: `xor` compiled to `(a\|b)-(a&b)` |
| 03 Branches | `case` over block types, filter types and color types; `if` chains over effect names |
| 04 Loops | pixel loops, `repeat … until` over Huffman symbols, `exit` from `Decode` |
| 05 Procedures | `var h: THuff` passes a record by name |
| 06 Recursion | the JSON parser in `jsonu` is recursive and runs in VM mode |
| 07 Strings | chunk types (`'IHDR'`, `'IDAT'`), JSON text, `Hex` output |
| 09 Structures | byte arrays of 8,193 cells, Huffman tables as records of arrays, the JSON tree on the heap |
| 10 Files | `file of byte` through `certutil`, job list on standard input |
| 11 Modules | `uses JsonU` |

Two details deserve a look:

**CRC-32 in 32-bit signed arithmetic.** `shr` on a negative `set /a` value is
an arithmetic shift, so the code masks after shifting:

```pascal
c := $EDB88320 xor ((c shr 1) and $7FFFFFFF)
```

**Canonical Huffman decoding** reads one bit at a time and compares against
the first code of each length, the method from zlib's `puff.c`. It needs only
counts and a symbol table, no tree of pointers:

```pascal
code := code or (bitbuf and 1);
...
count := h.count[len];
if code - count < first then
begin
  Decode := h.symbol[index + (code - first)];
  exit;
end;
index := index + count;
first := (first + count) shl 1;
code := code shl 1;
```

## What it costs

| Step | Time |
|------|------|
| Compiling `pngfx.pas` with `jsonu.pas` | 20–80 minutes, depending on machine load |
| Running one job (24×16 image) | about 9 minutes on a loaded machine |
| Whole test (5 jobs) | 20–57 minutes |

Most of this is not the work itself but the environment:

- Every array cell, record field and heap cell is an environment variable.
  This program creates tens of thousands of them, and the compiler holds tens
  of thousands more (tokens, symbols, source lines).
- `cmd` keeps the environment as one sorted block. Looking up a variable walks
  it, and adding a new variable inserts into it. Each operation gets slower as
  the environment grows, so the total cost grows faster than the program size.

This was measured carefully. When the whole test once took 57 minutes instead
of 20, the same program was built by an older and a newer compiler and run one
after the other: 553 s and 557 s for one job. The difference was the machine,
not the compiler.

## What the stress test found

Writing `json`, `yaml`, `toml` and `pngfx` as tests, and then the examples of
this course, uncovered ten compiler bugs. Nine of them now have a regression
test. The sixth, a race between compiles started in the same second, depends
on timing, so no test reproduces it reliably:

1. Units and text files with LF-only line ends were read as one line.
2. Negating real zero produced `-0:0`, so `frac(2.0) = 0` was false.
3. Typecasts to built-in types (`Longint(x)`, `Byte(x)`, `Char(x)`) were
   missing.
4. More than 64 declarations in one block failed (unit declarations count
   too).
5. `f(x)^.field` was not supported.
6. Parallel compiles shared a temporary file through identical `%RANDOM%`
   values.
7. A program routine merged with a unit's private routine of the same name.
8. `ord(#10)` returned 63.
9. Standard input with LF-only line ends was read as one line.
10. Objects declared in a unit interface did not compile.

That is the real point of a capstone like this one: programs written in the
ordinary style of the language find the gaps that small feature tests miss.

## Exercises

1. Add an effect `"posterize"` with an `amount` (levels per channel) and a job
   that uses it.
2. Encode with filter 1 (Sub) instead of 0 and check that the file still
   decodes.
3. Profile one job: count how many times `GetBits` and `Decode` run, and
   estimate the share of the run time spent in `call`.

Previous: [11 · Objects](PASCAL_11_MODULES_OBJECTS_BATCHFILE_LESSON.md) ·
Next: [13 · Highlighter](PASCAL_13_CAPSTONE_HIGHLIGHT_BATCHFILE_LESSON.md)

program Untyped;
var f: file;
    buf, back: array[1..8] of byte;
    i, n: integer;
begin
  for i := 1 to 8 do buf[i] := i * 30;
  assign(f, 'pc_test_raw.bin');
  rewrite(f, 1);
  blockwrite(f, buf, 8);
  close(f);
  reset(f, 1);
  writeln(filesize(f), ' ', sizeof(buf), ' ', sizeof(integer));
  blockread(f, back, 8, n);
  writeln(n, ' ', eof(f));
  for i := 1 to 8 do write(back[i], ' ');
  writeln;
  close(f);
  erase(f);
end.

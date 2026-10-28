program BinFiles;
type
  TRec = record
    id: integer;
    name: string;
    score: real;
    ok: boolean;
  end;
var
  f: file of TRec;
  fb: file of byte;
  r: TRec;
  b: byte;
  i, sum: integer;
begin
  assign(f, 'pc_test_recs.dat');
  rewrite(f);
  for i := 1 to 3 do
  begin
    r.id := i * 100;
    r.name := 'item' + chr(ord('0') + i);
    r.score := i * 1.5;
    r.ok := odd(i);
    write(f, r);
  end;
  close(f);
  reset(f);
  writeln('records: ', filesize(f));
  seek(f, 1);
  read(f, r);
  writeln(r.id, ' ', r.name, ' ', r.score:0:2, ' ', r.ok);
  seek(f, 0);
  while not eof(f) do
  begin
    read(f, r);
    write(r.name, ' ');
  end;
  writeln;
  close(f);
  erase(f);
  assign(fb, 'pc_test_bytes.dat');
  rewrite(fb);
  for i := 0 to 9 do
  begin
    b := i * 25 + 3;
    write(fb, b);
  end;
  close(fb);
  reset(fb);
  sum := 0;
  while not eof(fb) do
  begin
    read(fb, b);
    sum := sum + b;
  end;
  writeln('bytes: ', filesize(fb), ' sum: ', sum);
  close(fb);
  erase(fb);
end.

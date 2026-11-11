program IsoBuffer;
var c1, c2, c3: char;
    n: integer;
    f: text;
begin
  n := 0;
  while input^ <> '.' do
  begin
    if input^ in ['0'..'9'] then n := n * 10 + ord(input^) - ord('0');
    get(input);
  end;
  writeln(n);
  read(c1, c2, c3);
  writeln('[', c1, '][', c2, '][', c3, ']');
  assign(f, 'pc_test_isobuf.txt');
  rewrite(f);
  writeln(f, 'xyz');
  close(f);
  reset(f);
  write(f^);
  get(f);
  write(f^);
  read(f, c1);
  writeln(c1, eoln(f));
  close(f);
  erase(f);
end.

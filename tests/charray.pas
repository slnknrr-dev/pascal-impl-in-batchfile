program CharArrays;
type
  alfa = packed array[1..10] of char;
var
  a, b: alfa;
  w: packed array[1..5] of char;
  i, n: integer;

procedure Show(s: alfa);
begin
  writeln('[', s, ']');
end;

begin
  a := 'hello';
  b := 'world     ';
  writeln('[', a, '][', b, ']');
  if a < b then writeln('hello < world');
  if a = 'hello     ' then writeln('padded equal');
  a[1] := 'H';
  Show(a);
  Show('literal');
  n := 0;
  for i := 1 to 10 do if b[i] <> ' ' then n := n + 1;
  writeln('letters in b: ', n);
  w := 'abcde';
  for i := 5 downto 1 do write(w[i]);
  writeln;
  readln(w);
  writeln('read [', w, ']');
end.

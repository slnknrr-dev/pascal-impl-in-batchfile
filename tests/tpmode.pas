program TpMode;
{$mode tp}
{$R+}
var i: integer;
    l: longint;
    a: array[1..3] of integer;
    s1, s2: string;
    k: integer;
begin
  i := maxint;
  writeln(i);
  i := i + 1;
  writeln(i);
  l := 32767;
  l := l + 1;
  writeln(l);
  i := 30000;
  inc(i, 10000);
  writeln(i);
  s1 := '';
  for k := 1 to 300 do s1 := s1 + 'a';
  s2 := s1 + 'b';
  s1 := s1 + 'c';
  writeln(s2 < s1, ' ', length(s1));
  for k := 1 to 3 do a[k] := k;
  k := 4;
  writeln('before');
  a[k] := 1;
  writeln('not reached');
end.

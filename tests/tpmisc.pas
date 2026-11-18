program TpMisc;
var w: integer;
    alias: integer absolute w;
    i: integer;
begin
  w := $1234;
  writeln(lo(w), ' ', hi(w), ' ', swap(w));
  alias := 77;
  writeln(w);
  writeln(paramcount);
  for i := 1 to paramcount do writeln(paramstr(i));
end.

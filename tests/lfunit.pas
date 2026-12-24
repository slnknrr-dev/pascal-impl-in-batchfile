program LfUnit;
{ A unit and a text file with LF-only line ends (lfu.pas, lfdata.txt). }
uses LfU;
var f: text;
    s: string;
    n: integer;
begin
  Greet('LF');
  writeln(Twice(21));
  assign(f, 'lfdata.txt');
  reset(f);
  n := 0;
  while not eof(f) do
  begin
    readln(f, s);
    n := n + 1;
    writeln(n, ': [', s, ']');
  end;
  close(f);
end.

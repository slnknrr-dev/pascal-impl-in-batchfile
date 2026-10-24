program StrFuncs;
var s, t: string;
    n, code: integer;
begin
  s := 'Hello World';
  delete(s, 6, 6);
  writeln(s, '|');
  insert(' Pascal', s, 6);
  writeln(s);
  str(12345, t);
  writeln(t, ' ', length(t));
  str(42:6, t);
  writeln('[', t, ']');
  val('678', n, code);
  writeln(n + 1, ' ', code);
  t := concat('ab', 'cd', 'ef');
  writeln(t);
  writeln(copy('abcdef', 3, 2), pos('d', 'abcdef'));
end.
